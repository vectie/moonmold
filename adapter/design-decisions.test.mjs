import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import {
  openDesign,
  revise,
  restore,
} from "../ui/workbench/design/document.mjs";
import {
  review,
  candidate,
  inspect,
  entryFor,
} from "../ui/workbench/design/review.mjs";
import { project } from "../ui/workbench/design/projection.mjs";
import { nativePreview } from "./native-preview.mjs";
import { inspectSurfaces } from "../geometry/inspect.mjs";
const send = async (_, body) =>
  JSON.parse(await nativePreview(process.cwd(), body));
const faces = (p) => p.triangles.map((t) => t.map((i) => p.vertices[i]));
const run = (v, c) =>
  inspectSurfaces(faces(v.world.get(c.id)), faces(v.world.get(c.other)), c);
const options = { send, run };
const source = readFileSync("ui/workbench/design/example.json", "utf8");
const goal = {
  kind: "measure",
  id: "i2",
  other: "i3",
  purpose: "clearance",
  minimum: 70,
};
const move = { kind: "move", id: "i2", field: "x", value: 10 };
async function desk() {
  const doc = await openDesign(source);
  return inspect(doc, await project(doc.state, null, send), goal, options);
}
test("ad hoc observations keep either orientation of a saved goal, explicit retirement is reversible", async () => {
  const { doc, view } = await desk();
  const observe = { ...goal, purpose: "observe", minimum: 0 };
  for (const check of [observe, { ...observe, id: "i3", other: "i2" }]) {
    const measured = await inspect(doc, view, check, options);
    assert.equal(measured.doc.log.head, doc.log.head);
    assert.deepEqual(measured.row.check, goal);
    const { next, p } = await candidate(measured.doc, view, [move], options);
    const saved = (await review(await openDesign(JSON.stringify(next.log)), p))
      .doc;
    assert.equal(entryFor(saved, goal).report.result.finding, "below minimum");
    const retired = await inspect(
      saved,
      p,
      { kind: "retire", id: "i2", other: "i3" },
      options,
    );
    assert.equal(retired.doc.state.checks.length, 0);
    assert.deepEqual((await restore(retired.doc, 2)).state.checks, [goal]);
  }
  // A previous journal that explicitly replaced the minimum must replay literally.
  const old = await revise(doc, [observe], doc.log.head);
  assert.deepEqual((await openDesign(JSON.stringify(old.log))).state.checks, [
    observe,
  ]);
});

test("old and new bounds suggest the deck neighbours, tracking is opt-in and uses detailed surfaces", async () => {
  const { doc, view } = await desk();
  const lift = { kind: "move", id: "i1", field: "z", value: 29 };
  const result = await candidate(doc, view, [lift], options);
  assert.equal(result.targets.length, 0);
  assert.deepEqual(result.coverage.uncovered, ["i1"]);
  assert.deepEqual(
    result.coverage.hints.map((h) => [h.other, h.was, h.now]),
    [
      ["i2", true, false],
      ["i3", true, false],
    ],
  );
  const tracked = await candidate(
    doc,
    view,
    [
      lift,
      ...result.coverage.hints.map(({ id, other }) => ({
        kind: "measure",
        id,
        other,
        purpose: "contact",
        minimum: 0,
      })),
    ],
    options,
  );
  assert.deepEqual(
    tracked.before.map((r) => r.report.result.distance_mm),
    [0, 0],
  );
  assert.deepEqual(
    tracked.targets.map(
      (c) => entryFor(tracked.next, c).report.result.distance_mm,
    ),
    [5, 5],
  );
  assert.equal(tracked.coverage.hints.length, 0);
  assert.equal(doc.state.checks.length, 1);
  const lowered = await candidate(
    result.next,
    result.p,
    [{ ...lift, value: 24 }],
    options,
  );
  assert.ok(lowered.coverage.hints.every((h) => !h.was && h.now));
});
