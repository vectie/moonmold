///|
// For a rational Bezier pair A=X/W and B=Y/V, each control vector
// of A-B is a weighted mean of a_i-b_j for i+j=k. All coefficients
// of WV are positive. Their convex hull bounds the entire difference.
// Subtract points before summing to avoid subtracting large positions.
fn bounded_difference(
  a : Array[@nurbs.Pole],
  b : Array[@nurbs.Pole],
  tol~ : Double = EPS,
) -> Bool {
  let m = a.length() - 1
  let n = b.length() - 1
  let x = a.mapi((i, p) => choose(m, i) * (p.weight / a[0].weight))
  let y = b.mapi((i, p) => choose(n, i) * (p.weight / b[0].weight))
  for k in 0..<=(m + n) {
    let mut w = 0.0
    let mut d = v(0, 0, 0)
    for i in (k - n).max(0)..<=k.min(m) {
      let t = x[i] * y[k - i]
      w += t
      d = d.add(a[i].point.sub(b[k - i].point).scale(t))
    }
    guard w > 0 && w.is_finite() && d.length() <= tol * w else { return false }
  }
  true
}

///|
// Choose a cubic change of speed from the endpoint derivatives. An
// ordered scalar control polygon with fixed ends covers [0,1] once.
// Only the resulting homogeneous difference bound can accept the fit.
fn refit_speed(a : @nurbs.Curve, b : @nurbs.Curve) -> Array[@nurbs.Pole]? {
  fn slope(t : Double) {
    let d = b.at(t).tangent
    let len = d.dot(d)
    if len == 0 {
      return 1.0
    }
    a.at(t).tangent.dot(d) / len
  }
  let l = slope(0) / 3
  let r = 1.0 - slope(1) / 3
  guard l >= 0 && l <= r && r <= 1 else { return None }
  let ts = [0.0, l, r, 1].map(x => @nurbs.Pole::{
    point: v(x, 0, 0),
    weight: 1,
  })
  let basis = along_trim(ts, v(1, 0, 0), 0, 1, b.basis.degree)
  let o = b.poles[0].point
  let out = []
  for k in 0..<basis[0].length() {
    let mut w = 0.0
    let mut d = v(0, 0, 0)
    for i, p in b.poles {
      let factor = basis[i][k] * p.weight
      w += factor
      d = d.add(p.point.sub(o).scale(factor))
    }
    guard w > 0 && w.is_finite() else { return None }
    out.push(@nurbs.Pole::{ point: o.add(d.scale(1 / w)), weight: w, })
  }
  Some(out)
}

///|
// Each accepted subinterval includes both ends. Projection proposes
// a split, never an acceptance. A singular or unresolved fit fails.
fn bounded_refit(
  a : @nurbs.Curve,
  b : @nurbs.Curve,
  depth : Int32,
) -> Bool raise {
  if bounded_difference(a.poles, b.poles) {
    return true
  }
  if depth == 0 {
    return false
  }
  let mid = a.at(0.5).point
  let u = b.project(mid)
  guard u > 0 && u < 1 && near(mid, b.at(u).point) else { return false }
  if refit_speed(a, b) is Some(row) && bounded_difference(a.poles, row) {
    return true
  }
  let (p, q) = a.split(0.5)
  let (r, s) = b.split(u)
  bounded_refit(p, r, depth - 1) && bounded_refit(q, s, depth - 1)
}

///|
// Separate the knot partitions first. Comparing the spans in order
// also prevents a fit from jumping to a different branch at a crossing.
fn refitted_path(a : @nurbs.Curve, b : @nurbs.Curve) -> Bool raise {
  fn pieces(c : @nurbs.Curve) -> Array[@nurbs.Curve] raise {
    let basis = @nurbs.bezier(c.basis.degree)
    c.spans(0, 1).rev().map(p => @nurbs.curve(basis, p.2))
  }
  let left = pieces(a)
  let right = pieces(b)
  while left.pop() is Some(p) {
    guard right.pop() is Some(q) else { return false }
    guard near(p.poles[0].point, q.poles[0].point) else { return false }
    guard common_prefix(p, q, left, right) is Some((x, y)) else { return false }
    let (long, short) = if x.basis.degree >= y.basis.degree {
      (x, y)
    } else {
      (y, x)
    }
    guard bounded_refit(long, short, 14) else { return false }
  }
  right.is_empty()
}

///|
// Neither writer retained the original parameter curve. Interpolate
// in this face's own chart and check the lifted cubic against the
// complete spatial span. Retain the station on each original path
// for exchange. The fitted curves never become authored trim edges.
fn fitted_pullback(
  s : @nurbs.Surface,
  c : Curve,
) -> Array[(Double, @nurbs.Curve)] raise {
  let parts = []
  let cubic = @nurbs.bezier(3)
  let us = s.u.breaks()
  let vs = s.v.breaks()
  fn recover(
    span : @nurbs.Curve,
    lo : Double,
    hi : Double,
    depth : Int32,
  ) -> Unit raise {
    let samples = Array::makei(4, i => {
      let p = trim_coordinates(s, span.at(i.to_double() / 3).point)
      v(p.x, p.y, 1)
    })
    // Interior samples can tilt a handle at an axis extremum. Pull the
    // source tangent back on this support and preserve its zero components.
    // The same whole-span lift test still decides whether to keep the fit.
    let row = uv_interpolant(samples)
    for (i, j, t) in [(0, 1, 0.0), (3, 2, 1.0)] {
      let end = row[i].point
      let f = s.at(end.x, end.y)
      if f.du.cross(f.dv).length() < 1.0e-14 {
        continue
      }
      let d = chart_delta(f, span.at(t).tangent)
      let scale = d.length()
      if scale == 0 {
        continue
      }
      // Interpolating only positions can turn a tangential return into
      // a tiny crossing. Match the spatial derivative at both ends.
      let p = if (i == 0 && lo == 0) || (i == 3 && hi == 1) {
        end.add(d.scale(if i == 0 { 1.0 / 3 } else { -1.0 / 3 }))
      } else {
        row[j].point
      }
      fn align(a : Double, b : Double, delta : Double) {
        if delta.abs() <= scale * 1.0e-12 {
          a
        } else {
          b
        }
      }
      row[j] = {
        ..row[j],
        point: v(align(end.x, p.x, d.x), align(end.y, p.y, d.y), 0),
      }
    }
    let path = @nurbs.curve(cubic, row)
    // The lift can cross a knot. Its stations retain the parameter
    // of the proposed UV curve, so restrict the input to the same times.
    let agrees = try {
      let image = lift_trim(s, path)
      image
      .spans(0, 1)
      .all(piece => {
        let (a, b, row) = piece
        bounded_difference(span.spans(a, b)[0].2, row)
      })
    } catch {
      _ => false
    }
    if agrees {
      parts.push((hi, path))
      return
    }
    guard depth > 0 else { fail("Cannot bound the fitted trim") }
    let t = chart_cut(s, u => span.at(u).point, us, vs)
    let (a, b) = span.split(t)
    let mid = lo + (hi - lo) * t
    recover(a, lo, mid, depth - 1)
    recover(b, mid, hi, depth - 1)
  }
  for path in recovery_spans(c) {
    let basis = @nurbs.bezier(path.basis.degree)
    for (a, b, row) in path.spans(0, 1) {
      recover(@nurbs.curve(basis, row), a, b, 12)
    }
  }
  parts
}

///|
// Tensor counterpart of bounded_difference. Both axes are on a common
// basis. The (k,l) coefficient of the denominator product collects
// exactly the pairs (i,j) and (k-i,l-j). Bound their weighted mean
// before dehomogenizing. No perimeter test can see an interior bump.
fn bounded_net(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  tolerance~ : Double = EPS,
) -> Bool {
  let m = a.u.degree
  let n = a.v.degree
  fn factors(s : @nurbs.Surface) {
    s.net.mapi((i, row) => {
      let f = choose(m, i)
      row.mapi((j, p) => f * choose(n, j) * (p.weight / s.net[0][0].weight))
    })
  }
  let x = factors(a)
  let y = factors(b)
  for k in 0..<=(2 * m) {
    for l in 0..<=(2 * n) {
      let mut d = v(0, 0, 0)
      let mut w = 0.0
      for i in (k - m).max(0)..<=k.min(m) {
        for j in (l - n).max(0)..<=l.min(n) {
          let t = x[i][j] * y[k - i][l - j]
          w += t
          d = d.add(a.net[i][j].point.sub(b.net[k - i][l - j].point).scale(t))
        }
      }
      guard w > 0 && w.is_finite() && d.length() <= tolerance * w else {
        return false
      }
    }
  }
  true
}

///|
// A failed convex hull bound can be loose. Reject a witnessed
// displacement immediately, otherwise refine in alternating axes.
fn fitted_cell(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  depth : Int32,
  tolerance : Double,
) -> Bool raise {
  guard a.net.length() == a.u.degree + 1 &&
    a.net[0].length() == a.v.degree + 1 &&
    b.u.degree == a.u.degree &&
    b.v.degree == a.v.degree &&
    b.net.length() == a.net.length() &&
    b.net[0].length() == a.net[0].length() else {
    return false
  }
  guard near(a.at(0.5, 0.5).point, b.at(0.5, 0.5).point) else { return false }
  if bounded_net(a, b, tolerance~) {
    return true
  }
  guard depth > 0 else { return false }
  let (l, r) = a.split(0.5)
  let (p, q) = b.split(0.5)
  fitted_cell(l.transpose(), p.transpose(), depth - 1, tolerance) &&
  fitted_cell(r.transpose(), q.transpose(), depth - 1, tolerance)
}

///|
// Aligning knots alone cannot reconcile independently fitted weights.
// Compare every cell on the common partition of the two restrictions.
fn fitted_patch(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  tolerance~ : Double = EPS,
) -> Bool raise {
  guard a.u == b.u && a.v == b.v else { return false }
  let us = a.u.breaks()
  let vs = a.v.breaks()
  for i in 1..<us.length() {
    for j in 1..<vs.length() {
      let left = a.trim(us[i - 1], us[i], vs[j - 1], vs[j])
      let right = b.trim(us[i - 1], us[i], vs[j - 1], vs[j])
      guard fitted_cell(left, right, 10, tolerance) else { return false }
    }
  }
  true
}
