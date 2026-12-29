///|
// For Q = S + d N, a principal direction shrinks by 1 - d k.
// Test both factors before fitting, including when both have changed sign.
fn Frame::parallel(f : Frame, d : Double) -> (Vec, Vec, Vec) raise {
  let (k, h) = f.curvature()
  guard 1.0 - d * h - d.abs() * (h * h - k).max(0).sqrt() > 1.0e-9 else {
    fail("Normal offset reaches a curvature centre")
  }
  let cross = f.du.cross(f.dv)
  let n = f.normal()
  fn derivative(x : Vec) -> Vec {
    x.sub(n.scale(x.dot(n))).scale(d / cross.length())
  }
  (
    f.point.add(n.scale(d)),
    f.du.add(derivative(f.duu.cross(f.dv).add(f.du.cross(f.duv)))),
    f.dv.add(derivative(f.duv.cross(f.dv).add(f.du.cross(f.dvv)))),
  )
}

///|
// Shared position and tangent data give the same boundary cubics on
// adjacent cells. Only the mixed derivative uses finite differences.
fn Surface::parallel_fit(
  s : Surface,
  d : Double,
  us : Array[Double],
  vs : Array[Double],
) -> Surface raise {
  let rows = Array::makei(3 * us.length() - 2, _ => [])
  for i, u in us {
    for j, t in vs {
      let (p, a, b) = s.at(u, t).parallel(d)
      let lo = if j == 0 { t } else { t - (t - vs[j - 1]).min(1.0e-5) }
      let hi = if j + 1 == vs.length() {
        t
      } else {
        t + (vs[j + 1] - t).min(1.0e-5)
      }
      let twist = s.at(u, hi).parallel(d).1
        .sub(s.at(u, lo).parallel(d).1)
        .scale(1 / (hi - lo))
      for k in -1..<=1 {
        let r = i + k
        if r < 0 || r >= us.length() {
          continue
        }
        let x = (us[r] - u) / 3
        for l in -1..<=1 {
          let c = j + l
          if c < 0 || c >= vs.length() {
            continue
          }
          let y = (vs[c] - t) / 3
          let point = p.add(a.scale(x)).add(b.scale(y)).add(twist.scale(x * y))
          rows[3 * i + k].push(Pole::{ point, weight: 1, })
        }
      }
    }
  }
  surface(cubic_basis(us), cubic_basis(vs), rows)
}

///|
fn refine_spans(xs : Array[Double], marks : Array[Bool]) -> Array[Double] {
  let out = [0.0]
  for i in 1..<xs.length() {
    if marks[i] {
      out.push((xs[i - 1] + xs[i]) / 2)
    }
    out.push(xs[i])
  }
  out
}

///|
/// Fit the signed offset along du cross dv. Tolerance is a sampled
/// distance in model units. Reject sampled focal crossings and folds.
///
/// ```mbt check
/// test {
///   let offset : (@nurbs.Surface, Double, Double) -> @nurbs.Surface raise = @nurbs.Surface::normal_offset
///   ignore(offset)
/// }
/// ```
pub fn Surface::normal_offset(
  s : Surface,
  distance : Double,
  tolerance : Double,
) -> Surface raise {
  s.validate()
  guard distance.is_finite() && tolerance.is_finite() && tolerance > 0 else {
    fail("Expected a finite offset and positive fitting tolerance")
  }
  if distance == 0 {
    return s
  }
  let mid = s.at(0.5, 0.5)
  let n = mid.normal()
  if s.net.all(row => {
      row.all(p => p.point.sub(mid.point).dot(n).abs() < tolerance.min(1.0e-10))
    }) {
    for u in s.u.breaks() {
      for t in s.v.breaks() {
        guard s.at(u, t).normal().dot(n) > 0 else {
          fail("Folded planar surface")
        }
      }
    }
    return s.plane_offset(distance)
  }
  if s.offset_grid(distance, tolerance, false) is Some(fit) {
    return fit
  }
  // A rapidly varying profile can exhaust the grid along a straight
  // generator. Retry with directional refinement under the same
  // sample, fold, depth and grid limits.
  if s.offset_grid(distance, tolerance, true) is Some(fit) {
    return fit
  }
  fail("Normal offset fit unresolved. Check continuity and tolerance")
}

///|
fn Surface::offset_grid(
  s : Surface,
  distance : Double,
  tolerance : Double,
  directional : Bool,
) -> Surface? raise {
  let mut us = s.u.breaks()
  let mut vs = s.v.breaks()
  for _ in 0..<12 {
    guard us.length() * vs.length() <= 4096 else { break }
    let fit = s.parallel_fit(distance, us, vs)
    let a = Array::make(us.length(), false)
    let b = Array::make(vs.length(), false)
    let mut done = true
    for i in 1..<us.length() {
      for j in 1..<vs.length() {
        let mut along = false
        let mut across = false
        let mut interior = false
        for x in 0..<=4 {
          for y in 0..<=4 {
            let u = us[i - 1] + (us[i] - us[i - 1]) * x.to_double() / 4
            let t = vs[j - 1] + (vs[j] - vs[j - 1]) * y.to_double() / 4
            let exact = s.at(u, t)
            let target = exact.parallel(distance).0
            let f = fit.at(u, t)
            if f.point.sub(target).length() > tolerance * 0.8 ||
              f.du.cross(f.dv).dot(exact.du.cross(exact.dv)) <= 0 {
              done = false
              let u_in = x > 0 && x < 4
              let v_in = y > 0 && y < 4
              if u_in && v_in {
                interior = true
              } else {
                along = along || u_in
                across = across || v_in
              }
            }
          }
        }
        // A miss on an edge implicates just the varying parameter.
        // If only the interior fails, still refine both directions.
        let both = interior && (!directional || (!along && !across))
        a[i] = a[i] || along || both
        b[j] = b[j] || across || both
      }
    }
    if done {
      return Some(fit)
    }
    us = refine_spans(us, a)
    vs = refine_spans(vs, b)
  }
  None
}

///|
/// Re-express two tensor patches on common bases without resampling.
///
/// ```mbt check
/// test {
///   let pair : (@nurbs.Surface, @nurbs.Surface) -> (
///     @nurbs.Surface,
///     @nurbs.Surface,
///   ) raise = @nurbs.Surface::aligned
///   ignore(pair)
/// }
/// ```
pub fn Surface::aligned(a : Surface, b : Surface) -> (Surface, Surface) raise {
  a.validate()
  b.validate()
  if a.u == b.u && a.v == b.v {
    return (a, b)
  }
  let both = align_rows(align_rows([a, b]))
  (both[0], both[1])
}

///|
/// Fit smooth neighbouring patches on a shared longitudinal grid. A
/// seam can then be represented by a single curve on both walls.
///
/// ```mbt check
/// test {
///   let walls : (Array[@nurbs.Surface], Double, Double) -> Array[@nurbs.Surface] raise = @nurbs.parallel_strips
///   ignore(walls)
/// }
/// ```
pub fn parallel_strips(
  strips : Array[Surface],
  distance : Double,
  tolerance : Double,
) -> Array[Surface] raise {
  guard !strips.is_empty() else { fail("Missing strips") }
  let fits = strips.map(s => s.normal_offset(distance, tolerance))
  let us = []
  for q in fits {
    for t in q.u.breaks() {
      if !us.contains(t) {
        us.push(t)
      }
    }
  }
  us.sort()
  strips.mapi((i, s) => {
    let vs = fits[i].v.breaks()
    let q = s.parallel_fit(distance, us, vs)
    for j in 1..<us.length() {
      for k in 1..<vs.length() {
        for x in [0.0, 0.25, 0.5, 0.75, 1] {
          for y in [0.0, 0.25, 0.5, 0.75, 1] {
            let u = us[j - 1] + (us[j] - us[j - 1]) * x
            let t = vs[k - 1] + (vs[k] - vs[k - 1]) * y
            let f = s.at(u, t)
            let g = q.at(u, t)
            guard f.parallel(distance).0.sub(g.point).length() <= tolerance &&
              f.normal().dot(g.normal()) > 0 else {
              fail("Offset seam fit unresolved")
            }
          }
        }
      }
    }
    q
  })
}
