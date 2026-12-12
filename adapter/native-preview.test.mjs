import test from "node:test";
import assert from "node:assert/strict";
import { mkdtemp, readFile, readdir, writeFile, rm } from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { execFileSync } from "node:child_process";
import { nativePreview } from "./native-preview.mjs";

test("native preview selects local definitions and editable verification requires every companion", async (t) => {
  const root = await mkdtemp(path.join(os.tmpdir(), "design-"));
  t.after(() => rm(root, { recursive: true, force: true }));
  const source = path.resolve("ui/workbench/design/example.json"),
    request = JSON.parse(await readFile(source));
  const preview = JSON.parse(
    await nativePreview(root, { request, names: ["leg", "space"] }),
  );
  assert.ok(preview.leg.mesh.triangles.length >= 12);
  assert.equal(preview.leg.volume_mm3, 9600);
  assert.equal(preview.deck, undefined);
  assert.equal(preview.space.volume_mm3, undefined);
  assert.deepEqual(await readdir(root), []);
  const bin = path.resolve(
    "_build/native/release/build/cmd/native_cad/native_cad.exe",
  );
  const run = (verb) =>
    execFileSync(bin, [verb, source, root], { stdio: "pipe" });
  run("batch");
  run("verify-editable");
  const assembly = path.join(root, "assembly.json");
  await rm(assembly);
  run("verify");
  assert.throws(() => run("verify-editable"), /assembly.json/);
  const changed = structuredClone(request.assembly);
  changed.instances[0].frame.origin.z++;
  await writeFile(assembly, JSON.stringify(changed));
  assert.throws(() => run("verify-editable"), /assembly.json/);
  await writeFile(assembly, JSON.stringify(request.assembly));
  await rm(path.join(root, "leg.recipe.json"));
  assert.throws(() => run("verify-editable"), /leg.recipe.json/);
});
