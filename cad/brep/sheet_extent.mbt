///|
// Find a direction in which projection depends on u alone. A ruled
// sheet can have parallel rulings, so also handle a one-dimensional
// span of row chords. Verify the direction against every control row.
fn sheet_coordinate(s : @nurbs.Surface) -> Vec? {
  let frame = s.at(0.5, 0.5)
  guard frame.dv.length() > EPS else { return None }
  let along = frame.dv.unit()
  let mut normal = v(0, 0, 0)
  for row in s.net {
    for p in row {
      let n = along.cross(p.point.sub(row[0].point))
      if n.length() > normal.length() {
        normal = n
      }
    }
  }
  if normal.length() < EPS {
    normal = along.cross(frame.du.cross(along))
  }
  guard normal.length() > EPS else { return None }
  let axis = normal.unit().scale(if normal.dot(frame.du) > 0 { 1 } else { -1 })
  let first = s.net[0]
  for i, row in s.net {
    if i > 0 && row[0].point.sub(s.net[i - 1][0].point).dot(axis) <= EPS {
      return None
    }
    for j, p in row {
      let w = p.weight * first[0].weight
      if p.point.sub(row[0].point).dot(axis).abs() > EPS / 64 ||
        (w - row[0].weight * first[j].weight).abs() > 1.0e-12 * w {
        return None
      }
    }
  }
  Some(axis)
}

///|
// With separable weights and strictly ordered rows this scalar spline
// is monotone. Its extrema on the retained region are attained on the
// boundary, including interior extrema of bent and rational edges.
fn sheet_extent(s : @nurbs.Surface, rim : Array[Curve]) -> (Double, Double) {
  guard sheet_coordinate(s) is Some(axis) else { return (0, 1) }
  let origin = s.net[0][0].point
  let end = s.net[s.net.length() - 1][0].point.sub(origin).dot(axis)
  let mut lo = end
  let mut hi = 0.0
  for c in rim {
    for t in c.extrema(axis) {
      let x = c.at(t).sub(origin).dot(axis)
      lo = lo.min(x)
      hi = hi.max(x)
    }
  }
  guard hi - lo > EPS && lo >= -EPS && hi <= end + EPS else { return (0, 1) }
  let path = Curve::Rational(s.transpose().iso(0), 0, 1)
  fn station(x : Double) -> Double {
    if x <= EPS {
      return 0
    }
    if x >= end - EPS {
      return 1
    }
    path.root(0, 1, axis, x + origin.dot(axis))
  }
  (station(lo), station(hi))
}

///|
// For a coupled rational surface, invert the corners only to propose
// a subdomain. Accept it only if the full oriented outer wire agrees
// with all four restricted isocurves, including split edge intervals.
fn sheet_rectangle(
  s : @nurbs.Surface,
  wire : Array[Curve],
) -> @nurbs.Surface? raise {
  let mut l = 1.0
  let mut r = 0.0
  let mut b = 1.0
  let mut t = 0.0
  for c in wire {
    let (u, w) = pullback(s, c.at(0))
    l = l.min(u)
    r = r.max(u)
    b = b.min(w)
    t = t.max(w)
  }
  guard r - l > 1.0e-11 && t - b > 1.0e-11 else { return None }
  let crop = s.trim(l, r, b, t)
  let actual = []
  let expected = []
  for c in wire {
    actual.append(recovery_spans(c))
  }
  for c in spline_wire(crop) {
    expected.append(recovery_spans(c))
  }
  guard sheet_boundaries_agree(actual, expected) else { return None }
  Some(crop)
}

///|
// A fitted edge may no longer encode the degree or denominator of
// its UV curve. Propose the opposite model's matching rational edge
// in this chart. Verify the lift against the actual boundary here.
fn recovered_boundary(
  s : @nurbs.Surface,
  c : Curve,
  other : Body,
) -> Array[@nurbs.Curve] raise {
  if c.sheet_pcurve(s) is Some(path) {
    return [path]
  }
  let a = c.at(0)
  let b = c.at(1)
  let mut found = None
  for e in other.edges {
    let candidate = if near(a, other.vertices[e.start]) &&
      near(b, other.vertices[e.end]) {
      e.curve
    } else if near(a, other.vertices[e.end]) && near(b, other.vertices[e.start]) {
      e.curve.reverse()
    } else if e.curve is Rational(net, lo, hi) {
      // A new vertex can fall inside the old edge. Project only to
      // propose an interval, and stay inside the bounded edge use.
      fn station(p : Vec) {
        recovery_station(net, p).max(lo.min(hi)).min(lo.max(hi))
      }
      let u = station(a)
      guard near(net.at(u).point, a) else { continue }
      let w = station(b)
      guard u != w && near(net.at(w).point, b) else { continue }
      Rational(net, u, w)
    } else {
      continue
    }
    if candidate.sheet_pcurve(s) is Some(uv) && c.matches_pcurve(s, uv) {
      guard found is None else { fail("Ambiguous trim candidate") }
      found = Some(uv)
    }
  }
  if found is Some(path) {
    [path]
  } else {
    fitted_pullback(s, c).map(piece => piece.1)
  }
}

///|
// A coupled weight field can prevent a monotone projection on either
// axis. Extrema of a verified UV boundary then bound the material.
fn trim_envelope(
  s : @nurbs.Surface,
  rim : Array[Curve],
  other : Body,
) -> (Double, Double, Double, Double)? {
  let mut l = 1.0
  let mut r = 0.0
  let mut b = 1.0
  let mut t = 0.0
  for c in rim {
    let pieces = recovered_boundary(s, c, other) catch { _ => return None }
    for path in pieces {
      let uv = Curve::Rational(path, 0, 1)
      for x in uv.extrema(v(1, 0, 0)) {
        let u = uv.at(x).x
        l = l.min(u)
        r = r.max(u)
      }
      for y in uv.extrema(v(0, 1, 0)) {
        let w = uv.at(y).y
        b = b.min(w)
        t = t.max(w)
      }
    }
  }
  guard r - l > 1.0e-11 && t - b > 1.0e-11 else { return None }
  Some((l.max(0), r.min(1), b.max(0), t.min(1)))
}

///|
// Keep a common chart for adjacent pieces of the same support. The
// restriction is local to correspondence. Never rewrite a STEP face.
fn sheet_supports(
  body : Body,
  ids : Array[Int32],
  restrict : Bool,
  other : Body,
) -> Array[SheetTile] raise {
  let out = []
  let groups : Map[@nurbs.Surface, Array[Int32]] = Map([])
  for i in ids {
    let f = body.faces[i]
    guard f.surface is Spline(net) else { fail("Expected a spline patch") }
    let s = if f.positive { net } else { net.transpose() }
    if !restrict {
      out.push(SheetTile::{ owner: i, support: s, })
      continue
    }
    match groups.get(s) {
      Some(group) => group.push(i)
      None => groups[s] = [i]
    }
  }
  for s, group in groups {
    if group is [owner] {
      let wire = body.patch(body.faces[owner]).loops[0]
      if (sheet_rectangle(s, wire) catch { _ => None }) is Some(support) {
        out.push({ owner, support, })
        continue
      }
    }
    let rim = []
    for j in group {
      for wire in body.patch(body.faces[j]).loops {
        rim.append(wire)
      }
    }
    let (l, r) = sheet_extent(s, rim)
    let (b, t) = sheet_extent(s.transpose(), rim)
    let support = if ((l == 0 && r == 1) || (b == 0 && t == 1)) &&
      trim_envelope(s, rim, other) is Some((u0, u1, v0, v1)) {
      s.trim(u0, u1, v0, v1)
    } else {
      s.trim(l, r, b, t)
    }
    for owner in group {
      out.push({ owner, support, })
    }
  }
  out
}
