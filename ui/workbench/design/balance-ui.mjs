import { planningControls } from "./planning-ui.mjs";
import { participants } from "./balance.mjs";
import { occurrence } from "./model.mjs";
import { role, planeAxes } from "./datums.mjs";
import {
  element,
  field,
  fieldName,
  button,
  select,
  local as l,
  section,
} from "./controls.mjs";

function unavailable(code) {
  return {
    ambiguous: l(
      "Resolve duplicate pair goals in Saved checks.",
      "请在已保存检查中解决重复的配对目标。",
    ),
    missing: l(
      "Restore the span requirement and both side checks.",
      "请恢复跨度要求和两侧检查。",
    ),
    detail: l("Recheck with detailed geometry.", "请载入详细几何并复查。"),
    coverage: l(
      "The three faces need a common overlap.",
      "三个端面需要有共同的重叠区域。",
    ),
    order: l(
      "The middle must fit between the supports in axis order.",
      "中间件须沿轴向位于两支撑之间。",
    ),
    roles: l(
      "Use two models and a model or envelope between them.",
      "请使用两件完整模型，中间可选模型或占位体。",
    ),
    boxes: l(
      "Requires three verified axis-aligned boxes.",
      "需要三个已验证的轴对齐长方体。",
    ),
    precision: l(
      "Coordinates exceed the supported precision.",
      "坐标超出支持的精度。",
    ),
    evidence: l(
      "Recheck all three surface measurements.",
      "请复查三组表面距离。",
    ),
  }[code];
}
function target(rule) {
  return rule.tolerance === null
    ? l("Prefer equal gaps", "优先等距")
    : l("Difference ≤ ", "两侧差值 ≤ ") + rule.tolerance + " mm";
}
export function balanceSummary(parent, b) {
  const { rule } = b;
  element(
    parent,
    "h3",
    l("Balance", "居中关系") +
      " · " +
      rule.axis.toUpperCase() +
      " · " +
      participants(rule).join(" → "),
  );
  element(parent, "p", target(rule));
  if (b.problem) {
    element(
      parent,
      "p",
      l("Unresolved · ", "未判定 · ") + unavailable(b.problem),
    );
    return;
  }
  const status = {
    within: l("Met", "满足"),
    outside: l("Outside limit", "超出限制"),
    preference: l("Preference", "偏好"),
  };
  element(
    parent,
    "p",
    status[b.status] +
      " · " +
      b.left +
      " / " +
      b.right +
      " mm · " +
      l("difference ", "差值 ") +
      b.difference +
      " mm",
  );
  element(
    parent,
    "p",
    l("Center offset", "中心偏移") +
      " · " +
      (b.offset > 0 ? "+" : "") +
      b.offset +
      " mm · " +
      fieldName(b.bindings[1].role),
  );
  const more = element(parent, "details");
  element(more, "summary", l("Opposing faces & overlap", "相对端面与重叠范围"));
  element(
    more,
    "p",
    b.bindings
      .map(
        ({ part, id, role }, i) =>
          part +
          " · " +
          id +
          " (" +
          fieldName(role) +
          ") " +
          ["+", "−/+", "−"][i] +
          rule.axis.toUpperCase(),
      )
      .join(" → "),
  );
  element(
    more,
    "p",
    planeAxes(rule.axis)
      .map(
        (a, i) =>
          a.toUpperCase() + " " + b.footprint[i] + " … " + b.footprint[i + 2],
      )
      .join(" · ") + " mm",
  );
}
function goalControl(parent, rule, apply, label) {
  const mode = select(parent, l("Balance goal", "居中目标"), [
    ["prefer", l("Prefer equal gaps", "优先等距")],
    ["exact", l("Require equal gaps", "要求等距")],
    ["bound", l("Limit difference", "限制差值")],
  ]);
  const amount = field(
    parent,
    l("Maximum difference · mm", "最大差值 · mm"),
    rule.tolerance ?? 0,
  );
  amount.min = 0;
  mode.value =
    rule.tolerance === null ? "prefer" : rule.tolerance ? "bound" : "exact";
  mode.onchange = () => (amount.parentElement.hidden = mode.value !== "bound");
  mode.onchange();
  return button(parent, label, () => {
    if (mode.value === "bound" && !amount.reportValidity()) return;
    apply({
      ...rule,
      tolerance:
        mode.value === "prefer"
          ? null
          : mode.value === "exact"
            ? 0
            : amount.valueAsNumber,
    });
  });
}
export function offerBalance(parent, doc, c, span, measure) {
  if (!span) return;
  const [id, other] = span.sign > 0 ? [c.id, c.other] : [c.other, c.id];
  const available = doc.state.ids.filter(
    (key) =>
      key !== id &&
      key !== other &&
      ["model", "envelope"].includes(role(doc.state, key)) &&
      !doc.state.balances.some(
        (b) =>
          b.id === id &&
          b.other === other &&
          b.middle === key &&
          b.axis === span.axis,
      ),
  );
  if (!available.length) return;
  const box = element(parent, "details");
  element(
    box,
    "summary",
    l("Compare side gaps", "比较两侧间距") + " · " + span.axis.toUpperCase(),
  );
  element(
    box,
    "p",
    l(
      "Choose a box between these supports. Missing side checks will be saved as observations.",
      "选择两支撑之间的长方体。缺少的侧面检查将保存为观察值。",
    ),
  );
  const middle = select(box, l("Middle instance", "中间实例"), [
    ["", l("Choose…", "请选择…")],
    ...available.map((key) => [
      key,
      occurrence(doc.state, key).part +
        " · " +
        key +
        " · " +
        fieldName(role(doc.state, key)),
    ]),
  ]);
  const add = goalControl(
    box,
    { kind: "balance", id, other, axis: span.axis, tolerance: null },
    (r) => measure({ ...r, middle: middle.value }),
    l("Track balance", "保存居中关系"),
  );
  add.disabled = true;
  middle.onchange = () => (add.disabled = !middle.value);
}
export function savedBalances(panel, doc, measure, compare) {
  for (const b of doc.balances ?? []) {
    const box = section(panel);
    balanceSummary(box, b);
    planningControls(box, doc, b, compare);
    const edit = element(box, "details");
    element(
      edit,
      "summary",
      l("Edit or recheck balance", "编辑或复查居中关系"),
    );
    goalControl(
      edit,
      b.rule,
      (r) => measure(r),
      l("Save & check all three pairs", "保存并检查三组距离"),
    );
    const { tolerance, ...identity } = b.rule;
    button(edit, l("Remove balance only", "仅移除居中关系"), () =>
      measure({ ...identity, kind: "removeBalance" }),
    );
  }
}
