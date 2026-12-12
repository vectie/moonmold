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
const axisGoal = (id, other, basis, axis, footprint) => ({
  kind: "axisGap",
  name: "Clear span",
  id,
  other,
  basis,
  axis,
  footprint,
  purpose: "clearance",
  minimum: 3.3,
});
const datum = (id, name, level, extent) => ({
  kind: "datum",
  id,
  name,
  axis: "z",
  level,
  extent,
});
const role = (id, value) => ({ kind: "role", id, value });
test("ordered gaps require two supported faces over the entire footprint", async () => {
  const { doc, view } = await desk();
  const c = axisGoal("i2", "i3", "boxes", "x", [6, 1, 53, 23]);
  const measured = await inspect(doc, view, c, options);
  assert.equal(measured.row.report.result.distance_mm, 72);
  assert.equal(measured.doc.state.checks.length, 2);
  const cropped = await candidate(
    measured.doc,
    view,
    [role("i3", "section")],
    options,
  );
  assert.match(entryFor(cropped.next, c).error, /Full model/);
  assert.equal(entryFor(cropped.next, gap).report.result.distance_mm, 72);
  const outside = await inspect(
    doc,
    view,
    { ...c, footprint: [6, 1, 57, 23] },
    options,
  );
  assert.match(outside.row.error, /coverage/);
  const flip = await inspect(
    doc,
    view,
    { ...gap, id: "i3", other: "i2", minimum: 74 },
    { ...options, replaceReverse: true },
  );
  assert.equal(flip.doc.state.checks.length, 1);
  assert.equal(flip.row.report.result.finding, "below minimum");
});
test("explicit nominal planes follow translation and expire on shape edits", async () => {
  const { doc, view } = await load();
  const rect = [10, 10, 15, 30];
  const bound = await candidate(
    doc,
    view,
    [
      role("i3", "outline"),
      datum("i2", "A", 11.5, rect),
      datum("i3", "B", 14.6, rect),
    ],
    options,
  );
  const c = axisGoal("i2", "i3", "nominal", "z", rect);
  const result = await inspect(bound.next, bound.p, c, options);
  assert.ok(Math.abs(result.row.report.result.distance_mm - 3.1) < 1e-10);
  const moved = await candidate(
    result.doc,
    bound.p,
    [{ ...move("i3", 1), field: "z" }],
    options,
  );
  assert.ok(
    Math.abs(entryFor(moved.next, c).report.result.distance_mm - 4.1) < 1e-10,
  );
  const shape = await candidate(
    result.doc,
    bound.p,
    [{ id: "i2", kind: "parameter", field: 0, value: 9 }],
    options,
  );
  assert.match(entryFor(shape.next, c).error, /Missing nominal/);
  const copy = await openDesign(JSON.stringify(moved.next.log));
  assert.deepEqual(
    entryFor((await review(copy, moved.p)).doc, c).report.result,
    entryFor(moved.next, c).report.result,
  );
});
if (process.env.MOONMOLD_ASSEMBLY_TRIAL === "1")
  test("Aqua outline, section and declared planes answer different questions", async () => {
    for (const [file, id, other, use, d] of [
      ["aqua", "i5", "i15", "outline", 3.6100554012],
      ["aqua-section", "i4", "i5", "section", 3.1],
    ]) {
      const { doc, view } = await load(".tmp/" + file + ".json");
      const footprint = [-10, -10, 10, 10];
      const bound = await candidate(doc, view, [role(other, use)], options);
      const surface = await inspect(
        bound.next,
        bound.p,
        { ...gap, id, other, minimum: 3.3 },
        options,
      );
      assert.ok(Math.abs(surface.row.report.result.distance_mm - d) < 1e-8);
      const c = axisGoal(id, other, "boxes", "z", footprint);
      assert.ok((await inspect(bound.next, bound.p, c, options)).row.error);
      if (use === "outline") {
        const declared = await candidate(
          bound.next,
          bound.p,
          [
            datum(id, "LCD top", 11.5, [-12.5, -22.5, 12.5, 22.5]),
            datum(other, "Seat", 14.6, [-25, -25, 25, 25]),
          ],
          options,
        );
        const nominal = await inspect(
          declared.next,
          declared.p,
          { ...c, basis: "nominal" },
          options,
        );
        assert.equal(nominal.row.report.result.finding, "below minimum");
        assert.ok(Math.abs(nominal.row.report.result.distance_mm - 3.1) < 1e-8);
      }
    }
  });
const alias = (id, field, value) => ({ kind: "feature", id, field, value });
const variant = (id, value) => ({ kind: "variant", id, value });
const parameter = (id, field, value) => ({
  kind: "parameter",
  id,
  field,
  value,
});
test("author labels stay bound to the source and a variant splits inventory once", async () => {
  const { doc, view } = await desk();
  const local = await candidate(
    doc,
    view,
    [
      alias("i2", 0, "Leg width"),
      variant("i2", "left-leg"),
      parameter("i2", 0, 9),
    ],
    options,
  );
  const copy = await openDesign(JSON.stringify(local.next.log));
  const defs = definitions(copy.state);
  assert.equal(defs.get("leg").quantity, 1);
  assert.equal(defs.get("leg").shape[1], 8);
  assert.equal(defs.get("left-leg").quantity, 1);
  assert.equal(defs.get("left-leg").shape[1], 9);
  assert.equal(occurrence(copy.state, "i2").part, "left-leg");
  assert.equal(copy.state.features.length, 2);
  assert.equal(copy.state.features[1].name, "Leg width");
  assert.equal(entryFor(local.next, gap).report.result.distance_mm, 71);
  assert.equal((await load()).doc.state.features.length, 0);
  await assert.rejects(
    revise(doc, [variant("i2", "leg")], doc.log.head),
    /identifier/,
  );
});
if (process.env.MOONMOLD_ASSEMBLY_TRIAL === "1")
  test("T1 shared W-SUPPORT and an isolated local branch", async () => {
    const { doc, view } = await load(".tmp/t1.request.json");
    const ids = doc.state.ids.filter(
      (id) => occurrence(doc.state, id).part === "W-SUPPORT",
    );
    assert.equal(ids.length, 4);
    const [id] = ids,
      fields = parameters(doc.state, definitions(doc.state).get("W-SUPPORT"));
    assert.equal(fields.length, 1024);
    const shared = await candidate(
      doc,
      view,
      [alias(id, 2, "Cylinder height"), parameter(id, 2, 4.01)],
      options,
    );
    assert.equal(shared.next.state.features[0].unit, "mm");
    assert.deepEqual(shared.p.requested, ["W-SUPPORT"]);
    const local = await candidate(
      shared.next,
      shared.p,
      [variant(id, "W-local"), parameter(id, 2, 4)],
      options,
    );
    assert.equal(definitions(local.next.state).get("W-SUPPORT").quantity, 3);
    for (const other of ids.slice(1)) {
      const def = definitions(local.next.state).get(
        occurrence(local.next.state, other).part,
      );
      assert.equal(parameters(local.next.state, def)[2].value, 4.01);
    }
  });
