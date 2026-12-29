///|
// Split an image curve into monotone intervals. In particular a circular
// arc seen edge-on can visit the same projected point twice.
priv struct ImageSpan {
  c : Curve
  start : Double
  end : Double
  low : Vec
  high : Vec
  axis : Vec
  straight : Bool
}

///|
fn image_spans(c : Curve) -> Array[ImageSpan] {
  // A Trace assigns each cubic one equal interval. Keep those
  // addresses when splitting at extrema, including shortened ends.
  if c is Trace(poles) {
    let n = poles.length() / 3
    let spans = []
    for i in 0..<n {
      for s in image_spans(span_at(poles, i)) {
        spans.push(ImageSpan::{
          ..s,
          start: (i.to_double() + s.start) / n.to_double(),
          end: (i.to_double() + s.end) / n.to_double(),
        })
      }
    }
    return spans
  }
  let x = v(1, 0, 0)
  let y = v(0, 1, 0)
  let cuts = c.extrema(x) + c.extrema(y)
  cuts.sort()
  let spans = []
  for i in 1..<cuts.length() {
    let a = cuts[i - 1]
    let b = cuts[i]
    if b - a < 1.0e-13 {
      continue
    }
    let p = c.at(a)
    let q = c.at(b)
    let d = q.sub(p)
    if d.length() <= EPS / 8 {
      continue
    }
    let curve = c.trim(a, b)
    let cross = v(-d.y, d.x, 0).unit()
    let straight = curve is Line(_, _) ||
      curve
      .extrema(cross)
      .all(t => curve.at(t).sub(p).dot(cross).abs() < EPS / 16)
    spans.push(ImageSpan::{
      c: curve,
      start: a,
      end: b,
      low: v(p.x.min(q.x), p.y.min(q.y), 0),
      high: v(p.x.max(q.x), p.y.max(q.y), 0),
      axis: if d.x.abs() > d.y.abs() {
        x
      } else {
        y
      },
      straight,
    })
  }
  spans
}

///|
// Two consecutive image spans which continue along both coordinates
// can meet only at their common end. A fitted knot there is not a
// visibility change. Retain reversals, cusps and intervening gaps.
fn ImageSpan::continues(a : ImageSpan, b : ImageSpan) -> Bool {
  if (a.end - b.start).abs() > 1.0e-12 {
    return false
  }
  let d = a.c.at(1).sub(a.c.at(0))
  let e = b.c.at(1).sub(b.c.at(0))
  d.x * e.x >= 0 && d.y * e.y >= 0 && d.dot(e) > 0
}

///|
fn ImageSpan::address(a : ImageSpan, p : Vec) -> Double? {
  if p.x < a.low.x - EPS ||
    p.y < a.low.y - EPS ||
    p.x > a.high.x + EPS ||
    p.y > a.high.y + EPS {
    return None
  }
  // A flat cubic can round to the endpoint for a whole range
  // of parameters. Preserve a known endpoint before inversion.
  for t in [0.0, 1] {
    if a.c.at(t).sub(p).length() < 1.0e-12 {
      return Some(if t == 0 { a.start } else { a.end })
    }
  }
  let t = a.c.root(0, 1, a.axis, p.dot(a.axis)).clamp(min=0, max=1)
  if near(a.c.at(t), p) {
    Some(a.start + t * (a.end - a.start))
  } else {
    None
  }
}

///|
// Intersect one projected curve with the infinite support of a line
// or ellipse. Apply the inverse conjugate-radii matrix before solving
// the unit-circle equation, including for two foreshortened circles.
fn ImageSpan::intersections(
  a : ImageSpan,
  b : ImageSpan,
) -> Array[Double] raise {
  if b.straight {
    let p = b.c.at(0)
    let d = b.c.at(1).sub(p)
    return a.c.pierce(Plane(p, v(-d.y, d.x, 0).unit()))
  }
  guard b.c is Arc(o, x, y, _) else { fail("Expected a conic image") }
  let det = x.cross(y).z
  guard det.abs() > 1.0e-15 * x.length() * y.length() else {
    fail("Singular projected conic")
  }
  let u = v(y.y, -x.y, 0).scale(1 / det)
  let w = v(-y.x, x.x, 0).scale(1 / det)
  let map : Frame = {
    origin: u.scale(-o.x).add(w.scale(-o.y)),
    x: u,
    y: w,
    z: v(0, 0, 0),
  }
  a.c.placed(map).pierce(Cylinder(@solid.identity(), 1))
}

///|
// The barycentric coordinates of a rational quadratic in its
// control triangle are proportional to w0(1-t)², 2w1 t(1-t), w2 t².
// Eliminate t before substituting the other projected path. Nearly
// parallel outlines can otherwise keep overlapping boxes for their
// entire length. The caller checks both bounded parameter ranges.
fn Curve::conic_hits(c : Curve, other : Curve) -> Array[Double]? raise {
  guard c is Rational(net, a, b) && net.basis.degree <= 3 else { return None }
  let hits = []
  for (_, _, poles) in net.spans(a, b) {
    let (p, q, r) = match poles {
      [p, q, r] => (p, q, r)
      [p, u, w, r] => {
        // A common basis for a skin and its offset can elevate an
        // exact conic to degree three. Invert elevation at both ends
        // in homogeneous coordinates about p before implicitization.
        let a = (3.0 * u.weight - p.weight) / 2
        let b = (3.0 * w.weight - r.weight) / 2
        guard a > 0 && (a - b).abs() <= 1.0e-13 * a else { return None }
        let x = u.point.sub(p.point).scale(1.5 * u.weight / a)
        let y = w.point
          .sub(p.point)
          .scale(3.0 * w.weight)
          .sub(r.point.sub(p.point).scale(r.weight))
          .scale(0.5 / b)
        guard x.sub(y).length() < 1.0e-12 else { return None }
        (p, { point: p.point.add(x), weight: a, }, r)
      }
      _ => return None
    }
    let x = q.point.sub(p.point)
    let y = r.point.sub(p.point)
    let d = x.cross(y).z
    guard d.abs() > 1.0e-13 * x.length() * y.length() else { return None }
    let roots = other.polynomial_roots(path => {
      let u = path.relative(p.point, v(y.y, -y.x, 0))
      let w = path.relative(p.point, v(-x.y, x.x, 0))
      let t = path.weight.scale(d).plus(u.plus(w).scale(-1))
      u
      .square()
      .scale(p.weight * r.weight)
      .plus(t.times(w).scale(-4 * q.weight * q.weight))
    })
    hits.append(roots)
  }
  Some(hits)
}

///|
// Opposite rims of a tensor patch can share an injective image
// coordinate. Solve the other coordinate on the original Bézier
// interval. A cubic determinant on a shortened interval can split
// a stationary triple root into several apparent depth changes.
fn Curve::aligned_hits(a : Curve, b : Curve) -> Array[Vec]? {
  guard a is Rational(u, _, _) &&
    b is Rational(w, _, _) &&
    u.basis.degree == 3 &&
    w.basis.degree == 3 &&
    u.poles.length() == 4 &&
    w.poles.length() == 4 else {
    return None
  }
  for (axis, height) in [(v(1, 0, 0), v(0, 1, 0)), (v(0, 1, 0), v(1, 0, 0))] {
    let step = u.poles[3].point.sub(u.poles[0].point).dot(axis)
    if step == 0 {
      continue
    }
    let reverse = w.poles[3].point.sub(w.poles[0].point).dot(axis) * step < 0
    let diff = []
    for i, p in u.poles {
      let q = w.poles[if reverse { 3 - i } else { i }]
      if p.weight != q.weight ||
        p.point.dot(axis) != q.point.dot(axis) ||
        (i > 0 && p.point.sub(u.poles[i - 1].point).dot(axis) * step < 0) {
        break
      }
      diff.push(p.point.sub(q.point).dot(height) * p.weight)
    }
    if diff.length() == 4 {
      return Some(station_roots(diff).map(t => u.at(t).point))
    }
  }
  None
}

///|
// Projective extension of the cubic wall equation. Each Bézout
// entry is a triple product of two homogeneous power coefficients
// and the other curve. Use the first pole as a local origin.
fn Curve::cubic_hits(c : Curve, other : Curve) -> Array[Double]? raise {
  guard c is Rational(net, a, b) && net.basis.degree == 3 else { return None }
  let hits = []
  for (_, _, poles) in net.spans(a, b) {
    let o = poles[0].point
    let path = homogeneous_span(poles.map(p => { ..p, point: p.point.sub(o), }))
    let h = path.coeff.mapi((i, p) => v(p.x, p.y, path.weight.0[i]))
    guard h[3].length() >
      1.0e-13 * h[0].length().max(h[1].length()).max(h[2].length()) else {
      return None
    }
    let roots = other.polynomial_roots(q => {
      fn entry(i : Int32, j : Int32) {
        let m = h[i].cross(h[j])
        q.relative(o, v(m.x, m.y, 0)).plus(q.weight.scale(m.z))
      }
      let ac = entry(3, 0)
      cubic_determinant(
        entry(1, 0),
        entry(2, 0),
        ac,
        ac.plus(entry(2, 1)),
        entry(3, 1),
        entry(3, 2),
      )
    })
    hits.append(roots)
  }
  Some(hits)
}

///|
fn ImageSpan::split_pair(
  a : ImageSpan,
  b : ImageSpan,
  left : Array[Double],
  right : Array[Double],
) -> Unit raise {
  if a.high.x + EPS < b.low.x ||
    b.high.x + EPS < a.low.x ||
    a.high.y + EPS < b.low.y ||
    b.high.y + EPS < a.low.y {
    return
  }
  fn add(p : Vec) {
    if a.address(p) is Some(t) && b.address(p) is Some(k) {
      left.push(t)
      right.push(k)
    }
  }
  // Ends of a partial overlap must survive even if its implicit
  // equation vanishes identically along both curves.
  for p in [a.c.at(0), a.c.at(1), b.c.at(0), b.c.at(1)] {
    add(p)
  }
  if a.c.aligned_hits(b.c) is Some(points) {
    for p in points {
      add(p)
    }
  } else if b.straight || b.c is Arc(_, _, _, _) {
    for t in a.intersections(b) {
      add(a.c.at(t))
    }
  } else if a.straight || a.c is Arc(_, _, _, _) {
    for t in b.intersections(a) {
      add(b.c.at(t))
    }
  } else if b.c is Bezier(_, _, _, _) {
    // The implicit cubic also isolates tangencies at a stationary
    // endpoint, where overlapping boxes need not separate.
    for t in a.c.pierce(Extrusion(b.c, v(0, 0, 1))) {
      add(a.c.at(t))
    }
  } else if a.c is Bezier(_, _, _, _) {
    for t in b.c.pierce(Extrusion(a.c, v(0, 0, 1))) {
      add(b.c.at(t))
    }
  } else if b.c.conic_hits(a.c) is Some(roots) {
    for t in roots {
      add(a.c.at(t))
    }
  } else if a.c.conic_hits(b.c) is Some(roots) {
    for t in roots {
      add(b.c.at(t))
    }
  } else if b.c.cubic_hits(a.c) is Some(roots) {
    for t in roots {
      add(a.c.at(t))
    }
  } else if a.c.cubic_hits(b.c) is Some(roots) {
    for t in roots {
      add(b.c.at(t))
    }
  } else {
    crossings(a.c, b.c, add, monotone=true)
  }
}
