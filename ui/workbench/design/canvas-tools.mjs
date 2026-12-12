import {
  axes,
  body,
  dimensions,
  edits,
  faceGap,
  hits,
  resize,
  snap,
} from "./direct.mjs";
import { overlay, frameFor, xyz, boundsShape } from "./drawing.mjs";
import {
  local as l,
  element,
  section,
  field,
  button,
  select,
  number,
} from "./controls.mjs";
import { related } from "./objects.mjs";
import { directional } from "./datums.mjs";

const labels = () => ({
  box: l("Box", "长方体"),
  cylinder: l("Cylinder", "圆柱"),
  move: l("Move", "移动"),
  resize: l("Resize", "尺寸"),
  duplicate: l("Duplicate", "复制"),
  remove: l("Delete", "删除"),
  measure: l("Measure", "测量"),
  width: l("Width", "宽度"),
  depth: l("Depth", "深度"),
  height: l("Height", "高度"),
  diameter: l("Diameter", "直径"),
});
export function canvasTools({
  viewer,
  canvas,
  get,
  dialog,
  choose,
  allowed,
  submit,
  measure,
  notice,
  reset,
}) {
  const layer = get("overlay"),
    panel = get("panel"),
    rail = get("tools"),
    dock = get("actions");
  const label = labels();
  const paint = overlay(layer, viewer, canvas, startHandle);
  let state, view, id, tool, b, mode, ghost, disabled;
  let fixedFace,
    inputs = {},
    step = 1,
    gesture,
    anchor,
    space = false,
    first,
    face,
    stage,
    hint,
    done,
    proxy;
  const pos = (e) => {
    const r = canvas.getBoundingClientRect();
    return [e.clientX - r.left, e.clientY - r.top];
  };
  const frame = () => frameFor(viewer, canvas);
  const update = () => {
    if (!state) return;
    let shown = b;
    if (b?.kind === "move" && tool && proxy) {
      const delta = xyz(b.origin).map((x, i) => x - xyz(proxy.base)[i]);
      shown = {
        ...proxy.bounds,
        origin: Object.fromEntries(
          axes.map((k, i) => [k, proxy.bounds.origin[k] + delta[i]]),
        ),
      };
    }
    paint({
      tool,
      b: shown,
      active: !!tool,
      ghost,
      face,
      handles:
        !disabled && mode === "edit" && tool !== "measure" && tool !== "remove",
    });
  };
  function clear() {
    fixedFace = null;
    gesture = null;
    anchor = null;
    first = null;
    face = null;
    proxy = null;
    inputs = {};
    layer.dataset.drawing = "false";
    tool = null;
    stage = null;
  }
  function cancel() {
    if (!tool) return false;
    clear();
    reset();
    return true;
  }
  function bind(context) {
    clear();
    ({ state, view, id, mode, ghost = [], disabled = false } = context);
    b = !disabled && id && mode === "edit" ? body(state, id) : null;
    rail.replaceChildren();
    if (!disabled) {
      const native = state.type === "scene";
      const names = [
        ...(native ? ["box", "cylinder"] : []),
        ...(id
          ? [
              "move",
              ...(dimensions(b?.kind).length ? ["resize"] : []),
              ...(native ? ["duplicate", "remove"] : []),
            ]
          : []),
        ...(state.ids.length > 1 ? ["measure"] : []),
      ];
      for (const name of names) {
        const el = button(rail, label[name], () => begin(name));
        el.dataset.tool = name;
      }
    }
    rail.hidden = !rail.childElementCount;
    update();
  }
  function announce(message) {
    hint.textContent = message;
  }
  function focus(key) {
    const input = inputs[key];
    if (input) {
      input.focus();
      input.select();
    }
  }
  function write() {
    for (const [k, el] of Object.entries(inputs))
      el.value = axes.includes(k) ? b.origin[k] : b[k];
    update();
  }
  function begin(name) {
    if (disabled || !allowed(!!tool)) return false;
    clear();
    notice("");
    tool = name;
    canvas.focus({ preventScroll: true });
    for (const el of rail.children) {
      el.setAttribute("aria-pressed", String(el.dataset.tool === name));
      el.disabled = true;
    }
    layer.dataset.drawing = "true";
    get("status").textContent = l(
      "Draft · finish or cancel",
      "草稿 · 完成或取消",
    );
    for (const key of ["save", "undo", "redo"]) get(key).disabled = true;
    get("modes").inert = true;
    get("tree").inert = true;
    get("filter").inert = true;
    dock.replaceChildren();
    panel.replaceChildren();
    get("tabs").hidden = true;
    panel.parentElement.scrollTop = 0;
    const group = section(panel);
    element(
      group,
      "h2",
      label[name] + (name === "box" || name === "cylinder" ? "" : " · " + id),
    );
    hint = element(group, "p");
    hint.setAttribute("role", "status");
    button(dock, l("Cancel", "取消"), cancel);
    if (name === "measure") {
      b = null;
      announce(
        l(
          "Pick opposing faces on two boxes, or two objects for surface distance.",
          "点选两个长方体的相对面，或选择两个对象测量表面距离。",
        ),
      );
      update();
      return true;
    }
    if (name === "remove") {
      b = body(state, id);
      const list = related(state, id);
      announce(
        l(
          "The object will be removed. Undo restores it.",
          "将移除此对象，可撤销恢复。",
        ),
      );
      for (const c of list)
        element(
          group,
          "p",
          l("Will become unresolved", "将变为未判定") +
            " · " +
            [c.id, c.middle, c.other].filter(Boolean).join(" / "),
        );
      button(
        dock,
        l("Delete object", "确认删除"),
        () => submit([{ kind: "removeObject", id }]),
        true,
      );
      update();
      return true;
    }
    const creating = name === "box" || name === "cylinder";
    if (creating) {
      stage = "base";
      b = {
        kind: name,
        origin: { x: 0, y: 0, z: 0 },
        ...(name === "box"
          ? { width: 100, depth: 60, height: 5 }
          : { diameter: 40, height: 30 }),
      };
      announce(
        name === "box"
          ? l(
              "Drag a base or tap two corners. You can also enter sizes.",
              "拖出底面或点两个角，也可直接输入尺寸。",
            )
          : l(
              "Drag from the centre to the rim, or enter a diameter.",
              "从圆心拖至圆周，或直接输入直径。",
            ),
      );
    } else {
      b = body(state, id);
      if (b.kind === "move")
        proxy = {
          bounds: boundsShape(view.world.get(id)),
          base: { ...b.origin },
        };
      if (name === "duplicate")
        b.origin.x += Math.ceil(b.width ?? b.diameter ?? frame().span / 2) + 5;
      announce(
        name === "resize"
          ? l(
              "Drag a dimension or enter its value. Opposite box face stays fixed.",
              "拖动尺寸或输入数值。长方体对面保持固定。",
            )
          : l(
              "Drag an axis or enter a position in mm.",
              "拖动轴向手柄或输入位置，单位 mm。",
            ),
      );
    }
    const form = element(group, "form");
    function entry(group, k) {
      const input = field(
        group,
        axes.includes(k) ? k.toUpperCase() : label[k],
        0,
      );
      if (!axes.includes(k)) input.min = "0.000000001";
      inputs[k] = input;
      input.oninput = () => {
        if (input.validity.valid) {
          if (axes.includes(k)) {
            b.origin[k] = input.valueAsNumber;
            if (fixedFace?.axis === k) fixedFace = null;
          } else {
            b[k] = input.valueAsNumber;
            if (fixedFace?.name === k) {
              const axis = fixedFace.axis;
              b.origin[axis] = Number((fixedFace.position - b[k]).toFixed(9));
              inputs[axis].value = b.origin[axis];
            }
          }
          update();
        }
      };
    }
    if (creating || name === "resize") {
      element(form, "h3", l("Dimensions · mm", "尺寸 · mm"));
      const size = element(form, "div", undefined, "wb-axis-row");
      for (const k of dimensions(b.kind)) entry(size, k);
    }
    element(
      form,
      "h3",
      name === "move" || name === "duplicate"
        ? l("Position · mm", "位置 · mm")
        : b.kind === "box"
          ? l("Lower corner · mm", "底角 · mm")
          : l("Base centre · mm", "底面中心 · mm"),
    );
    const position = element(form, "div", undefined, "wb-axis-row");
    for (const k of axes) entry(position, k);
    const grid = select(
      form,
      l("Snap · mm", "吸附步长 · mm"),
      [1, 5, 10, 0.1, 0.01, 0.001].map((n) => [String(n), String(n)]),
    );
    grid.value = String(step);
    grid.onchange = () => (step = Number(grid.value));
    done = button(
      dock,
      l("Finish", "完成"),
      () => {
        if (!form.reportValidity()) return;
        const changes = edits(state, id, name, b);
        if (!changes.length) {
          cancel();
          return;
        }
        submit(changes);
      },
      true,
    );
    form.onsubmit = (e) => {
      e.preventDefault();
      done.click();
    };
    form.onkeydown = (e) => {
      if (e.key === "Enter" && e.target.tagName === "INPUT") {
        e.preventDefault();
        done.click();
      }
    };
    write();
    return true;
  }
  function startHandle(e, spec) {
    if (dialog.querySelector('[aria-busy="true"]')) return;
    if (!tool && !begin("resize")) return;
    const axis = axes[spec.k];
    fixedFace =
      spec.sign < 0
        ? { axis, name: spec.name, position: b.origin[axis] + b[spec.name] }
        : null;
    if (fixedFace)
      announce(
        l("Fixed face +", "固定面 +") +
          axis.toUpperCase() +
          " · " +
          number(fixedFace.position) +
          " mm",
      );
    if (!e) {
      focus(spec.name);
      return;
    }
    e.preventDefault();
    const f = frame();
    gesture = {
      type: "handle",
      touch: e.pointerType === "touch" ? e : null,
      spec,
      base: structuredClone(b),
      start: pos(e),
      f,
      pointer: e.pointerId,
    };
    stage = null;
    canvas.setPointerCapture(e.pointerId);
  }
  function selectHits(e) {
    const picks = hits(
      view.world,
      viewer.meshes.filter((m) => !viewer.hidden.has(m.id)).map((m) => m.id),
      frame(),
      pos(e),
    );
    if (!picks.length) return;
    const pick = picks[0];
    if (tool === "measure") {
      if (!first) {
        dock.replaceChildren();
        button(dock, l("Cancel", "取消"), cancel);
        first = pick;
        face = first.face.map((n) => view.world.get(first.id).vertices[n]);
        announce(
          first.id +
            l(" selected. Pick a second object.", " 已选，请点另一个对象。"),
        );
        update();
        return;
      }
      if (first.id === pick.id) {
        announce(l("Pick a different object.", "请选择不同对象。"));
        return;
      }
      let gap = faceGap(state, view.world, first, pick);
      if (gap) {
        // Never replace a named datum or change the footprint of a saved goal.
        const name = gap.name;
        for (let i = 2; ; i++) {
          const saved = state.checks.find(
            (c) =>
              c.kind === "axisGap" &&
              c.id === gap.id &&
              c.other === gap.other &&
              c.name === gap.name,
          );
          if (!saved) break;
          if (
            saved.basis === gap.basis &&
            saved.axis === gap.axis &&
            saved.footprint.every((n, k) => n === gap.footprint[k])
          ) {
            gap = saved;
            break;
          }
          gap.name = name + " (" + i + ")";
        }
      }
      const check = gap ?? {
        kind: "measure",
        id: first.id,
        other: pick.id,
        purpose: "observe",
        minimum: 0,
      };
      dock.replaceChildren();
      button(dock, l("Cancel", "取消"), cancel);
      if (gap) {
        const r = directional(state, view, gap);
        announce(
          gap.name +
            " · " +
            number(r.distance_mm) +
            l(
              " mm over common footprint. Minimum ",
              " mm，共同覆盖区域。下限 ",
            ) +
            gap.minimum +
            " mm",
        );
      } else
        announce(
          first.id +
            " / " +
            pick.id +
            l(
              " · Use whole-surface distance. Opposing box faces unavailable.",
              " · 未选到可验证的相对面，将测量整个表面。",
            ),
        );
      button(
        dock,
        l("Measure & remember", "测量并记录"),
        () => measure(check),
        true,
      );
      first = null;
      face = null;
      update();
    } else if (!tool) {
      choose(pick.id);
      if (picks.length > 1) {
        const list = get("picks");
        list.replaceChildren();
        const sel = select(
          list,
          l("Under pointer", "指针下的对象"),
          picks.map((p) => [p.id, p.id + " · " + view.world.get(p.id).part]),
        );
        sel.onchange = () => choose(sel.value);
      }
    }
  }
  function pointer(e) {
    if (
      disabled ||
      space ||
      e.button !== 0 ||
      e.shiftKey ||
      dialog.querySelector('[aria-busy="true"]')
    )
      return;
    if (gesture) {
      // A second finger hands the whole gesture back to the camera.
      if (e.pointerType === "touch" && gesture.touch) {
        if (gesture.type !== "tap") {
          b = gesture.base;
          anchor = gesture.oldAnchor;
          viewer.trackPointer(gesture.touch);
          write();
        }
        gesture = null;
      }
      return;
    }
    if (e.pointerType === "touch" && !e.isPrimary) return;
    let type = stage ?? "tap";
    if (type === "tap" && tool && tool !== "measure") return;
    const f = frame(),
      start = pos(e);
    const g = {
      type,
      start,
      oldAnchor: anchor,
      touch: e.pointerType === "touch" ? e : null,
      pointer: e.pointerId,
      f,
      base: b && structuredClone(b),
    };
    if (type === "base") {
      const point = f.plane(start, b.origin.z);
      if (!point) {
        announce(
          l("Use Top view or enter dimensions.", "请切换到俯视或输入尺寸。"),
        );
        return;
      }
      g.second = !!anchor;
      anchor ??= point.map((n) => snap(n, step));
    }
    if (type === "height")
      g.spec = {
        k: 2,
        sign: 1,
        name: "height",
        point: xyz(b.origin).map((n, i) => (i === 2 ? n + b.height : n)),
      };
    gesture = g;
    if (type !== "tap") {
      canvas.setPointerCapture(e.pointerId);
      e.preventDefault();
      e.stopImmediatePropagation();
    }
  }
  function drag(e) {
    const g = gesture;
    if (!g || g.pointer !== e.pointerId) return;
    const now = pos(e);
    if (Math.hypot(now[0] - g.start[0], now[1] - g.start[1]) > 4)
      g.moved = true;
    if (g.type === "tap" || (!g.moved && !g.second)) return;
    if (g.type === "base") {
      const p = g.f.plane(now, b.origin.z);
      if (!p) return;
      const [x, y] = anchor;
      if (b.kind === "cylinder") {
        b.origin.x = x;
        b.origin.y = y;
        b.diameter = Math.max(
          step,
          snap(Math.hypot(p[0] - x, p[1] - y) * 2, step),
        );
      } else {
        b.origin.x = Math.min(x, snap(p[0], step));
        b.origin.y = Math.min(y, snap(p[1], step));
        b.width = Math.max(step, snap(Math.abs(p[0] - x), step));
        b.depth = Math.max(step, snap(Math.abs(p[1] - y), step));
      }
    } else {
      const { point, k, sign, name } = g.spec;
      const a = g.f.along(g.start, point, k),
        z = g.f.along(now, point, k);
      if (!Number.isFinite(a) || !Number.isFinite(z)) {
        announce(
          l(
            "Axis is edge-on. Enter the value.",
            "当前轴向难以拖动，请输入数值。",
          ),
        );
        return;
      }
      if (axes.includes(name))
        b.origin[name] = snap(g.base.origin[name] + z - a, step);
      else b = resize(g.base, k, sign, z - a, step);
    }
    write();
  }
  function release(e) {
    const g = gesture;
    if (!g || e.pointerId !== g.pointer) return;
    drag(e);
    gesture = null;
    if (g.type === "tap") {
      if (!g.moved) selectHits(e);
      return;
    }
    if (g.type === "base") {
      if (!g.moved && !g.second) {
        announce(l("Pick the opposite corner or rim.", "请点对角或圆周。"));
        return;
      }
      anchor = null;
      stage = "height";
      announce(
        l(
          "Drag upward for height or type it. Finish to validate.",
          "向上拖动或输入高度，完成后核验。",
        ),
      );
      focus("height");
    } else {
      stage = null;
      if (!g.moved) focus(g.spec.name);
    }
  }
  canvas.addEventListener("pointerdown", pointer, true);
  canvas.addEventListener("pointermove", drag, true);
  canvas.addEventListener("pointerup", release, true);
  canvas.addEventListener(
    "pointercancel",
    () => {
      if (gesture?.base) {
        b = gesture.base;
        write();
      }
      gesture = null;
      anchor = null;
    },
    true,
  );
  dialog.addEventListener("keydown", (e) => {
    if (e.code === "Space" && e.target === canvas) {
      space = true;
      e.preventDefault();
    }
    if (
      e.key === "Escape" &&
      tool &&
      !dialog.querySelector('[aria-busy="true"]')
    ) {
      e.preventDefault();
      if (gesture) {
        b = gesture.base;
        gesture = null;
        anchor = null;
        if (b) write();
      } else cancel();
    }
  });
  canvas.addEventListener("blur", () => (space = false));
  dialog.addEventListener("keyup", (e) => {
    if (e.code === "Space") space = false;
  });
  return {
    bind,
    begin,
    update,
    cancel,
    bindOverlay(lines) {
      ghost = lines;
      update();
    },
    get active() {
      return tool;
    },
  };
}
