///|
/// A directed section in model coordinates. The face index addresses
/// the source body and sources retain its production lineage.
#derive(ToJson)
pub struct SectionEdge {
  face : Int32
  sources : Array[String]
  curve : Curve
}

///|
/// Viewed from the positive plane normal, material lies on the left.
/// Inner loops have negative area. Lengths are in millimetres.
#derive(ToJson)
pub struct SectionLoop {
  edges : Array[SectionEdge]
  signed_area_mm2 : Double
}

///|
// Integrate (p-origin) × dp per polynomial span. The local origin
// keeps the result stable when the body is far from the datum.
fn Curve::section_area(c : Curve, origin : Vec, normal : Vec) -> Double raise {
  fn wedge(a : Vec, b : Vec) {
    a.cross(b).dot(normal) / 2
  }
  match c {
    Line(a, b) => wedge(a.sub(origin), b.sub(origin))
    Arc(o, x, y, s) =>
      wedge(o.sub(origin), c.at(1).sub(c.at(0))) + wedge(x, y) * s
    Trace(ps) => {
      let mut area = 0.0
      for i in 0..<(ps.length() / 3) {
        area += span_at(ps, i).section_area(origin, normal)
      }
      area
    }
    Bezier(_, _, _, _) | Rational(_, _, _) => {
      fn sum(a : Double, b : Double) {
        let mut area = 0.0
        for (u, w) in gl8 {
          let t = a + (b - a) * u
          area += w * wedge(c.at(t).sub(origin), c.derivative(t))
        }
        area * (b - a)
      }
      fn refine(
        a : Double,
        b : Double,
        estimate : Double,
        depth : Int32,
      ) -> Double raise {
        let m = (a + b) / 2
        let l = sum(a, m)
        let r = sum(m, b)
        if (l + r - estimate).abs() <= 1.0e-11 * estimate.abs().max(1) {
          return l + r
        }
        guard depth < 18 else { fail("Unresolved section area") }
        refine(a, m, l, depth + 1) + refine(m, b, r, depth + 1)
      }
      if c is Rational(net, a, b) {
        let mut area = 0.0
        for (u, w, _) in net.spans(a, b) {
          area += refine(u, w, sum(u, w), 0)
        }
        area
      } else {
        sum(0, 1)
      }
    }
  }
}

///|
// Endpoints on adjacent faces can differ by a fit tolerance. Use
// one shared vertex for the half-open crossing test at each join.
pub fn SectionLoop::crossings(
  loop_ : SectionLoop,
  axis : Vec,
  offset : Double,
) -> Array[Vec] {
  wire_crossings(loop_.edges.map(e => e.curve), axis, offset)
}

///|
fn wire_crossings(
  wire : Array[Curve],
  axis : Vec,
  offset : Double,
) -> Array[Vec] {
  let hits = []
  for j, c in wire {
    let stops = c.extrema(axis)
    let next = wire[(j + 1) % wire.length()].at(0)
    let mut p = c.at(0)
    for i in 1..<stops.length() {
      let q = if i + 1 == stops.length() { next } else { c.at(stops[i]) }
      let a = p.dot(axis) - offset
      let b = q.dot(axis) - offset
      if (a < 0) != (b < 0) {
        if a.abs() <= EPS {
          hits.push(p)
        } else if b.abs() <= EPS {
          hits.push(q)
        } else {
          hits.push(c.at(c.root(stops[i - 1], stops[i], axis, offset)))
        }
      }
      p = q
    }
  }
  hits
}

///|
fn section_loops(
  edges : Array[SectionEdge],
  n : Vec,
) -> Array[SectionLoop] raise {
  // At a saddle two material sectors meet in one point. Pair every
  // incoming edge with the first departure clockwise from its reverse
  // before walking any loop. This also resolves a seed at the saddle.
  let next = edges.map(e => {
    let tip = e.curve.at(1)
    let back = e.curve.derivative(1).unit().scale(-1)
    let origin = e.curve.section_bend(n, true)
    let mut best = (10.0, None)
    let mut selected = -1
    for i, candidate in edges {
      if !near(tip, candidate.curve.at(0)) {
        continue
      }
      let forward = candidate.curve.derivative(0).unit()
      let bend = candidate.curve.section_bend(n, false)
      if clockwise_before(back, forward, n, origin, bend, best) is Some(turn) {
        best = turn
        selected = i
      }
    }
    guard selected >= 0 else { fail("Open plane section") }
    selected
  })
  let loops = []
  let used = Array::make(edges.length(), false)
  let mut sum = 0.0
  for seed = edges.length() - 1; seed >= 0; seed = seed - 1 {
    if used[seed] {
      continue
    }
    let start = edges[seed].curve.at(0)
    let wire = []
    let mut area = 0.0
    let mut index = seed
    while !used[index] {
      used[index] = true
      let e = edges[index]
      wire.push(e)
      area += e.curve.section_area(start, n)
      index = next[index]
    }
    guard index == seed else { fail("Inconsistent plane section junction") }
    guard area.is_finite() && area.abs() > EPS * EPS else {
      fail("Collapsed plane section")
    }
    loops.push(SectionLoop::{ edges: wire, signed_area_mm2: area, })
    sum += area
  }
  guard loops.is_empty() || sum > 0 else { fail("Inverted plane section") }
  loops
}

///|
// A plane crossing every ruling at one common parameter gives a
// complete isocurve. Opposite strict signs on the two entire rails
// exclude other roots. Verify the candidate on every homogeneous
// control, including knots away from the proposed station.
fn transverse_iso(s : @nurbs.Surface, o : Vec, n : Vec) -> Curve? {
  guard s.net is [a, b] else { return None }
  fn height(p : @nurbs.Pole) {
    p.point.sub(o).dot(n)
  }
  let sign = if height(a[0]) < 0 { -1.0 } else { 1.0 }
  guard a.all(p => sign * height(p) > EPS) &&
    b.all(p => sign * height(p) < -EPS) else {
    return None
  }
  let x = height(a[0]) * a[0].weight
  let y = height(b[0]) * b[0].weight
  let t = x / (x - y)
  guard t > 0 && t < 1 else { return None }
  let path = s.iso(t)
  guard path.poles.all(p => height(p).abs() <= 1.0e-10) else { return None }
  Some(Rational(path, 0, 1))
}

///|
// A simple root near an (n-1)-fold root can drift beyond stitching
// tolerance even when its height residual is tiny. Use the sum of
// roots only if the full Bernstein product confirms both stations.
fn companion_root(
  row : Array[Double],
  x : Double,
  y : Double,
  noise : Double,
) -> (Int32, Double)? {
  let n = row.length() - 1
  let coeff = power(row).0
  let gain = coeff[n]
  guard gain.abs() > noise else { return None }
  for i, a in [y, x] {
    let b = -coeff[n - 1] / gain - (n - 1).to_double() * a
    if !(b > 0 && b < 1 && (if i == 0 { b < a } else { b > a })) {
      continue
    }
    let mut product = [-b * gain, (1 - b) * gain]
    for _ in 1..<n {
      product = bernstein_product(product, [-a, 1 - a])
    }
    if product.mapi((j, z) => (z - row[j]).abs()).all(d => d < noise) {
      return Some((i, b))
    }
  }
  None
}

///|
// A crossing face can contain an entire shared edge as well as
// interior curves. The edge has already been settled by both uses.
fn Pair::plane_profiles(
  pair : Pair,
  rim : Array[Curve],
  n : Vec,
  contacts : Array[SheetTouch],
) -> Array[Curve] raise {
  let face = pair.a.patch
  fn shared(c : Curve) {
    let p = c.at(pair.station(c))
    rim.any(edge => {
      edge.parameter(p) is Some(_) &&
      edge.parameter(c.at(0)) is Some(_) &&
      edge.parameter(c.at(1)) is Some(_)
    })
  }
  fn orient(curves : Array[Curve]) -> Array[Curve] raise {
    curves
    .filter(c => !shared(c))
    .map(c => {
      let t = pair.station(c)
      let tangent = n.cross(face.outward(c.at(t)))
      let dir = c.derivative(t)
      guard tangent.length() > 1.0e-11 &&
        dir.length() > 0 &&
        tangent.unit().dot(dir.unit()).abs() > 0.99 else {
        fail("Unresolved plane section tangent")
      }
      if tangent.dot(dir) > 0 {
        c
      } else {
        c.reverse()
      }
    })
  }
  // On a planar wall a high-order cut can pass inside the border
  // tolerance for a long interval. Cast across the section line.
  // The two events still delimit a real gap or a strip of material.
  if face.surface is Plane(_, wall) &&
    rim.is_empty() &&
    pair.events.length() > 2 &&
    face.loops.any(w => {
      w.any(e => e is Rational(grid, _, _) && grid.basis.degree >= 3)
    }) &&
    n.cross(wall).length() > 1.0e-11 {
    // Match Pair::straight so unchanged cuts keep their loop order.
    let along = wall.cross(n).unit()
    let pts = pair.events.copy()
    pts.sort_by((p, q) => p.dot(along).compare(q.dot(along)))
    let out = []
    for i in 1..<pts.length() {
      let c = Curve::Line(pts[i - 1], pts[i])
      let p = c.at(0.5)
      let mut inside = false
      for wire in face.loops {
        for q in wire_crossings(wire, along, p.dot(along)) {
          if q.sub(p).dot(n) > 0 {
            inside = !inside
          }
        }
      }
      if inside {
        out.push(c)
      }
    }
    return orient(out)
  }
  guard face.surface is Spline(net) else { return orient(pair.sections()) }
  if pair.b.patch.surface is Plane(o, _) &&
    (net.net.length() == 2 || net.net[0].length() == 2) {
    let rail = if net.net.length() == 2 { net } else { net.transpose() }
    if transverse_iso(rail, o, n) is Some(c) && complete_tensor(net, face) {
      return orient([c])
    }
  }
  // The plane equation pulls back to the same spline basis. Ordinary
  // saddles have isolated junctions. A stationary line needs signs on
  // both sides because the surface normals alone give no orientation.
  let field = SectionField::new(net, pair.b.patch.surface, common=true)
  let nearby = []
  let curves = orient(pair.clip_traces(field, None, open_contacts=nearby)) catch {
    err => {
      guard pair.singular_section(net) is Some(lines) else { raise err }
      return lines.filter(c => !shared(c))
    }
  }
  contacts.append(nearby)
  curves
}

///|
/// A point on a section plane with a definite local height extremum.
/// The normal points into the half-space occupied by the local face.
#derive(ToJson)
pub struct SectionContact {
  face : Int32
  sources : Array[String]
  point : Vec
  normal : Vec
}

///|
/// Intersect a solid with unit(normal) · p = offset. The result keeps
/// the kernel's analytic and fitted curves. No display mesh is used.
pub fn Body::section(
  body : Body,
  normal : Vec,
  offset : Double,
) -> Array[SectionLoop] raise {
  body.section_with_contacts(normal, offset).0
}

///|
/// Also return isolated interior spline contacts found while
/// tracing crossing faces. They have no material boundary length.
pub fn Body::section_with_contacts(
  body : Body,
  normal : Vec,
  offset : Double,
) -> (Array[SectionLoop], Array[SectionContact]) raise {
  guard normal.length().is_finite() &&
    normal.length() > 1.0e-12 &&
    offset.is_finite() else {
    fail("Invalid cutting plane")
  }
  let n = normal.unit()
  let (lo, hi) = body.bounds()
  let mid = lo.add(hi).scale(0.5)
  let radius = hi.sub(lo).length()
  let h = offset - mid.dot(n)
  if h.abs() > radius / 2 + EPS {
    return ([], [])
  }
  // Bound the cutting face outside the entire solid. Its artificial
  // edges cannot generate events on any retained face.
  let o = mid.add(n.scale(h))
  let x = perpendicular(n).scale(radius)
  let y = n.cross(x)
  let corners = [
    o.sub(x).sub(y),
    o.add(x).sub(y),
    o.add(x).add(y),
    o.sub(x).add(y),
  ]
  let plane = Surface::Plane(o, n)
  let patch : Patch = {
    surface: plane,
    positive: true,
    sources: [],
    loops: [corners.mapi((i, p) => Line(p, corners[(i + 1) % 4]))],
  }
  let cutter = patch.domain()
  let bounds = body.edges.map(e => e.curve.cut_range(o, n))
  let sides = body.faces.map(f => body.cut_side(f, bounds, o, n))
  let edges : Array[SectionEdge] = []
  let contacts : Array[SectionContact] = []
  let aligned = bounds.map(range => range.0 >= -EPS / 8 && range.1 <= EPS / 8)
  let events = body.edges.mapi((i, e) => {
    if aligned[i] {
      if body.cut_edge(e, sides, n) is Some(edge) {
        edges.push(edge)
      }
      return [e.curve.at(0), e.curve.at(1)]
    }
    // Both adjacent faces consume this event. A conversion to powers
    // can displace a multiple zero far enough to open the wire,
    // even on a single span rounded by another STEP writer.
    let pts = if e.curve is Rational(net, a, b) && net.basis.degree >= 3 {
      let hits = []
      for (u, w, ps) in net.spans(a, b) {
        let row = ps.map(p => p.point.sub(o).dot(n) * p.weight)
        let ts = span_stations(ps, row, u > 0)
        let points = ts.map(t => e.curve.at(u + t * (w - u)))
        if ts is [x, y] && x > 0 && y < 1 {
          let noise = ps.fold(init=0.0, (m, p) => m.max(p.weight)) * 1.0e-13
          if companion_root(row, x, y, noise) is Some((i, t)) {
            let p = e.curve.at(u + t * (w - u))
            if !near(points[i], p) {
              points[i] = p
            }
          }
        }
        hits.append(points)
      }
      hits
    } else {
      e.curve.pierce(plane).map(t => e.curve.at(t))
    }
    for t in [0.0, 1] {
      let p = e.curve.at(t)
      if plane.on(p) {
        pts.push(p)
      }
    }
    pts
  })
  for i, f in body.faces {
    guard sides[i] is Crossing else {
      // A one-sided flat contact has zero area. Preserve its point
      // when the complete higher-order support proves the contact.
      if f.surface is Spline(net) &&
        net.u.degree >= 4 &&
        net.v.degree >= 4 &&
        complete_tensor(net, body.patch(f)) {
        let field = SectionField::new(net, plane, common=true)
        if field.numerator() is Some(gap) &&
          field.isolated(gap, 0, 0, 1, false, flat_only=true) is Some(touch) {
          contacts.push({
            face: i,
            sources: f.sources,
            point: touch.point,
            normal: touch.normal,
          })
        }
      }
      continue
    }
    let rim = []
    let face = body.patch(f)
    let pts = []
    for w in f.loops {
      for u in w {
        if aligned[u.edge] {
          rim.push(body.edges[u.edge].curve)
        }
        for p in events[u.edge] {
          if !pts.any(q => near(p, q)) {
            pts.push(p)
          }
        }
      }
    }
    let pair : Pair = { a: face.domain(), b: cutter, events: pts, }
    let points = []
    let curves = pair.plane_profiles(rim, n, points)
    for t in points {
      contacts.push({
        face: i,
        sources: f.sources,
        point: t.point,
        normal: t.normal,
      })
    }
    for curve in curves {
      if edges.any(e => e.curve.same(curve)) {
        continue
      }
      guard !edges.any(e => e.curve.same(curve.reverse())) else {
        fail("Touching plane section")
      }
      edges.push({ face: i, sources: f.sources, curve, })
    }
  }
  (section_loops(edges, n), contacts)
}
