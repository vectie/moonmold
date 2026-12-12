#!/usr/bin/env node
import { runBuildingExperiment } from "../adapter/experiment.mjs";
import { runNativeBuilding } from "../adapter/native-building.mjs";
import { requireSupportedPath } from "../adapter/protocol.mjs";
import { attestFlow, executeFlow } from "../adapter/flow.mjs";

function exactArguments(keys, offset) {
  const values = new Map();
  const args = process.argv.slice(offset);
  for (let i = 0; i < args.length; i += 2) {
    const key = args[i], value = args[i + 1];
    if (!keys.includes(key) || values.has(key) || !value || value.startsWith("--")) {
      throw new Error("Unexpected, duplicate or incomplete option. Expected " + keys.join(", "));
    }
    if (key !== "--attestor-id") requireSupportedPath(value);
    values.set(key, value);
  }
  for (const key of keys) if (!values.has(key)) throw new Error("missing " + key);
  return key => values.get(key);
}

const command = process.argv[2];
const subcommand = process.argv[3];
if (!["build", "native-build", "reference-build", "flow-adapter"].includes(command)) {
  process.stderr.write(
    "usage: moonmold <build|native-build|reference-build|flow-adapter execute|flow-adapter attest> [options]\n",
  );
  process.exitCode = 2;
} else {
  try {
    const argument = command !== "flow-adapter"
      ? exactArguments(["--input", "--output", "--workspace-root"], 3)
      : exactArguments(["--workspace", "--request", "--result", ...(subcommand === "execute"
        ? ["--artifact"] : ["--attestation", "--attestor-id", "--draft", "--final"])], 4);
    if (command === "reference-build") {
      const report = await runBuildingExperiment({
        inputPath: argument("--input"),
        outputRoot: argument("--output"),
        workspaceRoot: argument("--workspace-root")
      });
      process.stdout.write(`${JSON.stringify({
        accepted: report.output.accepted,
        planId: report.input.planId,
        finalSceneDigest: report.output.finalSceneDigest,
        operationCount: report.output.operationCount,
        procedureId: report.procedureId
      }, null, 2)}\n`);
      if (!report.output.accepted) process.exitCode = 1;
    } else if (command === "build" || command === "native-build") {
      const evidence = await runNativeBuilding({
        inputPath: argument("--input"),
        outputRoot: argument("--output"),
        workspaceRoot: argument("--workspace-root")
      });
      process.stdout.write(`${JSON.stringify({
        accepted: evidence.accepted,
        outcome: evidence.outcome,
        evidenceClass: evidence.evidenceClass,
        planId: evidence.planId,
        objectCount: evidence.objectCount,
        outputs: Object.keys(evidence.outputs),
        physicalEffects: evidence.physicalEffects
      }, null, 2)}\n`);
      if (!evidence.accepted) process.exitCode = 1;
    } else if (subcommand === "execute") {
      await executeFlow({
        workspace: argument("--workspace"),
        requestRef: argument("--request"),
        resultRef: argument("--result"),
        draftRef: argument("--artifact"),
      });
    } else if (subcommand === "attest") {
      await attestFlow({
        workspace: argument("--workspace"),
        requestRef: argument("--request"),
        resultRef: argument("--result"),
        attestationRef: argument("--attestation"),
        attestorId: argument("--attestor-id"),
        draftRef: argument("--draft"),
        finalRef: argument("--final"),
      });
    } else {
      throw new Error("flow-adapter requires execute or attest");
    }
  } catch (error) {
    process.stderr.write(`${JSON.stringify({
      accepted: false,
      code: error.code ?? "unexpected-error",
      message: error.message
    })}\n`);
    process.exitCode = 1;
  }
}
