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
  let hits = []
  for j, edge in loop_.edges {
    let c = edge.curve
    let stops = c.extrema(axis)
    let next = loop_.edges[(j + 1) % loop_.edges.length()].curve.at(0)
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
  let loops = []
  let mut sum = 0.0
  while edges.pop() is Some(seed) {
    let wire = [seed]
    let start = seed.curve.at(0)
    let mut end = seed.curve.at(1)
    let mut area = seed.curve.section_area(start, n)
    while !near(end, start) {
      let mut next = -1
      for i, e in edges {
        if near(end, e.curve.at(0)) {
          guard next < 0 else { fail("Branching plane section") }
          next = i
        }
      }
      guard next >= 0 else { fail("Open plane section") }
      let e = edges[next]
      ignore(edges.remove(next))
      wire.push(e)
      area += e.curve.section_area(start, n)
      end = e.curve.at(1)
    }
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
/// Intersect a solid with unit(normal) · p = offset. The result keeps
/// the kernel's analytic and fitted curves. No display mesh is used.
pub fn Body::section(
  body : Body,
  normal : Vec,
  offset : Double,
) -> Array[SectionLoop] raise {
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
    return []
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
  let events = body.edges.map(e => {
    let pts = e.curve.pierce(plane).map(t => e.curve.at(t))
    for t in [0.0, 1] {
      let p = e.curve.at(t)
      if plane.on(p) {
        pts.push(p)
      }
    }
    pts
  })
  let edges : Array[SectionEdge] = []
  for i, f in body.faces {
    let face = body.patch(f)
    let pts = []
    for w in f.loops {
      for u in w {
        for p in events[u.edge] {
          if !pts.any(q => near(p, q)) {
            pts.push(p)
          }
        }
      }
    }
    if f.surface is Plane(p, m) && n.cross(m).length() < 1.0e-11 {
      guard !plane.on(p) else { fail("Coincident section face") }
      continue
    }
    let pair : Pair = { a: face.domain(), b: cutter, events: pts, }
    for c in pair.sections() {
      let t = pair.station(c)
      let p = c.at(t)
      let tangent = n.cross(face.outward(p))
      let dir = c.derivative(t)
      guard tangent.length() > 1.0e-11 &&
        dir.length() > 0 &&
        tangent.unit().dot(dir.unit()).abs() > 0.99 else {
        fail("Unresolved plane section tangent")
      }
      let curve = if tangent.dot(dir) > 0 { c } else { c.reverse() }
      if edges.any(e => e.curve.same(curve)) {
        continue
      }
      guard !edges.any(e => e.curve.same(curve.reverse())) else {
        fail("Touching plane section")
      }
      edges.push({ face: i, sources: f.sources, curve, })
    }
  }
  section_loops(edges, n)
}
