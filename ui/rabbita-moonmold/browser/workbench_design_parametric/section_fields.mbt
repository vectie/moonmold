///|
fn shape_op_name(op : ShapeOp) -> String {
  match op {
    Direct(edit) => edit_name(edit)
    Prism(_, _) => l("Extrude", "拉伸")
    Turn(_, _) => l("Revolve", "旋转成形")
    Rail(_) => l("Sweep", "扫掠")
    SmoothSweep(_, _, _) => l("Spline sweep", "样条扫掠")
    SmoothLoft(_) => l("Multi-section loft", "多截面放样")
    GuidedLoft(_, _) => l("Guided loft", "导线放样")
    PathLoft(_, _, _) => l("Path loft", "路径放样")
    HeightGrid(_, _, _) => l("Network pad", "曲线网格凸台")
    Panel(_, _, _, _) => l("Trimmed sheet", "裁剪曲面")
    Transition(_) => l("Blend trim edges", "裁剪边过渡")
    Sleeve(_, _) => l("Wrapped sleeve", "回转套筒")
    Loft(_, _) => l("Loft", "放样")
    Rib(_, _) => l("Rib", "加强筋")
  }
}

///|
fn combine_name(mode : Combine) -> String {
  match mode {
    Modify => l("Edit face", "编辑面")
    New => l("New body", "新实体")
    Add => l("Union", "并集")
    Remove => l("Cut", "切除")
    Common => l("Intersect", "求交")
    Follow(_, _) => l("Choose regions", "按区域保留")
    Regions(_, _) => l("Fixed points", "按固定点保留")
    Selective(_) => l("Selective cut", "分区切除")
  }
}

///|
fn SectionEditor::fresh_id(e : SectionEditor) -> Int32 {
  let s = e.current()
  e.g.layers[e.index] = { ..s, cursor: s.cursor + 1, }
  s.cursor
}

///|
fn SectionEditor::update(e : SectionEditor, s : Section) -> Unit {
  e.g.layers[e.index] = s
  e.refresh()
}

///|
fn section_num(
  p : V,
  label : String,
  n : Double,
  change : (Double) -> Unit,
) -> Unit {
  let f = field(p, label, n)
  set(f, "oninput", v(fn() { change(num(f)) }))
}

///|
fn vector_inputs(
  parent : V,
  prefix : String,
  point : V3,
  change : (V3) -> Unit,
  skip~ : (Destination) -> Bool = _ => false,
) -> Unit {
  let grid = el(parent, "div", "", "geo-three")
  let mut d = point
  for (name, n) in [("X", point.x), ("Y", point.y), ("Z", point.z)] {
    if skip(
        match name {
          "X" => OffsetX
          "Y" => OffsetY
          _ => OffsetZ
        },
      ) {
      continue
    }
    section_num(grid, prefix + name, n, fn(v) {
      d = match name {
        "X" => { ..d, x: v, }
        "Y" => { ..d, y: v, }
        _ => { ..d, z: v, }
      }
      change(d)
    })
  }
}

///|
fn section_choices(
  parent : V,
  label : String,
  names : Array[String],
  selected : Int32,
  change : (Int32) -> Unit,
) -> Unit {
  let list = choice(
    parent,
    label,
    names.mapi((i, n) => (i.to_string(), n)),
    selected.to_string(),
  )
  set(
    list,
    "onchange",
    v(fn() { change(scalar(list, "selectedIndex").to_int()) }),
  )
}

///|
fn SectionEditor::plane_fields(e : SectionEditor) -> Unit {
  let form = el(e.fields, "details", "", "geo-datum")
  let s = e.current()
  el(
    form,
    "summary",
    l("Workplane", "工作平面") + " · " + anchor_label(s.anchor),
    "",
  )
  |> ignore
  let points = e.prefix().1 catch { _ => seed_points(e.tree) catch { _ => [] } }
  if e.index > 0 || e.seed is Some(_) {
    button(form, l("Pick geometry", "选择几何"), fn() {
      pick_support(
        e.g.id,
        () => {
          guard e.prefix().0 is Some(shape) else {
            fail("Missing support geometry")
          }
          shape
        },
        s.anchor,
        fn(key) {
          e.g.layers[e.index] = { ..e.current(), anchor: key, }
          e.render()
        },
      )
    })
    |> ignore
  }
  let options = points.map(p => (p.key, p.label))
  if s.anchor.has_prefix("topo:") {
    options.push((s.anchor, anchor_label(s.anchor)))
  }
  let list = choice(form, l("Attach to", "附着基准"), options, s.anchor)
  set(
    list,
    "onchange",
    v(fn() {
      e.update({ ..e.current(), anchor: value(list), })
      set(
        prop(form, "firstChild"),
        "textContent",
        v(l("Workplane", "工作平面") + " · " + anchor_label(value(list))),
      )
    }),
  )
  vector_inputs(
    form,
    l("Move ", "平移 "),
    s.shift,
    fn(shift) { e.update({ ..e.current(), shift, }) },
    skip=t => {
      s.driven(t) || (t != OffsetZ && e.links().profile is Hole(_, Some(_)))
    },
  )
  vector_inputs(form, l("Rotate ° ", "旋转 ° "), s.angles, fn(angles) {
    e.update({ ..e.current(), angles, })
  })
}

///|
fn SectionEditor::edit_point(e : SectionEditor, p : Knot) -> Unit {
  e.nodes()[e.active] = p
  e.refresh()
}

///|
fn SectionEditor::point_fields(e : SectionEditor) -> Unit {
  let nodes = e.nodes()
  let group = el(e.fields, "div", "", "geo-group")
  let heading = el(group, "div", "", "geo-buttons")
  let draw = button(
    heading,
    if e.tracing {
      l("Finish path", "结束绘制")
    } else {
      l("Draw new path", "重绘路径")
    },
    fn() {
      if e.tracing {
        if e.station == 0 {
          e.g.layers[e.index] = { ..e.current(), system: None, }
        }
        if e.grid != 2 {
          align_path(nodes, e.current().form is Rib(_, _))
        }
        e.tracing = false
      } else {
        e.backup = nodes.copy()
        nodes.clear()
        e.active = 0
        e.tracing = true
        e.view = vec(0, 0, 0)
      }
      e.render()
    },
  )
  if e.tracing {
    set(
      draw,
      "disabled",
      v(nodes.length() < (if e.current().form is Rib(_, _) { 2 } else { 3 })),
    )
    if e.station == 0 && e.current().system is Some(_) {
      el(
        group,
        "small",
        l(
          "Finishing replaces the previous points and constraints.", "结束绘制将替换原有顶点和约束。",
        ),
        "",
      )
      |> ignore
    }
    let undo = button(heading, l("Undo point", "撤销上一点"), fn() {
      ignore(nodes.pop())
      e.active = (nodes.length() - 1).max(0)
      e.render()
    })
    set(undo, "disabled", v(nodes.is_empty()))
    section_choices(
      group,
      l("Snap", "捕捉"),
      [
        l("1 mm + align", "1 mm 并对齐"),
        l("0.1 mm + align", "0.1 mm 并对齐"),
        l("Free", "自由"),
      ],
      e.grid,
      fn(i) { e.grid = i },
    )
    el(
      group,
      "small",
      l(
        "Aligned edges keep their horizontal or vertical direction.", "对齐后的边会保持水平或竖直。",
      ),
      "",
    )
    |> ignore
    button(heading, l("Restore path", "还原路径"), fn() {
      nodes.clear()
      nodes.append(e.backup)
      e.active = 0
      e.tracing = false
      e.render()
    })
    |> ignore
    return
  }
  if nodes.is_empty() {
    return
  }
  let pt = nodes[e.active]
  fn p() -> Knot {
    nodes[e.active]
  }
  let current = e.active
  let last = current == nodes.length() - 1
  let insert = button(heading, l("Insert point", "插入点"), fn() {
    let raw = e.edit_points() catch { _ => return }
    let a = raw[current]
    let b = raw[(current + 1) % nodes.length()]
    let q = a.plus(b).times(0.5).plus(b.minus(a).left().times(0.15))
    nodes.insert(current + 1, knot(e.fresh_id(), snap(q.x), snap(q.y)))
    e.active += 1
    e.render()
  })
  set(insert, "disabled", v(nodes.length() >= 96))
  let drop = button(heading, l("Delete point", "删除点"), fn() {
    ignore(nodes.remove(current))
    e.active = 0
    e.render()
  })
  set(drop, "disabled", v(nodes.length() <= 2))
  section_choices(
    group,
    l("Vertex", "顶点"),
    nodes.map(k => "P" + k.id.to_string()),
    current,
    fn(i) {
      e.active = i
      e.render()
    },
  )
  let axes = el(group, "div", "", "ft-pair")
  for (axis, n, from) in [("U", pt.u, pt.from_u), ("V", pt.v, pt.from_v)] {
    let box = el(axes, "div", "", "geo-stack")
    if e
      .current()
      .driven(if axis == "U" { PointU(pt.id) } else { PointV(pt.id) }) {
      el(box, "small", axis + l(" · Linked", " · 已关联"), "") |> ignore
      continue
    }
    section_num(box, axis, n, fn(x) {
      e.edit_point(
        if axis == "U" {
          { ..p(), u: x, }
        } else {
          { ..p(), v: x, }
        },
      )
    })
    let list = [("0", l("Origin", "原点"))]
    for peer in nodes {
      if peer.id != pt.id {
        list.push((peer.id.to_string(), "P" + peer.id.to_string()))
      }
    }
    let base = choice(box, l("From ", "相对 ") + axis, list, from.to_string())
    set(
      base,
      "onchange",
      v(fn() {
        let parent = @host.number(prop(base, "value")).to_int()
        e.edit_point(
          if axis == "U" {
            { ..p(), from_u: parent, }
          } else {
            { ..p(), from_v: parent, }
          },
        )
      }),
    )
  }
  el(
    group,
    "small",
    l(
      "Use a zero offset to align with another vertex.", "偏移量设为 0 可对齐另一顶点。",
    ),
    "",
  )
  |> ignore
  e.equation_fields(group)
  if !last || !(e.current().form is Rib(_, _)) {
    let kind = match pt.edge {
      Line => 0
      Arc(_) => 1
      Cubic(_, _, _, _) => 2
    }
    section_choices(
      group,
      l("Outgoing edge", "出边"),
      [
        l("Line", "直线"),
        l("Arc", "圆弧"),
        l("Cubic Bézier", "三次贝塞尔"),
      ],
      kind,
      fn(i) {
        let edge = match i {
          1 => Segment::Arc(3)
          2 => {
            let raw = e.edit_points() catch { _ => return }
            let delta = raw[(current + 1) % nodes.length()].minus(raw[current])
            let a = delta.times(0.33).plus(delta.left().times(0.2))
            let b = delta.times(-0.33).plus(delta.left().times(0.2))
            Cubic(snap(a.x), snap(a.y), snap(b.x), snap(b.y))
          }
          _ => Line
        }
        e.edit_point({ ..p(), edge, })
        e.render()
      },
    )
    match pt.edge {
      Arc(n) =>
        section_num(group, l("Arc rise", "弧高"), n, fn(x) {
          e.edit_point({ ..p(), edge: Arc(x), })
        })
      Cubic(x, y, s, t) => {
        let controls = el(group, "div", "", "ft-pair")
        let data = [x, y, s, t]
        for i, key in ["U1", "V1", "U2", "V2"] {
          section_num(controls, l("Handle ", "控制柄 ") + key, data[i], fn(
            q,
          ) {
            data[i] = q
            e.edit_point({
              ..p(),
              edge: Cubic(data[0], data[1], data[2], data[3]),
            })
          })
        }
      }
      _ => ()
    }
  }
  if e.current().form is Prism(_, _) || !(pt.rim is Sharp) {
    let (side, d) = match pt.rim {
      Sharp => (0, 0.0)
      Upper(v) => (1, v)
      Lower(v) => (3, v)
    }
    let mode = if d < 0 { side + 1 } else { side }
    fn finish(i : Int32, value : Double) {
      let r = if i == 2 || i == 4 { -value.abs() } else { value.abs() }
      let rim = match i {
        1 | 2 => Upper(r)
        3 | 4 => Lower(r)
        _ => Sharp
      }
      e.edit_point({ ..p(), rim, })
    }
    section_choices(
      group,
      l("Extrusion edge", "拉伸边"),
      [
        l("Sharp", "尖边"),
        l("Upper fillet", "上边圆角"),
        l("Upper chamfer", "上边倒角"),
        l("Lower fillet", "下边圆角"),
        l("Lower chamfer", "下边倒角"),
      ],
      mode,
      fn(i) {
        finish(i, 2)
        e.render()
      },
    )
    if mode != 0 {
      section_num(
        group,
        if d < 0 {
          l("Edge setback", "边退距")
        } else {
          l("Edge radius", "边半径")
        },
        d.abs(),
        fn(v) { finish(mode, v) },
      )
    }
  }
  let treatment = if pt.corner == 0 { 0 } else if pt.corner > 0 { 1 } else { 2 }
  section_choices(
    group,
    l("Corner", "转角"),
    [l("Sharp", "尖角"), l("Fillet", "圆角"), l("Chamfer", "倒角")],
    treatment,
    fn(i) {
      let corner = match i {
        1 => 2.0
        2 => -2.0
        _ => 0.0
      }
      e.edit_point({ ..p(), corner, })
      e.render()
    },
  )
  if treatment != 0 {
    section_num(
      group,
      if treatment == 1 {
        l("Radius", "半径")
      } else {
        l("Setback", "退距")
      },
      pt.corner.abs(),
      fn(x) {
        e.edit_point({
          ..p(),
          corner: if treatment == 1 {
            x.abs()
          } else {
            -x.abs()
          },
        })
      },
    )
  }
}

///|
fn SectionEditor::form_fields(e : SectionEditor) -> Unit {
  let s = e.current()
  let kinds : Array[ShapeOp] = [
    Prism(8, 0),
    Turn(360, 48),
    Rail([vec(0, 0, 0), vec(0, 0, 40), vec(30, 0, 70)]),
    Loft(24, s.nodes.copy()),
    Rib(10, 2),
    SmoothSweep([vec(0, 0, 0), vec(0, 0, 50), vec(8, 10, 100)], 0, 1),
    SmoothLoft([vec(1, 1, 0), vec(1.2, 1.1, 24), vec(0.8, 0.8, 48)]),
    HeightGrid([6, 9, 6, 9, 14, 9, 6, 9, 6], 0.5, 0.5),
    GuidedLoft([], []),
    Panel([6, 8, 6, 6, 9, 6, 6, 8, 6], 0.5, 0.5, PanelSpec::new()),
    Sleeve(0, PanelSpec::new()),
    Transition(TransitionSpec::initial()),
  ]
  let k = match s.form {
    Direct(_) => return
    Prism(_, _) => 0
    Turn(_, _) => 1
    Rail(_) => 2
    Loft(_, _) => 3
    Rib(_, _) => 4
    SmoothSweep(_, _, _) => 5
    SmoothLoft(_) => 6
    HeightGrid(_, _, _) => 7
    GuidedLoft(_, _) | PathLoft(_, _, _) => 8
    Panel(_, _, _, _) => 9
    Sleeve(_, _) => 10
    Transition(_) => 11
  }
  if s.form is PathLoft(_, _, _) {
    kinds[8] = s.form
  }
  let top = el(e.fields, "div", "", "ft-pair")
  if !s.has_regions() {
    section_choices(
      top,
      l("Operation", "操作"),
      kinds.map(shape_op_name),
      k,
      fn(i) {
        let current = e.current()
        let form = if i == 10 && current.form.panel_spec() is Some(p) {
          ShapeOp::Sleeve(0, p)
        } else if i == 9 && current.form is Sleeve(_, p) {
          Panel([6, 8, 6, 6, 9, 6, 6, 8, 6], 0.5, 0.5, p)
        } else if i == 9 && current.form is HeightGrid(h, u, w) {
          ShapeOp::Panel(h, u, w, PanelSpec::new())
        } else if i == 7 && current.form is Panel(h, u, w, _) {
          HeightGrid(h, u, w)
        } else if i == 3 {
          Loft(24, current.nodes.copy())
        } else if i == 8 {
          GuidedLoft(
            [local_profile(current.nodes, 24), local_profile(current.nodes, 48)],
            [],
          )
        } else {
          kinds[i]
        }
        e.station = 0
        e.guide = 0
        e.span = 1
        e.active = 0
        if current.links is Some(_) && i != k {
          set(
            e.status,
            "textContent",
            v(
              l(
                "Remove relations before switching operation.", "切换操作前请先移除关联。",
              ),
            ),
          )
          set(
            call(top, "querySelector", [v("select")]),
            "value",
            v(k.to_string()),
          )
          return
        }
        e.bridge_end = false
        e.bridge_sketch = false
        e.update({ ..current, form, suggestion: None, })
        e.render()
      },
    )
  } else {
    el(top, "strong", l("Extrude", "拉伸"), "") |> ignore
  }
  let modes : Array[Combine] = if s.combine is New {
    [New]
  } else {
    [Add, Remove, Common]
  }
  if e.region_pair() || s.combine is (Regions(_, _) | Follow(_, _)) {
    modes.push(Follow(e.g.layers[0].id, []))
    modes.push(Regions(e.g.layers[0].id, []))
  }
  if !(s.combine is New) {
    modes.push(Selective([]))
  }
  section_choices(
    top,
    l("Result", "结果"),
    modes.map(combine_name),
    match s.combine {
      Remove => 1
      Common => 2
      Follow(_, _) => 3
      Regions(_, _) => 4
      Selective(_) => modes.length() - 1
      _ => 0
    },
    fn(i) {
      if modes[i] is (Regions(_, _) | Follow(_, _)) {
        e.choose_regions(follow=modes[i] is Follow(_, _))
        return
      }
      e.update({ ..e.current(), combine: modes[i], suggestion: None, })
      e.render()
    },
  )
  if s.combine is Selective(_) {
    let panel = el(e.fields, "div", "", "geo-stack sheet-regions")
    set(panel, "ariaLive", v("polite"))
    e.edit_assistant(
      "material",
      l("Ask AI to keep or cut a region", "让 AI 保留或切除区域"),
      l("Cut region 1", "切除区域 1"),
      "/api/design/freeform",
      "moonmold.freeform-plan.v1",
      freeform_suggestion,
    )
  }
  let pair = el(e.fields, "div", "", "ft-pair")
  fn change(form : ShapeOp) {
    e.update({ ..e.current(), form, suggestion: None, })
  }
  match s.form {
    Direct(_) => return
    Transition(spec) => {
      e.transition_fields(spec)
      if s.offset == 0 {
        return
      }
    }
    GuidedLoft(rows, bends) | PathLoft(rows, bends, _) => {
      e.loft_fields(rows, bends)
      if s.offset == 0 {
        return
      }
    }
    Sleeve(rise, p) => {
      section_num(
        pair,
        l("Middle radius change (mm)", "中部半径增量（mm）"),
        rise,
        fn(n) {
          if e.current().form is Sleeve(_, spec) {
            change(Sleeve(n, spec))
          }
        },
      )
      el(
        e.fields,
        "small",
        l(
          "Rectangle width sets the end circumference. Height sets the length along Z.",
          "矩形宽度为端部周长，高度为沿 Z 轴的长度。",
        ),
        "",
      )
      |> ignore
      e.panel_fields(p)
    }
    HeightGrid(h, u, w) | Panel(h, u, w, _) => {
      if s.combine is (Regions(_, _) | Follow(_, _)) {
        let panel = el(e.fields, "div", "", "geo-stack sheet-regions")
        set(panel, "ariaLive", v("polite"))
      }
      section_num(pair, l("Middle X ratio", "中间 X 比例"), u, fn(n) {
        if e.current().form.grid_data() is Some((z, _, y)) {
          change(e.current().form.grid_edit(z, n, y))
        }
      })
      section_num(pair, l("Middle Y ratio", "中间 Y 比例"), w, fn(n) {
        if e.current().form.grid_data() is Some((z, x, _)) {
          change(e.current().form.grid_edit(z, x, n))
        }
      })
      el(
        e.fields,
        "small",
        l(
          "Drag the centre up or down, or enter heights in mm. X increases right, Y increases up.",
          "上下拖动中心点，或输入高度（mm）。X 向右递增，Y 向上递增。",
        ),
        "",
      )
      |> ignore
      for r in 0..<3 {
        let row = el(e.fields, "div", "", "geo-three")
        for col in 0..<3 {
          let j = 2 - r
          let index = j * 3 + col
          let name = "X" + (col + 1).to_string() + " Y" + (j + 1).to_string()
          section_num(row, name, h.get(index).unwrap_or(0), fn(n) {
            if e.current().form.grid_data() is Some((z, x, y)) &&
              z.length() == 9 {
              let updated = z.copy()
              updated[index] = n
              change(e.current().form.grid_edit(updated, x, y))
            }
          })
        }
      }
      if s.form is Panel(_, _, _, p) {
        e.save_sheet(e.fields)
        e.panel_fields(p)
        return
      }
      e.contact_controls()
      e.edit_assistant(
        if s.combine is (Regions(_, _) | Follow(_, _)) {
          "regions"
        } else {
          "network"
        },
        if s.combine is (Regions(_, _) | Follow(_, _)) {
          l("Ask AI to edit a region or height", "让 AI 修改区域或高度")
        } else {
          l("Ask AI to edit a crossing", "让 AI 修改交点")
        },
        if s.combine is (Regions(parent, _) | Follow(parent, _)) {
          l("Keep region 1 on g", "区域 1 保留 g") + parent.to_string()
        } else {
          l("Set X2 Y2 to 18 mm", "将 X2 Y2 的高度改为 18 mm")
        },
        "/api/design/freeform",
        "moonmold.freeform-plan.v1",
        freeform_suggestion,
      )
      if s.offset == 0 {
        return
      }
    }
    Prism(h, a) | Rib(h, a) => {
      if e.links().end is Blind && !s.driven(Depth) {
        section_num(pair, l("Height", "高度"), h, fn(n) {
          match e.current().form {
            Prism(_, q) => change(Prism(n, q))
            Rib(_, q) => change(Rib(n, q))
            _ => ()
          }
        })
      } else if s.form is Prism(_, _) {
        set(pair, "hidden", v(true))
      }
      if s.form is Prism(_, _) {
        if s.links is None && !s.has_regions() {
          section_num(pair, l("Draft °", "拔模 °"), a, fn(n) {
            if e.current().form is Prism(q, _) {
              change(Prism(q, n))
            }
          })
        }
      } else {
        let w = a
        section_num(pair, l("Thickness", "厚度"), w, fn(n) {
          if e.current().form is Rib(q, _) {
            change(Rib(q, n))
          }
        })
      }
    }
    Loft(h, upper) => {
      section_num(pair, l("Height", "高度"), h, fn(n) {
        change(Loft(n, upper))
      })
      section_choices(
        pair,
        l("Edit section", "编辑截面"),
        [l("Lower", "下截面"), l("Upper", "上截面")],
        if e.station > 0 {
          1
        } else {
          0
        },
        fn(i) {
          e.station = i
          e.active = 0
          e.render()
        },
      )
    }
    Turn(a, n) => {
      section_num(pair, l("Angle °", "角度 °"), a, fn(x) {
        if e.current().form is Turn(_, q) {
          change(Turn(x, q))
        }
      })
      section_num(pair, l("Facets", "分段数"), n.to_double(), fn(x) {
        if e.current().form is Turn(q, _) {
          change(
            Turn(
              q,
              if x >= 1 && x <= 256 && x.to_int().to_double() == x {
                x.to_int()
              } else {
                0
              },
            ),
          )
        }
      })
      el(
        e.fields,
        "small",
        l(
          "U is radius. V is height. Turn around U = 0.", "U 为半径，V 为高度，绕 U = 0 旋转。",
        ),
        "",
      )
      |> ignore
    }
    Rail(path) | SmoothSweep(path, _, _) | SmoothLoft(path) => {
      let loft = s.form is SmoothLoft(_)
      if s.form is SmoothSweep(_, twist, scale) {
        section_num(pair, l("Twist °", "扭转 °"), twist, fn(a) {
          if e.current().form is SmoothSweep(p, _, k) {
            change(SmoothSweep(p, a, k))
          }
        })
        section_num(pair, l("End scale", "末端比例"), scale, fn(k) {
          if e.current().form is SmoothSweep(p, a, _) {
            change(SmoothSweep(p, a, k))
          }
        })
      }
      let d = el(e.fields, "details", "", "geo-datum")
      if !(s.form is Rail(_)) {
        set(d, "open", v(true))
      }
      el(
        d,
        "summary",
        (if loft {
          l("Sections", "截面")
        } else {
          l("Sweep path", "扫掠路径")
        }) +
        " · " +
        path.length().to_string(),
        "",
      )
      |> ignore
      if loft {
        el(
          d,
          "small",
          l(
            "X and Y scale the sketch. Increase Z from 0 mm.", "X 和 Y 为草图缩放比例，Z 从 0 mm 逐层增加。",
          ),
          "",
        )
        |> ignore
      }
      for i, point in path {
        vector_inputs(
          d,
          "#" + (i + 1).to_string() + " ",
          point,
          skip=dest => loft && i == 0 && dest is OffsetZ,
          fn(q) {
            path[i] = q
            e.update({ ..e.current(), suggestion: None, })
          },
        )
      }
      let buttons = el(d, "div", "", "geo-buttons")
      button(
        buttons,
        if loft {
          l("Add section", "添加截面")
        } else {
          l("Add station", "添加路径点")
        },
        fn() {
          path.push(path[path.length() - 1].plus(vec(0, 0, 30)))
          e.update({ ..e.current(), suggestion: None, })
          e.render()
        },
      )
      |> ignore
      if path.length() > 2 {
        button(
          buttons,
          if loft {
            l("Remove last", "移除末段")
          } else {
            l("Remove last", "移除末点")
          },
          fn() {
            ignore(path.pop())
            e.update({ ..e.current(), suggestion: None, })
            e.render()
          },
        )
        |> ignore
      }
    }
  }
  if s.form is (SmoothLoft(_) | SmoothSweep(_, _, _)) {
    let loft = s.form is SmoothLoft(_)
    e.edit_assistant(
      if loft {
        "loft"
      } else {
        "sweep"
      },
      if loft {
        l("Ask AI to edit a section", "让 AI 修改截面")
      } else {
        l("Ask AI to edit the sweep", "让 AI 修改扫掠")
      },
      if loft {
        l(
          "Section 2 at 25 mm, scale X 1.3 and Y 1.2", "第 2 层高 25 mm，X 比例 1.3，Y 比例 1.2",
        )
      } else {
        l("Set twist to 20 degrees", "扭转角改为 20 度")
      },
      "/api/design/freeform",
      "moonmold.freeform-plan.v1",
      freeform_suggestion,
    )
    if s.offset == 0 {
      return
    }
  }
  if s.has_regions() || (s.derived() && s.offset == 0) {
    return
  }
  section_num(e.fields, l("Outline offset", "轮廓偏移"), s.offset, fn(
    offset,
  ) {
    e.update({ ..e.current(), offset, })
  })
}

///|
// Link only to earlier points. Closing a path can link the final point
// to its first without adding a cycle. Input is freshly traced and absolute.
fn align_path(nodes : Array[Knot], open : Bool) -> Unit {
  let n = nodes.length()
  for i in 1..<n {
    let k = n - i
    let p = nodes[k]
    let prev = nodes[k - 1]
    let close = !open && k == n - 1
    let u = if p.u == prev.u {
      prev.id
    } else if close && p.u == nodes[0].u {
      nodes[0].id
    } else {
      0
    }
    let v = if p.v == prev.v {
      prev.id
    } else if close && p.v == nodes[0].v {
      nodes[0].id
    } else {
      0
    }
    nodes[k] = {
      ..p,
      from_u: u,
      from_v: v,
      u: if u == 0 {
        p.u
      } else {
        0
      },
      v: if v == 0 {
        p.v
      } else {
        0
      },
    }
  }
}
