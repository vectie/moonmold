///|
// An offset face and its neighbours share each new intersection
// curve. Rebuild the bounded cell before opening it so that trimming,
// winding and changes in face count have a single owner.
priv struct LimitPlane {
  origin : Vec
  n : Vec
  patch : Patch
  edges : Array[Curve]
}

///|
priv struct LimitRoof {
  net : @nurbs.Surface
  patch : Patch
  edges : Array[Curve]
}

///|
// Offset supports can cross in discarded material. Measure the new
// seams and retained interiors against the *trimmed* source faces.
fn check_roof_gap(
  stock : Array[Patch],
  shifted : Array[Patch],
  gap : Double,
) -> Unit raise {
  let sources = stock.filter(p => p.surface is Spline(_)).map(p => p.domain())
  fn check(x : Vec) -> Unit raise {
    for d in sources {
      if d.patch.surface.projection(x) is Some(q) &&
        q.sub(x).length() < gap &&
        d.contains(q) {
        fail("Offset meets another roof. Reduce wall thickness")
      }
      for ring in d.patch.loops {
        for c in ring {
          guard c.nearest_trim(x).sub(x).length() >= gap else {
            fail("Offset meets a roof edge. Reduce wall thickness")
          }
        }
      }
    }
  }
  for face in shifted {
    for ring in face.loops {
      for c in ring {
        for k in 0..<4 {
          check(c.at(k.to_double() / 4))
        }
      }
    }
    if face.surface is Spline(net) {
      let d = face.domain()
      for i in 0..<=6 {
        for j in 0..<=6 {
          let x = net.at(i.to_double() / 6, j.to_double() / 6).point
          if d.contains(x) {
            check(x)
          }
        }
      }
    }
  }
}

///|
// Stitch stores the first incident face in the direction of the edge.
// The normal cross product follows that direction for a common volume,
// and opposes it for a union. Recover the retained side from topology
// so an imported part does not need its construction history.
fn Body::upper_envelope(b : Body) -> Bool raise {
  let mut upper = None
  for edge in b.edges {
    let i = b.faces[edge.faces[0]]
    let j = b.faces[edge.faces[1]]
    if i.surface is Spline(_) && j.surface is Spline(_) {
      let a = b.patch(i)
      let c = b.patch(j)
      for t in [0.25, 0.5, 0.75] {
        let p = edge.curve.at(t)
        let tangent = edge.curve.derivative(t).unit()
        let turn = a.outward(p).cross(c.outward(p)).dot(tangent)
        guard turn.abs() > EPS else { fail("Expected a transverse roof seam") }
        let next = turn < 0
        if upper is Some(old) && next != old {
          fail("Mixed inside and outside roof seams")
        }
        upper = Some(next)
      }
    }
  }
  guard upper is Some(side) else { fail("Expected adjacent freeform roofs") }
  side
}

///|
fn Body::offset_cell(
  b : Body,
  open : Int32,
  distance : Double,
  openings~ : Array[Int32] = [],
) -> Array[Patch] raise {
  let attempt = Ok(b.clip_offsets(open, distance, openings, 0)) catch {
    err => Err(err)
  }
  match attempt {
    Ok(rows) => rows
    Err(original) => {
      guard b.faces.any(f => f.surface is Spline(_)) else { raise original }
      // Try local continuation only when the original chart did not
      // close. Every attempt still checks normals, gaps and sewing.
      for delta in [0.05, 0.15, 0.4] {
        let result = b.clip_offsets(open, distance, openings, delta) catch {
          _ => continue
        }
        return result
      }
      raise original
    }
  }
}

///|
fn Body::clip_offsets(
  b : Body,
  open : Int32,
  distance : Double,
  openings : Array[Int32],
  margin : Double,
) -> Array[Patch] raise {
  guard b.shells.length() == 1 && b.faces[open].loops is [_] else {
    fail("Select one simple opening on a single shell")
  }
  let axis = b.plane_normal(open).scale(-1)
  let planes : Array[LimitPlane] = []
  let curved : Array[LimitRoof] = []
  let multiple = b.faces.filter(f => f.surface is Spline(_)).length() > 1
  let upper = multiple && b.upper_envelope()
  // Both fitted supports contribute to the position of a ridge.
  let tol = distance.abs().min(1) * (if multiple { 0.0001 } else { 0.001 })
  let stock = b.patches()
  for i, p in stock {
    match p.surface {
      Plane(o, _) => {
        let n = b.plane_normal(i)
        guard b.vertices.all(x => x.sub(o).dot(n) <= EPS) else {
          fail("Expected bounding planes")
        }
        let origin = if i == open || openings.contains(i) {
          o
        } else {
          o.sub(n.scale(distance))
        }
        let patch = { ..p, surface: Plane(origin, n), positive: true, }
        let plane = LimitPlane::{ origin, n, patch, edges: [], }
        if planes.any(q => {
            near(q.n, n.scale(-1)) && origin.sub(q.origin).dot(n) <= EPS
          }) {
          fail("Offset collapses the opening. Reduce wall thickness")
        }
        // A Boolean may split a planar curtain at the roof seam.
        // Retain one geometric limit and all of its producers.
        if planes.search_by(q => near(q.n, n) && q.patch.surface.on(origin))
          is Some(k) {
          let existing = planes[k]
          let sources = existing.patch.sources.copy()
          for key in patch.sources {
            if !sources.contains(key) {
              sources.push(key)
            }
          }
          planes[k] = { ..existing, patch: { ..existing.patch, sources, }, }
          continue
        }
        if i == open {
          planes.insert(0, plane)
        } else {
          planes.push(plane)
        }
      }
      Spline(support) => {
        // A STEP face can reverse its support independently of its
        // trim wire. Orient the offset normal in the stock frame.
        let source = if p.positive { support } else { support.transpose() }
        let s = if margin > 0 { source.extended(margin) } else { source }
        let net = s.normal_offset(-distance, tol)
        if !multiple {
          check_gap([s], net, distance, tol)
        }
        guard projectable(net, axis) else {
          fail("Choose an opening opposite the freeform face")
        }
        curved.push({
          net,
          patch: { ..p, surface: Spline(net), positive: true, },
          edges: [],
        })
      }
      _ => fail("Expected transverse freeform supports and bounding planes")
    }
  }
  let (out, roofs) = trim_offset_limits(planes, curved, axis, upper)
  if multiple {
    check_roof_gap(stock, roofs, distance.abs() - tol)
  }
  out
}

///|
// Build one arrangement for all moved supports. Keep the first
// opening first in the result for hollow(), including outward shells.
fn trim_offset_limits(
  planes : Array[LimitPlane],
  curved : Array[LimitRoof],
  axis : Vec,
  upper : Bool,
) -> (Array[Patch], Array[Patch]) raise {
  fn inside_planes(x : Vec) -> Bool {
    planes.all(p => x.sub(p.origin).dot(p.n) <= EPS)
  }
  let points = []
  fn event(x : Vec) -> Unit {
    if !points.any(q => near(q, x)) {
      points.push(x)
    }
  }
  // A wall point must be below the retained envelope. A point
  // on a roof must also belong to the active (highest or lowest)
  // support. Skip only the surfaces that produced this very trace.
  fn retained(x : Vec, skip : Int32, also : Int32) -> Bool raise {
    for k, r in curved {
      if k == skip || k == also {
        continue
      }
      let height = transverse(r.net, axis, x).0
      if upper && skip < 0 {
        if height <= EPS {
          return true
        }
      } else if (upper && height < -EPS) || (!upper && height > EPS) {
        return false
      }
    }
    !upper || skip >= 0
  }
  // Establish the shared ridges first. Their endpoints cut the
  // roof/plane traces on both sides of every three-surface vertex.
  for i, a in curved {
    for j in (i + 1)..<curved.length() {
      let b = curved[j]
      let field = { ..SectionField::new(a.net, b.patch.surface), axis, }
      for c in field.traces() {
        let cuts = []
        for p in planes {
          cuts.append(c.pierce(p.patch.surface))
        }
        for k, r in curved {
          if k != i && k != j {
            cuts.append(c.pierce(r.patch.surface))
          }
        }
        for e in c.pieces(cuts) {
          let x = e.at(0.5)
          if !inside_planes(x) || !retained(x, i, j) {
            continue
          }
          guard [e.at(0), x, e.at(1)].all(p => b.patch.surface.on(p)) else {
            fail("Extend the offset surfaces to their common ridge")
          }
          let tangent = a.patch.outward(x).cross(b.patch.outward(x))
          guard tangent.length() > EPS else { fail("Tangent offset surfaces") }
          let seam = if (tangent.dot(e.derivative(0.5)) > 0) != upper {
            e
          } else {
            e.reverse()
          }
          a.edges.push(seam)
          b.edges.push(seam.reverse())
          event(seam.at(0))
          event(seam.at(1))
        }
      }
    }
  }
  let ridges = points.copy()
  let other = []
  for k, r in curved {
    let patch = r.patch
    let s = r.net
    let seams = r.edges
    for i, p in planes {
      for c in SectionField::new(s, p.patch.surface).traces() {
        let ts = []
        for point in ridges {
          if c.parameter(point) is Some(t) {
            ts.push(t)
          }
        }
        for j, q in planes {
          if i != j {
            ts.append(c.pierce(q.patch.surface))
          }
        }
        for edge in c.pieces(ts) {
          let x = edge.at(0.5)
          if !inside_planes(x) || !retained(x, k, -1) {
            continue
          }
          let tangent = patch.outward(x).cross(p.n)
          guard tangent.length() > EPS else { fail("Tangent offset faces") }
          let seam = if tangent.dot(edge.derivative(0.5)) > 0 {
            edge
          } else {
            edge.reverse()
          }
          event(seam.at(0))
          event(seam.at(1))
          seams.push(seam)
          p.edges.push(seam.reverse())
        }
      }
    }
    guard !seams.is_empty() else {
      fail("Offset surface misses the retained walls")
    }
    other.append(patch.domain().islands(seams, true))
  }
  for i, p in planes {
    for j in (i + 1)..<planes.length() {
      let q = planes[j]
      let pq = p.n.cross(q.n)
      for k in (j + 1)..<planes.length() {
        let r = planes[k]
        let det = pq.dot(r.n)
        if det.abs() <= 1.0e-10 {
          continue
        }
        let x = q.n
          .cross(r.n)
          .scale(p.n.dot(p.origin))
          .add(r.n.cross(p.n).scale(q.n.dot(q.origin)))
          .add(pq.scale(r.n.dot(r.origin)))
          .scale(1 / det)
        if inside_planes(x) && retained(x, -1, -1) {
          event(x)
        }
      }
    }
  }
  for i, p in planes {
    for j in (i + 1)..<planes.length() {
      let q = planes[j]
      let d = p.n.cross(q.n)
      if d.length() <= 1.0e-10 {
        continue
      }
      let xs = points.filter(x => p.patch.surface.on(x) && q.patch.surface.on(x))
      xs.sort_by((a, b) => a.dot(d).compare(b.dot(d)))
      for k in 1..<xs.length() {
        let c = Curve::Line(xs[k - 1], xs[k])
        if retained(c.at(0.5), -1, -1) {
          p.edges.push(c)
          q.edges.push(c.reverse())
        }
      }
    }
  }
  let out = []
  for i, p in planes {
    let faces = p.patch.domain().islands(p.edges, true)
    if i == 0 && !(faces is [_]) {
      fail("Offset collapses the opening")
    }
    out.append(faces)
  }
  out.append(other)
  ignore(stitch(out))
  (out, other)
}
