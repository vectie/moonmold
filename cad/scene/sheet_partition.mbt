///|
// The corner inversion only proposes a rectangular restriction. Compare
// the complete rational nets, including weights, on a common basis.
fn sheet_restriction(parent : @brep.Face, child : @brep.Face) -> Bool raise {
  guard parent.surface is Spline(s) && child.surface is Spline(t) else {
    return false
  }
  if same_support(parent.surface, child.surface) {
    return parent.positive == child.positive
  }
  let p = t.net[0][0].point
  let q = t.net[t.net.length() - 1][t.net[0].length() - 1].point
  // Positive weights bound the entire image by the control hull.
  for point in [p, q] {
    for axis in [v(1, 0, 0), v(0, 1, 0), v(0, 0, 1)] {
      let x = point.dot(axis)
      if !s.net.any(r => r.any(w => w.point.dot(axis) <= x + 1.0e-7)) ||
        !s.net.any(r => r.any(w => w.point.dot(axis) >= x - 1.0e-7)) {
        return false
      }
    }
  }
  let (u, w) = s.project(p)
  if s.at(u, w).point.sub(p).length() > 1.0e-7 {
    return false
  }
  let (x, y) = s.project(q)
  if (u - x).abs() < 1.0e-11 ||
    (w - y).abs() < 1.0e-11 ||
    s.at(x, y).point.sub(q).length() > 1.0e-7 {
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
    1.0e-7 {
    return false
  }
  equivalent_patch(a, t)
}

///|
// A directed edge may have acquired new vertices on export. Keep
// exact segments so a chord, bulge or reversed use cannot match merely
// because its endpoints coincide.
fn recovery_spans(c : @brep.Curve) -> Array[@nurbs.Curve] raise {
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
      let a = lo.min(hi)
      let b = lo.max(hi)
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
  body : @brep.Body,
  ids : Array[Int32],
) -> Array[@nurbs.Curve] raise {
  // Cancel only actual paired uses of the same topological edge.
  let outer = []
  let seen = [ids[0]]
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
  guard seen.length() == ids.length() && !outer.is_empty() else {
    fail("Disconnected sheet faces")
  }
  outer
}

///|
fn recovery_prefix(
  c : @nurbs.Curve,
  end : Vec,
) -> (@nurbs.Curve, @nurbs.Curve?)? raise {
  if c.poles[c.poles.length() - 1].point.sub(end).length() <= 1.0e-7 {
    return Some((c, None))
  }
  let t = c.project(end)
  guard t > 1.0e-12 &&
    t < 1 - 1.0e-12 &&
    c.at(t).point.sub(end).length() <= 1.0e-7 else {
    return None
  }
  let (first, rest) = c.split(t)
  Some((first, Some(rest)))
}

///|
fn sheet_boundaries_agree(
  a : Array[@nurbs.Curve],
  b : Array[@nurbs.Curve],
) -> Bool raise {
  while !a.is_empty() {
    guard a.search_by(c => {
        b.any(d => c.poles[0].point.sub(d.poles[0].point).length() <= 1.0e-7)
      })
      is Some(k) else {
      return false
    }
    let p = a[k]
    ignore(a.remove(k))
    let start = p.poles[0].point
    let indices = []
    for i, q in b {
      if start.sub(q.poles[0].point).length() <= 1.0e-7 {
        indices.push(i)
      }
    }
    guard indices is [i] else { return false }
    let q = b[i]
    ignore(b.remove(i))
    let (left, right) = if recovery_prefix(
        p,
        q.poles[q.poles.length() - 1].point,
      )
      is Some((head, tail)) {
      if tail is Some(rest) {
        a.push(rest)
      }
      (head, q)
    } else if recovery_prefix(q, p.poles[p.poles.length() - 1].point)
      is Some((head, tail)) {
      if tail is Some(rest) {
        b.push(rest)
      }
      (p, head)
    } else {
      return false
    }
    if straight_portion(left) && straight_portion(right) {
      continue
    }
    if !equivalent_path(left, right) {
      return false
    }
  }
  b.is_empty()
}

///|
fn straight_portion(c : @nurbs.Curve) -> Bool {
  let a = c.poles[0].point
  let d = c.poles[c.poles.length() - 1].point.sub(a)
  if d.length() < 1.0e-7 {
    return false
  }
  let axis = d.unit()
  let mut last = -1.0
  for p in c.poles {
    let r = p.point.sub(a)
    if r.cross(axis).length() > 1.0e-7 || r.dot(axis) <= last {
      return false
    }
    last = r.dot(axis)
  }
  true
}

///|
// Discover all candidates in both directions before accepting a group.
// A competing cover is a repair case, never a choice by face order.
fn sheet_covers(
  parent : @brep.Body,
  child : @brep.Body,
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
