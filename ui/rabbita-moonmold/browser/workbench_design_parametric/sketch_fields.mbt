///|
fn SectionEditor::drawing_entry(e : SectionEditor) -> Unit {
  let s = e.current()
  guard !s.has_regions() &&
    s.form is Prism(_, 0) &&
    s.links is None &&
    s.system is None &&
    s.offset == 0 &&
    s.nodes.all(n => n.rim is Sharp && n.corner == 0) else {
    return
  }
  let box = el(e.fields, "details", "", "geo-datum")
  el(box, "summary", l("Sketch regions", "草图区域"), "") |> ignore
  let options = el(box, "div", "", "geo-stack sketch-start")
  el(
    options,
    "small",
    l(
      "Start a new sketch or convert this path to independent curves at its current dimensions.",
      "新建草图，或按当前尺寸将路径转为独立曲线。",
    ),
    "",
  )
  |> ignore
  button(options, l("Use current outline", "使用当前轮廓"), fn() {
    e.start_sketch(1)
  })
  |> ignore
  let row = el(options, "div", "", "ft-pair")
  button(row, l("Start blank", "空白草图"), fn() { e.start_sketch(0) })
  |> ignore
  button(row, l("Two-hole link", "双孔连杆"), fn() { e.start_sketch(2) })
  |> ignore
}

///|
fn SectionEditor::board_fields(e : SectionEditor, d : Drawing) -> Unit {
  let bar = el(e.fields, "div", "", "sketch-box geo-stack")
  let top = el(bar, "div", "", "sketch-row")
  let info = el(top, "output", "", "sketch-report")
  set(info, "ariaLive", v("polite"))
  let b = button(
    top,
    if e.board.pending.is_empty() {
      l("Undo sketch", "撤回草图")
    } else {
      l("Cancel point", "取消点")
    },
    fn() {
      if e.board.pending.pop() is None && e.board.undo.pop() is Some(old) {
        e.g.layers[e.index] = old
        e.active = 0
        e.board.entity = 0
      }
      e.render()
    },
  )
  set(b, "disabled", v(e.board.undo.is_empty() && e.board.pending.is_empty()))
  set(b, "className", v("sketch-undo"))
  if e.current().reuse is Some(_) {
    el(bar, "div", "", "sketch-cells geo-stack") |> ignore
    return
  }
  let tools = [
    l("Select regions", "选取区域"),
    l("Edit points", "编辑点"),
    l("Line", "直线"),
    l("Circle", "圆"),
    l("Arc", "圆弧"),
    l("Cubic Bézier", "三次贝塞尔"),
    l("Cubic oval", "贝塞尔椭圆"),
    l("Point", "点"),
  ]
  section_choices(bar, l("Sketch tool", "草图工具"), tools, e.board.tool, fn(
    i,
  ) {
    e.board.pending.clear()
    e.board.tool = i
    e.board.tab = if i == 0 { 0 } else { 1 }
    e.render()
  })
  let tabs = el(bar, "div", "", "sketch-tabs")
  for
    i, title in [
      l("Regions", "区域"),
      l("Geometry", "几何"),
      l("Constraints", "约束"),
    ] {
    let button = button(tabs, title, fn() {
      e.board.tab = i
      e.board.tool = if i == 1 { 1 } else { 0 }
      e.board.pending.clear()
      e.render()
    })
    call_void(button, "setAttribute", [
      v("aria-pressed"),
      v((i == e.board.tab).to_string()),
    ])
  }
  match e.board.tab {
    0 => el(bar, "div", "", "sketch-cells geo-stack") |> ignore
    1 => e.entity_fields(bar, d.plan)
    _ => e.rule_fields(bar, d.plan)
  }
}

///|
fn SectionEditor::cell_fields(
  e : SectionEditor,
  d : Drawing,
  view : SketchView?,
) -> Unit {
  let list = call(e.fields, "querySelector", [v(".sketch-cells")])
  guard exists(list) else { return }
  call_void(list, "replaceChildren", [])
  guard view is Some(hit) && !hit.cells.is_empty() else {
    el(
      list,
      "small",
      l(
        "Close a loop to select material.", "闭合轮廓后即可选择材料。",
      ),
      "",
    )
    |> ignore
    return
  }
  for i, c in hit.cells {
    let yes = d.selected.contains(c.key)
    let label = l("Region ", "区域 ") +
      (i + 1).to_string() +
      " · " +
      snap(c.area_mm2).to_string() +
      " mm²"
    let b = button(list, label, fn() { e.select_cell(c) })
    call_void(b, "setAttribute", [v("aria-pressed"), v(yes.to_string())])
  }
  let actions = el(list, "div", "", "ft-pair")
  for
    (label, keys) in [
      (l("Select all", "全选"), hit.cells.map(c => c.key)),
      (l("Clear selection", "清空选择"), []),
    ] {
    button(actions, label, fn() { e.select_regions(keys) }) |> ignore
  }
}

///|
fn sketch_name(g : @sketch.Entity) -> String {
  let name = match g.shape {
    Line(_, _) => l("Line", "直线")
    Arc(_, _, _) => l("Arc", "圆弧")
    Circle(_, _) => l("Circle", "圆")
    Cubic(_, _, _, _) => l("Cubic", "贝塞尔曲线")
    Oval(_, _, _) => l("Cubic oval", "贝塞尔椭圆")
  }
  "E" +
  g.id.to_string() +
  " · " +
  name +
  (if g.construction { l(" · Guide", " · 辅助") } else { "" })
}

///|
// A continuous numeric edit is one undo step, even when the solver
// rejects intermediate values while the author is typing.
fn SectionEditor::sketch_num(
  e : SectionEditor,
  box : V,
  label : String,
  n : Double,
  change : (Double) -> Unit,
) -> Unit {
  let f = field(box, label, n)
  let mut started = false
  set(f, "onblur", v(fn() { started = false }))
  set(
    f,
    "oninput",
    v(fn() {
      if !started {
        e.board.undo.push(e.current().freeze())
        started = true
        set(
          call(e.fields, "querySelector", [v(".sketch-undo")]),
          "disabled",
          v(false),
        )
      }
      change(num(f))
    }),
  )
}

///|
fn SectionEditor::entity_fields(
  e : SectionEditor,
  box : V,
  p : @sketch.Plan,
) -> Unit {
  let s = e.current()
  if !p.entities.is_empty() {
    let i = e.board.entity.min(p.entities.length() - 1)
    let g = p.entities[i]
    section_choices(
      box,
      l("Sketch entity", "草图元素"),
      p.entities.map(sketch_name),
      i,
      fn(index) {
        e.board.entity = index
        e.render()
      },
    )
    fn edit(shape : @sketch.Shape) {
      let plan = e.current().drawing.unwrap().plan
      let entities = plan.entities.copy()
      entities[i] = { ..g, shape, }
      e.revise_plan({ ..plan, entities, }, redraw=false)
    }
    match g.shape {
      Circle(id, r) | Arc(id, _, r) => {
        let pair = el(box, "div", "", "ft-pair")
        let fixed = !p.free.contains(Size(g.id))
        let label = if g.shape is Circle(_, _) {
          l("Radius", "半径")
        } else {
          l("Arc rise", "弧高")
        }
        if fixed {
          e.sketch_num(pair, label, r, fn(n) {
            if g.shape is Arc(_, b, _) {
              edit(Arc(id, b, n))
            } else {
              edit(Circle(id, n))
            }
          })
        } else {
          el(pair, "output", "", "sketch-size") |> ignore
        }
        section_choices(
          pair,
          l("Size control", "尺寸控制"),
          [l("Fixed", "固定"), l("Solve", "求解")],
          if fixed {
            0
          } else {
            1
          },
          fn(j) {
            let p = e.current().drawing.unwrap().plan
            let free = p.free.filter(x => x != Size(g.id))
            if j == 1 {
              free.push(Size(g.id))
            }
            e.revise_plan({ ..p, free, })
          },
        )
      }
      Oval(a, w, h) => {
        let pair = el(box, "div", "", "ft-pair")
        let mut u = w
        let mut t = h
        e.sketch_num(pair, l("Radius U", "U 半径"), w, fn(x) {
          u = x
          edit(Oval(a, u, t))
        })
        e.sketch_num(pair, l("Radius V", "V 半径"), h, fn(x) {
          t = x
          edit(Oval(a, u, t))
        })
      }
      _ => ()
    }
    let row = el(box, "div", "", "ft-pair")
    button(
      row,
      if g.construction {
        l("Use in profile", "用于轮廓")
      } else {
        l("Construction", "设为辅助")
      },
      fn() {
        let p = e.current().drawing.unwrap().plan
        let entities = p.entities.copy()
        entities[i] = { ..entities[i], construction: !g.construction, }
        e.revise_plan({ ..p, entities, })
      },
    )
    |> ignore
    button(row, l("Delete entity", "删除元素"), fn() {
      e.board.entity = 0
      let current = e.current().drawing.unwrap().plan
      e.revise_plan({
        ..current,
        entities: current.entities.filter(x => x.id != g.id),
        free: current.free.filter(x => x != Size(g.id)),
      })
    })
    |> ignore
    e.edit_tools(box, p, g)
  }
  guard !s.nodes.is_empty() else { return }
  let point = s.nodes[e.active]
  let id = point.id
  let row = el(box, "div", "", "ft-pair")
  section_choices(
    row,
    l("Point", "点"),
    s.nodes.map(n => "P" + n.id.to_string()),
    e.active,
    fn(i) {
      e.active = i
      e.render()
    },
  )
  let mask = (if p.free.contains(X(id)) { 1 } else { 0 }) +
    (if p.free.contains(Y(id)) { 2 } else { 0 })
  section_choices(
    row,
    l("Adjustable", "可调整"),
    [l("Fixed", "固定"), "U", "V", "U + V"],
    mask,
    fn(i) {
      let p = e.current().drawing.unwrap().plan
      let free = p.free.filter(x => x != X(id) && x != Y(id))
      if i == 1 || i == 3 {
        free.push(X(id))
      }
      if i >= 2 {
        free.push(Y(id))
      }
      e.revise_plan({ ..p, free, })
    },
  )
  let pair = el(box, "div", "", "ft-pair")
  for (axis, x) in [("U", point.u), ("V", point.v)] {
    let u = axis == "U"
    if p.free.contains(if u { X(id) } else { Y(id) }) ||
      s.driven(if u { PointU(id) } else { PointV(id) }) {
      el(pair, "output", "", "sketch-" + axis) |> ignore
    } else {
      e.sketch_num(pair, axis, x, fn(n) {
        let prev = e.nodes()[e.active]
        e.nodes()[e.active] = if u {
          { ..prev, u: n, }
        } else {
          { ..prev, v: n, }
        }
        e.refresh()
      })
    }
  }
}
