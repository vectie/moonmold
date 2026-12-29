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
  guard !faces.is_empty() && faces.length() <= 4096 else {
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
      (
        (wire.length() == 6 && periodic_axis(net) != 0 && !double_period(net)) ||
        (wire.length() == 8 && double_period(net))
      ) {
      patches.append(split_imported_strip(net, wire, f.positive, tag))
      continue
    }
    guard faces.length() > 1 else { fail("Incomplete one-face STEP solid") }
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
// Subdivide a complete wall at half of each closed parameter. Check
// the entire oriented perimeter before reusing the incoming seams and
// rims. Only the shared internal isocurves come from the subdivision.
fn split_imported_strip(
  net : @nurbs.Surface,
  wire : Array[Curve],
  positive : Bool,
  tag : String,
) -> Array[Patch] raise {
  let swap = periodic_axis(net) == 2
  let s = if swap { net.transpose() } else { net }
  let front = positive != swap
  let w = if front { wire } else { wire.rev().map(c => c.reverse()) }
  let tiles = if wire.length() == 8 {
    closed_grid(0, 0.5, 0, 0.5).map(t => t.support(s))
  } else {
    let (a, b) = s.split(0.5)
    [a, b]
  }
  let loops = tiles.map(spline_wire)
  // Bottom, right, top, left. Each entry names a tile and local edge.
  let border = if tiles.length() == 4 {
    [(0, 0), (1, 0), (1, 1), (3, 1), (3, 2), (2, 2), (2, 3), (0, 3)]
  } else {
    [(0, 0), (1, 0), (1, 1), (1, 2), (0, 2), (0, 3)]
  }
  for k in 0..<w.length() {
    let mut match_all = true
    for i, (tile, side) in border {
      let a = loops[tile][side]
      let b = w[(k + i) % w.length()]
      if !near(a.at(0), b.at(0)) ||
        !near(a.at(1), b.at(1)) ||
        !equivalent_path(planar_edge(a), planar_edge(b)) {
        match_all = false
        break
      }
    }
    if match_all {
      for i, (tile, side) in border {
        loops[tile][side] = w[(k + i) % w.length()]
      }
      return tiles.mapi((i, t) => {
        skin(t, loops[i], front, [tag + "/" + i.to_string()])
      })
    }
  }
  fail("Unaligned periodic STEP seams")
}
