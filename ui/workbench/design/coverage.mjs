// A bounding box is a way to shortlist neighbours, never a measurement.
const boxes = new WeakMap();
export function bounds(part) {
  if (boxes.has(part)) return boxes.get(part);
  const lo = [Infinity, Infinity, Infinity],
    hi = lo.map((x) => -x);
  for (const v of part.vertices)
    for (let i = 0; i < 3; i++) {
      lo[i] = Math.min(lo[i], v[i]);
      hi[i] = Math.max(hi[i], v[i]);
    }
  const box = { lo, hi };
  boxes.set(part, box);
  return box;
}
function nearby(view, id, other) {
  if (!view.world.has(id) || !view.world.has(other)) return false;
  const a = bounds(view.world.get(id)),
    b = bounds(view.world.get(other));
  return a.lo.every((x, i) => x <= b.hi[i] && a.hi[i] >= b.lo[i]);
}
const pair = (a, b) => (a < b ? a + "|" + b : b + "|" + a);
export function coverage(state, changes, before, after) {
  const changed = new Set(
    changes
      .filter((c) =>
        ["placement", "shape", "variant", "added"].includes(c.change),
      )
      .flatMap((c) => c.ids),
  );
  const known = new Set(state.checks.map((c) => pair(c.id, c.other)));
  const checked = new Set(state.checks.flatMap((c) => [c.id, c.other]));
  const uncovered = [...changed].filter((id) => !checked.has(id));
  const hints = [];
  let budget = 8192;
  for (const id of changed)
    for (const other of state.ids) {
      if (id === other || known.has(pair(id, other))) continue;
      if (--budget < 0 || hints.length >= 6)
        return { uncovered, hints, limited: true };
      known.add(pair(id, other));
      const was = nearby(before, id, other),
        now = nearby(after, id, other);
      if (was || now) hints.push({ id, other, was, now });
    }
  return { uncovered, hints, limited: false };
}
