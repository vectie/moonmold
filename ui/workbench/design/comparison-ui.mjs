import { activeBalance } from "./movement.mjs";
import { evaluate } from "./planning.mjs";
import { outcomeText, currentTrial } from "./planning-ui.mjs";
import { balanceSummary } from "./balance-ui.mjs";
import {
  local as l,
  element,
  field,
  section,
  row as buttons,
  button,
  download,
  fieldName,
  number,
} from "./controls.mjs";

import {
  pair,
  summary,
  boundary,
  preference,
  trialPanel,
} from "./review-ui.mjs";
import { selectionActions, boxSpan } from "./alternatives.mjs";

// Every row uses the same checks and units. Opening a row is a preview only.
export function comparisonTable(
  root,
  doc,
  comparison,
  preview,
  cancel,
  index = -1,
) {
  root.hidden = false;
  const { input, rows } = comparison,
    scope = input.scope;
  const table = element(root, "table");
  const head = element(element(table, "thead"), "tr");
  const cols = scope
    ? [
        l("Span", "跨度"),
        l("Side gaps", "两侧间距"),
        l("Worst margin", "最小余量"),
        l("Max difference", "最大差值"),
      ]
    : doc.state.checks.slice(0, 3).map(pair);
  for (const text of [
    l("Option · mm", "方案 · mm"),
    ...(cols.length ? cols : [l("Edits", "修改数")]),
  ])
    element(head, "th", text);
  const body = element(table, "tbody");
  const current = {
    name: l("Current design", "当前设计"),
    reviews: doc.reviews,
    balances: doc.balances,
  };
  if (scope)
    current.trial = { outcome: evaluate(activeBalance(doc, scope), scope) };
  const opts = [];
  for (const [i, option] of [current, ...rows].entries()) {
    const tr = element(body, "tr");
    tr.dataset.current = String(index === i - 1);
    const cell = element(tr, "th");
    cell.scope = "row";
    const pick = button(
      cell,
      scope ? option.name.replace(/ · [\d.]+ mm$/, "") : option.name,
      () =>
        i === 0
          ? cancel()
          : preview(selectionActions(option, comparison.reason)),
    );
    pick.title = option.name;
    pick.setAttribute(
      "aria-label",
      i === 0
        ? l("Keep current design", "保留当前设计")
        : l("Preview · ", "预览 · ") + option.name,
    );
    pick.setAttribute("aria-pressed", String(index === i - 1));
    pick.disabled = !!option.error;
    opts.push(pick);
    if (option.error) {
      element(tr, "td", l("Unavailable", "不可用")).colSpan = cols.length || 1;
      continue;
    }
    if (scope) {
      const b = activeBalance(option, scope),
        { span, balance, passes } = option.trial.outcome;
      for (const value of [
        b.gap,
        b.left + " / " + b.right,
        span.margin,
        balance.difference,
      ])
        element(tr, "td", value);
      if (!passes) tr.className = "d-warning";
    } else if (cols.length) {
      for (const r of option.reviews.slice(0, cols.length)) {
        const result = r.report?.result;
        const cell = element(
          tr,
          "td",
          result ? number(result.distance_mm) : "—",
        );
        if (
          result?.assessment &&
          (result.assessment.margin < 0 ||
            result.assessment.status === "uncertain")
        ) {
          cell.className = "d-warning";
          cell.append(result.assessment.status === "uncertain" ? " ?" : " !");
        }
      }
    } else element(tr, "td", option.edits?.length ?? 0);
    tr.onclick = (e) => {
      if (!pick.contains(e.target)) pick.click();
    };
  }
  table.onkeydown = (e) => {
    const i = opts.indexOf(e.target);
    if (i < 0 || !["ArrowUp", "ArrowDown"].includes(e.key)) return;
    e.preventDefault();
    const delta = e.key === "ArrowUp" ? -1 : 1;
    for (let j = i + delta; opts[j]; j += delta)
      if (!opts[j].disabled) {
        opts[j].focus();
        break;
      }
  };
  if (index >= 0) opts[index + 1]?.focus({ preventScroll: true });
}

export function comparisonPanel(panel, doc, comparison, cancel) {
  const head = section(panel);
  element(head, "h2", l("Compare alternatives", "比较方案"));
  element(
    head,
    "p",
    l(
      "Compare saved checks with the current design. Keeping it creates no revision.",
      "以当前设计为基准比较已保存检查。保留原设计不会创建修订。",
    ),
  );
  const why = field(
    head,
    l("Reason for choice (optional)", "选择理由（可选）"),
    comparison.reason ?? "",
    "text",
  );
  why.maxLength = 220;
  why.oninput = () => (comparison.reason = why.value);
  const actions = buttons(head);
  button(actions, l("Download alternatives", "下载方案"), () =>
    download("alternatives.json", comparison.input),
  );
  button(actions, l("Cancel", "取消"), cancel);
  const current = {
    balances: doc.balances,
    reviews: doc.reviews ?? doc.state.checks.map((check) => ({ check })),
  };
  const scope = comparison.input.scope;
  if (scope) current.trial = { outcome: currentTrial(head, doc, scope) };
  else
    trialPanel(head, [
      ...current.reviews.map((r) => ({
        ...r,
        title: l("Current", "当前"),
        span: r.report && boxSpan(doc, comparison.view, r.check),
      })),
      ...comparison.rows.flatMap((choice) =>
        (choice.reviews ?? []).map((r) => ({ ...r, title: choice.name })),
      ),
    ]);
  for (const choice of [current, ...comparison.rows]) {
    const block = section(panel);
    block.classList.add("d-option");

    if (choice === current) {
      element(block, "h3", l("Current design", "当前设计"));
    } else {
      const source = comparison.input.alternatives.find(
        (a) => a.name === choice.name,
      );
      const edits = element(block, "details");
      element(
        edits,
        "summary",
        choice.name +
          " · " +
          choice.edits.length +
          l(choice.edits.length === 1 ? " edit" : " edits", " 项修改"),
      );
      for (const a of source.actions)
        element(
          edits,
          "p",
          a.id +
            " · " +
            fieldName(a.kind) +
            " " +
            a.field +
            " · " +
            a.from +
            " → " +
            a.value,
        );
    }
    if (choice.error) {
      element(block, "p", choice.error);
      continue;
    }
    if (choice.trial) outcomeText(block, choice.trial.outcome);
    for (const b of choice.balances ?? []) balanceSummary(block, b);
    for (const row of choice.reviews) {
      const r = row.report?.result;
      const miss =
        r &&
        row.check.purpose === "clearance" &&
        r.assessment.status !== "within";
      const label =
        pair(row.check) +
        (row.check.purpose === "clearance"
          ? " " + boundary(row.check) + preference(row.check)
          : "");
      const line = element(block, "div", undefined, "d-comparison");
      element(line, "span", label);
      element(line, "strong", r ? number(r.distance_mm) + " mm" : summary(row));
      if (
        miss ||
        !r ||
        (row.check.purpose === "contact" && r.finding !== "touching")
      )
        line.classList.add("d-warning");
      if (r?.assessment?.status === "uncertain")
        element(
          block,
          "small",
          l("Numeric boundary unresolved", "数值精度不足，临界值未判定"),
        );
      else if (r && row.check.purpose === "clearance") {
        const { margin, offset } = r.assessment;
        element(
          block,
          "small",
          l("Margin ", "余量 ") +
            number(margin) +
            " mm" +
            (offset === null
              ? ""
              : l(" · deviation ", " · 偏差 ") + number(offset) + " mm"),
        );
      }
      if (r?.planes)
        element(
          block,
          "small",
          r.basis === "nominal"
            ? l("Declared planes", "名义平面")
            : l("Box faces", "长方体表面"),
        );
      else if (r) {
        if (row.check.purpose === "contact")
          element(block, "small", fieldName(r.finding));
        if (!["contact", "separated"].includes(r.relation))
          element(
            block,
            "small",
            l("Solid relation · ", "实体关系 · ") + fieldName(r.relation),
          );
        else if (row.report.roles.some((x) => x !== "model"))
          element(block, "small", l("Surface only", "仅限表面"));
      }
    }
    if (choice === current) {
      if (!choice.reviews.length)
        element(block, "p", l("No saved checks.", "尚未保存检查。"));

      continue;
    }
    if (!choice.targets.length)
      element(
        block,
        "p",
        l("No saved spatial checks affected.", "未影响已保存的空间检查。"),
      );
  }
}
