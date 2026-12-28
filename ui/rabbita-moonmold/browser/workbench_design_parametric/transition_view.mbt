///|
// Projection is only for drawing and picking. Every picked index is
// resolved again on the oriented UV loops when the design compiles.
fn SectionEditor::paint_transition(
  e : SectionEditor,
  ctx : V,
  w : Double,
  h : Double,
  author : TransitionSpec,
) -> Unit {
  let s = {
    ..author,
    first: e.display_port(author.first),
    last: e.display_port(author.last),
  }
  e.view = vec(0, 0, 0)
  e.bridge_edges = []
  let report = call(e.fields, "querySelector", [v(".bridge-result")])
  if !exists(report) {
    return
  }
  call_void(report, "replaceChildren", [])
  let trims = e.bridge_trims() catch { _ => [] }
  let outlines : Array[(Bool, String, Int32, Array[V3])] = []
  let mut left = 1.0e90
  let mut top = 1.0e90
  let mut right = -1.0e90
  let mut bottom = -1.0e90
  fn project(p : @solid.Vec) -> V3 {
    let x = 0.92 * p.x - 0.39 * p.y
    let y = -0.22 * p.x - 0.52 * p.y - 0.82 * p.z
    left = left.min(x)
    top = top.min(y)
    right = right.max(x)
    bottom = bottom.max(y)
    vec(x, y, 0)
  }
  for end in [false, true] {
    let face = e
      .pick_port(author.port(end), s.port(end))
      .sheet(end, trims)
      .face() catch {
        _ => continue
      }
    for i, wire in face.wires {
      for k, curve in wire {
        let ps = Array::makei(41, j => project(curve.at(j.to_double() / 40)))
        outlines.push((end, face.loops[i].name, k, ps))
      }
    }
  }
  let grid : Array[Array[V3]] = []
  let mut repair = l(
    "Check the intervals and scales. Reverse one interval if the dots are crossed.",
    "检查区间和切向比例。若两端圆点交错，请反向一个区间。",
  )
  for end in [false, true] {
    let pick = s.port(end).join
    if !outlines.any(edge => {
        edge.0 == end && edge.1 == pick.loop_name && edge.2 == pick.edge
      }) {
      let number = if end { "2" } else { "1" }
      repair = l(
        "Choose an edge on sheet " + number,
        "请在父曲面 " + number + " 上重新选边",
      )
      break
    }
  }
  try {
    let recipe = s.recipe(trims)
    let bridge = recipe.build()
    let checks = recipe.trim_joins()
    for i in 0..<=12 {
      grid.push(
        Array::makei(25, k => {
          project(bridge.at(i.to_double() / 12, k.to_double() / 24).point)
        }),
      )
    }
    el(
      report,
      "small",
      l("Gap · angle · curvature", "间隙 · 夹角 · 曲率差"),
      "",
    )
    |> ignore
    fn measure(x : Double) {
      if x > 0 && x < 0.000001 {
        "<10⁻⁶"
      } else {
        ((x * 1.0e6).round() / 1.0e6).to_string()
      }
    }
    for i, c in checks {
      let order = s.port(i == 1).join.order
      el(
        report,
        "small",
        (i + 1).to_string() +
        "  G" +
        order.to_string() +
        "   " +
        measure(c.gap_mm) +
        " mm · " +
        measure(c.angle_deg) +
        "° · " +
        measure(c.curvature_per_mm) +
        " mm⁻¹",
        "bridge-join",
      )
      |> ignore
    }
  } catch {
    _ => el(report, "small", repair, "bridge-repair") |> ignore
  }
  let scale = ((w - 44) / (right - left).max(0.001)).min(
    (h - 52) / (bottom - top).max(0.001),
  )
  fn screen(p : V3) {
    vec(
      w / 2 + scale * (p.x - (left + right) / 2),
      h / 2 + scale * (p.y - (top + bottom) / 2),
      0,
    )
  }
  fn draw(ps : Array[V3]) {
    for i, p in ps {
      call_void(ctx, if i == 0 { "moveTo" } else { "lineTo" }, [v(p.x), v(p.y)])
    }
  }
  fn stroke(color : String, width : Double) {
    set(ctx, "lineWidth", v(width))
    set(ctx, "strokeStyle", v(color))
    call_void(ctx, "stroke", [])
  }
  let shared = author.first.live is Some(a) &&
    author.last.live is Some(b) &&
    a.face == b.face
  for end in [false, true] {
    call_void(ctx, "beginPath", [])
    let mut first : V3? = None
    for (owner, name, k, points) in outlines {
      if end != owner {
        continue
      }
      let ps = points.map(screen)
      if k == 0 {
        if first is None {
          first = Some(ps[0])
        }
        call_void(ctx, "moveTo", [v(ps[0].x), v(ps[0].y)])
      }
      for p in ps {
        call_void(ctx, "lineTo", [v(p.x), v(p.y)])
      }
      e.bridge_edges.push((end, name, k, ps))
    }
    let on = end == e.bridge_end
    if shared && !on {
      continue
    }
    set(ctx, "fillStyle", v(if on { "#244457" } else { "#192f40" }))
    call_void(ctx, "fill", [v("evenodd")])
    stroke(if on { "#95c6df" } else { "#6991a8" }, 1.5)
    if first is Some(p) {
      set(ctx, "font", v("bold 14px system-ui"))
      set(ctx, "fillStyle", v("#c5e4ef"))
      call_void(ctx, "fillText", [
        v(if shared { "1 · 2" } else if end { "2" } else { "1" }),
        v(p.x),
        v(p.y + 18),
      ])
    }
  }
  fn dot(p : V3, color : String) {
    call_void(ctx, "beginPath", [])
    call_void(ctx, "arc", [v(p.x), v(p.y), v(4.5), v(0), v(2.0 * @math.PI)])
    set(ctx, "fillStyle", v(color))
    call_void(ctx, "fill", [])
  }
  if !grid.is_empty() {
    let net = grid.map(row => row.map(screen))
    for i in 1..<net.length() {
      call_void(ctx, "beginPath", [])
      draw(net[i - 1] + net[i].rev())
      set(ctx, "fillStyle", v("#246456"))
      call_void(ctx, "fill", [])
    }
    call_void(ctx, "beginPath", [])
    for row in net {
      draw(row)
    }
    for j in 0..<=12 {
      draw(net.map(row => row[j * 2]))
    }
    stroke("#69b8a8", 0.9)
    for end in [false, true] {
      let row = net[if end { 12 } else { 0 }]
      let color = if end == e.bridge_end { "#ffbd72" } else { "#c1fcdd" }
      call_void(ctx, "beginPath", [])
      draw(row)
      stroke(color, 3)
      dot(row[0], color)
    }
  } else {
    set(e.hint, "textContent", v(repair))
    for (end, name, k, ps) in e.bridge_edges {
      let pick = s.port(end).join
      if name == pick.loop_name && k == pick.edge {
        call_void(ctx, "beginPath", [])
        draw(ps)
        stroke("#ffbd72", 3)
        dot(ps[(pick.from_t.max(0).min(1) * 40).round().to_int()], "#ffbd72")
      }
    }
  }
}

///|
fn SectionEditor::pick_trim(e : SectionEditor, x : Double, y : Double) -> Unit {
  let mut nearest = 14.0
  let mut hit = None
  let cursor = vec(x, y, 0)
  for (end, name, k, ps) in e.bridge_edges {
    for i in 1..<ps.length() {
      let a = ps[i - 1]
      let d = ps[i].minus(a)
      let len = d.x * d.x + d.y * d.y
      if len < 1.0e-10 {
        continue
      }
      let r = cursor.minus(a)
      let t = ((r.x * d.x + r.y * d.y) / len).max(0).min(1)
      let distance = r.minus(d.times(t)).norm()
      // A shared face presents the same projected edge to both ends.
      if distance < nearest ||
        (distance == nearest && hit is Some(_) && end == e.bridge_end) {
        nearest = distance
        hit = Some((end, name, k))
      }
    }
  }
  if hit is Some((end, name, k)) {
    e.select_trim(end, name, k)
  }
}
