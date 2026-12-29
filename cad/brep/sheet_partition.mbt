///|
// The corner inversion only proposes a rectangular restriction. Compare
// the complete rational nets, including weights, on a common basis.
fn sheet_restriction(parent : Face, child : Face) -> Bool raise {
  guard parent.surface is Spline(s) && child.surface is Spline(t) else {
    return false
  }
  if same_support(parent.surface, child.surface) {
    return parent.positive == child.positive
  }
  if parent.positive == child.positive &&
    (same_exchange_strip(s, t) || same_exchange_strip(t, s)) {
    return true
  }
  let p = t.net[0][0].point
  let q = t.net[t.net.length() - 1][t.net[0].length() - 1].point
  // Positive weights bound the entire image by the control hull.
  for point in [p, q] {
    for axis in [v(1, 0, 0), v(0, 1, 0), v(0, 0, 1)] {
      let x = point.dot(axis)
      if !s.net.any(r => r.any(w => w.point.dot(axis) <= x + EPS)) ||
        !s.net.any(r => r.any(w => w.point.dot(axis) >= x - EPS)) {
        return false
      }
    }
  }
  let (u, w) = s.project(p)
  if s.at(u, w).point.sub(p).length() > EPS {
    return false
  }
  let (x, y) = s.project(q)
  if (u - x).abs() < 1.0e-11 ||
    (w - y).abs() < 1.0e-11 ||
    s.at(x, y).point.sub(q).length() > EPS {
    return false
  }
  let crop = s.trim(u.min(x), u.max(x), w.min(y), w.max(y))
  let forward = (u < x) == (w < y)
  let patch = crop.oriented(U0, u < x, w > y)
  let a = if forward == (parent.positive == child.positive) {
    patch
  } else {
    patch.transpose()
  }
  if a.net[0][a.net[0].length() - 1].point
    .sub(t.net[0][t.net[0].length() - 1].point)
    .length() >
    EPS {
    return false
  }
  equivalent_patch(a, t)
}

///|
// A directed edge may have acquired new vertices on export. Keep
// exact segments so a chord, bulge or reversed use cannot match merely
// because its endpoints coincide.
fn recovery_spans(c : Curve) -> Array[@nurbs.Curve] raise {
  fn bezier(ps : Array[Vec]) -> @nurbs.Curve raise {
    @nurbs.curve(
      @nurbs.bezier(ps.length() - 1),
      ps.map(point => { point, weight: 1.0, }),
    )
  }
  match c {
    Line(a, b) => [bezier([a, b])]
    Bezier(a, b, d, e) => [bezier([a, b, d, e])]
    Trace(ps) =>
      Array::makei(ps.length() / 3, i => bezier(ps[i * 3:i * 3 + 4].to_owned()))
    Rational(net, lo, hi) => {
      // An adjacent face can place a new trim vertex just past a
      // repeated knot. Normalize in the original parameter range
      // before either split changes the scale of the other end.
      let a = recovery_knot(net, lo.min(hi), None)
      let b = recovery_knot(net, lo.max(hi), None)
      guard b > a else { fail("Collapsed recovery interval") }
      let head = if b == 1 { net } else { net.split(b).0 }
      let part = if a == 0 { head } else { head.split(a / b).1 }
      if lo < hi {
        [part]
      } else {
        [
          @nurbs.curve(
            @nurbs.basis(
              part.basis.degree,
              part.basis.knots.rev().map(t => 1 - t),
            ),
            part.poles.rev(),
          ),
        ]
      }
    }
    Arc(o, _, _, angle) => {
      let n = (angle.abs() / (@math.PI / 2)).ceil().to_int()
      guard n > 0 else { fail("Empty circular boundary") }
      let w = @math.cos(angle / (2 * n.to_double()))
      Array::makei(n, i => {
        let a = i.to_double() / n.to_double()
        let b = (i + 1).to_double() / n.to_double()
        let mid = o.add(c.at((a + b) / 2).sub(o).scale(1 / w))
        @nurbs.curve(@nurbs.bezier(2), [
          { point: c.at(a), weight: 1, },
          { point: mid, weight: w, },
          { point: c.at(b), weight: 1, },
        ])
      })
    }
  }
}

///|
fn sheet_perimeter(
  body : Body,
  ids : Array[Int32],
) -> Array[@nurbs.Curve] raise {
  guard sheet_islands(body, ids) is [(_, perimeter)] else {
    fail("Disconnected sheet faces")
  }
  perimeter
}

///|
fn sheet_islands(
  body : Body,
  ids : Array[Int32],
) -> Array[(Array[Int32], Array[@nurbs.Curve])] raise {
  // Cancel only actual paired uses of the same topological edge.
  let parts = []
  let visited = []
  for seed in ids {
    if visited.contains(seed) {
      continue
    }
    let outer = []
    let seen = [seed]
    for i = 0; i < seen.length(); i = i + 1 {
      let f = seen[i]
      for wire in body.faces[f].loops {
        for e in wire {
          let edge = body.edges[e.edge]
          guard edge.faces is [a, b] && a != b else {
            fail("Unpaired sheet edge")
          }
          let other = if a == f { b } else { a }
          if ids.contains(other) {
            if !seen.contains(other) {
              seen.push(other)
            }
          } else {
            let c = if e.forward { edge.curve } else { edge.curve.reverse() }
            outer.append(recovery_spans(c))
          }
        }
      }
    }
    guard !outer.is_empty() else { fail("Missing sheet perimeter") }
    visited.append(seen)
    parts.push((seen, outer))
  }
  parts
}

///|
// Splitting a few ulps away from a saturated knot leaves an extra
// span after normalization, sometimes with an invalid multiplicity.
fn recovery_station(c : @nurbs.Curve, p : Vec) -> Double {
  recovery_knot(c, c.project(p), Some(p))
}

///|
fn recovery_knot(c : @nurbs.Curve, u : Double, p : Vec?) -> Double {
  for t in c.basis.knots {
    if t == u {
      return u
    }
    if (t - u).abs() < 1.0e-11 &&
      near(
        c.at(t).point,
        match p {
          Some(point) => point
          None => c.at(u).point
        },
      ) {
      return t
    }
  }
  u
}

///|
fn recovery_prefix(
  c : @nurbs.Curve,
  end : Vec,
) -> (@nurbs.Curve, @nurbs.Curve?)? raise {
  if c.poles[c.poles.length() - 1].point.sub(end).length() <= EPS {
    return Some((c, None))
  }
  let t = recovery_station(c, end)
  guard t > 1.0e-12 && t < 1 - 1.0e-12 && c.at(t).point.sub(end).length() <= EPS else {
    return None
  }
  let (first, rest) = c.split(t)
  Some((first, Some(rest)))
}

///|
// Consume the shorter of two directed intervals. Keep the remainder
// on its own side for both topological splits and spline knot splits.
fn common_prefix(
  p : @nurbs.Curve,
  q : @nurbs.Curve,
  left : Array[@nurbs.Curve],
  right : Array[@nurbs.Curve],
) -> (@nurbs.Curve, @nurbs.Curve)? raise {
  if recovery_prefix(p, q.poles[q.poles.length() - 1].point)
    is Some((head, tail)) {
    if tail is Some(rest) {
      left.push(rest)
    }
    Some((head, q))
  } else if recovery_prefix(q, p.poles[p.poles.length() - 1].point)
    is Some((head, tail)) {
    if tail is Some(rest) {
      right.push(rest)
    }
    Some((p, head))
  } else {
    None
  }
}

///|
fn sheet_boundaries_agree(
  a : Array[@nurbs.Curve],
  b : Array[@nurbs.Curve],
) -> Bool raise {
  while !a.is_empty() {
    let k = if a.search_by(c => {
        b.any(d => near(c.poles[0].point, d.poles[0].point))
      })
      is Some(i) {
      i
    } else {
      // Moving a periodic chart cut can change every vertex on an
      // otherwise identical rim. Make one common start on that wire.
      let first = a[0].poles[0].point
      let mut split = false
      for i, c in b {
        if recovery_prefix(c, first) is Some((head, Some(tail))) {
          b[i] = head
          b.push(tail)
          split = true
          break
        }
      }
      guard split else { return false }
      0
    }
    let p = a[k]
    ignore(a.remove(k))
    let start = p.poles[0].point
    let indices = []
    for i, q in b {
      if start.sub(q.poles[0].point).length() <= EPS {
        indices.push(i)
      }
    }
    guard indices is [i] else { return false }
    let q = b[i]
    ignore(b.remove(i))
    guard common_prefix(p, q, a, b) is Some((left, right)) else { return false }
    if shared_chord(left, right) {
      continue
    }
    if !(equivalent_path(left, right) catch { _ => false }) &&
      !refitted_path(left, right) {
      return false
    }
  }
  b.is_empty()
}

///|
// Each path is a monotone graph over its own chord. Corresponding
// chord points differ by at most the larger endpoint gap. Both
// departures from those chords consume the same tolerance budget.
fn shared_chord(a : @nurbs.Curve, b : @nurbs.Curve) -> Bool {
  let start = a.poles[0].point.sub(b.poles[0].point).length()
  let end = a.poles.last().unwrap().point
    .sub(b.poles.last().unwrap().point)
    .length()
  chord_error(a) is Some(x) &&
  chord_error(b) is Some(y) &&
  start.max(end) + x + y <= EPS
}

///|
fn straight_portion(c : @nurbs.Curve) -> Bool {
  chord_error(c) is Some(_)
}

///|
fn chord_error(c : @nurbs.Curve) -> Double? {
  let a = c.poles[0].point
  let d = c.poles[c.poles.length() - 1].point.sub(a)
  if d.length() < EPS {
    return None
  }
  let axis = d.unit()
  let mut last = -1.0
  let mut error = 0.0
  for p in c.poles {
    let r = p.point.sub(a)
    if r.dot(axis) <= last {
      return None
    }
    error = error.max(r.cross(axis).length())
    if error > EPS {
      return None
    }
    last = r.dot(axis)
  }
  Some(error)
}

///|
// Discover all candidates in both directions before accepting a group.
// A competing cover is a repair case, never a choice by face order.
fn sheet_covers(
  parent : Body,
  child : Body,
  parents : Array[Int32],
  children : Array[Int32],
) -> Array[(Int32, Array[Int32])] {
  let groups = []
  for i in parents {
    let ids = children.filter(j => {
      sheet_restriction(parent.faces[i], child.faces[j]) catch {
        _ => false
      }
    })
    if !ids.is_empty() &&
      (sheet_boundaries_agree(
        sheet_perimeter(parent, [i]),
        sheet_perimeter(child, ids),
      ) catch {
        _ => false
      }) {
      groups.push((i, ids))
    }
  }
  groups
}
