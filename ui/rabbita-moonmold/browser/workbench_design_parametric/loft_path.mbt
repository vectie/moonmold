///|
#derive(Eq, FromJson, ToJson)
priv struct LoftPath {
  points : Array[V3]
  axis : V3
  twist : Double
}

///|
fn spline_path(points : Array[V3]) -> @nurbs.Curve raise {
  guard points.length() >= 2 &&
    points.length() <= 64 &&
    points.all(p => p.valid()) else {
    fail("Use 2–64 path points")
  }
  let ts = [0.0]
  for i in 1..<points.length() {
    let d = points[i].native_vec().sub(points[i - 1].native_vec()).length()
    guard d > 1.0e-6 else { fail("Separate adjacent path points") }
    ts.push(ts[i - 1] + d)
  }
  @nurbs.spline(
    ts.map(t => t / ts[points.length() - 1]),
    points.map(p => p.native_vec()),
  )
}

///|
fn ShapeOp::loft_data(op : ShapeOp) -> (Array[LoftStation], Array[GuideBend])? {
  match op {
    GuidedLoft(rows, bends) | PathLoft(rows, bends, _) => Some((rows, bends))
    _ => None
  }
}

///|
fn ShapeOp::with_loft(
  op : ShapeOp,
  rows : Array[LoftStation],
  bends : Array[GuideBend],
) -> ShapeOp {
  match op {
    PathLoft(_, _, path) => PathLoft(rows, bends, path)
    _ => GuidedLoft(rows, bends)
  }
}

///|
fn SectionEditor::path_fields(e : SectionEditor) -> Unit {
  let s = e.current()
  guard s.form is PathLoft(_, _, route) else {
    button(e.fields, l("Add spline path", "添加样条路径"), fn() {
      let layer = e.current()
      guard layer.form is GuidedLoft(rows, bends) else { return }
      let end = rows[rows.length() - 1].z
      let route = LoftPath::{
        points: [vec(0, 0, 0), vec(0, 0, end / 2), vec(0, 0, end)],
        axis: vec(1, 0, 0),
        twist: 0,
      }
      e.update({
        ..layer,
        form: PathLoft(rows, bends, route),
        suggestion: None,
      })
      e.render()
    })
    |> ignore
    return
  }
  let box = el(e.fields, "details", "", "geo-datum")
  set(box, "open", v(true))
  el(
    box,
    "summary",
    l("Spline path", "样条路径") +
    " · " +
    route.points.length().to_string(),
    "",
  )
  |> ignore
  el(
    box,
    "small",
    l(
      "Sections follow the path parameter from 0 to 100%. Point spacing sets the parameter. Guides stay in sketch coordinates.",
      "截面沿路径参数从 0 到 100% 排列，参数由相邻路径点的间距决定。导线使用草图坐标。",
    ),
    "",
  )
  |> ignore
  let mut live = route
  fn change(next : LoftPath) {
    let layer = e.current()
    guard layer.form is PathLoft(rows, bends, _) else { return }
    live = next
    e.update({ ..layer, form: PathLoft(rows, bends, next), suggestion: None, })
  }
  section_num(box, l("Twist °", "扭转 °"), route.twist, fn(angle) {
    change({ ..live, twist: angle, })
  })
  for i, p in route.points {
    vector_inputs(box, l("Path ", "路径 ") + (i + 1).to_string() + " ", p, fn(
      q,
    ) {
      let points = live.points.copy()
      points[i] = q
      change({ ..live, points, })
    })
  }
  let controls = el(box, "div", "", "geo-buttons")
  if route.points.length() < 64 {
    button(controls, l("Add path point", "添加路径点"), fn() {
      let n = live.points.length()
      let last = live.points[n - 1]
      change({
        ..live,
        points: live.points + [last.plus(last.minus(live.points[n - 2]))],
      })
      e.render()
    })
    |> ignore
  }
  if route.points.length() > 2 {
    button(controls, l("Remove last point", "移除末点"), fn() {
      change({
        ..live,
        points: live.points[:live.points.length() - 1].to_owned(),
      })
      e.render()
    })
    |> ignore
  }
  el(
    box,
    "small",
    l(
      "Starting X direction · projected onto the first section plane", "起始 X 方向 · 投影到首个截面平面",
    ),
    "",
  )
  |> ignore
  vector_inputs(box, l("Axis ", "方向 "), route.axis, fn(axis) {
    change({ ..live, axis, })
  })
  button(box, l("Remove path", "移除路径"), fn() {
    let layer = e.current()
    guard layer.form is PathLoft(rows, bends, _) else { return }
    e.update({ ..layer, form: GuidedLoft(rows, bends), suggestion: None, })
    e.render()
  })
  |> ignore
}
