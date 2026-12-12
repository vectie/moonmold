import { MeshCache } from "./reuse.mjs";
import { definitions, digest } from "./document.mjs";
import { overview, transform } from "./overview.mjs";
import { currentNative, reviewNative } from "./native-scene.mjs";
const coordinates = (v) => [v.x, v.y, v.z];
const reflected = ({ x, y, z }) =>
  x.x * (y.y * z.z - y.z * z.y) -
    x.y * (y.x * z.z - y.z * z.x) +
    x.z * (y.x * z.y - y.y * z.x) <
  0;

export async function post(path, input, signal) {
  const response = await fetch(path, {
    signal,
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify(input),
  });
  const result = await response.json();
  if (!response.ok && path === "/api/design/native") {
    const zh = globalThis.navigator?.language?.startsWith("zh");
    const messages = {
      "invalid-plan": [
        "Check the dimensions, positions and reference metadata.",
        "请核对尺寸、位置和参考资料。",
      ],
      "native-cad-failed": [
        "Check the dimensions, solid geometry and camera settings.",
        "请核对尺寸、实体几何和相机设置。",
      ],
      "unavailable-input": [
        "Check the workspace and referenced files.",
        "请核对工作区和引用的文件。",
      ],
      "review-limit": [
        "Review exceeds 32 MiB. Use a smaller assembly or the native CLI.",
        "审查文件超过 32 MiB。请缩小装配规模或使用原生命令行。",
      ],
    };
    if (Object.hasOwn(messages, result.code))
      throw Error(messages[result.code][zh ? 1 : 0]);
  }
  if (!response.ok) throw Error(result.message || "Geometry unavailable");
  return result;
}

function place(local, frame) {
  const vertices = local.vertices.map((v) => transform(v, frame));
  const triangles = reflected(frame)
    ? local.triangles.map(([i, j, k]) => [i, k, j])
    : local.triangles;
  return { vertices, triangles };
}

export async function project(state, previous, send = post, focus = []) {
  const { request, ids, profile } = state;
  if (previous?.sourceHash !== state.sourceHash) previous = null;
  if (state.type === "scene" && !ids.length)
    return {
      world: new Map(),
      scene: null,
      requested: [],
      large: false,
      sourceHash: state.sourceHash,
    };
  if (state.nativeSource) {
    const review = await reviewNative(state, send);
    return {
      ...review,
      sourceHash: state.sourceHash,
      scene: placedScene(review.world, ids),
      requested: request.assembly.instances.map((i) => i.part),
      large: false,
    };
  }
  if (state.type === "reference")
    return projectReference(state, previous, send);
  const defs = definitions(state),
    local = new Map(),
    requested = [];
  const keys = new Map();
  const large =
    !profile &&
    (ids.length > 32 ||
      defs.size > 32 ||
      JSON.stringify(request).length > 350000);
  const cache = large
    ? (previous?.cache ?? new MeshCache(state.sourceHash))
    : undefined;
  const detail = new Set(
    focus.map((id) => request.assembly.instances[ids.indexOf(id)]?.part),
  );
  const lightweight = new Map();
  for (const [name, d] of defs) {
    const key = JSON.stringify([
      state.type,
      profile || d.shape,
      request.parts.includes(d),
    ]);
    keys.set(name, key);
    if (previous?.local.get(name)?.key === key)
      local.set(name, previous.local.get(name));
    else if (!large || detail.has(name)) {
      const cached = cache?.get(name, key);
      if (cached) local.set(name, cached);
      else requested.push(name);
    }
  }
  if (profile) {
    if (requested.length) {
      const mesh = await send("/api/reference-profile/extrude", profile);
      local.set(profile.name, {
        key: keys.get(profile.name),
        vertices: mesh.vertices,
        triangles: mesh.triangles,
      });
    }
  } else {
    // Even a pose-only change goes through the native batch validator.
    const rows = await send("/api/design/preview", {
      request,
      names: requested,
    });
    for (const name of requested) {
      if (!Object.hasOwn(rows, name)) throw Error("Missing mesh for " + name);
      const { mesh, ...facts } = rows[name];
      local.set(name, {
        key: keys.get(name),
        ...facts,
        vertices: mesh.vertices.map(coordinates),
        triangles: mesh.triangles,
      });
    }
  }
  const world = new Map();
  if (large)
    for (const [name, def] of defs) {
      const prior = previous?.lightweight.get(name);
      lightweight.set(
        name,
        prior?.key === keys.get(name)
          ? prior
          : { ...overview(def.shape), key: keys.get(name) },
      );
      if (!detail.has(name)) {
        if (local.has(name)) cache.put(name, local.get(name));
        local.delete(name);
      }
    }
  let total = 0;
  for (const [i, instance] of request.assembly.instances.entries()) {
    const { part, frame } = instance,
      id = ids[i],
      shape =
        large && !focus.includes(id) ? lightweight.get(part) : local.get(part);
    if (!shape?.triangles.length) throw Error("No geometry for " + part);
    total += shape.triangles.length;
    if (total > 750000)
      throw Error(
        "Preview exceeds 750,000 placed triangles. Open a smaller assembly.",
      );
    const prior = previous?.world.get(id),
      pose = JSON.stringify(frame);
    const same = prior?.local === shape && prior.pose === pose;
    world.set(
      id,
      same ? prior : { ...place(shape, frame), local: shape, pose, part },
    );
  }
  if (
    previous &&
    ids.every(
      (id, i) =>
        previous.scene.parts[i]?.id === id &&
        previous.world.get(id) === world.get(id),
    )
  )
    return { ...previous, local, lightweight, requested, cache };
  return {
    scene: placedScene(world, ids),
    sourceHash: state.sourceHash,
    cache,
    local,
    world,
    requested,
    lightweight,
    large,
  };
}

export function placedScene(world, ids) {
  const scene = { vertices: [], triangles: [], parts: [] };
  for (const id of ids) {
    const item = world.get(id);
    const offset = scene.vertices.length;
    scene.parts.push({
      id,
      source_name: id,
      triangle_range: {
        start: scene.triangles.length,
        count: item.triangles.length,
      },
    });
    for (const v of item.vertices) scene.vertices.push(v);
    for (const face of item.triangles)
      scene.triangles.push(face.map((k) => offset + k));
  }
  return scene;
}

async function projectReference(state, previous, send) {
  const layout = activeSource(state);
  const projection = await send("/api/reference-layout/compose", layout);
  const world = new Map(),
    scene = {
      vertices: projection.vertices,
      triangles: projection.triangles,
      parts: [],
    };
  for (const [i, p] of projection.parts.entries()) {
    const id = state.ids[i],
      pose = JSON.stringify(p.transform),
      prior = previous?.world.get(id);
    scene.parts.push({ id, source_name: id, triangle_range: p.triangle_range });
    const a = p.vertex_range,
      b = p.triangle_range;
    if (prior?.pose === pose && prior.local.key === p.source_sha256) {
      world.set(id, prior);
      continue;
    }
    world.set(id, {
      part: p.id,
      pose,
      local: {
        key: p.source_sha256,
        losses: p.losses,
        source_sha256: p.source_sha256,
      },
      vertices: scene.vertices.slice(a.start, a.start + a.count),
      triangles: scene.triangles
        .slice(b.start, b.start + b.count)
        .map((face) => face.map((k) => k - a.start)),
    });
  }
  return {
    scene,
    world,
    requested: [],
    large: false,
    sourceHash: state.sourceHash,
  };
}

export function activeSource(state) {
  if (state.nativeSource) return currentNative(state);
  if (state.type === "reference") {
    const defs = definitions(state);
    return {
      contract_id: "moonmold.reference-layout.v1",
      name: state.request.project,
      instances: state.request.assembly.instances.map(({ part, frame }) => {
        const item = defs.get(part).reference;
        return {
          ...item,
          transform: {
            ...item.transform,
            translation_mm: coordinates(frame.origin),
          },
        };
      }),
    };
  }
  if (state.profile) return state.profile;
  if (state.type === "recipe") return recipe(state.request.parts[0]);
  return state.request;
}
export function recipe(def) {
  return {
    schema: "vectie.moonmold.shape.v1",
    units: "mm",
    part: def.part,
    shape: def.shape,
  };
}
const identities = new WeakMap();
export async function inputIdentities(projection, check) {
  return Promise.all(
    [check.id, check.other].map(async (id) => {
      const surface = projection.world.get(id);
      const { part, pose, local } = surface;
      if (identities.has(surface)) return { id, ...identities.get(surface) };
      if (local.overview)
        throw Error("Load original geometry before measuring.");
      const identity = local.source_sha256
        ? { reference_sha256: local.source_sha256, losses: local.losses }
        : { definition_sha256: await digest(local.key) };
      const mesh_sha256 = await digest(
        JSON.stringify([
          projection.world.get(id).vertices,
          projection.world.get(id).triangles,
        ]),
      );
      const facts = {
        part,
        pose: JSON.parse(pose),
        ...identity,
        mesh_sha256,
        sealed_numerical_loops: local.sealed_numerical_loops,
      };
      identities.set(surface, facts);
      return { id, ...facts };
    }),
  );
}
export async function inspectionReport(doc, projection, check, result) {
  const inputs = await inputIdentities(projection, check);
  return {
    schema: "moonmold.design-observation.v1",
    revision: doc.log.head,
    source_sha256: doc.log.source_sha256,
    inputs,
    check,
    result,
    units: "mm",
    scope:
      "Digital surfaces. Solid relation available for verified axis-aligned boxes only.",
    physical_authority: false,
  };
}
