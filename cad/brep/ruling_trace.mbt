///|
// The two rulings PQ and AB can intersect only when the four points
// are coplanar. Keep the Bernstein basis in the closed coordinate u,
// and use power polynomials in the tool station s for root isolation.
priv struct RulingCell {
  profile : @nurbs.Curve
  top : @nurbs.Curve
  delta : Vec?
  a : @nurbs.Curve
  b : @nurbs.Curve
}

///|
// After clearing positive weights the determinant is multilinear in
// the four homogeneous points. Products B_i^p B_j^p contribute to
// control i+j, with the usual Bernstein product factors. For a pure
// translation the extra profile denominator cancels.
fn RulingCell::equation(c : RulingCell) -> Array[Poly] {
  let left = homogeneous_span(c.a.poles)
  let right = homogeneous_span(c.b.poles)
  let degree = c.profile.basis.degree
  let size = if c.delta is Some(_) { degree } else { 2 * degree }
  let coefficients = Array::make(size + 1, Poly([0.0]))
  for i, p in c.profile.poles {
    fn component(x : Vec, y : Vec) {
      left
      .relative(p.point, x)
      .times(right.relative(p.point, y))
      .plus(
        left.relative(p.point, y).times(right.relative(p.point, x)).scale(-1),
      )
    }
    let x = v(1, 0, 0)
    let y = v(0, 1, 0)
    let z = v(0, 0, 1)
    let a = component(y, z)
    let b = component(z, x)
    let d = component(x, y)
    fn det(line : Vec) {
      a.scale(line.x).plus(b.scale(line.y)).plus(d.scale(line.z))
    }
    if c.delta is Some(line) {
      coefficients[i] = det(line).scale(p.weight)
    } else {
      for j, q in c.top.poles {
        let scale = p.weight *
          q.weight *
          choose(degree, i) *
          choose(degree, j) /
          choose(size, i + j)
        coefficients[i + j] = coefficients[i + j].plus(
          det(q.point.sub(p.point)).scale(scale),
        )
      }
    }
  }
  coefficients
}

///|
fn RulingCell::stations(
  c : RulingCell,
  coefficients : Array[Poly],
) -> Array[Double] raise {
  let stops = [0.0, 1]
  for i, f in coefficients {
    if f.0.all(a => a.abs() < 1.0e-12) {
      guard i > 0 && i + 1 < coefficients.length() else {
        fail("Ruling follows a profile knot")
      }
      continue
    }
    for t in f.roots() {
      if !stops.any(k => (k - t).abs() < 1.0e-11) {
        stops.push(t)
      }
    }
  }
  // A collapsed projected line or contact at a knot needs the
  // contact solver, even if both nearby open intervals have no root.
  for t in stops {
    let p = c.a.at(t).point
    let d = c.b.at(t).point.sub(p)
    for u in [0.0, 1] {
      let lo = c.profile.at(u)
      let hi = c.top.at(u)
      let line = hi.point.sub(lo.point)
      let n = d.cross(line)
      guard n.length() > EPS * line.length() else { fail("Parallel rulings") }
      let q = lo.point.sub(p)
      let dv = q.cross(d).dot(n) / n.dot(n)
      let tangent = lo.tangent.add(hi.tangent.sub(lo.tangent).scale(dv))
      guard q.dot(n).abs() > EPS * n.length() ||
        tangent.dot(n).abs() > EPS * n.length() * tangent.length() else {
        fail("Ruling tangent to profile knot")
      }
    }
  }
  stops.sort()
  stops
}

///|
// A single sign change brackets a simple root. Evaluate against the
// two original rational rails so neither rail needs a plane projection.
fn RulingCell::root(c : RulingCell, p : Vec, d : Vec) -> Double raise {
  fn value(u : Double) -> Double raise {
    let a = c.profile.at(u).point
    let line = if c.delta is Some(delta) {
      delta
    } else {
      c.top.at(u).point.sub(a)
    }
    let n = d.cross(line)
    guard n.length() > 1.0e-12 else { fail("Degenerate ruling") }
    a.sub(p).dot(n) / n.length()
  }
  let start = value(0)
  let end = value(1)
  if start.abs() < 1.0e-11 {
    return 0
  }
  if end.abs() < 1.0e-11 {
    return 1
  }
  guard start * end < 0 else { fail("Missing ruling root") }
  if c.delta is Some(delta) {
    let n = d.cross(delta)
    return Curve::Rational(c.profile, 0, 1).root(0, 1, n, p.dot(n))
  }
  let mut lo = 0.0
  let mut hi = 1.0
  for _ in 0..<56 {
    let t = (lo + hi) / 2
    if value(t) * start > 0 {
      lo = t
    } else {
      hi = t
    }
  }
  (lo + hi) / 2
}

///|
// Convert a physical fraction and its derivative to rational trim
// parameters, including the rate at which the rail weights change.
fn ruling_parameter(
  first : @nurbs.Curve,
  last : @nurbs.Curve,
  t : Double,
  dt : Double,
  r : Double,
  dr : Double,
) -> (Double, Double) raise {
  fn weight(rail : @nurbs.Curve) {
    let w = rail.poles.map(p => p.weight)
    let n = w.length() - 1
    for k in 1..<n {
      for j in 0..<(w.length() - k) {
        w[j] += (w[j + 1] - w[j]) * t
      }
    }
    let d = w[1] - w[0]
    (w[0] + d * t, d * n.to_double() * dt)
  }
  let (a, da) = weight(first)
  let (b, db) = weight(last)
  let x = r * a
  let sum = x + (1.0 - r) * b
  guard sum > 0 else { fail("Unbounded ruling parameter") }
  let slope = (dr * a * b + r * (1.0 - r) * (da * b - a * db)) / (sum * sum)
  (x / sum, slope)
}

///|
// Differentiate P(u)+v(Q(u)-P(u)) = A(s)+r(B(s)-A(s)) to preserve
// stationary parameters at joins, then convert both fractions.
fn RulingCell::section_jet(c : RulingCell, s : Double) -> (Vec, Vec) raise {
  let left = c.a.at(s)
  let right = c.b.at(s)
  let p = left.point
  let d = right.point.sub(p)
  let u = c.root(p, d)
  let low = c.profile.at(u)
  let high = c.top.at(u)
  let line = c.delta.unwrap_or(high.point.sub(low.point))
  let n = d.cross(line)
  let k = n.dot(n)
  guard k > 1.0e-20 else { fail("Degenerate ruling") }
  let q = low.point.sub(p)
  let height = q.cross(d).dot(n) / k
  let r = q.cross(line).dot(n) / k
  let tangent = if c.delta is Some(_) {
    low.tangent
  } else {
    low.tangent.add(high.tangent.sub(low.tangent).scale(height))
  }
  let det = tangent.dot(n)
  guard det.abs() > 1.0e-12 * tangent.length() * n.length() else {
    fail("Singular ruling root")
  }
  let velocity = left.tangent.scale(1 - r).add(right.tangent.scale(r))
  let du = velocity.dot(n) / det
  let dq = tangent.scale(du).sub(velocity)
  let dv = dq.cross(d).dot(n) / k
  let dr = dq.cross(line).dot(n) / k
  let (x, dx) = if c.delta is Some(_) {
    (height, dv)
  } else {
    ruling_parameter(c.profile, c.top, u, du, height, dv)
  }
  let (y, dy) = ruling_parameter(c.a, c.b, s, 1, r, dr)
  (v(u, x, y), v(du, dx, dy))
}

///|
// Substitute the two polynomial parameters into a tensor Bezier cell.
// The extended ruling may be outside the finite sheet. Clipping is
// done only after the two complete lifts agree.
fn tensor_lift(
  net : Array[Array[@nurbs.Pole]],
  path : Array[@nurbs.Pole],
) -> Array[@nurbs.Pole]? {
  let basis = along_trim(path, v(1, 0, 0), 0, 1, net.length() - 1)
  let across = along_trim(path, v(0, 1, 0), 0, 1, net[0].length() - 1)
  let size = basis[0].length() + across[0].length() - 1
  let weights = Array::make(size, 0.0)
  let pts = Array::make(size, v(0, 0, 0))
  for i, row in basis {
    for k, p in net[i] {
      let values = across[k]
      for j, w in bernstein_product(row, values) {
        weights[j] += p.weight * w
        pts[j] = pts[j].add(p.point.scale(p.weight * w))
      }
    }
  }
  guard weights.all(w => w > 0) else { return None }
  Some(
    pts.mapi((i, p) => { point: p.scale(1 / weights[i]), weight: weights[i], }),
  )
}

///|
priv struct RulingSpan {
  lo : Double
  hi : Double
  sleeve : Array[@nurbs.Pole]
  blade : Array[@nurbs.Pole]
}

///|
// Endpoint Hermite interpolation proposes a pair of p-curves. The rational difference
// hull bounds the full spatial residual, including between stations.
fn RulingCell::trace(
  c : RulingCell,
  u : Double,
  width : Double,
  s : Double,
  step : Double,
  out : Array[RulingSpan],
) -> Unit raise {
  let coefficients = c.equation()
  let stops = c.stations(coefficients)
  let sleeve = c.profile.poles.mapi((i, p) => [p, c.top.poles[i]])
  let tool = c.a.poles.mapi((i, p) => [p, c.b.poles[i]])
  fn fit(lo : Double, hi : Double, depth : Int32) -> Unit raise {
    let ts = Array::makei(4, i => lo + (hi - lo) * i.to_double() / 3)
    let (p, dp) = c.section_jet(lo)
    let (q, dq) = c.section_jet(hi)
    let third = (hi - lo) / 3
    let points = [p, p.add(dp.scale(third)), q.sub(dq.scale(third)), q]
    let a = points.map(p => @nurbs.Pole::{ point: v(p.x, p.y, 0), weight: 1, })
    let b = points.mapi((i, p) => @nurbs.Pole::{
      point: v(ts[i], p.z, 0),
      weight: 1,
    })
    if a.all(p => p.point.x >= -1.0e-12 && p.point.x <= 1 + 1.0e-12) &&
      tensor_lift(sleeve, a) is Some(first) &&
      tensor_lift(tool, b) is Some(second) &&
      bounded_difference(first, second) {
      fn lift(ps : Array[@nurbs.Pole], offset : Double, scale : Double) {
        ps.map(p => { ..p, point: v(offset + scale * p.point.x, p.point.y, 0), })
      }
      out.push({
        lo: s + step * lo,
        hi: s + step * hi,
        sleeve: lift(a, u, width),
        blade: lift(b, s, step),
      })
    } else {
      guard depth < 14 else { fail("Cannot bound ruling intersection") }
      let mid = (lo + hi) / 2
      fit(lo, mid, depth + 1)
      fit(mid, hi, depth + 1)
    }
  }
  for j in 1..<stops.length() {
    let lo = stops[j - 1]
    let hi = stops[j]
    let t = (lo + hi) / 2
    let mut prev = 0.0
    let mut changes = 0
    for polynomial in coefficients {
      let d = polynomial.value(t)
      if d != 0 {
        if prev * d < 0 {
          changes += 1
        }
        prev = d
      }
    }
    guard changes <= 1 else { fail("Multiple roots in a ruling cell") }
    if changes == 1 {
      fit(lo, hi, 0)
    }
  }
}
