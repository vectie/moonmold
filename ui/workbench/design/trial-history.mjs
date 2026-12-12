import { keys, expect, occurrence } from "./model.mjs";
import { dependencies, grid, participants } from "./balance.mjs";
import { activeBalance, validateScope } from "./movement.mjs";
import { evaluate } from "./planning.mjs";
import { rectangle, role } from "./datums.mjs";
import { ticks, mm, POLICY } from "../../../geometry/criteria.mjs";

const policy = POLICY + "/ordered-box-offsets-v1";
const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);
export function trialRecord(b, scope) {
  const { rule, goal, bindings, footprint, width, left, right } = b;
  return {
    policy,
    rule,
    goal,
    bindings,
    footprint,
    width,
    left,
    right,
    outcome: evaluate(b, scope),
  };
}
// Reproduce the arithmetic against the recorded distances. History cannot
// establish that a mesh is current. Only a fresh review may do that.
export function validateRecord(state, choice) {
  const {
    trial,
    proposal: { scope },
    index,
    values,
  } = choice;
  const rule = validateScope(state, scope);
  const checks = dependencies(state, rule);
  const inputs = participants(rule);
  expect(
    Array.isArray(trial.bindings) &&
      trial.bindings.length === 3 &&
      rectangle(trial.footprint),
    "Invalid trial footprint or inputs",
  );
  trial.bindings.forEach((x, i) => {
    keys(x, ["id", "role", "part", "definition", "mesh"]);
    expect(
      x.id === inputs[i] &&
        x.part === occurrence(state, x.id).part &&
        x.role === role(state, x.id) &&
        [x.definition, x.mesh].every(
          (hash) => typeof hash === "string" && /^[a-f0-9]{64}$/.test(hash),
        ),
      "Trial binding mismatch",
    );
  });
  const { left, right, width } = trial;
  const [L, R, W] = [left, right, width].map((x) => ticks(x));
  const [span, l, r] = checks.map((c) => state.checks.indexOf(c));
  const now = values[index + 1],
    before = values[0];
  const [a, m, z] = inputs.map((id) => {
    const action = choice.proposal.alternatives[index].actions.find(
      (x) => x.id === id,
    );
    return action ? grid(action.value) - grid(action.from) : 0;
  });
  // Witness distances are binary subtractions at the scale of the placed
  // faces. Compare those raw readings to the grid calculation separately.
  const matches = (value, expected) =>
    Number.isFinite(value) &&
    Math.abs(value - mm(expected)) <=
      32 *
        Number.EPSILON *
        Math.max(
          1,
          ...inputs.map((id) =>
            Math.abs(occurrence(state, id).frame.origin[scope.axis]),
          ),
          Math.abs(value),
          width,
        );
  expect(
    L >= 0 &&
      R >= 0 &&
      W > 0 &&
      matches(now[l], L) &&
      matches(now[r], R) &&
      matches(now[span], W + L + R) &&
      matches(before[l], L - m + a) &&
      matches(before[r], R - z + m) &&
      matches(before[span], W + L + R - z + a),
    "Trial distances disagree with the selected edit",
  );
  expect(
    same(trial, trialRecord({ ...trial, rule, goal: checks[0] }, scope)),
    "Trial result or policy mismatch",
  );
}
export function rerun(doc, choice, mode = choice.proposal.scope.mode) {
  const scope = { ...choice.proposal.scope, mode };
  validateScope(doc.state, scope);
  const b = activeBalance(doc, scope),
    old = choice.trial;
  if (
    b.bindings.some(({ part, role, definition }, i) => {
      const prior = old.bindings[i];
      return (
        part !== prior.part ||
        role !== prior.role ||
        definition !== prior.definition
      );
    })
  )
    return { rebind: true };
  return {
    scope,
    changed: !same(old.rule, b.rule) || !same(old.goal, b.goal),
    current: trialRecord(b, scope),
  };
}
