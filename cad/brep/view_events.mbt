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
fn ImageSpan::event(a : ImageSpan, p : Vec, cuts : Array[Double]) -> Unit {
  if p.x < a.low.x - EPS ||
    p.y < a.low.y - EPS ||
    p.x > a.high.x + EPS ||
    p.y > a.high.y + EPS {
    return
  }
  let t = a.c.root(0, 1, a.axis, p.dot(a.axis)).clamp(min=0, max=1)
  if near(a.c.at(t), p) {
    cuts.push(a.start + t * (a.end - a.start))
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
    a.event(p, left)
    b.event(p, right)
  }
  // Ends of a partial overlap must survive even if its implicit
  // equation vanishes identically along both curves.
  for p in [a.c.at(0), a.c.at(1), b.c.at(0), b.c.at(1)] {
    add(p)
  }
  if b.straight || b.c is Arc(_, _, _, _) {
    for t in a.intersections(b) {
      add(a.c.at(t))
    }
  } else if a.straight || a.c is Arc(_, _, _, _) {
    for t in b.intersections(a) {
      add(b.c.at(t))
    }
  } else {
    crossings(a.c, b.c, add)
  }
}
