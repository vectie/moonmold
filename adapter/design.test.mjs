import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { composeReferenceLayout } from "./reference-layout.mjs";
import { nativePreview } from "./native-preview.mjs";
import { extrudeReferenceProfile } from "./reference-extrusion.mjs";
import {
  openDesign,
  revise,
  restore,
  occurrence,
  impacts,
  proposal,
  affectedChecks,
} from "../ui/workbench/design/document.mjs";
import {
  project,
  activeSource,
  recipe,
  inspectionReport,
} from "../ui/workbench/design/projection.mjs";
import { inspectSurfaces } from "../geometry/inspect.mjs";

const input = readFileSync("ui/workbench/design/example.json", "utf8");
const send = async (url, body) =>
  url.endsWith("/compose")
    ? composeReferenceLayout(body)
    : url.endsWith("/extrude")
      ? extrudeReferenceProfile(body)
      : JSON.parse(await nativePreview(process.cwd(), body));
const edit = (doc, ...actions) => revise(doc, actions, doc.log.head);
const step = (kind, id, field, value) => ({ kind, id, field, value });
const faces = (part) =>
  part.triangles.map((f) => f.map((i) => part.vertices[i]));

test("stable occurrences, definition versus placement, source recovery and invalidation", async () => {
  const base = await openDesign(input);
  const withBOM = await openDesign("\uFEFF" + input);
  assert.notEqual(withBOM.log.head, base.log.head);
  assert.equal((await restore(withBOM)).log.source, "\uFEFF" + input);
  const next = await edit(
    base,
    step("move", "i2", "z", 1),
    step("reorder", "i2", "position", 3),
  );
  assert.equal(occurrence(next.state, "i2").frame.origin.z, 1);
  assert.equal(occurrence(next.state, "i3").frame.origin.z, 0);
  assert.equal(next.state.ids[3], "i2");
  assert.deepEqual(
    impacts(base.state, next.state).map((x) => x.change),
    ["placement", "order"],
  );
  const changed = await edit(next, step("parameter", "i3", 2, 30));
  assert.deepEqual(impacts(next.state, changed.state)[0].ids, ["i3", "i2"]);
  assert.deepEqual(await openDesign(JSON.stringify(changed.log)), changed);
  assert.deepEqual(await restore(changed, 1), next);
  assert.deepEqual(await restore(changed), base);
  assert.equal(changed.log.source, input);
  await assert.rejects(revise(next, [], base.log.head), /Stale/);
  await assert.rejects(
    edit(next, step("parameter", "i3", "toString", 1)),
    /parameter/,
  );
  await assert.rejects(edit(next, step("move", "i3", "__proto__", 1)), /range/);
  for (const mutate of [
    (x) => (x.changes[0].parent = "bad"),
    (x) => (x.source += " "),
    (x) => (x.changes[0].actions[0].value = 8),
    (x) => (x.head = "bad"),
    (x) => (x.construction_release = true),
  ]) {
    const log = structuredClone(changed.log);
    mutate(log);
    await assert.rejects(openDesign(JSON.stringify(log)), /mismatch/);
  }
  await assert.rejects(
    openDesign(JSON.stringify(base.state.request.assembly)),
    /3 unresolved/,
  );
});
test("profile keeps both editable dimensions and local placement through a restart", async () => {
  const base = await openDesign(
    readFileSync("fixtures/reference-extrusion.profile.json", "utf8"),
  );
  const next = await edit(
    base,
    step("move", "i1", "x", 3),
    step("parameter", "i1", 0, 12),
  );
  const copy = await openDesign(JSON.stringify(next.log));
  assert.equal(activeSource(copy.state).height, 12);
  const view = await project(copy.state, null, send);
  assert.equal(Math.max(...view.scene.vertices.map((v) => v[2])), 12);
  assert.equal(Math.min(...view.scene.vertices.map((v) => v[0])), 3);
  assert.equal((await restore(copy)).state.profile.height, 8);
});
test("native geometry reuses unchanged definitions and measures only placed geometry", async () => {
  const base = await openDesign(input);
  const p = await project(base.state, null, send);
  assert.equal(p.scene.parts.length, 4);
  assert.ok(p.scene.vertices.flat().every(Number.isFinite));
  const moved = await edit(base, step("move", "i2", "x", 8));
  const m = await project(moved.state, p, send);
  assert.deepEqual(m.requested, []);
  assert.equal(p.world.get("i3"), m.world.get("i3"));
  assert.notEqual(p.world.get("i2"), m.world.get("i2"));
  const inv = await edit(
    moved,
    step("inventory", "i2", "quantity", 3),
    step("inventory", "i2", "density_kg_per_mm3", 0.000002),
  );
  const v = await project(inv.state, m, send);
  assert.equal(v.scene, m.scene);
  assert.deepEqual(
    impacts(moved.state, inv.state).map((x) => x.change),
    ["quantity", "density"],
  );
  const changed = await edit(inv, step("parameter", "i2", 0, 9));
  const c = await project(changed.state, v, send);
  assert.deepEqual(c.requested, ["leg"]);
  const check = {
    kind: "measure",
    id: "i2",
    other: "i3",
    purpose: "clearance",
    minimum: 65,
  };
  const inspection = await edit(changed, check);
  const result = inspectSurfaces(
    faces(c.world.get("i2")),
    faces(c.world.get("i3")),
    check,
  );
  assert.equal(result.distance_mm, 69);
  assert.equal(result.relation, "separated");
  const report = await inspectionReport(inspection, c, check, result);
  assert.equal(report.revision, inspection.log.head);
  assert.match(report.inputs[0].mesh_sha256, /^[0-9a-f]{64}$/);
  assert.equal(
    report.inputs[0].definition_sha256,
    report.inputs[1].definition_sha256,
  );
  assert.notEqual(report.inputs[0].mesh_sha256, report.inputs[1].mesh_sha256);
  assert.equal(report.physical_authority, false);
  assert.deepEqual(
    (await openDesign(JSON.stringify(inspection.log))).state.checks,
    [check],
  );
  const single = await openDesign(
    JSON.stringify(recipe(base.state.request.parts[1])),
  );
  assert.equal((await project(single.state, null, send)).scene.parts.length, 1);
});
if (process.env.MOONMOLD_ASSEMBLY_TRIAL === "1")
  for (const [file, count] of [
    ["aqua", 15],
    ["t1.request", 171],
  ]) {
    test("local native assembly " + file, async () => {
      const doc = await openDesign(
        readFileSync(".tmp/" + file + ".json", "utf8"),
      );
      const p = await project(doc.state, null, send);
      console.log(file, p.local.size, p.scene.triangles.length);
      assert.equal(p.scene.parts.length, count);
      if (count > 32) {
        assert.equal(p.requested.length, 0);
        const selected = await project(doc.state, p, send, ["i1"]);
        assert.equal(selected.requested.length, 1);
        assert.ok(!selected.world.get("i1").local.overview);
        assert.ok(selected.world.get("i2").local.overview);
        console.log(
          "detail triangles",
          selected.world.get("i1").triangles.length,
        );
      }
      assert.ok(p.scene.vertices.every((v) => v.every(Number.isFinite)));
    });
  }
test("proposals bind the displayed occurrence and require a new check only for spatial changes", async () => {
  const doc = await openDesign(input);
  const checked = await edit(doc, {
    kind: "measure",
    id: "i1",
    other: "i3",
    purpose: "contact",
    minimum: 0,
  });
  const msg = {
    schema: "moonmold.design-proposal.v1",
    parent: checked.log.head,
    actions: [step("move", "i3", "x", 5)],
  };
  const json = JSON.stringify(msg);
  assert.throws(() => proposal(json, doc, "i3"), /Stale/);
  assert.throws(() => proposal(json, checked, "i1"), /instance/);
  const changed = await edit(checked, ...proposal(json, checked, "i3"));
  const count = (other) =>
    affectedChecks(checked.state, impacts(checked.state, other.state)).length;
  assert.equal(count(changed), 1);
  assert.equal(
    count(await edit(checked, step("inventory", "i3", "quantity", 4))),
    0,
  );
  assert.equal(count(await edit(checked, step("move", "i2", "x", 5))), 0);
  assert.equal(count(await edit(checked, step("parameter", "i2", 2, 30))), 1);
  assert.throws(
    () =>
      proposal(
        JSON.stringify({ ...msg, actions: [...msg.actions, ...msg.actions] }),
        checked,
        "i3",
      ),
    /Duplicate/,
  );
});
test("reference branches retain embedded bytes and recompose through the reference reader", async () => {
  const base = await openDesign(
    readFileSync("fixtures/reference-separation.layout.json", "utf8"),
  );
  const start = await project(base.state, null, send);
  const moved = await edit(base, step("move", "i2", "z", 10));
  const copy = await openDesign(JSON.stringify(moved.log));
  const p = await project(copy.state, start, send);
  assert.equal(p.world.get("i1"), start.world.get("i1"));
  const report = inspectSurfaces(
    faces(p.world.get("i1")),
    faces(p.world.get("i2")),
    { purpose: "observe" },
  );
  assert.equal(report.distance_mm, 10);
  assert.equal(report.relation, "unknown");
  const observation = await inspectionReport(
    copy,
    p,
    { id: "i1", other: "i2" },
    report,
  );
  assert.match(observation.inputs[0].reference_sha256, /^[0-9a-f]{64}$/);
  assert.ok(Array.isArray(observation.inputs[0].losses));
  assert.deepEqual(
    activeSource(copy.state).instances[1].source,
    activeSource(base.state).instances[1].source,
  );
});

test("overviews never become evidence, focused surfaces use the original geometry", async () => {
  const request = JSON.parse(input);
  while (request.assembly.instances.length < 33)
    request.assembly.instances.push(request.assembly.instances[1]);
  const doc = await openDesign(JSON.stringify(request));
  const p = await project(doc.state, null, send);
  assert.equal(p.large, true);
  assert.equal(p.local.size, 0);
  const check = {
    kind: "measure",
    id: "i2",
    other: "i3",
    purpose: "observe",
    minimum: 0,
  };
  await assert.rejects(
    inspectionReport(doc, p, check, {}),
    /Load original geometry/,
  );
  const detail = await project(doc.state, p, send, [check.id, check.other]);
  assert.deepEqual(detail.requested, ["leg"]);
  assert.ok(detail.world.get("i5").local.overview);
  assert.equal(detail.world.get("i2").local, detail.world.get("i3").local);
  const result = inspectSurfaces(
    faces(detail.world.get("i2")),
    faces(detail.world.get("i3")),
    check,
  );
  assert.equal(result.distance_mm, 72);
});
