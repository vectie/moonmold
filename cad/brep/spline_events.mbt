///|
// Curve and surface subdivisions have independent parameters. A
// surviving hull pair seeds the three-variable coincidence solve.
fn Curve::spline_hits(c : Curve, s : @nurbs.Surface) -> Array[Double] raise {
  let result = []
  let box = spline_limits(s)
  let axes = [v(1, 0, 0), v(0, 1, 0), v(0, 0, 1)]
  let extrema = axes.map(d => c.extrema(d))
  fn overlaps(bounds : Limits, lo : Double, hi : Double) -> Bool {
    for i, d in axes {
      let p = d.dot(c.at(lo))
      let q = d.dot(c.at(hi))
      let mut a = p.min(q)
      let mut b = p.max(q)
      for t in extrema[i] {
        if t > lo && t < hi {
          let r = d.dot(c.at(t))
          a = a.min(r)
          b = b.max(r)
        }
      }
      if a > bounds.high.dot(d) + EPS || b < bounds.low.dot(d) - EPS {
        return false
      }
    }
    true
  }
  if !overlaps(box, 0, 1) {
    return []
  }
  fn solve(u : Double, y : Double, k : Double) -> (Double, Double, Double)? {
    let mut x = u
    let mut v = y
    let mut t = k
    for _ in 0..<18 {
      let f = s.at(x, v)
      let n = f.du.cross(f.dv)
      let r = c.at(t).sub(f.point)
      let d = c.derivative(t)
      let det = n.dot(d)
      if det.abs() < 1.0e-12 * n.length() * d.length() || det == 0 {
        break
      }
      if r.length() < 1.0e-10 {
        return Some((x, v, t))
      }
      x = (x + r.cross(f.dv).dot(d) / det).max(0).min(1)
      v = (v + f.du.cross(r).dot(d) / det).max(0).min(1)
      t = (t - r.dot(n) / det).max(0).min(1)
    }
    None
  }
  let mut budget = 16000
  fn visit(
    net : @nurbs.Surface,
    u : Double,
    y : Double,
    w : Double,
    lo : Double,
    hi : Double,
    depth : Int32,
  ) -> Unit raise {
    let bounds = spline_limits(net)
    if !overlaps(bounds, lo, hi) {
      return
    }
    budget -= 1
    guard budget > 0 else { fail("Unresolved curve and spline overlap") }
    let mid = (lo + hi) / 2
    let d = w / 2
    // Reject skew near misses on the reciprocal axes of the local
    // Jacobian. World boxes alone may overlap at every subdivision.
    let f = s.at(u + d, y + d)
    let tangent = c.derivative(mid)
    for n in [f.du.cross(f.dv), f.du.cross(tangent), f.dv.cross(tangent)] {
      if n.length() < 1.0e-15 {
        continue
      }
      let axis = n.unit()
      let a = axis.dot(c.at(lo))
      let b = axis.dot(c.at(hi))
      let mut low = a.min(b)
      let mut high = a.max(b)
      for k in c.extrema(axis) {
        if k > lo && k < hi {
          let z = axis.dot(c.at(k))
          low = low.min(z)
          high = high.max(z)
        }
      }
      if net.net.all(row => row.all(p => p.point.dot(axis) > high + 1.0e-10)) ||
        net.net.all(row => row.all(p => p.point.dot(axis) < low - 1.0e-10)) {
        return
      }
    }
    if depth >= 4 &&
      solve(u + d, y + d, mid) is Some((x, v, t)) &&
      x >= u - 1.0e-10 &&
      x <= u + w + 1.0e-10 &&
      v >= y - 1.0e-10 &&
      v <= y + w + 1.0e-10 &&
      t >= lo - 1.0e-10 &&
      t <= hi + 1.0e-10 {
      if !result.any(k => near(c.at(k), c.at(t))) {
        result.push(t)
      }
      return
    }
    guard depth < 20 else { fail("Unresolved spline trim contact") }
    let (a, b) = net.split(0.5)
    for i, col in [a, b] {
      let (l, r) = col.transpose().split(0.5)
      for j, row in [l, r] {
        let child = row.transpose()
        let x = u + i.to_double() * d
        let v = y + j.to_double() * d
        visit(child, x, v, d, lo, mid, depth + 1)
        visit(child, x, v, d, mid, hi, depth + 1)
      }
    }
  }
  visit(s, 0, 0, 1, 0, 1, 0)
  result.sort()
  result
}

///|
// Only the projected operand must be single-valued along the
// transverse axis. Put a folded support on the tracing side.
fn projectable(s : @nurbs.Surface, axis : Vec) -> Bool {
  fn probes(b : @nurbs.Basis) -> Array[Double] {
    let xs = b.breaks()
    let ts = [0.0]
    for i in 1..<xs.length() {
      for j in 1..<=4 {
        ts.push(xs[i - 1] + (xs[i] - xs[i - 1]) * j.to_double() / 4)
      }
    }
    ts
  }
  let vs = probes(s.v)
  for u in probes(s.u) {
    for t in vs {
      let n = s.area_sample(u, t).1
      if n.dot(axis) <= 1.0e-10 * n.length() {
        return false
      }
    }
  }
  true
}

///|
fn Pair::freeform(
  pair : Pair,
  net : @nurbs.Surface,
  other : Surface,
) -> Array[Curve] raise {
  let curves = []
  let mut field = SectionField::new(net, other)
  if other is Spline(b) && !projectable(b, field.axis) {
    field = SectionField::new(b, Spline(net))
    guard projectable(net, field.axis) else {
      fail("Both transverse spline charts fold")
    }
  }
  if field.other is Spline(s) {
    let f = s.at(0.5, 0.5)
    let n = f.normal()
    if s.net.all(row => {
        row.all(p => p.point.sub(f.point).dot(n).abs() < 1.0e-11)
      }) {
      field = SectionField::new(field.net, Plane(f.point, n))
    }
  }
  for c in field.traces() {
    let params = []
    for p in pair.events {
      if c.parameter(p) is Some(t) {
        params.push(t)
      }
    }
    for piece in c.pieces(params) {
      if pair.within(piece.at(0.5)) {
        guard pair.within(piece.at(0)) && pair.within(piece.at(1)) else {
          fail("Unresolved freeform trim event")
        }
        curves.push(piece)
      }
    }
  }
  curves
}
