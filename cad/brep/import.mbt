///|
// A reference is scoped to one imported solid. Preserve the source face
// number through sewing, placement, duplication and subsequent edits.
#derive(Eq, Hash, ToJson, FromJson)
pub(all) struct InputFace {
  entity : Int32
  surface : Surface
  loops : Array[Array[Curve]]
  positive : Bool
}

///|
fn Curve::valid_input(c : Curve) -> Bool {
  match c {
    Rational(net, a, b) =>
      try {
        net.validate()
        a >= 0 &&
        a <= 1 &&
        b >= 0 &&
        b <= 1 &&
        a != b &&
        !near(c.at(0), c.at(1))
      } catch {
        _ => false
      }
    Line(a, b) => !near(a, b)
    Arc(_, x, y, t) =>
      t > 0 && t <= 2 * @math.PI && x.cross(y).length() > EPS * EPS
    Bezier(a, _, _, b) => !near(a, b)
    Trace(p) => p.length() >= 4 && p.length() % 3 == 1 && p.length() <= 3073
  }
}

///|
fn Surface::valid_input(s : Surface) -> Bool {
  fn unit(x : Vec) -> Bool {
    (x.length() - 1).abs() < EPS
  }
  fn valid(f : Frame) -> Bool {
    unit(f.x) &&
    unit(f.y) &&
    unit(f.z) &&
    near(f.x.cross(f.y), f.z) &&
    near(f.y.cross(f.z), f.x)
  }
  match s {
    Plane(_, n) => unit(n)
    Cylinder(f, r) | Sphere(f, r) => valid(f) && r > EPS
    Cone(f, r, m) => valid(f) && r >= 0 && m.abs() > EPS
    Torus(f, r, t) => valid(f) && r > t && t > EPS
    Extrusion(c, d) => c.valid_input() && unit(d)
    Spline(net) =>
      try {
        net.validate()
        true
      } catch {
        _ => false
      }
  }
}

///|
pub fn sew(faces : Array[InputFace]) -> Part raise {
  let seen = Map([])
  guard faces.length() >= 2 && faces.length() <= 4096 else {
    fail("Invalid imported shell size")
  }
  let patches : Array[Patch] = []
  for f in faces {
    guard f.entity > 0 &&
      !seen.contains(f.entity) &&
      f.surface.valid_input() &&
      f.loops.all(w => w.all(c => c.valid_input())) else {
      fail("Invalid imported face #" + f.entity.to_string())
    }
    seen[f.entity] = true
    let tag = "step/" + f.entity.to_string()
    let patch : Patch = {
      sources: [tag],
      surface: f.surface,
      positive: f.positive,
      loops: f.loops,
    }
    if f.surface is Spline(net) &&
      f.loops is [wire] &&
      wire.length() == 6 &&
      periodic_axis(net) != 0 {
      patches.append(split_imported_strip(net, wire, f.positive, tag))
      continue
    }
    // A full periodic wall may also arrive with two independent rims
    // and no explicit seam. Pair opposite arc uses by radial direction.
    let mut walls = f.loops
    if f.surface is (Cylinder(frame, _) | Cone(frame, _, _)) &&
      f.loops is [[a, b], [x, y]] &&
      [a, b, x, y].all(c => c is Arc(_, _, _, t) && (t - @math.PI).abs() < EPS) {
      fn radial(p : Vec) -> Vec {
        let q = frame.inverse().point(p)
        v(q.x, q.y, 0).unit()
      }
      let (d, e) = if near(radial(a.at(0)), radial(x.at(0))) {
        (x, y)
      } else {
        (y, x)
      }
      for t in [0.0, 0.5, 1.0] {
        guard near(radial(a.at(t)), radial(e.at(1 - t))) &&
          near(radial(b.at(t)), radial(d.at(1 - t))) else {
          fail("Unaligned STEP ring seams")
        }
      }
      let seam = Curve::Line(e.at(1), a.at(0))
      walls = [[seam, a, b, seam.reverse(), d, e]]
    }
    // Periodic walls often repeat one seam in opposite directions.
    // Sew two charts along it and the opposite generator. Each cap
    // already has two corresponding semicircles.
    if f.surface is (Cylinder(_, _) | Cone(_, _, _)) &&
      walls is [w] &&
      w.length() == 6 &&
      w.search_by(c => c is Line(_, _)) is Some(k) {
      let a = w[(k + 1) % 6]
      let b = w[(k + 2) % 6]
      let c = w[(k + 3) % 6]
      let d = w[(k + 4) % 6]
      let e = w[(k + 5) % 6]
      if c.same(w[k].reverse()) && [a, b, d, e].all(t => t is Arc(_, _, _, _)) {
        let cross = Curve::Line(a.at(1), e.at(0))
        patches.push({
          ..patch,
          sources: [tag + "/0"],
          loops: [[a, cross, e, w[k]]],
        })
        patches.push({
          ..patch,
          sources: [tag + "/1"],
          loops: [[b, c, d, cross.reverse()]],
        })
        continue
      }
    }
    patches.push(patch)
  }
  let body = stitch(patches)
  guard body.validated_solids().length() == 1 else {
    fail("Expected one solid per imported body")
  }
  { form: Boundary(body), }
}

///|
// A complete singly closed tensor wall has two split rims and a
// doubled seam. Verify all six incoming uses before adding just the
// middle isocurve. Keep the imported rim curves shared with the caps.
fn split_imported_strip(
  net : @nurbs.Surface,
  wire : Array[Curve],
  positive : Bool,
  tag : String,
) -> Array[Patch] raise {
  let swap = periodic_axis(net) == 2
  let s = if swap { net.transpose() } else { net }
  let front = positive != swap
  fn orient(loop_ : Array[Curve]) {
    if front {
      loop_
    } else {
      loop_.rev().map(c => c.reverse())
    }
  }
  let w = orient(wire)
  let (a, b) = s.split(0.5)
  let x = spline_wire(a)
  let y = spline_wire(b)
  let expected = [x[0], y[0], y[1], y[2], x[2], x[3]]
  for k in 0..<6 {
    let uses = Array::makei(6, i => w[(k + i) % 6])
    if ![0, 1, 2, 3, 4, 5].all(i => near(expected[i].at(0), uses[i].at(0))) {
      continue
    }
    for i, e in expected {
      guard equivalent_path(planar_edge(e), planar_edge(uses[i])) else {
        fail("Unexpected periodic STEP boundary")
      }
    }
    fn patch(
      surface : @nurbs.Surface,
      edges : Array[Curve],
      name : String,
    ) -> Patch {
      {
        sources: [tag + name],
        surface: Spline(surface),
        positive: front,
        loops: [orient(edges)],
      }
    }
    return [
      patch(a, [uses[0], x[1], uses[4], uses[5]], "/0"),
      patch(b, [uses[1], uses[2], uses[3], x[1].reverse()], "/1"),
    ]
  }
  fail("Unaligned periodic STEP seams")
}
