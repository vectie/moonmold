///|
// Strictly oriented cones imply an injective three-parameter map.
// The difference between two evaluations is a sum of three secants,
// each in its own cone. No nonzero combination can cancel.
fn independent_cones(a : Directions, b : Directions, c : Directions) -> Bool {
  let sign = if a.mean.cross(b.mean).dot(c.mean) > 0 { 1.0 } else { -1.0 }
  for x in a.rays {
    for y in b.rays {
      let n = x.cross(y)
      for z in c.rays {
        if !(n.dot(z) * sign > 1.0e-10) {
          return false
        }
      }
    }
  }
  true
}

///|
// Solve Du x + Dv y - T z = rhs in local patch coordinates.
fn crossing_step(f : @nurbs.Frame, t : Vec, rhs : Vec) -> Vec? {
  let n = f.du.cross(f.dv)
  let det = n.dot(t)
  if det.abs() <= 1.0e-12 * n.length() * t.length() {
    return None
  }
  Some(
    v(rhs.cross(f.dv).dot(t), f.du.cross(rhs).dot(t), -n.dot(rhs)).scale(
      1 / det,
    ),
  )
}

///|
fn patch_root(
  patch : @nurbs.Surface,
  edge : @nurbs.Curve,
  initial : Vec,
) -> Vec? {
  let mut p = initial
  for _ in 0..<18 {
    let f = patch.at(p.x, p.y)
    let e = edge.at(p.z)
    let gap = e.point.sub(f.point)
    guard crossing_step(f, e.tangent, gap) is Some(d) else { return None }
    if d.length() < 1.0e-13 && gap.length() < 1.0e-11 {
      return Some(p)
    }
    fn step(x : Double) {
      x.clamp(min=0, max=1)
    }
    let q = v(step(p.x + d.x), step(p.y + d.y), step(p.z + d.z))
    if q == p {
      break
    }
    p = q
  }
  None
}

///|
// Intersect a Bezier edge with a Bezier patch, retaining all three
// parameters. A missed Newton step does not imply an empty box.
fn patch_crossings(
  surface : @nurbs.Surface,
  edge : @nurbs.Curve,
  emit : (Vec) -> Unit raise,
  touch? : (Vec, PatchOrder?) -> Unit raise,
  endpoints~ : Array[Vec] = [],
  source_span~ : Double = 0,
) -> Unit raise {
  let hits : Array[Vec] = []
  let flat : Array[PatchOrder] = []
  let mut balanced = None
  let mut speed = 1.0
  // Two generic plane sections on a (p,q) patch meet in at most
  // 2pq isolated points. Substitution of a degree-r edge gives
  // at most 2pqr roots counted with multiplicity.
  let bound = 2 * surface.u.degree * surface.v.degree * edge.basis.degree
  if !endpoints.is_empty() {
    let (path, scale) = balanced_edge(edge)
    balanced = Some(path)
    speed = scale
    for p in endpoints {
      if patch_endpoint(surface, path, p, bound, source_span) is Some(root) {
        flat.push(root)
      }
    }
  }
  fn balanced_station(t : Double) {
    if speed == 1 {
      t
    } else {
      t / (t + speed * (1 - t))
    }
  }
  fn source(p : Vec) {
    if speed == 1 {
      p
    } else {
      v(p.x, p.y, speed * p.z / (1 - p.z + speed * p.z))
    }
  }
  fn record(p : Vec) -> Unit raise {
    if !hits.any(other => other.sub(p).length() < 1.0e-12) {
      hits.push(p)
      emit(p)
    }
  }
  fn visit(
    cell : WallCell,
    c : @nurbs.Curve,
    lo : Double,
    hi : Double,
    depth : Int32,
  ) -> Unit raise {
    let pts = c.poles.map(p => p.point)
    let n = cell.along.mean.cross(cell.across.mean)
    if hulls_apart(cell.points(), pts, [n, n.scale(-1)]) {
      return
    }
    // The broad phase keeps pairs within modelling tolerance. In
    // the narrow phase, separate near misses using a local origin
    // and the tighter tolerance used for contact positions.
    if depth >= 21 && n.length() > EPS {
      let axis = n.unit()
      let origin = pts[0]
      fn range(points : Array[Vec]) {
        let mut min = points[0].sub(origin).dot(axis)
        let mut max = min
        for p in points {
          let h = p.sub(origin).dot(axis)
          min = min.min(h)
          max = max.max(h)
        }
        (min, max)
      }
      let (a, b) = range(cell.points())
      let (c, d) = range(pts)
      if a > d + 1.0e-12 || c > b + 1.0e-12 {
        return
      }
    }
    fn covers(root : PatchOrder) -> Bool raise {
      guard root.isolated(cell, balanced_station(lo), balanced_station(hi)) &&
        touch is Some(accept) else {
        return false
      }
      let p = source(root.p)
      if p.x >= cell.u0 - 1.0e-13 &&
        p.x <= cell.u1 + 1.0e-13 &&
        p.y >= cell.v0 - 1.0e-13 &&
        p.y <= cell.v1 + 1.0e-13 &&
        p.z >= lo - 1.0e-13 &&
        p.z <= hi + 1.0e-13 &&
        !hits.any(other => other.sub(p).length() < 1.0e-12) {
        hits.push(p)
        accept(p, Some(root))
      }
      true
    }
    for root in flat {
      if covers(root) {
        return
      }
    }
    let along = directions(c.poles.map(p => [p]))
    if independent_cones(cell.along, cell.across, along) &&
      patch_root(cell.net, c, v(0.5, 0.5, 0.5)) is Some(q) {
      let p = v(
        cell.u0 + (cell.u1 - cell.u0) * q.x,
        cell.v0 + (cell.v1 - cell.v0) * q.y,
        lo + (hi - lo) * q.z,
      )
      record(p)
      return
    }
    if touch is Some(accept) &&
      stationary_crossing(
        surface,
        edge,
        v((cell.u0 + cell.u1) / 2, (cell.v0 + cell.v1) / 2, (lo + hi) / 2),
      )
      is Some(p) &&
      p.x >= cell.u0 - 1.0e-13 &&
      p.x <= cell.u1 + 1.0e-13 &&
      p.y >= cell.v0 - 1.0e-13 &&
      p.y <= cell.v1 + 1.0e-13 &&
      p.z >= lo - 1.0e-13 &&
      p.z <= hi + 1.0e-13 {
      let f = surface.at(p.x, p.y)
      if isolated_patch_touch(cell.net, c, f.du.cross(f.dv).unit(), f.du.unit()) {
        if !hits.any(other => other.sub(p).length() < 1.0e-12) {
          hits.push(p)
          accept(p, None)
        }
        return
      }
    }
    if touch is Some(_) && (depth == 21 || depth == 30) {
      // A positive fractional linear change of speed preserves
      // multiplicity and side. Balance the two endpoint weights
      // before forming high powers. All public stations and the
      // ordinary crossing paths keep the original edge parameter.
      let path = if balanced is Some(path) {
        path
      } else {
        let (path, scale) = balanced_edge(edge)
        balanced = Some(path)
        speed = scale
        path
      }
      let seed = v(
        (cell.u0 + cell.u1) / 2,
        (cell.v0 + cell.v1) / 2,
        (balanced_station(lo) + balanced_station(hi)) / 2,
      )
      if patch_jet(surface, path, seed) is Some(jet) {
        for order in 3..<=bound {
          if !jet.advance(order) {
            break
          }
          if patch_order(surface, path, jet, order, source_span) is Some(root) &&
            !flat.any(r => r.p.sub(root.p).length() < 1.0e-12) {
            flat.push(root)
            if covers(root) {
              return
            }
          }
        }
      }
    }
    guard depth < 30 else { fail("Unresolved crossing at patch boundary") }
    if along.span > cell.along.span.max(cell.across.span) {
      let (a, b) = c.split(0.5)
      let mid = (lo + hi) / 2
      visit(cell, a, lo, mid, depth + 1)
      visit(cell, b, mid, hi, depth + 1)
    } else {
      let (a, b) = cell.halve()
      visit(a, c, lo, hi, depth + 1)
      visit(b, c, lo, hi, depth + 1)
    }
  }
  visit(wall_cell((0, 0), surface, 0, 1, 0, 1), edge, 0, 1, 0)
}
