import { occurrence, definitions, parameters } from "./document.mjs";
import { entryFor, reverseGoal } from "./review.mjs";
import { local as l, number, element, fieldName } from "./controls.mjs";
export const pair = (c) =>
  c.name ? c.name + " · " + c.id + " → " + c.other : c.id + " ↔ " + c.other;
export const goalText = (c) =>
  pair(c) +
  " · " +
  fieldName(c.purpose) +
  (c.purpose === "clearance" ? " ≥ " + number(c.minimum) + " mm" : "");
export function summary(row) {
  if (!row?.report)
    return row?.error
      ? l("Incomplete · ", "未完成 · ") + row.error
      : row?.deferred
        ? l("Load detail to verify", "加载详细几何后核验")
        : l("Measurement needed", "需要测量");
  const { result, reused_from } = row.report;
  const text = number(result.distance_mm) + " mm";
  return text + (reused_from ? l(" · reused", " · 已复用") : "");
}
export function outcome(parent, row, before) {
  const { check, report } = row;
  const block = element(parent, "div", undefined, "d-result");
  element(block, "strong", pair(check));
  const from = before?.report
    ? number(before.report.result.distance_mm) + " → "
    : "";
  element(block, "div", from + summary(row));
  if (!report) {
    block.dataset.state = "unknown";
    return;
  }
  const { result: r } = report;
  if (r.planes)
    element(
      block,
      "small",
      r.axis.toUpperCase() +
        " · " +
        (r.basis === "nominal"
          ? l("Declared planes", "名义平面")
          : l("Box faces", "长方体表面")),
    );
  else if (report.roles.some((role) => role !== "model"))
    element(
      block,
      "small",
      l("Represented surfaces only · ", "仅限所示表面 · ") +
        report.roles.map(fieldName).join(" / "),
    );
  if (check.purpose === "clearance") {
    const delta = r.distance_mm - check.minimum;
    element(
      block,
      "div",
      l("Target ≥ ", "目标 ≥ ") +
        number(check.minimum) +
        " mm · " +
        (delta < 0 ? l("short by ", "不足 ") : l("margin ", "余量 ")) +
        number(Math.abs(delta)) +
        " mm",
    );
    if (delta < 0) block.dataset.state = "miss";
  }
  if (
    r.relation === "unknown" ||
    r.relation === "coincident" ||
    r.relation === "overlap" ||
    r.relation?.includes("contains")
  ) {
    element(
      block,
      "div",
      l("Solid relation · ", "实体关系 · ") + fieldName(r.relation),
    );
    block.dataset.state ??= "unknown";
  }
  if (check.purpose === "contact") element(block, "div", fieldName(r.finding));
  if (report.reused_from)
    element(
      block,
      "small",
      l("Measured at ", "测量版本 ") + report.reused_from.revision.slice(0, 10),
    );
}
export function reviewList(parent, doc, previous, targets = doc.state.checks) {
  if (!targets.length) return;
  element(
    parent,
    "h3",
    previous
      ? l("Effect on checks", "对检查的影响")
      : l("Current checks", "当前检查"),
  );
  for (const c of targets) {
    outcome(
      parent,
      entryFor(doc, c) ?? { check: c },
      previous && entryFor(previous, c),
    );
    if (reverseGoal(doc.state, c))
      element(
        parent,
        "p",
        l(
          "Two goals for this pair. Resolve them in Inspect.",
          "此配对有两个目标，请在检查中确认保留项。",
        ),
      );
  }
}

export function actionList(block, doc, next) {
  for (const a of next.log.changes.at(-1).actions) {
    const instance = occurrence(doc.state, a.id);
    const def = definitions(doc.state).get(instance.part);
    const prefix = instance.part + " · " + a.id + " · ";
    let text;
    switch (a.kind) {
      case "role":
        text = fieldName(a.value);
        break;
      case "datum":
        text =
          a.name +
          " · " +
          a.axis.toUpperCase() +
          " = " +
          a.level +
          " mm · " +
          a.extent.join(", ");
        break;
      case "variant":
        text = l("One unit → ", "分配一件至 ") + a.value;
        break;
      case "feature":
        text =
          fieldName(parameters(doc.state, def)[a.field].label) +
          " → " +
          (a.value || l("Remove name", "移除名称"));
        break;
      case "decision":
        text = a.value;
        break;
      default: {
        const p =
          a.kind === "parameter" ? parameters(doc.state, def)[a.field] : null;
        const alias =
          p &&
          next.state.features.find(
            (f) =>
              f.part === occurrence(next.state, a.id).part &&
              f.field === a.field,
          );
        const label = alias
          ? alias.name + " (" + alias.unit + ")"
          : fieldName(
              p?.label ??
                (a.kind === "move" ? a.field.toUpperCase() + " (mm)" : a.field),
            );
        const from =
          p?.value ??
          (a.kind === "move" ? instance.frame.origin[a.field] : def[a.field]);
        text = label + " · " + from + " → " + a.value;
      }
    }
    element(block, "p", prefix + text);
  }
}
