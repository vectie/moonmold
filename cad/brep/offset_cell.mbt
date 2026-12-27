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
// Reading out nested unions and intersections requires the *pair*
// of faces at each crease. Use the order of spline faces in stock,
// which is also the order of the offset supports.
priv enum RoofRule {
  Leaf(Int32)
  Join(Bool, RoofRule, RoofRule)
}

///|
priv enum RoofOrder {
  Uniform(Bool)
  Mixed(RoofRule, Map[(Int32, Int32), Bool])
}

///|
// Stitch stores the first incident face in the direction of the edge.
// The normal cross product follows that direction for a common volume,
// and opposes it for a union.
fn Body::roof_order(b : Body) -> RoofOrder raise {
  let ids : Map[Int32, Int32] = Map([])
  for i, f in b.faces {
    if f.surface is Spline(_) {
      ids[i] = ids.length()
    }
  }
  let seams : Map[(Int32, Int32), Bool] = Map([])
  let mut lower = false
  let mut upper = false
  for edge in b.edges {
    if ids.get(edge.faces[0]) is Some(i) && ids.get(edge.faces[1]) is Some(j) {
      let a = b.patch(b.faces[edge.faces[0]])
      let c = b.patch(b.faces[edge.faces[1]])
      let pair = (i.min(j), i.max(j))
      for t in [0.25, 0.5, 0.75] {
        let p = edge.curve.at(t)
        let tangent = edge.curve.derivative(t).unit()
        let turn = a.outward(p).cross(c.outward(p)).dot(tangent)
        guard turn.abs() > EPS else { fail("Expected a transverse roof seam") }
        let next = turn < 0
        if seams.get(pair) is Some(old) && next != old {
          fail("Inconsistent roof seam")
        }
        seams[pair] = next
        if next {
          upper = true
        } else {
          lower = true
        }
      }
    }
  }
  let n = ids.length()
  guard n <= 1 || lower || upper else {
    fail("Expected adjacent freeform roofs")
  }
  if !lower || !upper {
    return Uniform(upper)
  }
  mixed_order(n, seams)
}

///|
// Do not choose a precedence for a pair without a common edge.
fn mixed_order(n : Int32, seams : Map[(Int32, Int32), Bool]) -> RoofOrder raise {
  // Two siblings in a min/max tree have identical relationships to
  // all other branches. Reduce one such pair and repeat.
  guard seams.length() == n * (n - 1) / 2 else {
    fail("Ambiguous mixed roof seams")
  }
  let active = Array::makei(n, i => i)
  let rules = Array::makei(n, i => RoofRule::Leaf(i))
  fn relation(i : Int32, j : Int32) -> Bool {
    seams[(i.min(j), i.max(j))]
  }
  while active.length() > 1 {
    let mut combined = false
    for i, a in active {
      for j in (i + 1)..<active.length() {
        let b = active[j]
        if active.all(k => k == a || k == b || relation(a, k) == relation(b, k)) {
          rules[a] = Join(relation(a, b), rules[a], rules[b])
          ignore(active.remove(j))
          combined = true
          break
        }
      }
      if combined {
        break
      }
    }
    guard combined else { fail("Unresolved mixed roof junction") }
  }
  Mixed(rules[active[0]], seams)
}

///|
// Residual is point height minus support height. A union takes the
// smaller residual. Track how many of the queried faces actually win:
// equality to the final height alone can accept a buried intersection.
fn RoofRule::active(
  self : RoofRule,
  curved : Array[LimitRoof],
  axis : Vec,
  x : Vec,
  first : Int32,
  second : Int32,
) -> (Double, Int32) raise {
  match self {
    Leaf(k) if k == first || k == second => (0, 1)
    Leaf(k) => (transverse(curved[k].net, axis, x).0, 0)
    Join(upper, left, right) => {
      let (a, i) = left.active(curved, axis, x, first, second)
      let (b, j) = right.active(curved, axis, x, first, second)
      let h = if upper { a.min(b) } else { a.max(b) }
      let count = (if (a - h).abs() <= EPS { i } else { 0 }) +
        (if (b - h).abs() <= EPS { j } else { 0 })
      (h, count)
    }
  }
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
  let order = b.roof_order()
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
  let (out, roofs) = trim_offset_limits(planes, curved, axis, order)
  if multiple {
    check_roof_gap(stock, roofs, distance.abs() - tol)
  }
  out
}

///|
// Only the trace domain changes. Positive weights keep the entire
// discarded strip on the outside of a single bounding plane.
// Leave the exact supports and their trim coordinates unchanged.
fn ridge_traces(
  field : SectionField,
  planes : Array[LimitPlane],
) -> Array[Curve] raise {
  field.traces() catch {
    original => {
      let mut net = field.net
      let mut cropped = false
      for _ in 0..<2 {
        for left in [true, false] {
          let mut keep = 0.0
          let mut bound = 1.0
          for _ in 0..<4 {
            let t = (keep + bound) / 2
            let (a, b) = net.split(if left { t } else { 1 - t })
            let strip = if left { a } else { b }
            if planes.any(p => {
                strip.net.all(row => {
                  row.all(q => q.point.sub(p.origin).dot(p.n) > EPS)
                })
              }) {
              keep = t
            } else {
              bound = t
            }
          }
          if keep > 0 {
            net = if left { net.split(keep).1 } else { net.split(1 - keep).0 }
            cropped = true
          }
        }
        net = net.transpose()
      }
      guard cropped else { raise original }
      let bounded = { ..field, net, }
      bounded.traces() catch {
        _ => raise original
      }
    }
  }
}

///|
// Build one arrangement for all moved supports. Keep the first
// opening first in the result for hollow(), including outward shells.
fn trim_offset_limits(
  planes : Array[LimitPlane],
  curved : Array[LimitRoof],
  axis : Vec,
  order : RoofOrder,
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
    let upper = match order {
      Uniform(side) => side
      Mixed(rule, _) => {
        let (h, count) = rule.active(curved, axis, x, skip, also)
        if skip < 0 {
          return h <= EPS
        }
        return count == (if also < 0 { 1 } else { 2 })
      }
    }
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
      let upper = match order {
        Uniform(side) => side
        Mixed(_, seams) => seams[(i, j)]
      }
      // Trace in the curved chart when the other support is flat.
      // A plane continues exactly beyond its trim. Extrapolating a
      // narrower curved chart instead can break the fit outside stock.
      let (chart, other) = if spline_plane(a.net) is Some(_) &&
        spline_plane(b.net) is None {
        (b, a)
      } else {
        (a, b)
      }
      let field = { ..SectionField::new(chart.net, other.patch.surface), axis, }
      for c in ridge_traces(field, planes) {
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
          guard [e.at(0), x, e.at(1)].all(p => other.patch.surface.on(p)) else {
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
