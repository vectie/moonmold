import { local as l, button, element, select, field } from "./controls.mjs";
import { participants } from "./balance.mjs";
import { movement, activeBalance } from "./movement.mjs";
import { plan, evaluate } from "./planning.mjs";
import { restrictGroup } from "./proposals.mjs";
import { rerun } from "./trial-history.mjs";

const modes = () => [
  ["independent", l("Independent", "独立偏移")],
  ["linked", l("Move together", "同向联动")],
];
function assumptions(box, s) {
  const fixed = participants(s).filter((id) => !s.movable.includes(id));
  element(
    box,
    "p",
    s.axis.toUpperCase() +
      " · " +
      l("Movable ", "可移动 ") +
      s.movable.join(", ") +
      " · " +
      l("Fixed ", "固定 ") +
      fixed.join(", "),
  );
  element(
    box,
    "p",
    l("Digital trial", "数字试验") +
      " · " +
      s.id +
      " / " +
      s.other +
      " ±" +
      s.shift +
      " mm · " +
      modes().find(([v]) => v === s.mode)[1] +
      " · " +
      s.middle +
      l(" held still", " 保持静止"),
  );
}
const shifts = (corner) =>
  " (" + corner.shifts.map((n) => (n > 0 ? "+" : "") + n).join(", ") + ")";
export function outcomeText(parent, { span, balance, side, passes }) {
  element(
    parent,
    "strong",
    passes
      ? l("Trial limits met", "满足试验条件")
      : l("Trial outside limits", "超出试验条件"),
  );
  element(
    parent,
    "p",
    l("Worst span margin ", "最小跨度余量 ") +
      span.margin +
      " mm" +
      shifts(span),
  );
  element(
    parent,
    "p",
    l("Largest difference ", "最大差值 ") +
      balance.difference +
      " mm" +
      shifts(balance),
  );
  if (side.clearance < 0)
    element(
      parent,
      "p",
      l("Side overlap ", "侧面侵入 ") + -side.clearance + " mm" + shifts(side),
    );
}
export function currentTrial(parent, doc, scope) {
  assumptions(parent, scope);
  return evaluate(activeBalance(doc, scope), scope);
}
function conflict(res, scope) {
  switch (res.conflict) {
    case "difference":
      return (
        l(
          "Even if centered, shifting both supports by +",
          "即使居中，两支撑同向平移 +",
        ) +
        scope.shift +
        l(" mm gives a difference of ", " mm，差值仍达 ") +
        res.required +
        " mm."
      );
    case "span":
      return (
        l(
          "The required lower span exceeds the upper span",
          "跨度下限超过上限",
        ) +
        " · " +
        res.limits.join(" > ") +
        " mm"
      );
    case "side":
      return l(
        "A fixed side has too little room for that shift.",
        "固定侧的间距不足以容纳该偏移。",
      );
    case "fixed":
      return l(
        "No span fits these fixed positions and limits.",
        "固定位置与限制条件下没有可行跨度。",
      );
    case "grid":
      return l(
        "Exact balance needs a finer grid.",
        "当前精度无法表示严格等距。",
      );
  }
}
export function planningControls(parent, doc, b, compare) {
  if (b.problem) return;
  if (b.goal.kind !== "range") {
    element(
      parent,
      "p",
      l(
        "Set an allowed span range to compare placements.",
        "设置跨度允许区间后即可比较位置。",
      ),
    );
    return;
  }
  const box = element(parent, "details");
  element(box, "summary", l("Find feasible spans", "查找可行跨度"));
  const { id, other, middle } = b.rule;
  const movable = select(
    box,
    l("Movable along ", "可移动轴 ") + b.rule.axis.toUpperCase(),
    [
      [id + "," + other, id + " + " + other],
      ...[id, other, middle].map((k) => [k, k]),
    ],
  );
  const shift = field(box, l("Support shift ± mm", "支撑偏移 ± mm"), 0);
  shift.min = 0;
  const mode = select(box, l("Support motion", "支撑联动方式"), modes());
  const note = element(box, "p");
  const output = element(box, "div");
  output.setAttribute("aria-live", "polite");
  function scope() {
    return movement(
      b.rule,
      movable.value.split(","),
      shift.valueAsNumber,
      mode.value,
    );
  }
  const reset = () => {
    output.replaceChildren();
    const s = scope();
    note.textContent =
      l("Fixed during editing · ", "编辑时固定 · ") +
      participants(s)
        .filter((k) => !s.movable.includes(k))
        .join(", ") +
      l(
        " and all other parts. Trial shifts affect both supports only.",
        " 及其他未选零件。试验仅偏移两支撑。",
      );
  };
  for (const el of [movable, shift, mode]) el.oninput = reset;
  reset();
  button(box, l("Calculate spans", "计算跨度"), () => {
    if (!shift.reportValidity()) return;
    reset();
    try {
      const s = scope();
      const res = plan(
        doc,
        s,
        l(
          ["Nearest preference", "Largest span margin"],
          ["最接近偏好", "最大跨度余量"],
        ),
      );
      if (res.conflict) element(output, "p", conflict(res, s));
      else {
        element(
          output,
          "strong",
          l("Feasible span · ", "可行跨度 · ") +
            res.interval.join(" – ") +
            " mm",
        );
        if (res.proposal)
          button(
            output,
            l("Compare feasible moves", "比较可行位移"),
            () => compare(res.proposal),
            true,
          );
        else
          element(
            output,
            "p",
            l(
              "The current design already matches the distinct targets.",
              "当前设计已符合所选目标。",
            ),
          );
      }
      element(
        output,
        "p",
        l(
          "Current design · span, side fit and balance only",
          "当前设计 · 仅检验跨度、两侧容纳空间与居中关系",
        ),
      );
      outcomeText(output, res.current);
    } catch {
      element(
        output,
        "p",
        l(
          "Check the dimensions and shift precision (up to 9 decimal places).",
          "请核对尺寸和偏移精度，最多 9 位小数。",
        ),
      );
    }
    output.scrollIntoView({ block: "nearest" });
  });
  box.append(output);
  const file = field(
    box,
    l("Filter grouped proposals · v2 JSON", "筛选组合方案 · v2 JSON"),
    "",
    "file",
  );
  file.accept = ".json";
  file.onchange = async () => {
    const input = file.files[0];
    if (!input || !shift.reportValidity()) return;
    file.value = "";
    try {
      if (input.size > 16000) throw Error();
      const raw = JSON.parse(await input.text());
      if (!file.isConnected) return;
      reset();
      const { proposal, excluded } = restrictGroup(doc, raw, scope());
      if (excluded.length)
        element(
          output,
          "p",
          l("Excluded by fixed parts or axis · ", "因固定零件或轴向排除 · ") +
            excluded.join(", "),
        );
      if (proposal)
        button(output, l("Compare permitted moves", "比较允许的位移"), () =>
          compare(proposal),
        );
    } catch {
      reset();
      element(
        output,
        "p",
        l(
          "Choose a v2 group for this revision with matching starting values.",
          "请选择起始值与当前版本一致的 v2 组合方案。",
        ),
      );
    }
    output.scrollIntoView({ block: "nearest" });
  };
}
function trialDetails(parent, trial) {
  const { goal } = trial;
  element(
    parent,
    "p",
    l("Span range", "跨度区间") +
      " · " +
      goal.minimum +
      " – " +
      goal.maximum +
      " mm",
  );
  element(
    parent,
    "p",
    l("Side gaps", "两侧间距") +
      " · " +
      trial.left +
      " / " +
      trial.right +
      " mm · " +
      (trial.rule.tolerance === null
        ? l("Prefer equal gaps", "优先等距")
        : l("Difference ≤ ", "差值 ≤ ") + trial.rule.tolerance + " mm"),
  );
  outcomeText(parent, trial.outcome);
}
export function historyTrial(parent, doc, choice) {
  const scope = choice.proposal.scope;
  element(parent, "h3", l("Recorded trial", "历史试验"));
  assumptions(parent, scope);
  trialDetails(parent, choice.trial);
  const policy = element(parent, "details");
  element(policy, "summary", l("Calculation policy", "计算规则"));
  element(policy, "small", choice.trial.policy);
  const mode = select(parent, l("Rerun motion", "重试联动方式"), modes());
  mode.value = scope.mode;
  const output = element(parent, "div");
  output.setAttribute("aria-live", "polite");
  mode.onchange = () => output.replaceChildren();
  button(parent, l("Rerun on current design", "在当前设计重试"), () => {
    output.replaceChildren();
    try {
      const res = rerun(doc, choice, mode.value);
      if (res.rebind) {
        element(
          output,
          "p",
          l(
            "Part or role changed. Check the new reference in Inspect.",
            "零件或用途已变化。请在检查中重新确认参照。",
          ),
        );
        return;
      }
      element(output, "h3", l("Current trial", "当前试验"));
      if (res.changed)
        element(output, "p", l("Using changed goals.", "使用已更改的目标。"));
      assumptions(output, res.scope);
      trialDetails(output, res.current);
    } catch {
      element(
        output,
        "p",
        l(
          "Binding unavailable. Restore and check the three pairs in Inspect.",
          "缺少有效参照。请在检查中恢复并复查三组距离。",
        ),
      );
    } finally {
      output.scrollIntoView({ block: "nearest" });
    }
  });
  parent.append(output);
}
