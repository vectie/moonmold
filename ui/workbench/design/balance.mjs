import {
  surface,
  balanceKey,
  occurrence,
  definitions,
  digest,
} from "./model.mjs";
import { role, verifiedBox } from "./datums.mjs";
import { mm, ticks } from "../../../geometry/criteria.mjs";

export const participants = (b) => [b.id, b.middle, b.other];
export function pairCheck(state, id, other) {
  return state.checks.find(
    (c) =>
      surface(c) &&
      ((c.id === id && c.other === other) ||
        (c.id === other && c.other === id)),
  );
}
export function dependencies(state, b) {
  return [
    [b.id, b.other],
    [b.id, b.middle],
    [b.middle, b.other],
  ].map(([a, z]) => pairCheck(state, a, z));
}
export function trackActions(state, b) {
  const actions = [];
  if (b.kind === "balance") {
    const [span, left, right] = dependencies(state, b);
    if (span?.purpose !== "clearance")
      throw Error("Set a span requirement first");
    for (const [id, c] of [
      [b.id, left],
      [b.other, right],
    ])
      if (!c)
        actions.push({
          kind: "measure",
          id,
          other: b.middle,
          purpose: "observe",
          minimum: 0,
        });
    const old = state.balances.find((x) => balanceKey(x) === balanceKey(b));
    if (old && old.tolerance === b.tolerance) return actions;
  }
  return [...actions, b];
}
const axes = ["x", "y", "z"];
// Only accept grid coordinates if the discarded part is indistinguishable
// from placement roundoff. Never snap a measured clearance into compliance.
export function grid(x) {
  const n = ticks(x, true);
  if (Math.abs(mm(n) - x) > 16 * Number.EPSILON * Math.max(1, Math.abs(x)))
    throw Error("Off grid");
  return n;
}
function derive(state, view, reports, b) {
  const ids = participants(b),
    roles = ids.map((id) => role(state, id));
  if (
    roles[0] !== "model" ||
    roles[2] !== "model" ||
    !["model", "envelope"].includes(roles[1])
  )
    return { problem: "roles" };
  const checks = dependencies(state, b);
  if (checks[0]?.purpose !== "clearance" || checks.some((c) => !c))
    return { problem: "missing" };
  if (
    checks.some((c) =>
      state.checks.some(
        (x) => surface(x) && x.id === c.other && x.other === c.id,
      ),
    )
  )
    return { problem: "ambiguous" };
  const parts = ids.map((id) => view.world.get(id));
  if (parts.some((p) => p.local.overview)) return { problem: "detail" };
  const boxes = parts.map(verifiedBox);
  if (boxes.some((x) => !x)) return { problem: "boxes" };
  const k = axes.indexOf(b.axis);
  const transverse = [0, 1, 2].filter((i) => i !== k);
  const low = transverse.map((i) => Math.max(...boxes.map((x) => x.lo[i])));
  const high = transverse.map((i) => Math.min(...boxes.map((x) => x.hi[i])));
  if (low.some((v, i) => v >= high[i])) return { problem: "coverage" };
  const rows = checks.map((c) => reports.get(c));
  if (rows.some((r) => !r)) return { problem: "evidence" };
  const [a, m, z] = boxes;
  if (a.hi[k] > m.lo[k] || m.hi[k] > z.lo[k]) return { problem: "order" };
  const [start, x, y, end] = [a.hi[k], m.lo[k], m.hi[k], z.lo[k]].map(grid);
  const left = mm(x - start),
    right = mm(end - y),
    gap = mm(end - start);
  const values = [gap, left, right];
  if (
    rows.some(
      (r, i) =>
        !["separated", "contact"].includes(r.result.relation) ||
        Math.abs(r.result.distance_mm - values[i]) >
          32 *
            Number.EPSILON *
            Math.max(
              1,
              Math.abs(gap),
              ...r.result.a.point.map(Math.abs),
              ...r.result.b.point.map(Math.abs),
            ),
    )
  )
    return { problem: "evidence" };
  const signed = mm(x - start - (end - y)),
    difference = Math.abs(signed);
  const inputs = new Map(rows.flatMap((r) => r.inputs.map((x) => [x.id, x])));
  const bindings = ids.map((id, i) => {
    const input = inputs.get(id);
    return {
      id,
      part: occurrence(state, id).part,
      role: roles[i],
      definition: input.definition_sha256 ?? input.reference_sha256,
      mesh: input.mesh_sha256,
    };
  });
  return {
    gap,
    left,
    right,
    difference,
    offset: signed / 2,
    width: mm(y - x),
    footprint: [...low, ...high],
    bindings,
    goal: checks[0],
    status:
      b.tolerance === null
        ? "preference"
        : difference <= b.tolerance
          ? "within"
          : "outside",
  };
}
export async function balances(state, view, reviews) {
  const reports = new Map(reviews.map((r) => [r.check, r.report]));
  const rows = state.balances.map((rule) => {
    try {
      return { rule, ...derive(state, view, reports, rule) };
    } catch {
      return { rule, problem: "precision" };
    }
  });
  // A native STL and its scene item already include placement. Keep the
  // placed digest for evidence and bind a rerun to the local shape alone.
  if (state.nativeSource && rows.length) {
    const defs = definitions(state),
      hashes = new Map();
    await Promise.all(
      rows
        .flatMap((b) => b.bindings ?? [])
        .map(async (binding) => {
          const { part } = binding;
          if (!hashes.has(part))
            hashes.set(part, digest(JSON.stringify(defs.get(part).shape)));
          binding.definition = await hashes.get(part);
        }),
    );
  }
  return rows;
}
