///|
fn mate_options() -> Array[(String, String)] {
  [
    ("ground", l("Ground", "固定到世界")),
    ("fixed", l("Rigid", "刚性连接")),
    ("coincident", l("Coincident", "面重合")),
    ("concentric", l("Concentric", "同心")),
    ("parallel", l("Parallel", "平行")),
    ("perpendicular", l("Perpendicular", "垂直")),
    ("distance", l("Distance", "面间距")),
    ("angle", l("Angle", "夹角")),
    ("revolute", l("Revolute", "转动副")),
    ("slider", l("Slider", "移动副")),
  ]
}

///|
fn Joint::code(j : Joint) -> String {
  match j {
    Fixed => "fixed"
    Coincident => "coincident"
    Concentric => "concentric"
    Parallel => "parallel"
    Perpendicular => "perpendicular"
    Distance(_) => "distance"
    Angle(_) => "angle"
    Revolute(_, _, _) => "revolute"
    Slider(_, _, _) => "slider"
  }
}

///|
fn mate_summary(a : MateEdit) -> String {
  match a.placement {
    Release => l("Release · 6 local DOF", "解除 · 6 个局部自由度")
    Ground => l("Ground · 0 DOF", "固定 · 0 个自由度")
    Attach(m) => {
      let key = m.joint.code()
      let options = mate_options()
      let label = options[options.search_by(row => row.0 == key).unwrap()].1
      let position = match m.joint {
        Revolute(_, _, x) | Angle(x) => " · " + x.to_string() + "°"
        Slider(_, _, x) | Distance(x) => " · " + x.to_string() + " mm"
        _ => ""
      }
      label +
      position +
      (if m.joint.travel() is Some(_) {
        l(" · 1 relative DOF", " · 1 个相对自由度")
      } else {
        l(" · 0 relative DOF", " · 0 个相对自由度")
      })
    }
  }
}

///|
fn dimension_name(key : String) -> String {
  match key {
    "width" => l("Width", "宽度")
    "height" => l("Height", "高度")
    "depth" => l("Depth", "深度")
    "diameter" => l("Diameter", "直径")
    _ => key
  }
}

///|
fn describe_mate(block : V, raw : V, state : V) -> Unit {
  let a : MateEdit = @json.from_json(parsed(raw)) catch { _ => return }
  let parts = components(state) catch { _ => return }
  fn label(id : String) -> String {
    for c in parts {
      if c.id == id {
        return c.name + " · " + id
      }
    }
    id
  }
  el(block, "strong", label(a.id), "") |> ignore
  el(block, "p", mate_summary(a), "ft-evidence") |> ignore
  if a.placement is Attach(m) {
    fn datum(id : String, key : String) -> String {
      if key.has_prefix("topo:") {
        return anchor_label(key)
      }
      for c in parts {
        if c.id == id {
          let points = c.anchors() catch { _ => return key }
          for d in points {
            if d.key == key {
              return d.label
            }
          }
        }
      }
      key
    }
    el(
      block,
      "p",
      label(m.parent) +
      " · " +
      datum(m.parent, m.source) +
      " → " +
      datum(a.id, m.target),
      "",
    )
    |> ignore
    let offsets = []
    if m.offset.x != 0 {
      offsets.push("U " + m.offset.x.to_string() + " mm")
    }
    if m.offset.y != 0 {
      offsets.push("V " + m.offset.y.to_string() + " mm")
    }
    if m.offset.z != 0 {
      offsets.push(l("Axial ", "轴向 ") + m.offset.z.to_string() + " mm")
    }
    if m.clocking != 0 {
      offsets.push(l("Twist ", "扭转 ") + m.clocking.to_string() + "°")
    }
    if !offsets.is_empty() {
      el(block, "p", offsets.join(" · "), "") |> ignore
    }
    if m.joint.travel() is Some((lo, hi, _)) {
      el(
        block,
        "p",
        l("Limits ", "限位 ") +
        lo.to_string() +
        " – " +
        hi.to_string() +
        (if m.joint is Slider(_, _, _) { " mm" } else { "°" }),
        "",
      )
      |> ignore
    }
    if m.size is Follow(src, dst, k, b) {
      el(
        block,
        "p",
        dimension_name(dst) +
        " ← " +
        dimension_name(src) +
        " × " +
        k.to_string() +
        (if b < 0 { " − " } else { " + " }) +
        b.abs().to_string() +
        " mm",
        "ft-evidence",
      )
      |> ignore
    }
  }
}

///|
fn mount_mate(
  rail : V,
  state : V,
  selection : V,
  allowed : V,
  submit : V,
) -> Unit {
  let id = string(selection)
  let b = button(rail, l("Mates", "配合"), fn() {
    if !truthy(invoke(allowed, [])) {
      return
    }
    try {
      let parts = components(state)
      let mates = placements_of(state)
      guard parts.search_by(c => c.id == id) is Some(i) else { return }
      mate_editor(parts, mates, parts[i], fn(edit) {
        if truthy(invoke(allowed, [])) {
          invoke(submit, [native(Json(edit))]) |> ignore
        }
      })
    } catch {
      e => @host.throw_value(create("Error", [v(message(e))])) |> ignore
    }
  })
  call_void(b, "setAttribute", [v("data-mate"), v("")])
  call_void(rail, "insertBefore", [
    b,
    call(rail, "querySelector", [v("[data-force], [data-tool=duplicate]")]),
  ])
}

///|
fn Component::stock_fields(c : Component) -> Array[(String, String)] {
  guard c.tree is Some(t) else { return [] }
  dimensions(t).filter(d => !d.key.contains(".")).map(d => (d.key, d.label))
}

///|
fn mate_editor(
  parts : Array[Component],
  mates : Array[MateEdit],
  child : Component,
  submit : (MateEdit) -> Unit,
) -> Unit {
  let id = child.id
  let choices = parts.filter(c => c.id != id && !c.grouped)
  let previous = mates.search_by(a => a.id == id).map(i => mates[i].placement)
  let initial = match previous {
    Some(Attach(m)) => Some(m)
    _ => None
  }
  let dlg = el(
    prop(global_value("document"), "body"),
    "dialog",
    "",
    "design ai-model assembly-editor mate-editor",
  )
  let title = l("Mates", "配合") + " · " + child.name
  set(dlg, "ariaLabel", v(title))
  let header = el(dlg, "div", "", "assembly-prompt")
  el(header, "h2", title, "") |> ignore
  button(header, l("Cancel", "取消"), fn() { call_void(dlg, "close", []) })
  |> ignore
  set(dlg, "onclose", v(fn() { call_void(dlg, "remove", []) }))
  let body = el(dlg, "div", "", "mate-body")
  let view = el(body, "div", "", "mate-view")
  let canvas = el(view, "canvas", "", "")
  set(
    canvas,
    "ariaLabel",
    v(
      l(
        "Part positions. Drag horizontally to change joint position.", "零件位置，左右拖动调整关节位置。",
      ),
    ),
  )
  let status = el(view, "output", "", "ft-evidence")
  set(status, "role", v("status"))
  let hint = el(view, "small", "", "")
  let query = SolidQuery::new()
  if parts.any(c => c.tree is None) {
    el(
      view,
      "small",
      l(
        "Parts without stock use available boundary edges.", "无基体的零件以可用的实体边线显示。",
      ),
      "",
    )
    |> ignore
  }
  let form = el(body, "div", "", "assembly-form")
  let top = el(form, "div", "", "mate-pair")
  let options = mate_options()
  if parts.length() > 1 {
    options.insert(0, ("current", l("Current pose", "当前姿态")))
  }
  let kind = choice(
    top,
    l("Mate type", "配合类型"),
    if choices.is_empty() {
      options.filter(entry => entry.0 is ("ground" | "current"))
    } else {
      options
    },
    match previous {
      Some(Attach(m)) => m.joint.code()
      Some(Ground) => "ground"
      _ => if parts.length() == 1 { "ground" } else { "current" }
    },
  )
  let parent = choice(
    top,
    l("Parent part", "父零件"),
    choices.map(c => (c.id, c.name + " · " + c.id)),
    match initial {
      Some(m) => m.parent
      _ => if choices.is_empty() { "" } else { choices[0].id }
    },
  )
  let fields = el(form, "div", "", "mate-pair")
  let footer = el(dlg, "footer", "", "")
  fn finish(a : MateEdit) {
    call_void(dlg, "close", [])
    submit(a)
  }
  if previous is Some(_) {
    button(footer, l("Release mate", "解除配合"), fn() {
      finish({ kind: "mate", id, placement: Release, })
    })
    |> ignore
  }
  let check = button(footer, l("Check range", "检查行程"), fn() {  })
  set(check, "className", v("range-check"))
  let apply = button(footer, l("Preview mate", "预览配合"), fn() {  })
  set(apply, "className", v("primary"))
  let measure = button(view, l("Check solids", "实体检查"), fn() {  })
  set(measure, "hidden", v(parts.length() < 2))
  let result = el(view, "output", "", "mate-check")
  set(result, "role", v("status"))
  fn render() {
    call_void(fields, "replaceChildren", [])
    set(result, "textContent", v(""))
    let k = value(kind)
    set(apply, "hidden", v(k == "current"))
    if k == "current" {
      // Inspection must never propose aligning two unconnected origins.
      set(parent, "disabled", v(true))
      set(check, "hidden", v(true))
      set(apply, "onclick", undef())
      set(canvas, "onpointerdown", undef())
      set(measure, "disabled", v(false))
      set(status, "textContent", v(l("Current pose", "当前姿态")))
      set(
        hint,
        "textContent",
        v(
          l(
            "Choose a mate type to preview a different pose.", "选择配合类型可预览其他姿态。",
          ),
        ),
      )
      draw_mate(canvas, parts, id, None, query)
      set(
        measure,
        "onclick",
        v(fn() {
          set(
            result,
            "textContent",
            v(query.solid_report(parts, preview=false)),
          )
          set(dlg, "scrollTop", v(0))
        }),
      )
      return
    }
    let ground = k == "ground"
    let moving = k == "revolute" || k == "slider"
    let rotary = k == "revolute"
    set(parent, "disabled", v(ground))
    set(check, "hidden", v(!moving))
    let p = match choices.search_by(c => c.id == value(parent)) {
      Some(i) => choices[i]
      None => child
    }
    let saved = match initial {
      Some(m) if m.parent == p.id => Some(m)
      _ => None
    }
    let same_kind = match saved {
      Some(m) if m.joint.code() == k => Some(m)
      _ => None
    }
    fn anchor_field(c : Component, label : String, s : String) -> V {
      if ground {
        return undef()
      }
      let points = c.anchors() catch { _ => return undef() }
      let options = points.map(a => (a.key, a.label))
      if s.has_prefix("topo:") {
        options.push((s, anchor_label(s)))
      }
      let list = choice(
        fields,
        label,
        options,
        if options.any(a => a.0 == s) {
          s
        } else {
          "origin"
        },
      )
      let pick = button(fields, l("Pick geometry", "选择几何"), fn() {
        pick_support(c.id, () => c.shape(), value(list), fn(key) {
          if !options.any(a => a.0 == key) {
            set(el(list, "option", anchor_label(key), ""), "value", v(key))
            options.push((key, anchor_label(key)))
          }
          set(list, "value", v(key))
          invoke(prop(fields, "oninput"), []) |> ignore
        })
      })
      set(
        pick,
        "ariaLabel",
        v(l("Pick geometry", "选择几何") + " · " + label),
      )
      list
    }
    let axis = if k == "coincident" || k == "distance" {
      "+Z"
    } else if moving || k == "concentric" {
      "Z"
    } else {
      "origin"
    }
    let source = anchor_field(
      p,
      l("Parent datum", "父零件基准"),
      match saved {
        Some(m) => m.source
        _ => axis
      },
    )
    let target = anchor_field(
      child,
      l("Part datum", "当前零件基准"),
      match saved {
        Some(m) => m.target
        _ => axis
      },
    )
    let off = match same_kind {
      Some(m) => m.offset
      _ => vec(0, 0, 0)
    }
    let (min, max, pos) = match same_kind {
      Some({ joint: Distance(x), .. }) | Some({ joint: Angle(x), .. }) =>
        (0.0, 0.0, x)
      Some(m) => m.joint.travel().unwrap_or((0.0, 0.0, 0.0))
      None =>
        (
          0.0,
          if rotary {
            90.0
          } else {
            30.0
          },
          if rotary || k == "angle" {
            45.0
          } else {
            0.0
          },
        )
    }
    fn input(show : Bool, label : String, x : Double) -> V {
      if show && !ground {
        field(fields, label, x)
      } else {
        undef()
      }
    }
    let unit = if rotary { " · °" } else { " · mm" }
    let lo = input(moving, l("Minimum", "下限") + unit, min)
    let hi = input(moving, l("Maximum", "上限") + unit, max)
    let position = input(
      moving || k == "distance" || k == "angle",
      if k == "angle" {
        l("Angle · °", "角度 · °")
      } else if k == "distance" {
        l("Distance · mm", "间距 · mm")
      } else {
        l("Position", "位置") + unit
      },
      pos,
    )
    let xy = !moving && k != "concentric"
    let x = input(xy, "U · mm", off.x)
    let y = input(xy, "V · mm", off.y)
    let z = input(
      k != "slider" && k != "coincident" && k != "distance",
      l("Axial offset · mm", "轴向偏移 · mm"),
      off.z,
    )
    let roll = input(
      !rotary,
      l("Twist · °", "扭转 · °"),
      match same_kind {
        Some(m) => m.clocking
        _ => 0
      },
    )
    let can_size = !ground && child.tree is Some(_) && p.tree is Some(_)
    let (src, dst, ratio, extra) = match saved {
      Some({ size: Follow(a, b, s, d), .. }) => (a, b, s, d)
      _ => ("", "", 1.0, 0.0)
    }
    let link = if can_size {
      let opts = [("", l("Independent", "独立"))]
      opts.append(child.stock_fields())
      choice(fields, l("Driven size", "联动尺寸"), opts, dst)
    } else {
      undef()
    }
    let driver = if can_size {
      let opts = p.stock_fields()
      choice(
        fields,
        l("Parent size", "父零件尺寸"),
        opts,
        if src == "" {
          opts[0].0
        } else {
          src
        },
      )
    } else {
      undef()
    }
    let factor = input(can_size, l("Ratio", "比例"), ratio)
    let add = input(can_size, l("Allowance · mm", "余量 · mm"), extra)
    fn n(node : V) -> Double {
      if exists(node) {
        num(node)
      } else {
        0
      }
    }
    fn read() -> MateEdit {
      let placement : Placement = if ground {
        Ground
      } else {
        let joint : Joint = match k {
          "coincident" => Coincident
          "concentric" => Concentric
          "parallel" => Parallel
          "perpendicular" => Perpendicular
          "angle" => Angle(n(position))
          "distance" => Distance(n(position))
          "revolute" => Revolute(n(lo), n(hi), n(position))
          "slider" => Slider(n(lo), n(hi), n(position))
          _ => Fixed
        }
        let size : SizeDrive = if can_size && value(link) != "" {
          Follow(value(driver), value(link), num(factor), num(add))
        } else {
          Independent
        }
        Attach({
          parent: p.id,
          source: value(source),
          target: value(target),
          joint,
          offset: vec(n(x), n(y), n(z)),
          clocking: n(roll),
          size,
        })
      }
      { kind: "mate", id, placement, }
    }
    fn refresh() {
      if can_size {
        for f in [driver, factor, add] {
          set(prop(f, "parentElement"), "hidden", v(value(link) == ""))
        }
      }
      set(result, "textContent", v(""))
      set(apply, "disabled", v(true))
      set(check, "disabled", v(true))
      set(measure, "disabled", v(true))
      let a = read()
      try {
        let solved = resolve_mates(parts, change_mate(mates, a))
        let i = solved.search_by(c => c.id == id).unwrap()
        let pivot = if a.placement is Attach(m) {
          Some(solved[i].pose.compose(solved[i].mount_point(m.target)))
        } else {
          None
        }
        draw_mate(canvas, solved, id, pivot, query)
        let size = if a.placement is Attach({ size: Follow(_, _, _, _), .. }) &&
          solved[i].tree is Some(t) {
          " · " + dims(t.base) + " mm"
        } else {
          ""
        }
        set(status, "textContent", v(mate_summary(a) + size))
        set(apply, "disabled", v(false))
        set(check, "disabled", v(false))
        set(measure, "disabled", v(false))
      } catch {
        e => set(status, "textContent", v(message(e)))
      }
    }
    set(
      hint,
      "textContent",
      v(
        if moving {
          l(
            "Drag left or right to move · Stock boxes", "左右拖动调整位置 · 基体包围盒",
          )
        } else if choices.is_empty() {
          l(
            "Add another independent part to connect it.", "添加另一个独立零件后即可连接。",
          )
        } else {
          l(
            "Stock boxes · Amber marks the part datum", "基体包围盒 · 橙色标记为零件基准",
          )
        },
      ),
    )
    set(
      canvas,
      "onpointerdown",
      v(fn(e : V) {
        if !moving {
          return
        }
        let start = scalar(e, "clientX")
        let at = num(position)
        call_void(canvas, "setPointerCapture", [prop(e, "pointerId")])
        set(
          canvas,
          "onpointermove",
          v(fn(event : V) {
            if !truthy(
                call(canvas, "hasPointerCapture", [prop(event, "pointerId")]),
              ) {
              return
            }
            let dx = scalar(event, "clientX") - start
            let next = at +
              dx * (num(hi) - num(lo)) / scalar(canvas, "clientWidth") * 1.6
            set(position, "value", v(snap(next).max(num(lo)).min(num(hi))))
            refresh()
          }),
        )
      }),
    )
    set(
      check,
      "onclick",
      v(fn() {
        let report = range_check(parts, mates, read()) catch { e => message(e) }
        set(result, "textContent", v(report))
        set(dlg, "scrollTop", v(0))
      }),
    )
    set(fields, "oninput", v(refresh))
    set(
      measure,
      "onclick",
      v(fn() {
        let answer = query.solid_report(
          resolve_mates(parts, change_mate(mates, read())),
          preview=true,
        ) catch {
          e => message(e)
        }
        set(result, "textContent", v(answer))
        set(dlg, "scrollTop", v(0))
      }),
    )
    set(apply, "onclick", v(fn() { finish(read()) }))
    refresh()
  }
  set(kind, "onchange", v(render))
  set(parent, "onchange", v(render))
  call_void(dlg, "showModal", [])
  render()
}
