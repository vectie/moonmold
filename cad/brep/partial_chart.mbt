///|
// An extension is an equation on the tracing grid, never an enlargement
// of the second sheet. Keep the two supports intact for both pullbacks.
priv struct PartialSection {
  cuts : Array[Curve]
  contacts : Array[Curve]
  touches : Array[SheetTouch]
}

///|
priv struct ProjectedRim {
  image : Frame
  wire : Array[Side]
  target : @nurbs.Surface
}

///|
fn projected_rim(s : @nurbs.Surface, axis : Vec) -> ProjectedRim {
  let x = perpendicular(axis)
  let y = axis.cross(x)
  let o = s.net[0][0].point
  let image : Frame = {
    origin: v(-o.dot(x), -o.dot(y), 0),
    x: v(x.x, y.x, 0),
    y: v(x.y, y.y, 0),
    z: v(x.z, y.z, 0),
  }
  // Preserve rational arcs under an oblique projection.
  let t = s.transpose()
  let paths = [t.iso(0), s.iso(1), t.iso(1), s.iso(0)]
  let wire = paths.mapi((i, c) => {
    curve: if i < 2 {
      Rational(c.placed(image), 0, 1)
    } else {
      Rational(c.placed(image), 1, 0)
    },
    sources: [],
  })
  { image, wire, target: s, }
}

///|
// The projected trace is injective on each branch. Isolate all rim
// events before a membership test. Near a shallow crossing, refine
// both stations together so the lifted endpoints meet in space.
fn ProjectedRim::clip(rim : ProjectedRim, edge : Curve) -> Array[Curve] raise {
  let path = edge.placed(rim.image)
  let stops = []
  for side in rim.wire {
    let c = side.curve
    let points = []
    crossings(path, c, p => points.push(p))
    for p in points {
      guard path.parameter(p) is Some(start) && c.parameter(p) is Some(end) else {
        fail("Unresolved projected trim station")
      }
      let mut t = start
      let mut u = end
      for _ in 0..<8 {
        let a = path.derivative(t)
        let b = c.derivative(u)
        let det = a.cross(b).z
        let d = c.at(u).sub(path.at(t))
        if d.length() < 1.0e-13 ||
          det.abs() <= 1.0e-12 * a.length() * b.length() {
          break
        }
        let x = t + d.cross(b).z / det
        let y = u + d.cross(a).z / det
        if x < 0 ||
          x > 1 ||
          y < 0 ||
          y > 1 ||
          path.at(x).sub(c.at(y)).length() >= d.length() {
          break
        }
        t = x
        u = y
      }
      guard near(path.at(t), c.at(u)) &&
        Surface::Spline(rim.target).on(edge.at(t)) else {
        fail("Projected trim misses the original surface")
      }
      stops.push(t)
    }
  }
  let parts = []
  for c in edge.pieces(stops) {
    let p = rim.image.point(c.at(0.5))
    if rim.wire.any(e => e.curve.parameter(p) is Some(_)) {
      fail("Section follows a natural rim")
    }
    if inside(rim.wire, p) {
      guard [0.0, 0.5, 1].all(t => Surface::Spline(rim.target).on(c.at(t))) else {
        fail("Unbounded projected section")
      }
      parts.push(c)
    }
  }
  parts
}

///|
// Direction estimates select a coordinate system only. In particular
// a quadratic row on a rotated sheet can supply a height direction.
// Require injectivity and the homogeneous identity on every cell.
fn transfer_axes(a : @nurbs.Surface, b : @nurbs.Surface) -> Array[Vec] {
  let axes : Array[Vec] = []
  fn add(d : Vec) {
    if d.length() > 1.0e-12 {
      let n = d.unit()
      if !axes.any(t => t.cross(n).length() < 1.0e-12) {
        axes.push(n)
      }
    }
  }
  add(v(0, 0, 1))
  for s in [a, b] {
    for net in [s, s.transpose()] {
      if net.net[0] is [p, q, r] {
        add(p.point.sub(q.point).add(r.point.sub(q.point)))
      }
    }
    let row = s.net[0]
    let next = s.net[1]
    add(next[1].point.sub(next[0].point).sub(row[1].point.sub(row[0].point)))
    add(s.area_sample(0.5, 0.5).1)
  }
  add(v(1, 0, 0))
  add(v(0, 1, 0))
  axes
}

///|
// Avoid extrapolation over remote knot spans. Only discard whole
// strips when their positive-weight hull cannot meet the target.
fn reachable_strips(
  source : @nurbs.Surface,
  target : @nurbs.Surface,
  axis : Vec,
) -> @nurbs.Surface? raise {
  let right = section_tile(target)
  let x = perpendicular(axis)
  let y = axis.cross(x)
  let axes = [x, x.scale(-1), y, y.scale(-1)]
  fn window(s : @nurbs.Surface) -> @nurbs.Surface? raise {
    let stops = s.u.breaks()
    if stops.length() == 2 {
      return Some(s)
    }
    let mut a = 1.0
    let mut b = 0.0
    for i in 1..<stops.length() {
      let part = section_tile(s.trim(stops[i - 1], stops[i], 0, 1))
      if !hulls_apart(part.points, right.points, axes) {
        a = a.min(stops[i - 1])
        b = b.max(stops[i])
      }
    }
    if b <= a {
      None
    } else if a == 0 && b == 1 {
      Some(s)
    } else {
      Some(s.trim(a, b, 0, 1))
    }
  }
  guard window(source) is Some(first) &&
    window(first.transpose()) is Some(second) else {
    return None
  }
  Some(second.transpose())
}

///|
fn partial_section(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
) -> PartialSection? raise {
  guard periodic_axis(a) == 0 && periodic_axis(b) == 0 else { return None }
  for axis in transfer_axes(a, b) {
    for reverse in [false, true] {
      let (source, target) = if reverse { (b, a) } else { (a, b) }
      // Only the target must be single valued. Solve on the source
      // in its own parameters so opposite sides of a fold stay distinct.
      guard injective_projection(target, axis) &&
        verified_height(target, axis) is Some(g) else {
        continue
      }
      if (g.partial_section(source, target, reverse) catch { _ => None })
        is Some(result) {
        return Some(result)
      }
    }
  }
  None
}

///|
fn HeightGraph::partial_section(
  g : HeightGraph,
  source : @nurbs.Surface,
  target : @nurbs.Surface,
  reverse : Bool,
) -> PartialSection? raise {
  let axis = g.axis
  guard reachable_strips(source, target, axis) is Some(source) else {
    return Some({ cuts: [], contacts: [], touches: [], })
  }
  let common = g
    .transfer(source)
    .map(pair => SectionField::{
      axis,
      net: pair.0,
      other: Spline(pair.1),
      common: true,
    })
  let lines = if common is Some(field) {
    field.singular_branches()
  } else if g.gap(source, false) is Some(gap) {
    singular_branches(source, gap)
  } else {
    None
  }
  let rim = projected_rim(target, axis)
  let cuts = []
  let contacts = []
  let touches = []
  if lines is Some(paths) {
    // The sign of the pulled-back gap is source minus target.
    let flip = (target.at(0.5, 0.5).normal().dot(axis) > 0) != reverse
    for path in paths {
      for c in rim.clip(path.edge) {
        if path.crossing {
          cuts.push(if flip { c.reverse() } else { c })
        } else {
          contacts.push(c)
        }
      }
    }
  } else if common is Some(field) {
    let points = []
    for edge in field.traces(touches=points) {
      for c in rim.clip(section_path(edge)) {
        let p = c.at(0.5)
        let (u, t) = pullback(source, p)
        let (r, s) = pullback(target, p)
        let d = source.at(u, t).normal().cross(target.at(r, s).normal())
        guard d.length() > 1.0e-9 else { fail("Unclassified partial contact") }
        cuts.push(
          if (d.dot(c.derivative(0.5)) > 0) != reverse {
            c
          } else {
            c.reverse()
          },
        )
      }
    }
    for t in points {
      if Surface::Spline(target).on(t.point) {
        touches.push(
          if reverse {
            { ..t, normal: t.normal.scale(-1), }
          } else {
            t
          },
        )
      }
    }
  } else {
    return None
  }
  // The active-trim pass uses the inverse map to test membership.
  // A failed inversion on a fold must not silently discard a branch.
  for edge in cuts + contacts {
    guard Surface::Spline(source).on(edge.at(0.5)) else {
      fail("Cannot recover the tracing surface at the cut")
    }
  }
  Some({ cuts, contacts, touches, })
}
