import { SolidViewer, partPalette } from "../solid-viewer.mjs";
import {
  openDesign,
  restore,
  occurrence,
  parameters,
  definitions,
} from "./document.mjs";
import { project, placedScene } from "./projection.mjs";
import {
  local as l,
  fieldName,
  element,
  button,
  field,
  section,
  row,
  download,
  layout,
} from "./controls.mjs";
import { changes, editPanel, historyPanel } from "./editor.mjs";
import { review, candidate, inspect } from "./review.mjs";
import { reviewList } from "./review-ui.mjs";
import { Search, inspectPanel } from "./inspection.mjs";

export async function openStudio(text) {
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
  let cancelPreview;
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
  const unsaved = () => draft || pending() || identity() !== saved;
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
    close();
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
      get("panel"),
      get("tabs"),
      get("filter"),
      get("tree"),
      get("save").parentElement,
    ])
      node.inert = value;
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
    source = (await restore(doc)).state;
    projection = await project(doc.state);
    doc = (await review(doc, projection)).doc;
    saved = identity();
    selection = doc.state.ids[0];
    viewer = new SolidViewer(dialog.querySelector("canvas"), {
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
  get("title").textContent = doc.state.request.project;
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
      if (!replacement || draft || !discard()) {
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
      const b = button(list, "", () => {
        if (selection === id || !discard()) return;
        selection = id;
        report = null;
        render();
      });
      b.dataset.instance = id;
      b.title = name + " · " + id;
      b.setAttribute("aria-pressed", String(id === selection));
      b.disabled = !!draft;
      element(b, "i").style.background = partPalette[i % partPalette.length];
      element(b, "span", name);
      element(b, "small", (envelope ? l("Env ", "占位 ") : "") + id);
    });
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
  function scene(p) {
    const camera = structuredClone(viewer.camera);
    const keep = !!viewer.scene;
    const visible = isolated
      ? report
        ? [report.check.id, report.check.other]
        : [selection]
      : null;
    if (!visible) viewer.setScene(p.scene, selection);
    else {
      const subset = placedScene(p.world, visible);
      for (const id of visible) {
        viewer.setColor(
          id,
          partPalette[doc.state.ids.indexOf(id) % partPalette.length],
        );
      }
      viewer.setScene(subset, selection);
    }
    if (keep) Object.assign(viewer.camera, camera);
    viewer.witnesses = report?.result.a
      ? [
          {
            id: report.check.id,
            triangle: report.result.a.triangle,
            color: "#43ebfa",
          },
          {
            id: report.check.other,
            triangle: report.result.b.triangle,
            color: "#ff8cca",
          },
        ]
      : [];
    visibility();
    const proxy =
      p.large &&
      (!visible || visible.some((id) => p.world.get(id).local.overview));
    get("scope").textContent = proxy
      ? l("Bounds overview · detail on request", "包围盒概览 · 按需载入原网格")
      : l("Digital geometry · mm", "数字几何 · mm");
    get("scope").classList.toggle("d-overview", proxy);
    get("size").textContent =
      viewer.scene.triangles.length.toLocaleString() +
      l(" triangles", " 个三角形");
  }
  function apply(next, p) {
    doc = next;
    projection = p;
    draft = null;
    report = null;
    redo = [];
    render();
  }
  function preview(actions) {
    if (!actions.length) {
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
        const result = await candidate(doc, projection, actions, {
          signal: controller.signal,
          run: (p, c) => search.run(p, c),
        });
        controller.signal.throwIfAborted();
        draft = result;
        render();
      } finally {
        cancelPreview = null;
      }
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
    if (pending()) {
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
      selection = check.id;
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
    get("undo").disabled = !r || !!draft;
    get("redo").disabled = !redo.length || !!draft;
    get("save").disabled = !!draft;
    get("revision").textContent = "r" + r + " · " + doc.log.head.slice(0, 10);
    get("status").textContent = draft
      ? l("Preview only · apply or cancel", "预览中 · 应用或取消")
      : identity() === saved
        ? l("Local design · digital review only", "本地设计 · 仅数字审查")
        : l(
            "Unsaved local revision · no review inherited",
            "本地修订未保存 · 不继承原评审",
          );
    for (const [key, b] of tabs) {
      b.disabled = !!draft;
      b.setAttribute("aria-pressed", String(mode === key));
    }
    tree();
    scene(draft?.p || projection);
    pending = () => false;
    panel.replaceChildren();
    if (draft) {
      const block = section(panel);
      element(block, "h2", l("Preview changes", "预览修改"));
      const instance = occurrence(doc.state, selection);
      const definition = definitions(doc.state).get(instance.part);
      for (const a of draft.next.log.changes.at(-1).actions) {
        if (a.kind === "role" || a.kind === "datum") {
          element(
            block,
            "p",
            a.id +
              " · " +
              (a.kind === "role"
                ? fieldName(a.value)
                : a.name +
                  " · " +
                  a.axis.toUpperCase() +
                  " = " +
                  a.level +
                  " mm · " +
                  a.extent.join(", ")),
          );
          continue;
        }
        const p =
          a.kind === "parameter"
            ? parameters(doc.state, definition)[a.field]
            : null;
        const label =
          p?.label ??
          (a.kind === "move" ? a.field.toUpperCase() + " (mm)" : a.field);
        const from =
          p?.value ??
          (a.kind === "move"
            ? instance.frame.origin[a.field]
            : definition[a.field]);
        element(
          block,
          "p",
          instance.part +
            " · " +
            a.id +
            " · " +
            fieldName(label) +
            " · " +
            from +
            " → " +
            a.value,
        );
      }
      reviewList(block, draft.next, doc, draft.targets);
      changes(block, doc.state, draft.next.state);
      element(
        block,
        "p",
        draft.p.requested.length
          ? l("Rebuilt · ", "重新计算 · ") + draft.p.requested.join(", ")
          : l("Local meshes reused", "沿用局部网格"),
      );
      const buttons = row(block);
      button(
        buttons,
        l("Apply revision", "应用修订"),
        () => apply(draft.next, draft.p),
        true,
      );
      button(buttons, l("Cancel", "取消"), () => {
        draft = null;
        render();
      });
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
      );
    else if (mode === "history") historyPanel(panel, doc, source, jump);
    else {
      const last = doc.reviews?.findLast((row) => row.check.id === selection);
      report ??= last?.report;
      if (report) scene(projection);
      inspectPanel(panel, doc, selection, report, measure);
    }
  }
  try {
    render();
  } catch (error) {
    close();
    throw error;
  }
}
