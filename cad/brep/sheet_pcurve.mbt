///|
// Neville interpolation in Bernstein form at equally spaced stations.
// Multiplying each adjacent polynomial by its linear factor raises
// the degree by one.
fn bernstein_controls(samples : Array[Vec]) -> Array[Vec] {
  let n = samples.length() - 1
  let rows = samples.map(p => [p])
  for k in 1..<=n {
    for i in 0..<=(n - k) {
      let a = rows[i]
      let b = rows[i + 1]
      let d = k.to_double()
      fn blend(j : Int32, x : Int32) -> Vec {
        let t = (x - i).to_double() / d
        a[j].scale(1 - t).add(b[j].scale(t))
      }
      rows[i] = Array::makei(k + 1, j => {
        if j == 0 {
          return blend(0, 0)
        }
        if j == k {
          return blend(k - 1, n)
        }
        let t = j.to_double() / d
        blend(j, 0).scale(1 - t).add(blend(j - 1, n).scale(t))
      })
    }
  }
  rows[0]
}

///|
// Each vector contains (u*w,v*w,w).
fn uv_interpolant(samples : Array[Vec]) -> Array[@nurbs.Pole] raise {
  bernstein_controls(samples).map(p => {
    guard p.z > 0 && p.z.is_finite() else { fail("Invalid trim weight") }
    { point: v(p.x / p.z, p.y / p.z, 0), weight: p.z, }
  })
}

///|
// Subdivision evaluates the homogeneous denominator without dividing
// by it or changing the scale of the original control points.
fn path_weight(c : @nurbs.Curve, t : Double) -> Double raise {
  if t == 0 {
    return c.poles[0].weight
  }
  if t == 1 {
    return c.poles[c.poles.length() - 1].weight
  }
  c.split(t).1.poles[0].weight
}

///|
fn trim_coordinates(s : @nurbs.Surface, p : Vec) -> Vec raise {
  let (u, w) = pullback(s, p)
  guard s.at(u, w).point.sub(p).length() <= EPS else {
    fail("Trim misses support")
  }
  fn snap(t : Double, stops : Array[Double]) {
    for k in stops {
      if (t - k).abs() <= 1.0e-11 {
        return k
      }
    }
    t
  }
  let x = snap(u, s.u.breaks())
  let y = snap(w, s.v.breaks())
  if s.at(x, y).point.sub(p).length() <= EPS {
    v(x, y, 0)
  } else {
    v(u, w, 0)
  }
}

///|
// Invert the homogeneous substitution in lift_trim. For a degree-d
// p-curve inside a (p,q) knot cell the space degree is d*(p+q) and
// Wspace = Wsurface(u,v) * Wuv^(p+q). Invert each span separately as
// a knot crossing may have subdivided the original p-curve.
fn invert_trim(s : @nurbs.Surface, path : @nurbs.Curve) -> @nurbs.Curve raise {
  let power = s.u.degree + s.v.degree
  let degree = path.basis.degree / power
  guard degree > 0 && degree * power == path.basis.degree else {
    fail("No integral trim degree")
  }
  let poles : Array[@nurbs.Pole] = []
  let knots = Array::make(degree + 1, 0.0)
  for (_, end, row) in path.spans(0, 1) {
    let span = @nurbs.curve(@nurbs.bezier(path.basis.degree), row)
    let values = Array::makei(degree + 1, i => {
      let t = i.to_double() / degree.to_double()
      let uv = trim_coordinates(s, span.at(t).point)
      let w = path_weight(s.iso(uv.x), uv.y)
      let factor = @math.pow(path_weight(span, t) / w, 1.0 / power.to_double())
      v(uv.x, uv.y, 1).scale(factor)
    })
    let segment = uv_interpolant(values)
    // Inverting an axial or stationary tangent may perturb equal UV
    // coordinates by a few ulps. Recover the repeated end controls
    // before checking the complete lift. A split near a false
    // derivative root would otherwise create a microscopic return.
    if degree >= 3 {
      for k in [0, degree] {
        let step = if k == 0 { 1 } else { -1 }
        let end = segment[k].point
        fn align(j : Int32) {
          let q = segment[j]
          let prev = segment[j - step].point
          let x = if prev.x == end.x && (q.point.x - end.x).abs() < 1.0e-12 {
            end.x
          } else {
            q.point.x
          }
          let y = if prev.y == end.y && (q.point.y - end.y).abs() < 1.0e-12 {
            end.y
          } else {
            q.point.y
          }
          segment[j] = { ..q, point: v(x, y, 0), }
        }
        let index = if k == 0 { 0 } else { row.length() - 1 }
        if near(row[index].point, row[index + step].point) &&
          segment[k + step].point.sub(end).length() < 1.0e-11 {
          segment[k + step] = { ..segment[k + step], point: end, }
        }
        // An osculating pair shares more than its first derivative.
        // Snap each coordinate only through its initial constant run.
        for i in 1..<degree {
          align(k + i * step)
          let p = segment[k + i * step].point
          if p.x != end.x && p.y != end.y {
            break
          }
        }
      }
    }
    if poles.is_empty() {
      poles.push(segment[0])
    }
    let scale = poles[poles.length() - 1].weight / segment[0].weight
    for j in 1..<=degree {
      let p = segment[j]
      poles.push({ ..p, weight: p.weight * scale, })
    }
    knots.append(Array::make(degree, end))
  }
  knots.push(1)
  @nurbs.curve(@nurbs.basis(degree, knots), poles)
}

///|
/// Check an oriented parameter curve against a complete spatial edge.
/// A wrong interior cannot pass by sharing just the two endpoints.
pub fn Curve::matches_pcurve(
  c : Curve,
  s : @nurbs.Surface,
  uv : @nurbs.Curve,
) -> Bool {
  try {
    let domain_tol = 1.0e-11
    fn inside(p : Vec) {
      p.z == 0 &&
      p.x >= -domain_tol &&
      p.x <= 1 + domain_tol &&
      p.y >= -domain_tol &&
      p.y <= 1 + domain_tol
    }
    if !uv.poles.all(p => inside(p.point)) {
      let path = Curve::Rational(uv, 0, 1)
      guard uv.poles.all(p => p.point.z == 0) &&
        [v(1, 0, 0), v(0, 1, 0)].all(axis => {
          path.extrema(axis).all(t => inside(path.at(t)))
        }) else {
        return false
      }
    }
    let space = recovery_spans(c)
    let p = uv.poles[0].point
    let q = uv.poles[uv.poles.length() - 1].point
    // A writer can replace a line by a higher degree spline. Positive
    // weights and ordered poles prove it traverses the same interval.
    fn ordered(axis : (Vec) -> Double) {
      let mut last = axis(p)
      let delta = axis(q) - last
      for pole in uv.poles {
        let x = axis(pole.point)
        guard (x - last) * delta >= 0 else { return false }
        last = x
      }
      delta != 0
    }
    if [p, q].all(x => x.x >= 0 && x.x <= 1 && x.y >= 0 && x.y <= 1) {
      if uv.poles.all(t => t.point.x == p.x) && ordered(t => t.y) {
        return sheet_boundaries_agree(
          space,
          recovery_spans(Rational(s.iso(p.x), p.y, q.y)),
        )
      }
      if uv.poles.all(t => t.point.y == p.y) && ordered(t => t.x) {
        return sheet_boundaries_agree(
          space,
          recovery_spans(Rational(s.transpose().iso(p.y), p.x, q.x)),
        )
      }
    }
    // A STEP writer may round the poles of a grazing cubic. Use the
    // same UV domain test during substitution as above. Never clamp
    // its poles: the complete spatial lift still has to match.
    sheet_boundaries_agree(
      space,
      trim_rows(s, uv, v(0, 0, 0), 0, 0, domain_tol~),
    )
  } catch {
    _ => false
  }
}

///|
/// Recover a rational p-curve in the normalized surface chart. Return
/// a candidate only after lifting and checking its complete image.
pub fn Curve::sheet_pcurve(c : Curve, s : @nurbs.Surface) -> @nurbs.Curve? {
  try {
    let a = trim_coordinates(s, c.at(0))
    let b = trim_coordinates(s, c.at(1))
    let line = @nurbs.curve(@nurbs.bezier(1), [
      { point: a, weight: 1, },
      { point: b, weight: 1, },
    ])
    if c.matches_pcurve(s, line) {
      return Some(line)
    }
    // On a short high-degree interval the error of inverting a
    // clipped span can exceed the gap near a flat junction. Recover
    // the parent chart first, then verify the restricted image.
    if c is Rational(full, u, w) &&
      (u != 0 || w != 1) &&
      full.basis.degree > 8 * (s.u.degree + s.v.degree) &&
      full.poles.length() == full.basis.degree + 1 &&
      (Some(invert_trim(s, full)) catch { _ => None }) is Some(parent) &&
      parent.spans(u, w) is [(_, _, row)] {
      let segment = @nurbs.curve(@nurbs.bezier(row.length() - 1), row)
      if c.matches_pcurve(s, segment) {
        return Some(segment)
      }
    }
    guard recovery_spans(c) is [path] else { return None }
    let uv = invert_trim(s, path)
    if c.matches_pcurve(s, uv) {
      Some(uv)
    } else {
      None
    }
  } catch {
    _ => None
  }
}

///|
/// Return a derived UV representation for exchange. When direct
/// inversion fails, preserve the spatial edge's knot times across
/// adaptive subdivision and verify the joined curve on the support.
pub fn Curve::exchange_pcurve(
  c : Curve,
  s : @nurbs.Surface,
  timed~ : Bool = false,
) -> @nurbs.Curve? {
  if c.sheet_pcurve(s) is Some(path) {
    // Boundary recovery compares loci. STEP also needs the same point
    // at the same parameter. A straight UV locus can have cubic timing.
    if timed && path.basis.degree == 1 && c is Rational(_, _, _) {
      try {
        guard recovery_spans(c) is [space] else { return None }
        fn aligned(uv : @nurbs.Curve) -> Bool raise {
          let image = lift_trim(s, uv)
          let stops = space.basis.breaks() + image.basis.breaks()
          stops.sort()
          let mut start = 0.0
          for end in stops {
            if end == start {
              continue
            }
            guard bounded_difference(
              space.spans(start, end)[0].2,
              image.spans(start, end)[0].2,
            ) else {
              return false
            }
            start = end
          }
          true
        }
        if aligned(path) {
          return Some(path)
        }
        let uv = invert_trim(s, space)
        if aligned(uv) && c.matches_pcurve(s, uv) {
          return Some(uv)
        }
      } catch {
        _ => ()
      }
      return c.fitted_pcurve(s)
    }
    return Some(path)
  }
  c.fitted_pcurve(s)
}

///|
/// Fit at the spatial curve's own parameter even when a differently
/// timed straight line covers the same boundary on the surface.
pub fn Curve::fitted_pcurve(c : Curve, s : @nurbs.Surface) -> @nurbs.Curve? {
  guard c is (Rational(_, _, _) | Line(_, _) | Bezier(_, _, _, _)) else {
    return None
  }
  try {
    let knots = Array::make(4, 0.0)
    let poles = []
    for (end, path) in fitted_pullback(s, c) {
      if poles.is_empty() {
        poles.push(path.poles[0])
      }
      poles.append(path.poles[1:].to_owned())
      knots.append(Array::make(3, end))
    }
    knots.push(1)
    let uv = @nurbs.curve(@nurbs.basis(3, knots), poles)
    if c.matches_pcurve(s, uv) {
      Some(uv)
    } else {
      None
    }
  } catch {
    _ => None
  }
}
