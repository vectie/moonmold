///|
// A graph cell is bounded by two patches over the same parameter box.
// The Bernstein/B-spline convex hull gives a certificate of ordering
// over the whole cell, including regions between intersection samples.
priv struct Roof {
  net : @nurbs.Surface
  flat : Bool
  owners : Array[String]
  base : Array[String]
  sides : Array[Array[String]]
}

///|
fn Body::roof(b : Body, template : @nurbs.Surface) -> Roof raise {
  guard b.faces.length() == 6 &&
    b.faces.all(f => f.loops is [w] && w.length() == 4) else {
    fail("Expected a single graph pad")
  }
  let mut top = None
  let mut floor = None
  let sides : Array[Array[String]] = [[], [], [], []]
  let mut h = 0.0
  let mut net = None
  for f in b.faces {
    match f.surface {
      Spline(s) if f.positive => {
        check_spline_wire(s, b.patch(f))
        net = Some(s)
        top = Some(f.sources)
      }
      Plane(o, n) => {
        let z = if f.positive { n } else { n.scale(-1) }
        if near(z, v(0, 0, 1)) {
          top = Some(f.sources)
          h = o.z
        } else if near(z, v(0, 0, -1)) && o.z.abs() <= EPS {
          floor = Some(f.sources)
        } else {
          let normals = [v(0, -1, 0), v(1, 0, 0), v(0, 1, 0), v(-1, 0, 0)]
          guard normals.search_by(d => near(d, z)) is Some(i) else {
            fail("Expected aligned pad walls")
          }
          sides[i] = f.sources
        }
      }
      _ => fail("Unsupported graph pad support")
    }
  }
  guard top is Some(owners) &&
    floor is Some(base) &&
    sides.all(s => !s.is_empty()) else {
    fail("Missing graph pad limits")
  }
  let s = match net {
    Some(s) => s
    None => {
      let (lo, hi) = b.bounds()
      let box = spline_limits(template)
      if !same_footprint({ low: lo, high: hi, }, box) {
        let line = @nurbs.bezier(1)
        @nurbs.surface(
          line,
          line,
          [lo.x, hi.x].map(x => {
            [lo.y, hi.y].map(y => { point: v(x, y, h), weight: 1, })
          }),
        )
      } else {
        @nurbs.surface(
          template.u,
          template.v,
          template.net.map(row => {
            row.map(p => { ..p, point: { ..p.point, z: h, }, })
          }),
        )
      }
    }
  }
  guard s.net.all(row => row.all(p => p.point.z > EPS)) else {
    fail("Expected positive graph heights")
  }
  { net: s, flat: net is None, owners, base, sides, }
}

///|
fn Roof::cap(r : Roof, wire : Array[Curve], positive : Bool) -> Patch {
  let patch = skin(r.net, wire, positive, r.owners)
  if r.flat {
    { ..patch, surface: Plane(wire[0].at(0), v(0, 0, 1)), }
  } else {
    patch
  }
}

///|
fn order_cell(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  tolerance~ : Double = EPS,
) -> Int32 {
  let mut hi = false
  let mut lo = false
  for i, row in a.net {
    for j, p in row {
      let delta = p.point.z - b.net[i][j].point.z
      if delta > tolerance {
        hi = true
      }
      if delta < -tolerance {
        lo = true
      }
    }
  }
  if hi && lo {
    0
  } else if hi {
    1
  } else if lo {
    -1
  } else {
    0
  }
}

///|
fn Roof::split(r : Roof, t : Double, vertical : Bool) -> (Roof, Roof) raise {
  if vertical {
    let (a, b) = r.net.split(t)
    ({ ..r, net: a, }, { ..r, net: b, })
  } else {
    let (a, b) = r.net.transpose().split(t)
    ({ ..r, net: a.transpose(), }, { ..r, net: b.transpose(), })
  }
}

///|
// Isolate the transverse intersection, then prove it spans the entire
// common isocurve and that both child cells have a definite order.
fn roof_split(
  a : Roof,
  b : Roof,
  vertical : Bool,
) -> Array[(Roof, Roof, Int32)]? raise {
  let x = if vertical { a.net } else { a.net.transpose() }
  let y = if vertical { b.net } else { b.net.transpose() }
  fn delta(u : Double) -> Double {
    x.at(u, 0.5).point.z - y.at(u, 0.5).point.z
  }
  let d = delta(0)
  if d * delta(1) >= 0 {
    return None
  }
  let mut lo = 0.0
  let mut hi = 1.0
  for _ in 0..<60 {
    let mid = (lo + hi) / 2
    if d * delta(mid) > 0 {
      lo = mid
    } else {
      hi = mid
    }
  }
  // Bisection can land one ulp beside a repeated knot. Splitting
  // there creates an extra span with coincident display samples.
  let root = (lo + hi) / 2
  let mut t = root
  for knot in x.u.breaks() {
    if knot > 0 &&
      knot < 1 &&
      (knot - root).abs() < 1.0e-13 &&
      near(x.at(knot, 0.5).point, x.at(root, 0.5).point) &&
      near(y.at(knot, 0.5).point, y.at(root, 0.5).point) {
      t = knot
      break
    }
  }
  let seam = x.iso(t)
  let other = y.iso(t)
  for i, p in seam.poles {
    if !near(p.point, other.poles[i].point) {
      return None
    }
  }
  let (l, r) = a.split(t, vertical)
  let (p, q) = b.split(t, vertical)
  let left = order_cell(l.net, p.net)
  let right = order_cell(r.net, q.net)
  guard left * right == -1 else { return None }
  Some([(l, p, left), (r, q, right)])
}

///|
fn graph_boolean(left : Body, right : Body, op : Boolean) -> Part raise {
  let candidates = left.faces + right.faces
  guard candidates.search_by(f => f.surface is Spline(_)) is Some(i) &&
    candidates[i].surface is Spline(net) else {
    fail("Missing graph support")
  }
  let (a, b) = (left.roof(net), right.roof(net)) catch {
    _ => return spatial_boolean(left, right, op)
  }
  shared_grid(a.net, b.net) catch {
    _ => {
      let x = spline_limits(a.net)
      let y = spline_limits(b.net)
      if !same_footprint(x, y) {
        guard roof_overlap(a.net, b.net) is Some(pair) else {
          if op == Cut {
            return { form: Boundary(left), }
          }
          return spatial_boolean(left, right, op)
        }
        return trim_roofs(a, b, op, false, windows=pair)
      }
      return trim_roofs(a, b, op, false)
    }
  }
  let order = order_cell(a.net, b.net, tolerance=1.0e-12)
  // A nonnegative control hull can reach zero at an interior knot.
  // Do not emit a cut with two faces touching inside the material.
  if op == Cut &&
    order > 0 &&
    (a.net.u.breaks().length() > 2 || a.net.v.breaks().length() > 2) {
    for i, row in a.net.net {
      for j, p in row {
        if p.point.z - b.net.net[i][j].point.z <= 1.0e-12 {
          return trim_roofs(a, b, op, true)
        }
      }
    }
  }
  let (cells, vertical) = if order != 0 {
    ([(a, b, order)], true)
  } else if roof_split(a, b, true) is Some(items) {
    (items, true)
  } else if roof_split(a, b, false) is Some(items) {
    (items, false)
  } else if a.net == b.net && op != Cut {
    return { form: Boundary(left), }
  } else {
    return trim_roofs(a, b, op, true)
  }
  let patches = []
  let rim = []
  for k, cell in cells {
    let (x, y, sign) = cell
    if op == Cut && sign < 0 {
      continue
    }
    let left_high = (op == Common) == (sign < 0)
    let high = if left_high { x } else { y }
    let upper = spline_wire(high.net)
    // Keep the parent support under each trim so subsequent offsets
    // can reach the revised ridge on either side of this split.
    let support = if op == Cut { high } else if left_high { a } else { b }
    patches.push(support.cap(upper, true))
    let lower = if op == Cut {
      let wire = spline_wire(y.net)
      patches.push(y.cap(wire, false))
      wire
    } else {
      let floor = upper.map(c => {
        let p = c.at(0)
        v(p.x, p.y, 0)
      })
      let base = station_face(x.base[0], floor, v(0, 0, -1))
      let wire = base.loops[0]
      if cells.length() == 1 {
        patches.push({
          ..base,
          loops: [wire.rev().map(c => c.reverse())],
          sources: x.base + y.base,
        })
      }
      wire
    }
    for j in 0..<4 {
      if cells.length() == 2 &&
        j ==
        (if vertical {
          if k == 0 {
            1
          } else {
            3
          }
        } else if k == 0 {
          2
        } else {
          0
        }) {
        continue
      }
      let owners = if op == Cut { x.sides[j] } else { x.sides[j] + y.sides[j] }
      if cells.length() > 1 && op != Cut {
        rim.push(lower[j].reverse())
      }
      patches.push(curtain(lower[j], upper[j], owners))
    }
  }
  // The split belongs to the roofs. The datum remains one pick.
  if !rim.is_empty() {
    let base : Patch = {
      surface: Plane(rim[0].at(0), v(0, 0, -1)),
      positive: true,
      sources: a.base + b.base,
      loops: [rim],
    }
    patches.append(base.domain().islands(rim, true))
  }
  let body = stitch(patches)
  body.validate()
  { form: Boundary(body), }
}
