///|
// Work on the unique edges, then use the same curve on both incident
// patches. A moved junction must satisfy all its supporting surfaces.
priv struct Trims {
  body : Body
  points : Map[Int32, Vec]
  curves : Map[Int32, Curve]
  surfaces : Map[Int32, Surface]
}

///|
fn Trims::new(b : Body) -> Trims {
  { body: b, points: Map([]), curves: Map([]), surfaces: Map([]), }
}

///|
fn Trims::put(t : Trims, i : Int32, p : Vec) -> Unit raise {
  guard t.points.get(i) is None || near(t.points[i], p) else {
    fail("Adjacent faces disagree at a vertex")
  }
  t.points[i] = p
}

///|
fn Trims::rim(t : Trims, i : Int32, c : Curve) -> Unit raise {
  let e = t.body.edges[i]
  t.put(e.start, c.at(0))
  t.put(e.end, c.at(1))
  t.curves[i] = c
}

///|
fn Trims::finish(
  t : Trims,
  overrides~ : Map[(Int32, Int32), Curve] = Map([]),
  additions~ : Array[Patch] = [],
) -> Body raise {
  let b = t.body
  let edges = b.edges.mapi((i, e) => {
    if t.curves.get(i) is Some(c) {
      return c
    }
    if !t.points.contains(e.start) && !t.points.contains(e.end) {
      return e.curve
    }
    guard e.curve is Line(a, z) else {
      fail("Cannot extend this neighbouring curve")
    }
    let p = t.points.get(e.start).unwrap_or(a)
    let q = t.points.get(e.end).unwrap_or(z)
    guard q.sub(p).dot(z.sub(a).unit()) > EPS else {
      fail("Face would cross an adjacent edge")
    }
    Line(p, q)
  })
  let patches = b.faces.mapi((i, face) => {
    let loops = face.loops.map(w => {
      w.map(u => {
        let c = overrides.get((i, u.edge)).unwrap_or(edges[u.edge])
        if u.forward {
          c
        } else {
          c.reverse()
        }
      })
    })
    {
      ..b.patch(face),
      loops,
      surface: t.surfaces.get(i).unwrap_or(face.surface),
    }
  })
  patches.append(additions)
  checked_patches(patches)
}

///|
// Intersect the parallel generators of a cylinder with a new end plane.
// The resulting two conjugate radii also represent an oblique ellipse.
fn project_rim(c : Curve, dir : Vec, o : Vec, n : Vec) -> Curve raise {
  let den = dir.dot(n)
  guard den.abs() > EPS else { fail("Face is parallel to a generator") }
  fn shift(x : Vec) -> Vec {
    x.sub(dir.scale(x.dot(n) / den))
  }
  fn point(x : Vec) -> Vec {
    o.add(shift(x.sub(o)))
  }
  match c {
    Arc(p, x, y, a) => Arc(point(p), shift(x), shift(y), a)
    Bezier(a, b, c, d) => Bezier(point(a), point(b), point(c), point(d))
    _ => fail("Choose a regular extrusion")
  }
}

///|
fn Body::change_plane(b : Body, i : Int32, to : Frame) -> Body raise {
  let t = Trims::new(b)
  let face = b.faces[i]
  let n = to.z
  let o = to.origin
  t.surfaces[i] = Plane(o, if face.positive { n } else { n.scale(-1) })
  let picked = Map([])
  for w in face.loops {
    for u in w {
      let e = b.edges[u.edge]
      picked[e.start] = true
      picked[e.end] = true
      if e.curve is Line(_, _) {
        continue
      }
      let j = if e.faces[0] == i { e.faces[1] } else { e.faces[0] }
      let dir = match b.faces[j].surface {
        Cylinder(f, _) => f.z
        Extrusion(_, v) => v
        _ => fail("Cannot extend this neighbouring surface")
      }
      t.rim(u.edge, project_rim(e.curve, dir, o, n))
    }
  }
  for e in b.edges {
    if e.faces.contains(i) {
      continue
    }
    for k in [e.start, e.end] {
      if !picked.contains(k) || t.points.contains(k) {
        continue
      }
      guard e.curve is Line(a, z) else {
        fail("Cannot extend this neighbouring curve")
      }
      let d = z.sub(a).unit()
      let p = b.vertices[k]
      guard d.dot(n).abs() > EPS else {
        fail("Face is parallel to a generator")
      }
      t.put(k, p.add(d.scale(o.sub(p).dot(n) / d.dot(n))))
    }
  }
  guard t.points.length() == picked.length() else {
    fail("Unresolved face junction")
  }
  t.finish()
}

///|
// Periodic walls can be split at seams. Walk only connected patches on
// the same support. Never change a distant coaxial hole.
fn Body::change_barrel(
  b : Body,
  i : Int32,
  from : Frame,
  to : Frame,
  r : Double,
) -> Body raise {
  guard b.faces[i].surface is Cylinder(_, old) && r > EPS && r <= 10000 else {
    fail("Check cylinder radius")
  }
  let t = Trims::new(b)
  let group = [i]
  let mut k = 0
  let rot = to.then(from.inverse())
  while k < group.length() {
    let j = group[k]
    k += 1
    let face = b.faces[j]
    guard face.surface is Cylinder(f, _) else {
      fail("Choose a cylindrical wall")
    }
    t.surfaces[j] = Cylinder(rot.then(f), r)
    for w in face.loops {
      for u in w {
        let e = b.edges[u.edge]
        let m = if e.faces[0] == j { e.faces[1] } else { e.faces[0] }
        match b.faces[m].surface {
          Cylinder(g, r2) if (old - r2).abs() < EPS &&
            near(f.z, g.z) &&
            g.origin.sub(f.origin).cross(f.z).length() < EPS =>
            if !group.contains(m) {
              group.push(m)
            }
          Plane(p, n) => {
            guard e.curve is Arc(o, x, y, a) else {
              fail("Choose a complete round wall")
            }
            fn radial(d : Vec) -> Vec {
              rot.direction(d.sub(from.z.scale(from.z.dot(d)))).scale(r / old)
            }
            let c = Arc(rot.point(o), radial(x), radial(y), a)
            t.rim(u.edge, project_rim(c, to.z, p, n))
          }
          _ => fail("Cylinder has an intersecting feature")
        }
      }
    }
  }
  t.finish()
}

///|
// Stitching enforces incidence. Also check oriented planar boundaries,
// since a bore moved wholly outside a face can still have two edge uses.
fn checked_patches(patches : Array[Patch]) -> Body raise {
  for patch in patches {
    guard patch.surface is Plane(o, n) else { continue }
    let frame = normal_frame(o, if patch.positive { n } else { n.scale(-1) }).inverse()
    let rings = patch.loops.map(w => {
      w.map(c => Side::{ curve: c.placed(frame), sources: patch.sources, })
    })
    let all = []
    for i, w in rings {
      guard (if i == 0 {
        winding(w) > EPS * EPS
      } else {
        winding(w) < -EPS * EPS
      }) else {
        fail("Face would collapse")
      }
      if i > 0 {
        let p = w[0].curve.at(0.5)
        guard inside(rings[0], p) else { fail("Opening leaves the face") }
        for j in 1..<i {
          guard !inside(rings[j], p) && !inside(w, rings[j][0].curve.at(0.5)) else {
            fail("Openings overlap")
          }
        }
      }
      for s in w {
        let a = s.curve
        for (j, b) in all {
          let mut crossed = false
          crossings(a, b, p => {
            if i != j ||
              !(near(p, a.at(0)) || near(p, a.at(1))) ||
              !(near(p, b.at(0)) || near(p, b.at(1))) {
              crossed = true
            }
          })
          guard !crossed else { fail("Edited boundaries intersect") }
        }
        all.push((i, a))
      }
    }
  }
  let body = stitch(patches)
  // A tilted floor can pierce the back without reversing a single
  // boundary edge. Test bounded intersections, not just the shell graph.
  for i, patch in patches {
    let domain = patch.domain()
    let bounds = patch.limits()
    for edge in body.edges {
      if edge.faces.contains(i) {
        continue
      }
      let c = edge.curve
      if c is Line(a, b) {
        let box : Limits = {
          low: v(a.x.min(b.x), a.y.min(b.y), a.z.min(b.z)),
          high: v(a.x.max(b.x), a.y.max(b.y), a.z.max(b.z)),
        }
        if !bounds.overlaps(box) {
          continue
        }
        // A returning span can cross a coplanar wall. The implicit
        // polynomial vanishes identically, so it has no isolated roots.
        if patch.surface is Plane(o, n) &&
          patch.surface.on(a) &&
          patch.surface.on(b) {
          let frame = normal_frame(o, n).inverse()
          let line = c.placed(frame)
          for w in patch.loops {
            for side in w {
              let other = side.placed(frame)
              let mut crossed = false
              crossings(line, other, p => {
                if !(near(p, line.at(0)) || near(p, line.at(1))) ||
                  !(near(p, other.at(0)) || near(p, other.at(1))) {
                  crossed = true
                }
              })
              guard !crossed else { fail("Edited boundaries intersect") }
            }
          }
        }
      }
      for t in c.pierce(patch.surface) {
        let p = c.at(t)
        if patch.surface.on(p) && !domain.border(p) && domain.contains(p) {
          fail("Edited boundaries intersect")
        }
      }
    }
  }
  body
}
