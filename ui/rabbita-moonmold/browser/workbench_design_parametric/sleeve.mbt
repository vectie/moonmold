///|
// The sketch is the unwrapped chart. Its width sets the circumference
// at both ends and height sets the axial length. Changing the central
// radius preserves both rims and the position of each UV opening.
fn PanelSpec::sleeve(
  spec : PanelSpec,
  trims : Array[(String, Trim)],
  rise : Double,
) -> @brep.Construction raise {
  let marks = rectangle_marks(trims, 0.5, 0.5)
  let c = marks[4]
  let r = (marks[8].x - marks[0].x) / (2 * @math.PI)
  let h = marks[8].y - marks[0].y
  guard rise.is_finite() && r + rise > 0 else {
    fail("Keep the middle radius positive")
  }
  guard !spec.loops.any(w => w.outer && !w.restored) else {
    fail("Restore the outer boundary before wrapping")
  }
  let a = @solid.v(c.x + r, c.y, 0)
  let b = @solid.v(c.x + r, c.y, h)
  let curve = if rise == 0 {
    @nurbs.spline([0, 1], [a, b])
  } else {
    @nurbs.curve(@nurbs.bezier(2), [
      { point: a, weight: 1, },
      { point: @solid.v(c.x + r + 2 * rise, c.y, h / 2), weight: 1, },
      { point: b, weight: 1, },
    ])
  }
  spec.on_sheet(Turn(curve, @solid.v(c.x, c.y, 0), @solid.v(0, 0, 1), 360))
}

///|
fn PanelSpec::freeze(p : PanelSpec) -> PanelSpec {
  {
    ..p,
    loops: p.loops.map(w => {
      match w.curve {
        Outline(points, smooth) =>
          { ..w, curve: Outline(points.copy(), smooth), }
        _ => w
      }
    }),
  }
}

///|
fn ShapeOp::panel_spec(op : ShapeOp) -> PanelSpec? {
  match op {
    Panel(_, _, _, p) | Sleeve(_, p) => Some(p)
    _ => None
  }
}

///|
fn ShapeOp::with_panel(op : ShapeOp, p : PanelSpec) -> ShapeOp {
  match op {
    Panel(h, u, w, _) => Panel(h, u, w, p)
    Sleeve(rise, _) => Sleeve(rise, p)
    _ => op
  }
}

///|
fn ShapeOp::panel_marks(op : ShapeOp, raw : Array[V3]) -> Array[V3]? {
  match op {
    Panel(_, u, w, _) => grid_marks(raw, u, w)
    Sleeve(_, _) => grid_marks(raw, 0.5, 0.5)
    _ => None
  }
}

///|
fn ShapeOp::handle(op : ShapeOp, p : V3) -> V3 {
  if op is Sleeve(_, _) {
    vec(p.x - p.x.floor(), p.y, 0)
  } else {
    p
  }
}
