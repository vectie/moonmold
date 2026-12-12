import { witnessLines } from "./drawing.mjs";
import { EMPTY } from "./objects.mjs";
import { canvasTools } from "./canvas-tools.mjs";
import { previewPanel } from "./preview-ui.mjs";
import { compare } from "./alternatives.mjs";
import { comparisonPanel, comparisonTable } from "./comparison-ui.mjs";
import { SolidViewer, partPalette } from "../solid-viewer.mjs";
import {
  continueDesign,
  openDesign,
  restore,
  occurrence,
} from "./document.mjs";
import { post, project, placedScene } from "./projection.mjs";
import {
  local as l,
  element,
  button,
  field,
  section,
  download,
  layout,
} from "./controls.mjs";
import { editPanel, historyPanel } from "./editor.mjs";
import { review, candidate, inspect, detailMissing } from "./review.mjs";
import { Search, inspectPanel } from "./inspection.mjs";

export async function openStudio(text = EMPTY, initialTool) {
  const { dialog, get } = layout();
  const app = dialog.firstElementChild,
    panel = get("panel"),
    search = new Search();
  let doc, source, projection, viewer, selection, report, draft;
  let saved,
    mode = "edit",
    busy = false,
    envelopes = true,
    isolated = false,
    redo = [];
  let cancelPreview, comparison, tools, heldLayer;
  let pending = () => false;
  const discard = () =>
    !pending() ||
    confirm(
      l("Discard edits that have not been previewed?", "放弃尚未预览的修改？"),
    );
  const identity = () =>
    doc.log.head +
    "|" +
    (doc.log.observations ?? []).map((o) => o.sha256).join();
  const unsaved = () =>
    tools?.active || draft || pending() || identity() !== saved;
  const close = () => {
    if (busy) {
      cancelPreview?.();
      return;
    }
    if (
      unsaved() &&
      !confirm(
        l(
          "Leave without saving your design changes?",
          "放弃未保存的修改并返回？",
        ),
      )
    )
      return;
    search.reset();
    viewer?.dispose();
    dialog.close();
    dialog.remove();
  };
  const unload = (e) => {
    if (unsaved()) {
      e.preventDefault();
      e.returnValue = true;
    }
  };
  dialog.addEventListener("close", () =>
    window.removeEventListener("beforeunload", unload),
  );
  dialog.oncancel = (e) => {
    e.preventDefault();
    if (busy) {
      cancelPreview?.();
      return;
    }
    if (draft || comparison) {
      if (draft) draft = null;
      else comparison = undefined;
      render();
      return;
    }
    if (!tools?.cancel()) close();
  };
  get("close").onclick = close;
  dialog.showModal();
  const notice = (message, error = false) => {
    const el = get("notice");
    el.hidden = !message;
    el.textContent = message;
    el.setAttribute("role", error ? "alert" : "status");
  };
  function lock(value) {
    busy = value;
    app.setAttribute("aria-busy", String(value));
    for (const node of [
      get("tools"),
      get("actions"),
      get("options"),
      get("modes"),
      get("panel"),
      get("tabs"),
      get("filter"),
      get("tree"),
      get("save").parentElement,
    ])
      node.inert =
        value ||
        Boolean(
          tools?.active &&
            [get("modes"), get("tree"), get("filter")].includes(node),
        );
  }
  async function action(fn) {
    if (busy) return;
    lock(true);
    notice(l("Checking geometry…", "正在核对几何…"));
    try {
      await fn();
      notice("");
    } catch (error) {
      notice(error.name === "AbortError" ? "" : error.message, true);
    } finally {
      lock(false);
    }
  }
  notice(l("Opening editable source…", "正在打开可编辑源…"));
  lock(true);
  try {
    doc = await openDesign(text);
    if (
      doc.state.type === "scene" &&
      (doc.log.changes.length || doc.log.chapters?.length)
    )
      mode = "history";
    source = (await openDesign(doc.log.source)).state;
    projection = await project(doc.state);
    doc = (await review(doc, projection)).doc;
    saved = identity();
    selection = doc.state.ids[0];
    viewer = new SolidViewer(dialog.querySelector("canvas"), {
      onChange: () => tools?.update(),
      onError: (message) => notice(message, true),
    });
  } catch (error) {
    dialog.close();
    dialog.remove();
    throw error;
  }
  lock(false);
  notice("");
  window.addEventListener("beforeunload", unload);
  get("title").textContent =
    doc.log.source === EMPTY
      ? l("Untitled", "未命名设计")
      : doc.state.request.project;
  function treeSize(collapsed) {
    dialog.dataset.collapsed = String(collapsed);
    get("objects").setAttribute("aria-expanded", String(!collapsed));
  }
  treeSize(
    window.matchMedia("(min-width:761px) and (max-width:1080px)").matches,
  );
  get("objects").onclick = () => treeSize(dialog.dataset.collapsed !== "true");
  function expand(value) {
    dialog.dataset.expanded = String(value);
    get("expand").setAttribute("aria-expanded", String(value));
    get("expand").textContent = value
      ? l("Show canvas", "返回画布")
      : l("Expand details", "展开详情");
  }
  const viewport = window.visualViewport;
  function fitKeyboard() {
    const editing =
      viewport &&
      viewport.scale === 1 &&
      viewport.height < window.innerHeight - 100;
    app.style.height = editing ? viewport.height + "px" : "";
    dialog.dataset.keyboard = String(!!editing);
    if (editing) document.activeElement?.scrollIntoView({ block: "nearest" });
  }
  viewport?.addEventListener("resize", fitKeyboard);
  dialog.addEventListener(
    "close",
    () => viewport?.removeEventListener("resize", fitKeyboard),
    { once: true },
  );
  get("expand").onclick = () => expand(dialog.dataset.expanded !== "true");
  const switchMode = (key) => {
    if (busy || (!tools.active && mode === key) || !discard()) return;
    mode = key;
    report = null;
    render();
  };
  const modeling = button(get("modes"), l("Model", "建模"), () =>
    switchMode("edit"),
  );
  const reviewingMode = button(get("modes"), l("Review", "审阅"), () =>
    switchMode("history"),
  );
  function choose(id) {
    if (
      busy ||
      draft ||
      comparison ||
      tools.active ||
      selection === id ||
      !discard()
    )
      return;
    selection = id;
    report = null;
    render();
  }
  tools = canvasTools({
    viewer,
    canvas: dialog.querySelector("canvas"),
    get,
    dialog,
    choose,
    allowed: (active) => !busy && !active && discard(),
    submit: (actions) => preview(actions, null, true),
    measure,
    notice,
    reset: render,
  });
  dialog.addEventListener("keydown", (e) => {
    if (
      busy ||
      draft ||
      comparison ||
      tools.active ||
      /INPUT|SELECT|TEXTAREA/.test(e.target.tagName)
    )
      return;
    if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "z") {
      e.preventDefault();
      get(e.shiftKey ? "redo" : "undo").click();
    }
  });
  dialog.addEventListener("keydown", (e) => {
    if (
      !draft ||
      busy ||
      e.code !== "KeyB" ||
      e.repeat ||
      e.altKey ||
      e.metaKey ||
      e.ctrlKey ||
      /INPUT|TEXTAREA|SELECT/.test(e.target.tagName)
    )
      return;
    heldLayer = get("tools").querySelector('[aria-pressed="true"]');
    get("tools").querySelector('[data-layer="original"]').click();
  });
  function restoreLayer() {
    if (!busy) heldLayer?.click();
    heldLayer = null;
  }
  dialog.addEventListener("keyup", (e) => {
    if (e.code === "KeyB") restoreLayer();
  });
  window.addEventListener("blur", restoreLayer);
  dialog.addEventListener(
    "close",
    () => window.removeEventListener("blur", restoreLayer),
    { once: true },
  );
  for (const b of dialog.querySelectorAll("[data-view]"))
    b.onclick = () => viewer.view(b.dataset.view);
  get("fit").onclick = () => viewer.view("fit");
  get("focus").onclick = () => {
    isolated = !isolated;
    get("focus").setAttribute("aria-pressed", String(isolated));
    get("focus").textContent = isolated
      ? l("Show all", "全部显示")
      : l("Isolate", "单独显示");
    scene(draft?.p || projection);
    viewer.view("fit");
  };
  const filter = field(
    get("filter"),
    l("Find instance", "查找实例"),
    "",
    "search",
  );
  filter.oninput = tree;
  const showEnvelopes = field(
    get("filter"),
    l("Show envelopes", "显示占位体"),
    "",
    "checkbox",
  );
  showEnvelopes.checked = true;
  showEnvelopes.parentElement.hidden = !doc.state.request.envelopes.length;
  showEnvelopes.onchange = () => {
    const activeBeforeToggle = selection;
    const hidden = new Set(doc.state.request.envelopes.map((d) => d.part));
    if (!showEnvelopes.checked && hidden.has(label(selection))) {
      const replacement = doc.state.ids.find((id) => !hidden.has(label(id)));
      if (!replacement || draft || comparison || !discard()) {
        showEnvelopes.checked = true;
        return;
      }
      selection = replacement;
    }
    envelopes = showEnvelopes.checked;
    if (
      !envelopes &&
      (selection !== activeBeforeToggle ||
        (report && hidden.has(label(report.check.other))))
    ) {
      report = null;
      render();
      return;
    }
    visibility();
    tree();
  };
  const tabs = new Map();
  for (const [key, title] of [
    ["edit", l("Edit", "编辑")],
    ["check", l("Inspect", "检查")],
    ["history", l("Changes", "变更")],
  ]) {
    tabs.set(
      key,
      button(get("tabs"), title, () => {
        if (mode === key || !discard()) return;
        mode = key;
        report = null;
        render();
      }),
    );
  }
  const label = (id) => occurrence(doc.state, id).part;
  function visibility() {
    if (isolated) return;
    const envelopeNames = new Set(
      doc.state.request.envelopes.map((d) => d.part),
    );
    viewer.setVisibility(
      doc.state.ids.filter((id) => envelopeNames.has(label(id))),
      envelopes,
    );
  }
  function tree() {
    const list = get("tree");
    const position = [list.scrollTop, list.scrollLeft];
    list.replaceChildren();
    const envelopeNames = new Set(
      doc.state.request.envelopes.map((d) => d.part),
    );
    get("count").textContent =
      l("Instances", "实例") + " · " + doc.state.ids.length;
    doc.state.ids.forEach((id, i) => {
      const name = label(id),
        envelope = envelopeNames.has(name);
      if (
        (envelope && !envelopes) ||
        !(name + " " + id).toLowerCase().includes(filter.value.toLowerCase())
      )
        return;
      const b = button(list, "", () => choose(id));
      b.dataset.instance = id;
      b.title = name + " · " + id;
      b.setAttribute("aria-pressed", String(id === selection));
      b.disabled = !!draft || !!comparison;
      element(b, "i").style.background =
        projection.world.get(id)?.local.color ??
        partPalette[i % partPalette.length];
      element(b, "span", name);
      element(b, "small", (envelope ? l("Env ", "占位 ") : "") + id);
    });
    if (!doc.state.ids.length)
      element(list, "p", l("No objects yet.", "尚无对象。"));
    if (!list.childElementCount)
      element(list, "p", l("No matching instances.", "没有匹配的实例。"));
    list.scrollTop = position[0];
    list.scrollLeft = position[1];
    const unused = get("unused");
    unused.replaceChildren();
    const names = new Set(
      doc.state.request.assembly.instances.map((p) => p.part),
    );
    const missing = doc.state.request.parts.filter((d) => !names.has(d.part));
    if (missing.length)
      element(
        section(unused),
        "p",
        l("Unplaced · ", "未放置 · ") + missing.map((p) => p.part).join(", "),
      );
  }
  let pairCamera;
  function locate(row, control) {
    expand(false);
    const on = control.getAttribute("aria-pressed") !== "true";
    if (draft) get("tools").querySelector('[data-layer="candidate"]').click();
    const p = draft?.p ?? projection;
    scene(p, on ? row : null);
    const measured = on && row.report && !detailMissing(p, row.check);
    tools.bindOverlay(measured ? [witnessLines(row.report.result)] : []);
    if (on) control.setAttribute("aria-pressed", "true");
  }
  function scene(p, pair) {
    for (const btn of panel.querySelectorAll(".d-locate[aria-pressed=true]"))
      btn.setAttribute("aria-pressed", "false");
    const marker = pair?.report ?? report;
    if (p.files)
      for (const [id, item] of p.world) viewer.setColor(id, item.local.color);
    const camera = pairCamera ?? structuredClone(viewer.camera);
    pairCamera = pair ? camera : null;
    const keep = !!viewer.scene;
    const visible = pair
      ? [pair.check.id, pair.check.other]
      : !draft && !comparison && isolated && p.world.has(selection)
        ? report
          ? [report.check.id, report.check.other]
          : [selection]
        : null;
    if (!visible) viewer.setScene(p.scene, selection, draft?.frame);
    else {
      const subset = placedScene(p.world, visible);
      for (const id of visible) {
        viewer.setColor(
          id,
          p.world.get(id).local.color ??
            partPalette[doc.state.ids.indexOf(id) % partPalette.length],
        );
      }
      viewer.setScene(subset, pair?.check.id ?? selection);
    }
    if (keep && !pair) Object.assign(viewer.camera, camera);
    viewer.witnesses =
      marker?.result.a && !detailMissing(p, marker.check)
        ? [
            {
              id: marker.check.id,
              triangle: marker.result.a.triangle,
              color: "#43ebfa",
            },
            {
              id: marker.check.other,
              triangle: marker.result.b.triangle,
              color: "#ff8cca",
            },
          ]
        : [];
    if (!pair) visibility();
    const proxy =
      p.large &&
      (!visible || visible.some((id) => p.world.get(id).local.overview));
    get("scope").textContent = proxy
      ? l("Bounds overview · detail on request", "包围盒概览 · 按需载入原网格")
      : p.files
        ? l("STL surface · mm", "STL 表面 · mm")
        : l("Digital geometry · mm", "数字几何 · mm");
    get("scope").classList.toggle("d-overview", proxy);
    get("size").textContent =
      (viewer.scene?.triangles.length ?? 0).toLocaleString() +
      l(" triangles", " 个三角形");
  }
  function apply(next, p) {
    const change = next.log.changes.at(-1)?.actions[0];
    if (["addBox", "addCylinder", "duplicate"].includes(change?.kind)) {
      selection = change.id;
      filter.value = "";
      isolated = false;
      mode = "edit";
    }
    doc = next;
    projection = p;
    draft = null;
    comparison = undefined;
    report = null;
    redo = [];
    render();
  }
  function preview(actions, input, direct = false) {
    if (!input && !actions.length) {
      notice(l("Change a value to preview it.", "请先修改一个数值。"));
      return;
    }
    action(async () => {
      const controller = new AbortController();
      cancelPreview = () => {
        controller.abort();
        search.reset();
      };
      button(get("notice"), l("Stop calculation", "停止计算"), cancelPreview);
      try {
        const options = {
          signal: controller.signal,
          send: (url, body) => post(url, body, controller.signal),
          run: (p, c) => search.run(p, c),
        };
        const result = input
          ? await compare(doc, projection, input, options)
          : await candidate(doc, projection, actions, options);
        controller.signal.throwIfAborted();
        report = null;
        if (input) comparison = { input, rows: result, view: projection };
        else if (
          direct &&
          (actions[0].kind === "removeObject" ||
            (!result.targets.length &&
              !result.coverage.hints.length &&
              !result.coverage.limited))
        ) {
          apply(result.next, result.p);
          return;
        } else {
          draft = result;
          if (viewer.prepared && !isolated)
            draft.frame = {
              center: viewer.prepared.center,
              span: viewer.prepared.span,
            };
        }
        render();
      } finally {
        cancelPreview = null;
      }
    });
  }
  const compareOptions = (input) => preview([], input);
  function continueHistory() {
    action(async () => {
      const next = await continueDesign(doc);
      const checked = await review(next, projection);
      apply(checked.doc, projection);
    });
  }
  function jump(count) {
    if (!discard()) return;
    action(async () => {
      const next = await restore(doc, count);
      const p = await project(next.state, projection);
      const verified = await review(next, p);
      redo.push(doc);
      doc = verified.doc;
      projection = p;
      report = null;
      render();
    });
  }
  get("undo").onclick = () => jump(doc.log.changes.length - 1);
  get("redo").onclick = () =>
    discard() &&
    action(async () => {
      const next = redo.at(-1),
        p = await project(next.state, projection);
      redo.pop();
      doc = next;
      projection = p;
      report = null;
      render();
    });
  get("save").onclick = () => {
    if (pending() || tools.active) {
      notice(
        l(
          "Preview and apply pending edits before saving.",
          "请先预览并应用修改，再保存设计。",
        ),
      );
      return;
    }
    download(doc.state.request.project + ".design.json", doc.log);
    saved = identity();
    notice(
      l(
        "Design downloaded with source and revision history.",
        "已下载含来源和修订历史的设计。",
      ),
    );
  };
  function measure(check, replaceReverse = false) {
    if (!check) {
      report = null;
      scene(projection);
      return;
    }
    action(async () => {
      const result = await inspect(doc, projection, check, {
        replaceReverse,
        run: (p, c) => search.run(p, c),
      });
      if (result.doc.log.head !== doc.log.head) redo = [];
      if (tools.active === "measure") mode = "check";
      selection = result.row.check?.id ?? check.id;
      report = result.row.report;
      doc = result.doc;
      projection = result.view;
      envelopes = true;
      showEnvelopes.checked = true;
      render();
    });
  }
  function render() {
    notice("");
    const r = doc.log.changes.length;
    const reviewing = !!draft || !!comparison;
    for (const node of [get("modes"), get("tree"), get("filter")])
      node.inert = busy;
    dialog.dataset.review = String(reviewing);
    expand(false);
    dialog.dataset.empty = String(!doc.state.ids.length);
    get("objects").hidden = reviewing || !doc.state.ids.length;
    if (!doc.state.ids.includes(selection)) {
      selection = doc.state.ids[0];
      isolated = false;
    }
    heldLayer = null;
    get("actions").replaceChildren();
    get("picks").replaceChildren();
    get("options").replaceChildren();
    get("options").hidden = true;
    get("tabs").hidden = !selection || reviewing;
    get("focus").disabled = !selection || reviewing;
    get("focus").setAttribute("aria-pressed", String(isolated));
    modeling.disabled = reviewing;
    reviewingMode.disabled = reviewing;
    modeling.setAttribute(
      "aria-pressed",
      String(mode === "edit" && !reviewing),
    );
    reviewingMode.setAttribute(
      "aria-pressed",
      String(mode !== "edit" || reviewing),
    );
    get("filter").hidden = !selection || doc.state.ids.length < 2;
    get("focus").textContent = isolated
      ? l("Show all", "全部显示")
      : l("Isolate", "单独显示");
    get("undo").disabled = !r || reviewing;
    get("redo").disabled = !redo.length || reviewing;
    get("save").disabled = reviewing || !selection;
    get("revision").textContent = "r" + r + " · " + doc.log.head.slice(0, 10);
    get("status").textContent = reviewing
      ? l("Preview only · apply or cancel", "预览中 · 应用或取消")
      : r >= 128
        ? l(
            "Revision limit · start a chapter in Changes",
            "修订已满，请在变更中开启新章节",
          )
        : identity() === saved
          ? l("Local design · digital review only", "本地设计 · 仅数字审查")
          : l(
              "Unsaved local revision · no review inherited",
              "本地修订未保存 · 不继承原评审",
            );
    for (const [key, b] of tabs) {
      b.disabled = !!draft || !!comparison;
      b.setAttribute("aria-pressed", String(mode === key));
    }
    if (mode === "check" && !reviewing && !report) {
      report = doc.reviews?.findLast(
        (row) => row.check.id === selection,
      )?.report;
    }
    tree();
    scene(draft?.p || projection);
    tools.bind({
      state: doc.state,
      view: projection,
      id: selection,
      mode,
      disabled: reviewing,
    });
    if (!reviewing && !selection) {
      panel.replaceChildren();
      const intro = section(panel);
      element(intro, "h2", l("Start a solid", "创建实体"));
      element(
        intro,
        "p",
        l(
          "Choose Box or Cylinder above the workplane.",
          "在工作平面上方选择长方体或圆柱。",
        ),
      );
      if (doc.log.changes.length)
        historyPanel(panel, doc, source, jump, continueHistory);
      pending = () => false;
      return;
    }
    pending = () => false;
    panel.replaceChildren();
    panel.parentElement.scrollTop = 0;
    function dismissOptions() {
      comparison = undefined;
      draft = null;
      render();
    }
    if (comparison) {
      const index =
        draft?.next.log.changes.at(-1).actions.find((a) => a.proposal)?.index ??
        -1;
      comparisonTable(
        get("options"),
        doc,
        comparison,
        preview,
        dismissOptions,
        index,
      );
    }
    if (draft) {
      previewPanel({
        panel,
        get,
        doc,
        draft,
        projection,
        comparison,
        preview,
        locate,
        display: (p, lines) => {
          scene(p);
          tools.bindOverlay(lines);
        },
        apply: () => apply(draft.next, draft.p),
        back: () => {
          draft = null;
          render();
        },
        dismissOptions,
      });
    } else if (comparison) {
      comparisonPanel(panel, doc, comparison, dismissOptions);
      button(get("actions"), l("Keep original", "保留原版"), dismissOptions);
    } else if (mode === "edit")
      pending = editPanel(
        panel,
        doc,
        selection,
        projection,
        preview,
        () =>
          discard() &&
          action(async () => {
            projection = await project(doc.state, projection, undefined, [
              selection,
            ]);
            render();
          }),
        (msg) => notice(msg, true),
        compareOptions,
      );
    else if (mode === "history")
      historyPanel(panel, doc, source, jump, continueHistory, locate);
    else {
      inspectPanel(
        panel,
        doc,
        selection,
        report,
        measure,
        projection,
        compareOptions,
      );
    }
  }
  try {
    render();
    if (initialTool) tools.begin(initialTool);
  } catch (error) {
    close();
    throw error;
  }
}
