import { balanceKey, keys, expect } from "./model.mjs";
import { dependencies, participants } from "./balance.mjs";
import { ticks } from "../../../geometry/criteria.mjs";
export const SCOPED = "moonmold.design-proposal.v3";
export function movement({ id, middle, other, axis }, movable, shift, mode) {
  return { id, middle, other, axis, movable, shift, mode };
}
export function validateScope(state, scope) {
  keys(scope, ["id", "middle", "other", "axis", "movable", "shift", "mode"]);
  const { id, other, middle, movable, mode, shift } = scope;
  const rule = state.balances.find((r) => balanceKey(r) === balanceKey(scope));
  expect(
    rule &&
      participants(rule).every((k, i) => k === participants(scope)[i]) &&
      scope.axis === rule.axis,
    "Missing relationship",
  );
  const [span, left, right] = dependencies(state, rule);
  expect(
    span?.kind === "range" && left && right,
    "Restore the range and both side checks",
  );
  expect(
    [[id, other], [id], [other], [middle]].some(
      (list) => JSON.stringify(list) === JSON.stringify(movable),
    ),
    "Invalid movable occurrences",
  );
  expect(
    ["linked", "independent"].includes(mode) && ticks(shift) >= 0,
    "Invalid digital trial",
  );
  return rule;
}
export function permitted(scope, a) {
  return (
    a.kind === "move" && scope.movable.includes(a.id) && a.field === scope.axis
  );
}
export function activeBalance(doc, scope) {
  const row = doc.balances?.find(
    (b) => balanceKey(b.rule) === balanceKey(scope),
  );
  expect(row && !row.problem, "Recheck the three measured faces first");
  return row;
}
