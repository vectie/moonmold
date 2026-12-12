import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import {
  openDesign,
  revise,
  restore,
  occurrence,
  definitions,
  parameters,
  proposal,
} from "../ui/workbench/design/document.mjs";
import { project } from "../ui/workbench/design/projection.mjs";
import {
  review,
  inspect,
  candidate,
  entryFor,
  reverseGoal,
} from "../ui/workbench/design/review.mjs";
import { inspectSurfaces } from "../geometry/inspect.mjs";
import { nativePreview } from "./native-preview.mjs";
const send = async (_, body) =>
  JSON.parse(await nativePreview(process.cwd(), body));
const faces = (p) => p.triangles.map((t) => t.map((i) => p.vertices[i]));
const run = (view, c) =>
  inspectSurfaces(
    faces(view.world.get(c.id)),
    faces(view.world.get(c.other)),
    c,
  );
const options = { run, send };
const gap = {
  kind: "measure",
  id: "i2",
  other: "i3",
  purpose: "clearance",
  minimum: 70,
};
const move = (id, value) => ({ kind: "move", field: "x", id, value });
async function load(file = "ui/workbench/design/example.json") {
  const doc = await openDesign(readFileSync(file, "utf8"));
  return { doc, view: await project(doc.state, null, send) };
}
async function desk() {
  const { doc, view } = await load();
  return inspect(doc, view, gap, options);
}
test("candidate checks have isolated witnesses, margins and verified replay", async () => {
  const { doc, view, row } = await desk();
  const { next, p } = await candidate(doc, view, [move("i2", 10)], options);
  const after = entryFor(next, gap);
  assert.equal(after.report.result.distance_mm, 68);
  assert.equal(after.report.result.finding, "below minimum");
  assert.equal(row.report.result.distance_mm, 72);
  assert.equal(doc.log.observations.length, 1);
  const copy = await openDesign(JSON.stringify(next.log));
  const fresh = await project(copy.state, null, send);
  const resumed = await review(copy, fresh);
  assert.deepEqual(entryFor(resumed.doc, gap).report, after.report);
  const original = await restore(next, 1);
  assert.equal(
    entryFor((await review(original, view)).doc, gap).report.result.distance_mm,
    72,
  );
  const broken = structuredClone(next.log);
  broken.observations.at(-1).observation.result.distance_mm = 99;
  assert.ok(
    !entryFor(
      (await review(await openDesign(JSON.stringify(broken)), p)).doc,
      gap,
    ).report,
  );
  const swapped = structuredClone(p);
  swapped.world.get("i2").vertices[0][0]++;
  assert.ok(!entryFor((await review(next, swapped)).doc, gap).report);
  const timeout = await candidate(doc, view, [move("i2", 10)], {
    send,
    run() {
      throw Error("incomplete");
    },
  });
  assert.equal(entryFor(timeout.next, gap).error, "incomplete");
  assert.equal(entryFor(timeout.next, gap).report, undefined);
  const abort = new AbortController();
  await assert.rejects(
    candidate(doc, view, [move("i2", 10)], {
      send,
      signal: abort.signal,
      run() {
        abort.abort();
      },
    }),
    /abort/i,
  );
});
test("quantity, threshold and reversing the selected pair have different consequences", async () => {
  const { doc, view } = await desk();
  const noRun = {
    send,
    run() {
      throw Error("Unexpected search");
    },
  };
  const q = await candidate(
    doc,
    view,
    [{ kind: "inventory", id: "i2", field: "quantity", value: 3 }],
    noRun,
  );
  const reused = entryFor(q.next, gap).report;
  assert.equal(reused.reused_from.revision, doc.log.head);
  assert.equal(reused.reused_from.sha256, doc.log.observations[0].sha256);
  const stricter = await inspect(doc, view, { ...gap, minimum: 75 }, noRun);
  assert.equal(stricter.row.report.result.finding, "below minimum");
  assert.equal(stricter.row.report.result.examined, reused.result.examined);
  assert.equal(
    reverseGoal(doc.state, { ...gap, id: "i3", other: "i2" }),
    doc.state.checks[0],
  );
});
