import { structural } from "./objects.mjs";
import { balanceSummary } from "./balance-ui.mjs";
import { choiceLabel } from "./proposals.mjs";
import { study } from "./limits.mjs";
import { occurrence, definitions, parameters } from "./document.mjs";
import { entryFor, reverseGoal } from "./review.mjs";
import {
  local as l,
  number,
  element,
  fieldName,
  button,
  field,
} from "./controls.mjs";
export const pair = (c) =>
  c.name ? c.name + " · " + c.id + " → " + c.other : c.id + " ↔ " + c.other;
export function boundary(c) {
  return c.kind === "range"
    ? c.minimum === c.maximum
      ? "= " + number(c.minimum)
      : number(c.minimum) + " – " + number(c.maximum)
    : "≥ " + number(c.minimum);
}
export function preference(c) {
  return c.preferred == null
    ? ""
    : l(" · prefer ", " · 偏好 ") + number(c.preferred) + " mm";
}
export const goalText = (c) =>
  pair(c) +
  " · " +
  (c.kind === "range" ? l("Range", "区间") : fieldName(c.purpose)) +
  (c.purpose === "clearance" ? " " + boundary(c) + " mm" + preference(c) : "");
export function summary(row) {
  if (!row?.report)
    return row?.error
      ? l("Incomplete · ", "未完成 · ") + row.error
      : row?.legacyAxis
        ? l("Earlier policy · measure again", "旧版判定规则 · 请重新测量")
        : row?.deferred
          ? l("Load detail to verify", "加载详细几何后核验")
          : l("Measurement needed", "需要测量");
  const { result, reused_from } = row.report;
  const text = number(result.distance_mm) + " mm";
  if (result.assessment?.status === "uncertain")
    return text + l(" · unresolved", " · 未判定");
  return text + (reused_from ? l(" · reused", " · 已复用") : "");
}
export function outcome(parent, row, before, locate) {
  const { check, report } = row;
  const block = element(parent, "div", undefined, "d-result");
  if (locate) {
    const pick = button(block, pair(check), () => locate(row, pick));
    pick.className = "d-locate";
    pick.setAttribute("aria-pressed", "false");
    pick.title = l(
      "Isolate this pair or restore the full view",
      "定位此配对或还原视图",
    );
  } else element(block, "strong", pair(check));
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
  if (r.assessment?.status === "uncertain") {
    block.dataset.state = "unknown";
    element(
      block,
      "div",
      l("Numeric boundary unresolved", "数值精度不足，临界值未判定") +
        " · ±" +
        number(r.assessment.uncertainty_mm) +
        " mm",
    );
  } else if (check.purpose === "clearance") {
    const { margin: delta, above, offset } = r.assessment;
    element(
      block,
      "div",
      l("Target ", "目标 ") +
        boundary(check) +
        " mm · " +
        (above
          ? l("over by ", "超出 ")
          : delta < 0
            ? l("short by ", "不足 ")
            : l("margin ", "余量 ")) +
        number(Math.abs(delta)) +
        " mm",
    );
    if (offset !== null)
      element(
        block,
        "div",
        l("Deviation from preference · ", "偏离偏好值 · ") +
          number(offset) +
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
  if (check.purpose === "contact") {
    element(block, "div", fieldName(r.finding));
    if (r.distance_mm > 0 || r.finding === "overlap")
      block.dataset.state = "miss";
  }
  if (report.compared_at)
    element(
      block,
      "small",
      l("Verified comparison reused", "已核验并复用方案测量"),
    );
  if (report.reused_from)
    element(
      block,
      "small",
      l("Measured at ", "测量版本 ") + report.reused_from.revision.slice(0, 10),
    );
}
export function reviewList(
  parent,
  doc,
  previous,
  targets = doc.state.checks,
  locate,
) {
  for (const b of doc.balances ?? []) balanceSummary(parent, b);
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
      locate,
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
    if (a.kind === "measure") {
      element(block, "p", goalText(a));
      continue;
    }
    if (structural(a)) {
      const base = a.kind === "removeObject" ? doc.state : next.state;
      element(
        block,
        "p",
        fieldName(a.kind) + " · " + occurrence(base, a.id).part + " · " + a.id,
      );
      continue;
    }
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
      case "trialChoice":
      case "choice":
        text = choiceLabel(a);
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

export function coveragePanel(parent, draft, preview) {
  const { uncovered, hints, limited } = draft.coverage;
  if (!uncovered.length && !hints.length && !limited) return;
  const box = element(parent, "div", undefined, "d-result");
  box.dataset.state = "unknown";
  if (uncovered.length)
    element(
      box,
      "div",
      l("No saved checks for ", "以下实例没有已保存检查：") +
        uncovered.slice(0, 6).join(", ") +
        (uncovered.length > 6 ? "…" : ""),
    );
  if (limited)
    element(box, "p", l("Partial neighbourhood scan.", "仅列出部分邻近关系。"));
  if (!hints.length) return;
  const list = element(box, "details");
  element(
    list,
    "summary",
    l("Unchecked neighbours", "未检查的邻近关系") + " · " + hints.length,
  );
  element(
    list,
    "p",
    l(
      "Bounds only. Add a contact check to this edit to compare detailed surfaces.",
      "仅依据包围盒。将预期接触加入本次修改，可比较详细表面。",
    ),
  );
  const actions = draft.next.log.changes.at(-1).actions;
  for (const { id, other, was, now } of hints) {
    const title = pair({ id, other });
    element(
      list,
      "div",
      title +
        " · " +
        (was && now
          ? l("before and after", "修改前后")
          : was
            ? l("before only", "仅修改前")
            : l("after only", "仅修改后")),
    );
    if (actions.length < 24 && draft.before.length < 3) {
      const b = button(list, l("Track intended contact", "跟踪预期接触"), () =>
        preview([
          ...actions,
          { kind: "measure", id, other, purpose: "contact", minimum: 0 },
        ]),
      );
      b.setAttribute("aria-label", b.textContent + " · " + title);
    }
  }
  if (actions.length >= 24 || draft.before.length >= 3)
    element(
      list,
      "p",
      l("Use Inspect for more pairs.", "请在检查中添加其他配对。"),
    );
}

export function trialPanel(parent, rows) {
  const supported = rows.filter((x) => x.span && x.report);
  if (!supported.length) return;
  const box = element(parent, "details");
  element(box, "summary", l("Test independent offsets", "测试独立偏移"));
  element(
    box,
    "p",
    l(
      "Each box shifts both ways on its separating axis. Four digital trials per pair. No change to the model.",
      "两个长方体分别沿分离轴正负移动，每对四组数字试验。不会修改模型。",
    ),
  );
  const shift = field(box, l("Offset per part · ±mm", "每件偏移 · ±mm"), "");
  shift.min = 0;
  shift.max = 10000;
  const results = element(box, "div");
  shift.oninput = () => {
    results.replaceChildren();
    shift.setCustomValidity("");
  };
  button(box, l("Run trials", "运行试验"), () => {
    results.replaceChildren();
    if (shift.valueAsNumber <= 0)
      shift.setCustomValidity(
        l("Enter a positive offset.", "请输入正偏移量。"),
      );
    if (!shift.reportValidity()) return;
    for (const { check, span, title } of supported) {
      const cases = study(span, check, shift.valueAsNumber);
      element(
        results,
        "p",
        (title ? title + " · " : "") +
          pair(check) +
          " · " +
          span.axis.toUpperCase() +
          " · " +
          boundary(check) +
          " mm",
      );
      for (const t of cases) {
        const line = element(results, "div", undefined, "d-comparison");
        element(line, "span", number(t.a) + " / " + number(t.b));
        element(
          line,
          "strong",
          t.gap === null
            ? l("Unresolved", "未判定")
            : number(t.gap) +
                " mm" +
                (t.margin < 0 ? l(" · outside", " · 越界") : ""),
        );
        if (t.gap === null || t.margin < 0) line.classList.add("d-warning");
      }
    }
  });
  box.append(results);
}
