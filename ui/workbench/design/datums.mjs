import { closedBox } from "../../../geometry/proximity.mjs";
const verifiedBoxes = new WeakMap();
export function verifiedBox(p) {
  if (p.local.overview) return;
  if (!verifiedBoxes.has(p))
    verifiedBoxes.set(
      p,
      closedBox(p.triangles.map((t) => t.map((k) => p.vertices[k]))),
    );
  return verifiedBoxes.get(p);
}
const axes = ["x", "y", "z"];
export const planeAxes = (axis) => axes.filter((k) => k !== axis);
export function rectangle(bounds) {
  return (
    Array.isArray(bounds) &&
    bounds.length === 4 &&
    bounds.every(Number.isFinite) &&
    bounds[2] > bounds[0] &&
    bounds[3] > bounds[1]
  );
}
export function role(state, id) {
  const part = state.request.assembly.instances[state.ids.indexOf(id)].part;
  return (
    state.roles[id] ??
    (state.type === "reference"
      ? "unspecified"
      : state.request.envelopes.some((e) => e.part === part)
        ? "envelope"
        : "model")
  );
}
function plane(state, view, c, id, side) {
  const uv = planeAxes(c.axis);
  if (c.basis === "nominal") {
    const datum = state.datums[id]?.[c.axis];
    if (!datum) throw Error("Missing nominal datum · " + id);
    const { origin } =
      state.request.assembly.instances[state.ids.indexOf(id)].frame;
    const shift = (k) => origin[k] - datum.origin[k];
    return {
      name: datum.name,
      level: datum.level + shift(c.axis),
      extent: datum.extent.map((v, i) => v + shift(uv[i % 2])),
    };
  }
  if (role(state, id) !== "model") throw Error("Full model required · " + id);
  const p = view.world.get(id);
  if (p.local.overview) throw Error("Detailed geometry required");
  const box = verifiedBox(p);
  if (!box) throw Error("Verified axis-aligned box required · " + id);
  const limits = (key) => uv.map((k) => box[key][axes.indexOf(k)]);
  return {
    name: side,
    level: box[side][axes.indexOf(c.axis)],
    extent: [...limits("lo"), ...limits("hi")],
  };
}
// Distances are signed along the chosen world axis. A and B are ordered.
// Explicit nominal planes have no triangle witnesses.
export function directional(state, view, c) {
  const a = plane(state, view, c, c.id, "hi"),
    b = plane(state, view, c, c.other, "lo");
  for (const p of [a, b])
    if (
      !c.footprint.every((v, i) =>
        i < 2 ? v >= p.extent[i] : v <= p.extent[i],
      )
    )
      throw Error("Footprint exceeds datum coverage · " + p.name);
  const distance_mm = b.level - a.level;
  if (!Number.isFinite(distance_mm)) throw Error("Invalid datum separation");
  return {
    distance_mm,
    planes: [a, b],
    axis: c.axis,
    footprint: c.footprint,
    basis: c.basis,
    finding: distance_mm < c.minimum ? "below minimum" : "meets minimum",
  };
}
