///|
const PANEL_FIT_MM : Double = 0.001

///|
// Window coordinates follow the sheet, including width/height edits.
// All geometry is lowered to the same UV curves used by the native API.
#derive(Eq, FromJson, ToJson)
priv enum PanelCurve {
  Oval(Double, Double, Double, Double)
  Outline(Array[V3], Bool)
}

///|
#derive(Eq, FromJson, ToJson)
priv struct PanelLoop {
  id : Int32
  outer : Bool
  restored : Bool
  curve : PanelCurve
}

///|
#derive(Eq, FromJson, ToJson)
priv struct PanelSpec {
  thickness : Double
  next : Int32
  loops : Array[PanelLoop]
}

///|
fn PanelSpec::new() -> PanelSpec {
  { thickness: 1.2, next: 1, loops: [], }
}

///|
fn PanelSpec::replace(
  spec : PanelSpec,
  index : Int32,
  w : PanelLoop,
) -> PanelSpec {
  let loops = spec.loops.copy()
  loops[index] = w
  { ..spec, loops, }
}

///|
fn PanelLoop::name(w : PanelLoop) -> String {
  "L" + w.id.to_string()
}

///|
fn PanelCurve::handles(curve : PanelCurve) -> Array[V3] {
  match curve {
    Oval(x, y, _, _) => [vec(x, y, 0)]
    Outline(ps, _) => ps
  }
}

///|
fn PanelCurve::with_point(
  curve : PanelCurve,
  index : Int32,
  p : V3,
) -> PanelCurve {
  match curve {
    Oval(_, _, w, h) => Oval(p.x, p.y, w, h)
    Outline(ps, smooth) => {
      let points = ps.copy()
      points[index] = p
      Outline(points, smooth)
    }
  }
}

///|
fn PanelCurve::edges(curve : PanelCurve) -> Array[@nurbs.Curve] raise {
  let parts : Array[(String, Trim)] = []
  match curve {
    Oval(x, y, w, h) => {
      guard w > 0 && h > 0 && w.is_finite() && h.is_finite() else {
        fail("Use positive oval dimensions")
      }
      let r = [
        vec(w / 2, 0, 0),
        vec(0, h / 2, 0),
        vec(-w / 2, 0, 0),
        vec(0, -h / 2, 0),
      ]
      for i, p in r {
        parts.push(("", Arc(vec(x, y, 0), p, r[(i + 1) % 4], @math.PI / 2)))
      }
    }
    Outline(points, smooth) => {
      let n = points.length()
      guard n >= 3 && n <= 96 && points.all(p => p.valid() && p.z == 0) else {
        fail("Use 3–96 points in the sheet plane")
      }
      for i, p in points {
        let q = points[(i + 1) % n]
        if smooth {
          // Closed cubic interpolation with matching end tangents.
          let a = p.plus(q.minus(points[(i + n - 1) % n]).times(1.0 / 6))
          let b = q.minus(points[(i + 2) % n].minus(p).times(1.0 / 6))
          parts.push(("", Bezier(p, a, b, q)))
        } else {
          parts.push(("", Line(p, q)))
        }
      }
    }
  }
  section_curves(parts, vec(1, 1, 0))
}

///|
fn PanelSpec::construct(
  spec : PanelSpec,
  pad : @brep.Construction,
) -> @brep.Construction raise {
  guard pad is NetworkPad(xs, rows, ys, guides) else {
    fail("Expected a sheet network")
  }
  spec.on_sheet(Network(xs, rows, ys, guides))
}

///|
fn PanelSpec::on_sheet(
  spec : PanelSpec,
  base : @brep.Sheet,
) -> @brep.Construction raise {
  guard spec.thickness.is_finite() &&
    spec.thickness.abs() > PANEL_FIT_MM &&
    spec.next > 0 else {
    fail("Check the panel thickness")
  }
  let mut sheet = base
  if !spec.loops.is_empty() {
    let loops = spec.loops.map(w => {
      guard w.id > 0 && w.id < spec.next else {
        fail("Check sheet loop numbers")
      }
      @brep.SheetLoop::{
        name: w.name(),
        outer: w.outer,
        edges: w.curve.edges(),
      }
    })
    sheet = Bound(sheet, loops)
    for w in spec.loops {
      if w.restored {
        sheet = Restore(sheet, w.name())
      }
    }
    sheet.check_trims()
  }
  SheetSkin(sheet, spec.thickness, PANEL_FIT_MM)
}

///|
fn ShapeOp::grid_data(op : ShapeOp) -> (Array[Double], Double, Double)? {
  match op {
    HeightGrid(h, u, w) | Panel(h, u, w, _) => Some((h, u, w))
    _ => None
  }
}

///|
fn ShapeOp::grid_edit(
  op : ShapeOp,
  h : Array[Double],
  u : Double,
  w : Double,
) -> ShapeOp {
  match op {
    Panel(_, _, _, p) => Panel(h, u, w, p)
    HeightGrid(_, _, _) => HeightGrid(h, u, w)
    _ => op
  }
}

///|
fn PanelSpec::revise(spec : PanelSpec, step : Instruction) -> PanelSpec raise {
  match (step.op, step.args) {
    ("thickness", [d]) if d.is_finite() && d.abs() > PANEL_FIT_MM =>
      { ..spec, thickness: d, }
    ("restore_loop" | "trim_loop", [n]) if spec.loops.search_by(w => {
        w.id.to_double() == n
      })
      is Some(i) =>
      spec.replace(i, { ..spec.loops[i], restored: step.op == "restore_loop", })
    _ => fail("Check the loop number or panel thickness")
  }
}

///|
fn panel_point(marks : Array[V3], p : V3) -> V3 {
  let a = marks[0]
  let b = marks[8]
  vec(a.x + (b.x - a.x) * p.x, a.y + (b.y - a.y) * p.y, 0)
}

///|
priv struct LoopDrag {
  start : Section
  index : Int32
  point : Int32
  scale : V3
}

///|
fn LoopDrag::shift(d : LoopDrag, dx : Double, dy : Double) -> Section {
  guard d.start.form.panel_spec() is Some(spec) else { return d.start }
  let loop_ = spec.loops[d.index]
  let old = loop_.curve.handles()[d.point]
  let q = vec(snap(old.x + dx / d.scale.x), snap(old.y - dy / d.scale.y), 0)
  let curve = loop_.curve.with_point(d.point, q)
  {
    ..d.start,
    form: d.start.form.with_panel(spec.replace(d.index, { ..loop_, curve, })),
    suggestion: None,
  }
}

///|
fn SectionEditor::draw_panel(
  e : SectionEditor,
  ctx : V,
  spec : PanelSpec,
  marks : Array[V3],
) -> Unit {
  call_void(ctx, "save", [])
  let op = e.current().form
  let wrapped = op is Sleeve(_, _)
  if wrapped {
    let a = e.position(marks[0])
    let b = e.position(marks[8])
    set(ctx, "strokeStyle", v("#83d6c1"))
    call_void(ctx, "setLineDash", [sequence([v(5), v(4)])])
    for x in [a.x, b.x] {
      call_void(ctx, "beginPath", [])
      call_void(ctx, "moveTo", [v(x), v(a.y)])
      call_void(ctx, "lineTo", [v(x), v(b.y)])
      call_void(ctx, "stroke", [])
    }
    call_void(ctx, "setLineDash", [sequence([])])
    call_void(ctx, "beginPath", [])
    call_void(ctx, "rect", [v(a.x), v(a.y), v(b.x - a.x), v(b.y - a.y)])
    call_void(ctx, "clip", [])
  }
  for w in spec.loops {
    if w.restored {
      continue
    }
    let color = if w.outer { "#c5e8e0" } else { "#ffbd78" }
    let edges = w.curve.edges() catch { _ => [] }
    if !edges.is_empty() {
      let base = if wrapped { edges[0].at(0).point.x.floor() } else { 0.0 }
      for
        shift in (if wrapped { [-1.0 - base, -base, 1 - base] } else { [0.0] }) {
        call_void(ctx, "beginPath", [])
        for i, c in edges {
          let n = if c.basis.degree == 1 { 1 } else { 24 }
          for k in 0..<n {
            let q = e.position(
              panel_point(
                marks,
                local_vec(c.at(k.to_double() / n.to_double()).point).plus(
                  vec(shift, 0, 0),
                ),
              ),
            )
            call_void(ctx, if i == 0 && k == 0 { "moveTo" } else { "lineTo" }, [
              v(q.x),
              v(q.y),
            ])
          }
        }
        call_void(ctx, "closePath", [])
        set(ctx, "strokeStyle", v(color))
        call_void(ctx, "stroke", [])
        if w.outer {
          let a = e.position(marks[0])
          let b = e.position(marks[8])
          call_void(ctx, "rect", [v(a.x), v(a.y), v(b.x - a.x), v(b.y - a.y)])
        }
        set(ctx, "fillStyle", v("rgba(8,16,24,0.65)"))
        call_void(ctx, "fill", [v("evenodd")])
      }
    }
  }
  call_void(ctx, "restore", [])
  call_void(ctx, "save", [])
  // An overlapping loop must not hide the handle needed to repair it.
  for w in spec.loops {
    if w.restored {
      continue
    }
    let color = if w.outer { "#c5e8e0" } else { "#ffbd78" }
    set(ctx, "fillStyle", v(color))
    for i, p in w.curve.handles() {
      let q = e.position(panel_point(marks, op.handle(p)))
      call_void(ctx, "beginPath", [])
      call_void(ctx, "arc", [v(q.x), v(q.y), v(5), v(0), v(2.0 * @math.PI)])
      call_void(ctx, "fill", [])
      if i == 0 {
        call_void(ctx, "fillText", [v(w.name()), v(q.x + 8), v(q.y - 7)])
      }
    }
  }
  call_void(ctx, "restore", [])
}
