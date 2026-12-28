///|
priv struct SectionEditor {
  mut bridge_end : Bool
  mut bridge_sketch : Bool
  mut bridge_edges : Array[(Bool, String, Int32, Array[V3])]
  draft : RepairDraft
  mut surgery : FaceView?
  mut contact : GridContact?
  mut regions : Array[RegionMark]
  mut board : Board
  hint : V
  state : V
  mut source_id : String
  g : Geometry
  compiler : SectionCompiler
  tree : Tree?
  seed : Json?
  canvas : V
  fields : V
  history : V
  additions : Array[V]
  status : V
  submit : V
  mut index : Int32
  mut active : Int32
  mut station : Int32
  mut guide : Int32
  mut guide_path : Array[V3]
  mut guide_delta : V3?
  mut span : Int32
  mut backup : Array[Knot]
  mut tracing : Bool
  mut grid : Int32
  mut view : V3
  mut dragging : Bool
}

///|
fn SectionEditor::current(e : SectionEditor) -> Section {
  e.g.layers[e.index]
}

///|
fn SectionEditor::nodes(e : SectionEditor) -> Array[Knot] {
  if e.station > 0 && e.current().form is Loft(_, top) {
    top
  } else if e.station > 0 &&
    e.current().form.loft_data() is Some((rows, _)) &&
    rows.get(e.station - 1) is Some(row) {
    row.nodes
  } else {
    e.current().nodes
  }
}

///|
fn SectionEditor::position(e : SectionEditor, p : V3) -> V3 {
  vec(e.view.x + p.x * e.view.z, e.view.y - p.y * e.view.z, 0)
}

///|
fn SectionEditor::paint(e : SectionEditor) -> Unit {
  let c = e.canvas
  if e.current().form is Direct(_) {
    if e.surgery is Some(v) {
      v.live.draw()
    } else {
      set(c, "width", v(1))
    }
    return
  }
  let w = scalar(c, "clientWidth")
  let h = scalar(c, "clientHeight")
  if w < 24 || h < 24 {
    return
  }
  let ctx = call(c, "getContext", [v("2d")])
  let ratio = @host.number(global_value("devicePixelRatio")).min(2.0)
  set(c, "width", v((w * ratio).floor()))
  set(c, "height", v((h * ratio).floor()))
  call_void(ctx, "setTransform", [v(ratio), v(0), v(0), v(ratio), v(0), v(0)])
  let s = e.current()
  if s.form is Transition(spec) && !e.bridge_sketch {
    set(
      c,
      "ariaLabel",
      v(l("Transition and trim edges", "过渡面和裁剪边")),
    )
    e.paint_transition(ctx, w, h, spec)
    return
  }
  set(
    c,
    "ariaLabel",
    v(l("Section sketch in millimetres", "截面草图，单位毫米")),
  )
  if e.display_drawing() is Some(d) {
    e.paint_drawing(ctx, w, h, d)
    return
  }
  if s.reuse is Some(_) {
    return
  }
  let (raw, outline, ghost) = if s.form.loft_data() is Some((rows, _)) {
    let base = s.samples() catch { _ => [] }
    let selected = if e.station == 0 { 0 } else { e.station - 1 }
    let other = if rows.get(selected) is Some(row) {
      if row.sketch is Some(id) {
        if e.g.layers.search_by(p => p.id == id) is Some(j) &&
          j < e.index &&
          e.compiler.values.get(id) is Some(hit) &&
          hit.source == e.g.layers[j] {
          hit.ring
        } else {
          []
        }
      } else {
        contour(row.nodes) catch {
          _ => []
        }
      }
    } else {
      []
    }
    let active = if e.linked_section() is Some(_) {
      []
    } else {
      e.edit_points() catch {
        _ => e.nodes().map(p => vec(p.u, p.v, 0))
      }
    }
    if e.station == 0 {
      (active, base, other)
    } else {
      (active, other, base)
    }
  } else if e.compiler.values.get(s.id) is Some(hit) &&
    s == hit.source &&
    !e.tracing {
    if e.station > 0 {
      (e.edit_points() catch { _ => [] }, hit.upper, hit.ring)
    } else {
      (hit.solution.points, hit.ring, hit.upper)
    }
  } else {
    if s.derived() {
      call_void(ctx, "clearRect", [v(0), v(0), v(w), v(h)])
      return
    }
    let raw = e.edit_points() catch {
      _ => e.nodes().map(p => vec(p.u, p.v, 0))
    }
    let ring = if e.tracing && e.station == 0 {
      []
    } else if e.station > 0 {
      s.samples() catch {
        _ => []
      }
    } else {
      s.samples(resolved=raw) catch {
        _ => []
      }
    }
    let upper = if s.form is Loft(_, top) {
      parallel_curve(contour(top), s.offset) catch {
        _ => []
      }
    } else {
      []
    }
    if e.station > 0 {
      (raw, upper, ring)
    } else {
      (raw, ring, upper)
    }
  }
  if !e.dragging && (!e.tracing || e.view.z == 0) {
    let mut x0 = 0.0
    let mut y0 = 0.0
    let mut x1 = 1.0
    let mut y1 = 1.0
    if e.tracing {
      x0 = -10
      y0 = -10
      x1 = 70
      y1 = 50
    }
    for pt in raw + outline + ghost + e.guide_path {
      if pt.valid() {
        x0 = x0.min(pt.x)
        x1 = x1.max(pt.x)
        y0 = y0.min(pt.y)
        y1 = y1.max(pt.y)
      }
    }
    let k = ((w - 84).max(1) / (x1 - x0)).min((h - 84).max(1) / (y1 - y0))
    e.view = vec((w - (x1 + x0) * k) / 2, (h + (y1 + y0) * k) / 2, k)
  }
  fn line(x : Double, y : Double, u : Double, t : Double, color : String) {
    set(ctx, "strokeStyle", v(color))
    call_void(ctx, "beginPath", [])
    call_void(ctx, "moveTo", [v(x), v(y)])
    call_void(ctx, "lineTo", [v(u), v(t)])
    call_void(ctx, "stroke", [])
  }
  let scale = e.view.z
  let mut pitch = 1.0
  while pitch * scale < 15 {
    pitch *= 10
  }
  while pitch * scale > 110 {
    pitch /= 5
  }
  let px = pitch * scale
  let mut col = e.view.x - (e.view.x / px).floor() * px
  while col < w {
    line(col, 0, col, h, "#1b2833")
    col += px
  }
  let mut row = e.view.y - (e.view.y / px).floor() * px
  while row < h {
    line(0, row, w, row, "#1b2833")
    row += px
  }
  line(0, e.view.y, w, e.view.y, "#5d7883")
  line(
    e.view.x,
    0,
    e.view.x,
    h,
    if s.form is Turn(_, _) {
      "#efbe6a"
    } else {
      "#5d7883"
    },
  )
  fn trace(points : Array[V3], color : String, fill : Bool, closed : Bool) {
    call_void(ctx, "beginPath", [])
    for i, pt in points {
      let p = e.position(pt)
      call_void(ctx, if i == 0 { "moveTo" } else { "lineTo" }, [v(p.x), v(p.y)])
    }
    if closed {
      call_void(ctx, "closePath", [])
    }
    if fill {
      set(ctx, "fillStyle", v("rgba(104,197,178,0.15)"))
      call_void(ctx, "fill", [])
    }
    set(ctx, "strokeStyle", v(color))
    call_void(ctx, "stroke", [])
  }
  call_void(ctx, "setLineDash", [sequence([v(5), v(4)])])
  trace(raw, "#617b8a", false, !e.tracing && !(s.form is Rib(_, _)))
  trace(ghost, "#e8b764", false, true)
  call_void(ctx, "setLineDash", [sequence([])])
  set(ctx, "lineWidth", v(2))
  if !e.tracing {
    trace(outline, "#9adcc9", true, true)
    if e.contact is Some(scan) && !scan.overlap.is_empty() {
      call_void(ctx, "setLineDash", [sequence([v(5), v(4)])])
      trace(scan.overlap, "#9adcc9", true, true)
      call_void(ctx, "setLineDash", [sequence([])])
    }
    if !e.guide_path.is_empty() {
      trace(e.guide_path, "#f9c578", false, false)
      let p = e.position(
        e.guide_path[8].plus(e.guide_delta.unwrap_or(vec(0, 0, 0))),
      )
      if e.guide_delta is Some(_) {
        let from = e.position(e.guide_path[8])
        line(from.x, from.y, p.x, p.y, "#f9c578")
      }
      set(ctx, "fillStyle", v("#f9c578"))
      call_void(ctx, "fillRect", [v(p.x - 5), v(p.y - 5), v(10), v(10)])
    }
    if e.compiler.values.get(s.id) is Some(value) && value.source == s {
      for ring in value.voids {
        trace(ring, "#9adcc9", false, true)
      }
    }
  }
  if !e.tracing &&
    raw.length() > 1 &&
    e.active < raw.length() &&
    !(s.form is Rib(_, _) && e.active + 1 == raw.length()) &&
    e.nodes()[e.active].edge is Line {
    let a = e.position(raw[e.active])
    let b = e.position(raw[(e.active + 1) % raw.length()])
    call_void(ctx, "setLineDash", [sequence([v(4), v(5)])])
    line(a.x, a.y, b.x, b.y, "#f9c578")
    call_void(ctx, "setLineDash", [sequence([])])
  }
  set(ctx, "font", v("12px ui-monospace, monospace"))
  e.paint_regions(ctx, raw)
  if !e.tracing &&
    s.form.grid_data() is Some((z, u, t)) &&
    z.length() == 9 &&
    grid_marks(raw, u, t) is Some(points) {
    let marks = points.map(q => e.position(q))
    for (i, j) in [(1, 7), (3, 5)] {
      line(marks[i].x, marks[i].y, marks[j].x, marks[j].y, "#68aeae")
    }
    for i, p in marks {
      let middle = i == 4
      if i % 2 == 1 || middle {
        call_void(ctx, "beginPath", [])
        call_void(ctx, "arc", [
          v(p.x),
          v(p.y),
          v(if middle { 7 } else { 4 }),
          v(0),
          v(2.0 * @math.PI),
        ])
        set(ctx, "fillStyle", v(if middle { "#f9c578" } else { "#83d6c1" }))
        call_void(ctx, "fill", [])
      }
      set(ctx, "fillStyle", v(if middle { "#f9c578" } else { "#c5e8e0" }))
      let text = snap(z[i]).to_string()
      let shift = if i % 3 == 2 {
        -9.0 - text.length().to_double() * 7.3
      } else {
        10.0
      }
      call_void(ctx, "fillText", [v(text), v(p.x + shift), v(p.y + 19.0)])
    }
  }
  if !e.tracing &&
    s.form.panel_spec() is Some(spec) &&
    s.form.panel_marks(raw) is Some(points) {
    e.draw_panel(ctx, spec, points)
  }
  if e.contact is Some(scan) {
    call_void(ctx, "save", [])
    set(ctx, "lineWidth", v(2.5))
    for path in scan.curves {
      trace(path, "#ffb66c", false, false)
    }
    for q in scan.points {
      let p = e.position(q)
      call_void(ctx, "beginPath", [])
      call_void(ctx, "arc", [v(p.x), v(p.y), v(11), v(0), v(2.0 * @math.PI)])
      set(ctx, "strokeStyle", v("#ffe2a0"))
      call_void(ctx, "stroke", [])
    }
    call_void(ctx, "restore", [])
  }
  set(ctx, "fillStyle", v("#b4c7cd"))
  call_void(ctx, "fillText", [
    v(l("Grid ", "网格 ") + pitch.to_string() + " mm"),
    v(12),
    v(20),
  ])
  for i, q in raw {
    let p = e.position(q)
    let color = if i == e.active { "#f9c578" } else { "#c5e8e0" }
    set(ctx, "fillStyle", v(color))
    set(ctx, "strokeStyle", v("#0c141b"))
    call_void(ctx, "beginPath", [])
    call_void(ctx, "arc", [
      v(p.x),
      v(p.y),
      v(if i == e.active { 7 } else { 5 }),
      v(0),
      v(2.0 * @math.PI),
    ])
    call_void(ctx, "fill", [])
    call_void(ctx, "stroke", [])
    call_void(ctx, "fillText", [
      v("P" + e.nodes()[i].id.to_string()),
      v(p.x + 8),
      v(p.y - 8),
    ])
  }
}

///|
fn SectionEditor::refresh(e : SectionEditor) -> Unit {
  if e.current().form.panel_spec() is Some(_) {
    let result = call(e.fields, "querySelector", [v(".sheet-result")])
    if exists(result) {
      call_void(result, "replaceChildren", [])
    }
  }
  e.regions = []
  let regions = call(e.fields, "querySelector", [v(".sheet-regions")])
  if exists(regions) {
    call_void(regions, "replaceChildren", [])
  }
  if e.contact is Some(scan) {
    set(scan.output, "textContent", v(""))
    e.contact = None
  }
  e.draft.first = None
  let problem = if e.tracing {
    if e.nodes().length() >= 96 {
      l(
        "96 points. Finish the path or undo a point.", "已达 96 点，请结束绘制或撤销上一点。",
      )
    } else {
      l(
        "Tap to place points, then finish the path.", "点击放置点，然后结束绘制。",
      )
    }
  } else {
    try e.review_geometry() catch {
      err => message(err)
    } noraise {
      _ => {
        let trace = prop(e.canvas, "dataset")
        set(trace, "sampled", v(e.compiler.sampled))
        set(trace, "lowered", v(e.compiler.lowered))
        set(trace, "placed", v(e.compiler.placed))
        ""
      }
    }
  }
  for b in e.additions {
    set(b, "disabled", v(e.tracing || e.g.layers.length() >= 24))
  }
  set(e.submit, "disabled", v(problem != ""))
  e.repair_notice()
  let label = if e.display_drawing() is Some(d) {
    e.drawing_status(d, problem)
  } else if problem == "" &&
    e.current().system is Some(_) &&
    e.station == 0 &&
    e.compiler.values.get(e.current().id) is Some(value) {
    let p = value.solution.points[e.active]
    let extra = if value.solution.redundant.is_empty() {
      ""
    } else {
      l(" · Redundant ", " · 冗余 ") +
      value.solution.redundant.map(i => "#" + i.to_string()).join(", ")
    }
    vertex_name(e.nodes()[e.active].id) +
    " (" +
    snap(p.x).to_string() +
    ", " +
    snap(p.y).to_string() +
    ") · " +
    l("DOF ", "自由度 ") +
    value.solution.freedom.to_string() +
    extra
  } else {
    problem
  }
  set(
    e.status,
    "textContent",
    v(if e.draft.first is Some(pick) && !pick.recovered { "" } else { label }),
  )
  set(e.status, "className", v(if problem == "" { "geo-solved" } else { "" }))
  e.guide_path = []
  if e.current().form.loft_data() is Some(_) {
    e.show_guide(problem == "")
  }
  if e.current().suggestion is None {
    let receipt = call(e.fields, "querySelector", [v(".direct-note")])
    if exists(receipt) {
      call_void(receipt, "remove", [])
    }
  }
  let hint = if e.current().form is Direct(op) {
    e.face_preview(problem)
    match op {
      Offset(_) | Diameter(_) | Move(_) =>
        l(
          "Drag the highlighted face to adjust it. Drag elsewhere to orbit.", "拖动高亮面调整尺寸或位置，拖动其他位置旋转视图。",
        )
      _ =>
        l(
          "Drag to orbit. Change the edit in the inspector.", "拖动旋转视图，在属性栏修改操作。",
        )
    }
  } else if e.current().form is Transition(_) && !e.bridge_sketch {
    l(
      "Tap an edge to use it. Only the transition receives thickness.", "点选边作为接缝。仅过渡面会加厚。",
    )
  } else if e.linked_section() is Some(k) {
    l("Edit the outline in g", "请在源草图中修改轮廓 g") +
    k.to_string()
  } else if !e.guide_path.is_empty() {
    l(
      "Drag a vertex or the square guide handle. Enter exact offsets in the inspector.",
      "拖动顶点或方形导线手柄，也可在属性中输入精确偏移。",
    )
  } else if !e.regions.is_empty() && e.current().combine is Selective(_) {
    l(
      "Tap a label to keep or cut. Check the depth in the list.", "点标签保留或切除，在列表中核对深度。",
    )
  } else if !e.regions.is_empty() {
    l(
      "Tap a label to switch surfaces. Drag the centre to change height.", "点标签切换曲面，拖动中心点调节高度。",
    )
  } else if e.current().has_regions() {
    e.board.hint()
  } else if e.current().derived() {
    l("Edit the profile in Relations.", "在「关联」中编辑轮廓。")
  } else {
    l(
      "Select or drag a point. Use the inspector for exact dimensions.", "点选或拖动顶点，可在属性中精确输入尺寸。",
    )
  }
  set(e.hint, "textContent", v(hint))
  let report = call(e.fields, "querySelector", [v(".geo-linked-output")])
  if exists(report) {
    let answer = if problem == "" &&
      e.compiler.values.get(e.current().id) is Some(hit) &&
      hit.extent is Some((lo, hi)) {
      let p = hit.frame.origin
      let values = hit.dimensions
        .map(pair => pair.0.label() + " " + snap(pair.1).to_string() + " mm · ")
        .join("")
      values +
      l("Local Z", "局部 Z") +
      "  " +
      snap(lo).to_string() +
      " … " +
      snap(hi).to_string() +
      " mm · " +
      l("Origin ", "原点 ") +
      [p.x, p.y, p.z].map(t => snap(t).to_string()).join(", ")
    } else {
      ""
    }
    set(report, "textContent", v(answer))
  }
  e.paint()
}

///|
fn SectionEditor::selected_bend(
  e : SectionEditor,
  bends : Array[GuideBend],
) -> GuideBend {
  match bends.search_by(b => b.vertex == e.guide && b.span == e.span) {
    Some(i) => bends[i]
    None => { vertex: e.guide, span: e.span, dx: 0, dy: 0, }
  }
}

///|
fn SectionEditor::bind(e : SectionEditor) -> Unit {
  let c = e.canvas
  let mut down = vec(0, 0, 0)
  let mut original = knot(1, 0, 0)
  let mut height_drag : Section? = None
  let mut loop_drag : LoopDrag? = None
  set(
    c,
    "onpointerdown",
    v(fn(event : V) {
      if e.current().form is Transition(_) && !e.bridge_sketch {
        e.pick_trim(scalar(event, "offsetX"), scalar(event, "offsetY"))
        return
      }
      if e.surgery is Some(state) {
        state.begin(e, event)
        return
      }
      if e.view.z <= 0 || e.current().derived() {
        return
      }
      let x = scalar(event, "offsetX")
      let y = scalar(event, "offsetY")
      for mark in e.regions {
        let p = mark.screen
        if (p.x - x).abs() < 23 && (p.y - y).abs() < 15 {
          (mark.tap)()
          return
        }
      }
      let nodes = e.nodes()
      if !e.guide_path.is_empty() {
        let cursor = vec(x, y, 0)
        let d = e.position(e.guide_path[8]).minus(cursor).norm()
        // Prefer the sketch vertex when the projected handles overlap.
        if d < 16 &&
          (
            e.linked_section() is Some(_) ||
            !(e.edit_points() catch { _ => [] }).any(p => {
              e.position(p).minus(cursor).norm() <= d + 1
            })
          ) {
          down = cursor
          e.guide_delta = Some(vec(0, 0, 0))
          e.dragging = true
          call_void(c, "setPointerCapture", [prop(event, "pointerId")])
          return
        }
      }
      if e.linked_section() is Some(_) {
        return
      }
      if e.current().has_regions() && e.board.tool != 1 {
        e.plot_click(x, y)
        return
      }
      if e.tracing {
        if nodes.length() >= 96 {
          return
        }
        fn coordinate(d : Double) -> Double {
          let n = d / e.view.z
          match e.grid {
            0 => (n + 0.5).floor()
            1 => (n * 10 + 0.5).floor() / 10
            _ => snap(n)
          }
        }
        let p = knot(
          e.fresh_id(),
          coordinate(x - e.view.x),
          coordinate(e.view.y - y),
        )
        nodes.push(p)
        e.active = nodes.length() - 1
        e.render()
        return
      }
      let raw = e.edit_points() catch { _ => return }
      let op = e.current().form
      if op.panel_spec() is Some(spec) && op.panel_marks(raw) is Some(points) {
        let scale = points[8].minus(points[0]).times(e.view.z)
        let mut best = 16.0
        for i, w in spec.loops {
          if w.restored {
            continue
          }
          for j, p in w.curve.handles() {
            let d = e
              .position(panel_point(points, op.handle(p)))
              .minus(vec(x, y, 0))
              .norm()
            if d < best {
              best = d
              loop_drag = Some({
                start: e.current(),
                index: i,
                point: j,
                scale,
              })
            }
          }
        }
        if loop_drag is Some(_) {
          down = vec(x, y, 0)
          call_void(c, "setPointerCapture", [prop(event, "pointerId")])
          return
        }
      }
      if e.current().form.grid_data() is Some((z, u, t)) &&
        z.length() == 9 &&
        grid_marks(raw, u, t) is Some(points) &&
        e.position(points[4]).minus(vec(x, y, 0)).norm() < 18 {
        height_drag = Some(e.current())
        down = vec(x, y, 0)
        call_void(c, "setPointerCapture", [prop(event, "pointerId")])
        return
      }
      let mut best = 22.0
      let mut found = -1
      for i, pt in raw {
        let d = e.position(pt).minus(vec(x, y, 0)).norm()
        if d < best {
          found = i
          best = d
        }
      }
      if found < 0 {
        if e.current().drawing is Some(_) {
          e.pick_sketch_curve(x, y)
        }
        return
      }
      e.active = found
      if e.current().drawing is Some(_) {
        e.board.undo.push(e.current().freeze())
        e.board.tab = 1
      }
      e.dragging = true
      down = vec(x, y, 0)
      original = nodes[found]
      call_void(c, "setPointerCapture", [prop(event, "pointerId")])
      e.render()
    }),
  )
  set(
    c,
    "onpointermove",
    v(fn(event : V) {
      if e.surgery is Some(state) {
        state.drag(e, event)
        return
      }
      if loop_drag is Some(d) {
        e.g.layers[e.index] = d.shift(
          scalar(event, "offsetX") - down.x,
          scalar(event, "offsetY") - down.y,
        )
        e.paint()
        return
      }
      if height_drag is Some(start) && start.form.grid_data() is Some((z, u, t)) {
        let h = z.copy()
        h[4] = snap(
          (z[4] + (down.y - scalar(event, "offsetY")) / e.view.z).clamp(
            min=0.01,
            max=10000,
          ),
        )
        e.g.layers[e.index] = {
          ..start,
          form: start.form.grid_edit(h, u, t),
          suggestion: None,
        }
        e.paint()
        return
      }
      if !e.dragging {
        return
      }
      let dx = scalar(event, "offsetX") - down.x
      let dy = scalar(event, "offsetY") - down.y
      if e.guide_delta is Some(_) {
        e.guide_delta = Some(vec(snap(dx / e.view.z), snap(-dy / e.view.z), 0))
        e.paint()
        return
      }
      if dx.abs() + dy.abs() < 1 {
        return
      }
      e.nodes()[e.active] = {
        ..original,
        u: if e.current().driven(PointU(original.id)) {
          original.u
        } else {
          snap(original.u + dx / e.view.z)
        },
        v: if e.current().driven(PointV(original.id)) {
          original.v
        } else {
          snap(original.v - dy / e.view.z)
        },
      }
      if e.current().drawing is Some(_) {
        e.refresh()
      } else {
        e.paint()
      }
    }),
  )
  fn finish() {
    if e.guide_delta is Some(delta) {
      e.guide_delta = None
      e.dragging = false
      let s = e.current()
      if delta.norm() > 0 && s.form.loft_data() is Some((rows, bends)) {
        let b = e.selected_bend(bends)
        let next = { ..b, dx: snap(b.dx + delta.x), dy: snap(b.dy + delta.y), }
        e.g.layers[e.index] = {
          ..s,
          form: s.form.with_loft(rows, replace_bend(bends, next)),
          suggestion: None,
        }
      }
      e.render()
      return
    }
    if height_drag is Some(_) || loop_drag is Some(_) {
      loop_drag = None
      height_drag = None
      e.render()
      return
    }
    if e.surgery is Some(state) {
      state.dragging = None
      return
    }
    if e.dragging {
      e.dragging = false
      e.render()
    }
  }
  set(c, "onpointerup", v(finish))
  set(
    c,
    "onpointercancel",
    v(fn() {
      if e.guide_delta is Some(_) {
        e.guide_delta = Some(vec(0, 0, 0))
        finish()
        return
      }
      if loop_drag is Some(d) {
        e.g.layers[e.index] = d.start
        finish()
        return
      }
      if height_drag is Some(start) {
        e.g.layers[e.index] = start
        finish()
        return
      }
      if e.surgery is Some(state) && state.dragging is Some(start) {
        state.dragging = None
        e.g.layers[e.index] = start.layer
        e.render()
        return
      }
      if e.dragging {
        e.nodes()[e.active] = original
      }
      finish()
    }),
  )
}

///|
fn SectionEditor::edit_points(e : SectionEditor) -> Array[V3] raise {
  if e.station > 0 || e.tracing {
    return resolve_knots(e.nodes())
  }
  let s = e.current()
  if s.drawing is Some(_) {
    if e.view_sketch() is Some(view) {
      return view.layout.points.map(local_vec)
    }
    return s.nodes.map(p => vec(p.u, p.v, 0))
  }
  if s.links is Some(_) &&
    e.compiler.values.get(s.id) is Some(hit) &&
    hit.source == s {
    return hit.solution.points
  }
  e.current().solve_profile().points
}
