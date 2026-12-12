import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { mkdir, mkdtemp, readFile, rm, writeFile } from "node:fs/promises";
import path from "node:path";
import { fileURLToPath } from "node:url";
import test from "node:test";
import { attestFlow, executeFlow } from "./flow.mjs";
import { artifactDigest, jsonAt } from "./native-store.mjs";
import { createMcpHandler } from "./mcp.mjs";
import { compileNativeScene, runNativeBuilding } from "./native-building.mjs";
import { importReferenceMesh } from "./reference-mesh.mjs";

const root = fileURLToPath(new URL("../", import.meta.url));
const fixture = async name => JSON.parse(await readFile(path.join(root, "fixtures", name + ".json")));

async function workspaceFor(t, name) {
  await mkdir(path.join(root, ".tmp"), {recursive:true});
  const workspace = await mkdtemp(path.join(root, ".tmp/native-building-"));
  t.after(() => rm(workspace, {recursive:true, force:true}));
  await mkdir(path.join(workspace, "inputs"));
  await writeFile(path.join(workspace, "inputs/plan.json"), JSON.stringify(await fixture(name)));
  return workspace;
}

test("native plan compiler preserves the primitive schema and supplied dimensions", async () => {
  const plan = await fixture("primitive-pair");
  const scene = compileNativeScene(plan);
  assert.deepEqual(scene.objects[0].shape[2], ["Box", 2000, 1200, 500]);
  assert.throws(() => compileNativeScene({...plan, script:"unsupported"}));
  plan.components[0].dimensions.widthMm = -1;
  assert.throws(() => compileNativeScene(plan));
  const photo = await fixture("city-hall-image-referenced");
  assert.equal(compileNativeScene(photo).objects.length, 7);
  const bad = structuredClone(photo);
  bad.referenceBundle.script = "unsupported";
  assert.throws(() => compileNativeScene(bad));
  const unrelated = structuredClone(photo);
  unrelated.referenceProvenance[0].source = "moonsuite-input://../outside";
  assert.throws(() => compileNativeScene(unrelated));
  photo.scaleEvidence.derivedFromPixels = true;
  assert.throws(() => compileNativeScene(photo));
});

test("ordinary build defaults to native evidence and reference output requires an explicit command", async t => {
  const workspace = await workspaceFor(t, "primitive-pair");
  const build = (command, output) => JSON.parse(execFileSync(process.execPath, [
    path.join(root, "bin/moonmold.mjs"), command, "--workspace-root", workspace,
    "--input", path.join(workspace, "inputs/plan.json"),
    "--output", path.join(workspace, output),
  ], {encoding:"utf8"}));
  const receipt = build("build", "default");
  assert.equal(receipt.evidenceClass, "native-cad");
  assert.ok(receipt.outputs.includes("model.3mf"));
  assert.equal(receipt.outputs.includes("model.blend"), false);
  assert.equal(build("native-build", "default").outcome, "idempotent-no-op");
  const reference = build("reference-build", "fixture");
  assert.equal(reference.accepted, true);
  assert.equal(reference.procedureId, "parametric-building-from-explicit-spatial-intent-v1");
});

test("native GLB and STL reopen as matching Z-up mm assemblies and immutable replay checks bytes", async t => {
  const workspaceRoot = await workspaceFor(t, "habitat-a");
  const args = { workspaceRoot, inputPath:"inputs/plan.json", outputRoot:"output" };
  const out = path.join(workspaceRoot, args.outputRoot);
  const evidence = await runNativeBuilding(args);
  assert.equal(evidence.evidenceClass, "native-cad");
  assert.equal(evidence.blenderEvidence, false);
  assert.equal(evidence.physicalEffects, false);
  assert.equal(evidence.manufacturingAuthority, false);
  const scene = await jsonAt(out, "model.scene.json");
  assert.deepEqual(scene, compileNativeScene(await fixture("habitat-a")));
  const report = await jsonAt(out, "scene-manifest.json");
  for (const [input_format, units] of [["glb","m"], ["stl","mm"]]) {
    const data_base64 = (await readFile(path.join(out, "model." + input_format))).toString("base64");
    const mesh = importReferenceMesh({input_format, units, data_base64});
    assert.equal(mesh.triangle_count, report.objects.reduce((sum,row) => sum + row.triangles, 0));
    for (const key of ["min", "max"]) for (let i=0; i<3; i++)
      assert.ok(Math.abs(mesh.bounds[key][i] - report.bounds_mm[key][i]) < 0.001);
  }
  assert.equal((await runNativeBuilding(args)).outcome, "idempotent-no-op");
  const png = await readFile(path.join(out,"render.png"));
  png[128] ^= 1;
  await writeFile(path.join(out,"render.png"), png);
  await assert.rejects(runNativeBuilding(args));
  await assert.rejects(runNativeBuilding({...args, outputRoot:"../outside"}));
});

test("MCP native building returns a real CAD receipt and rejects extra fields", async t => {
  const workspaceRoot = await workspaceFor(t, "tower-b");
  const handle = createMcpHandler();
  const request = {
    jsonrpc:"2.0", id:23, method:"tools/call",
    params: { name:"moonmold_native_building", arguments: {
      workspaceRoot, inputPath:"inputs/plan.json", outputRoot:"output", timeoutMs:120000,
      requestId:"t1", idempotencyKey:"t1", authority:"workspace-mutation",
    }},
  };
  const response = await handle(request);
  assert.equal(response.result?.isError, false, JSON.stringify(response.error));
  const evidence = response.result.structuredContent.evidence;
  assert.equal(evidence.evidenceClass, "native-cad");
  assert.ok(evidence.outputs["model.3mf"].size > 64);
  request.params.arguments.script = "unsupported";
  assert.ok((await handle(request)).error);
});

test("Flow binds native execution, replay and attestation to immutable input and output bytes", async t => {
  const workspace = await workspaceFor(t, "primitive-pair");
  const request = {
    ...await fixture("primitive-flow-request"),
    operation:"native-building",
    input_contracts:["moonmold-building-plan-v1"],
    output_contracts:["moonmold.native-building-result.v1"],
    input_digest:await artifactDigest(workspace,["inputs/plan.json"]),
  };
  const args = {
    workspace, requestRef:"request.json", resultRef:"result.json", draftRef:"draft.json",
    attestorId:"moonmold-native-cad-v1", attestationRef:"attestation.json", finalRef:"final.json",
  };
  await writeFile(path.join(workspace,args.requestRef),JSON.stringify(request));
  await assert.rejects(attestFlow(args));
  const first = await executeFlow(args);
  assert.deepEqual(await executeFlow(args),first);
  assert.equal((await attestFlow(args)).accepted,true);
  const draft = await jsonAt(workspace,args.draftRef);
  assert.equal(draft.blender_evidence,false);
  assert.equal(draft.claim_ceiling,"digital-artifact");
  assert.deepEqual(await jsonAt(workspace,args.finalRef),draft);
  await writeFile(path.join(workspace,args.draftRef),JSON.stringify({...draft,physical_effects:true}));
  await assert.rejects(attestFlow(args));
  await writeFile(path.join(workspace,args.draftRef),JSON.stringify(draft));
  await writeFile(path.join(workspace,draft.presentation_ref),"tampered");
  await assert.rejects(executeFlow(args));
  await assert.rejects(attestFlow(args));
});
