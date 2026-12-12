import { trialRecord } from "./trial-history.mjs";
import { activeBalance } from "./movement.mjs";
import { surface, occurrence, digest } from "./document.mjs";
import { GROUP, alternatives } from "./proposals.mjs";
import { retainTrial, selectTrial } from "./reuse.mjs";
import { candidate } from "./review.mjs";
import { role, verifiedBox } from "./datums.mjs";
export { GROUP, alternatives };
const axes = ["x", "y", "z"];
export function selectionActions(choice, reason = "") {
  const value = choice.name + (reason.trim() ? " · " + reason.trim() : "");
  const id = choice.edits[0].id;
  if (!choice.record) return [...choice.edits, { kind: "decision", id, value }];
  return [
    ...choice.edits,
    selectTrial(choice, {
      kind: choice.record.trial ? "trialChoice" : "choice",
      id,
      ...choice.record,
      reason: reason.trim(),
    }),
  ];
}
// The three translations are exact only for boxes separated on a single world axis.
// Run the regular checks anyway so rounding and secondary relationships stay visible.
export function boxSpan(doc, view, check) {
  if (!surface(check) || check.purpose !== "clearance") return;
  const ids = [check.id, check.other];
  const boxes = ids.map((id) => {
    const item = view.world.get(id);
    if (item.local.overview || role(doc.state, id) !== "model") return;
    return verifiedBox(item);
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
  const choices = alternatives(input, doc);
  if (input.scope) activeBalance(doc, input.scope);
  for (const choice of choices) {
    options.signal?.throwIfAborted();
    try {
      const result = await candidate(doc, view, selectionActions(choice), {
        ...options,
        scope: input.scope,
      });
      // Keep only the comparison, never one full assembly per option.
      rows.push({
        ...choice,
        ...(input.scope
          ? {
              trial: trialRecord(
                activeBalance(result.next, input.scope),
                input.scope,
              ),
            }
          : {}),
        reviews: result.next.reviews.map((row) => ({
          ...row,
          span: row.report && boxSpan(result.next, result.p, row.check),
        })),
        targets: result.targets,
        balances: result.next.balances,
      });
      retainTrial(
        rows.at(-1),
        result.next.log.observations ?? [],
        result.next.log.head,
      );
    } catch (error) {
      options.signal?.throwIfAborted();
      rows.push({ ...choice, error: error.message });
    }
  }
  // Preserve the comparison as historical values only. Live observations
  // must still match their own geometry before they can be shown as current.
  const distances = (reviews) =>
    doc.state.checks.map(
      (_, i) => reviews?.[i]?.report?.result.distance_mm ?? null,
    );
  const values = [
    distances(doc.reviews),
    ...rows.map((r) => distances(r.reviews)),
  ];
  const sha256 = await digest(JSON.stringify(input));
  rows.forEach((row, index) => {
    if (!row.error)
      row.record = {
        ...(row.trial ? { trial: row.trial } : {}),
        proposal: input,
        sha256,
        index,
        checks: doc.state.checks,
        values,
      };
  });
  return rows;
}
