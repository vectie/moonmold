import {
  definitions,
  occurrence,
  parameters,
  impacts,
  proposal,
  affectedChecks,
} from "./document.mjs";
import { recipe, activeSource } from "./projection.mjs";
import {
  local as l,
  fieldName,
  element,
  button,
  field,
  select,
  section,
  number,
  download,
} from "./controls.mjs";

const terms = {
  geometry: "几何",
  sections: "剖面",
  assembly: "装配",
  "surface checks": "表面检查",
  mass: "质量",
  inventory: "清单",
  "placed count": "放置数",
  "mass totals": "总质量",
  "assembly order": "装配顺序",
  shape: "形状",
  placement: "位置",
  density: "密度",
  quantity: "数量",
  order: "顺序",
};
export function changes(parent, base, target) {
  const affected = impacts(base, target);
  const list = element(parent, "ul", undefined, "d-list");
  for (const item of affected) {
    const text = [
      item.part,
      item.ids.join(", "),
      l(item.change, terms[item.change]),
    ]
      .filter(Boolean)
      .join(" · ");
    element(
      list,
      "li",
      text + " → " + item.recheck.map((k) => l(k, terms[k])).join(", "),
    );
  }
  const checks = affectedChecks(target, affected);
  if (checks.length)
    element(
      parent,
      "p",
      l("Measure again · ", "重新测量 · ") +
        checks.map((c) => c.id + " ↔ " + c.other).join(", "),
    );
  if (!affected.length)
    element(
      parent,
      "p",
      l(
        "No changes to shape, placement or inventory.",
        "形状、位置和清单未改变。",
      ),
    );
}

export function editPanel(panel, doc, id, view, preview, load, alert) {
  const state = doc.state,
    instance = occurrence(state, id),
    def = definitions(state).get(instance.part);
  const reference = state.type === "reference";
  const part = state.request.parts.includes(def);
  const placed = state.request.assembly.instances.filter(
    (p) => p.part === def.part,
  ).length;
  const item = view.world.get(id);
  const intro = section(panel);
  element(intro, "h2", instance.part);
  element(
    intro,
    "p",
    id +
      " · " +
      (state.profile
        ? l("Profile", "轮廓")
        : part
          ? l("Part", "零件")
          : l("Envelope", "占位体")) +
      " · " +
      placed +
      l(" placed", " 个实例"),
  );
  if (item.local.overview)
    button(intro, l("Load detailed geometry", "载入详细几何"), load);
  else if (state.type === "batch" && part)
    element(
      intro,
      "p",
      number(item.local.volume_mm3) +
        " mm³ · " +
        number(item.local.volume_mm3 * def.density_kg_per_mm3 * 1000) +
        " g " +
        l("each", "每件"),
    );
  if (item.local.sealed_numerical_loops)
    element(
      intro,
      "p",
      l("Sealed numerical loops", "已封闭的数值小环") +
        " · " +
        item.local.sealed_numerical_loops,
    );
  const form = element(panel, "form");
  const values = [];
  const collect = () => values.flatMap((fn) => fn() ?? []);
  const dirty = () => collect().length > 0;
  function numeric(parent, label, kind, key, n) {
    const input = field(parent, label, n);
    values.push(() =>
      input.valueAsNumber === n
        ? null
        : { id, kind, field: key, value: input.valueAsNumber },
    );
    return input;
  }
  const pose = section(form);
  element(
    pose,
    "h3",
    reference
      ? l("Translation · mm", "平移 · mm")
      : l("This instance · origin in mm", "本实例 · 原点位置 mm"),
  );
  const grid = element(pose, "div", undefined, "wb-axis-row");
  for (const k of ["x", "y", "z"])
    numeric(grid, k.toUpperCase(), "move", k, instance.frame.origin[k]);
  const group = section(form);
  if (reference) {
    element(
      group,
      "p",
      l(
        "Placement only. To change the shape, open the original recipe.",
        "这里只修改位置。修改形状请打开原始配方。",
      ),
    );
    const hash = def.reference.source.text
      ?.slice(0, 240)
      .match(/recipe ([a-f0-9]{64})/);
    if (hash)
      element(group, "p", l("Recipe digest · ", "配方摘要 · ") + hash[1]);
  } else element(group, "h3", l("Shared definition", "共享定义"));
  if (placed > 1)
    element(
      group,
      "p",
      l(
        "Shape changes affect all " + placed + " occurrences.",
        "形状修改影响全部 " + placed + " 个实例。",
      ),
    );
  const params = parameters(state, def);
  if (params.length) {
    const choose = select(
      group,
      l("Parameter", "参数"),
      params.map((p, i) => [i, i + 1 + " · " + fieldName(p.label)]),
    );
    const value = field(group, l("New value", "新数值"), params[0].value);
    const pending = new Map();
    const count = element(group, "small");
    value.oninput = () => {
      const i = choose.selectedIndex;
      if (value.valueAsNumber === params[i].value) pending.delete(i);
      else pending.set(i, value.value);
      count.textContent = pending.size
        ? l("Changed parameters · ", "已修改参数 · ") +
          [...pending.keys()].map((i) => i + 1).join(", ")
        : "";
    };
    choose.onchange = () => {
      value.value =
        pending.get(choose.selectedIndex) ?? params[choose.selectedIndex].value;
    };
    values.push(() =>
      [...pending].map(([field, v]) => ({
        id,
        kind: "parameter",
        field,
        value: v === "" ? NaN : Number(v),
      })),
    );
  }
  if (state.type === "batch" && part) {
    const inv = element(group, "details");
    element(inv, "summary", l("Inventory and density", "清单和密度"));
    numeric(
      inv,
      l("Quantity", "数量"),
      "inventory",
      "quantity",
      def.quantity,
    ).step = "1";
    numeric(
      inv,
      l("Density · kg/mm³", "密度 · kg/mm³"),
      "inventory",
      "density_kg_per_mm3",
      def.density_kg_per_mm3,
    );
    if (placed !== def.quantity)
      element(
        group,
        "p",
        l(
          "Inventory differs from placed count. Check the scope of this view.",
          "清单和放置数量不同，请核对视图范围。",
        ),
      );
  }
  const submit = element(
    group,
    "button",
    l("Preview change", "预览修改"),
    "primary",
  );
  submit.type = "submit";
  form.onsubmit = (e) => {
    e.preventDefault();
    preview(collect());
  };
  const suggest = element(group, "details");
  element(suggest, "summary", l("Review a proposed edit", "审核修改建议"));
  element(
    suggest,
    "p",
    l(
      "Use a proposal bound to this revision and instance. Preview before applying.",
      "建议需绑定此版本及实例。请先预览再应用。",
    ),
  );
  button(suggest, l("Download proposed changes", "下载修改建议"), () => {
    const actions = collect();
    if (
      !actions.length ||
      actions.length > 24 ||
      actions.some((a) => !Number.isFinite(a.value))
    )
      return alert(
        l("Change 1–24 numeric values first.", "请先修改 1–24 个数值。"),
      );
    download(def.part + ".proposal.json", {
      schema: "moonmold.design-proposal.v1",
      parent: doc.log.head,
      actions,
    });
  });
  const input = field(suggest, l("Proposal JSON", "建议 JSON"), "", "file");
  input.accept = ".json";
  input.onchange = async () => {
    const file = input.files[0];
    if (!file) return;
    try {
      if (file.size > 16000) throw Error("Proposal is too large");
      const text = await file.text();
      if (!input.isConnected) return;
      const edits = proposal(text, doc, id);
      if (
        !dirty() ||
        confirm(
          l(
            "Replace pending edits with this proposal?",
            "用建议替换尚未预览的修改？",
          ),
        )
      )
        preview(edits);
    } catch (e) {
      alert(e.message);
    } finally {
      input.value = "";
    }
  };
  const files = section(panel);
  element(files, "h3", l("Source files", "来源文件"));
  if (state.type === "batch") {
    button(files, l("Part recipe", "单件配方"), () =>
      download(def.part + ".recipe.json", recipe(def)),
    ).className = "d-source";
  }
  button(
    files,
    reference
      ? l("Current layout", "当前布局")
      : state.type === "batch"
        ? l("Current batch request", "当前装配请求")
        : l("Current recipe", "当前配方"),
    () => download(def.part + ".source.json", activeSource(state)),
  ).className = "d-source";
  element(
    files,
    "p",
    l(
      "Save design keeps the placement, original source and history. Standalone recipes carry only the definition.",
      "保存设计会保留位置、原始来源和历史。单件配方只包含定义。",
    ),
  );
  return dirty;
}

export function historyPanel(panel, doc, original, restore) {
  const block = section(panel),
    { log, state } = doc;
  element(block, "h3", l("Changes from original", "与原版比较"));
  changes(block, original, state);
  element(
    block,
    "p",
    l(
      "Recheck the listed dependencies. Prior reviews remain with their original files.",
      "请复核列出的依赖项。历史评审仍属于原文件。",
    ),
  );
  button(block, l("Download original", "下载原版"), () =>
    download(state.request.project + ".original.json", log.source),
  );
  const history = section(panel);
  element(history, "h3", l("Local revisions", "本地修订"));
  for (let i = log.changes.length; i >= 0; i--) {
    const change = log.changes[i - 1];
    const b = button(
      history,
      change
        ? "r" +
            i +
            " · " +
            change.actions.map((a) => a.id + " " + fieldName(a.kind)).join(", ")
        : l("Original", "原版"),
      () => restore(i),
    );
    b.disabled = i === log.changes.length;
    b.className = "d-source";
  }
  const refs = element(history, "details");
  element(refs, "summary", "SHA-256");
  element(refs, "p", l("Source", "来源") + " · " + log.source_sha256);
  element(
    refs,
    "p",
    l("Parent", "父版本") + " · " + (log.changes.at(-1)?.parent || "—"),
  );
  element(refs, "p", l("Current", "当前") + " · " + log.head);
}
