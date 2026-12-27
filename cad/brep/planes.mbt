///|
// Plane arrangements are evaluated in a point basis for each support.
// The same 3D edge/plane intersections split traces on both operands.
// No display vertices, tessellation or triangle inference are involved.
priv struct Flat {
  frame : Frame
  profile : Array[Side]
  sources : Array[String]
}

///|
fn Body::flats(body : Body) -> Array[Flat] raise {
  body.faces.map(face => {
    guard face.surface is Plane(o, n) else {
      fail("Unsupported curved surface intersection")
    }
    let z = if face.positive { n } else { n.scale(-1) }
    let frame = axis(o, body.trim(face.loops[0][0]).derivative(0).unit(), z)
    let profile = []
    for wire in face.loops {
      for u in wire {
        let c = body.trim(u)
        guard c is Line(_, _) else { fail("Unsupported non-linear plane trim") }
        profile.push(Side::{
          curve: c.placed(frame.inverse()),
          sources: face.sources,
        })
      }
    }
    { frame, profile, sources: face.sources, }
  })
}

///|
fn coplanar(f : Frame, g : Frame) -> Bool {
  f.z.cross(g.z).length() < 1.0e-11 &&
  f.z.dot(f.origin.sub(g.origin)).abs() <= EPS
}

///|
// Return oriented face traces, including collinear spans and shared edges.
fn Flat::traces(face : Flat, f : Frame) -> Array[Side] {
  let delta = f.inverse().then(face.frame)
  if coplanar(f, face.frame) {
    return face.profile.map(s => {
      let e = Side::{ ..s, curve: s.curve.placed(delta), }
      if delta.z.z < 0 {
        e.reverse()
      } else {
        e
      }
    })
  }
  let d = v(-delta.z.y, delta.z.x, 0)
  if d.length() < 1.0e-11 {
    return []
  }
  let points = []
  for s in face.profile {
    let a = delta.point(s.curve.at(0))
    let b = delta.point(s.curve.at(1))
    if a.z.abs() <= EPS {
      points.push(v(a.x, a.y, 0))
    } else if b.z.abs() > EPS && a.z * b.z < 0 {
      points.push(a.add(b.sub(a).scale(a.z / (a.z - b.z))))
    }
  }
  points.sort_by((p, q) => p.dot(d).compare(q.dot(d)))
  let result = []
  for i in 1..<points.length() {
    let p = points[i - 1]
    let q = points[i]
    if near(p, q) {
      continue
    }
    let t = delta.inverse().point(p.add(q).scale(0.5))
    if inside(face.profile, t) ||
      face.profile.any(e => e.curve.parameter(t) is Some(_)) {
      result.push(Side::{ curve: Line(p, q), sources: face.sources, })
    }
  }
  result
}

///|
// A support has two material bits. At a coincident face the oriented
// normal gives both exactly. Away from it a transverse ray gives parity.
fn materials(faces : Array[Flat], p : Vec, f : Frame) -> (Bool, Bool) raise {
  let q = f.point(p)
  for face in faces {
    let g = face.frame
    if coplanar(f, g) && inside(face.profile, g.inverse().point(q)) {
      let same = f.z.dot(g.z) > 0
      return (same, !same)
    }
  }
  for d in [v(0.197, 0.411, 1), v(1, -0.53, 0.27), v(-0.38, 1, -0.792)] {
    let mut parity = false
    let mut hit_edge = false
    for face in faces {
      let g = face.frame
      let dot = g.z.dot(d)
      if dot.abs() < 1.0e-12 {
        continue
      }
      let t = g.z.dot(g.origin.sub(q)) / dot
      if t <= 0 {
        continue
      }
      let point = g.inverse().point(q.add(d.scale(t)))
      if face.profile.any(s => s.curve.parameter(point) is Some(_)) {
        hit_edge = true
        break
      }
      if inside(face.profile, point) {
        parity = !parity
      }
    }
    if !hit_edge {
      return (parity, parity)
    }
  }
  fail("Indeterminate material parity")
}

///|
fn planar_boolean(left : Body, right : Body, op : Boolean) -> Part raise {
  { form: Boundary(stitch(planar_patches(left, right, op))), }
}

///|
fn planar_patches(
  left : Body,
  right : Body,
  op : Boolean,
) -> Array[Patch] raise {
  let a = left.flats()
  let b = right.flats()
  let all = a + b
  let planes = []
  let patches = []
  for source in all {
    let f = source.frame
    if planes.any(g => coplanar(f, g)) {
      continue
    }
    planes.push(f)
    let supports = []
    let lines = []
    for face in all {
      let spans = face.traces(f)
      if coplanar(f, face.frame) {
        supports.push(spans)
      }
      lines.append(spans)
    }
    let cuts = []
    for i, line in lines {
      for j in 0..<i {
        crossings(line.curve, lines[j].curve, p => cuts.push(p))
      }
    }
    let traces = split_at(lines, cuts)
    let front = []
    let back = []
    fn orientation(p : Vec) -> Int32 raise {
      if !supports.any(region => inside(region, p)) {
        return 0
      }
      let (am, ap) = materials(a, p, f)
      let (bm, bp) = materials(b, p, f)
      let m = op.select(am, bm)
      let plus = op.select(ap, bp)
      if m == plus {
        0
      } else if m {
        1
      } else {
        -1
      }
    }
    for i, s in traces {
      let c = s.curve
      let mut duplicate = false
      for j in 0..<i {
        let t = traces[j].curve
        if c.same(t) || c.same(t.reverse()) {
          duplicate = true
          break
        }
      }
      if duplicate {
        continue
      }
      let m = c.at(0.5)
      let d = c.derivative(0)
      let mut gap = d.length() * 0.25
      for other in traces {
        let line = other.curve
        let e = line.derivative(0)
        let t = m.sub(line.at(0)).dot(e) / e.dot(e)
        let distance = line.at(t.clamp(min=0, max=1)).sub(m).length()
        if distance > EPS {
          gap = gap.min(distance * 0.25)
        }
      }
      let offset = v(-d.y, d.x, 0).unit().scale(gap)
      let l = orientation(m.add(offset))
      let r = orientation(m.sub(offset))
      if l == r {
        continue
      }
      if l == 1 {
        front.push(s)
      }
      if r == 1 {
        front.push(s.reverse())
      }
      if l == -1 {
        back.push(s)
      }
      if r == -1 {
        back.push(s.reverse())
      }
    }
    for (edges, top) in [(front, true), (back, false)] {
      for island in regions(edges) {
        let sides = island.flatten()
        let names = []
        for owner in supports {
          if overlaps(sides, owner) {
            names.append(owner[0].sources)
          }
        }
        patches.append(plane_patches(sides, f, top, unique(names)))
      }
    }
  }
  patches
}

///|
// Recover a prismatic decomposition along the tool axis when every
// supporting plane is an end or a generator. This keeps side sketches
// on a hollow enclosure in the same curve arrangement as top sketches.
fn Body::slices(body : Body, f : Frame) -> Stack? raise {
  for face in body.faces {
    guard face.surface is Plane(_, n) &&
      (n.dot(f.z).abs() < 1.0e-11 || n.cross(f.z).length() < 1.0e-11) else {
      return None
    }
  }
  if !body.edges.all(e => e.curve is Line(_, _)) {
    return None
  }
  let flat = body.flats()
  let heights = []
  let points = []
  for p in body.vertices {
    let q = f.inverse().point(p)
    if !heights.any(h => (q.z - h).abs() <= EPS) {
      heights.push(q.z)
    }
    points.push(v(q.x, q.y, 0))
  }
  heights.sort()
  let levels = []
  for i, h in heights {
    let section = f.then(@solid.translation(v(0, 0, h)))
    let caps = []
    for face in flat {
      if coplanar(face.frame, section) {
        caps.push(Cap::{
          sides: face.traces(section),
          top: face.frame.z.dot(f.z) > 0,
          sources: face.sources,
        })
      }
    }
    let walls = []
    if i + 1 < heights.length() {
      let mid = f.then(@solid.translation(v(0, 0, (h + heights[i + 1]) / 2)))
      for face in flat {
        if face.frame.z.dot(f.z).abs() < 1.0e-11 {
          walls.append(face.traces(mid))
        }
      }
    }
    levels.push(Level::{ height: h, above: split_at(walls, points), caps, })
  }
  Some({ frame: f, levels, })
}
