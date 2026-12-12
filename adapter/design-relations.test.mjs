import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import {
  openDesign,
  revise,
  restore,
  continueDesign,
  occurrence,
  digest,
} from "../ui/workbench/design/document.mjs";
import {
  review,
  candidate,
  inspect,
  entryFor,
} from "../ui/workbench/design/review.mjs";
import { project } from "../ui/workbench/design/projection.mjs";
import { nativePreview } from "./native-preview.mjs";
import { inspectSurfaces, interpret } from "../geometry/inspect.mjs";
import { POLICY, criterion, ticks } from "../geometry/criteria.mjs";
const send = async (_, body) =>
  JSON.parse(await nativePreview(process.cwd(), body));
const faces = (p) => p.triangles.map((t) => t.map((i) => p.vertices[i]));
const run = (v, c) =>
  inspectSurfaces(faces(v.world.get(c.id)), faces(v.world.get(c.other)), c);
const options = { send, run };
const move = (id, value, field = "x") => ({ kind: "move", id, field, value });
async function open(file = "ui/workbench/design/example.json") {
  const doc = await openDesign(readFileSync(file, "utf8"));
  return { doc, view: await project(doc.state, null, send) };
}
const datum = (id, level) => ({
  kind: "datum",
  id,
  level,
  axis: "z",
  name: id,
  extent: [-12, -12, 12, 12],
});
async function verifyPlanes({ doc, view }, id, other) {
  const base = await candidate(
    doc,
    view,
    [
      datum(id, 11.5),
      datum(other, 14.6),
      { kind: "role", id: other, value: "outline" },
    ],
    options,
  );
  const check = {
    kind: "axisGap",
    id,
    other,
    basis: "nominal",
    axis: "z",
    footprint: [-10, -10, 10, 10],
    name: "LCD",
    purpose: "clearance",
    minimum: 3.1,
  };
  const initial = await inspect(base.next, base.p, check, options);
  assert.equal(initial.row.report.result.distance_mm, 3.1);
  assert.equal(initial.row.report.result.finding, "meets minimum");
  const both = await candidate(
    initial.doc,
    initial.view,
    [id, other].map((key) =>
      move(key, occurrence(doc.state, key).frame.origin.z + 1.5, "z"),
    ),
    options,
  );
  const copy = await review(
    await openDesign(JSON.stringify(both.next.log)),
    both.p,
  );
  const result = entryFor(copy.doc, check).report;
  assert.equal(result.policy, POLICY);
  assert.deepEqual(
    result.result.planes.map((x) => x.level),
    [13, 16.1],
  );
  assert.equal(result.result.distance_mm, 3.1);
  assert.equal(result.result.assessment.margin, 0);
  for (const minimum of [3.0999, 3.1001, 3.3]) {
    const { row } = await inspect(
      copy.doc,
      both.p,
      { ...check, minimum },
      options,
    );
    assert.equal(
      row.report.result.finding,
      minimum > 3.1 ? "below minimum" : "meets minimum",
    );
  }
  const old = structuredClone(initial.doc.log);
  const entry = old.observations[0];
  entry.observation.policy = "placed-binary64-bvh-v1";
  entry.observation.result.finding = "below minimum";
  entry.sha256 = await digest(JSON.stringify(entry.observation));
  const historic = await review(await openDesign(JSON.stringify(old)), base.p);
  assert.equal(
    historic.doc.log.observations[0].observation.result.finding,
    "below minimum",
  );
  assert.equal(entryFor(historic.doc, check).report, undefined);
}
test("declared decimal comparisons survive translation, source recovery and explicit remeasurement", async () =>
  verifyPlanes(await open(), "i2", "i3"));
if (process.env.MOONMOLD_ASSEMBLY_TRIAL === "1")
  test("Aqua R03 translation leaves the illustrative nominal gap at 3.10 mm", async () =>
    verifyPlanes(await open(".tmp/aqua.json"), "i5", "i15"));
test("numeric ambiguity is separate from lower, upper and preferred limits", () => {
  const c = {
    kind: "range",
    purpose: "clearance",
    minimum: 3.1,
    maximum: 4.1,
    preferred: 4,
  };
  assert.throws(() => ticks(1.00000000001));
  for (const bound of [3.1, 4.1]) {
    const r = interpret(
      {
        distance_mm: bound,
        relation: "unknown",
        a: { point: [1, 2, 3] },
        b: { point: [1, 2, 3 + bound] },
      },
      c,
    );
    assert.equal(r.assessment.status, "uncertain");
    assert.equal(criterion(c, bound).status, "within");
  }
  assert.equal(criterion(c, 4.10000001, 1e-13).status, "above");
  assert.equal(criterion(c, 3.09999999, 1e-13).status, "below");
});
