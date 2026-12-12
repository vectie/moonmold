import { nativePreview } from './native-preview.mjs';
import { nativeDesignReview } from "./native-building.mjs";
import { arrayReferencePath } from './reference-path-array.mjs';
import { locateReferenceDefects, DEFECT_MAX_REQUEST_BYTES } from './reference-defects.mjs';
import { registerReferenceVertices } from './reference-registration.mjs';
import { extrudeReferenceProfile, EXTRUSION_MAX_FILE_BYTES } from './reference-extrusion.mjs';
import { revolveReferenceProfile, REVOLUTION_MAX_BYTES } from './reference-revolution.mjs';
import { transformReferenceProfile, PROFILE_TRANSFORM_MAX_BYTES } from './reference-profile-transform.mjs';
import { inspectReferenceDxf, importReferenceDxfProfile } from './reference-dxf-profile.mjs';
import { inspectReferenceSvg, importReferenceSvgProfile } from './reference-svg-profile.mjs';
import { placeReferenceFace } from './reference-face-placement.mjs';
import { fitReferenceEnvelope } from './reference-envelope-fit.mjs';
import { inspectReferenceIslands, splitReferenceIslands, ISLAND_MAX_FILE_BYTES } from './reference-islands.mjs';
import { measureReferenceSurfaceArea, SURFACE_AREA_MAX_REQUEST_BYTES } from './reference-surface-area.mjs';
import { measureReferenceVolume, VOLUME_MAX_REQUEST_BYTES } from './reference-volume.mjs';
import { measureReferenceSeparation } from './reference-separation.mjs';
import { compareReferenceRevisions, REVISION_MAX_REQUEST_BYTES } from './reference-revision.mjs';
import { exportReferencePlacements, applyReferencePlacements } from "./reference-placements.mjs";
import { drawReferenceDimensions, DIMENSIONS_MAX_REQUEST_BYTES } from './reference-dimensions.mjs';
import { calibrateReferenceLayout } from './reference-calibration.mjs';
import { sectionReferenceLayout } from "./reference-layout-section.mjs";
import { createHash } from "node:crypto";
import { spawn } from "node:child_process";
import { createReadStream } from "node:fs";
import {
  access,
  mkdir,
  readFile,
  readdir,
  stat,
  writeFile,
} from "node:fs/promises";
import http from "node:http";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { retainedScene } from "./retained-scene.mjs";
import { importReferenceMesh } from "./reference-mesh.mjs";
import { transformReferenceMesh } from "./reference-workbench.mjs";
import { sectionReferenceMesh } from "./reference-section.mjs";
import { importReferenceGlbLayout } from "./reference-glb-layout.mjs";
import { composeReferenceLayout, LAYOUT_MAX_FILE_BYTES } from "./reference-layout.mjs";
import { arrayReferenceLayout } from "./reference-array.mjs";
import { alignReferenceLayout } from "./reference-alignment.mjs";
import { exportReferenceLayoutGlb } from "./reference-glb.mjs";
import { mergeReferenceLayouts } from "./reference-layout-merge.mjs";
import { cutReferenceLayout, CUT_MAX_FILE_BYTES } from "./reference-cut.mjs";
import { moveReferenceArrangement } from "./reference-arrangement.mjs";
import { replaceReferenceSources } from "./reference-replacement.mjs";
import { drawReferenceLayout } from "./reference-drawing.mjs";
import { measureReferencePath } from './reference-path.mjs';
import { measureReferenceAngle } from "./reference-angle.mjs";
import { measureReferenceLayout } from "./reference-measurement.mjs";
import {
  buildDelivery, deliveryProjection, freezeDeliveryBrief,
  latestDeliveryId, verifiedDelivery,
} from "./delivery.mjs";
import {
  AdapterRejection,
  assertWorkspaceRoot,
  canonicalJson,
  validateEnvelope,
} from "./protocol.mjs";

const REPO = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const ADAPTER_ID = "moonmold-pack-local-v1";
const MAX_BODY = 512 * 1024;

function safeIdentity(value, field) {
  if (typeof value !== "string" || !/^[a-zA-Z0-9][a-zA-Z0-9._:-]{0,127}$/.test(value)) {
    throw new AdapterRejection("invalid-identity", `${field} is malformed`);
  }
  return value;
}

function safeRef(value) {
  if (
    typeof value !== "string" ||
    value.length === 0 ||
    value.includes("\0") ||
    value.includes("://") ||
    path.isAbsolute(value) ||
    value.replaceAll("\\", "/").split("/").some((part) => part === "" || part === "." || part === "..")
  ) {
    throw new AdapterRejection(
      "workspace-boundary",
      "operator references must be workspace-relative without traversal or URL syntax",
    );
  }
  return value;
}

function resolveRef(workspaceRoot, reference) {
  const resolved = path.resolve(workspaceRoot, safeRef(reference));
  if (!resolved.startsWith(`${workspaceRoot}${path.sep}`)) {
    throw new AdapterRejection("workspace-boundary", "operator reference escapes workspace");
  }
  return resolved;
}

function exactKeys(value, allowed, label) {
  if (!value || typeof value !== "object" || Array.isArray(value)) {
    throw new AdapterRejection("invalid-request", `${label} must be an object`);
  }
  const extras = Object.keys(value).filter((key) => !allowed.includes(key));
  if (extras.length > 0) {
    throw new AdapterRejection("unexpected-field", `${label} contains undeclared fields`, {
      extras: extras.sort(),
    });
  }
}

function semanticEnvelope(workspaceRoot, spatial) {
  exactKeys(spatial, [
    "contract_id",
    "request_id",
    "idempotency_key",
    "project_id",
    "model_id",
    "expected_parent_digest",
    "authority",
    "operation",
    "intent",
    "reference_artifacts",
    "constraints",
    "backend_preference",
  ], "spatial request");
  if (spatial.contract_id !== "moonmold.spatial-operation-request.v1") {
    throw new AdapterRejection("invalid-contract", "unsupported spatial request contract");
  }
  if (spatial.backend_preference !== undefined && spatial.backend_preference !== "mock-reference") {
    throw new AdapterRejection("backend-unavailable", "The semantic operator supports only mock-reference.");
  }
  exactKeys(spatial.operation, ["method", "params"], "semantic operation");
  const authority = {
    Observe: "observe",
    CognitiveMaintenance: "cognitive-maintenance",
    SandboxExecution: "sandbox-execution",
    WorkspaceMutation: "workspace-mutation",
  }[spatial.authority];
  if (!authority) throw new AdapterRejection("authority-exceeded", "unsupported spatial authority");
  if (!Array.isArray(spatial.reference_artifacts ?? [])) {
    throw new AdapterRejection("invalid-reference-set", "reference_artifacts must be an array");
  }
  for (const reference of spatial.reference_artifacts ?? []) safeRef(reference);
  const params = structuredClone(spatial.operation.params);
  if (spatial.operation.method === "representation.export") {
    const [reference, outputPath] = outputReference(workspaceRoot, params.outputPath);
    params.outputPath = outputPath;
    void reference;
  }
  return validateEnvelope({
    projectId: safeIdentity(spatial.project_id, "project_id"),
    sessionId: "moonmold-operator",
    modelId: safeIdentity(spatial.model_id, "model_id"),
    requestId: safeIdentity(spatial.request_id, "request_id"),
    idempotencyKey: safeIdentity(spatial.idempotency_key, "idempotency_key"),
    expectedParentDigest: spatial.expected_parent_digest,
    workspaceRoot,
    deadlineMs: 120_000,
    authority,
    method: spatial.operation.method,
    params,
  });
}

function outputReference(workspaceRoot, value) {
  if (typeof value !== "string") {
    throw new AdapterRejection("workspace-boundary", "outputPath is required");
  }
  if (path.isAbsolute(value)) {
    const resolved = path.resolve(value);
    if (!resolved.startsWith(`${workspaceRoot}${path.sep}`)) {
      throw new AdapterRejection("workspace-boundary", "outputPath escapes workspace");
    }
    return [path.relative(workspaceRoot, resolved), resolved];
  }
  const reference = safeRef(value);
  return [reference, resolveRef(workspaceRoot, reference)];
}

function operationPolicy(mode) {
  if (mode === "validate") {
    return {
      operation: "spatial.operation.validate",
      authority: "sandbox-execution",
      requiredClaim: "observation",
    };
  }
  if (mode === "execute") {
    return {
      operation: "spatial.operation.execute",
      authority: "workspace-mutation",
      requiredClaim: "digital-artifact",
    };
  }
  throw new AdapterRejection("invalid-operation", "mode must be validate or execute");
}

function inputArtifactSetDigest(artifacts) {
  const identities = [];
  for (const [reference, bytes] of artifacts) {
    const identity = `sha256:${createHash("sha256").update(bytes).digest("hex")}`;
    identities.push(`${reference}|${identity}`);
  }
  return `sha256:${createHash("sha256").update(identities.join("\n")).digest("hex")}`;
}

function genericRequest(spatial, mode, inputRef, inputDigest) {
  const policy = operationPolicy(mode);
  const suffix = mode === "execute" ? "exec" : "validation";
  return {
    request_id: `flow-${spatial.request_id}-${suffix}`,
    run_id: `operator-${spatial.project_id}`,
    book_id: `moonmold-${spatial.project_id}`,
    work_item_id: `${spatial.model_id}-${suffix}`,
    declaration_id: `${ADAPTER_ID}/${policy.operation}`,
    attempt_id: `attempt-${spatial.request_id}-${suffix}`,
    idempotency_key: `${spatial.idempotency_key}/${suffix}`,
    product_id: "moonmold",
    operation: policy.operation,
    requested_authority: policy.authority,
    acceptance_criteria: [
      "physical_authority=false",
      "representation lineage and declared losses remain inspectable",
    ],
    input_contracts: ["moonmold/spatial-operation-request@1.0.0"],
    output_contracts: ["moonmold/spatial-operation-receipt@1.0.0"],
    required_claim: policy.requiredClaim,
    input_digest: inputDigest,
    input_artifacts: [inputRef],
    timeout_ms: 120_000,
    created_at: new Date().toISOString(),
  };
}

async function immutableJson(target, value) {
  const bytes = `${canonicalJson(value)}\n`;
  await mkdir(path.dirname(target), { recursive: true });
  try {
    await writeFile(target, bytes, { encoding: "utf8", flag: "wx" });
  } catch (error) {
    if (error.code !== "EEXIST" || await readFile(target, "utf8") !== bytes) {
      throw new AdapterRejection("immutable-output-conflict", "durable operator evidence conflicts");
    }
  }
}

function serializedJson(value) {
  return `${JSON.stringify(value, null, 2)}\n`;
}

async function replaceableJson(target, value) {
  await mkdir(path.dirname(target), { recursive: true });
  await writeFile(target, serializedJson(value), "utf8");
}

export function adapterCommandArgs(command, workspaceRoot, requestPath) {
  if (!["invoke", "reconcile-report"].includes(command)) {
    throw new AdapterRejection("invalid-operation", "unsupported operator adapter command");
  }
  return [
    "run", "--strip", "-j1", "cmd/moonflow_adapter", "--",
    command, workspaceRoot, requestPath,
  ];
}

function runAdapter(command, workspaceRoot, requestPath) {
  return new Promise((resolve, reject) => {
    const child = spawn(
      "moon",
      adapterCommandArgs(command, workspaceRoot, requestPath),
      { cwd: REPO, stdio: ["ignore", "pipe", "pipe"] },
    );
    let stdout = "";
    let stderr = "";
    child.stdout.on("data", (chunk) => { stdout += chunk; });
    child.stderr.on("data", (chunk) => { stderr += chunk; });
    child.on("error", reject);
    child.on("close", (code) => {
      let payload;
      try {
        payload = JSON.parse(stdout);
      } catch {
        reject(new AdapterRejection(
          "adapter-process-failed",
          "MoonBit adapter returned an invalid response",
          { code, stderr: stderr.slice(0, 1200) },
        ));
        return;
      }
      if (code !== 0) {
        reject(new AdapterRejection(
          payload.error?.code ?? "adapter-process-failed",
          payload.error?.message ?? "MoonBit adapter failed",
          { code, path: payload.error?.path ?? "", stderr: stderr.slice(0, 1200) },
        ));
        return;
      }
      resolve(payload);
    });
  });
}

async function readJsonIfPresent(target) {
  try {
    return JSON.parse(await readFile(target, "utf8"));
  } catch (error) {
    if (error.code === "ENOENT") return null;
    throw error;
  }
}

function recoveryIntegrity(condition, message) {
  if (!condition) {
    throw new AdapterRejection("recovery-integrity", message);
  }
}

async function boundReviews(
  workspaceRoot,
  attemptId,
  receiptRef,
  receiptBytes,
) {
  const reviewRoot = resolveRef(workspaceRoot, ".moonsuite/products/moonmold/reviews");
  const expectedDigest =
    `sha256:${createHash("sha256").update(receiptBytes).digest("hex")}`;
  const reviews = [];
  try {
    for (const entry of await readdir(reviewRoot, { withFileTypes: true })) {
      if (
        !entry.name.startsWith(`${attemptId}-`) ||
        !entry.name.endsWith(".json")
      ) {
        continue;
      }
      const reviewIdentity = entry.name.slice(
        attemptId.length + 1,
        -".json".length,
      );
      recoveryIntegrity(
        entry.isFile() && /^[0-9a-f]{16}$/.test(reviewIdentity),
        `review record name is invalid for ${attemptId}`,
      );
      const review = await readJsonIfPresent(path.join(reviewRoot, entry.name));
      exactKeys(review, [
        "contract_id",
        "attempt_id",
        "reviewer",
        "decision",
        "notes",
        "receipt_ref",
        "receipt_digest",
        "reviewed_at",
        "self_approved",
        "physical_authority",
        "delivery_id",
        "delivery_digest",
      ], "durable named review");
      recoveryIntegrity(
        review.contract_id === "moonmold.named-review.v1" &&
          review.attempt_id === attemptId &&
          typeof review.reviewer === "string" &&
          review.reviewer.trim().length >= 2 &&
          ["approve", "request-changes", "reject"].includes(review.decision) &&
          review.receipt_ref === receiptRef &&
          review.receipt_digest === expectedDigest &&
          typeof review.reviewed_at === "string" &&
          Number.isFinite(Date.parse(review.reviewed_at)) &&
          review.self_approved === false &&
          review.physical_authority === false,
        `review record is not bound to the exact receipt for ${attemptId}`,
      );
      if (review.delivery_id !== undefined || review.delivery_digest !== undefined) {
        const delivery = await verifiedDelivery(workspaceRoot, review.delivery_id);
        recoveryIntegrity(
          delivery.manifest.attempt_id === attemptId &&
            delivery.manifest.receipt_digest === expectedDigest &&
            delivery.manifest_digest === review.delivery_digest,
          `package review is not bound to the exact delivery for ${attemptId}`,
        );
      }
      reviews.push(review);
    }
  } catch (error) {
    if (error.code !== "ENOENT") throw error;
  }
  reviews.sort((left, right) =>
    left.reviewed_at.localeCompare(right.reviewed_at) ||
    canonicalJson(left).localeCompare(canonicalJson(right))
  );
  return reviews;
}

async function collectProject(workspaceRoot, spatial, flowRequest) {
  const attemptRoot = resolveRef(
    workspaceRoot,
    `.moonsuite/products/moonmold/adapter-attempts/${flowRequest.attempt_id}`,
  );
  const receiptPath = path.join(attemptRoot, "operation-receipt.json");
  const receipt = await readJsonIfPresent(receiptPath);
  const representations = [];
  const representationRoot = resolveRef(
    workspaceRoot,
    `.moonsuite/products/moonmold/projects/${safeIdentity(spatial.project_id, "project_id")}/${safeIdentity(spatial.model_id, "model_id")}/representations`,
  );
  try {
    for (const name of (await readdir(representationRoot)).sort()) {
      if (!/^[a-z0-9-]+\.json$/.test(name)) continue;
      const artifact = await readJsonIfPresent(path.join(representationRoot, name));
      if (artifact?.contract_id === "moonmold.spatial-artifact.v1") {
        representations.push(artifact);
      }
    }
  } catch (error) {
    if (error.code !== "ENOENT") throw error;
  }
  const output = spatial.operation?.params?.outputPath;
  if (spatial.operation?.method === "representation.export" && typeof output === "string") {
    const [, outputPath] = outputReference(workspaceRoot, output);
    const artifact = await readJsonIfPresent(outputPath);
    if (
      artifact &&
      !representations.some((candidate) => candidate.digest === artifact.digest)
    ) {
      representations.push(artifact);
    }
  }
  const receiptRef =
    `.moonsuite/products/moonmold/adapter-attempts/${flowRequest.attempt_id}/operation-receipt.json`;
  const reviews = receipt
    ? await boundReviews(
      workspaceRoot,
      flowRequest.attempt_id,
      receiptRef,
      await readFile(receiptPath),
    )
    : [];
  return { receipt, representations, reviews };
}

async function nextOperatorIdentity(workspaceRoot) {
  let highest = 0;
  for (const reference of [
    ".moonsuite/products/moonmold/operator-inputs",
    ".moonsuite/products/moonmold/requests",
  ]) {
    const root = resolveRef(workspaceRoot, reference);
    try {
      for (const entry of await readdir(root, { withFileTypes: true })) {
        const match = /^spatial-request-([1-9][0-9]*)\.json$/.exec(entry.name);
        if (!entry.isFile() || !match) continue;
        const revision = Number(match[1]);
        if (Number.isSafeInteger(revision)) highest = Math.max(highest, revision);
      }
    } catch (error) {
      if (error.code !== "ENOENT") throw error;
    }
  }
  const revision = highest + 1;
  recoveryIntegrity(
    Number.isSafeInteger(revision) && revision <= 1_000_000,
    "next operator identity exceeds the supported range",
  );
  return {
    revision,
    request_id: `spatial-request-${revision}`,
    idempotency_key: `spatial-operation-${revision}`,
  };
}

async function recoverAttempt(workspaceRoot, entry, allowNoOp = true) {
  recoveryIntegrity(
    entry.isDirectory() &&
      /^attempt-[a-zA-Z0-9][a-zA-Z0-9._:-]{0,127}$/.test(entry.name),
    "adapter attempt directory is malformed",
  );
  const attemptId = entry.name;
  const attemptRootRef =
    `.moonsuite/products/moonmold/adapter-attempts/${attemptId}`;
  const attemptRoot = resolveRef(workspaceRoot, attemptRootRef);
  const attempt = await readJsonIfPresent(path.join(attemptRoot, "attempt.json"));
  recoveryIntegrity(
    attempt &&
      attempt.contract_id === "moonmold.adapter-attempt.v1" &&
      attempt.adapter_id === ADAPTER_ID &&
      attempt.attempt_id === attemptId &&
      typeof attempt.updated_at === "string" &&
      Number.isFinite(Date.parse(attempt.updated_at)),
    `adapter attempt metadata is invalid for ${attemptId}`,
  );
  if (attempt.status !== "succeeded") return null;

  const expected = {
    request_ref: `${attemptRootRef}/request.json`,
    input_ref: `${attemptRootRef}/input.json`,
    receipt_ref: `${attemptRootRef}/operation-receipt.json`,
    result_ref: `${attemptRootRef}/adapter-result.json`,
  };
  recoveryIntegrity(
    attempt.request_ref === expected.request_ref &&
      attempt.input_ref === expected.input_ref &&
      attempt.receipt_ref === expected.receipt_ref &&
      attempt.result_ref === expected.result_ref,
    `adapter attempt references are invalid for ${attemptId}`,
  );

  const flowRef =
    `.moonsuite/products/moonmold/operator-requests/${attemptId}.json`;
  const [flow, spatial, result, receipt] = await Promise.all([
    readJsonIfPresent(resolveRef(workspaceRoot, flowRef)),
    readJsonIfPresent(path.join(attemptRoot, "input.json")),
    readJsonIfPresent(path.join(attemptRoot, "adapter-result.json")),
    readJsonIfPresent(path.join(attemptRoot, "operation-receipt.json")),
  ]);
  recoveryIntegrity(
    flow &&
      flow.attempt_id === attemptId &&
      flow.request_id === attempt.request_id &&
      flow.idempotency_key === attempt.idempotency_key &&
      flow.operation === attempt.operation_id,
    `MoonFlow request binding is invalid for ${attemptId}`,
  );
  semanticEnvelope(workspaceRoot, spatial);
  const operatorInputRef =
    `.moonsuite/products/moonmold/operator-inputs/${safeIdentity(spatial.request_id, "request_id")}.json`;
  recoveryIntegrity(
    Array.isArray(flow.input_artifacts) &&
      flow.input_artifacts.length === 1 &&
      flow.input_artifacts[0] === operatorInputRef,
    `MoonFlow input reference is invalid for ${attemptId}`,
  );
  const operatorInputBytes = await readFile(
    resolveRef(workspaceRoot, operatorInputRef),
  );
  const operatorInput = JSON.parse(operatorInputBytes.toString("utf8"));
  semanticEnvelope(workspaceRoot, operatorInput);
  recoveryIntegrity(
    canonicalJson(operatorInput) === canonicalJson(spatial) &&
      flow.input_digest === inputArtifactSetDigest([
        [operatorInputRef, operatorInputBytes],
      ]),
    `MoonFlow input digest is invalid for ${attemptId}`,
  );
  const validatesInput = flow.operation === "spatial.operation.validate";
  recoveryIntegrity(
    validatesInput || flow.operation === "spatial.operation.execute",
    `MoonFlow operation is invalid for ${attemptId}`,
  );
  // Validation observes the exact request artifact, not the scene it proposes
  // to mutate. Execution must remain bound to that scene's expected parent.
  const receiptSubjectDigest = validatesInput
    ? `sha256:${createHash("sha256").update(operatorInputBytes).digest("hex")}`
    : spatial.expected_parent_digest;
  // Native idempotent replay carries the ORIGINAL applied after-digest, not
  // the current request's parent. Bind that exception to a separately verified
  // earlier applied entry, never accept a self-asserted no-op digest.
  const noOp = !validatesInput && receipt?.outcome === "idempotent-no-op";
  if (noOp) {
    recoveryIntegrity(allowNoOp, `replay origin is not an applied operation for ${attemptId}`);
    const journal = await readJsonIfPresent(resolveRef(workspaceRoot, ".moonsuite/products/moonmold/runtime/semantic-journal.json"));
    recoveryIntegrity(Array.isArray(journal), "replay needs its retained semantic journal");
    const index = journal.findIndex((item) => item.flow_request?.attempt_id === attemptId);
    const origin = journal.slice(0, Math.max(0, index)).find((item) => item.spatial_request?.idempotency_key === spatial.idempotency_key);
    recoveryIntegrity(origin && canonicalJson(origin.spatial_request.operation) === canonicalJson(spatial.operation), `replay operation has no matching applied origin for ${attemptId}`);
    safeIdentity(origin.flow_request.attempt_id, "attempt_id");
    const originInfo = await stat(resolveRef(workspaceRoot, `.moonsuite/products/moonmold/adapter-attempts/${origin.flow_request.attempt_id}`));
    const original = await recoverAttempt(workspaceRoot, { name: origin.flow_request.attempt_id, isDirectory: () => originInfo.isDirectory() }, false);
    recoveryIntegrity(original && original.run.receipt.outcome === "applied" &&
      canonicalJson(original.run.request) === canonicalJson(origin.spatial_request) &&
      canonicalJson(original.run.flow_request) === canonicalJson(origin.flow_request) &&
      original.run.receipt.after_digest === receipt.before_digest && receipt.before_digest === receipt.after_digest,
    `replay digest is not bound to its verified applied origin for ${attemptId}`);
  }
  recoveryIntegrity(
    receipt &&
      receipt.contract_id === "moonmold.spatial-operation-receipt.v1" &&
      receipt.operation_ref === `moonmold/${flow.operation}@0.2.0` &&
      receipt.attempt_id === attemptId &&
      receipt.request_id === flow.request_id &&
      receipt.source_request_id === spatial.request_id &&
      receipt.idempotency_key === flow.idempotency_key &&
      (noOp || receipt.before_digest === receiptSubjectDigest) &&
      (!validatesInput || (
        receipt.after_digest === receiptSubjectDigest &&
        receipt.validation_evidence?.subject_digest === receiptSubjectDigest
      )) &&
      receipt.physical_authority === false,
    `operation receipt binding is invalid for ${attemptId}`,
  );
  const receiptBytes = await readFile(path.join(attemptRoot, "operation-receipt.json"));
  const receiptDigest =
    `sha256:${createHash("sha256").update(receiptBytes).digest("hex")}`;
  recoveryIntegrity(
    result &&
      result.status === "succeeded" &&
      result.attempt_id === attemptId &&
      result.request_id === flow.request_id &&
      result.idempotency_key === flow.idempotency_key &&
      result.product_id === "moonmold" &&
      Array.isArray(result.output_artifacts) &&
      result.output_artifacts.includes(expected.receipt_ref) &&
      result.output_digest === receiptDigest,
    `adapter result binding is invalid for ${attemptId}`,
  );
  const project = await collectProject(workspaceRoot, spatial, flow);
  return {
    updated_at: attempt.updated_at,
    attempt_id: attemptId,
    run: {
      request: spatial,
      flow_request: flow,
      result,
      ...project,
    },
  };
}

async function recoverLatest(workspaceRoot) {
  const identity = await nextOperatorIdentity(workspaceRoot);
  const attemptRoot = resolveRef(
    workspaceRoot,
    ".moonsuite/products/moonmold/adapter-attempts",
  );
  const candidates = [];
  try {
    for (const entry of await readdir(attemptRoot, { withFileTypes: true })) {
      const candidate = await recoverAttempt(workspaceRoot, entry);
      if (candidate) candidates.push(candidate);
    }
  } catch (error) {
    if (error.code !== "ENOENT") throw error;
  }
  candidates.sort((left, right) =>
    right.updated_at.localeCompare(left.updated_at) ||
    right.attempt_id.localeCompare(left.attempt_id)
  );
  const latest = candidates[0] ?? null;
  const deliveryId = latest
    ? await latestDeliveryId(workspaceRoot, latest.run.request.project_id, latest.run.request.model_id)
    : null;
  return {
    contract_id: "moonmold.operator-recovery.v1",
    recovered: latest !== null,
    attempt_id: latest?.attempt_id ?? null,
    next_revision: identity.revision,
    next_request_id: identity.request_id,
    next_idempotency_key: identity.idempotency_key,
    run: latest?.run ?? null,
    physical_authority: false,
    delivery: deliveryId ? await deliveryView(workspaceRoot, deliveryId) : null,
  };
}

async function loadVerifiedRun(workspaceRoot, attemptId) {
  safeIdentity(attemptId, "attempt_id");
  const root = resolveRef(workspaceRoot, `.moonsuite/products/moonmold/adapter-attempts/${attemptId}`);
  const info = await stat(root);
  const recovered = await recoverAttempt(workspaceRoot, { name: attemptId, isDirectory: () => info.isDirectory() });
  return recovered?.run ?? null;
}

async function deliveryView(workspaceRoot, packageId) {
  const delivery = await verifiedDelivery(workspaceRoot, packageId);
  const attemptId = delivery.manifest.attempt_id;
  safeIdentity(attemptId, "attempt_id");
  const receiptRef = `.moonsuite/products/moonmold/adapter-attempts/${attemptId}/operation-receipt.json`;
  const receiptBytes = await readFile(resolveRef(workspaceRoot, receiptRef));
  recoveryIntegrity(
    delivery.manifest.receipt_digest === `sha256:${createHash("sha256").update(receiptBytes).digest("hex")}`,
    "delivery does not match its exact adapter receipt",
  );
  const reviews = await boundReviews(workspaceRoot, attemptId, receiptRef, receiptBytes);
  return deliveryProjection(workspaceRoot, packageId, reviews);
}

async function runSpatial(workspaceRoot, body) {
  exactKeys(body, ["mode", "request"], "operator run");
  const spatial = structuredClone(body.request);
  semanticEnvelope(workspaceRoot, spatial);
  if (body.mode === "execute" && spatial.authority !== "WorkspaceMutation") {
    throw new AdapterRejection(
      "authority-mismatch",
      "execute requires WorkspaceMutation in the governed spatial request",
    );
  }
  if (body.mode === "validate") {
    // Validation observes a proposed request and does not lower its requested authority.
  }
  if (spatial.operation.method === "scene.assign-material") {
    // The native reference adapter owns workspace-global lineage, but does not
    // model object existence. Do not let a typed assignment poison the retained
    // model with a nonexistent or foreign object's semantic operation. A later
    // workspace change is still refused by the native expected-parent check.
    const scene = await retainedScene(workspaceRoot, spatial.project_id, spatial.model_id,
      (attemptId) => loadVerifiedRun(workspaceRoot, attemptId));
    if (scene.status !== "ready" || !scene.objects.some((object) => object.object_id === spatial.operation.params.objectId)) {
      throw new AdapterRejection("unknown-material-object", "Refresh this project/model and select an existing supported retained object before assigning a material ID");
    }
  }
  const inputRef = `.moonsuite/products/moonmold/operator-inputs/${safeIdentity(spatial.request_id, "request_id")}.json`;
  const inputBytes = serializedJson(spatial);
  const inputDigest = inputArtifactSetDigest([[inputRef, inputBytes]]);
  let flow = genericRequest(spatial, body.mode, inputRef, inputDigest);
  const flowRef = `.moonsuite/products/moonmold/operator-requests/${flow.attempt_id}.json`;
  const flowPath = resolveRef(workspaceRoot, flowRef);
  const existingFlow = await readJsonIfPresent(flowPath);
  if (existingFlow) {
    const replayCandidate = { ...flow, created_at: existingFlow.created_at };
    if (canonicalJson(existingFlow) !== canonicalJson(replayCandidate)) {
      throw new AdapterRejection(
        "immutable-output-conflict",
        "the durable MoonFlow request identity is already bound to different input",
      );
    }
    flow = existingFlow;
  }
  await replaceableJson(resolveRef(workspaceRoot, inputRef), spatial);
  await immutableJson(flowPath, flow);
  const result = await runAdapter("invoke", workspaceRoot, resolveRef(workspaceRoot, flowRef));
  return {
    contract_id: "moonmold.operator-run.v1",
    request: spatial,
    flow_request: flow,
    flow_request_ref: flowRef,
    result,
    ...await collectProject(workspaceRoot, spatial, flow),
  };
}

async function reconcileSpatial(workspaceRoot, body) {
  exactKeys(body, ["flow_request", "request"], "operator reconciliation");
  const flow = body.flow_request;
  const spatial = body.request;
  semanticEnvelope(workspaceRoot, spatial);
  const flowRef = `.moonsuite/products/moonmold/operator-requests/${safeIdentity(flow.attempt_id, "attempt_id")}.json`;
  await immutableJson(resolveRef(workspaceRoot, flowRef), flow);
  const report = await runAdapter(
    "reconcile-report",
    workspaceRoot,
    resolveRef(workspaceRoot, flowRef),
  );
  return {
    contract_id: "moonmold.operator-reconciliation.v1",
    request: spatial,
    flow_request: flow,
    reconciliation: report,
    result: report.result,
    ...await collectProject(workspaceRoot, spatial, flow),
  };
}

async function saveSpatial(workspaceRoot, body) {
  exactKeys(body, ["request"], "operator save");
  const spatial = structuredClone(body.request);
  semanticEnvelope(workspaceRoot, spatial);
  const reference = `.moonsuite/products/moonmold/requests/${safeIdentity(spatial.request_id, "request_id")}.json`;
  await replaceableJson(resolveRef(workspaceRoot, reference), spatial);
  return { contract_id: "moonmold.operator-request-save.v1", reference, request: spatial };
}

async function loadSpatial(workspaceRoot, body) {
  exactKeys(body, ["reference"], "operator load");
  const reference = safeRef(body.reference);
  const request = JSON.parse(await readFile(resolveRef(workspaceRoot, reference), "utf8"));
  semanticEnvelope(workspaceRoot, request);
  return { contract_id: "moonmold.operator-request-load.v1", reference, request };
}

async function recordReview(workspaceRoot, body) {
  exactKeys(body, ["attempt_id", "reviewer", "decision", "notes", "delivery_id", "delivery_digest"], "named review");
  const attemptId = safeIdentity(body.attempt_id, "attempt_id");
  if (typeof body.reviewer !== "string" || body.reviewer.trim().length < 2) {
    throw new AdapterRejection("named-review-required", "a named human reviewer is required");
  }
  if (body.reviewer.trim().toLowerCase().includes("moonmold")) {
    throw new AdapterRejection("self-review-forbidden", "MoonMold cannot name itself as reviewer");
  }
  if (!["approve", "request-changes", "reject"].includes(body.decision)) {
    throw new AdapterRejection("invalid-review-decision", "review decision is unsupported");
  }
  const receiptRef = `.moonsuite/products/moonmold/adapter-attempts/${attemptId}/operation-receipt.json`;
  const receiptPath = resolveRef(workspaceRoot, receiptRef);
  await access(receiptPath);
  const review = {
    contract_id: "moonmold.named-review.v1",
    attempt_id: attemptId,
    reviewer: body.reviewer.trim(),
    decision: body.decision,
    notes: typeof body.notes === "string" ? body.notes : "",
    receipt_ref: receiptRef,
    receipt_digest: `sha256:${createHash("sha256").update(await readFile(receiptPath)).digest("hex")}`,
    reviewed_at: new Date().toISOString(),
    self_approved: false,
    physical_authority: false,
  };
  if (body.delivery_id !== undefined || body.delivery_digest !== undefined) {
    const delivery = await verifiedDelivery(workspaceRoot, body.delivery_id);
    if (delivery.manifest.attempt_id !== attemptId ||
        delivery.manifest.receipt_digest !== review.receipt_digest ||
        delivery.manifest_digest !== body.delivery_digest) {
      throw new AdapterRejection("stale-delivery-review", "Refresh the selected package before reviewing its exact manifest and receipt");
    }
    review.delivery_id = body.delivery_id;
    review.delivery_digest = body.delivery_digest;
  }
  const identity = createHash("sha256").update(canonicalJson(review)).digest("hex").slice(0, 16);
  const reference = `.moonsuite/products/moonmold/reviews/${attemptId}-${identity}.json`;
  await immutableJson(resolveRef(workspaceRoot, reference), review);
  return { reference, review };
}

async function bodyJson(request, limit = MAX_BODY) {
  const chunks = [];
  let size = 0;
  for await (const chunk of request) {
    size += chunk.length;
    if (size > limit) throw new AdapterRejection("request-too-large", "request body is too large");
    chunks.push(chunk);
  }
  return JSON.parse(Buffer.concat(chunks).toString("utf8") || "{}");
}

function sendJson(response, status, value) {
  const bytes = `${JSON.stringify(value, null, 2)}\n`;
  response.writeHead(status, {
    "Content-Type": "application/json; charset=utf-8",
    "Content-Length": Buffer.byteLength(bytes),
    "Cache-Control": "no-store",
  });
  response.end(bytes);
}

function contentType(target) {
  if (target.endsWith(".html")) return "text/html; charset=utf-8";
  if (target.endsWith(".js") || target.endsWith(".mjs")) return "text/javascript; charset=utf-8";
  if (target.endsWith(".svg")) return "image/svg+xml";
  if (target.endsWith(".css")) return "text/css; charset=utf-8";
  return "application/octet-stream";
}

async function serveStatic(response, uiRoot, pathname) {
  const relative = pathname === "/" ? "index.html" : pathname.slice(1);
  safeRef(relative);
  let target = path.resolve(uiRoot, relative);
  if (!target.startsWith(`${uiRoot}${path.sep}`)) return false;
  try {
    if (!(await stat(target)).isFile()) return false;
  } catch {
    target = path.join(uiRoot, "index.html");
  }
  const info = await stat(target);
  response.writeHead(200, {
    "Content-Type": contentType(target),
    "Content-Length": info.size,
  });
  createReadStream(target).pipe(response);
  return true;
}

export function createOperatorServer({
  workspaceRoot,
  uiRoot = path.join(REPO, "ui/rabbita-moonmold/dist"),
} = {}) {
  const workspace = assertWorkspaceRoot(path.resolve(workspaceRoot));
  const builtUi = path.resolve(uiRoot);
  return http.createServer(async (request, response) => {
    try {
      const url = new URL(request.url, "http://127.0.0.1");
      if (request.method === "GET" && url.pathname === "/api/status") {
        sendJson(response, 200, {
          contract_id: "moonmold.operator-status.v1",
          workspace_root: workspace,
          adapter_id: ADAPTER_ID,
          protocol: "moonflow.adapter.v2",
          mock_reference: {
            available: true,
            evidence_class: "fixture-reference-only",
            production_qualified: false,
          },
          native_cad: { operation: "native-building", editable_format: "model.scene.json" },
          physical_authority: false,
        });
      } else if (
        request.method === "GET" &&
        url.pathname === "/api/recovery/latest"
      ) {
        sendJson(response, 200, await recoverLatest(workspace));
      } else if (request.method === "GET" && url.pathname === "/api/scene/retained") {
        const project = safeIdentity(url.searchParams.get("project_id"), "project_id");
        const model = safeIdentity(url.searchParams.get("model_id"), "model_id");
        sendJson(response, 200, await retainedScene(workspace, project, model, (id) => loadVerifiedRun(workspace, id)));
      } else if (request.method === "POST" && url.pathname === "/api/design/native") {
        const input = await bodyJson(request, 4_100_000);
        exactKeys(input, ["source"], "native design");
        const controller = new AbortController();
        response.once("close", () => controller.abort());
        sendJson(response, 200, await nativeDesignReview(workspace, input.source, controller.signal));
      } else if (request.method === "POST" && url.pathname === "/api/design/preview") {
        const input = await bodyJson(request, 20_100_000);
        exactKeys(input, ["request","names"], "preview");
        const data = await nativePreview(workspace, input);
        response.writeHead(200, {"Content-Type":"application/json","Cache-Control":"no-store","Content-Length":data.length});
        response.end(data);
      } else if (request.method === "GET" && url.pathname === "/reference-revolution") {
        await serveStatic(response, path.join(REPO, "ui/reference-revolution"), "/");
      } else if (request.method === "POST" && url.pathname === "/api/reference-profile/revolve") {
        sendJson(response, 200, revolveReferenceProfile(await bodyJson(request, REVOLUTION_MAX_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-profile/extrude") {
        sendJson(response, 200, extrudeReferenceProfile(await bodyJson(request, EXTRUSION_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-profile/transform") {
        sendJson(response, 200, transformReferenceProfile(await bodyJson(request, PROFILE_TRANSFORM_MAX_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-profile/dxf-inspect") {
        sendJson(response, 200, inspectReferenceDxf(await bodyJson(request, 850_000)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-profile/dxf-import") {
        sendJson(response, 200, importReferenceDxfProfile(await bodyJson(request, 850_000)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-profile/svg-inspect") {
        sendJson(response, 200, inspectReferenceSvg(await bodyJson(request, 850_000)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-profile/svg-import") {
        sendJson(response, 200, importReferenceSvgProfile(await bodyJson(request, 850_000)));
      } else if (request.method === "GET" && url.pathname === "/reference-profile") {
        await serveStatic(response, path.join(REPO, "ui/reference-profile"), "/");
      } else if (request.method === "POST" && url.pathname === "/api/reference-mesh/import") {
        sendJson(response, 200, importReferenceMesh(await bodyJson(request, 600_000)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-mesh/transform") {
        sendJson(response, 200, transformReferenceMesh(await bodyJson(request, 600_000)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-mesh/section") {
        sendJson(response, 200, sectionReferenceMesh(await bodyJson(request, 600_000)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/import-glb") {
        sendJson(response, 200, importReferenceGlbLayout(await bodyJson(request, 600_000)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/glb") {
        const bytes = exportReferenceLayoutGlb(await bodyJson(request, LAYOUT_MAX_FILE_BYTES));
        response.writeHead(200, { "Content-Type": "model/gltf-binary", "Content-Length": bytes.length,
          "Content-Disposition": 'attachment; filename="reference-layout.glb"', "Cache-Control": "no-store" });
        response.end(bytes);
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/section") {
        const input = await bodyJson(request, 3_100_000);
        if (!input || typeof input !== "object" || Array.isArray(input) || Object.keys(input).some(key => !["layout", "plane"].includes(key))) throw new AdapterRejection("invalid-reference-section", "Expected layout and plane only");
        sendJson(response, 200, sectionReferenceLayout(input.layout, input.plane));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/dimension-drawing") {
        sendJson(response, 200, drawReferenceDimensions(await bodyJson(request, DIMENSIONS_MAX_REQUEST_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/compare-revisions") {
        sendJson(response, 200, compareReferenceRevisions(await bodyJson(request, REVISION_MAX_REQUEST_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/drawing") {
        sendJson(response, 200, drawReferenceLayout(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/register-vertices") {
        sendJson(response, 200, registerReferenceVertices(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/place-face") {
        sendJson(response, 200, placeReferenceFace(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/fit-envelope") {
        sendJson(response, 200, fitReferenceEnvelope(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/calibrate") {
        sendJson(response, 200, calibrateReferenceLayout(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/separation") {
        sendJson(response, 200, measureReferenceSeparation(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/defects") {
        sendJson(response, 200, locateReferenceDefects(await bodyJson(request, DEFECT_MAX_REQUEST_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/volume") {
        sendJson(response, 200, measureReferenceVolume(await bodyJson(request, VOLUME_MAX_REQUEST_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/surface-area") {
        sendJson(response, 200, measureReferenceSurfaceArea(await bodyJson(request, SURFACE_AREA_MAX_REQUEST_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/path") {
        sendJson(response, 200, measureReferencePath(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/angle") {
        sendJson(response, 200, measureReferenceAngle(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/measure") {
        sendJson(response, 200, measureReferenceLayout(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/align") {
        sendJson(response, 200, alignReferenceLayout(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/path-array") {
        sendJson(response, 200, arrayReferencePath(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/array") {
        sendJson(response, 200, arrayReferenceLayout(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/islands") {
        sendJson(response, 200, inspectReferenceIslands(await bodyJson(request, ISLAND_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/split-islands") {
        sendJson(response, 200, splitReferenceIslands(await bodyJson(request, ISLAND_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/cut") {
        sendJson(response, 200, cutReferenceLayout(await bodyJson(request, CUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/arrange") {
        sendJson(response, 200, moveReferenceArrangement(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/merge") {
        sendJson(response, 200, mergeReferenceLayouts(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/replace-source") {
        sendJson(response, 200, replaceReferenceSources(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/placements/export") {
        sendJson(response, 200, exportReferencePlacements(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/placements/apply") {
        sendJson(response, 200, applyReferencePlacements(await bodyJson(request, LAYOUT_MAX_FILE_BYTES + 32000)));
      } else if (request.method === "POST" && url.pathname === "/api/reference-layout/compose") {
        sendJson(response, 200, composeReferenceLayout(await bodyJson(request, LAYOUT_MAX_FILE_BYTES)));
      } else if (request.method === "GET" && ["/", "/reference-layout"].includes(url.pathname)) {
        await serveStatic(response, path.join(REPO, "ui/reference-layout"), "/");
      } else if (request.method === "GET" && ["/geometry/criteria.mjs","/geometry/inspect.mjs","/geometry/triangles.mjs","/geometry/proximity.mjs"].includes(url.pathname)) {
        await serveStatic(response, REPO, url.pathname);
      } else if (request.method === "GET" && url.pathname === "/workbench/design/habitat-a.json") {
        await serveStatic(response, path.join(REPO, "fixtures"), "/habitat-a.json");
      } else if (request.method === "GET" && url.pathname.startsWith("/workbench/")) {
        await serveStatic(response, path.join(REPO, "ui/workbench"), url.pathname.slice("/workbench".length));
      } else if (request.method === "GET" && url.pathname === "/reference-mesh") {
        await serveStatic(response, path.join(REPO, "ui/reference-mesh"), "/");
      } else if (request.method === "POST" && url.pathname === "/api/request/save") {
        sendJson(response, 200, await saveSpatial(workspace, await bodyJson(request)));
      } else if (request.method === "POST" && url.pathname === "/api/request/load") {
        sendJson(response, 200, await loadSpatial(workspace, await bodyJson(request)));
      } else if (request.method === "POST" && url.pathname === "/api/run") {
        sendJson(response, 200, await runSpatial(workspace, await bodyJson(request)));
      } else if (request.method === "POST" && url.pathname === "/api/reconcile") {
        sendJson(response, 200, await reconcileSpatial(workspace, await bodyJson(request)));
      } else if (request.method === "POST" && url.pathname === "/api/review") {
        sendJson(response, 200, await recordReview(workspace, await bodyJson(request)));
      } else if (request.method === "POST" && url.pathname === "/api/delivery/brief") {
        sendJson(response, 200, await freezeDeliveryBrief(workspace, await bodyJson(request)));
      } else if (request.method === "POST" && url.pathname === "/api/delivery/build") {
        const packageId = await buildDelivery(workspace, await bodyJson(request), (id) => loadVerifiedRun(workspace, id));
        sendJson(response, 200, await deliveryView(workspace, packageId));
      } else if (request.method === "GET" && url.pathname.startsWith("/api/delivery/")) {
        const match = /^\/api\/delivery\/(delivery-[a-f0-9]{64})(?:\/(bundle|reviewed\/([a-f0-9]{64})|file\/([a-zA-Z0-9.-]+)))?$/.exec(url.pathname);
        if (!match) throw new AdapterRejection("invalid-delivery-id", "Select an exact package or file download");
        const [, packageId, download, reviewDigest, filename] = match;
        const projection = await deliveryView(workspace, packageId);
        if (!download) {
          sendJson(response, 200, projection);
        } else {
          const delivery = await verifiedDelivery(workspace, packageId);
          const file = filename ? delivery.files.find((item) => item.name === filename) : null;
          if (filename && !file) throw new AdapterRejection("invalid-delivery-file", "File is not a member of the selected delivery");
          const review = reviewDigest ? projection.reviews.find((item) =>
            createHash("sha256").update(canonicalJson(item)).digest("hex") === reviewDigest) : null;
          if (reviewDigest && !review) throw new AdapterRejection("invalid-delivery-review", "Select a retained exact package review");
          const bytes = file ? file.text : serializedJson({
            contract_id: "moonmold.digital-delivery-bundle.v1",
            manifest: delivery.manifest,
            manifest_digest: delivery.manifest_digest,
            review_status: review?.decision ?? "pending",
            reviews: review ? [review] : [],
            file_contents: delivery.files,
          });
          response.writeHead(200, {
            "Content-Type": file?.media_type ?? "application/json; charset=utf-8",
            "Content-Length": Buffer.byteLength(bytes),
            "Content-Disposition": `attachment; filename="${filename ?? `${packageId}${reviewDigest ? `-${reviewDigest}` : ""}.json`}"`,
            "Cache-Control": "no-store",
          });
          response.end(bytes);
        }
      } else if (request.method === "GET") {
        if (!await serveStatic(response, builtUi, url.pathname)) {
          sendJson(response, 404, { error: "not-found" });
        }
      } else {
        sendJson(response, 404, { error: "not-found" });
      }
    } catch (error) {
      const rejection = error instanceof AdapterRejection
        ? error
        : new AdapterRejection("operator-error", error.message);
      sendJson(response, 400, {
        contract_id: "moonmold.operator-error.v1",
        code: rejection.code,
        message: rejection.message,
        details: rejection.details,
      });
    }
  });
}
