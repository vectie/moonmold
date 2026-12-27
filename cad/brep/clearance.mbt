///|
/// Evidence in world millimetres. For an interference the two witnesses
/// coincide on the common solid. A contact has zero common volume.
#derive(Eq, ToJson)
pub(all) enum Contact {
  Separated
  Touching
  Interference
}

///|
#derive(ToJson)
pub struct Clearance {
  contact : Contact
  gap_mm : Double
  common_mm3 : Double
  first : Vec
  second : Vec
}

///|
priv struct Nearest {
  mut a : Vec
  mut b : Vec
  mut distance : Double
}

///|
fn Nearest::new() -> Nearest {
  { a: v(0, 0, 0), b: v(0, 0, 0), distance: 1.0e80, }
}

///|
fn Nearest::offer(n : Nearest, a : Vec, b : Vec) -> Unit {
  let d = a.sub(b).length()
  if d < n.distance {
    n.a = a
    n.b = b
    n.distance = d
  }
}

///|
fn Nearest::result(n : Nearest, volume : Double) -> Clearance raise {
  guard n.distance < 1.0e80 && volume >= 0 else {
    fail("Unresolved solid clearance")
  }
  let contact = if volume > 0 {
    Interference
  } else if n.distance <= EPS {
    Touching
  } else {
    Separated
  }
  {
    contact,
    gap_mm: if contact is Separated {
      n.distance
    } else {
      0
    },
    common_mm3: volume,
    first: n.a,
    second: n.b,
  }
}

///|
// Axial interval with a constant trimmed cross-section. The cap events
// are recovered from the final faces, including blind pockets and bores.
priv struct Band {
  start : Double
  stop : Double
  sides : Array[Side]
}

///|
fn section_boolean(
  a : Array[Side],
  b : Array[Side],
  op : Boolean,
) -> Array[Side] raise {
  let cuts = []
  for left in a {
    for right in b {
      crossings(left.curve, right.curve, p => cuts.push(p))
    }
  }
  overlay(split_at(a, cuts), split_at(b, cuts), op)
}

///|
fn Body::bands(b : Body, f : Frame) -> Array[Band]? raise {
  let events : Array[(Double, Bool, Array[Side])] = []
  for face in b.faces {
    let (o, normal) = match face.surface {
      Plane(o, n) if n.cross(f.z).length() < 1.0e-11 => (o, n)
      Plane(_, n) if n.dot(f.z).abs() < 1.0e-11 => continue
      Cylinder(g, _) if g.z.cross(f.z).length() < 1.0e-11 => continue
      _ => return None
    }
    let h = o.sub(f.origin).dot(f.z)
    let inv = { ..f, origin: f.point(v(0, 0, h)), }.inverse()
    let top = (normal.dot(f.z) > 0) == face.positive
    let sides = []
    for wire in face.loops {
      for u in wire {
        let c = b.trim(u).placed(inv)
        match c {
          Line(_, _) => ()
          Arc(_, x, y, _) if (x.length() - y.length()).abs() < EPS &&
            x.dot(y).abs() < EPS * x.length() => ()
          _ => return None
        }
        sides.push(Side::{
          curve: if top {
            c
          } else {
            c.reverse()
          },
          sources: face.sources,
        })
      }
    }
    events.push((h, top, sides))
  }
  if events.length() < 2 {
    return None
  }
  events.sort_by((a, b) => a.0.compare(b.0))
  let result = []
  let mut region = []
  let mut last = events[0].0
  for (h, top, traces) in events {
    if h > last + EPS && !region.is_empty() {
      result.push(Band::{ start: last, stop: h, sides: region, })
    }
    region = section_boolean(region, traces, if top { Cut } else { Join })
    last = h
  }
  guard region.is_empty() && !result.is_empty() else {
    fail("Open clearance section")
  }
  Some(result)
}

///|
fn Curve::nearest_trim(c : Curve, p : Vec) -> Vec {
  match c {
    Line(a, b) => {
      let d = b.sub(a)
      c.at((p.sub(a).dot(d) / d.dot(d)).clamp(min=0, max=1))
    }
    Arc(o, _, _, _) => {
      let mut best = c.at(0)
      for t in c.extrema(p.sub(o)) {
        let q = c.at(t)
        if p.sub(q).length() < p.sub(best).length() {
          best = q
        }
      }
      best
    }
    _ => c.at(c.foot(p))
  }
}

///|
// Endpoints and common normals suffice for disjoint segments and
// circular arcs. Include the segment/segment common normal in 3D.
fn Nearest::trims(n : Nearest, a : Curve, b : Curve) -> Unit {
  for t in [0.0, 1.0] {
    n.offer(a.at(t), b.nearest_trim(a.at(t)))
    n.offer(a.nearest_trim(b.at(t)), b.at(t))
  }
  match (a, b) {
    (Line(p, q), Line(r, s)) => {
      let d = q.sub(p)
      let e = s.sub(r)
      let w = d.cross(e)
      if w.length() > 1.0e-13 * d.length() * e.length() {
        let t = r.sub(p).cross(e).dot(w) / w.dot(w)
        if t > 0 && t < 1 {
          n.offer(a.at(t), b.nearest_trim(a.at(t)))
        }
      }
    }
    (Arc(p, _, _, _), Arc(q, _, _, _)) =>
      for t in a.extrema(q.sub(p)) {
        n.offer(a.at(t), b.nearest_trim(a.at(t)))
      }
    (Line(p, q), Arc(_, _, _, _)) =>
      for t in b.extrema(q.sub(p).cross(v(0, 0, 1))) {
        n.offer(a.nearest_trim(b.at(t)), b.at(t))
      }
    (Arc(_, _, _, _), Line(p, q)) =>
      for t in a.extrema(q.sub(p).cross(v(0, 0, 1))) {
        n.offer(a.at(t), b.nearest_trim(a.at(t)))
      }
    _ => ()
  }
}

///|
fn band_clearance(
  a : Array[Band],
  b : Array[Band],
  f : Frame,
) -> Clearance raise {
  let best = Nearest::new()
  let mut volume = 0.0
  for x in a {
    for y in b {
      let lo = x.start.max(y.start)
      let hi = x.stop.min(y.stop)
      if lo - hi > best.distance + EPS {
        continue
      }
      let mid = (lo + hi) / 2
      let first = mid.clamp(min=x.start, max=x.stop)
      let second = mid.clamp(min=y.start, max=y.stop)
      let shared = section_boolean(x.sides, y.sides, Common)
      if !shared.is_empty() {
        let q = shared[0].curve.at(0.5)
        if hi - lo > EPS {
          let area = winding(shared)
          guard area > 0 else { fail("Unresolved solid clearance") }
          let p = f.point({ ..q, z: mid, })
          best.a = p
          best.b = p
          best.distance = 0
          volume += area * (hi - lo)
        } else {
          best.offer(f.point({ ..q, z: first, }), f.point({ ..q, z: second, }))
        }
      } else if best.distance > EPS {
        let pair = Nearest::new()
        for s in x.sides {
          for t in y.sides {
            pair.trims(s.curve, t.curve)
            crossings(s.curve, t.curve, p => pair.offer(p, p))
          }
        }
        best.offer(
          f.point({ ..pair.a, z: first, }),
          f.point({ ..pair.b, z: second, }),
        )
      }
    }
  }
  best.result(volume)
}

///|
// For a polyhedron every minimum occurs at a vertex against a face
// or between edges. Include piercing edges for grazing configurations.
fn Nearest::planes(n : Nearest, a : Body, b : Body, swap : Bool) -> Unit {
  for face in b.faces {
    guard face.surface is Plane(o, z) else { continue }
    let d = b.patch(face).domain()
    for p in a.vertices {
      let q = p.sub(z.scale(p.sub(o).dot(z)))
      if p.sub(q).length() < n.distance && d.contains(q) {
        if swap {
          n.offer(q, p)
        } else {
          n.offer(p, q)
        }
      }
    }
    for e in a.edges {
      let x = a.vertices[e.start]
      let y = a.vertices[e.end]
      let u = x.sub(o).dot(z)
      let w = y.sub(o).dot(z)
      if u * w < 0 {
        let p = e.curve.at(u / (u - w))
        if d.contains(p) {
          n.offer(p, p)
        }
      }
    }
  }
}

///|
fn common_measure(b : Body) -> Clearance raise {
  let volume = b.properties().volume_mm3
  guard volume > 0 else { fail("Invalid common volume") }
  let p = b.vertices[0]
  { contact: Interference, gap_mm: 0, common_mm3: volume, first: p, second: p, }
}

///|
fn planar_clearance(a : Body, b : Body) -> Clearance raise {
  let n = Nearest::new()
  let (x, y) = a.bounds()
  let (u, w) = b.bounds()
  if Limits::{ low: x, high: y, }.overlaps({ low: u, high: w, }) {
    let patches = planar_patches(a, b, Common)
    if !patches.is_empty() {
      return common_measure(stitch(patches))
    }
  }
  n.planes(a, b, false)
  n.planes(b, a, true)
  for e in a.edges {
    for t in b.edges {
      n.trims(e.curve, t.curve)
    }
  }
  n.result(0)
}

///|
// Project onto the actual trimmed support. A nearby point on the
// extension of a face is not a witness.
fn Surface::projection(s : Surface, p : Vec) -> Vec? {
  match s {
    Plane(o, z) => Some(p.sub(z.scale(p.sub(o).dot(z))))
    Spline(net) => {
      let (x, y) = net.project(p)
      Some(net.at(x, y).point)
    }
    Sphere(f, r) => {
      let d = p.sub(f.origin)
      if d.length() <= EPS {
        None
      } else {
        Some(f.origin.add(d.unit().scale(r)))
      }
    }
    Cylinder(f, r) | Cone(f, r, _) | Torus(f, r, _) => {
      let d = p.sub(f.origin)
      let h = d.dot(f.z)
      let radial = d.sub(f.z.scale(h))
      if radial.length() <= EPS {
        return None
      }
      let u = radial.unit()
      let o = f.origin.add(u.scale(r))
      match s {
        Torus(_, _, t) => {
          let delta = p.sub(o)
          if delta.length() <= EPS {
            None
          } else {
            Some(o.add(delta.unit().scale(t)))
          }
        }
        Cone(_, _, k) => {
          let z = f.z.add(u.scale(k))
          Some(o.add(z.scale(p.sub(o).dot(z) / z.dot(z))))
        }
        _ => Some(o.add(f.z.scale(h)))
      }
    }
    Extrusion(c, z) => {
      let h = p.sub(c.at(0)).dot(z)
      Some(c.nearest_trim(p.sub(z.scale(h))).add(z.scale(h)))
    }
  }
}

///|
fn Arrangement::project(a : Arrangement, p : Vec) -> Vec {
  let result = Nearest::new()
  for d in a.domains {
    if d.patch.surface.projection(p) is Some(q) &&
      p.sub(q).length() < result.distance &&
      d.contains(q) {
      result.offer(p, q)
    }
    for w in d.patch.loops {
      for c in w {
        result.offer(p, c.nearest_trim(p))
      }
    }
  }
  result.b
}

///|
fn Body::full_sphere(b : Body) -> (Vec, Double)? {
  guard b.faces[0].surface is Sphere(f, r) else { return None }
  if b.faces.all(face => {
      face.surface is Sphere(g, s) &&
      near(g.origin, f.origin) &&
      (r - s).abs() <= EPS
    }) {
    Some((f.origin, r))
  } else {
    None
  }
}

///|
// The lens can collapse to a single point, which cannot be sewn as a
// solid. Evaluate the axial interval and two spherical caps directly.
fn round_clearance(p : Vec, r : Double, q : Vec, s : Double) -> Clearance raise {
  let d = p.sub(q).length()
  let u = if d > EPS { q.sub(p).unit() } else { v(1, 0, 0) }
  let n = Nearest::new()
  if d >= r + s - EPS {
    n.offer(p.add(u.scale(r)), q.sub(u.scale(s)))
    return n.result(0)
  }
  let x = p.add(u.scale(r.min(d + s)))
  n.offer(x, x)
  let small = r.min(s)
  if d <= (r - s).abs() + EPS {
    return n.result(4 * @math.PI * small * small * small / 3)
  }
  let h = r + s - d
  n.result(
    @math.PI *
    h *
    h *
    (d * d + 2 * d * (r + s) - 3 * (r - s) * (r - s)) /
    (12 * d),
  )
}

///|
/// Evaluate two validated, already placed boundaries. Return nearest
/// points in the common frame, or common volume and a shared witness.
/// Report an error when the analytic result cannot be established.
pub fn Body::clearance(a : Body, b : Body) -> Clearance raise {
  if a.full_sphere() is Some((p, r)) && b.full_sphere() is Some((q, s)) {
    return round_clearance(p, r, q, s)
  }
  let tried = []
  for face in a.faces {
    guard face.surface is Plane(o, z) else { continue }
    if tried.any(n => z.cross(n).length() < 1.0e-11) {
      continue
    }
    tried.push(z)
    let f = axis(o, perpendicular(z), z)
    if a.bands(f) is Some(x) && b.bands(f) is Some(y) {
      return band_clearance(x, y, f)
    }
  }
  if a.faces.all(t => t.surface is Plane(_, _)) &&
    b.faces.all(t => t.surface is Plane(_, _)) {
    return planar_clearance(a, b)
  }
  let left = Arrangement::new(a)
  let right = Arrangement::new(b)
  let n = Nearest::new()
  for edge in a.edges {
    for t in [0.0, 0.5] {
      let p = edge.curve.at(t)
      n.offer(p, right.project(p))
    }
  }
  for edge in b.edges {
    for t in [0.0, 0.5] {
      let p = edge.curve.at(t)
      n.offer(left.project(p), p)
    }
  }
  for _ in 0..<48 {
    let d = n.distance
    n.offer(left.project(n.b), n.b)
    n.offer(n.a, right.project(n.a))
    if d - n.distance < 1.0e-12 {
      break
    }
  }
  // Accept the nearest candidate only with a matching separating bound.
  let directions = []
  if n.distance > EPS {
    directions.push(n.b.sub(n.a).unit())
  }
  for side in [left, right] {
    for d in side.domains {
      if d.patch.surface.on(n.a) {
        directions.push(d.patch.surface.normal(n.a))
      }
      if d.patch.surface.on(n.b) {
        directions.push(d.patch.surface.normal(n.b))
      }
    }
  }
  for z in directions {
    if !z.length().is_finite() {
      continue
    }
    let f = axis(n.a, perpendicular(z), z).inverse()
    let (lo, hi) = a.transform(f).bounds()
    let (u, w) = b.transform(f).bounds()
    if (lo.z - w.z).max(u.z - hi.z) >= n.distance - EPS {
      return n.result(0)
    }
  }
  let common = spatial_boolean(a, b, Common)
  common_measure(common.body())
}
