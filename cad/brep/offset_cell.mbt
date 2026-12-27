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
  let mut curved = None
  for i, p in b.patches() {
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
        if i == open {
          planes.insert(0, plane)
        } else {
          planes.push(plane)
        }
      }
      Spline(source) if curved is None && p.positive => {
        let s = if margin > 0 { source.extended(margin) } else { source }
        let net = s.normal_offset(-distance, distance.abs().min(1) * 0.001)
        check_gap([s], net, distance, distance.abs().min(1) * 0.001)
        for u in net.u.breaks() {
          for t in net.v.breaks() {
            guard net.at(u, t).normal().dot(axis) > EPS else {
              fail("Choose an opening opposite the freeform face")
            }
          }
        }
        curved = Some((net, { ..p, surface: Spline(net), }))
      }
      _ => fail("Expected one transverse freeform support and bounding planes")
    }
  }
  fn inside_planes(x : Vec) -> Bool {
    planes.all(p => x.sub(p.origin).dot(p.n) <= EPS)
  }
  let points = []
  fn event(x : Vec) -> Unit {
    if !points.any(q => near(q, x)) {
      points.push(x)
    }
  }
  let other = []
  if curved is Some((s, patch)) {
    let seams = []
    for i, p in planes {
      for c in SectionField::new(s, p.patch.surface).traces() {
        let ts = []
        for j, q in planes {
          if i != j {
            ts.append(c.pierce(q.patch.surface))
          }
        }
        for edge in c.pieces(ts) {
          let x = edge.at(0.5)
          if !inside_planes(x) {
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
  fn below(x : Vec) -> Bool raise {
    match curved {
      Some((net, _)) => transverse(net, axis, x).0 <= EPS
      None => true
    }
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
        if inside_planes(x) && below(x) {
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
        if below(c.at(0.5)) {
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
  out
}
