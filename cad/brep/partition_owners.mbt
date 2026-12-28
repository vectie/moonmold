///|
// Every cell of a subdivision of a connected region touches an
// internal seam, unless both sides consist of one face. Between seam
// events, the two incident owners are constant. Use this fact instead
// of sampling the interior of a possibly narrow or perforated face.
priv struct Divider {
  curve : Curve
  forward : Int32
  backward : Int32
  cuts : Array[Double]
  shared : Array[(Double, Double)]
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
            curve: e.curve,
            forward: i,
            backward: if i == a {
              b
            } else {
              a
            },
            cuts: [0, 1],
            shared: [],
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
fn straight_events(a : Divider, b : Divider) -> Bool {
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
  true
}

///|
// If both curves have an affine coordinate in the same direction,
// every intersection has the same station on that axis. Solve the
// remaining separation on the common interval. Spatial boxes alone
// can stay in contact along an entire neighbourhood of a double root.
fn aligned_divider_events(a : Divider, b : Divider) -> Bool raise {
  fn single(c : Curve) -> @nurbs.Curve? raise {
    guard c is (Bezier(_, _, _, _) | Rational(_, _, _)) &&
      recovery_spans(c) is [path] &&
      path.basis.degree <= 3 &&
      path.poles.length() == path.basis.degree + 1 &&
      path.poles.all(p => p.weight == path.poles[0].weight) else {
      return None
    }
    Some(path)
  }
  guard single(a.curve) is Some(c) && single(b.curve) is Some(d) else {
    return false
  }
  // An affine coordinate is perpendicular to each control point's
  // deviation from its station on the chord. Work in the local frame.
  let precision = EPS / 1024
  let basis : Array[Vec] = []
  fn residual(p : Vec) -> Vec {
    basis.fold(init=p, (q, n) => q.sub(n.scale(q.dot(n))))
  }
  for path in [c, d] {
    let n = path.basis.degree
    let o = path.poles[0].point
    let chord = path.poles[n].point.sub(o)
    for i in 1..<n {
      let delta = path.poles[i].point
        .sub(o)
        .sub(chord.scale(i.to_double() / n.to_double()))
      let off = residual(delta)
      if off.length() > precision {
        if basis.length() == 2 {
          return false
        }
        basis.push(off.unit())
      }
    }
  }
  let origin = a.curve.at(0)
  let dir = residual(a.curve.at(1).sub(origin))
  guard dir.length() > EPS else { return false }
  let axis = dir.unit()
  // Verify the proposed projection on every pole, also when the
  // two deviations used for the basis were almost parallel.
  for path in [c, d] {
    let n = path.basis.degree
    let o = path.poles[0].point
    let h = path.poles[n].point.sub(o).dot(axis)
    guard h.abs() > EPS else { return false }
    for i in 1..<n {
      let station = path.poles[i].point.sub(o).dot(axis)
      guard (station - h * i.to_double() / n.to_double()).abs() <= precision else {
        return false
      }
    }
  }
  let u = b.curve.at(0).sub(origin).dot(axis)
  let w = b.curve.at(1).sub(origin).dot(axis)
  guard (w - u).abs() > EPS else { return false }
  let lo = u.min(w).max(0)
  let hi = u.max(w).min(dir.length())
  guard hi - lo > EPS else { return false }
  let l = lo / dir.length()
  let r = hi / dir.length()
  let s = (lo - u) / (w - u)
  let t = (hi - u) / (w - u)
  fn local_path(path : @nurbs.Curve, x : Double, y : Double) -> Path {
    homogeneous_span(
      path.spans(x, y)[0].2.map(p => { point: p.point.sub(origin), weight: 1, }),
    )
  }
  let p = local_path(c, l, r)
  let q = local_path(d, s, t)
  let components = []
  let mut largest = EPS
  let mut gap = Poly([])
  for n in [v(1, 0, 0), v(0, 1, 0), v(0, 0, 1)] {
    let diff = p.dot(n).plus(q.dot(n).scale(-1))
    components.push(diff)
    for coeff in diff.0 {
      if coeff.abs() > largest {
        largest = coeff.abs()
        gap = diff
      }
    }
  }
  if gap.0.is_empty() {
    return false
  }
  // Decimal STEP coordinates can split a double root. Collapse the
  // interval only if *each* component stays within roundoff throughout,
  // including its interior extrema. A thin lens still has two events.
  fn same_contact(lo : Double, hi : Double) -> Bool {
    components.all(f => {
      (f.diff().roots() + [lo, hi]).all(x => {
        x < lo || x > hi || f.value(x).abs() <= precision
      })
    })
  }
  let candidates = gap.roots() + gap.diff().roots()
  candidates.sort()
  let mut previous = None
  for x in candidates {
    let i = l + x * (r - l)
    let j = s + x * (t - s)
    if near(a.curve.at(i), b.curve.at(j)) {
      if previous is Some(y) && same_contact(y, x) {
        continue
      }
      previous = Some(x)
      a.cuts.push(i)
      b.cuts.push(j)
    }
  }
  true
}

///|
fn divider_events(
  a : Divider,
  b : Divider,
  link : (Int32, Int32) -> Unit,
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
    let same = (t < u) == (s < w)
    link(a.forward, if same { b.forward } else { b.backward })
    link(a.backward, if same { b.backward } else { b.forward })
    a.shared.push((t.min(u), t.max(u)))
    b.shared.push((s.min(w), s.max(w)))
    return
  }
  if straight_events(a, b) ||
    straight_events(b, a) ||
    aligned_divider_events(a, b) {
    return
  }
  let mut budget = 12000
  fn visit(t : Double, u : Double, s : Double, w : Double) -> Unit raise {
    budget -= 1
    guard budget >= 0 else {
      fail("Unresolved intersection of dividing curves")
    }
    let p = c.at(t)
    let q = c.at(u)
    let r = d.at(s)
    let h = d.at(w)
    fn separated(x : Double, y : Double, l : Double, k : Double) {
      x.min(y) > l.max(k) + EPS / 32 || l.min(k) > x.max(y) + EPS / 32
    }
    if separated(p.x, q.x, r.x, h.x) ||
      separated(p.y, q.y, r.y, h.y) ||
      separated(p.z, q.z, r.z, h.z) {
      return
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
  for e in seams {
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
      link(e.forward, j)
      link(e.backward, j)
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
      divider_events(c, d, link)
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
