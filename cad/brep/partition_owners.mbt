///|
// Every cell of a subdivision of a connected region touches an
// internal seam, unless both sides consist of one face. Between seam
// events, the two incident owners are constant. Use this fact instead
// of sampling the interior of a possibly narrow or perforated face.
priv struct Divider {
  path : CurveCuts
  forward : Int32
  backward : Int32
}

///|
priv struct CurveCuts {
  curve : Curve
  cuts : Array[Double]
  shared : Array[(Double, Double)]
}

///|
fn CurveCuts::new(curve : Curve) -> CurveCuts {
  { curve, cuts: [0, 1], shared: [], }
}

///|
fn dividers(body : Body, ids : Array[Int32]) -> Array[Divider] {
  let out = []
  for i in ids {
    for w in body.faces[i].loops {
      for u in w {
        let e = body.edges[u.edge]
        if u.forward && e.faces is [a, b] && ids.contains(a) && ids.contains(b) {
          out.push(Divider::{
            path: CurveCuts::new(e.curve),
            forward: i,
            backward: if i == a {
              b
            } else {
              a
            },
          })
        }
      }
    }
  }
  out
}

///|
// Each interval is monotone in all three coordinates. The endpoints
// give a conservative box even for a rational arc folded in projection.
fn Curve::monotone_spans(c : Curve) -> Array[(Double, Double)] {
  let xs = c.extrema(v(1, 0, 0)) + c.extrema(v(0, 1, 0)) + c.extrema(v(0, 0, 1))
  xs.sort()
  let parts = []
  for i in 1..<xs.length() {
    if xs[i] > xs[i - 1] {
      parts.push((xs[i - 1], xs[i]))
    }
  }
  parts
}

///|
// A straight divider can be a rational iso-curve. Bound both normal
// projections at their extrema before using its supporting planes.
// Roots at extrema include tangencies that never change sign.
fn straight_events(a : CurveCuts, b : CurveCuts) -> Bool {
  let origin = a.curve.at(0)
  let chord = a.curve.at(1).sub(origin)
  if chord.length() <= EPS {
    return false
  }
  let axis = chord.unit()
  let x = perpendicular(axis)
  let directions = [x, axis.cross(x)]
  for n in directions {
    if a.curve
      .extrema(n)
      .any(t => a.curve.at(t).sub(origin).dot(n).abs() > EPS / 32) {
      return false
    }
  }
  projected_events(a, b, origin, directions)
  true
}

///|
fn projected_events(
  a : CurveCuts,
  b : CurveCuts,
  origin : Vec,
  directions : Array[Vec],
) -> Unit {
  let c = b.curve
  fn event(t : Double) {
    if a.curve.parameter(c.at(t)) is Some(u) {
      a.cuts.push(u)
      b.cuts.push(t)
    }
  }
  for n in directions {
    let xs = c.extrema(n)
    for i, t in xs {
      let h = c.at(t).sub(origin).dot(n)
      if h.abs() <= EPS / 32 {
        event(t)
      } else if i > 0 {
        let prev = c.at(xs[i - 1]).sub(origin).dot(n)
        if prev.abs() > EPS / 32 && h * prev < 0 {
          event(c.root(xs[i - 1], t, n, origin.dot(n)))
        }
      }
    }
  }
}

///|
// A return can have no affine coordinate along the cut. If the cut
// lies in a plane and the other span crosses it, isolate the plane
// roots first and keep only points on both spatial curves.
fn planar_events(a : CurveCuts, b : CurveCuts, c : @nurbs.Curve) -> Bool {
  let origin = c.poles[0].point
  let axis = c.poles[c.basis.degree].point.sub(origin).unit()
  let mut normal = v(0, 0, 0)
  for p in c.poles {
    let n = axis.cross(p.point.sub(origin))
    if n.length() > normal.length() {
      normal = n
    }
  }
  guard normal.length() > EPS else { return false }
  let n = normal.unit()
  // A fitted rim can cross a planar contour or just touch it. Each
  // span must leave the plane or there could be an interval of contact.
  guard c.poles.all(p => p.point.sub(origin).dot(n).abs() <= EPS / 1024) &&
    b.curve.extrema(n).any(t => b.curve.at(t).sub(origin).dot(n).abs() > EPS) else {
    return false
  }
  if b.curve is Trace(poles) {
    for i in 0..<(poles.length() / 3) {
      if [0, 1, 2, 3].all(j => {
          poles[3 * i + j].sub(origin).dot(n).abs() <= EPS / 32
        }) {
        return false
      }
    }
  }
  projected_events(a, b, origin, [n])
  true
}

///|
// A common projection is affine iff N(t) - W(t) * chord(t) has
// zero projection. Elevate the homogeneous numerator by one degree
// and compare every coefficient with the product on the same basis.
fn chord_offsets(path : @nurbs.Curve) -> Array[Vec] {
  let ps = path.poles
  let n = path.basis.degree
  Array::makei(n, i => {
    let a = (n - i).to_double() * ps[i + 1].weight
    let b = (i + 1).to_double() * ps[i].weight
    ps[i + 1].point
    .sub(ps[0].point)
    .scale(a / (a + b))
    .add(ps[i].point.sub(ps[n].point).scale(b / (a + b)))
  })
}

///|
// The rational difference is (P*V-Q*W)/(W*V). Subtract the two
// positions before summing to avoid cancellation after a translation.
fn divider_gap(
  a : Array[@nurbs.Pole],
  b : Array[@nurbs.Pole],
) -> @nurbs.Curve raise {
  let weights = bernstein_product(a.map(p => p.weight), b.map(p => p.weight))
  let poles = control_differences(a, b).mapi((i, point) => @nurbs.Pole::{
    point,
    weight: weights[i],
  })
  @nurbs.curve(@nurbs.bezier(poles.length() - 1), poles)
}

///|
// Bound the complete separation by its control hull. Adjacent
// intervals within roundoff represent one event at a double root.
// A gap outside this band separates the two ends of a thin lens.
fn contact_bands(
  gap : @nurbs.Curve,
  precision : Double,
) -> Array[(Double, Double)] raise {
  let intervals : Array[(Double, Double)] = []
  fn visit(g : @nurbs.Curve, lo : Double, hi : Double) -> Unit raise {
    let mut small = true
    for axis in [v(1, 0, 0), v(0, 1, 0), v(0, 0, 1)] {
      let first = g.poles[0].point.dot(axis)
      let mut a = first
      let mut b = first
      for p in g.poles {
        let d = p.point.dot(axis)
        a = a.min(d)
        b = b.max(d)
      }
      if a > precision / 2 || b < -precision / 2 {
        return
      }
      if a < -precision || b > precision {
        small = false
      }
    }
    if small {
      let k = intervals.length() - 1
      if k >= 0 && intervals[k].1 == lo {
        intervals[k] = (intervals[k].0, hi)
      } else {
        intervals.push((lo, hi))
      }
      return
    }
    let mid = (lo + hi) / 2
    guard mid > lo && mid < hi else { fail("Unresolved divider contact") }
    let (a, b) = g.split(0.5)
    visit(a, lo, mid)
    visit(b, mid, hi)
  }
  visit(gap, 0, 1)
  intervals
}

///|
// If both curves have an affine coordinate in the same direction,
// every intersection has the same station on that axis. Solve the
// remaining separation on the common interval. Spatial boxes alone
// can stay in contact along an entire neighbourhood of a double root.
fn aligned_divider_events(a : CurveCuts, b : CurveCuts) -> Bool raise {
  fn single(c : Curve) -> @nurbs.Curve? raise {
    guard c is (Bezier(_, _, _, _) | Rational(_, _, _)) &&
      recovery_spans(c) is [path] &&
      path.poles.length() == path.basis.degree + 1 else {
      return None
    }
    Some(path)
  }
  let first = single(a.curve)
  let second = single(b.curve)
  if (
      first is Some(c) &&
      (second is Some(_) || b.curve is Trace(_)) &&
      planar_events(a, b, c)
    ) ||
    (
      second is Some(d) &&
      (first is Some(_) || a.curve is Trace(_)) &&
      planar_events(b, a, d)
    ) {
    return true
  }
  guard first is Some(c) && second is Some(d) else { return false }
  // An affine coordinate is perpendicular to each control point's
  // deviation from its station on the chord. Work in the local frame.
  let precision = EPS / 1024
  let basis : Array[Vec] = []
  fn residual(p : Vec) -> Vec {
    basis.fold(init=p, (q, n) => q.sub(n.scale(q.dot(n))))
  }
  let offsets = chord_offsets(c) + chord_offsets(d)
  // Two consecutive poles can be nearly collinear. Pivot on the
  // largest remaining deviation so STEP rounding on a short span
  // cannot decide the direction for both curves.
  for _ in 0..<2 {
    let mut pivot = v(0, 0, 0)
    for delta in offsets {
      let next = residual(delta)
      if next.length() > pivot.length() {
        pivot = next
      }
    }
    if pivot.length() <= precision {
      break
    }
    basis.push(pivot.unit())
  }
  let origin = a.curve.at(0)
  let chord = a.curve.at(1).sub(origin)
  let dir = residual(chord)
  guard dir.length() > EPS else { return false }
  let axis = dir.unit()
  guard offsets.all(delta => delta.dot(axis).abs() <= precision) else {
    return false
  }
  let span = chord.dot(axis)
  guard span > EPS else { return false }
  let u = b.curve.at(0).sub(origin).dot(axis)
  let w = b.curve.at(1).sub(origin).dot(axis)
  guard (w - u).abs() > EPS else { return false }
  let lo = u.min(w).max(0)
  let hi = u.max(w).min(span)
  guard hi - lo > EPS else { return false }
  let l = lo / span
  let r = hi / span
  let s = (lo - u) / (w - u)
  let t = (hi - u) / (w - u)
  let gap = divider_gap(c.spans(l, r)[0].2, d.spans(s, t)[0].2)
  guard gap.poles.any(p => p.point.length() > EPS) else { return false }
  for (start, stop) in contact_bands(gap, precision) {
    let x = if start == 0 {
      0.0
    } else if stop == 1 {
      1.0
    } else {
      (start + stop) / 2
    }
    let i = l + x * (r - l)
    let j = s + x * (t - s)
    guard near(a.curve.at(i), b.curve.at(j)) else {
      fail("Unresolved divider station")
    }
    a.cuts.push(i)
    b.cuts.push(j)
  }
  true
}

///|
fn curve_events(
  a : CurveCuts,
  b : CurveCuts,
  share : (Bool) -> Unit,
) -> Unit raise {
  let c = a.curve
  let d = b.curve
  let common : Array[(Double, Double)] = []
  for p in [c.at(0), c.at(1), d.at(0), d.at(1)] {
    if c.parameter(p) is Some(t) &&
      d.parameter(p) is Some(s) &&
      !common.any(pair => near(c.at(pair.0), p)) {
      common.push((t, s))
      a.cuts.push(t)
      b.cuts.push(s)
    }
  }
  if common is [(t, s), (u, w)] &&
    sheet_boundaries_agree(
      recovery_spans(c.trim(t, u)),
      recovery_spans(d.trim(s, w)),
    ) {
    // Match the same side of a shared directed interval, never the
    // opposite faces that merely meet there.
    share((t < u) == (s < w))
    a.shared.push((t.min(u), t.max(u)))
    b.shared.push((s.min(w), s.max(w)))
    return
  }
  if straight_events(a, b) ||
    straight_events(b, a) ||
    aligned_divider_events(a, b) {
    return
  }
  // Two independently fitted traces can differ by 0.04 EPS at a
  // common point. Allow both fitting errors when pruning boxes.
  let gap = if c is Trace(_) && d is Trace(_) { EPS / 16 } else { EPS / 32 }
  let mut budget = 12000
  fn visit(t : Double, u : Double, s : Double, w : Double) -> Unit raise {
    let p = c.at(t)
    let q = c.at(u)
    let r = d.at(s)
    let h = d.at(w)
    fn separated(x : Double, y : Double, l : Double, k : Double) {
      x.min(y) > l.max(k) + gap || l.min(k) > x.max(y) + gap
    }
    if separated(p.x, q.x, r.x, h.x) ||
      separated(p.y, q.y, r.y, h.y) ||
      separated(p.z, q.z, r.z, h.z) {
      return
    }
    budget -= 1
    guard budget >= 0 else {
      fail("Unresolved intersection of dividing curves")
    }
    let x = p.sub(q).length()
    let y = r.sub(h).length()
    if x.max(y) < EPS / 8 {
      if near(c.at((t + u) / 2), d.at((s + w) / 2)) {
        a.cuts.push((t + u) / 2)
        b.cuts.push((s + w) / 2)
      }
    } else if x >= y {
      visit(t, (t + u) / 2, s, w)
      visit((t + u) / 2, u, s, w)
    } else {
      visit(t, u, s, (s + w) / 2)
      visit(t, u, (s + w) / 2, w)
    }
  }
  let intervals = d.monotone_spans()
  for (t, u) in c.monotone_spans() {
    for (s, w) in intervals {
      visit(t, u, s, w)
    }
  }
}

///|
fn divider_owners(
  seams : Array[Divider],
  body : Body,
  ids : Array[Int32],
  link : (Int32, Int32) -> Unit,
) -> Unit raise {
  let domains = ids.map(i => body.patch(body.faces[i]).domain())
  for seam in seams {
    let e = seam.path
    e.cuts.sort()
    let mut lo = 0.0
    for hi in e.cuts {
      if near(e.curve.at(lo), e.curve.at(hi)) {
        continue
      }
      let t = (lo + hi) / 2
      lo = hi
      if e.shared.any(range => t > range.0 && t < range.1) {
        continue
      }
      let p = e.curve.at(t)
      let owners = []
      for i, d in domains {
        if d.contains(p) && !d.border(p) {
          owners.push(ids[i])
        }
      }
      guard owners is [j] else {
        fail("Indeterminate owner on a dividing curve")
      }
      link(seam.forward, j)
      link(seam.backward, j)
    }
  }
}

///|
fn partition_owners(
  a : Body,
  left : Array[Int32],
  b : Body,
  right : Array[Int32],
) -> Array[(Int32, Int32)] raise {
  if left is [i] && right is [j] {
    return [(i, j)]
  }
  let first = dividers(a, left)
  let second = dividers(b, right)
  let pairs = []
  fn link(i : Int32, j : Int32) {
    if !pairs.contains((i, j)) {
      pairs.push((i, j))
    }
  }
  for c in first {
    for d in second {
      curve_events(c.path, d.path, same => {
        link(c.forward, if same { d.forward } else { d.backward })
        link(c.backward, if same { d.backward } else { d.forward })
      })
    }
  }
  divider_owners(first, b, right, link)
  divider_owners(second, a, left, (j, i) => link(i, j))
  guard left.all(i => pairs.any(p => p.0 == i)) &&
    right.all(j => pairs.any(p => p.1 == j)) else {
    fail("Incomplete coverage of sheet partitions")
  }
  pairs
}
