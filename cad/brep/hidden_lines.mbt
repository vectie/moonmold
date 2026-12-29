///|
/// An interval of an engineering edge or a view-dependent face contour.
/// Parameters address the unprojected curve, before paper scaling.
pub struct VisibilitySpan {
  body : Int32
  edge : Int32?
  face : Int32?
  curve : Curve
  start : Double
  end : Double
  hidden : Bool
}

///|
priv enum FoldFamily {
  SingleTurn
  TwoTurns
}

///|
priv struct ViewPath {
  family : FoldFamily?
  body : Int32
  edge : Int32?
  face : Int32?
  curve : Curve
  sample : (Double) -> Vec
  spans : Array[ImageSpan]
  independent : Array[ImageSpan]
  cuts : Array[Double]
}

///|
priv struct ViewSupport {
  owner : Int32
  face : Int32
  domain : Domain
  far : Double
  single : Bool
  spline : (ViewCell, Bool)?
}

///|
// A tangent ray separates quadratically from the source. Just beyond
// a trim it can still be within the edge tolerance of the adjacent
// wall. Resolve the material side there using the two actual supports.
// The cross product of the wall normal with its directed edge points
// into the retained wall. Compare its sign with the signed gap at q.
fn ViewSupport::accepts(
  s : ViewSupport,
  path : ViewPath,
  q : Vec,
  body : Body,
) -> Bool {
  if s.owner == path.body &&
    path.face is Some(i) &&
    i != s.face &&
    body.faces[i].surface is Spline(net) {
    for j, wire in body.faces[s.face].loops {
      for k, trim in wire {
        if !body.edges[trim.edge].faces.contains(i) {
          continue
        }
        let edge = s.domain.patch.loops[j][k]
        if edge.parameter(q) is Some(t) {
          let (u, w) = pullback(net, q)
          let (p, area) = net.area_sample(u, w)
          let tangent = edge.derivative(t)
          if near(q, p) && area.length() > 1.0e-14 && tangent.length() > 1.0e-14 {
            let n = area.unit()
            let side = s.domain.patch.outward(q).cross(tangent.unit()).dot(n)
            let gap = q.sub(p).dot(n)
            if side.abs() > EPS {
              // At roundoff the border band alone cannot prove
              // occlusion. Require a point in the wall's trim.
              if gap.abs() <= 1.0e-13 {
                return s.domain.contains(q)
              }
              return gap * side > 0
            }
          }
        }
      }
    }
  }
  s.domain.contains(q) || s.domain.border(q)
}

///|
fn ViewSupport::blocks(
  s : ViewSupport,
  path : ViewPath,
  p : Vec,
  eye : Vec,
  bodies : Array[Body],
) -> Bool raise {
  let depth = s.far - p.dot(eye)
  if depth <= EPS {
    return false
  }
  let support = s.domain.patch.surface
  if support is Torus(f, major, _) &&
    path.face is Some(i) &&
    same_view_surface(support, bodies[path.body].faces[i].surface) {
    return s.domain.ring_blocks(f, major, p, eye)
  }
  if s.owner == path.body {
    // Only the generating face is clear. Other faces, trims and
    // other bodies still take part in the depth test.
    if path.family is Some(SingleTurn) && path.face == Some(s.face) {
      return false
    }
    if path.face == Some(s.face) &&
      !(support is Torus(_, _, _) || support is Spline(_)) {
      return false
    }
    if s.single &&
      path.edge is Some(i) &&
      bodies[s.owner].edges[i].faces.contains(s.face) {
      return false
    }
  }
  let ray = Curve::Line(p, p.add(eye.scale(depth + 1.0)))
  let ts = if s.spline is Some((root, complete)) {
    if root.misses(p) {
      return false
    }
    guard ray.rim_hits(root.net) is Some(contacts) else {
      let own = s.owner == path.body &&
        (
          path.face == Some(s.face) ||
          (
            path.edge is Some(e) &&
            bodies[s.owner].edges[e].faces.contains(s.face)
          )
        )
      return s.domain.spline_blocks(root, p, own, q => {
        complete || s.accepts(path, q, bodies[path.body])
      })
    }
    contacts
  } else {
    ray.pierce(support)
  }
  for t in ts {
    if t * (depth + 1.0) <= EPS {
      continue
    }
    if s.accepts(path, ray.at(t), bodies[path.body]) {
      return true
    }
  }
  false
}

///|
// A chart seam is still a trim event for other curves, but is not a
// crease. If it falls on the apparent contour that contour owns the ink.
fn Body::view_seam(body : Body, index : Int32) -> Bool {
  guard body.edges[index].faces is [i, j] else { return false }
  same_view_surface(body.faces[i].surface, body.faces[j].surface)
}

///|
fn same_view_surface(a : Surface, b : Surface) -> Bool {
  match (a, b) {
    (Plane(p, n), Plane(q, m)) =>
      n.cross(m).length() < 1.0e-12 && p.sub(q).dot(n).abs() < EPS
    (Cylinder(f, r), Cylinder(g, t)) =>
      f.z.cross(g.z).length() < 1.0e-12 &&
      f.origin.sub(g.origin).cross(f.z).length() < EPS &&
      (r - t).abs() < EPS
    (Sphere(f, r), Sphere(g, t)) =>
      near(f.origin, g.origin) && (r - t).abs() < EPS
    (Cone(f, r, k), Cone(g, t, l)) =>
      f.z.cross(g.z).length() < 1.0e-12 &&
      f.origin.sub(g.origin).cross(f.z).length() < EPS &&
      (k - l * f.z.dot(g.z)).abs() < 1.0e-12 &&
      (r - t - f.origin.sub(g.origin).dot(g.z) * l).abs() < EPS
    (Torus(f, r, t), Torus(g, s, u)) =>
      near(f.origin, g.origin) &&
      f.z.cross(g.z).length() < 1.0e-12 &&
      (r - s).abs() < EPS &&
      (t - u).abs() < EPS
    _ => same_support(a, b)
  }
}

///|
// Different fitted trims of a common cut can differ slightly even
// after aligning their knots. Bound the entire 3D displacement on
// each pair of rational spans, using the image straightness budget.
// A reversal or a change in knot spacing preserves the locus.
fn Curve::shared_path(c : Curve, other : Curve) -> Bool {
  guard c is Rational(a, x, y) && other is Rational(b, r, s) else {
    return false
  }
  for (u, w) in [(r, s), (s, r)] {
    if !near(c.at(0), b.at(u).point) || !near(c.at(1), b.at(w).point) {
      continue
    }
    let first = a.spans(x, y)
    let second = b.spans(u, w)
    if first.is_empty() || first.length() != second.length() {
      continue
    }
    let mut same = true
    for i, span in first {
      if !control_differences(span.2, second[i].2).all(d => {
          d.length() <= EPS / 16
        }) {
        same = false
        break
      }
    }
    if same {
      return true
    }
  }
  false
}

///|
// A depth swap needs an isolated crossing. A shared trim already
// lies on this face. Other faces and all occlusion rays still apply.
fn Curve::follows_trim(c : Curve, face : Patch) -> Bool {
  face.surface is Spline(_) &&
  face.loops.any(wire => wire.any(edge => c.shared_path(edge)))
}

///|
// A second body may share the entire supporting surface, including
// a fold under this ray, yet retain only a distant trim. Intersect the
// forward ray with the retained body's three padded coordinate slabs.
fn Limits::meets_ray(box : Limits, p : Vec, eye : Vec) -> Bool {
  let mut start = 0.0
  let mut end = @double.infinity
  fn clip(low : Double, high : Double, x : Double, step : Double) {
    let lo = low - x - EPS
    let hi = high - x + EPS
    if step == 0 {
      return lo <= 0 && hi >= 0
    }
    let a = lo / step
    let b = hi / step
    start = start.max(a.min(b))
    end = end.min(a.max(b))
    start <= end
  }
  clip(box.low.x, box.high.x, p.x, eye.x) &&
  clip(box.low.y, box.high.y, p.y, eye.y) &&
  clip(box.low.z, box.high.z, p.z, eye.z)
}

///|
/// Find visible and occluded intervals directly on the trimmed bodies.
/// The eye vector points towards the viewer. A direction whose silhouettes
/// or trim events cannot be resolved raises an error for the whole view.
pub fn visibility(
  bodies : Array[Body],
  toward : Vec,
) -> Array[VisibilitySpan] raise {
  guard toward.length().is_finite() && toward.length() > 1.0e-12 else {
    fail("Invalid view direction")
  }
  let eye = toward.unit()
  let x = perpendicular(eye)
  let y = eye.cross(x)
  let image : Frame = {
    origin: v(0, 0, 0),
    x: v(x.x, y.x, 0),
    y: v(x.y, y.y, 0),
    z: v(x.z, y.z, 0),
  }
  let paths : Array[ViewPath] = []
  let surfaces : Array[ViewSupport] = []
  let bounds : Array[Limits] = []
  for owner, body in bodies {
    let (lo, hi) = body.bounds()
    bounds.push({ low: lo, high: hi, })
    let far = lo.add(hi).dot(eye) * 0.5 + hi.sub(lo).length() * 0.5
    fn add(
      c : Curve,
      edge : Int32?,
      face : Int32?,
      sample : (Double) -> Vec,
      family : FoldFamily?,
    ) {
      // A fitted trim belongs to its own shell within modelling
      // tolerance. Two independently projected components share no
      // trim contract. Keep the precise knot addresses for that pair.
      let projected = c.placed(image)
      let trim = edge is Some(_) &&
        c is Rational(net, _, _) &&
        net.basis.degree > 3
      let spans = image_spans(projected, profile=!trim)
      if spans.is_empty() {
        return
      }
      let cuts = [0.0, 1.0]
      for k in 1..<spans.length() {
        if family is None && !spans[k - 1].continues(spans[k]) {
          cuts.push(spans[k - 1].end)
          cuts.push(spans[k].start)
        }
      }
      let independent = if trim && bodies.length() > 1 {
        image_spans(projected)
      } else {
        spans
      }
      paths.push({
        family,
        body: owner,
        curve: c,
        edge,
        face,
        sample,
        spans,
        independent,
        cuts,
      })
    }
    for i, e in body.edges {
      add(e.curve, Some(i), None, t => e.curve.at(t), None)
    }
    for i, f in body.faces {
      let d = body.patch(f).domain(cache_trims=true)
      let contours = []
      if d.contours(
          eye,
          contours,
          (c, sample) => add(c, None, Some(i), sample, None),
          separated=Some((c, family) => {
            add(c, None, Some(i), t => c.at(t), Some(family))
          }),
        ) {
        let single = f.surface is Plane(_, _) ||
          (
            f.surface is Spline(net) &&
            contours.is_empty() &&
            view_sign(net, eye) != 2
          )
        let spline = if f.surface is Spline(net) {
          Some((ViewCell::new(net, eye), complete_tensor(net, d.patch)))
        } else {
          None
        }
        surfaces.push({ owner, face: i, domain: d, far, single, spline, })
      }
      for c in contours {
        if !paths.any(p => {
            p.body == owner &&
            p.face is Some(_) &&
            (p.curve.same(c) || p.curve.same(c.reverse()))
          }) {
          add(c, None, Some(i), t => c.at(t), None)
        }
      }
    }
  }
  // All changes in visibility are projected trim or silhouette
  // crossings, or a change of depth order at a surface intersection.
  for i, a in paths {
    for j in 0..<=i {
      let b = paths[j]
      if a.family is Some(_) &&
        b.family is Some(_) &&
        a.body == b.body &&
        a.face == b.face {
        continue
      }
      // On a ring the only distinct silhouettes sharing a ray are
      // double tangencies. Their parameters and cusps are already
      // explicit stops. Intersecting the two fitted sides at a cusp
      // would try to isolate coincident curves to roundoff.
      if a.curve is Trace(_) &&
        b.curve is Trace(_) &&
        a.face is Some(f) &&
        b.face is Some(g) &&
        bodies[a.body].faces[f].surface is Torus(_, _, _) &&
        same_view_surface(
          bodies[a.body].faces[f].surface,
          bodies[b.body].faces[g].surface,
        ) {
        continue
      }
      let same_body = a.body == b.body
      // Both paths already receive their own self-intersections.
      // Two copies of one trim cannot create an isolated crossing.
      if !same_body &&
        a.edge is Some(_) &&
        b.edge is Some(_) &&
        a.curve.shared_path(b.curve) {
        continue
      }
      let left = if same_body { a.spans } else { a.independent }
      let right = if same_body { b.spans } else { b.independent }
      for k, u in left {
        for m, w in right {
          if j == i && m >= k {
            continue
          }
          if j == i && m + 1 == k && w.continues(u) {
            continue
          }
          u.split_pair(w, a.cuts, b.cuts)
        }
      }
    }
    for s in surfaces {
      // A depth swap requires a spatial intersection. Disjoint trims
      // can share an entire underlying surface. Keep their projected
      // crossings above and the ray tests below for occlusion.
      if s.owner != a.body &&
        bounds[a.body].overlaps(bounds[s.owner]) &&
        !(a.edge is Some(_) && a.curve.follows_trim(s.domain.patch)) {
        a.cuts.append(a.curve.view_hits(s.domain.patch.surface))
      }
    }
  }
  let result : Array[VisibilitySpan] = []
  for path in paths {
    if path.edge is Some(i) && bodies[path.body].view_seam(i) {
      continue
    }
    path.cuts.sort()
    let mut start = 0.0
    let mut last = 0.0
    let mut state : Bool? = None
    fn emit(end : Double, hidden : Bool) {
      result.push({
        body: path.body,
        edge: path.edge,
        face: path.face,
        curve: path.curve,
        start,
        end,
        hidden,
      })
    }
    for t in path.cuts {
      if t - last <= 1.0e-12 ||
        (t < 1 && near(path.curve.at(last), path.curve.at(t))) {
        continue
      }
      let p = (path.sample)((last + t) / 2)
      let mut hidden = false
      for s in surfaces {
        if s.owner != path.body && !bounds[s.owner].meets_ray(p, eye) {
          continue
        }
        if s.blocks(path, p, eye, bodies) {
          hidden = true
          break
        }
      }
      if state is Some(previous) && previous != hidden {
        emit(last, previous)
        start = last
      }
      state = Some(hidden)
      last = t
    }
    if state is Some(hidden) {
      emit(1.0, hidden)
    }
  }
  result
}
