///|
// A playback pose belongs to the view. Editing and exports continue to use
// the committed journal. Stop at the first sampled pair contact.
fn Station::seek(a : Station, s : Studio, index : Int32) -> Unit raise {
  guard a.op == Travel && a.samples.get(index) is Some(frame) else {
    fail("Preview a trajectory first")
  }
  let d = s.design.revise([Position([(a.index(0), a.index(1))], [frame.at])])
  a.pose = Some(d)
  a.frame = index
  s.drawing = None
  let contact = !(frame.distance.contact is Separated)
  if index + 1 == a.samples.length() || contact {
    a.playing = false
  }
  a.result = (index + 1).to_string() +
    " / " +
    a.samples.length().to_string() +
    "   " +
    distance_text(frame.at) +
    (if contact { s.l(" · contact", " · 接触") } else { "" })
}

///|
fn Station::play(a : Station, s : Studio) -> Unit raise {
  if a.playing {
    a.playing = false
    return
  }
  let index = if a.frame < 0 || a.frame + 1 >= a.samples.length() {
    0
  } else {
    a.frame + 1
  }
  a.seek(s, index)
  a.playing = index + 1 < a.samples.length() &&
    a.samples[index].distance.contact is Separated
}

///|
// Minimum translation for convex planar bodies. Test all face normals
// and all nonparallel edge pairs. Other surfaces retain their box bound.
fn penetration(lhs : @brep.Body, rhs : @brep.Body) -> Double? {
  let axes = []
  for b in [lhs, rhs] {
    guard b.shells.length() == 1 && b.edges.all(e => e.curve is Line(_, _)) else {
      return None
    }
    for f in b.faces {
      guard f.surface is Plane(p, n) && f.loops.length() == 1 else {
        return None
      }
      if b.vertices.any(q => q.sub(p).dot(n) > 1.0e-8) &&
        b.vertices.any(q => q.sub(p).dot(n) < -1.0e-8) {
        return None
      }
      axes.push(n.unit())
    }
  }
  fn range(points : Array[Vec], axis : Vec) {
    let mut lo = 1.0e100
    let mut hi = -1.0e100
    for p in points {
      let n = p.dot(axis)
      lo = lo.min(n)
      hi = hi.max(n)
    }
    (lo, hi)
  }
  let mut depth = 1.0e100
  fn project(axis : Vec) {
    let (a, b) = range(lhs.vertices, axis)
    let (c, d) = range(rhs.vertices, axis)
    depth = depth.min(b - c).min(d - a)
  }
  for n in axes {
    project(n)
  }
  for e in lhs.edges {
    let a = e.curve.at(1).sub(e.curve.at(0)).unit()
    for f in rhs.edges {
      let axis = a.cross(f.curve.at(1).sub(f.curve.at(0)).unit())
      if axis.length() > 1.0e-10 {
        project(axis.unit())
      }
    }
  }
  if depth >= 0 {
    Some(depth)
  } else {
    None
  }
}
