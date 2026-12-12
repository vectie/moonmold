import { historyTrial } from "./planning-ui.mjs";
import { isChoice, GROUP, choiceLabel } from "./proposals.mjs";
import { SCOPED } from "./movement.mjs";
import { featureEditor } from "./features.mjs";
import { scopeFields } from "./scope-ui.mjs";
import { definitions, occurrence, impacts, proposal } from "./document.mjs";
import { reviewList, goalText } from "./review-ui.mjs";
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
  added: "新增对象",
  removed: "移除对象",
  geometry: "几何",
  sections: "剖面",
  assembly: "装配",
  "surface checks": "表面检查",
  mass: "质量",
  inventory: "清单",
  "placed count": "放置数",
  "mass totals": "总质量",
  "assembly order": "装配顺序",
  variant: "单件变体",
  scope: "几何用途或基准",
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

export function editPanel(panel, doc, id, view, preview, load, alert, compare) {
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
  else if (state.nativeSource)
    element(
      intro,
      "p",
      number(item.local.volume_mm3) +
        " mm³ · " +
        (state.type === "building"
          ? def.record.materialId
          : def.record.material),
    );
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
    state.type === "building"
      ? l("Component centre · mm", "部件中心 · mm")
      : reference || state.type === "scene"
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
  } else
    element(
      group,
      "h3",
      state.nativeSource
        ? l("Component dimensions", "部件尺寸")
        : l("Shared definition", "共享定义"),
    );
  featureEditor(group, state, def, id, values);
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
  values.push(scopeFields(group, state, id));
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
      "Load a single-instance edit or compare grouped alternatives for this revision.",
      "可导入此版本的单实例建议或多实例组合方案。请先预览再应用。",
    ),
  );
  button(suggest, l("Download proposed changes", "下载修改建议"), () => {
    const actions = collect();
    if (
      !actions.length ||
      actions.length > 24 ||
      actions.some(
        (a) =>
          !["inventory", "move", "parameter"].includes(a.kind) ||
          !Number.isFinite(a.value),
      )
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
      const inputData = JSON.parse(text);
      const edits = [GROUP, SCOPED].includes(inputData.schema)
        ? null
        : proposal(text, doc, id);
      if (
        !dirty() ||
        confirm(
          l(
            "Replace pending edits with this proposal?",
            "用建议替换尚未预览的修改？",
          ),
        )
      )
        edits ? preview(edits) : compare(inputData);
    } catch (e) {
      alert(e.message);
    } finally {
      input.value = "";
    }
  };
  if (state.nativeSource) {
    nativeFiles(panel, doc, view, item.local.file, dirty, alert);
    return dirty;
  }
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

function decisionHistory(parent, doc) {
  const { log } = doc;
  for (const chapter of [...(log.chapters ?? []), log])
    for (const row of chapter.changes)
      for (const a of row.actions) {
        if (a.kind === "decision") element(parent, "p", a.value);
        if (!isChoice(a)) continue;
        const box = element(parent, "details");
        element(box, "summary", choiceLabel(a));
        if (a.trial) historyTrial(box, doc, a);
        element(
          box,
          "p",
          l(
            "Compared distances at the parent revision · mm. A dash means unavailable.",
            "当时比较的距离 · mm。横线表示无法取得结果。",
          ),
        );
        const names = [
          l("Original", "原版"),
          ...a.proposal.alternatives.map((x) => x.name),
        ];
        a.checks.forEach((c, i) => {
          element(box, "p", goalText(c));
          names.forEach((name, j) => {
            const line = element(box, "div", undefined, "d-comparison");
            element(line, "span", name);
            const value = a.values[j][i];
            element(line, "strong", value === null ? "—" : number(value));
          });
        });
        element(box, "p", l("Parent", "父版本") + " · " + row.parent);
        element(box, "p", "SHA-256 · " + a.sha256);
        button(box, l("Download compared proposals", "下载当时的方案"), () =>
          download("compared-" + row.parent.slice(0, 10) + ".json", a.proposal),
        );
      }
}
function nativeFiles(panel, doc, view, partName, dirty, alert) {
  const files = section(panel);
  const { state, log } = doc;
  const rows = [
    ["input-plan.json", l("Building plan", "建筑方案")],
    ["model.scene.json", l("Editable scene", "可编辑场景")],
    ["model.3mf", l("Assembly · 3MF", "装配 · 3MF")],
    ["model.glb", l("Appearance · GLB", "外观 · GLB")],
    ["model.stl", l("Assembly surface · STL", "装配表面 · STL")],
    [partName, l("Selected part · STL", "选中部件 · STL")],
    ...Array.from(view.files.keys())
      .filter((n) => n.endsWith(".png"))
      .map((n) => [n, n]),
    ["scene-manifest.json", l("Geometry report", "几何报告")],
    ["native-evidence.json", l("Native build evidence", "原生构建记录")],
  ].filter(([name]) => view.files.has(name));
  rows.push(["lineage.json", l("Revision and file hashes", "修订与文件摘要")]);
  const choice = select(files, l("Review file", "审查文件"), rows);
  button(files, l("Download file", "下载文件"), () => {
    if (dirty())
      return alert(
        l(
          "Preview and apply pending edits before downloading.",
          "请先预览并应用未提交的修改，再下载文件。",
        ),
      );
    const name = choice.value;
    download(
      name,
      name === "lineage.json"
        ? {
            ...view.lineage,
            revision: log.head,
            source_sha256: log.source_sha256,
          }
        : view.files.get(name),
    );
  }).className = "d-source";
  element(
    files,
    "p",
    l(
      "Measurements use the STL surface. Save design keeps source and history.",
      "测量使用 STL 表面。保存设计会保留原始来源与历史。",
    ),
  );
  if (state.type === "building") {
    const details = element(files, "details");
    element(details, "summary", l("Unverified assumptions", "待核实事项"));
    for (const text of state.nativeSource.unknowns) element(details, "p", text);
  }
}

export function historyPanel(
  panel,
  doc,
  original,
  restore,
  continueHistory,
  locate,
) {
  const block = section(panel),
    { log, state } = doc;
  element(block, "h3", l("Changes from original", "与原版比较"));
  changes(block, original, state);
  if (!log.changes.length && !log.chapters?.length)
    element(block, "p", l("No revision to compare yet.", "尚无可比较的版本。"));
  reviewList(block, doc, undefined, state.checks, locate);
  if (state.decisions.length) {
    element(block, "h3", l("Choices", "方案记录"));
    decisionHistory(block, doc);
  }
  for (const x of state.detached ?? [])
    element(
      block,
      "p",
      l("Unresolved after deletion", "移除后未判定") +
        " · " +
        x.part +
        " · " +
        [x.rule.id, x.rule.middle, x.rule.other].filter(Boolean).join(" / "),
    );
  if (original.ids.length)
    button(block, l("Download original", "下载原版"), () =>
      download(state.request.project + ".original.json", log.source),
    );
  const history = section(panel);
  element(
    history,
    "h3",
    l("Local revisions", "本地修订") + " · " + log.changes.length + "/128",
  );
  if (log.chapters?.length) {
    const past = element(history, "details");
    element(
      past,
      "summary",
      l("Previous chapters", "历史章节") + " · " + log.chapters.length,
    );
    for (const [i, part] of log.chapters.entries())
      element(
        past,
        "p",
        l("Chapter ", "章节 ") +
          (i + 1) +
          " · " +
          part.changes.length +
          l(
            " edits · previous design SHA-256 ",
            " 次修订 · 上一设计 SHA-256 ",
          ) +
          part.previous,
      );
  }
  if (log.changes.length && (log.chapters?.length ?? 0) < 32) {
    const start = element(history, "details");
    start.open = log.changes.length >= 128;
    element(start, "summary", l("Continue in a new chapter", "在新章节继续"));
    element(
      start,
      "p",
      l(
        "Keep the earlier journal, checks and choices. Undo starts here. Save a copy to keep the earlier undo history separately.",
        "保留此前的记录、检查和选择。撤销从新章节开始。如需单独回退旧版本，请先保存副本。",
      ),
    );
    button(start, l("Start chapter", "开启新章节"), continueHistory);
  }
  for (let i = log.changes.length; i >= 0; i--) {
    const change = log.changes[i - 1];
    const b = button(
      history,
      change
        ? "r" +
            i +
            " · " +
            change.actions.map((a) => a.id + " " + fieldName(a.kind)).join(", ")
        : log.chapters?.length
          ? l("Chapter start", "章节起点")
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
    l("Parent", "父版本") +
      " · " +
      (log.changes.at(-1)?.parent ??
        log.chapters?.at(-1)?.changes.at(-1).digest ??
        "—"),
  );
  element(refs, "p", l("Current", "当前") + " · " + log.head);
}
