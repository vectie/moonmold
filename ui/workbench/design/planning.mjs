import { occurrence, expect } from "./model.mjs";
import { SCOPED, activeBalance, validateScope } from "./movement.mjs";
import { grid, participants } from "./balance.mjs";
import { ticks, mm } from "../../../geometry/criteria.mjs";

// Positive shifts follow the chosen world axis. In a trial only the outer
// supports move. Nominal edit permissions are a separate design decision.
export function evaluate({ left, right, width, goal, rule }, scope) {
  const [L, R, W, lo, hi, e] = [
    left,
    right,
    width,
    goal.minimum,
    goal.maximum,
    scope.shift,
  ].map((x) => ticks(x));
  const pairs =
    scope.mode === "linked"
      ? [
          [-e, -e],
          [e, e],
        ]
      : [
          [-e, -e],
          [-e, e],
          [e, -e],
          [e, e],
        ];
  const corners = pairs.map(([a, z]) => {
    const l = L - a,
      r = R + z,
      s = W + l + r,
      d = Math.abs(l - r);
    return {
      shifts: [mm(a), mm(z)],
      span: mm(s),
      margin: mm(Math.min(s - lo, hi - s)),
      difference: mm(d),
      clearance: mm(Math.min(l, r)),
    };
  });
  const worst = (key, sign = 1) =>
    corners.reduce((best, x) => (sign * x[key] < sign * best[key] ? x : best));
  const span = worst("margin"),
    balance = worst("difference", -1),
    side = worst("clearance");
  return {
    span,
    balance,
    side,
    passes:
      span.margin >= 0 &&
      side.clearance >= 0 &&
      (rule.tolerance === null || balance.difference <= rule.tolerance),
  };
}

// S = W + L + R. A common shift changes L − R by twice the shift,
// but cancels in S. The independent trial additionally changes S by ±2e.
export function plan(
  doc,
  scope,
  names = ["Nearest preference", "Largest span margin"],
) {
  const rule = validateScope(doc.state, scope);
  const b = activeBalance(doc, scope);
  const { goal } = b;
  const [L, R, W, lo, hi, e] = [
    b.left,
    b.right,
    b.width,
    goal.minimum,
    goal.maximum,
    scope.shift,
  ].map((x) => ticks(x));
  const result = { current: evaluate(b, scope) };
  const change = scope.mode === "linked" ? 0 : 2 * e;
  const allowance =
    rule.tolerance === null ? Infinity : ticks(rule.tolerance) - 2 * e;
  if (allowance < 0)
    return { ...result, conflict: "difference", required: mm(2 * e) };
  let low = Math.max(lo + change, W + 2 * e),
    high = hi - change;
  if (low > high)
    return { ...result, conflict: "span", limits: [mm(low), mm(high)] };
  const middle = scope.movable.includes(rule.middle);
  const single = !middle && scope.movable.length === 1;
  const leftFree = scope.movable.includes(rule.id);
  if (middle) {
    low = Math.max(low, W + L + R);
    high = Math.min(high, W + L + R);
  } else if (single) {
    const fixed = leftFree ? R : L;
    if (fixed < e) return { ...result, conflict: "side" };
    low = Math.max(low, W + fixed + e, W + 2 * fixed - allowance);
    high = Math.min(high, W + 2 * fixed + allowance);
  }
  if (low > high) return { ...result, conflict: "fixed" };
  // An odd number of ticks cannot be split into two equal gaps.
  const even = !single && allowance === 0;
  if (even) {
    low += (low - W) % 2;
    high -= (high - W) % 2;
    if (low > high) return { ...result, conflict: "grid" };
  }
  const interval = [mm(low), mm(high)],
    alternatives = [];
  const targets = [
    goal.preferred === null ? null : ticks(goal.preferred),
    lo + Math.floor((hi - lo) / 2),
  ];
  for (const [i, target] of targets.entries()) {
    if (target === null) continue;
    let gap = Math.max(low, Math.min(high, target));
    if (even && (gap - W) % 2) gap -= 1;
    const free = gap - W;
    const l = single ? (leftFree ? free - R : L) : Math.floor(free / 2);
    const r = free - l;
    const delta = middle ? [0, l - L, 0] : [L - l, 0, r - R];
    const actions = participants(rule).flatMap((id, j) => {
      if (!delta[j]) return [];
      const field = rule.axis,
        from = occurrence(doc.state, id).frame.origin[field];
      return [
        { kind: "move", id, field, from, value: mm(grid(from) + delta[j]) },
      ];
    });
    if (
      !actions.length ||
      alternatives.some(
        (a) => JSON.stringify(a.actions) === JSON.stringify(actions),
      )
    )
      continue;
    const trial = evaluate({ ...b, left: mm(l), right: mm(r) }, scope);
    expect(trial.passes, "Cannot represent a feasible edit");
    alternatives.push({ name: names[i] + " · " + mm(gap) + " mm", actions });
  }
  return {
    ...result,
    interval,
    proposal: alternatives.length
      ? { schema: SCOPED, parent: doc.log.head, scope, alternatives }
      : null,
  };
}
