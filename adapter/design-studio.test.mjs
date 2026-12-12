import test from "node:test";
import assert from "node:assert/strict";
import { mkdtemp, rm } from "node:fs/promises";
import {
  openDesign,
  restore,
  revise,
  continueDesign,
  occurrence,
} from "../ui/workbench/design/document.mjs";
import { EMPTY, STUDIO } from "../ui/workbench/design/objects.mjs";
import { project, activeSource } from "../ui/workbench/design/projection.mjs";
import { nativeDesignReview } from "./native-building.mjs";
import { candidate } from "../ui/workbench/design/review.mjs";
const origin = { x: 0, y: 0, z: 0 };
const box = {
  kind: "addBox",
  id: "i1",
  width: 100,
  depth: 60,
  height: 5,
  origin,
};
const cylinder = {
  kind: "addCylinder",
  id: "i2",
  diameter: 12,
  height: 30,
  origin: { x: 5, y: 5, z: 5 },
};
const step = (d, ...actions) => revise(d, actions, d.log.head);
test("a blank sheet has no native artifact and the first body can be undone, continued and recompiled", async (t) => {
  const root = await mkdtemp(process.cwd() + "/.moonmold-preview-");
  t.after(() => rm(root, { recursive: true, force: true }));
  const send = (_, body) => nativeDesignReview(root, body.source);
  const zero = await openDesign(EMPTY);
  const blank = await project(zero.state, null, () => assert.fail());
  assert.equal(blank.scene, null);
  const { next, p } = await candidate(zero, blank, [box], { send });
  assert.equal(p.world.size, 1);
  assert.equal(p.world.get("i1").local.volume_mm3, 30000);
  assert.deepEqual(await restore(next), zero);
  const revised = await step(next, cylinder);
  const saved = await continueDesign(revised);
  assert.equal(saved.log.schema, STUDIO);
  const copy = await openDesign(JSON.stringify(saved.log));
  const built = await project(copy.state, null, send);
  assert.equal(built.world.size, 2);
  assert.equal(built.lineage.physical_authority, false);
  await assert.rejects(
    openDesign(
      JSON.stringify({ ...copy.log, schema: "moonmold.editable-design.v4" }),
    ),
  );
});
test("duplicate and remove preserve identity, artwork, independent shapes and former dependencies", async () => {
  const pair = await step(await openDesign(EMPTY), box, cylinder);
  const scene = activeSource(pair.state);
  scene.objects.splice(1, 0, {
    ...scene.objects[0],
    id: "label",
    presentation_only: true,
  });
  scene.views[0].hide = ["box-1"];
  const imported = await openDesign(JSON.stringify(scene));
  const more = await step(
    imported,
    { kind: "duplicate", source: "i1", id: "i3", origin },
    { kind: "parameter", id: "i3", field: 0, value: 33 },
    { kind: "measure", id: "i1", other: "i3", purpose: "observe", minimum: 0 },
  );
  assert.equal(activeSource(more.state).objects[0].shape[2][1], 100);
  const fewer = await step(more, { kind: "removeObject", id: "i1" });
  const out = activeSource(fewer.state);
  assert.deepEqual(out.objects[0], scene.objects[1]);
  assert.deepEqual(out.views[0].hide, []);
  assert.equal(fewer.state.detached.length, 1);
  assert.equal(fewer.state.checks.length, 0);
  assert.deepEqual(fewer.state.ids, ["i2", "i3"]);
  assert.deepEqual(await restore(fewer, 1), more);
  assert.deepEqual(await openDesign(JSON.stringify(fewer.log)), fewer);
  for (const action of [
    { ...box, id: "i4", width: 0 },
    { ...box, id: "i4", script: "x" },
    { ...box, id: "i1" },
    { kind: "duplicate", source: "i1", id: "i4", origin },
  ])
    await assert.rejects(step(fewer, action));
});

import {
  body,
  coordinates,
  edits,
  hits,
  resize,
  faceGap,
} from "../ui/workbench/design/direct.mjs";
import { OrbitCamera } from "../ui/workbench/solid-viewer.mjs";
test("dragging each box face anchors the opposite one and cylinder diameters remain paired", async () => {
  const scene = await step(await openDesign(EMPTY), box, cylinder);
  const model = body(scene.state, "i1");
  for (const [k, name] of ["width", "depth", "height"].entries())
    for (const sign of [-1, 1]) {
      const drag = resize(model, k, sign, sign * 2.44, 0.1);
      const actions = edits(scene.state, "i1", "resize", drag);
      const after = await step(scene, ...actions);
      assert.equal(actions.length, sign < 0 ? 2 : 1);
      const result = body(after.state, "i1");
      assert.equal(result[name], model[name] + 2.4);
      assert.equal(result.origin["xyz"[k]], sign < 0 ? -2.4 : 0);
      assert.deepEqual(await restore(after, 1), scene);
    }
  const circle = body(scene.state, "i2");
  const adjusted = await step(
    scene,
    ...edits(scene.state, "i2", "resize", resize(circle, 0, 1, 3, 1)),
  );
  assert.deepEqual(body(adjusted.state, "i2"), { ...circle, diameter: 18 });
});
test("perspective projection and picking agree in the original frame, with pan, zoom and occlusion", () => {
  const camera = new OrbitCamera();
  camera.orbit(37, -22);
  camera.zoom(-32);
  camera.move(25, 30, 500);
  const f = coordinates(camera, { center: [40, 20, 8], span: 100 }, 700, 500);
  const point = [50, 20, 5],
    pixel = f.screen(point);
  const restored = f.plane(pixel, 5);
  assert.ok(restored.every((v, i) => Math.abs(v - point[i]) < 1e-5));
  const end = f.screen([50, 20, 12]);
  assert.ok(Math.abs(f.along(end, point, 2) - 7) < 1e-5);
  const triangle = (depth) => ({
    vertices: [
      [10, -30, depth],
      [90, -30, depth],
      [50, 70, depth],
    ],
    triangles: [[0, 1, 2]],
  });
  const world = new Map([
    ["i1", triangle(0)],
    ["i2", triangle(5)],
  ]);
  assert.deepEqual(
    hits(world, ["i1", "i2"], f, pixel).map((h) => h.id),
    ["i2", "i1"],
  );
  assert.equal(hits(world, ["i1"], f, pixel)[0].id, "i1");
});
test("face gaps only bind opposing detailed box faces in their actual common footprint", async (t) => {
  const root = await mkdtemp(process.cwd() + "/.moonmold-preview-");
  t.after(() => rm(root, { recursive: true, force: true }));
  const doc = await step(await openDesign(EMPTY), box, {
    ...box,
    id: "i2",
    origin: { x: 105, y: 4, z: 0 },
  });
  const { world } = await project(doc.state, null, (_, input) =>
    nativeDesignReview(root, input.source),
  );
  const face = (id, x) => ({
    id,
    face: world
      .get(id)
      .triangles.find((t) =>
        t.every((i) => world.get(id).vertices[i][0] === x),
      ),
  });
  const a = face("i1", 100),
    b = face("i2", 105);
  assert.deepEqual(faceGap(doc.state, world, b, a).footprint, [4, 0, 60, 5]);
  assert.equal(faceGap(doc.state, world, a, face("i2", 205)), undefined);
  doc.state.roles.i2 = "envelope";
  assert.equal(faceGap(doc.state, world, a, b), undefined);
});
