///|
// A profile translated along D meets the line through A(s), B(s)
// when det(A-C, B-C, D) vanishes. For each profile control C this
// is a univariate polynomial after clearing positive rail weights.
// Its roots partition the rail into intervals with a fixed number
// of sign changes in the profile's Bernstein coefficients.
priv struct RulingCell {
  profile : @nurbs.Curve
  delta : Vec
  a : @nurbs.Curve
  b : @nurbs.Curve
}

///|
fn RulingCell::stations(c : RulingCell) -> Array[Double] raise {
  let n = c.delta.unit()
  let x = c.b.at(0).point.sub(c.a.at(0).point).cross(n)
  guard x.length() > EPS else { fail("Parallel rulings") }
  let u = x.unit()
  let y = n.cross(u)
  let left = homogeneous_span(c.a.poles)
  let right = homogeneous_span(c.b.poles)
  let stops = [0.0, 1]
  for i, pole in c.profile.poles {
    let p = pole.point
    let f = left
      .relative(p, u)
      .times(right.relative(p, y))
      .plus(left.relative(p, y).times(right.relative(p, u)).scale(-1))
    if f.0.all(a => a.abs() < 1.0e-12) {
      guard i > 0 && i + 1 < c.profile.poles.length() else {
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
  // A contact at a knot or a collapsed projected line cannot be
  // classified just from the sign changes on the open intervals.
  for t in stops {
    let p = c.a.at(t).point
    let normal = c.b.at(t).point.sub(p).cross(n)
    guard normal.length() > EPS else { fail("Parallel rulings") }
    for u in [0.0, 1] {
      let j = c.profile.at(u)
      guard j.point.sub(p).dot(normal).abs() > EPS * normal.length() ||
        j.tangent.dot(normal).abs() > EPS * normal.length() * j.tangent.length() else {
        fail("Ruling tangent to profile knot")
      }
    }
  }
  stops.sort()
  stops
}

///|
// Solve on the original rational profile, then recover the two
// transverse coordinates from a two-by-two system. The physical
// fraction on a segment is not its parameter for unequal weights.
fn RulingCell::section_jet(c : RulingCell, s : Double) -> (Vec, Vec) raise {
  let left = c.a.at(s)
  let right = c.b.at(s)
  let p = left.point
  let d = right.point.sub(p)
  let n = d.cross(c.delta)
  let k = n.dot(n)
  guard k > 1.0e-20 else { fail("Degenerate ruling") }
  let curve = Curve::Rational(c.profile, 0, 1)
  let start = curve.at(0).sub(p).dot(n)
  let end = curve.at(1).sub(p).dot(n)
  let tol = n.length() * 1.0e-11
  let u = if start.abs() <= tol {
    0.0
  } else if end.abs() <= tol {
    1.0
  } else {
    guard start * end < 0 else { fail("Missing ruling root") }
    curve.root(0, 1, n, p.dot(n))
  }
  let q = curve.at(u).sub(p)
  let v0 = q.cross(d).dot(n) / k
  let r = q.cross(c.delta).dot(n) / k
  // Differentiate C(u)+vD = (1.0-r)A + rB. Preserve stationary
  // parameters at the knots, where unconstrained interpolation can
  // introduce an extra extremum arbitrarily close to the join.
  let tangent = c.profile.at(u).tangent
  let det = tangent.dot(n)
  guard det.abs() > 1.0e-12 * tangent.length() * n.length() else {
    fail("Singular ruling root")
  }
  let velocity = left.tangent.scale(1.0 - r).add(right.tangent.scale(r))
  let du = velocity.dot(n) / det
  let dq = tangent.scale(du).sub(velocity)
  let dv = dq.cross(d).dot(n) / k
  let dr = dq.cross(c.delta).dot(n) / k
  // Evaluate each denominator and its first derivative by subdivision.
  fn weight(rail : @nurbs.Curve) {
    let w = rail.poles.map(p => p.weight)
    let n = w.length() - 1
    for k in 1..<n {
      for j in 0..<(w.length() - k) {
        w[j] += (w[j + 1] - w[j]) * s
      }
    }
    let d = w[1] - w[0]
    (w[0] + d * s, d * n.to_double())
  }
  let (a, da) = weight(c.a)
  let (b, db) = weight(c.b)
  let x = r * a
  let y = (1.0 - r) * b
  guard x + y > 0 else { fail("Unbounded ruling parameter") }
  let slope = (dr * a * b + r * (1.0 - r) * (da * b - a * db)) /
    ((x + y) * (x + y))
  (v(u, v0, x / (x + y)), v(du, dv, slope))
}

///|
// Substitute the two polynomial parameters into a ruled Bezier cell.
// The extended ruling may be outside the finite sheet. Clipping is
// done only after the two complete lifts agree.
fn ruling_lift(
  a : Array[@nurbs.Pole],
  b : Array[@nurbs.Pole],
  path : Array[@nurbs.Pole],
) -> Array[@nurbs.Pole]? {
  let basis = along_trim(path, v(1, 0, 0), 0, 1, a.length() - 1)
  let t = path.map(p => p.point.y)
  let size = basis[0].length() + t.length() - 1
  let weights = Array::make(size, 0.0)
  let pts = Array::make(size, v(0, 0, 0))
  for i, row in basis {
    for (p, values) in [(a[i], t.map(x => 1.0 - x)), (b[i], t)] {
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
  let stops = c.stations()
  let top = c.profile.poles.map(p => { ..p, point: p.point.add(c.delta), })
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
      ruling_lift(c.profile.poles, top, a) is Some(first) &&
      ruling_lift(c.a.poles, c.b.poles, b) is Some(second) &&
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
    let p = c.a.at(t).point
    let n = c.b.at(t).point.sub(p).cross(c.delta)
    let mut prev = 0.0
    let mut changes = 0
    for pole in c.profile.poles {
      let d = pole.point.sub(p).dot(n)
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
