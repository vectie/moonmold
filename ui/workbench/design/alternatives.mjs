import {
  surface,
  keys,
  occurrence,
  definitions,
  parameters,
} from "./document.mjs";
import { candidate } from "./review.mjs";
import { closedBox } from "../../../geometry/proximity.mjs";
import { role } from "./datums.mjs";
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
  keys(input, ["schema", "parent", "alternatives"]);
  requireValue(
    input.schema === GROUP && input.parent === doc.log.head,
    "Stale or unsupported comparison",
  );
  requireValue(
    Array.isArray(input.alternatives) &&
      input.alternatives.length > 0 &&
      input.alternatives.length <= 4,
    "Choose 1–4 alternatives",
  );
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
export function selectionActions(choice, reason = "") {
  const value = choice.name + (reason.trim() ? " · " + reason.trim() : "");
  return [...choice.edits, { kind: "decision", id: choice.edits[0].id, value }];
}
// The three translations are exact only for boxes separated on a single world axis.
// Run the regular checks anyway so rounding and secondary relationships stay visible.
export function boxSpan(doc, view, check) {
  if (!surface(check) || check.purpose !== "clearance") return;
  const ids = [check.id, check.other];
  const boxes = ids.map((id) => {
    const item = view.world.get(id);
    if (item.local.overview || role(doc.state, id) !== "model") return;
    return closedBox(item.triangles.map((t) => t.map((i) => item.vertices[i])));
  });
  if (boxes.some((b) => !b)) return;
  const [a, b] = boxes;
  const gaps = axes.map((_, i) =>
    Math.max(b.lo[i] - a.hi[i], a.lo[i] - b.hi[i]),
  );
  if (gaps.filter((x) => x > 0).length !== 1) return;
  const k = gaps.findIndex((x) => x > 0),
    field = axes[k];
  return { axis: field, gap: gaps[k], sign: b.lo[k] > a.hi[k] ? 1 : -1 };
}
export function gapOptions(
  doc,
  view,
  check,
  names = ["Move A", "Move B", "Split equally"],
) {
  const span = boxSpan(doc, view, check);
  if (!span) return;
  const ids = [check.id, check.other],
    field = span.axis;
  const target =
    check.preferred ??
    (span.gap > check.maximum ? check.maximum : check.minimum);
  const delta = (span.gap - target) * span.sign;
  if (!delta) return;
  const alternatives = [
    [delta, 0],
    [0, -delta],
    [delta / 2, -delta / 2],
  ].map((offsets, i) => ({
    name: names[i],
    actions: ids.flatMap((id, j) => {
      const from = occurrence(doc.state, id).frame.origin[field];
      return offsets[j]
        ? [{ kind: "move", id, field, from, value: from + offsets[j] }]
        : [];
    }),
  }));
  return { schema: GROUP, parent: doc.log.head, alternatives };
}
export async function compare(doc, view, input, options) {
  const rows = [];
  for (const choice of alternatives(input, doc)) {
    options.signal?.throwIfAborted();
    try {
      const result = await candidate(
        doc,
        view,
        selectionActions(choice),
        options,
      );
      // Keep only the comparison, never one full assembly per option.
      rows.push({
        ...choice,
        reviews: result.next.reviews.map((row) => ({
          ...row,
          span: row.report && boxSpan(result.next, result.p, row.check),
        })),
        targets: result.targets,
      });
    } catch (error) {
      options.signal?.throwIfAborted();
      rows.push({ ...choice, error: error.message });
    }
  }
  return rows;
}
