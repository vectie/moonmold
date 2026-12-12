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
