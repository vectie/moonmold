const sub = (a, b) => a.map((n, i) => n - b[i]);
const dot = (a, b) => a.reduce((sum, n, i) => sum + n * b[i], 0);
const cross = (a, b) => [
  a[1] * b[2] - a[2] * b[1],
  a[2] * b[0] - a[0] * b[2],
  a[0] * b[1] - a[1] * b[0],
];
const at = (a, d, t) => a.map((n, i) => n + d[i] * t);
const clamp = (n) => Math.max(0, Math.min(1, n));
const edges = (t) => [
  [t[0], t[1]],
  [t[1], t[2]],
  [t[2], t[0]],
];
const distance = (a, b) => Math.hypot(...sub(a, b));

// Work in each triangle's scaled local coordinates. No snapping tolerance is
// used: representable tiny positive gaps are not deliberately rounded to zero.
function plane(triangle) {
  const [a, b, c] = triangle,
    ab = sub(b, a),
    ac = sub(c, a);
  const scale = Math.max(Math.hypot(...ab), Math.hypot(...ac));
  if (!scale) return null;
  const u = ab.map((n) => n / scale),
    v = ac.map((n) => n / scale),
    normal = cross(u, v);
  const length = Math.hypot(...normal);
  if (!length) return null;
  return { origin: a, u, v, scale, normal: normal.map((n) => n / length) };
}
function inside(point, p) {
  const w = sub(point, p.origin).map((n) => n / p.scale);
  return (
    dot(cross(p.u, w), p.normal) >= 0 &&
    dot(cross(w, p.v), p.normal) >= 0 &&
    dot(cross(sub(p.v, p.u), sub(w, p.u)), p.normal) >= 0
  );
}
function closestSegment(point, a, b) {
  const d = sub(b, a),
    length = dot(d, d);
  return length ? at(a, d, clamp(dot(sub(point, a), d) / length)) : [...a];
}
function closestTriangle(point, triangle, p) {
  if (p) {
    const projected = at(point, p.normal, -dot(sub(point, p.origin), p.normal));
    if (inside(projected, p)) return projected;
  }
  let best = null,
    minimum = Infinity;
  for (const [a, b] of edges(triangle)) {
    const candidate = closestSegment(point, a, b),
      d = distance(point, candidate);
    if (d < minimum) {
      best = candidate;
      minimum = d;
    }
  }
  return best;
}
function edgeIntersection(a, b, p) {
  if (!p) return null;
  const d = sub(b, a),
    denominator = dot(d, p.normal);
  if (denominator === 0) return null; // coplanar contact is covered by endpoints/edges
  const t = dot(sub(p.origin, a), p.normal) / denominator;
  if (t < 0 || t > 1) return null;
  const point = at(a, d, t);
  return inside(point, p) ? point : null;
}
// Closest points of two closed segments, including zero-length edges.
function segmentPair(a, b, c, d) {
  const u = sub(b, a),
    v = sub(d, c),
    w = sub(a, c);
  const aa = dot(u, u),
    bb = dot(u, v),
    cc = dot(v, v),
    dd = dot(u, w),
    ee = dot(v, w);
  if (!aa) return [[...a], closestSegment(a, c, d)];
  if (!cc) return [closestSegment(c, a, b), [...c]];
  const determinant = aa * cc - bb * bb;
  let s = determinant > 0 ? clamp((bb * ee - cc * dd) / determinant) : 0;
  let t = (bb * s + ee) / cc;
  if (t < 0) {
    t = 0;
    s = clamp(-dd / aa);
  } else if (t > 1) {
    t = 1;
    s = clamp((bb - dd) / aa);
  }
  return [at(a, u, s), at(c, v, t)];
}
export function trianglePair(a, b) {
  const pa = plane(a),
    pb = plane(b);
  for (const [x, y] of edges(a)) {
    const point = edgeIntersection(x, y, pb);
    if (point) return { a: point, b: [...point], distance: 0 };
  }
  for (const [x, y] of edges(b)) {
    const point = edgeIntersection(x, y, pa);
    if (point) return { a: point, b: [...point], distance: 0 };
  }
  let best = { distance: Infinity };
  const consider = (x, y) => {
    const d = distance(x, y);
    if (d < best.distance) best = { a: x, b: y, distance: d };
  };
  for (const point of a) consider([...point], closestTriangle(point, b, pb));
  for (const point of b) consider(closestTriangle(point, a, pa), [...point]);
  for (const [a0, a1] of edges(a))
    for (const [b0, b1] of edges(b)) consider(...segmentPair(a0, a1, b0, b1));
  return best;
}
