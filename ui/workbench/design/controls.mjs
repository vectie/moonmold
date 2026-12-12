export const local = (en, zh) =>
  navigator.language.startsWith("zh") ? zh : en;
const terms = {
  addBox: "创建长方体",
  addCylinder: "创建圆柱",
  duplicate: "复制",
  removeObject: "删除对象",
  Box: "长方体",
  Base: "基体",
  Cut: "切除",
  Join: "并集",
  Local: "局部",
  Lower: "下轮廓",
  Upper: "上轮廓",

  Cylinder: "圆柱体",
  Rounded: "圆角体",
  Width: "宽度",
  Depth: "深度",
  Height: "高度",
  Radius: "半径",
  Facets: "分段数",
  Start: "起点",
  End: "终点",
  Diameter: "直径",
  Points: "点",
  vertices: "顶点",
  cutout: "开孔",
  "Base diameter": "底部直径",
  "Top diameter": "顶部直径",
  quantity: "数量",
  density_kg_per_mm3: "密度 kg/mm³",
  move: "平移",
  inventory: "清单",
  measure: "测量",
  parameter: "参数",
  reorder: "排序",
  observe: "观察距离",
  model: "完整模型",
  outline: "轮廓示意",
  envelope: "占位体",
  section: "剖面",
  unspecified: "未指定",
  feature: "命名尺寸",
  variant: "单件变体",
  range: "允许区间",
  balance: "居中关系",
  removeBalance: "移除居中关系",
  trialChoice: "试验方案选择",
  choice: "方案选择",
  decision: "方案选择",
  role: "几何用途",
  datum: "基准面",
  axisGap: "定向间距",
  retire: "移除目标",
  unknown: "未判定",
  coincident: "重合",
  touching: "接触",
  "a-contains-b": "A 包含 B",
  "b-contains-a": "B 包含 A",
  "surfaces apart": "表面分离",
  "contact or crossing unresolved": "接触或相交未判定",
  overlap: "重叠",
  clearance: "最小间距",
  contact: "预期接触",
};
const english = {
  addBox: "Create box",
  addCylinder: "Create cylinder",
  duplicate: "Duplicate",
  removeObject: "Delete object",
};
export function fieldName(name) {
  if (!navigator.language.startsWith("zh"))
    return Object.hasOwn(english, name) ? english[name] : name;
  if (Object.hasOwn(terms, name)) return terms[name];
  return name.replace(/Base diameter|Top diameter|[A-Za-z_0-9]+/g, (word) =>
    Object.hasOwn(terms, word) ? terms[word] : word,
  );
}
export function element(parent, tag, text, cls) {
  const el = document.createElement(tag);
  if (text !== undefined) el.textContent = text;
  if (cls) el.className = cls;
  parent.append(el);
  return el;
}
export function button(parent, label, click, primary = false) {
  const el = element(parent, "button", label, primary ? "primary" : "");
  el.type = "button";
  el.onclick = click;
  return el;
}
export function field(parent, label, value, type = "number") {
  const input = element(element(parent, "label", label), "input");
  input.type = type;
  if (type === "number") {
    input.required = true;
    input.step = "any";
  }
  input.value = value;
  return input;
}
export function select(parent, label, options) {
  const el = element(element(parent, "label", label), "select");
  el.setAttribute("aria-label", label);
  for (const [value, text] of options) el.add(new Option(text, value));
  return el;
}
export const section = (parent) =>
  element(parent, "div", undefined, "d-section");
export const row = (parent) => element(parent, "div", undefined, "d-row");
export const number = (n) => Number(n.toPrecision(8)).toString();
export function download(name, data) {
  const url = URL.createObjectURL(
    new Blob(
      [
        typeof data === "string" || data instanceof Uint8Array
          ? data
          : JSON.stringify(data, null, 2),
      ],
      {
        type:
          data instanceof Uint8Array
            ? "application/octet-stream"
            : "application/json",
      },
    ),
  );
  const a = document.createElement("a");
  a.download = name;
  a.href = url;
  a.click();
  setTimeout(() => URL.revokeObjectURL(url), 10000);
}

export function layout() {
  const l = local;
  const dialog = element(document.body, "dialog", undefined, "design");
  dialog.setAttribute("aria-label", l("Editable design", "可编辑设计"));
  // Translated UI strings only. Imported names are assigned via textContent.
  dialog.innerHTML = `<div class="wb-app">
 <header class="wb-topbar">
   <button data-close>${l("Back", "返回")}</button><strong class="d-identity">MoonMold</strong>
   <span class="wb-title" data-title></span><nav data-modes aria-label="${l("Workspace", "工作区")}"></nav>
   <div class="wb-command"><button data-undo>${l("Undo", "撤销")}</button><button data-redo>${l("Redo", "重做")}</button>
   <button data-save class="primary">${l("Save design", "保存设计")}</button></div>
 </header>
 <div class="wb-main">
  <aside class="wb-sources"><div class="wb-pane-head" data-count></div><div data-filter style="padding:10px 12px 0"></div><div class="d-tree" data-tree></div><div data-unused></div></aside>
  <section class="wb-stage">
   <div data-tools></div>
   <div class="wb-view-toolbar"><button data-objects>${l("Objects", "对象")}</button><button data-view="iso">${l("Isometric", "等轴")}</button><button data-view="front">${l("Front", "前视")}</button><button data-view="top">${l("Top", "俯视")}</button><button data-view="right">${l("Side", "侧视")}</button><span class="spacer"></span><button data-focus aria-pressed="false">${l("Isolate", "单独显示")}</button><button data-fit>${l("Fit", "适应")}</button></div>
   <div class="wb-viewport"><canvas tabindex="0" aria-label="${l("Drag to orbit, scroll to zoom", "拖动旋转，滚动缩放")}"></canvas><div data-overlay></div><div data-picks></div></div>
   <div class="d-foot"><span data-scope></span><span data-size></span></div>
   <div class="d-notice" role="status" data-notice hidden></div>
   <div data-options hidden></div>
  </section>
  <aside class="wb-inspector"><button data-expand aria-expanded="false">${l("Expand details", "展开详情")}</button><div class="d-modes" data-tabs></div><div data-panel></div></aside>
 </div>
 <div data-actions></div>
 <footer class="wb-statusbar"><span data-status></span><small class="d-revision" data-revision></small></footer>
 </div>`;
  const get = (k) => dialog.querySelector("[data-" + k + "]");
  return { dialog, get };
}
