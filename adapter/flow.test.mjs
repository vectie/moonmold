import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { mkdtemp, readFile, readdir, rm, writeFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import test from "node:test";
import { executeFlow, attestFlow } from "./flow.mjs";
import { createMcpHandler } from "./mcp.mjs";
import { requireSupportedPath } from "./protocol.mjs";

const root = fileURLToPath(new URL("../", import.meta.url));
const cli = (...args) => spawnSync(process.execPath, ["bin/moonmold.mjs", ...args], {
  cwd: root, encoding: "utf8",
});

test("CLI and MCP expose no external project provider or implicit conversion", async () => {
  for (const command of ["live-blender", "live-flow"]) {
    const response = cli(command);
    assert.equal(response.status, 2);
    assert.doesNotMatch(response.stderr, /live-|blender/i);
  }
  const args = ["--workspace-root", root, "--input", "fixtures/habitat-a.json", "--output", "out.BLEND"];
  assert.equal(JSON.parse(cli("build", ...args).stderr).code, "unsupported-format");
  assert.equal(cli("build", ...args, "--backend", "external").status, 1);
  const flow = cli("flow-adapter", "execute", "--workspace", root, "--request", "request.json",
    "--result", "result.json", "--artifact", "draft.json", "--format", "blend");
  assert.match(JSON.parse(flow.stderr).message, /Unexpected/);
  const handle = createMcpHandler();
  const call = (name, args) => handle({ jsonrpc:"2.0", id:1, method:"tools/call", params:{name,arguments:args} });
  assert.equal((await call("moonmold_live_building", {})).error.data.moonmoldCode, "unsupported-tool");
  const response = await call("moonmold_native_building", {
    authority:"workspace-mutation", requestId:"a", idempotencyKey:"b", timeoutMs:2000,
    workspaceRoot:root, inputPath:"input.blend", outputRoot:"output",
  });
  assert.equal(response.error.data.moonmoldCode, "unsupported-format");
  assert.throws(() => requireSupportedPath("outputs/model.blend1"), {code:"unsupported-format"});
});

test("Flow rejects retired contracts before reserving a run, including attestation", async t => {
  const workspace = await mkdtemp(root + ".flow-rejection-");
  t.after(() => rm(workspace, {recursive:true, force:true}));
  const args = {workspace,requestRef:"request.json",resultRef:"result.json",draftRef:"draft.json",
    attestationRef:"receipt.json", attestorId:"test", finalRef:"final.json"};
  const request = JSON.parse(await readFile(root+"fixtures/primitive-flow-request.json","utf8"));
  for (const operation of ["live-building","moonmold/primitive.build@0.3.0"]) {
    await writeFile(workspace+"/request.json",JSON.stringify({...request,operation}));
    await assert.rejects(executeFlow(args), {code:"invalid-flow-contract"});
    await assert.rejects(attestFlow(args), {code:"invalid-flow-contract"});
  }
  await writeFile(workspace+"/request.json",JSON.stringify(request));
  await assert.rejects(executeFlow({...args,draftRef:"model.blend"}), {code:"unsupported-format"});
  assert.deepEqual(await readdir(workspace), ["request.json"]);
});
