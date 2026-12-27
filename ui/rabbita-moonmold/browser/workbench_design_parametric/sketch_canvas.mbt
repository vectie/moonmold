///|
fn Board::hint(b : Board) -> String {
  match b.tool {
    0 =>
      l(
        "Select material inside a region. Tap again to remove it.", "点选封闭区域以保留材料，再点一次取消。",
      )
    1 =>
      l(
        "Select or drag a point. Released coordinates follow their constraints.",
        "选择或拖动点。已释放的坐标由约束求解。",
      )
    3 =>
      l(
        "Pick the centre, then a point on the circle.", "先选圆心，再选圆上一点。",
      )
    5 =>
      l(
        "Pick the start, two controls and the end.", "依次选择起点、两个控制点和终点。",
      )
    6 =>
      l(
        "Pick the centre and a corner of the bounding box.", "选择中心与外框的一角。",
      )
    7 =>
      l(
        "Place a point for a construction or constraint.", "放置用于辅助构造或约束的点。",
      )
    _ =>
      l(
        "Pick two endpoints. Snap to a point to share it.", "选择两个端点。吸附到已有点即可共用。",
      )
  }
}

///|
fn SectionEditor::drawing_status(
  e : SectionEditor,
  d : Drawing,
  problem : String,
) -> String {
  let view = e.view_sketch()
  e.cell_fields(d, view)
  if view is Some(hit) {
    if hit.layout.points.get(e.active) is Some(pt) {
      for (name, n) in [("U", pt.x), ("V", pt.y)] {
        let node = call(e.fields, "querySelector", [v(".sketch-" + name)])
        if exists(node) {
          set(node, "textContent", v(name + " " + snap(n).to_string()))
        }
      }
    }
    let size = call(e.fields, "querySelector", [v(".sketch-size")])
    if exists(size) &&
      hit.layout.entities.get(e.board.entity) is Some(ent) &&
      ent.shape is (Circle(_, n) | Arc(_, _, n)) {
      set(size, "textContent", v(snap(n).to_string() + " mm"))
    }
  }
  let out = call(e.fields, "querySelector", [v(".sketch-report")])
  if exists(out) {
    let info = match view {
      Some(board) => {
        let mut area = 0.0
        let mut count = 0
        for c in board.cells {
          if d.selected.contains(c.key) {
            area += c.area_mm2
            count += 1
          }
        }
        count.to_string() +
        " / " +
        board.cells.length().to_string() +
        l(" regions", " 个区域") +
        " · " +
        snap(area).to_string() +
        " mm²"
      }
      None => l("Unresolved sketch", "草图未求解")
    }
    set(out, "textContent", v(info))
  }
  if problem != "" {
    return problem
  }
  guard view is Some(hit) else { return "" }
  let q = hit.layout
  let extra = if q.redundant.is_empty() {
    ""
  } else {
    l(" · Redundant ", " · 冗余 ") +
    q.redundant.map(i => "#" + i.to_string()).join(", ")
  }
  l("DOF ", "自由度 ") + q.freedom.to_string() + extra
}

///|
fn SectionEditor::paint_drawing(
  e : SectionEditor,
  ctx : V,
  w : Double,
  h : Double,
  d : Drawing,
) -> Unit {
  let view = e.view_sketch()
  let points = match view {
    Some(hit) => hit.layout.points.map(local_vec)
    None => e.current().nodes.map(p => vec(p.u, p.v, 0))
  }
  let traces : Array[(Int32, Array[V3])] = []
  if view is Some(hit) {
    for (id, c) in hit.layout.curves {
      traces.push((id, plot_curve(c) + [local_vec(c.at(1))]))
    }
  }
  if e.view.z <= 0 || (!e.dragging && e.board.pending.is_empty()) {
    let mut x0 = 0.0
    let mut y0 = 0.0
    let mut x1 = 1.0
    let mut y1 = 1.0
    fn expand_bounds(p : V3) {
      if p.valid() {
        x0 = x0.min(p.x)
        y0 = y0.min(p.y)
        x1 = x1.max(p.x)
        y1 = y1.max(p.y)
      }
    }
    for q in points {
      expand_bounds(q)
    }
    for (_, line) in traces {
      for p in line {
        expand_bounds(p)
      }
    }
    if e.board.tool >= 2 || points.is_empty() {
      expand_bounds(vec(-10, -10, 0))
      expand_bounds(vec(80, 50, 0))
    }
    let k = ((w - 72).max(1) / (x1 - x0)).min((h - 72).max(1) / (y1 - y0))
    e.view = vec((w - (x0 + x1) * k) / 2, (h + (y0 + y1) * k) / 2, k)
  }
  fn path(pts : Array[V3], closed : Bool) {
    for i, p in pts {
      let at = e.position(p)
      call_void(ctx, if i == 0 { "moveTo" } else { "lineTo" }, [
        v(at.x),
        v(at.y),
      ])
    }
    if closed {
      call_void(ctx, "closePath", [])
    }
  }
  fn stroke(color : String) {
    set(ctx, "strokeStyle", v(color))
    call_void(ctx, "stroke", [])
  }
  let mut grid = 1.0
  while grid * e.view.z < 19 {
    grid *= 5
  }
  let step = grid * e.view.z
  fn grid_line(x : Double, y : Double, u : Double, t : Double, axis : Bool) {
    call_void(ctx, "beginPath", [])
    call_void(ctx, "moveTo", [v(x), v(y)])
    call_void(ctx, "lineTo", [v(u), v(t)])
    stroke(if axis { "#506977" } else { "#1b2b36" })
  }
  for x = e.view.x - (e.view.x / step).floor() * step; x < w; x = x + step {
    grid_line(x, 0, x, h, false)
  }
  for y = e.view.y - (e.view.y / step).floor() * step; y < h; y = y + step {
    grid_line(0, y, w, y, false)
  }
  grid_line(0, e.view.y, w, e.view.y, true)
  grid_line(e.view.x, 0, e.view.x, h, true)
  if view is Some(hit) {
    for c in hit.cells {
      call_void(ctx, "beginPath", [])
      for wire in c.loops {
        path(plot_wire(wire), true)
      }
      set(
        ctx,
        "fillStyle",
        v(if d.selected.contains(c.key) { "#357a706e" } else { "#6d899113" }),
      )
      call_void(ctx, "fill", [v("evenodd")])
    }
  }
  for (id, line) in traces {
    let aux = d.plan.entities.any(g => g.id == id && g.construction)
    let chosen = e.board.tab == 1 &&
      d.plan.entities.get(e.board.entity) is Some(ent) &&
      ent.id == id
    call_void(ctx, "beginPath", [])
    if aux {
      call_void(ctx, "setLineDash", [sequence([v(6), v(5)])])
    }
    set(ctx, "lineWidth", v(if chosen { 2.5 } else { 1.6 }))
    path(line, false)
    stroke(if chosen { "#ffbd68" } else if aux { "#8b9db0" } else { "#9adcc9" })
    if aux {
      call_void(ctx, "setLineDash", [sequence([])])
    }
  }
  let pending = e.board.pending
  set(ctx, "font", v("12px ui-monospace, monospace"))
  set(ctx, "fillStyle", v("#abbdca"))
  call_void(ctx, "fillText", [
    v(l("Grid ", "网格 ") + grid.to_string() + " mm"),
    v(12),
    v(20),
  ])
  for i, p in points + pending {
    let a = e.position(p)
    let active = i >= points.length() || (i == e.active && e.board.tab == 1)
    call_void(ctx, "beginPath", [])
    call_void(ctx, "arc", [
      v(a.x),
      v(a.y),
      v(if active { 5 } else { 3 }),
      v(0),
      v(2.0 * @math.PI),
    ])
    set(ctx, "fillStyle", v(if active { "#ffbd68" } else { "#c2d8e3" }))
    call_void(ctx, "fill", [])
    if i < points.length() && (e.board.tab != 0 || e.board.tool > 0) {
      call_void(ctx, "fillText", [
        v("P" + e.nodes()[i].id.to_string()),
        v(a.x + 6),
        v(a.y - 7),
      ])
    }
  }
}

///|
// Hit testing suggests an entity for editing. Cell ownership and all
// engineering decisions use the analytic curves.
fn SectionEditor::pick_sketch_curve(
  e : SectionEditor,
  x : Double,
  y : Double,
) -> Unit {
  guard e.view_sketch() is Some(view) else { return }
  let mouse = vec(x, y, 0)
  let mut best = 12.0
  let mut selected = 0
  for (id, c) in view.layout.curves {
    let pts = plot_curve(c) + [local_vec(c.at(1))]
    for i in 1..<pts.length() {
      let p = e.position(pts[i - 1])
      let d = e.position(pts[i]).minus(p)
      let t = mouse.minus(p).dot(d) / d.dot(d).max(1.0e-10)
      let dist = p.plus(d.times(t.clamp(min=0, max=1))).minus(mouse).norm()
      if dist < best {
        selected = id
        best = dist
      }
    }
  }
  if view.plan.entities.search_by(g => g.id == selected) is Some(i) {
    e.board.entity = i
    e.board.tab = 1
    e.render()
  }
}
