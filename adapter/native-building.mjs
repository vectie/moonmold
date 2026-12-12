import { execFile } from "node:child_process";
import { createHash } from "node:crypto";
import { mkdir, mkdtemp, readFile, readdir, rename, rm, stat, writeFile } from "node:fs/promises";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { promisify } from "node:util";
import { validateBuildingPlan, verifyReferenceInputs } from "./experiment.mjs";
import { reject, validateNativeMetadata, validatePrimitivePlan } from "./native-contract.mjs";
import { bytesAt, hash, immutable, scoped } from "./native-store.mjs";
import { canonicalJson, digest, MOONSUITE_ROOT } from "./protocol.mjs";

const run = promisify(execFile);
const root = fileURLToPath(new URL("../", import.meta.url));
const binary = path.join(root, "_build/native/release/build/cmd/native_cad/native_cad.exe");
const equal = (a,b) => canonicalJson(a) === canonicalJson(b);
const relative = (workspace, file) => path.relative(workspace, path.resolve(workspace,file));

// Material colors are deterministic presentation aids, never measurements.
function materialColor(name) {
  const bytes = createHash("sha256").update(name).digest();
  return [0,1,2].reduce((rgb,i) => rgb*256 + 64 + Math.floor(bytes[i]*0.64), 0);
}

export function compileNativeScene(input) {
  validateNativeMetadata(input);
  const plan = validateBuildingPlan(input);
  // Reference metadata is handled separately by validateBuildingPlan and
  // verifyReferenceInputs. Reuse the exact dimensional primitive validator.
  const {referenceBundle, scaleEvidence, ...body} = plan;
  const {derivedFromPixels, ...scale} = scaleEvidence;
  if (derivedFromPixels !== undefined && derivedFromPixels !== false)
    reject("invalid-plan","Declared units and provenance required");
  validatePrimitivePlan({...body, scaleEvidence:scale, referenceProvenance:[]});
  return {
    schema: "vectie.moonmold.native-scene.v1",
    units: "mm", coordinate_frame:"z-up-right-handed",
    objects: plan.components.map(c => {
      const {widthMm,depthMm,heightMm,radiusMm,sides} = c.dimensions;
      const {xMm,yMm,zMm} = c.position;
      const box = c.kind === "box";
      return {
        id:c.id, material:c.materialId, rgb:materialColor(c.materialId), presentation_only:false,
        shape:["Move", {
          x:xMm - (box ? widthMm/2 : 0),
          y:yMm - (box ? depthMm/2 : 0),
          z:zMm - heightMm/2,
        },box ? ["Box",widthMm,depthMm,heightMm] : ["Cylinder",radiusMm*2,radiusMm*2,heightMm,sides]],
      };
    }),
    views:[{name:"render",width:640,height:480,eye:{x:1.2,y:-1.5,z:0.9},up:{x:0,y:0,z:1},hide:[]}],
  };
}

async function identities(base, plan, scene) {
  const report = JSON.parse(await bytesAt(base, "scene-manifest.json"));
  if (report.schema !== "vectie.moonmold.native-scene.report.v1" ||
      report.physical_effects !== false || report.construction_release !== false ||
      report.simulation_evidence !== false || report.units !== "mm" ||
      report.coordinate_frame !== "z-up-right-handed" ||
      !equal(report.objects?.map(o=>o.id),plan.components.map(c=>c.id)) ||
      report.objects.some(o => o.presentation_only !== false || !(o.volume_mm3 > 0) ||
        o.topology?.boundary_edges !== 0 || o.topology.nonmanifold_edges !== 0 ||
        o.topology.orientation_errors !== 0) ||
      !equal(JSON.parse(await bytesAt(base, "model.scene.json")),scene) ||
      !equal(JSON.parse(await bytesAt(base, "input-plan.json")),plan))
    reject("invalid-native-evidence","Native scene does not match its building plan");
  const names = ["model.3mf", "model.glb", "model.stl", "render.png", ...plan.components.map((_,i)=> "part-"+i+".stl")];
  if (!equal(report.files.map(f=>f.name).sort(),names.slice().sort()))
    reject("invalid-native-evidence","Incomplete native output inventory");
  const outputs = {};
  for (const name of [...names,"model.scene.json","scene-manifest.json","input-plan.json"]) {
    const bytes = await bytesAt(base,name);
    const row = report.files.find(f=>f.name===name);
    if (bytes.length < 64 || row && row.bytes !== bytes.length ||
      name.endsWith(".stl") && (bytes.length < 134 || bytes.readUInt32LE(80)*50+84 !== bytes.length) ||
      name === "model.glb" && (bytes.readUInt32LE(0)!==0x46546c67 || bytes.readUInt32LE(4)!==2 || bytes.readUInt32LE(8)!==bytes.length) ||
      name === "model.3mf" && bytes.readUInt32LE(0)!==0x04034b50 ||
      name === "render.png" && (bytes.readUInt32BE(0)!==0x89504e47 || bytes.readUInt32BE(16)!==640 || bytes.readUInt32BE(20)!==480))
      reject("invalid-native-evidence","Invalid native output "+name);
    outputs[name] = {size:bytes.length,digest:hash(bytes)};
  }
  return {
    boundsMeters:Object.fromEntries(["min","max"].map(k=>[k,report.bounds_mm[k].map(n=>n/1000)])),
    outputs,
  };
}

async function exportScene(job, scene, timeoutMs, signal) {
  const target = path.join(job, "delivery");
  const file = path.join(job, "scene.json");
  await writeFile(file, canonicalJson(scene) + "\n", { flag: "wx" });
  try {
    await run("moon", [
      "run", "--target", "native", "--release", "cmd/native_cad", "--",
      "scene", file, target,
    ], { cwd: root, timeout: timeoutMs, signal, maxBuffer: 65536 });
  } catch (error) {
    if (signal?.aborted) reject("cancelled", "Native CAD cancelled");
    reject(error.killed ? "deadline-exceeded" : "native-cad-failed",
      "Check scene fields, solid geometry and camera limits.");
  }
  return target;
}

export async function runNativeBuilding({
  workspaceRoot = MOONSUITE_ROOT, inputPath, outputRoot, timeoutMs = 120000, signal, verifyOnly = false,
}) {
  if (!Number.isSafeInteger(timeoutMs) || timeoutMs < 1 || timeoutMs > 300000)
    reject("invalid-deadline","Native CAD deadline must be 1..300000ms");
  const input = await scoped(workspaceRoot,relative(workspaceRoot,inputPath));
  const out = await scoped(workspaceRoot,relative(workspaceRoot,outputRoot));
  if ((await stat(input)).size > 4000000) reject("invalid-plan","Oversize building plan");
  const plan = JSON.parse(await readFile(input,"utf8"));
  const scene = compileNativeScene(plan);
  if (plan.referenceBundle) {
    const ref = plan.referenceBundle.imageRef.slice("moonsuite-input://".length);
    await scoped(workspaceRoot, "inputs/"+ref);
  }
  const verifiedReferences = await verifyReferenceInputs(plan,workspaceRoot);
  const inputDigest = digest(plan);
  const base = {
    schema:"moonmold-native-building-evidence-v1",evidenceClass:"native-cad",
    planId:plan.id,inputDigest,objectCount:plan.components.length,
    accepted:true,outcome:"applied",authority:"workspace-digital-modeling-only",
    unrestrictedScripts:false,physicalEffects:false,manufacturingAuthority:false,
    simulationEvidence:false,blenderEvidence:false,verifiedReferences,
  };
  const prior = await readdir(out).catch(e=>{ if(e.code==="ENOENT") return []; throw e; });
  if (prior.length) {
    if (!prior.includes("native-evidence.json")) reject("immutable-output-conflict","Output directory is occupied");
    const evidence = JSON.parse(await bytesAt(out,"native-evidence.json"));
    if (evidence.inputDigest !== inputDigest) reject("immutable-output-conflict","Building plan changed");
    const verified = await identities(out,plan,scene);
    if (!equal(evidence,{...base,...verified,executableDigest:evidence.executableDigest}) ||
        !/^sha256:[a-f0-9]{64}$/.test(evidence.executableDigest))
      reject("artifact-conflict","A retained native artifact changed");
    return {...evidence,outcome:"idempotent-no-op"};
  }
  if (verifyOnly) reject("artifact-conflict","Missing native evidence");
  await mkdir(path.dirname(out),{recursive:true});
  const job = await mkdtemp(path.join(path.dirname(out),".moonmold-scene-"));
  try {
    const target = await exportScene(job, scene, timeoutMs, signal);
    await immutable(target,"input-plan.json",plan,true);
    const evidence = {...base,...await identities(target,plan,scene),executableDigest:hash(await readFile(binary))};
    await immutable(target,"native-evidence.json",evidence,true);
    await rename(target,out);
    return evidence;
  } finally {
    await rm(job,{recursive:true,force:true});
  }
}

// A workbench job can only compile the supplied design. All filenames and the
// private scratch root are server-owned. Nothing enters the adapter journal.
export async function nativeDesignReview(workspace, source, signal) {
  const building = source?.schema === "moonmold-building-plan-v1";
  if (!building && source?.schema !== "vectie.moonmold.native-scene.v1")
    reject("invalid-design", "Open a building plan or native scene.");
  const job = await mkdtemp(path.join(workspace, ".moonmold-design-"));
  const target = path.join(job, "delivery");
  try {
    if (building) {
      const inputPath = path.join(job, "plan.json");
      await writeFile(inputPath, JSON.stringify(source), {flag:"wx"});
      await runNativeBuilding({
        workspaceRoot: workspace, inputPath, outputRoot: target, signal,
      });
    } else {
      await exportScene(job, source, 120000, signal);
    }
    const report = JSON.parse(await bytesAt(target, "scene-manifest.json"));
    if (report.schema !== "vectie.moonmold.native-scene.report.v1" ||
        report.physical_effects !== false || report.construction_release !== false ||
        report.simulation_evidence !== false || report.units !== "mm")
      reject("invalid-native-evidence", "Invalid digital review manifest.");
    const names = [
      "model.scene.json", "scene-manifest.json", ...report.files.map(row => row.name),
      ...(building ? ["input-plan.json", "native-evidence.json"] : []),
    ];
    const files = {};
    let remaining = 32 * 1024 * 1024;
    for (const name of names) {
      const file = await scoped(target, name);
      remaining -= (await stat(file)).size;
      if (remaining < 0)
        reject("review-limit", "Native review exceeds 32 MiB. Use a smaller assembly or the native CLI.");
      const bytes = await readFile(file);
      files[name] = { digest: hash(bytes), data: bytes.toString("base64") };
    }
    return {
      schema:"moonmold.native-design-review.v1",
      executable_digest:hash(await readFile(binary)),
      input_digest:digest(source),
      files,
      physical_authority:false,
    };
  } catch (error) {
    if (error?.code === "ENOENT" || error?.code === "EACCES")
      reject("unavailable-input", "Check the local workspace and referenced inputs.");
    throw error;
  } finally {
    await rm(job, {recursive:true, force:true});
  }
}
