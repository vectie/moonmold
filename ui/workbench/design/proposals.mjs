import { validateRecord } from "./trial-history.mjs";
import { SCOPED, validateScope, permitted } from "./movement.mjs";
import { keys, occurrence, definitions, parameters, digest } from "./model.mjs";
export const isChoice = (a) => a.kind === "choice" || a.kind === "trialChoice";
export const GROUP = "moonmold.design-proposal.v2";
const axes = ["x", "y", "z"];
function requireValue(ok, msg = "Invalid group proposal") {
  if (!ok) throw Error(msg);
}
function oldValue(state, a) {
  const instance = occurrence(state, a.id);
  const def = definitions(state).get(instance.part);
  switch (a.kind) {
    case "move":
      requireValue(axes.includes(a.field));
      return instance.frame.origin[a.field];
    case "parameter":
      requireValue(Number.isInteger(a.field));
      return parameters(state, def)[a.field]?.value;
    case "inventory":
      requireValue(
        state.type === "batch" &&
          state.request.parts.includes(def) &&
          ["density_kg_per_mm3", "quantity"].includes(a.field),
      );
      return def[a.field];
    default:
      throw Error("Only numeric edits are supported");
  }
}
export function alternatives(input, doc) {
  const scoped = input.schema === SCOPED;
  keys(input, [
    "schema",
    "parent",
    "alternatives",
    ...(scoped ? ["scope"] : []),
  ]);
  requireValue(
    (scoped || input.schema === GROUP) && input.parent === doc.log.head,
    "Stale or unsupported comparison",
  );
  requireValue(
    Array.isArray(input.alternatives) &&
      input.alternatives.length > 0 &&
      input.alternatives.length <= 4,
    "Choose 1–4 alternatives",
  );
  if (scoped) validateScope(doc.state, input.scope);
  const names = new Set();
  return input.alternatives.map((option) => {
    keys(option, ["name", "actions"]);
    const { name, actions } = option;
    requireValue(
      typeof name === "string" &&
        name.trim() &&
        name.length <= 80 &&
        !names.has(name),
      "Name each alternative uniquely",
    );
    names.add(name);
    requireValue(
      Array.isArray(actions) && actions.length > 0 && actions.length <= 23,
      "Use 1–23 edits per option",
    );
    const seen = new Set();
    const edits = actions.map((a) => {
      keys(a, ["id", "kind", "field", "from", "value"]);
      const { id, kind, field, from, value } = a;
      if (scoped)
        requireValue(
          permitted(input.scope, a),
          "Fixed occurrence or axis outside the comparison",
        );
      const prior = oldValue(doc.state, a);
      requireValue(
        Number.isFinite(value) && Number.isFinite(from) && from === prior,
        "Mismatch in expected starting value",
      );
      const target = JSON.stringify([
        kind,
        kind === "move" ? id : occurrence(doc.state, id).part,
        field,
      ]);
      requireValue(
        !seen.has(target),
        "Duplicate target, possibly a shared definition",
      );
      seen.add(target);
      return { kind, id, field, value };
    });
    return { name, edits };
  });
}

// A legacy group can opt into a new scope only at the same parent.
export function restrictGroup(doc, input, scope) {
  requireValue(input.schema === GROUP, "Expected a grouped proposal");
  alternatives(input, doc);
  validateScope(doc.state, scope);
  const allowed = [],
    excluded = [];
  for (const option of input.alternatives) {
    if (option.actions.every((a) => permitted(scope, a))) allowed.push(option);
    else excluded.push(option.name);
  }
  return {
    excluded,
    proposal: allowed.length
      ? { schema: SCOPED, parent: input.parent, scope, alternatives: allowed }
      : null,
  };
}
export function choiceLabel(action) {
  return (
    action.proposal.alternatives[action.index].name +
    (action.reason ? " · " + action.reason : "")
  );
}

// Revalidate all numeric targets against the actual parent, before applying
// any field. Additional contact questions belong to the designer.
export async function validateChoice(state, parent, actions) {
  const pos = actions.findIndex(isChoice);
  if (pos < 0) return;
  const choice = actions[pos];
  const scoped = choice.kind === "trialChoice";
  requireValue(
    scoped === (choice.proposal?.schema === SCOPED),
    "Trial record required for scoped edits",
  );
  keys(choice, [
    "kind",
    "id",
    "proposal",
    "index",
    "reason",
    "checks",
    "values",
    "sha256",
    ...(scoped ? ["trial"] : []),
  ]);
  const { proposal, index, reason, values } = choice;
  requireValue(
    JSON.stringify(choice.checks) === JSON.stringify(state.checks),
    "Comparison scope mismatch",
  );
  const rows = alternatives(proposal, { state, log: { head: parent } });
  requireValue(
    Number.isInteger(index) &&
      !!rows[index] &&
      typeof reason === "string" &&
      reason.length <= 220,
  );
  requireValue(
    (await digest(JSON.stringify(proposal))) === choice.sha256,
    "Proposal digest mismatch",
  );
  const expected = rows[index].edits;
  requireValue(
    pos === expected.length &&
      expected[0].id === choice.id &&
      expected.every((edit, i) =>
        Object.entries(edit).every(([k, v]) => actions[i][k] === v),
      ) &&
      actions
        .slice(pos + 1)
        .every(
          (a) =>
            a.kind === "measure" &&
            a.purpose === "contact" &&
            !state.checks.some((c) => c.id === a.id && c.other === a.other),
        ),
    "Choice does not match the applied edit",
  );
  requireValue(
    Array.isArray(values) &&
      values.length === rows.length + 1 &&
      values.every(
        (row) =>
          Array.isArray(row) &&
          row.length === state.checks.length &&
          row.every((v) => v === null || Number.isFinite(v)),
      ),
    "Invalid comparison history",
  );
  if (scoped) validateRecord(state, choice);
}
