///|
// Positive weights enclose the entire surface in the hull of the net.
// Unlike a ruled wall, extrema need not occur on any trim.
fn spline_limits(s : @nurbs.Surface) -> Limits {
  let mut low = s.net[0][0].point
  let mut high = low
  for row in s.net {
    for pole in row {
      let q = pole.point
      low = v(low.x.min(q.x), low.y.min(q.y), low.z.min(q.z))
      high = v(high.x.max(q.x), high.y.max(q.y), high.z.max(q.z))
    }
  }
  { low, high, }
}

///|
fn spline_edge(c : @nurbs.Curve) -> Curve raise {
  let a = c.poles[0].point
  let b = c.poles[c.poles.length() - 1].point
  guard !near(a, b) else { fail("Collapsed spline edge") }
  let d = b.sub(a).unit()
  let mut previous = -1.0
  let mut linear = true
  for pole in c.poles {
    let delta = pole.point.sub(a)
    if delta.cross(d).length() > EPS || delta.dot(d) <= previous {
      linear = false
    }
    previous = delta.dot(d)
  }
  if linear {
    return Line(a, b)
  }
  if c.poles is [p, m, q] &&
    c.basis.degree == 2 &&
    (m.weight / p.weight - 0.5.sqrt()).abs() < 1.0e-12 &&
    p.weight == q.weight {
    let o = a.add(b).sub(m.point)
    let x = a.sub(o)
    let y = b.sub(o)
    if x.length() > EPS &&
      y.length() > EPS &&
      x.unit().dot(y.unit()).abs() < EPS {
      return Arc(o, x, y, @math.PI / 2)
    }
  }
  if c.basis.degree > 3 || c.poles.any(p => p.weight != c.poles[0].weight) {
    return Rational(c, 0, 1)
  }
  guard c.poles.length() == c.basis.degree + 1 else { return spline_trace(c) }
  match c.poles {
    [_, p, q, _] => Bezier(a, p.point, q.point, b)
    [_, p, _] =>
      Bezier(
        a,
        a.add(p.point.sub(a).scale(2.0 / 3)),
        b.add(p.point.sub(b).scale(2.0 / 3)),
        b,
      )
    _ => spline_trace(c)
  }
}

///|
fn spline_wire(s : @nurbs.Surface) -> Array[Curve] raise {
  let t = s.transpose()
  [
    spline_edge(t.iso(0)),
    spline_edge(s.iso(1)),
    spline_edge(t.iso(1)).reverse(),
    spline_edge(s.iso(0)).reverse(),
  ]
}

///|
// Only integrate the whole knot rectangle when its four isocurves
// actually coincide with the oriented outer wire.
fn check_spline_wire(s : @nurbs.Surface, patch : Patch) -> Unit raise {
  guard patch.loops is [loop_] && loop_.length() == 4 else {
    fail("Expected a complete tensor patch")
  }
  let wire = if patch.positive {
    loop_
  } else {
    loop_.rev().map(c => c.reverse())
  }
  let expected = spline_wire(s)
  for k in 0..<4 {
    if [0, 1, 2, 3].all(i => expected[i].same(wire[(i + k) % 4])) {
      return
    }
  }
  fail("Unexpected spline trim or orientation")
}

///|
// Positive separable weights certify a single-valued height field.
fn graph_grid(s : @nurbs.Surface, subdivisions~ : Int32 = 0) -> Unit raise {
  s.validate()
  let rows = s.net
  let a = rows[0][0]
  let mut ordered_x = true
  let mut ordered_y = true
  for i, row in rows {
    for j, p in row {
      let q = p.point
      ordered_x = ordered_x && (i == 0 || q.x > rows[i - 1][j].point.x + EPS)
      ordered_y = ordered_y && (j == 0 || q.y > row[j - 1].point.y + EPS)
      guard (q.x - row[0].point.x).abs() <= EPS &&
        (q.y - rows[0][j].point.y).abs() <= EPS &&
        (p.weight * a.weight - row[0].weight * rows[0][j].weight).abs() <=
        1.0e-12 * p.weight * a.weight else {
        fail("Expected ordered XY grid and separable weights")
      }
    }
  }
  if !ordered_x || !ordered_y {
    guard subdivisions > 0 else {
      fail("Expected ordered XY grid and separable weights")
    }
    // Positive weights and ordered poles on each side prove strict
    // coordinate order on the whole axis. Keep the authored net.
    let (left, right) = (if ordered_x { s.transpose() } else { s }).split(0.5)
    for part in [left, right] {
      graph_grid(
        if ordered_x {
          part.transpose()
        } else {
          part
        },
        subdivisions=subdivisions - 1,
      )
    }
  }
}

///|
// The original control hull usually clears the floor. When it
// straddles the datum, bound the actual surface by knot subdivision.
// A sample can disprove clearance but cannot establish it.
fn check_roof_clearance(s : @nurbs.Surface) -> Unit raise {
  if s.net.all(row => row.all(p => p.point.z > EPS)) {
    return
  }
  let (witness, upper) = s.maximum(v(0, 0, -1))
  guard witness < -EPS else { fail("Roof meets or crosses the datum") }
  guard upper < -EPS else {
    fail("Cannot certify roof clearance above the datum")
  }
}

///|
/// Close a spline roof to the XY datum.
pub fn spline_pad(id : String, s : @nurbs.Surface) -> Part raise {
  graph_grid(s, subdivisions=8)
  check_roof_clearance(s)
  let wire = spline_wire(s)
  let floor = wire.map(c => {
    let p = c.at(0)
    v(p.x, p.y, 0)
  })
  let z = v(0, 0, 1)
  let faces : Array[Patch] = [
    station_face(id + "/bottom", floor.rev(), z.scale(-1)),
    {
      surface: Spline(s),
      sources: [id + "/top"],
      loops: [wire],
      positive: true,
    },
  ]
  for i, c in wire {
    let p = floor[i]
    let q = floor[(i + 1) % 4]
    faces.push({
      sources: [id + "/side/" + i.to_string()],
      surface: Plane(p, q.sub(p).cross(z).unit()),
      positive: true,
      loops: [[Line(p, q), Line(q, c.at(1)), c.reverse(), Line(c.at(0), p)]],
    })
  }
  { form: Boundary(stitch(faces)), }
}

///|
// Oriented flux on knot cells. Compare successive Gaussian estimates for
// all ten moments and area before admitting a cell to the accumulator.
fn Integral::spline(
  acc : Integral,
  s : @nurbs.Surface,
  patch : Patch,
) -> Double raise {
  if !complete_tensor(s, patch) {
    return acc.trimmed(s, patch)
  }
  // A rational ruling traces the same segment at a different speed
  // for each station. Integrate by fraction of the segment instead.
  // This avoids subdividing a whole wall to resolve one weight ratio.
  let across_v = s.net[0].length() == 2 &&
    s.net.any(row => row[0].weight != row[1].weight)
  let swap = !across_v &&
    s.net.length() == 2 &&
    (for i, p in s.net[0] {
      if p.weight != s.net[1][i].weight {
        break true
      }
    } nobreak {
      false
    })
  let rails = if swap {
    Some((s.iso(0), s.iso(1)))
  } else if across_v {
    let t = s.transpose()
    Some((t.iso(0), t.iso(1)))
  } else {
    None
  }
  let s = if swap { s.transpose() } else { s }
  let sign = if patch.positive != swap { 1.0 } else { -1.0 }
  fn sample(
    x : Double,
    y : Double,
    w : Double,
    h : Double,
    rule : Array[(Double, Double)],
  ) -> Array[Double] raise {
    let cell : Integral = { origin: acc.origin, moments: Array::make(11, 0.0), }
    for (u, a) in rule {
      let station = x + u * w
      let line = rails.map(pair => (pair.0.at(station), pair.1.at(station)))
      for (t, b) in rule {
        let r = y + t * h
        let (p, n) = match line {
          Some((lo, hi)) => {
            let side = hi.point.sub(lo.point)
            let du = lo.tangent.scale(1 - r).add(hi.tangent.scale(r))
            (lo.point.add(side.scale(r)), du.cross(side))
          }
          None => s.area_sample(station, r)
        }
        guard n.length() > 1.0e-14 else { fail("Singular spline support") }
        let weight = a * b * w * h
        cell.add(p, n, weight * sign)
        cell.moments[10] += n.length() * weight
      }
    }
    cell.moments
  }
  fn integrate(
    x : Double,
    y : Double,
    w : Double,
    h : Double,
    depth : Int32,
  ) -> Double raise {
    let lo = sample(x, y, w, h, gl4)
    let hi = sample(x, y, w, h, gl8)
    for i, a in hi {
      if (a - lo[i]).abs() > 1.0e-8 * (1 + a.abs()) {
        guard depth < 9 else { fail("Unresolved spline integration") }
        let mut total = 0.0
        for u in [x, x + w / 2] {
          for t in [y, y + h / 2] {
            total += integrate(u, t, w / 2, h / 2, depth + 1)
          }
        }
        return total
      }
    }
    for i in 0..<10 {
      acc.moments[i] += hi[i]
    }
    hi[10]
  }
  let a = s.u.breaks()
  let b = s.v.breaks()
  let mut area = 0.0
  for i in 1..<a.length() {
    for j in 1..<b.length() {
      area += integrate(a[i - 1], b[j - 1], a[i] - a[i - 1], b[j] - b[j - 1], 0)
    }
  }
  area
}

///|
// The four paths already contain shared edge indices, including any
// subdivisions consumed by neighboring planes.
fn spline_grid(
  s : @nurbs.Surface,
  paths : Array[Array[Int32]],
  positive : Bool,
  points : Array[Vec],
) -> Array[(Int32, Int32, Int32)] raise {
  let rows = if positive { paths } else { paths.rev().map(r => r.rev()) }
  guard rows.search_by(r => near(points[r[0]], s.net[0][0].point)) is Some(k) else {
    fail("Missing spline corner")
  }
  let n = rows[k].length() - 1
  let out = []
  let mut previous = rows[k]
  let left = rows[(k + 3) % 4].rev()
  let height = left.length() - 1
  let right = rows[(k + 1) % 4]
  let end = rows[(k + 2) % 4].rev()
  let transposed = s.transpose()
  let lo = transposed.iso(0)
  let hi = transposed.iso(1)
  let west = s.iso(0)
  let east = s.iso(1)
  fn parameter(curve : @nurbs.Curve, p : Vec, i : Int32, n : Int32) -> Double {
    let t = i.to_double() / n.to_double()
    if curve.at(t).point.sub(p).length() < 1.0e-10 {
      t
    } else {
      curve.project(p)
    }
  }
  let xs = previous.mapi((i, j) => {
    (parameter(lo, points[j], i, n), parameter(hi, points[end[i]], i, n))
  })
  fn emit(a : Int32, b : Int32, c : Int32) -> Unit {
    out.push(if positive { (a, b, c) } else { (b, a, c) })
  }
  for j in 1..<=height {
    let row = if j == height {
      end
    } else {
      let w = parameter(west, points[left[j]], j, height)
      let e = parameter(east, points[right[j]], j, height)
      let row = [left[j]]
      for i in 1..<n {
        let u = i.to_double() / n.to_double()
        let t = j.to_double() / height.to_double()
        row.push(points.length())
        points.push(
          s.at(xs[i].0 * (1 - t) + xs[i].1 * t, w * (1 - u) + e * u).point,
        )
      }
      row.push(right[j])
      row
    }
    for i in 1..<=n {
      emit(previous[i - 1], previous[i], row[i])
      emit(previous[i - 1], row[i], row[i - 1])
    }
    previous = row
  }
  out
}
