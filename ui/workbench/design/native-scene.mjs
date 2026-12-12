// The design log retains its exact original string. This projection is the
// editable native document at the selected revision, never a mesh conversion.
export function currentNative(state) {
  const { nativeSource, request } = state;
  const defs = new Map(request.parts.map(d => [d.part, d]));
  const building = state.type === "building";
  const placed = request.assembly.instances.map(({ part, frame }) => {
    const { record, shape, moved } = defs.get(part);
    const { x, y, z } = frame.origin;
    if (building) return {
      ...record, dimensions:shape,
      position:{ ...record.position, xMm:x, yMm:y, zMm:z },
    };
    return {
      ...record,
      shape:moved || x || y || z ? ["Move", frame.origin, shape] : shape,
    };
  });
  if (building) return {...nativeSource, components:placed};
  let index = 0;
  return {
    ...nativeSource,
    objects:nativeSource.objects.map(o => o.presentation_only === true ? o : placed[index++]),
  };
}

const decode = bytes => JSON.parse(new TextDecoder("utf-8", {fatal:true}).decode(bytes));
const canonical = value => JSON.stringify(value, (_, v) =>
  v && typeof v === "object" && !Array.isArray(v)
    ? Object.fromEntries(Object.keys(v).sort().map(k => [k, v[k]])) : v,
);
async function hash(bytes) {
  const digest = new Uint8Array(await crypto.subtle.digest("SHA-256", bytes));
  return "sha256:" + Array.from(digest, n => n.toString(16).padStart(2, "0")).join("");
}

// Use the component STL as a review surface in the same mm/Z-up frame.
// Native exports have already applied the placements. Never apply them twice.
function surface(bytes, count) {
  if (!bytes || count < 1 || count > 500000 || bytes.length !== 84 + 50 * count)
    throw Error("Incomplete native review mesh");
  const data = new DataView(bytes.buffer, bytes.byteOffset, bytes.length);
  if (data.getUint32(80, true) !== count) throw Error("Inconsistent triangle count");
  const ids = new Map(), vertices = [], triangles = [];
  for (let i = 0; i < count; i++) {
    const face = [];
    for (let j = 0; j < 3; j++) {
      const start = 96 + 50 * i + 12 * j;
      const p = [0, 4, 8].map(k => data.getFloat32(start + k, true));
      if (!p.every(Number.isFinite)) throw Error("Invalid surface coordinate");
      const key = p.join(",");
      if (!ids.has(key)) {
        ids.set(key, vertices.length);
        vertices.push(p);
      }
      face.push(ids.get(key));
    }
    triangles.push(face);
  }
  return { vertices, triangles };
}

export async function reviewNative(state, send) {
  const source = currentNative(state);
  const payload = await send("/api/design/native", { source });
  if (payload.schema !== "moonmold.native-design-review.v1" ||
      payload.physical_authority !== false ||
      payload.input_digest !== await hash(new TextEncoder().encode(canonical(source))))
    throw Error("Native review does not match this source.");
  const files = new Map(), identities = {};
  for (const [name, file] of Object.entries(payload.files)) {
    const bytes = Uint8Array.from(atob(file.data), c => c.charCodeAt(0));
    if (!/^[A-Za-z0-9_.-]+$/.test(name) || file.digest !== await hash(bytes))
      throw Error("Review file digest mismatch");
    files.set(name, bytes);
    identities[name] = file.digest;
  }
  const report = decode(files.get("scene-manifest.json"));
  const scene = decode(files.get("model.scene.json"));
  const building = state.type === "building";
  if (report.schema !== "vectie.moonmold.native-scene.report.v1" ||
      report.construction_release !== false || report.physical_effects !== false ||
      report.simulation_evidence !== false || report.units !== "mm" ||
      report.coordinate_frame !== "z-up-right-handed" ||
      report.objects.length !== scene.objects.length ||
      canonical(building ? decode(files.get("input-plan.json")) : scene) !== canonical(source))
    throw Error("Invalid native review lineage");
  const world = new Map();
  for (const [i, facts] of report.objects.entries()) {
    if (facts.presentation_only) continue;
    const item = scene.objects[i];
    const placed = state.request.assembly.instances[world.size];
    const name = "part-" + i + ".stl";
    if (facts.id !== item.id || facts.id !== placed?.part || item.presentation_only !== false)
      throw Error("Missing or reordered review component");
    world.set(state.ids[world.size], {
      part:item.id,
      pose:JSON.stringify(placed.frame),
      local:{...facts, key:canonical(item), color:"#" + item.rgb.toString(16).padStart(6, "0"), file:name},
      ...surface(files.get(name), facts.triangles),
    });
  }
  if (world.size !== state.ids.length) throw Error("Missing native placements");
  const lineage = {
    schema:"moonmold.native-design-files.v1",
    input_digest:payload.input_digest,
    executable_digest:payload.executable_digest,
    files:identities,
    physical_authority:false,
    simulation_evidence:false,
    construction_release:false,
  };
  return {world, files, lineage};
}
