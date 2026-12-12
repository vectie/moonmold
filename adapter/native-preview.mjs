import { execFile } from "node:child_process";
import { promisify } from "node:util";
import { mkdtemp, readFile, rm, stat, writeFile } from "node:fs/promises";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { AdapterRejection } from "./protocol.mjs";

const run = promisify(execFile);
const root = fileURLToPath(new URL("../", import.meta.url));

// Only the fixed native mesh projection is available here. Neither paths nor
// command tokens are taken from the request. Each job owns a fresh directory.
export async function nativePreview(workspace, input) {
  if (
    !Array.isArray(input?.names) ||
    input.names.length > 640 ||
    !input.names.every(
      (name) => typeof name === "string" && /^[a-zA-Z0-9_-]{1,64}$/.test(name),
    ) ||
    input.request?.schema !== "vectie.moonmold.native-cad.batch.v1"
  ) {
    throw new AdapterRejection(
      "invalid-preview",
      "Select a native batch and its definition names.",
    );
  }
  const dir = await mkdtemp(join(workspace, ".moonmold-preview-"));
  try {
    const source = join(dir, "input.json"),
      target = join(dir, "mesh.json");
    await writeFile(source, JSON.stringify(input), { flag: "wx" });
    try {
      await run(
        "moon",
        [
          "run",
          "--target",
          "native",
          "--release",
          "cmd/native_cad",
          "--",
          "preview",
          source,
          target,
        ],
        { cwd: root, timeout: 90000, maxBuffer: 65536 },
      );
    } catch (error) {
      const reason = error.stderr?.match(
        /(?:invalid (?:part|envelope|assembly|native CAD)[^"\n]*|unknown preview definition|open mesh: [\w-]+|select fewer definitions for preview)/,
      )?.[0];
      throw new AdapterRejection(
        "preview-failed",
        reason ||
          "Native CAD preview failed. Check the recipe, dimensions and local MoonBit installation.",
      );
    }
    if ((await stat(target)).size > 64_000_000)
      throw new AdapterRejection(
        "preview-limit",
        "Preview exceeds the mesh budget.",
      );
    return await readFile(target);
  } finally {
    await rm(dir, { recursive: true, force: true });
  }
}
