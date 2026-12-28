///|
// For a rational Bezier pair A=X/W and B=Y/V, each control vector
// of A-B is a weighted mean of a_i-b_j for i+j=k. All coefficients
// of WV are positive. Their convex hull bounds the entire difference.
// Subtract points before summing to avoid subtracting large positions.
fn bounded_difference(a : Array[@nurbs.Pole], b : Array[@nurbs.Pole]) -> Bool {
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
    guard w > 0 && w.is_finite() && d.length() <= EPS * w else { return false }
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
