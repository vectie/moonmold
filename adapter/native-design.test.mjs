import assert from "node:assert/strict";
import { mkdtemp, readFile, readdir, rm } from "node:fs/promises";
import { join } from "node:path";
import { tmpdir } from "node:os";
import test from "node:test";
import { createOperatorServer } from "./operator-server.mjs";
import { compileNativeScene, nativeDesignReview } from "./native-building.mjs";
import { openDesign, revise, restore, parameters } from "../ui/workbench/design/document.mjs";
import { activeSource, project } from "../ui/workbench/design/projection.mjs";

async function fixture(t) {
  const workspace = await mkdtemp(join(tmpdir(), "native-design-"));
  t.after(() => rm(workspace, {recursive:true, force:true}));
  const text = await readFile("fixtures/primitive-pair.json", "utf8");
  return { text, workspace };
}

test("workbench native route checks the exact envelope and only emits temporary review files", async t => {
  const { text, workspace } = await fixture(t);
  const server = createOperatorServer({workspaceRoot:workspace});
  await new Promise(resolve => server.listen(0, "127.0.0.1", resolve));
  t.after(() => new Promise(resolve => server.close(resolve)));
  const url = "http://127.0.0.1:" + server.address().port + "/api/design/native";
  const send = async input => fetch(url, { method:"POST", headers:{"content-type":"application/json"}, body:JSON.stringify(input) });
  const source = JSON.parse(text);
  for (const body of [{}, {source, outputRoot:"external"}, {source:{...source, script:"extra"}}])
    assert.equal((await send(body)).status, 400);
  const response = await send({source});
  assert.equal(response.status, 200);
  const pack = await response.json();
  const proof = JSON.parse(Buffer.from(pack.files["native-evidence.json"].data, "base64"));
  assert.equal(proof.evidenceClass, "native-cad");
  assert.equal(proof.blenderEvidence, false);
  assert.equal(proof.inputDigest, pack.input_digest);
  assert.equal(pack.physical_authority, false);
  const doc = await openDesign(text);
  pack.files["model.stl"].data = "QQ==";
  await assert.rejects(project(doc.state, null, async () => pack), /digest mismatch/);
  assert.deepEqual(await readdir(workspace), []);
});

test("building edits retain exact source and change radius and placement without inventing mass", async t => {
  const { text, workspace } = await fixture(t);
  const doc = await openDesign("\uFEFF" + text);
  assert.deepEqual(activeSource(doc.state), JSON.parse(text));
  const next = await revise(doc, [
    {kind:"move", id:"i1", field:"x", value:1200},
    {kind:"parameter", id:"i2", field:0, value:320},
  ], doc.log.head);
  const updated = activeSource(next.state);
  assert.equal(updated.components[0].position.xMm, 1200);
  assert.equal(updated.components[1].dimensions.radiusMm, 320);
  assert.deepEqual(updated.unknowns, JSON.parse(text).unknowns);
  assert.equal(next.state.request.parts[0].density_kg_per_mm3, undefined);
  const send = (path, input) => nativeDesignReview(workspace, input.source);
  const p = await project(next.state, null, send);
  const vertices = p.world.get("i1").vertices;
  assert.equal(Math.min(...vertices.map(v => v[0])), 200);
  assert.equal(Math.max(...vertices.map(v => v[0])), 2200);
  assert.deepEqual(await restore(next), doc);
  assert.deepEqual(await openDesign(JSON.stringify(next.log)), next);
  assert.deepEqual(await readdir(workspace), []);
});

test("scene reorders and moves keep artwork out of interactive geometry and preserve the scene source", async t => {
  const {text, workspace} = await fixture(t);
  const scene = compileNativeScene(JSON.parse(text));
  scene.objects.splice(1,0,{...scene.objects[0], id:"mark", presentation_only:true});
  const original = await openDesign(JSON.stringify(scene));
  assert.deepEqual(activeSource(original.state), scene);
  assert.equal(original.state.ids.length,2);
  const first = original.state.request.parts[0];
  assert.equal(parameters(original.state, first)[0].label,"Box · Width");
  const next = await revise(original, [
    {kind:"move", id:"i1", field:"z", value:100},
    {kind:"parameter", id:"i1", field:0, value:1250},
    {kind:"reorder", id:"i1", field:"position", value:1},
  ], original.log.head);
  const current = activeSource(next.state);
  assert.deepEqual(current.objects[1], scene.objects[1]);
  assert.equal(current.objects[2].shape[1].z, 100);
  assert.equal(current.objects[2].shape[2][1], 1250);
  const p = await project(next.state, null, (_, input) => nativeDesignReview(workspace, input.source));
  assert.equal(p.world.get("i1").local.file, "part-2.stl");
  assert.equal(p.files.has("part-1.stl"), false);
  assert.equal(p.files.has("render.png"), true);
  assert.equal(p.files.has("native-evidence.json"), false);
  assert.equal(p.scene.parts.length,2);
  assert.equal(Math.min(...p.world.get("i1").vertices.map(v => v[2])), 100);
  assert.deepEqual(await restore(next), original);
  assert.deepEqual(await readdir(workspace), []);
});
