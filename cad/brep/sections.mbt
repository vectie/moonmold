///|
// All sections are clipped at events on either operand. A point shared
// by two chart boundaries is one event, even at a periodic seam.
priv struct Pair {
  a : Domain
  b : Domain
  events : Array[Vec]
}

///|
fn Pair::new(
  a : Domain,
  b : Domain,
  first? : (Body, Int32),
  second? : (Body, Int32),
  stations? : Array[Vec],
) -> Pair raise {
  let events = []
  fn add(p : Vec) {
    if !events.any(q => near(p, q)) {
      events.push(p)
    }
  }
  fn collect(x : Domain, y : Domain, source : (Body, Int32)?) -> Unit raise {
    let s = y.patch.surface
    for i, w in x.patch.loops {
      for j, c in w {
        if c is Trace(_) && source is Some((body, k)) {
          let edge = body.edges[body.faces[k].loops[i][j].edge]
          if body.rim_events(edge, s) is Some(points) {
            for p in points {
              if y.contains(p) || y.border(p) {
                add(p)
                if stations is Some(points) && !points.any(q => near(p, q)) {
                  points.push(p)
                }
              }
            }
            continue
          }
        }
        let start = c.at(0)
        if s.on(start) && (y.contains(start) || y.border(start)) {
          add(start)
        }
        for t in c.pierce(s) {
          let p = c.at(t)
          if s.on(p) && (y.contains(p) || y.border(p)) {
            add(p)
          }
        }
      }
    }
  }
  collect(a, b, first)
  collect(b, a, second)
  { a, b, events, }
}

///|
fn Pair::within(pair : Pair, p : Vec) -> Bool {
  (pair.a.contains(p) || pair.a.border(p)) &&
  (pair.b.contains(p) || pair.b.border(p))
}

///|
fn Pair::straight(pair : Pair, origin : Vec, direction : Vec) -> Array[Curve] {
  let d = direction.unit()
  let pts = pair.events.filter(p => p.sub(origin).cross(d).length() < EPS)
  pts.sort_by((p, q) => p.dot(d).compare(q.dot(d)))
  let result = []
  for i in 1..<pts.length() {
    let c = Curve::Line(pts[i - 1], pts[i])
    if pair.within(c.at(0.5)) {
      result.push(c)
    }
  }
  result
}

///|
fn Pair::ellipse(pair : Pair, o : Vec, x : Vec, y : Vec) -> Array[Curve] {
  let full = Curve::Arc(o, x, y, 2 * @math.PI)
  let angles = []
  for q in pair.events {
    if full.parameter(q) is Some(t) {
      angles.push(t)
    }
  }
  if angles.is_empty() {
    angles.push(0.0)
  }
  if angles.length() == 1 {
    angles.push(angles[0] + 0.5)
  }
  angles.sort()
  angles.push(angles[0] + 1)
  let curves = []
  for i in 1..<angles.length() {
    let c = full.trim(angles[i - 1], angles[i])
    if !near(c.at(0), c.at(1)) && pair.within(c.at(0.5)) {
      curves.push(c)
    }
  }
  curves
}

///|
fn Pair::round_section(
  pair : Pair,
  o : Vec,
  n : Vec,
  r2 : Double,
) -> Array[Curve] raise {
  if r2 <= EPS * EPS {
    if pair.within(o) {
      fail("Tangent point on bounded supports")
    }
    return []
  }
  let x = perpendicular(n).scale(r2.sqrt())
  pair.ellipse(o, x, n.cross(x))
}

///|
fn Pair::sections(
  pair : Pair,
  external_contacts~ : Bool = false,
) -> Array[Curve] raise {
  let a = pair.a.patch.surface
  let b = pair.b.patch.surface
  match (a, b) {
    (Spline(_), Extrusion(_, _)) => pair.wall(pair.b, a)
    (Extrusion(_, _), Spline(_)) => pair.wall(pair.a, b)
    (Spline(net), s) | (s, Spline(net)) =>
      pair.freeform(net, s, external_contacts~)
    (Plane(p, n), Plane(q, m)) => {
      let d = n.cross(m)
      if d.length() < 1.0e-11 {
        if p.sub(q).dot(n).abs() <= EPS && !pair.events.is_empty() {
          fail("Overlapping coplanar trims in spatial Boolean")
        }
        return []
      }
      pair.straight(p.add(d.cross(n).scale(q.sub(p).dot(m) / d.dot(d))), d)
    }
    (Plane(p, n), Sphere(f, r)) | (Sphere(f, r), Plane(p, n)) => {
      let h = p.sub(f.origin).dot(n)
      pair.round_section(f.origin.add(n.scale(h)), n, r * r - h * h)
    }
    (Sphere(f, r), Sphere(g, s)) => {
      let v = g.origin.sub(f.origin)
      let d = v.length()
      if d < EPS {
        if (r - s).abs() < EPS {
          fail("Coincident spherical supports")
        }
        return []
      }
      let h = (d * d + r * r - s * s) / (2 * d)
      pair.round_section(
        f.origin.add(v.unit().scale(h)),
        v.unit(),
        r * r - h * h,
      )
    }
    (Plane(p, n), Cylinder(f, r)) | (Cylinder(f, r), Plane(p, n)) => {
      let h = p.sub(f.origin).dot(n)
      let k = n.dot(f.z)
      if k.abs() < 1.0e-11 {
        if (h.abs() - r).abs() <= EPS && !pair.events.is_empty() {
          fail("Tangent cylinder on a plane")
        }
        if h.abs() >= r - EPS {
          return []
        }
        let o = f.origin.add(n.scale(h))
        let d = f.z.cross(n).scale((r * r - h * h).sqrt())
        return pair.straight(o.add(d), f.z) + pair.straight(o.sub(d), f.z)
      }
      let x = f.x.sub(f.z.scale(n.dot(f.x) / k)).scale(r)
      let y = f.y.sub(f.z.scale(n.dot(f.y) / k)).scale(r)
      pair.ellipse(f.origin.add(f.z.scale(h / k)), x, y)
    }
    (Cylinder(f, r), Cylinder(g, s)) if f.z.cross(g.z).length() < 1.0e-11 => {
      let u = g.origin.sub(f.origin)
      let v = u.sub(f.z.scale(u.dot(f.z)))
      let d = v.length()
      if d < EPS && (r - s).abs() < EPS {
        fail("Coincident cylindrical supports")
      }
      if !pair.events.is_empty() &&
        ((d - r - s).abs() <= EPS || (d - (r - s).abs()).abs() <= EPS) {
        fail("Tangent cylindrical supports")
      }
      if d > r + s - EPS || d < (r - s).abs() + EPS {
        return []
      }
      let h = (d * d + r * r - s * s) / (2 * d)
      let o = f.origin.add(v.unit().scale(h))
      let offset = f.z.cross(v.unit()).scale((r * r - h * h).sqrt())
      pair.straight(o.add(offset), f.z) + pair.straight(o.sub(offset), f.z)
    }
    (Plane(p, n), Cone(f, r, k)) | (Cone(f, r, k), Plane(p, n)) if f.z
      .cross(n)
      .length() <
      1.0e-11 => {
      let h = p.sub(f.origin).dot(f.z)
      let radius = r + k * h
      if radius <= EPS {
        return []
      }
      pair.round_section(f.origin.add(f.z.scale(h)), f.z, radius * radius)
    }
    (Plane(p, n), Torus(f, r, t)) | (Torus(f, r, t), Plane(p, n)) if f.z
      .cross(n)
      .length() <
      1.0e-11 => {
      let h = p.sub(f.origin).dot(f.z)
      if h.abs() >= t - EPS {
        return []
      }
      let radius = (t * t - h * h).sqrt()
      let o = f.origin.add(f.z.scale(h))
      pair.round_section(o, f.z, (r - radius) * (r - radius)) +
      pair.round_section(o, f.z, (r + radius) * (r + radius))
    }
    (Extrusion(_, _), _) => pair.wall(pair.a, b)
    (_, Extrusion(_, _)) => pair.wall(pair.b, a)
    (Torus(f, r, t), _) => pair.ring(f, r, t, b)
    (_, Torus(f, r, t)) => pair.ring(f, r, t, a)
    (Cylinder(_, r), Cylinder(g, s)) if r > s => pair.sweep(g, s, 0, a)
    (Cylinder(f, r), _) => pair.sweep(f, r, 0, b)
    (_, Cylinder(f, r)) => pair.sweep(f, r, 0, a)
    (Cone(f, r, k), _) => pair.sweep(f, r, k, b)
    (_, Cone(f, r, k)) => pair.sweep(f, r, k, a)
  }
}
