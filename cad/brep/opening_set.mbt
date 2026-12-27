///|
fn spline_plane(s : @nurbs.Surface) -> Surface? raise {
  let p = s.at(0.5, 0.5)
  let n = p.normal()
  guard s.net.all(row => {
    row.all(pole => pole.point.sub(p.point).dot(n).abs() < EPS)
  }) else {
    return None
  }
  Some(Plane(p.point, n))
}

///|
// A straight-sided loft may encode flat walls as spline supports.
// Certify the entire control hull before using the plane miter solver.
fn Body::straight_supports(b : Body) -> Body? raise {
  if !b.edges.all(e => e.curve is Line(_, _)) {
    return None
  }
  let faces = b.faces.copy()
  for i, f in b.faces {
    if f.surface is Spline(s) {
      guard spline_plane(s) is Some(plane) else { return None }
      faces[i] = { ..f, surface: plane, }
    } else if !(f.surface is Plane(_, _)) {
      return None
    }
  }
  Some({ ..b, faces, })
}

///|
// Restrict both shells on an opening plane. Two adjacent openings
// have a coincident part of an edge. Split at both endpoints and
// cancel opposite uses before assembling the remaining rims.
fn opening_rims(outside : Patch, inside : Patch) -> Array[Patch] raise {
  let paths = outside.loops[0] + inside.loops[0].map(c => c.reverse())
  let ends = paths.map(c => c.at(0))
  let boundary : Array[Curve] = []
  for c in paths {
    let cuts = []
    for point in ends {
      if c.parameter(point) is Some(t) {
        cuts.push(t)
      }
    }
    for edge in c.pieces(cuts) {
      if boundary.search_by(x => x.same(edge.reverse())) is Some(index) {
        ignore(boundary.remove(index))
      } else {
        boundary.push(edge)
      }
    }
  }
  outside.domain().islands(boundary, outside.positive)
}

///|
fn Body::planar_shell(
  b : Body,
  id : String,
  ends : Array[Int32],
  d : Double,
) -> Part raise {
  guard b.faces.all(f => f.loops is [_]) &&
    ends.all(i => b.faces[i].surface is Plane(_, _)) else {
    fail("Select simple planar openings")
  }
  guard d.is_finite() &&
    d.abs() > EPS &&
    !ends.is_empty() &&
    ends.length() < b.faces.length() else {
    fail("Retain a wall and choose a nonzero thickness")
  }
  for i, k in ends {
    guard ends.search_by(x => x == k) == Some(i) else {
      fail("Duplicate opening")
    }
  }
  let stock = b.patches()
  let mut primary = ends[0]
  for p in stock {
    if p.surface is Spline(net) {
      let n = net.at(0.5, 0.5).normal()
      for i in ends {
        if b.plane_normal(i).dot(n) < b.plane_normal(primary).dot(n) {
          primary = i
        }
      }
    }
  }
  let moved = b.offset_cell(primary, d, openings=ends)
  let result = []
  fn wall(p : Patch, inside : Bool, shifted : Bool) -> Patch {
    let sources = if shifted {
      p.sources.map(k => id + (if inside { "/inner/" } else { "/outer/" }) + k)
    } else {
      p.sources
    }
    if inside {
      {
        ..p,
        sources,
        positive: !p.positive,
        loops: p.loops.map(w => w.rev().map(c => c.reverse())),
      }
    } else {
      { ..p, sources, }
    }
  }
  let consumed = Map([])
  for i, p in stock {
    if !ends.contains(i) {
      result.push(wall(p, d < 0, false))
      continue
    }
    let n = b.plane_normal(i)
    guard moved.search_by(q => {
        q.sources == p.sources &&
        q.surface is Plane(o, m) &&
        p.surface.on(o) &&
        near(n, m)
      })
      is Some(k) &&
      !consumed.contains(k) else {
      fail("Opening collapsed at this thickness")
    }
    consumed[k] = true
    let (out, inside) = if d > 0 { (p, moved[k]) } else { (moved[k], p) }
    let rims = opening_rims(out, inside)
    // Removing five sides of a box leaves a slab. Its opposite
    // opening has no retained rim after all common edges cancel.
    result.append(rims)
  }
  for j, p in moved {
    if !consumed.contains(j) {
      result.push(wall(p, d > 0, true))
    }
  }
  { form: Boundary(stitch(result)), }
}
