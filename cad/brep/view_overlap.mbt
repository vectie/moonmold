///|
// Keep the original edge addresses. A knot on either edge can fall
// strictly inside a span of the other, including after reversal.
priv struct TrimSpan {
  lo : Double
  hi : Double
  curve : @nurbs.Curve
  box : Limits
}

///|
// A STEP reader can recover a cubic B-spline as a Trace. Encode
// its equal-time pieces exactly before clipping. Trimming a Trace
// directly would redistribute time over the shortened end pieces.
fn Curve::overlap_curve(c : Curve) -> Curve raise {
  let points = match c {
    Trace(ps) => ps
    Bezier(p, q, r, s) => [p, q, r, s]
    _ => return c
  }
  let n = points.length() / 3
  let knots = Array::make(4, 0.0)
  for i in 1..<n {
    knots.append(Array::make(3, i.to_double() / n.to_double()))
  }
  knots.append(Array::make(4, 1.0))
  Rational(
    @nurbs.curve(
      @nurbs.basis(3, knots),
      points.map(point => { point, weight: 1, }),
    ),
    0,
    1,
  )
}

///|
// A normalized span end can lose a bit on a reversed edge. Use
// the original knot only at its exact directed address. Otherwise
// clipping can leave an extra sliver on the far side of a corner.
fn Curve::trim_overlap(c : Curve, lo : Double, hi : Double) -> Curve {
  guard c is Rational(net, a, b) else { return c.trim(lo, hi) }
  fn restore(t : Double) {
    if t > 0 && t < 1 {
      for knot in net.basis.knots {
        if (knot - a) / (b - a) == t {
          return knot
        }
      }
    }
    a * (1 - t) + b * t
  }
  Rational(net, restore(lo), restore(hi))
}

///|
fn Curve::trim_spans(c : Curve) -> Array[TrimSpan] raise {
  guard c.overlap_curve() is Rational(net, a, b) else { return [] }
  let basis = @nurbs.bezier(net.basis.degree)
  let spans = []
  for (lo, hi, row) in net.spans(a, b) {
    let arc = @nurbs.curve(basis, row)
    fn bounds(ps : Array[@nurbs.Pole]) {
      let mut low = ps[0].point
      let mut high = low
      for p in ps {
        let q = p.point
        low = v(low.x.min(q.x), low.y.min(q.y), low.z.min(q.z))
        high = v(high.x.max(q.x), high.y.max(q.y), high.z.max(q.z))
      }
      Limits::{ low, high, }
    }
    // An endpoint can have several preimages on a returning edge.
    // Isolate each visit on a monotone coordinate, keeping the knot
    // addresses intact when the turn falls inside a Bezier span.
    let box = bounds(row)
    let d = box.high.sub(box.low)
    let axis = if d.x >= d.y && d.x >= d.z {
      v(1, 0, 0)
    } else if d.y >= d.z {
      v(0, 1, 0)
    } else {
      v(0, 0, 1)
    }
    let cuts = Curve::Rational(arc, 0, 1).extrema(axis, bernstein=true)
    if cuts.length() == 2 {
      spans.push(TrimSpan::{ lo, hi, curve: arc, box, })
      continue
    }
    fn address(t : Double) {
      lo * (1 - t) + hi * t
    }
    for i in 1..<cuts.length() {
      let x = cuts[i - 1]
      let y = cuts[i]
      if arc.spans(x, y) is [(_, _, ps)] {
        spans.push({
          lo: address(x),
          hi: address(y),
          curve: @nurbs.curve(basis, ps),
          box: bounds(ps),
        })
      }
    }
  }
  spans
}

///|
fn TrimSpan::locate(c : TrimSpan, p : Vec) -> Double? {
  if !c.box.overlaps({ low: p, high: p, }) {
    return None
  }
  let row = c.curve.poles
  if p.sub(row[0].point).length() <= EPS / 16 {
    return Some(0)
  }
  if p.sub(row[row.length() - 1].point).length() <= EPS / 16 {
    return Some(1)
  }
  let t = c.curve.project(p)
  if c.curve.at(t).point.sub(p).length() <= EPS / 16 {
    Some(t)
  } else {
    None
  }
}

///|
// Positive rescaling of weight i by r^i substitutes rt/(1-t+rt).
// Match endpoint speeds to propose r, then verify the entire path.
// Knot insertion, rational retiming and elevation can occur together.
fn matching_trim_span(p : Array[@nurbs.Pole], q : Array[@nurbs.Pole]) -> Bool {
  if bounded_difference(p, q, tol=EPS / 16) {
    return true
  }
  fn speed(row : Array[@nurbs.Pole]) {
    (row.length() - 1).to_double() *
    row[1].point.sub(row[0].point).length() *
    row[1].weight /
    row[0].weight
  }
  let r = if speed(p) == 0 || speed(q) == 0 {
    speed(p.rev()) / speed(q.rev())
  } else {
    speed(q) / speed(p)
  }
  guard r > 0 && r.is_finite() && r != 1 else { return false }
  let mut scale = 1.0
  let adjusted = []
  for pole in p {
    let weight = pole.weight * scale
    guard weight > 0 && weight.is_finite() else { return false }
    adjusted.push(@nurbs.Pole::{ ..pole, weight, })
    scale *= r
  }
  bounded_difference(adjusted, q, tol=EPS / 16)
}

///|
// Endpoint projections only propose a correspondence. The Bernstein
// controls of the homogeneous difference bound its full spatial error.
fn TrimSpan::common(
  a : TrimSpan,
  b : TrimSpan,
  left : Array[(Double, Double)],
  right : Array[(Double, Double)],
) -> Unit {
  if !a.box.overlaps(b.box) {
    return
  }
  let stops : Array[(Double, Double)] = []
  for t in [0.0, 1.0] {
    if b.locate(a.curve.at(t).point) is Some(u) {
      stops.push((t, u))
    }
    if a.locate(b.curve.at(t).point) is Some(u) {
      stops.push((u, t))
    }
  }
  for i, (x, u) in stops {
    for j in 0..<i {
      let (y, w) = stops[j]
      if x == y || u == w {
        continue
      }
      guard a.curve.spans(x, y) is [(_, _, p)] &&
        b.curve.spans(u, w) is [(_, _, q)] &&
        matching_trim_span(p, q) else {
        continue
      }
      fn range(s : TrimSpan, t : Double, k : Double) {
        fn at(v : Double) {
          s.lo * (1 - v) + s.hi * v
        }
        (at(t.min(k)), at(t.max(k)))
      }
      left.push(range(a, x, y))
      right.push(range(b, u, w))
      return
    }
  }
}

///|
fn trim_union(ranges : Array[(Double, Double)]) -> Array[(Double, Double)] {
  ranges.sort_by((a, b) => a.0.compare(b.0))
  let result : Array[(Double, Double)] = []
  for (lo, hi) in ranges {
    if result.last() is Some((a, b)) && lo <= b {
      result[result.length() - 1] = (a, hi.max(b))
    } else {
      result.push((lo, hi))
    }
  }
  result
}

///|
// Index both directions. An edge with a collapsed projection can
// still be the boundary of a face met by the other path in space.
type SharedTrims = Map[(Int32, Int32, Int32, Int32), Array[(Double, Double)]]

///|
fn shared_trims(
  bodies : Array[Body],
  bounds : Array[Limits],
) -> SharedTrims raise {
  let result : SharedTrims = Map([])
  if bodies.length() < 2 {
    return result
  }
  let pieces = bodies.map(b => b.edges.map(e => e.curve.trim_spans()))
  for i, first in pieces {
    for j in 0..<i {
      if !bounds[i].overlaps(bounds[j]) {
        continue
      }
      for a, us in first {
        if us.is_empty() {
          continue
        }
        for b, vs in pieces[j] {
          if vs.is_empty() {
            continue
          }
          let left = []
          let right = []
          for u in us {
            for w in vs {
              u.common(w, left, right)
            }
          }
          if !left.is_empty() {
            result[(i, a, j, b)] = trim_union(left)
            result[(j, b, i, a)] = trim_union(right)
          }
        }
      }
    }
  }
  result
}

///|
fn trim_gaps(ranges : Array[(Double, Double)]) -> Array[(Double, Double)] {
  let gaps = []
  let mut last = 0.0
  for (lo, hi) in ranges {
    if lo > last {
      gaps.push((last, lo))
    }
    last = hi
  }
  if last < 1 {
    gaps.push((last, 1.0))
  }
  gaps
}

///|
// Retain the overlap endpoints on the unprojected edge. Except for
// pairs inside the common locus, keep testing every image crossing.
// Each path already receives its own self-intersections.
fn ViewPath::trim_images(
  path : ViewPath,
  ranges : Array[(Double, Double)],
  image : Frame,
) -> Array[(Bool, ImageSpan)] raise {
  let curve = path.curve.overlap_curve()
  let result = []
  fn emit(lo : Double, hi : Double, common : Bool) {
    for span in image_spans(curve.trim_overlap(lo, hi).placed(image)) {
      result.push(
        (
          common,
          ImageSpan::{
            ..span,
            start: lo + span.start * (hi - lo),
            end: lo + span.end * (hi - lo),
          },
        ),
      )
    }
  }
  for (lo, hi) in ranges {
    path.cuts.push(lo)
    path.cuts.push(hi)
    emit(lo, hi, true)
  }
  for (lo, hi) in trim_gaps(ranges) {
    emit(lo, hi, false)
  }
  result
}

///|
fn ViewPath::depth_stops(
  path : ViewPath,
  s : ViewSupport,
  body : Body,
  shared : SharedTrims,
) -> Unit raise {
  let face = s.domain.patch.surface
  let ranges = []
  if path.edge is Some(i) && face is Spline(_) {
    for wire in body.faces[s.face].loops {
      for side in wire {
        if shared.get((path.body, i, s.owner, side.edge)) is Some(runs) {
          ranges.append(runs)
        }
      }
    }
  }
  if ranges.is_empty() {
    path.cuts.append(path.curve.view_hits(face))
  } else if face is Spline(net) {
    path.curve.unshared_hits(net, trim_union(ranges), path.cuts)
  }
}

///|
// A side wall can end at the shared corner, or the underlying
// support can continue past its trim. In every other case, solve
// the remaining interval and restore the original edge parameter.
fn Curve::unshared_hits(
  c : Curve,
  net : @nurbs.Surface,
  common : Array[(Double, Double)],
  cuts : Array[Double],
) -> Unit raise {
  for (lo, hi) in common {
    cuts.push(lo)
    cuts.push(hi)
  }
  let gaps = trim_gaps(common)
  if gaps.is_empty() {
    return
  }
  let curve = c.overlap_curve()
  for (lo, hi) in gaps {
    let tail = curve.trim_overlap(lo, hi)
    if (lo > 0 && tail.leaves_corner(net, 0)) ||
      (hi < 1 && tail.leaves_corner(net, 1)) ||
      tail.sheet_pcurve(net) is Some(_) {
      continue
    }
    for t in tail.view_hits(Spline(net)) {
      cuts.push(lo + t * (hi - lo))
    }
  }
}

///|
// At the end of a partial overlap the remaining path may run
// tangentially away from a wall corner. A plane through the corner
// must place all other controls strictly on opposite sides. Positive
// weights then exclude any further crossing along this tail.
fn Curve::leaves_corner(c : Curve, s : @nurbs.Surface, t : Double) -> Bool {
  let p = c.at(t)
  let corner = [s.net[0], s.net[s.net.length() - 1]].any(row => {
    row[0].point.sub(p).length() < 1.0e-12 ||
    row[row.length() - 1].point.sub(p).length() < 1.0e-12
  })
  guard corner else { return false }
  let rays = []
  for i, row in s.net {
    for j, pole in row {
      let d = pole.point.sub(p)
      if (i == 0 || i + 1 == s.net.length()) &&
        (j == 0 || j + 1 == row.length()) &&
        d.length() < 1.0e-12 {
        continue
      }
      rays.push(d)
    }
  }
  match c {
    Line(_, _) => rays.push(p.sub(c.at(1 - t)))
    Rational(net, x, y) =>
      for (lo, hi, row) in net.spans(x, y) {
        for i, pole in row {
          if (lo == t && i == 0) || (hi == t && i + 1 == row.length()) {
            continue
          }
          rays.push(p.sub(pole.point))
        }
      }
    _ => return false
  }
  hulls_apart([v(0, 0, 0)], rays, [c.derivative(t).scale(2 * t - 1)])
}
