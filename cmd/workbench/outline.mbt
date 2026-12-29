///|
// This draft owns no body. Commit only validated directed curves into
// Through, Spine, GuidedSpine or SpatialSweep.
priv enum SectionTarget {
  Create(LoftSeed, String)
  Revise(Int32)
}

///|
priv struct Outline {
  origin : @solid.Vec?
  edges : Array[@nurbs.Curve]
  closed : Bool
  edge : Int32
  pole : Int32
}

///|
priv struct SketchBoard {
  target : SectionTarget
  plane : @solid.Frame
  mut now : Outline
  mut step : Double
  mut centre : @solid.Vec
  undo : Array[Outline]
  redo : Array[Outline]
}

///|
fn SketchBoard::open(
  target : SectionTarget,
  paths : Array[@nurbs.Curve],
  j : Int32,
) -> SketchBoard raise {
  let plane = profile_plane(paths)
  let paths = paths.map(c => c.placed(plane.inverse()))
  let (centre, extent) = match target {
    Create(seed, _) => (@solid.v(0, 0, 0), seed.width.max(seed.depth))
    Revise(_) => {
      let first = paths[0].poles[0].point
      let mut x = first.x
      let mut y = first.y
      let mut r = x
      let mut t = y
      for c in paths {
        for p in c.poles {
          guard (p.point.z - first.z).abs() <= 1.0e-8 else {
            fail("Select a planar section")
          }
          x = x.min(p.point.x)
          r = r.max(p.point.x)
          y = y.min(p.point.y)
          t = t.max(p.point.y)
        }
      }
      (@solid.v((x + r) / 2, (y + t) / 2, first.z), (r - x).max(t - y))
    }
  }
  let mut step = 1.0
  while step * 14 < extent {
    step *= 2
  }
  while step * 7 >= extent && step > 0.001 {
    step /= 2
  }
  {
    target,
    plane,
    now: {
      edges: paths,
      origin: paths.get(0).map(c => c.poles[0].point),
      closed: !paths.is_empty(),
      edge: j,
      pole: 0,
    },
    step,
    centre,
    undo: [],
    redo: [],
  }
}

///|
fn SketchBoard::change(b : SketchBoard, next : Outline) -> Unit {
  b.undo.push(b.now)
  if b.undo.length() > 80 {
    ignore(b.undo.remove(0))
  }
  b.redo.clear()
  b.now = next
}

///|
fn straight(a : @solid.Vec, b : @solid.Vec) -> @nurbs.Curve raise {
  guard a.sub(b).length() > 1.0e-7 else { fail("Coincident section vertices") }
  @nurbs.curve(@nurbs.bezier(1), [
    { point: a, weight: 1, },
    { point: b, weight: 1, },
  ])
}

///|
// Split an arc into positive-weight spans of at most a quarter turn.
// Internal knots are not seams and consume no extra guide.
fn circular_edge(
  a : @solid.Vec,
  b : @solid.Vec,
  angle : Double,
) -> @nurbs.Curve raise {
  guard angle.abs() >= 0.001 && angle.abs() < 360 else {
    fail("Use an arc angle between 0 and 360 degrees in either direction")
  }
  let chord = b.sub(a)
  let theta = angle * @math.PI / 180
  let side = @solid.v(-chord.y, chord.x, 0)
  let mid = a.add(b).scale(0.5)
  let centre = if angle.abs() == 180 {
    mid
  } else {
    mid.add(side.scale(0.5 * @math.cos(theta / 2) / @math.sin(theta / 2)))
  }
  let x = a.sub(centre)
  let y = @solid.v(-x.y, x.x, 0)
  let n = @math.ceil(angle.abs() / 90).to_int()
  let w = @math.cos(theta / (2 * n.to_double()))
  let knots = [0.0, 0, 0]
  let poles : Array[@nurbs.Pole] = [{ point: a, weight: 1, }]
  for i in 1..<=(2 * n) {
    let t = i.to_double() / (2 * n.to_double())
    let weight = if i % 2 == 1 { w } else { 1.0 }
    let point = if i == 2 * n {
      b
    } else if angle.abs() == 180 {
      let normal = side.scale(if angle > 0 { -0.5 } else { 0.5 })
      (if i == 1 { a } else if i == 2 { mid } else { b }).add(normal)
    } else {
      centre
      .add(x.scale(@math.cos(theta * t) / weight))
      .add(y.scale(@math.sin(theta * t) / weight))
    }
    poles.push({ point, weight, })
    if i % 2 == 0 {
      knots.append([t, t])
    }
  }
  knots.push(1)
  @nurbs.curve(@nurbs.basis(2, knots), poles)
}

///|
fn Outline::append(
  s : Outline,
  p : @solid.Vec,
  closing : Bool,
) -> Outline raise {
  guard !s.closed else { fail("The section is closed") }
  guard s.origin is Some(first) else { return { ..s, origin: Some(p), } }
  let last = if s.edges.last() is Some(c) { c.at(1).point } else { first }
  let finish = closing || first.sub(p).length() <= 1.0e-7
  guard !finish || s.edges.length() >= 1 else { fail("Add another vertex") }
  let edge = straight(last, if finish { first } else { p })
  { ..s, edges: s.edges + [edge], closed: finish, edge: 0, pole: 0, }
}

///|
fn Outline::with_edge(
  s : Outline,
  c : @nurbs.Curve,
  pole~ : Int32 = 0,
) -> Outline {
  let edges = s.edges.copy()
  edges[s.edge] = c
  { ..s, edges, pole, }
}

///|
fn Outline::shift_pole(
  s : Outline,
  p : @solid.Vec,
  w : Double,
) -> Outline raise {
  let c = s.edges[s.edge]
  let poles = c.poles.copy()
  poles[s.pole] = { point: p, weight: w, }
  let next = s.with_edge(@nurbs.curve(c.basis, poles), pole=s.pole)
  if s.pole != 0 {
    return next
  }
  let prev = (s.edge + s.edges.length() - 1) % s.edges.length()
  let before = s.edges[prev]
  let ps = before.poles.copy()
  let k = ps.length() - 1
  ps[k] = { ..ps[k], point: p, }
  next.edges[prev] = @nurbs.curve(before.basis, ps)
  { ..next, origin: Some(next.edges[0].poles[0].point), }
}

///|
fn Outline::accepted(s : Outline, creating : Bool) -> Array[@nurbs.Curve] raise {
  guard s.closed else { fail("Close the section first") }
  let area = @brep.profile_area(s.edges)
  if area > 0 {
    return s.edges
  }
  guard creating else { fail("Keep the existing section direction") }
  s.edges
  .rev()
  .map(c => {
    @nurbs.curve(
      @nurbs.basis(c.basis.degree, c.basis.knots.rev().map(t => 1 - t)),
      c.poles.rev(),
    )
  })
}

///|
// The same operation handles pointer and keyboard input. Snap only
// pointer submissions. A numeric position always keeps its precision.
fn SketchBoard::edit(
  b : SketchBoard,
  action : String,
  field : (String) -> String raise,
  value : (String) -> Double raise,
) -> Unit raise {
  let s = b.now
  match action {
    "undo" | "redo" => {
      let (from, to) = if action == "undo" {
        (b.undo, b.redo)
      } else {
        (b.redo, b.undo)
      }
      guard from.pop() is Some(next) else { fail("No sketch edit") }
      to.push(s)
      b.now = next
    }
    "grid" => {
      let step = value("step")
      guard step >= 1.0e-7 else { fail("Use positive grid spacing") }
      let centre = @solid.v(value("cx"), value("cy"), b.centre.z)
      b.centre = centre
      b.step = step
    }
    "closepath" => {
      guard s.origin is Some(p) else { fail("Add another vertex") }
      b.change(s.append(p, true))
    }
    "plot" | "smallplot" | "vertex" => {
      let p = if action != "vertex" {
        let m = if action == "smallplot" { 2.0 } else { 1.0 }
        b.centre.add(
          @solid.v(
            @math.round((value("x") * m - 288) / 24) * b.step,
            @math.round((216 - value("y") * m) / 24) * b.step,
            0,
          ),
        )
      } else {
        @solid.v(value("px"), value("py"), b.centre.z)
      }
      if s.closed {
        let q = s.edges[s.edge].poles[s.pole]
        let weight = if action != "vertex" { q.weight } else { value("weight") }
        guard weight > 0 else { fail("Use a positive weight") }
        b.change(s.shift_pole(p, weight))
      } else {
        b.change(s.append(p, false))
      }
    }
    _ => {
      guard s.closed else { fail("Close the section first") }
      let c = s.edges[s.edge]
      let a = c.poles[0].point
      let z = c.at(1).point
      match action {
        "pickpole" => {
          let edge = @string.parse_int(field("edge"))
          let pole = @string.parse_int(field("pole"))
          guard s.edges.get(edge) is Some(e) &&
            pole >= 0 &&
            pole < e.poles.length() - 1 else {
            fail("Unknown control point")
          }
          b.now = { ..s, edge, pole, }
        }
        "straight" => b.change(s.with_edge(straight(a, z)))
        "arc" => b.change(s.with_edge(circular_edge(a, z, value("angle"))))
        "raise" => b.change(s.with_edge(c.elevate(), pole=1))
        "refine" => b.change(s.with_edge(c.insert(value("knot")), pole=1))
        "divide" => {
          guard b.target is Create(_, _) else {
            fail("Keep the existing seams")
          }
          let (left, right) = c.split(value("knot"))
          let next = s.with_edge(left)
          next.edges.insert(s.edge + 1, right)
          b.change({ ..next, edge: s.edge + 1, })
        }
        "drop" => {
          guard b.target is Create(_, _) && s.edges.length() > 2 else {
            fail("Keep at least two edges")
          }
          let edges = s.edges.copy()
          let j = (s.edge + edges.length() - 1) % edges.length()
          edges[j] = straight(edges[j].poles[0].point, z)
          ignore(edges.remove(s.edge))
          b.change({
            ..s,
            edges,
            origin: Some(edges[0].poles[0].point),
            edge: 0,
            pole: 0,
          })
        }
        _ => fail("Unknown profile edit")
      }
    }
  }
}

///|
// Work on a local plane through the first seam, keeping ordinary XY
// sections in model coordinates. The longest baseline avoids deriving
// a normal from a near-tangent first span.
fn profile_plane(paths : Array[@nurbs.Curve]) -> @solid.Frame raise {
  guard paths.get(0) is Some(c) else { return @solid.identity() }
  let o = c.poles[0].point
  let mut u = @solid.v(0, 0, 0)
  for edge in paths {
    for p in edge.poles {
      let v = p.point.sub(o)
      if u.length() < v.length() {
        u = v
      }
    }
  }
  let mut n = @solid.v(0, 0, 0)
  for edge in paths {
    for p in edge.poles {
      let v = u.cross(p.point.sub(o))
      if n.length() < v.length() {
        n = v
      }
    }
  }
  guard n.length() > 1.0e-14 else { fail("Select a planar section") }
  let z = n.unit()
  let x = if z.x.abs() < 0.999999 { @solid.v(1, 0, 0) } else { u.unit() }
  let y = z.cross(x).unit()
  let plane = @solid.Frame::{ origin: z.scale(o.dot(z)), x: y.cross(z), y, z, }
  let flat = paths.map(e => e.placed(plane.inverse()))
  let area = @brep.profile_area(flat)
  if area < 0 {
    { ..plane, y: y.scale(-1), z: z.scale(-1), }
  } else {
    plane
  }
}

///|
// Keep untouched source points bit-identical. A round trip through
// a tilted frame must not create a microscopic rail displacement.
fn SketchBoard::restore(
  b : SketchBoard,
  original : Array[@nurbs.Curve],
) -> Array[@nurbs.Curve] raise {
  b.now
  .accepted(false)
  .mapi((i, c) => {
    let old = original[i]
    let next = c.placed(b.plane)
    let last = c.poles.length() - 1
    @nurbs.curve(
      c.basis,
      next.poles.mapi((k, p) => {
        let previous = if k == last {
          old.poles.last()
        } else if k == 0 || old.basis == c.basis {
          old.poles.get(k)
        } else {
          None
        }
        if previous is Some(q) && q.point.sub(p.point).length() < 1.0e-12 {
          { ..p, point: q.point, }
        } else {
          p
        }
      }),
    )
  })
}
