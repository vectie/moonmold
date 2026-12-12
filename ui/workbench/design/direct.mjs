import { bounds } from "./coverage.mjs";
import { occurrence, definitions } from "./model.mjs";
import { nextId } from "./objects.mjs";
import { verifiedBox, role } from "./datums.mjs";

export const axes = ["x", "y", "z"];
const dot = (a, b) => a.reduce((s, x, i) => s + x * b[i], 0);
const sub = (a, b) => a.map((x, i) => x - b[i]);
const cross = (a, b) => [
  a[1] * b[2] - a[2] * b[1],
  a[2] * b[0] - a[0] * b[2],
  a[0] * b[1] - a[1] * b[0],
];
export const snap = (n, step = 1) =>
  Number((Math.round(n / step) * step).toFixed(9));
// Mirror the viewer's Z-up normalization and perspective in CSS pixels.
export function coordinates(camera, prepared, w, h) {
  const { center, span } = prepared ?? { center: [0, 0, 0], span: 150 };
  const { view: v, projection: p } = camera.matrices(w / h);
  const [x, y, z] = [0, 1, 2].map((k) => [v[k], -v[k + 8], v[k + 4]]);
  // WebGL stores the view as float32. Invert that matrix rather than assuming
  // its rounded basis is still exactly orthogonal.
  const det = dot(x, cross(y, z));
  const [uAxis, vAxis, wAxis] = [cross(y, z), cross(z, x), cross(x, y)].map(
    (a) => a.map((n) => n / det),
  );
  const eye = center.map(
    (n, k) =>
      n - ((v[12] * uAxis[k] + v[13] * vAxis[k] + v[14] * wAxis[k]) * span) / 2,
  );
  const f = (p[5] * h) / 2;
  function screen(point) {
    const a = sub(point, eye),
      d = -dot(a, z);
    return d > span * 0.0025
      ? [w / 2 + (dot(a, x) * f) / d, h / 2 - (dot(a, y) * f) / d]
      : null;
  }
  const ray = ([u, t]) =>
    wAxis.map(
      (n, k) => -n + ((u - w / 2) * uAxis[k] + (h / 2 - t) * vAxis[k]) / f,
    );
  function plane(pixel, level = 0) {
    const dir = ray(pixel);
    if (Math.abs(dir[2]) < 1e-5) return;
    const t = (level - eye[2]) / dir[2];
    if (t > 0 && t < 50 * span) return eye.map((n, k) => n + t * dir[k]);
  }
  function along(pixel, base, k) {
    const a = screen(base),
      b = screen(base.map((v, i) => v + (i === k ? span * 0.05 : 0)));
    if (!a || !b || Math.hypot(...sub(a, b)) < 2) return;
    const r = ray(pixel),
      q = sub(base, eye);
    const denom = dot(r, r) - r[k] * r[k];
    if (denom > 1e-8) return (r[k] * dot(q, r) - q[k] * dot(r, r)) / denom;
  }
  return { screen, plane, ray, eye, along, span };
}
// Reject missed parts before intersecting detailed triangles.
function intersects(part, eye, dir) {
  const { lo, hi } = bounds(part);
  let near = 0,
    far = Infinity;
  for (let k = 0; k < 3; k++) {
    if (dir[k] === 0) {
      if (eye[k] < lo[k] || eye[k] > hi[k]) return false;
      continue;
    }
    const a = (lo[k] - eye[k]) / dir[k],
      b = (hi[k] - eye[k]) / dir[k];
    near = Math.max(near, Math.min(a, b));
    far = Math.min(far, Math.max(a, b));
    if (near > far) return false;
  }
  return true;
}
// Run only on a tap. Keep one nearest original triangle per occurrence.
export function hits(world, visible, frame, pixel) {
  const dir = frame.ray(pixel),
    result = [];
  for (const id of visible) {
    const part = world.get(id);
    if (!part || !intersects(part, frame.eye, dir)) continue;
    let best = Infinity,
      face;
    for (const [i, j, k] of part.triangles) {
      const a = part.vertices[i],
        b = sub(part.vertices[j], a),
        c = sub(part.vertices[k], a);
      const p = cross(dir, c),
        det = dot(b, p);
      if (!det) continue;
      const t = sub(frame.eye, a),
        u = dot(t, p) / det;
      if (u < 0 || u > 1) continue;
      const q = cross(t, b),
        v = dot(dir, q) / det;
      if (v < 0 || u + v > 1) continue;
      const depth = dot(c, q) / det;
      if (depth > frame.span * 0.0025 && depth < best) {
        best = depth;
        face = [i, j, k];
      }
    }
    if (face) result.push({ id, depth: best, face });
  }
  return result.sort((a, b) => a.depth - b.depth);
}
export function faceGap(state, world, first, second) {
  function side({ id, face }) {
    const p = world.get(id);
    if (!p || p.local.overview || role(state, id) !== "model") return;
    const box = verifiedBox(p);
    if (!box) return;
    for (const k of [0, 1, 2])
      for (const end of ["lo", "hi"])
        if (face.every((i) => p.vertices[i][k] === box[end][k]))
          return { id, k, end, box };
  }
  let a = side(first),
    b = side(second);
  if (!a || !b || a.id === b.id || a.k !== b.k || a.end === b.end) return;
  if (a.end === "lo") [a, b] = [b, a];
  const k = a.k,
    uv = [0, 1, 2].filter((i) => i !== k);
  if (a.box.hi[k] > b.box.lo[k]) return;
  const lo = uv.map((i) => Math.max(a.box.lo[i], b.box.lo[i])),
    hi = uv.map((i) => Math.min(a.box.hi[i], b.box.hi[i]));
  if (lo.some((n, i) => n >= hi[i])) return;
  return {
    kind: "axisGap",
    id: a.id,
    other: b.id,
    name: a.id + "–" + b.id + " " + axes[k].toUpperCase(),
    basis: "boxes",
    axis: axes[k],
    purpose: "clearance",
    minimum: 0,
    footprint: [...lo, ...hi],
  };
}
export function body(state, id) {
  const instance = occurrence(state, id),
    { shape } = definitions(state).get(instance.part);
  const origin = { ...instance.frame.origin };
  if (state.type === "scene") {
    if (shape[0] === "Box")
      return {
        kind: "box",
        origin,
        width: shape[1],
        depth: shape[2],
        height: shape[3],
      };
    if (shape[0] === "Cylinder" && shape[1] === shape[2])
      return { kind: "cylinder", origin, diameter: shape[1], height: shape[3] };
  }
  return { kind: "move", origin };
}
export const dimensions = (kind) =>
  kind === "box"
    ? ["width", "depth", "height"]
    : kind === "cylinder"
      ? ["diameter", "height"]
      : [];
export function edits(state, id, tool, value) {
  const { origin, kind } = value;
  if (tool === "duplicate")
    return [{ kind: "duplicate", id: nextId(state), source: id, origin }];
  if (tool === "box" || tool === "cylinder")
    return [
      {
        ...value,
        kind: tool === "box" ? "addBox" : "addCylinder",
        id: nextId(state),
      },
    ];
  const before = body(state, id);
  const actions = axes
    .filter((k) => before.origin[k] !== origin[k])
    .map((field) => ({ kind: "move", id, field, value: origin[field] }));
  if (tool === "resize") {
    const fields =
      kind === "box" ? dimensions(kind) : ["diameter", "diameter", "height"];
    fields.forEach((name, field) => {
      if (value[name] !== before[name])
        actions.push({ kind: "parameter", id, field, value: value[name] });
    });
  }
  return actions;
}
export function resize(base, k, sign, delta, step) {
  const b = structuredClone(base),
    c = b.kind === "cylinder" && k !== 2;
  const name = c ? "diameter" : ["width", "depth", "height"][k];
  const size = Math.max(
    step,
    snap(base[name] + sign * delta * (c ? 2 : 1), step),
  );
  if (!c && sign < 0)
    b.origin[axes[k]] = Number(
      (base.origin[axes[k]] + base[name] - size).toFixed(9),
    );
  b[name] = size;
  return b;
}
