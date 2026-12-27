///|
// The positive separable weights checked by graph_grid make each
// coordinate strictly monotone in one parameter. Hence each side of
// a rectangular overlap cuts out an exact isocurve on both supports.
priv struct RoofWindow {
  net : @nurbs.Surface
  walls : Array[Bool]
}

///|
fn same_footprint(x : Limits, y : Limits) -> Bool {
  near({ ..x.low, z: 0, }, { ..y.low, z: 0, }) &&
  near({ ..x.high, z: 0, }, { ..y.high, z: 0, })
}

///|
fn roof_window(s : @nurbs.Surface, lo : Vec, hi : Vec) -> RoofWindow raise {
  graph_grid(s)
  fn parameter(path : @nurbs.Curve, value : Double, x : Bool) -> Double {
    fn coordinate(t : Double) -> Double {
      let p = path.at(t).point
      if x {
        p.x
      } else {
        p.y
      }
    }
    // Snap before splitting. A nearly repeated knot produces a
    // vanishing span with a poorly conditioned derivative.
    for t in path.basis.breaks() {
      if (coordinate(t) - value).abs() <= 1.0e-12 {
        return t
      }
    }
    let mut a = 0.0
    let mut b = 1.0
    for _ in 0..<60 {
      let t = (a + b) / 2
      if coordinate(t) < value {
        a = t
      } else {
        b = t
      }
    }
    (a + b) / 2
  }
  let x = s.transpose().iso(0)
  let y = s.iso(0)
  let u0 = parameter(x, lo.x, true)
  let u1 = parameter(x, hi.x, true)
  let v0 = parameter(y, lo.y, false)
  let v1 = parameter(y, hi.y, false)
  let net = s.trim(u0, u1, v0, v1)
  guard same_footprint(spline_limits(net), { low: lo, high: hi, }) else {
    fail("Unresolved graph overlap")
  }
  { net, walls: [v0 == 0, u1 == 1, v1 == 1, u0 == 0], }
}

///|
fn roof_overlap(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
) -> (RoofWindow, RoofWindow)? raise {
  let x = spline_limits(a)
  let y = spline_limits(b)
  let lo = v(x.low.x.max(y.low.x), x.low.y.max(y.low.y), 0)
  let hi = v(x.high.x.min(y.high.x), x.high.y.min(y.high.y), 0)
  if hi.x < lo.x - EPS || hi.y < lo.y - EPS {
    return None
  }
  guard hi.x > lo.x + EPS && hi.y > lo.y + EPS else {
    fail("Graph overlap has no resolved area")
  }
  Some((roof_window(a, lo, hi), roof_window(b, lo, hi)))
}

///|
fn floor_edge(c : Curve) -> Curve {
  Line({ ..c.at(0), z: 0, }, { ..c.at(1), z: 0, })
}

///|
fn split_curve_at(c : Curve, events : Array[Vec]) -> Array[Curve] {
  let params = []
  for p in events {
    if c.parameter(p) is Some(t) {
      params.push(t)
    }
  }
  c.pieces(params)
}

///|
// Emit just the portions of the outer rim outside the overlap.
// Internal sides of the overlap are dealt with by the change in
// selected caps across the side. This keeps a continuous roof whole.
fn Roof::outer_rim(
  r : Roof,
  window : RoofWindow,
  wire : Array[Curve],
  top : Array[Curve],
  base : Array[Curve],
  walls : Array[Patch],
) -> Unit raise {
  if window.walls.all(x => x) {
    return
  }
  let bounds = spline_limits(window.net)
  let corners = wire.map(c => c.at(0))
  for i, edge in spline_wire(r.net) {
    for c in split_curve_at(edge, corners) {
      let p = c.at(0.5)
      if p.x >= bounds.low.x - EPS &&
        p.x <= bounds.high.x + EPS &&
        p.y >= bounds.low.y - EPS &&
        p.y <= bounds.high.y + EPS {
        continue
      }
      top.push(c)
      let floor = floor_edge(c)
      base.push(floor)
      walls.push(curtain(floor, c, r.sides[i]))
    }
  }
}

///|
// At a corner one wall may run all the way to the datum, while two
// neighbours meet it at different heights. Share the vertical edges.
fn split_wall_posts(patches : Array[Patch]) -> Unit {
  let corners = []
  for wall in patches {
    for c in wall.loops[0] {
      corners.push(c.at(0))
    }
  }
  for wall in patches {
    let wire = []
    for c in wall.loops[0] {
      if c is Line(p, q) && near({ ..p, z: q.z, }, q) {
        wire.append(split_curve_at(c, corners))
      } else {
        wire.push(c)
      }
    }
    wall.loops[0] = wire
  }
}
