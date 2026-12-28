///|
// A trim point on two unrelated tensor charts and a quadric has four
// parameters. Work on both original charts, including the back of a
// fold. The fitted edge is used only to select the bounded interval.
priv struct ChartBox {
  source : @nurbs.Surface
  net : @nurbs.Surface
  mid : Vec
  width : Double
  bounds : Limits
  point : Vec
  normal : Vec
  deviation : Double
}

///|
fn chart_box(
  source : @nurbs.Surface,
  net : @nurbs.Surface,
  mid : Vec,
  width : Double,
) -> ChartBox raise {
  let f = source.at(mid.x, mid.y)
  let n = f.normal()
  let mut deviation = 0.0
  for row in net.net {
    for pole in row {
      deviation = deviation.max(pole.point.sub(f.point).dot(n).abs())
    }
  }
  {
    source,
    net,
    mid,
    width,
    bounds: spline_limits(net),
    point: f.point,
    normal: n,
    deviation,
  }
}

///|
fn ChartBox::children(b : ChartBox) -> Array[ChartBox] raise {
  let (l, r) = b.net.split(0.5)
  let d = b.width / 4
  let children = []
  for (x, side) in [(-d, l), (d, r)] {
    let (a, c) = side.transpose().split(0.5)
    for (y, quarter) in [(-d, a), (d, c)] {
      children.push(
        chart_box(b.source, quarter.transpose(), b.mid.add(v(x, y, 0)), 2 * d),
      )
    }
  }
  children
}

///|
// Value and gradient of the implicit equation divided by two
// for quadrics. The gradient is affine, so its change is exact.
fn Surface::wall_jet(wall : Surface, p : Vec) -> (Double, Vec) raise {
  match wall {
    Plane(o, n) => (n.dot(p.sub(o)), n)
    Sphere(f, r) => {
      let d = p.sub(f.origin)
      ((d.dot(d) - r * r) / 2, d)
    }
    Cone(f, r, _) | Cylinder(f, r) => {
      let k = if wall is Cone(_, _, slope) { slope } else { 0.0 }
      let d = p.sub(f.origin)
      let z = d.dot(f.z)
      let q = d.sub(f.z.scale(z))
      let radius = r + k * z
      ((q.dot(q) - radius * radius) / 2, q.sub(f.z.scale(k * radius)))
    }
    _ => fail("Expected an implicit trim support")
  }
}

///|
// At a common point, displacement along each sheet normal is
// bounded by the tangent slab enclosing all its positive poles.
// Remove these components from the wall gradient. Near tangency
// the remaining error falls quadratically with the box diameter.
fn possible_station(a : ChartBox, b : ChartBox, wall : Surface) -> Bool raise {
  let u = a.bounds
  let t = b.bounds
  let lo = v(u.low.x.max(t.low.x), u.low.y.max(t.low.y), u.low.z.max(t.low.z))
  let hi = v(
    u.high.x.min(t.high.x),
    u.high.y.min(t.high.y),
    u.high.z.min(t.high.z),
  )
  let half = hi.sub(lo).scale(0.5)
  if half.x < -1.0e-12 || half.y < -1.0e-12 || half.z < -1.0e-12 {
    return false
  }
  let centre = lo.add(half)
  fn span(n : Vec) {
    (half.x * n.x).abs() + (half.y * n.y).abs() + (half.z * n.z).abs() + 1.0e-12
  }
  let x = a.normal
  let y = b.normal
  let dx = a.point.sub(centre).dot(x)
  let dy = b.point.sub(centre).dot(y)
  if dx.abs() > a.deviation + span(x) || dy.abs() > b.deviation + span(y) {
    return false
  }
  let (h, n) = wall.wall_jet(centre)
  let error = wall.gradient_bound() * half.dot(half) / 2
  if h.abs() > span(n) + error {
    return false
  }
  let d = x.dot(y)
  let det = 1.0 - d * d
  if det < 1.0e-10 {
    return true
  }
  let alpha = (x.dot(n) - d * y.dot(n)) / det
  let beta = (y.dot(n) - d * x.dot(n)) / det
  let rem = n.sub(x.scale(alpha)).sub(y.scale(beta))
  (h + alpha * dx + beta * dy).abs() <=
  span(rem) +
  error +
  alpha.abs() * (a.deviation + 1.0e-12) +
  beta.abs() * (b.deviation + 1.0e-12)
}

///|
fn Surface::gradient_bound(wall : Surface) -> Double {
  match wall {
    Plane(_, _) => 0.0
    Cone(_, _, slope) => 1.0.max(slope * slope)
    _ => 1.0
  }
}

///|
// A chord between two points of the patch lies in the span of
// two averaged partial derivatives. Bound the normal of every
// such plane using positive combinations of their control rays.
fn ChartBox::normal_spread(box : ChartBox) -> Double raise {
  let us = chart_directions(box.net)
  let vs = chart_directions(box.net.transpose())
  let mut spread = 0.0
  for u in us.rays {
    for v in vs.rays {
      let n = u.cross(v)
      if n.dot(box.normal) <= 1.0e-12 {
        return 2
      }
      spread = spread.max(n.unit().sub(box.normal).length())
    }
  }
  spread
}

///|
// For a quadric, a chord between two solutions is perpendicular
// to the gradient at its midpoint. Three independent normals
// rule out any such nonzero chord, even on different UV grids.
fn unique_station(a : ChartBox, b : ChartBox, wall : Surface) -> Bool raise {
  let n = wall.wall_jet(a.point).1
  let turn = a.bounds.high.sub(a.bounds.low).length() * wall.gradient_bound()
  let det = a.normal.cross(b.normal).dot(n).abs()
  det > turn &&
  det > turn + n.length() * (a.normal_spread() + b.normal_spread())
}

///|
fn normal_change(f : @nurbs.Frame, d : Vec) -> Vec {
  let raw = f.du.cross(f.dv)
  let n = raw.unit()
  let delta = f.duu
    .cross(f.dv)
    .add(f.du.cross(f.duv))
    .scale(d.x)
    .add(f.duv.cross(f.dv).add(f.du.cross(f.dvv)).scale(d.y))
  delta.sub(n.scale(n.dot(delta))).scale(1 / raw.length())
}

///|
// Eliminate the second chart's two increments using its tangent
// basis. At a double root replace the wall equation by stationarity
// along the sheet intersection and check the wall value separately.
fn correct_station(
  a : ChartBox,
  b : ChartBox,
  wall : Surface,
  tangent : Bool,
) -> Vec? raise {
  let mut x = a.mid
  let mut y = b.mid
  for _ in 0..<14 {
    let f = a.source.at(x.x, x.y)
    let g = b.source.at(y.x, y.y)
    let e = f.point.sub(g.point)
    let na = f.normal()
    let nb = g.normal()
    let (value, n) = wall.wall_jet(f.point)
    let t = na.cross(nb)
    let h = t.dot(n)
    fn change(da : Vec, db : Vec, dp : Vec) -> Double raise {
      let dn = wall.wall_jet(f.point.add(dp)).1.sub(n)
      normal_change(f, da).cross(nb).add(na.cross(normal_change(g, db))).dot(n) +
      t.dot(dn)
    }
    let zero = v(0, 0, 0)
    let (r, u, w) = if tangent {
      (
        h + change(zero, chart_delta(g, e), zero),
        change(v(1, 0, 0), chart_delta(g, f.du), f.du),
        change(v(0, 1, 0), chart_delta(g, f.dv), f.dv),
      )
    } else {
      (value, n.dot(f.du), n.dot(f.dv))
    }
    let j = nb.dot(f.du)
    let k = nb.dot(f.dv)
    let det = j * w - k * u
    guard det.abs() > 1.0e-15 else { return None }
    let gap = nb.dot(e)
    let dx = v(k * r - w * gap, u * gap - j * r, 0).scale(1 / det)
    let dy = chart_delta(g, e.add(f.du.scale(dx.x)).add(f.dv.scale(dx.y)))
    if dx.length() + dy.length() < 1.0e-12 &&
      e.length() < 1.0e-11 &&
      value.abs() < 1.0e-13 &&
      wall.on(f.point) {
      if !tangent {
        for (p, cell) in [(x, a), (y, b)] {
          let d = p.sub(cell.mid)
          if d.x.abs().max(d.y.abs()) > cell.width / 2 + 1.0e-12 {
            return None
          }
        }
      }
      return Some(f.point)
    }
    fn advance(p : Vec, d : Vec, cell : ChartBox) -> Vec? {
      let q = p.add(d)
      guard q.sub(cell.mid).length() < cell.width * 2 &&
        q.x >= -1.0e-11 &&
        q.y >= -1.0e-11 &&
        q.x <= 1 + 1.0e-11 &&
        q.y <= 1 + 1.0e-11 else {
        return None
      }
      Some(v(q.x.max(0).min(1), q.y.max(0).min(1), 0))
    }
    guard advance(x, dx, a) is Some(px) && advance(y, dy, b) is Some(py) else {
      return None
    }
    x = px
    y = py
  }
  None
}

///|
fn spatial_stations(
  left : @nurbs.Surface,
  right : @nurbs.Surface,
  wall : Surface,
  rim : Curve,
) -> Array[Vec] raise {
  let result = []
  let mut remaining = 12000
  fn visit(a : ChartBox, b : ChartBox, depth : Int32) -> Unit raise {
    if !possible_station(a, b, wall) {
      return
    }
    remaining -= 1
    guard remaining > 0 else { fail("Unresolved spatial trim interval") }
    if depth >= 4 {
      let unique = unique_station(a, b, wall)
      if unique || depth >= 19 {
        if correct_station(a, b, wall, !unique) is Some(p) {
          if !result.any(q => near(p, q)) && rim.parameter(p) is Some(_) {
            result.push(p)
          }
          return
        }
      }
      guard depth < 25 else { fail("Unresolved spatial trim station") }
    }
    let bs = b.children()
    for i in a.children() {
      for j in bs {
        if i.bounds.overlaps(j.bounds) {
          visit(i, j, depth + 1)
        }
      }
    }
  }
  let mid = v(0.5, 0.5, 0)
  visit(chart_box(left, left, mid, 1), chart_box(right, right, mid, 1), 0)
  result
}
