///|
// An isolated Newton solution can share its box with another root.
// For each pair of surface directions, the curve must cross their
// plane monotonically with a consistent orientation. Then no two
// points in this box can share the same curve-surface displacement.
fn single_hit(s : @nurbs.Surface, c : Curve) -> Bool raise {
  let us = chart_directions(s).rays
  let vs = chart_directions(s.transpose()).rays
  let w = c.at(1).sub(c.at(0))
  let sign = if us[0].cross(vs[0]).dot(w) > 0 { 1.0 } else { -1.0 }
  let rays = []
  fn edges(points : Array[Vec]) {
    for i in 1..<points.length() {
      rays.push(points[i].sub(points[i - 1]))
    }
  }
  match c {
    Line(_, _) => rays.push(w)
    Arc(_, _, _, angle) => {
      if angle >= @math.PI {
        return false
      }
      rays.append([c.derivative(0), c.derivative(1)])
    }
    Bezier(a, b, d, e) => edges([a, b, d, e])
    Trace(ps) => edges(ps)
    Rational(net, a, b) => {
      // A knot a few ulps inside the clip creates control differences
      // dominated by rounding. Bound the directions on a slightly
      // larger interval in that case. Keep the actual root box intact.
      let mut spans = net.spans(a, b)
      if spans.length() > 1 {
        let d = (b - a) * 1.0e-4
        let l = if spans[0].1 < 1.0e-8 { (a - d).max(0).min(1) } else { a }
        let r = if spans[spans.length() - 1].0 > 1 - 1.0e-8 {
          (b + d).max(0).min(1)
        } else {
          b
        }
        if (a != l || b != r) && l.min(r) <= a.min(b) && l.max(r) >= a.max(b) {
          spans = net.spans(l, r)
        }
      }
      for (_, _, row) in spans {
        edges(row.map(p => p.point))
      }
    }
  }
  for u in us {
    for t in vs {
      let n = u.cross(t).scale(sign)
      for d in rays {
        if !(n.dot(d) > 1.0e-10 * d.length()) {
          return false
        }
      }
    }
  }
  !rays.is_empty()
}

///|
// A trim followed by renormalization can put an existing knot one
// rounding step away from the midpoint. Inserting a second knot there
// produces a zero control ray and defeats the single-hit test.
fn split_hit_box(
  net : @nurbs.Surface,
) -> (@nurbs.Surface, @nurbs.Surface) raise {
  for u in net.u.knots {
    if (u - 0.5).abs() <= 2.0e-15 {
      return net.split(u)
    }
  }
  net.split(0.5)
}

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
      // A fitted contour can end just short of the neighbouring
      // support. At the final box distinguish a strict separating
      // plane from proximity within the Newton residual.
      let pad = if depth == 20 {
        1.0e-13 * (1 + bounds.low.length().max(bounds.high.length()))
      } else {
        1.0e-10
      }
      if net.net.all(row => row.all(p => p.point.dot(axis) > high + pad)) ||
        net.net.all(row => row.all(p => p.point.dot(axis) < low - pad)) {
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
      t <= hi + 1.0e-10 &&
      single_hit(net, c.trim(lo, hi)) {
      if !result.any(k => near(c.at(k), c.at(t))) {
        result.push(t)
      }
      return
    }
    guard depth < 20 else { fail("Unresolved spline trim contact") }
    let (a, b) = split_hit_box(net)
    for i, col in [a, b] {
      let (l, r) = split_hit_box(col.transpose())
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
  external_contacts~ : Bool = false,
) -> Array[Curve] raise {
  let mut field = SectionField::new(net, other)
  if other is Spline(b) && !projectable(b, field.axis) {
    field = SectionField::new(b, Spline(net))
    guard projectable(net, field.axis) else {
      return pair.local_sections(net, b)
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
  pair.clip_traces(field, None, external_contacts~)
}

///|
// Prefer a strict interior sample when a short section leaves
// a tangent trim. The midpoint alone can appear to lie on a seam.
fn Pair::station(pair : Pair, c : Curve) -> Double {
  if c is Trace(_) {
    for t in [0.5, 0.75, 0.25] {
      let p = c.at(t)
      if !pair.a.border(p) && !pair.b.border(p) {
        return t
      }
    }
  }
  0.5
}

///|
fn Pair::clip_traces(
  pair : Pair,
  field : SectionField,
  chart : Surface?,
  external_contacts~ : Bool = false,
  open_contacts? : Array[SheetTouch],
) -> Array[Curve] raise {
  let curves = []
  fn inside(p : Vec) -> Bool {
    if chart is Some(s) && !s.on(p) {
      return false
    }
    pair.within(p)
  }
  // A strict exterior kiss encloses no shared volume. For union
  // or an internal pinch it cannot simply disappear from the result.
  // A linear direction has zero second derivative in the gap
  // numerator. It cannot have a definite Hessian. In particular a
  // whole ruling can touch the infinite plane outside its trims.
  let sections = if open_contacts is Some(contacts) {
    let touches = []
    let sections = field.traces(touches~)
    contacts.append(touches.filter(t => inside(t.point)))
    sections
  } else if external_contacts &&
    field.other is Plane(_, _) &&
    field.net.u.degree >= 2 &&
    field.net.v.degree >= 2 {
    let touches = []
    let sections = field.traces(touches~)
    for t in touches {
      let p = t.point
      if !inside(p) {
        continue
      }
      let (left, right) = if pair.a.patch.surface == Spline(field.net) {
        (pair.a, pair.b)
      } else {
        (pair.b, pair.a)
      }
      guard left.interior(p) &&
        right.interior(p) &&
        t.normal.dot(left.patch.outward(p)) < -1 + 1.0e-10 &&
        t.normal.dot(right.patch.outward(p)) > 1 - 1.0e-10 else {
        fail("Unresolved material at tangent contact")
      }
    }
    sections
  } else {
    field.traces()
  }
  for c in sections {
    let params = []
    for p in pair.events {
      if c.parameter(p) is Some(t) {
        params.push(t)
      }
    }
    for piece in c.pieces(params) {
      if inside(piece.at(pair.station(piece))) {
        guard inside(piece.at(0)) && inside(piece.at(1)) else {
          fail("Unresolved freeform trim event")
        }
        curves.push(piece)
      }
    }
  }
  curves
}

///|
// Split only the projected surface. Its new isocurve supplies trim
// events in addition to the original boundaries. The tracing surface
// keeps the same coordinates across every split.
fn Pair::local_sections(
  pair : Pair,
  trace : @nurbs.Surface,
  target : @nurbs.Surface,
) -> Array[Curve] raise {
  let bounds = spline_limits(trace)
  let result = []
  let internal = []
  fn visit(
    s : @nurbs.Surface,
    events : Array[Vec],
    depth : Int32,
  ) -> Unit raise {
    if !bounds.overlaps(spline_limits(s)) {
      return
    }
    let field = SectionField::new(trace, Spline(s))
    if projectable(s, field.axis) {
      let bounded = { ..pair, events, }
      result.append(bounded.clip_traces(field, Some(Spline(s))))
      return
    }
    guard depth < 8 else { fail("Cannot separate folded spline charts") }
    fn turn(net : @nurbs.Surface) -> Double raise {
      let n = net.at(0.5, 0.5).normal()
      net.at(0, 0.5).normal().dot(n).min(net.at(1, 0.5).normal().dot(n))
    }
    let t = s.transpose()
    let along = turn(s) <= turn(t)
    let chart = if along { s } else { t }
    let (a, b) = chart.split(0.5)
    let seam = spline_edge(a.iso(1))
    let points = events.copy()
    for k in seam.spline_hits(trace) {
      let p = seam.at(k)
      if !points.any(q => near(p, q)) {
        points.push(p)
        if pair.within(p) && !internal.any(q => near(p, q)) {
          internal.push(p)
        }
      }
    }
    visit(if along { a } else { a.transpose() }, points, depth + 1)
    visit(if along { b } else { b.transpose() }, points, depth + 1)
  }
  visit(target, pair.events, 0)
  for p in internal {
    join_chart_traces(result, p)
  }
  result
}

///|
// A computational split is not an authored edge. Join both incident
// pieces without resampling or introducing a selectable vertex.
fn join_chart_traces(curves : Array[Curve], p : Vec) -> Unit raise {
  let ends = []
  for i, c in curves {
    if near(c.at(0), p) {
      ends.push((i, c.reverse()))
    } else if near(c.at(1), p) {
      ends.push((i, c))
    }
  }
  guard ends is [(i, a), (j, b)] else {
    fail("Unresolved section on a spline chart seam")
  }
  if near(a.at(0), b.at(0)) {
    // Closed sections keep two edges with distinct end vertices.
    return
  }
  fn poles(c : Curve) -> Array[Vec] raise {
    match c {
      Trace(ps) => ps
      Line(x, y) => [x, c.at(1.0 / 3), c.at(2.0 / 3), y]
      _ => fail("Unexpected spline chart section")
    }
  }
  let first = poles(a)
  let second = poles(b.reverse())
  guard first.length() + second.length() - 1 <= 3073 else {
    fail("Section exceeds STEP trim capacity")
  }
  curves[i] = Trace(first + second[1:].to_owned())
  ignore(curves.remove(j))
}
