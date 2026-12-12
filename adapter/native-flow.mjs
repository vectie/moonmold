import { digest, canonicalJson } from "./protocol.mjs";
import { reject, identifier, validateNativeRequest } from "./native-contract.mjs";
import { scoped, immutable, bytesAt, jsonAt, maybeJson, hash, artifactDigest } from "./native-store.mjs";
import { runNativeBuilding } from "./native-building.mjs";

const equal = (a,b) => canonicalJson(a) === canonicalJson(b);

// Validate the exact operation and output contract before reserving any paths.
export async function nativeFlow({workspace,requestRef,resultRef,draftRef,attest=false,attestationRef,attestorId,finalRef}) {
  const bytes = await bytesAt(workspace,requestRef);
  const r = validateNativeRequest(JSON.parse(bytes));
  const [inputPath] = r.input_artifacts;
  const base = ".moonsuite/products/moonmold/native-scenes-v1/";
  const run = base+r.run_id+"/"+r.work_item_id+"/"+r.attempt_id;
  const dir = run+"/artifacts";
  const refs = [requestRef,resultRef,draftRef,inputPath];
  if (attest) {
    identifier(attestorId,"attestor_id");
    refs.push(attestationRef,finalRef);
  }
  if (new Set(refs).size !== refs.length) reject("invalid-flow-request","Overlapping artifact paths");
  for (const ref of refs) {
    await scoped(workspace,ref);
    if (ref.startsWith(base)) reject("invalid-flow-request","Reserved runtime path");
  }
  if (await artifactDigest(workspace,r.input_artifacts) !== r.input_digest)
    reject("input-digest-mismatch","Plan bytes changed");
  const plan = await jsonAt(workspace,inputPath);
  const binding = {requestRef,resultRef,draftRef,request_digest:hash(bytes)};
  const key = base+"keys/"+hash(r.idempotency_key).slice(7)+".json";
  const start = run+"/binding.json";
  const prior = await maybeJson(workspace,resultRef);
  if (attest || prior) {
    if (!equal(await jsonAt(workspace,start),binding) || !equal(await jsonAt(workspace,key),binding))
      reject("request-conflict","Native attempt or key changed");
  } else {
    await immutable(workspace,key,binding);
    await immutable(workspace,start,binding);
  }
  const evidence = await runNativeBuilding({
    workspaceRoot:workspace,inputPath,outputRoot:dir,timeoutMs:r.timeout_ms,verifyOnly:attest||!!prior,
  });
  if (evidence.inputDigest !== digest(plan) || await artifactDigest(workspace,r.input_artifacts) !== r.input_digest)
    reject("input-digest-mismatch","Plan changed during evaluation");
  const draft = {
    contract_id:"moonmold.native-building-result.v1",operation:r.operation,product_id:"moonmold",
    request_digest:binding.request_digest,plan_id:plan.id,plan_ref:inputPath,input_digest:evidence.inputDigest,
    editable_model_ref:dir+"/model.scene.json",engineering_model_ref:dir+"/model.3mf",
    presentation_ref:dir+"/render.png",presentation_mesh_ref:dir+"/model.glb",
    manufacturing_candidate_ref:dir+"/model.stl",preserved_unknowns:plan.unknowns,
    evidence_ref:dir+"/native-evidence.json",evidence_digest:hash(await bytesAt(workspace,dir+"/native-evidence.json")),
    verified_outputs:evidence.outputs,evidence_class:"native-cad",object_count:evidence.objectCount,
    bounds_meters:evidence.boundsMeters,claim_ceiling:"digital-artifact",physical_effects:false,
    blender_evidence:false,simulation_evidence:false,manufacturing_authority:false,
  };
  if (!prior && !attest) await immutable(workspace,draftRef,draft);
  if (!equal(await jsonAt(workspace,draftRef),draft))
    reject("invalid-flow-result","Draft does not match verified native scene");
  const result = {
    result_id:"result-"+r.attempt_id+"-succeeded",request_id:r.request_id,attempt_id:r.attempt_id,
    idempotency_key:r.idempotency_key,product_id:"moonmold",external_job_id:"moonmold-native-"+r.attempt_id,
    status:"succeeded",output_digest:await artifactDigest(workspace,[draftRef]),output_artifacts:[draftRef],
    error_kind:"",compensable:false,recorded_at:r.created_at,trial_count:1,
  };
  if (prior || attest) {
    if (!equal(prior,result)) reject("invalid-flow-result","Result no longer binds draft");
  } else {
    await immutable(workspace,resultRef,result);
  }
  if (!attest) return result;
  const receipt = {
    contract_id:"moonflow.product-attestation.v1",attestor_id:attestorId,product_id:"moonmold",
    request_id:r.request_id,result_id:result.result_id,output_digest:result.output_digest,
    accepted:true,native_final_artifact:finalRef,operation:r.operation,
  };
  await immutable(workspace,finalRef,draft);
  await immutable(workspace,attestationRef,receipt);
  return receipt;
}
