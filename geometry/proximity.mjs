import { trianglePair } from "./triangles.mjs";

export const PAIR_LIMIT = 250_000;
const AXES = [0, 1, 2];

// Immutable local triangle arrays can share a tree across repeated queries.
// Never cache a reference layout by mutable ID alone.
const trees = new WeakMap();
function bounds(points) {
  const lo = [Infinity, Infinity, Infinity],
    hi = [-Infinity, -Infinity, -Infinity];
  for (const p of points)
    for (let k = 0; k < 3; k++) {
      if (p[k] < lo[k]) lo[k] = p[k];
      if (p[k] > hi[k]) hi[k] = p[k];
    }
  return { lo, hi };
}

function branch(entries) {
  const node = bounds(entries.flatMap((e) => [e.lo, e.hi]));
  node.size = entries.length;
  if (entries.length <= 6) return { ...node, entries };
  const span = AXES.map((k) => node.hi[k] - node.lo[k]);
  const axis = span.indexOf(Math.max(...span));
  const mid = entries.length >> 1;
  entries.sort(
    (a, b) =>
      a.lo[axis] + a.hi[axis] - (b.lo[axis] + b.hi[axis]) || a.index - b.index,
  );
  node.left = branch(entries.slice(0, mid));
  node.right = branch(entries.slice(mid));
  return node;
}
function tree(triangles) {
  if (!trees.has(triangles))
    trees.set(
      triangles,
      branch(triangles.map((points, index) => ({ ...bounds(points), index }))),
    );
  return trees.get(triangles);
}
function lower(a, b) {
  let d = 0;
  for (let k = 0; k < 3; k++) {
    const gap = Math.max(0, a.lo[k] - b.hi[k], b.lo[k] - a.hi[k]);
    d += gap * gap;
  }
  return d;
}

export function nearest(a, b) {
  if (!a.length || !b.length || a.length + b.length > 200000)
    throw Error("Select two nonempty surfaces within the indexing budget.");
  let best = { distance: Infinity },
    indexA = -1,
    indexB = -1,
    examined = 0,
    visits = 0;
  const incomplete = () => {
    throw Error(
      "Incomplete surface search. Budget exceeded, requested " +
        a.length * b.length +
        " possible pairs. Select smaller components.",
    );
  };
  function test(i, j) {
    if (examined === PAIR_LIMIT) incomplete();
    examined++;
    const pair = trianglePair(a[i], b[j]);
    if (
      pair.distance < best.distance ||
      (pair.distance === best.distance &&
        (i < indexA || (i === indexA && j < indexB)))
    ) {
      best = pair;
      indexA = i;
      indexB = j;
    }
  }
  if (a.length * b.length <= 4096) {
    outer: for (let i = 0; i < a.length; i++)
      for (let j = 0; j < b.length; j++) {
        test(i, j);
        if (best.distance === 0) break outer;
      }
  } else {
    const first = tree(a),
      second = tree(b);
    // Pad the bound only. Never snap the measured distance to zero.
    const allowance =
      64 *
      Number.EPSILON *
      Math.max(
        1,
        ...[...first.lo, ...first.hi, ...second.lo, ...second.hi].map(Math.abs),
      );
    const skip = (x, y) => {
      if (++visits > 2000000) incomplete();
      return lower(x, y) > (best.distance + allowance) ** 2;
    };
    function visit(x, y) {
      if (skip(x, y)) return;
      if (x.entries && y.entries) {
        for (const i of x.entries)
          for (const j of y.entries) if (!skip(i, j)) test(i.index, j.index);
        return;
      }
      if (x.size >= y.size) {
        const near = lower(x.left, y) <= lower(x.right, y);
        visit(near ? x.left : x.right, y);
        visit(near ? x.right : x.left, y);
      } else {
        const near = lower(x, y.left) <= lower(x, y.right);
        visit(x, near ? y.left : y.right);
        visit(x, near ? y.right : y.left);
      }
    }
    visit(first, second);
  }
  if (!Number.isFinite(best.distance))
    throw Error("No finite surface distance.");
  return { best, indexA, indexB, examined };
}

// Certify only rectangular shells. Require every oriented edge to have one
// reverse, every triangle on a box face, and full area per face.
export function closedBox(tris) {
  const box = bounds(tris.flat()),
    size = AXES.map((k) => box.hi[k] - box.lo[k]);
  if (!size.every((d) => Number.isFinite(d) && d > 0)) return null;
  const edges = new Set(),
    area = Array(6).fill(0);
  let winding = 0;
  for (const pts of tris) {
    const k = AXES.find(
      (k) =>
        pts.every((p) => p[k] === box.lo[k]) ||
        pts.every((p) => p[k] === box.hi[k]),
    );
    if (k === undefined) return null;
    const i = (k + 1) % 3,
      j = (k + 2) % 3,
      [p, q, r] = pts;
    const signed =
      ((q[i] - p[i]) * (r[j] - p[j]) - (r[i] - p[i]) * (q[j] - p[j])) / 2;
    const side = Number(p[k] === box.hi[k]),
      direction = Math.sign(signed) * (side ? 1 : -1);
    if (!direction || (winding && direction !== winding)) return null;
    winding = direction;
    area[2 * k + side] += Math.abs(signed);
    for (let e = 0; e < 3; e++) {
      const key = pts[e] + "|" + pts[(e + 1) % 3];
      if (edges.has(key)) return null;
      edges.add(key);
    }
  }
  for (const key of edges)
    if (!edges.has(key.split("|").reverse().join("|"))) return null;
  return area.every((v, n) => {
    const k = n >> 1,
      expected = size[(k + 1) % 3] * size[(k + 2) % 3];
    return Math.abs(v - expected) <= expected * 1e-10;
  })
    ? box
    : null;
}
export function solidRelation(a, b) {
  const x = closedBox(a),
    y = closedBox(b);
  if (!x || !y) return "unknown";
  const overlap = AXES.map(
    (k) => Math.min(x.hi[k], y.hi[k]) - Math.max(x.lo[k], y.lo[k]),
  );
  if (overlap.some((d) => d < 0)) return "separated";
  if (overlap.some((d) => d === 0)) return "contact";
  const contains = (s, t) =>
    AXES.every((k) => s.lo[k] <= t.lo[k] && s.hi[k] >= t.hi[k]);
  if (contains(x, y) && contains(y, x)) return "coincident";
  if (contains(x, y)) return "a-contains-b";
  if (contains(y, x)) return "b-contains-a";
  return "overlap";
}
