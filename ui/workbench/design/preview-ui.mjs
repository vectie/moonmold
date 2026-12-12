import { activeBalance } from "./movement.mjs";
import { evaluate } from "./planning.mjs";
import { entryFor } from "./review.mjs";
import { body, dimensions } from "./direct.mjs";
import { outline, boundsShape } from "./drawing.mjs";
import { changes } from "./editor.mjs";
import { reviewList, actionList, coveragePanel } from "./review-ui.mjs";
import { local as l, element, section, button } from "./controls.mjs";

export function previewPanel({
  panel,
  get,
  doc,
  draft,
  projection,
  comparison,
  preview,
  locate,
  display,
  apply,
  back,
  dismissOptions,
}) {
  const block = section(panel);
  element(block, "h2", l("Preview changes", "预览修改"));
  const choice = draft.next.log.changes
    .at(-1)
    .actions.find((a) => a.kind === "trialChoice");
  if (choice) {
    const scope = choice.proposal.scope,
      balance = activeBalance(draft.next, scope);
    const nominal = evaluate(balance, { ...scope, shift: 0 }).span;
    const worst = choice.trial.outcome.span;
    const label =
      l("Nominal margin ", "名义余量 ") +
      nominal.margin +
      " mm · " +
      l("Worst trial ", "试验最小余量 ") +
      worst.margin +
      " mm";
    const pair = entryFor(draft.next, balance.goal);
    const control = button(block, label, () => locate(pair, control));
    control.className = "d-locate";
    control.setAttribute("aria-pressed", "false");
    element(
      block,
      "p",
      l("Worst shifts · ", "最坏偏移 · ") +
        scope.id +
        " " +
        worst.shifts[0] +
        " / " +
        scope.other +
        " " +
        worst.shifts[1] +
        " mm",
    );
  }
  actionList(block, doc, draft.next);
  reviewList(
    block,
    draft.next,
    { reviews: [...doc.reviews, ...draft.before] },
    draft.targets,
    locate,
  );
  coveragePanel(block, draft, preview);
  changes(block, doc.state, draft.next.state);
  element(
    block,
    "p",
    draft.p.files
      ? l("Native assembly and views rebuilt", "已重建原生装配与视图")
      : draft.p.requested.length
        ? l("Rebuilt · ", "重新计算 · ") + draft.p.requested.join(", ")
        : l("Local meshes reused", "沿用局部网格"),
  );
  const buttons = get("actions");
  if (draft.coverage.hints.length) {
    const alert = element(
      buttons,
      "span",
      l("Unchecked neighbours", "未检查的邻近关系") +
        " · " +
        draft.coverage.hints.length,
    );
    alert.dataset.alert = "";
  }
  const modes = get("tools");
  modes.hidden = false;
  function layer(key) {
    for (const el of modes.children)
      el.setAttribute("aria-pressed", String(el.dataset.layer === key));
    const ghost = [];
    if (key === "overlay")
      for (const a of draft.next.log.changes.at(-1).actions) {
        if (!doc.state.ids.includes(a.id)) continue;
        const part = body(doc.state, a.id);
        if (dimensions(part.kind).length) ghost.push(outline(part));
        else {
          ghost.push(outline(boundsShape(projection.world.get(a.id))));
        }
      }
    display(key === "original" ? projection : draft.p, ghost);
  }
  for (const [key, name] of [
    ["original", l("Before", "原版")],
    ["candidate", l("Candidate", "候选")],
    ["overlay", l("Original bounds", "原位轮廓")],
  ]) {
    const control = button(modes, name, () => layer(key));
    control.dataset.layer = key;
    if (key === "original")
      control.title = l("Hold B for the original", "按住 B 查看原版");
    control.setAttribute("aria-pressed", String(key === "candidate"));
  }
  button(buttons, l("Apply revision", "应用修订"), apply, true);
  button(
    buttons,
    comparison ? l("Back to options", "返回方案") : l("Cancel", "取消"),
    back,
  );

  if (comparison)
    button(buttons, l("Keep original", "保留原版"), dismissOptions);
}
