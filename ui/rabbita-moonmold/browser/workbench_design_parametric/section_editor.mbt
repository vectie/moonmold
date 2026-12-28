///|
fn SectionEditor::select_layer(e : SectionEditor, i : Int32) -> Unit {
  if e.tracing {
    return
  }
  e.index = i
  e.board = Board::new()
  e.active = 0
  e.bridge_end = false
  e.bridge_sketch = false
  e.station = 0
  e.guide = 0
  e.span = 1
  set(e.fields, "scrollTop", v(0))
  e.render()
}

///|
fn Section::title(s : Section) -> String {
  "g" +
  s.id.to_string() +
  " · " +
  (if s.reuse is Some(r) {
    combine_name(s.combine) + " · g" + r.sketch.to_string()
  } else {
    shape_op_name(s.form)
  })
}

///|
fn SectionEditor::render(e : SectionEditor) -> Unit {
  let scroll = scalar(e.fields, "scrollTop")
  call_void(e.history, "replaceChildren", [])
  for i, s in e.g.layers {
    let b = button(e.history, s.title(), fn() { e.select_layer(i) })
    call_void(b, "setAttribute", [
      v("aria-pressed"),
      v((i == e.index).to_string()),
    ])
    set(b, "disabled", v(e.tracing))
  }
  call_void(e.fields, "replaceChildren", [])
  e.surgery = None
  if e.current().form is Direct(edit) {
    e.face_fields(edit)
  } else if !e.tracing {
    e.shared_fields()
    if e.display_drawing() is Some(d) {
      e.board_fields(d)
    }
    e.form_fields()
    if !(e.current().form is Transition(_)) || e.bridge_sketch {
      e.drawing_entry()
      e.relation_fields()
    }
    e.plane_fields()
    let downstream = e.g.dependents(e.state, "g" + e.current().id.to_string())
    if !downstream.is_empty() {
      el(
        e.fields,
        "small",
        l("Used by ", "使用此特征的对象 ") + downstream.join(", "),
        "geo-uses",
      )
      |> ignore
    }
  }
  if !e.current().derived() &&
    (!(e.current().form is Transition(_)) || e.bridge_sketch) &&
    !e.current().has_regions() &&
    e.linked_section() is None {
    e.point_fields()
  }
  if !e.tracing && e.g.layers.length() > 1 && !(e.current().combine is New) {
    let b = button(e.fields, l("Remove operation", "移除操作"), fn() {
      ignore(e.g.layers.remove(e.index))
      e.select_layer((e.index - 1).max(0))
    })
    set(b, "className", v("ft-remove"))
  }
  set(e.fields, "scrollTop", v(scroll))
  e.refresh()
}

///|
fn SectionEditor::append(e : SectionEditor, mode : Combine) -> Unit {
  if e.tracing || e.g.layers.length() >= 24 {
    return
  }
  let s = e.current()
  let mut x = 0.0
  let mut y = 0.0
  let points = match e.compiler.values.get(s.id) {
    Some(hit) if hit.source == s => hit.ring
    _ => s.samples() catch { _ => [] }
  }
  if !points.is_empty() {
    for pt in points {
      x += pt.x
      y += pt.y
    }
    x = x / points.length().to_double()
    y = y / points.length().to_double()
  }
  let height = match s.form {
    Prism(h, _) | Loft(h, _) | Rib(h, _) => h
    _ => 0.0
  }
  let anchor = if s.form is Direct(_) &&
    !(e.compiler.values.get(s.id) is Some(v) && !v.datums.is_empty()) {
    "origin"
  } else {
    "g" + s.id.to_string() + (if height > 0 { ".end" } else { "" })
  }
  let item = {
    ..new_section(e.g.next, mode),
    anchor,
    shift: vec(0, 0, if mode is Add { -0.01 } else { -4 }),
    nodes: rectangle_nodes(snap(x - 5), snap(y - 4), 10, 8),
  }
  e.g.layers.push(item)
  e.g.next += 1
  e.select_layer(e.g.layers.length() - 1)
}

///|
fn section_editor(
  g : Geometry,
  def : V,
  submit : V,
  state : V,
  focus? : Int32,
) -> Unit {
  let peers = peer_table(state, g.id) catch { _ => Map([]) }
  let tree = support_tree(def) catch { _ => return }
  let seed = geometry_seed(def, tree) catch { _ => return }
  let dlg = el(
    prop(global_value("document"), "body"),
    "dialog",
    "",
    "design ft geo",
  )
  let title = l("Profile solid", "轮廓实体")
  set(dlg, "ariaLabel", v(title))
  let head = el(dlg, "div", "", "geo-head")
  el(head, "strong", title, "") |> ignore
  el(
    head,
    "small",
    (if exists(def) { text(def, "part") } else { l("New part", "新零件") }) +
    " · mm",
    "",
  )
  |> ignore
  let bar = el(dlg, "div", "", "ft-bar")
  let body = el(dlg, "div", "", "ft-main")
  let history = el(body, "div", "", "ft-history")
  let stage = el(body, "div", "", "ft-stage")
  let canvas = el(stage, "canvas", "", "")
  set(
    canvas,
    "ariaLabel",
    v(l("Section sketch in millimetres", "截面草图，单位毫米")),
  )
  let hint = el(stage, "p", "", "ft-hint")
  let fields = el(body, "div", "", "ft-form")
  let footer = el(dlg, "div", "", "ft-foot")
  button(footer, l("Cancel", "取消"), fn() { call_void(dlg, "close", []) })
  |> ignore
  let status = el(footer, "span", "", "")
  set(status, "role", v("status"))
  let draft = RepairDraft::new(state, g.id)
  let apply = button(footer, l("Preview solid", "预览实体"), fn() {
    call_void(dlg, "close", [])
    invoke(submit, [draft.actions(g)]) |> ignore
  })
  set(apply, "className", v("primary"))
  let e : SectionEditor = {
    bridge_end: false,
    bridge_sketch: false,
    bridge_edges: [],
    draft,
    surgery: None,
    contact: None,
    regions: [],
    board: Board::new(),
    hint,
    g,
    compiler: SectionCompiler::new(peers~),
    source_id: g.id,
    state,
    tree,
    seed,
    canvas,
    fields,
    history,
    additions: [],
    status,
    submit: apply,
    index: focus.unwrap_or(g.layers.length() - 1),
    active: 0,
    station: 0,
    guide: 0,
    guide_path: [],
    guide_delta: None,
    span: 1,
    tracing: false,
    grid: 0,
    backup: [],
    view: vec(0, 0, 0),
    dragging: false,
  }
  el(bar, "small", l("Add operation", "添加操作"), "") |> ignore
  for mode in [Add, Remove, Common] {
    e.additions.push(button(bar, combine_name(mode), fn() { e.append(mode) }))
  }
  e.bind()
  let resize = create("ResizeObserver", [v(fn() { e.paint() })])
  set(
    dlg,
    "onclose",
    v(fn() {
      call_void(resize, "disconnect", [])
      call_void(dlg, "remove", [])
    }),
  )
  call_void(dlg, "showModal", [])
  e.render()
  call_void(resize, "observe", [canvas])
}

///|
fn mount_geometry(
  rail : V,
  def : V,
  id : V,
  allowed : V,
  submit : V,
  hit : V,
  state : V,
) -> Unit {
  let existing = exists(def) && exists(prop(def, "geometry"))
  let b = button(
    rail,
    if existing {
      l("Edit profile", "编辑轮廓")
    } else {
      l("Profile solid", "轮廓实体")
    },
    fn() {
      if !truthy(invoke(allowed, [])) {
        return
      }
      let g = if existing {
        let existing_record = geometry_record(prop(def, "geometry")) catch {
          _ => return
        }
        { ..existing_record, id: string(id), }
      } else {
        let mut s = new_section(1, if exists(def) { Add } else { New })
        if exists(def) {
          let tree = support_tree(def) catch { _ => return }
          if tree is Some(t) {
            let side = picked_face(t.base, invoke(hit, []))
            let anchor = if side == "" { "+Z" } else { side }
            s = {
              ..s,
              anchor,
              nodes: rectangle_nodes(-5, -4, 10, 8),
              shift: vec(0, 0, -0.01),
            }
          }
        }
        {
          kind: "geometry",
          id: string(id),
          create: !exists(def),
          next: 2,
          layers: [s],
        }
      }
      section_editor(g, def, submit, state)
    },
  )
  call_void(b, "setAttribute", [v("data-geometry"), v("")])
  if exists(def) && !exists(prop(def, "assemblyLink")) {
    button(rail, l("Pick geometry", "选择几何"), fn() {
      if !truthy(invoke(allowed, [])) {
        return
      }
      let g : Geometry = if existing {
        let prior = geometry_record(prop(def, "geometry")) catch { _ => return }
        { ..prior, id: string(id), }
      } else {
        {
          kind: "geometry",
          id: string(id),
          create: false,
          next: 1,
          layers: [],
        }
      }
      let edits = model_steps(g, def, id, allowed, submit, state)
      pick_support(
        g.id,
        () => parsed(prop(def, "shape")),
        "",
        fn(key) {
          if !truthy(invoke(allowed, [])) {
            return
          }
          g.layers.push({
            ..new_section(g.next, Add),
            anchor: key,
            nodes: rectangle_nodes(-5, -4, 10, 8),
            shift: vec(0, 0, -0.01),
          })
          g.next += 1
          section_editor(g, def, submit, state)
        },
        hit=invoke(hit, []),
        consumers=tag => g.dependents(state, tag),
        direct=Some(fn(key, op) {
          if truthy(invoke(allowed, [])) {
            g.layers.push(direct_layer(g.next, key, op))
            g.next += 1
            section_editor(g, def, submit, state)
          }
        }),
        edits~,
        full=g.layers.length() >= 24,
      )
    })
    |> ignore
  }
}

///|
fn revise_geometry(rail : V, raw : V, def : V, submit : V, state : V) -> Unit {
  button(rail, l("Revise solid", "修改实体"), fn() {
    let g = geometry_record(raw) catch { _ => return }
    section_editor(g, def, submit, state)
  })
  |> ignore
}

///|
fn describe_geometry(block : V, raw : V) -> Unit {
  let g = geometry_record(raw) catch { _ => return }
  el(block, "strong", l("Profile solid", "轮廓实体") + " · " + g.id, "")
  |> ignore
  for s in g.layers {
    el(
      block,
      "p",
      s.title() +
      " · " +
      combine_name(s.combine) +
      " · " +
      anchor_label(s.anchor),
      "",
    )
    |> ignore
    if s.form is Direct(edit) {
      el(block, "small", edit_detail(edit), "") |> ignore
      if s.suggestion is Some(note) {
        el(block, "p", note.model + " · " + note.request, "") |> ignore
      }
      continue
    }
    let detail = match s.form {
      Direct(_) => continue
      Prism(h, _) if s.reuse is Some(r) =>
        r.selected.length().to_string() +
        l(" regions from g", " 个区域，源草图 g") +
        r.sketch.to_string() +
        " · " +
        (if s.links is Some(links) {
          links.description()
        } else {
          h.to_string() + " mm"
        })
      Prism(h, _) if s.drawing is Some(d) =>
        d.plan.entities.length().to_string() +
        l(" curves · ", " 条曲线 · ") +
        d.plan.rules.length().to_string() +
        l(" constraints · ", " 个约束 · ") +
        d.selected.length().to_string() +
        l(" regions · ", " 个区域 · ") +
        (if s.links is Some(r) {
          r.description()
        } else {
          h.to_string() + " mm"
        })
      Prism(_, _) if s.links is Some(r) => r.description()
      Prism(h, a) => h.to_string() + " mm · " + a.to_string() + "°"
      Turn(a, n) =>
        a.to_string() + "° · " + n.to_string() + l(" facets", " 段")
      Rail(path) =>
        path.length().to_string() + l(" path points", " 个路径点")
      SmoothSweep(path, twist, scale) =>
        path.length().to_string() +
        l(" path points · ", " 个路径点 · ") +
        twist.to_string() +
        "° · ×" +
        scale.to_string()
      SmoothLoft(stations) =>
        stations.length().to_string() + l(" sections", " 个截面")
      PathLoft(rows, _, path) =>
        (rows.length() + 1).to_string() +
        l(" sections · ", " 个截面 · ") +
        path.points.length().to_string() +
        l(" path points · ", " 个路径点 · ") +
        path.twist.to_string() +
        "°"
      GuidedLoft(rows, bends) =>
        (rows.length() + 1).to_string() +
        l(" sections · ", " 个截面 · ") +
        bends.length().to_string() +
        (if bends.length() == 1 {
          l(" guide offset", " 处导线偏移")
        } else {
          l(" guide offsets", " 处导线偏移")
        })
      HeightGrid(_, _, _) =>
        l("3 sections · 3 guides", "3 个截面 · 3 条导线")
      Transition(spec) =>
        "G" +
        spec.first.join.order.to_string() +
        " → G" +
        spec.last.join.order.to_string() +
        " · " +
        spec.thickness.to_string() +
        " mm"
      Panel(_, _, _, p) | Sleeve(_, p) =>
        p.thickness.to_string() +
        " mm · " +
        p.loops.filter(w => !w.restored).length().to_string() +
        l(" active trims", " 个有效裁剪环")
      Loft(h, _) => h.to_string() + " mm"
      Rib(h, w) => h.to_string() + " × " + w.to_string() + " mm"
    }
    el(
      block,
      "small",
      (if s.derived() || s.reuse is Some(_) {
        ""
      } else {
        s.nodes.length().to_string() + l(" vertices · ", " 个顶点 · ")
      }) +
      detail +
      " · " +
      l("offset ", "偏移 ") +
      s.offset.to_string(),
      "",
    )
    |> ignore
  }
}
