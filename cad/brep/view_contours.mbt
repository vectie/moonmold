///|
// Intersect all trim curves with a plane through a silhouette. Include
// trim endpoints to handle seams coincident with the silhouette itself.
fn Domain::contour_stops(d : Domain, plane : Surface) -> Array[Vec] raise {
  let points = []
  for loop_ in d.patch.loops {
    for edge in loop_ {
      points.push(edge.at(0))
      for t in edge.pierce(plane) {
        points.push(edge.at(t))
      }
    }
  }
  points
}

///|
fn Domain::clip_contour(
  d : Domain,
  curve : Curve,
  stops : Array[Double],
  out : Array[Curve],
) -> Unit {
  stops.sort()
  for j in 1..<stops.length() {
    let a = stops[j - 1]
    let b = stops[j]
    if b - a <= 1.0e-12 {
      continue
    }
    let mid = curve.at((a + b) / 2)
    if d.contains(mid) || d.border(mid) {
      out.push(curve.trim(a, b))
    }
  }
}

///|
fn Domain::generator(
  d : Domain,
  origin : Vec,
  direction : Vec,
  plane : Vec,
  out : Array[Curve],
) -> Unit raise {
  let steps = []
  let z = direction.unit()
  for p in d.contour_stops(Plane(origin, plane.unit())) {
    let t = p.sub(origin).dot(z)
    if near(origin.add(z.scale(t)), p) {
      steps.push(t)
    }
  }
  steps.sort()
  for i in 1..<steps.length() {
    let a = steps[i - 1]
    let b = steps[i]
    if b - a <= EPS {
      continue
    }
    let mid = origin.add(z.scale((a + b) / 2))
    if d.contains(mid) || d.border(mid) {
      out.push(Line(origin.add(z.scale(a)), origin.add(z.scale(b))))
    }
  }
}

///|
fn Domain::view_circle(
  d : Domain,
  o : Vec,
  normal : Vec,
  radius : Double,
  out : Array[Curve],
) -> Unit raise {
  let x = perpendicular(normal).scale(radius)
  let circle = Curve::Arc(o, x, normal.cross(x), 2 * @math.PI)
  let stops = [0.0, 1.0]
  for p in d.contour_stops(Plane(o, normal)) {
    if circle.parameter(p) is Some(t) {
      stops.push(t)
    }
  }
  d.clip_contour(circle, stops, out)
}

///|
// A uniform derivative-cone sign rules out an interior fold under
// orthographic projection. Zero rays are allowed on patch boundaries.
fn view_sign(net : @nurbs.Surface, eye : Vec) -> Int32 raise {
  let us = chart_directions(net).rays
  let vs = chart_directions(net.transpose()).rays
  let mut sign = 0
  for u in us {
    for w in vs {
      let k = u.cross(w).dot(eye)
      if k.abs() < 1.0e-12 {
        continue
      }
      let next = if k > 0 { 1 } else { -1 }
      if sign != 0 && next != sign {
        return 2
      }
      sign = next
    }
  }
  sign
}

///|
// A wide derivative cone can mix directions from distant parts of
// the control net. Only accept a subdivision if every subchart has the
// same orientation. A genuine sign change never passes this check.
fn uniform_view(net : @nurbs.Surface, eye : Vec, depth : Int32) -> Int32 raise {
  let sign = view_sign(net, eye)
  if sign != 2 || depth == 0 {
    return sign
  }
  let (a, b) = split_hit_box(net)
  let left = uniform_view(a.transpose(), eye, depth - 1)
  if left == 2 || left == 0 {
    return 2
  }
  let right = uniform_view(b.transpose(), eye, depth - 1)
  if right == left {
    -left
  } else {
    2
  }
}

///|
// A complete tensor can have a silhouette along an isoparametric
// curve. Opposite one-sided signs certify the fold along the split.
fn tensor_contours(
  net : @nurbs.Surface,
  eye : Vec,
  out : Array[Curve],
) -> Bool raise {
  for s in [net, net.transpose()] {
    // The interior probe proposes a split. Only the two full
    // derivative hulls can certify the contour, including its ends.
    fn side(t : Double) {
      s.area_sample(t, 0.5).1.dot(eye)
    }
    let initial = side(0)
    if initial * side(1) >= 0 {
      continue
    }
    let mut lo = 0.0
    let mut hi = 1.0
    for _ in 0..<54 {
      let t = (lo + hi) / 2
      if side(t) * initial > 0 {
        lo = t
      } else {
        hi = t
      }
    }
    let mut t = (lo + hi) / 2
    for knot in s.u.knots {
      if (t - knot).abs() < 1.0e-13 {
        t = knot
        break
      }
    }
    if t <= 0 || t >= 1 {
      continue
    }
    let (left, right) = s.split(t)
    let a = uniform_view(left, eye, 4)
    let b = uniform_view(right, eye, 4)
    if (a == 1 && b == -1) || (a == -1 && b == 1) {
      out.push(Rational(s.iso(t), 0, 1))
      return true
    }
  }
  false
}

///|
// A silhouette is tangent in the drawing plane, so intersect it with
// trim wires in space before projecting. Merge intervals at a touch.
fn Domain::clip_fold(
  d : Domain,
  c : Curve,
  sample : (Double) -> Vec,
  fit : (Curve, (Double) -> Vec) -> Unit,
  on_rim : (Curve) -> Bool,
  covered : (Int32, Int32) -> Bool,
) -> Unit raise {
  let path = CurveCuts::new(c)
  for i, wire in d.patch.loops {
    for j, edge in wire {
      // A fold traced inside a knot cell cannot cross the outer
      // parameter rectangle. On a one-to-one support its encounter
      // with a natural rim can only touch or follow it. Retain the
      // rim vertices where the active boundary can turn inward.
      if c is Trace(_) && on_rim(edge) {
        for t in [0.0, 1] {
          if c.parameter(edge.at(t)) is Some(k) {
            path.cuts.push(k)
          }
        }
        continue
      }
      let before = path.shared.length()
      curve_events(path, CurveCuts::new(edge), _ => ())
      if path.shared.length() > before && !covered(i, j) {
        ignore(path.shared.pop())
      }
    }
  }
  fn emit(a : Double, b : Double) {
    if a == 0 && b == 1 {
      fit(c, sample)
      return
    }
    let ts = []
    let part = c.trim_recorded(a, b, Some(ts))
    if part is Trace(_) {
      fit(part, t => sample(trace_station(ts, t)))
    } else {
      fit(part, t => part.at(t))
    }
  }
  path.cuts.sort()
  let mut start = None
  let mut lo = 0.0
  for hi in path.cuts {
    if hi <= lo || (hi < 1 && near(c.at(lo), c.at(hi))) {
      continue
    }
    // Each common interval has two cuts. Its boundary edge already
    // carries the face adjacency and is tested against every occluder.
    let mid = (lo + hi) / 2
    let p = sample(mid)
    if !path.shared.any(range => range.0 <= mid && mid <= range.1) &&
      (d.contains(p) || d.border(p)) {
      if start is None {
        start = Some(lo)
      }
    } else if start is Some(a) {
      emit(a, lo)
      start = None
    }
    lo = hi
  }
  if start is Some(a) {
    emit(a, 1)
  }
}

///|
fn Curve::on_chart_rim(edge : Curve, s : @nurbs.Surface) -> Bool raise {
  let a = trim_coordinates(s, edge.at(0))
  let b = trim_coordinates(s, edge.at(1))
  fn wall(x : Double, y : Double) {
    x == y && (x == 0 || x == 1)
  }
  guard !near(a, b) && (wall(a.x, b.x) || wall(a.y, b.y)) else { return false }
  let line = @nurbs.curve(@nurbs.bezier(1), [
    { point: a, weight: 1, },
    { point: b, weight: 1, },
  ])
  edge.matches_pcurve(s, line)
}

///|
// Return whether this support can occlude in the requested direction.
// An unresolved fold rejects the boundary view before any output.
fn Domain::contours(
  d : Domain,
  eye : Vec,
  out : Array[Curve],
  fit : (Curve, (Double) -> Vec) -> Unit,
  separated~ : ((Curve, FoldFamily) -> Unit)? = None,
  covered~ : (Int32, Int32) -> Bool = (_, _) => true,
) -> Bool raise {
  match d.patch.surface {
    Plane(_, n) => return n.dot(eye).abs() > 1.0e-12
    Sphere(f, r) => d.view_circle(f.origin, eye, r, out)
    Cylinder(f, r) | Cone(f, r, _) => {
      let slope = match d.patch.surface {
        Cone(_, _, k) => k
        _ => 0.0
      }
      let along = eye.dot(f.z)
      let flat = eye.sub(f.z.scale(along))
      if flat.length() <= 1.0e-12 {
        return slope != 0
      }
      let cos = slope * along / flat.length()
      if cos.abs() <= 1 {
        let x = flat.unit()
        let y = f.z.cross(x)
        let sin = (1.0 - cos * cos).max(0).sqrt()
        for sign in [-1.0, 1] {
          let radial = x.scale(cos).add(y.scale(sign * sin))
          d.generator(
            f.origin.add(radial.scale(r)),
            f.z.add(radial.scale(slope)),
            f.z.cross(radial),
            out,
          )
          if sin == 0 {
            break
          }
        }
      }
    }
    Torus(f, r, t) => {
      guard r > t else { fail("Unsupported spindle torus contour") }
      let axial = eye.dot(f.z).abs()
      if axial < 1.0e-12 {
        let radial = f.z.cross(eye).unit()
        for sign in [-1.0, 1] {
          d.view_circle(f.origin.add(radial.scale(sign * r)), eye, t, out)
          d.view_circle(f.origin.add(f.z.scale(sign * t)), f.z, r, out)
        }
      } else if f.z.cross(eye).length() < 1.0e-12 {
        for radius in [r - t, r + t] {
          d.view_circle(f.origin, f.z, radius, out)
        }
      } else {
        d.ring_contours(f, r, t, eye, fit)
      }
    }
    Extrusion(c, z) => {
      guard c is Bezier(_, _, _, _) else {
        fail("Unsupported extrusion contour")
      }
      let side = z.cross(eye)
      if side.length() < 1.0e-12 {
        return false
      }
      for t in c.extrema(side.unit()) {
        if t > 0 && t < 1 {
          d.generator(c.at(t), z, side, out)
        }
      }
    }
    Spline(s) =>
      match view_sign(s, eye) {
        0 => return false
        2 => {
          let whole = complete_tensor(s, d.patch)
          // The support and its boundary stay fixed across all fold
          // fragments. Prove the projection at most once per face.
          let mut one_chart : Bool? = None
          fn on_rim(edge : Curve) {
            if one_chart == Some(false) ||
              !(edge.on_chart_rim(s) catch { _ => false }) {
              return false
            }
            if one_chart is None {
              one_chart = Some(
                injective_projection(s, s.at(0.5, 0.5).normal()) catch {
                  _ => false
                },
              )
            }
            one_chart == Some(true)
          }
          let iso = if whole { out } else { [] }
          if tensor_contours(s, eye, iso) {
            if !whole {
              for c in iso {
                d.clip_fold(c, t => c.at(t), fit, on_rim, covered)
              }
            }
          } else if uniform_view(s, eye, 6) == 2 {
            return spline_folds(
              s,
              eye,
              (c, sample) => {
                if whole {
                  fit(c, sample)
                } else {
                  d.clip_fold(c, sample, fit, on_rim, covered)
                }
              },
              separated=if whole { separated } else { None },
            )
          }
        }
        _ => ()
      }
  }
  true
}
