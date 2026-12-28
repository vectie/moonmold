///|
// Pull back a tangent using the reciprocal basis of the surface.
fn chart_delta(f : @nurbs.Frame, d : Vec) -> Vec {
  let n = f.du.cross(f.dv)
  v(d.cross(f.dv).dot(n), f.du.cross(d).dot(n), 0).scale(1 / n.dot(n))
}

///|
// Fast path for a point already known to lie on a regular chart.
// Preserve the multi-start projection for remote points and failed steps.
fn pullback(s : @nurbs.Surface, p : Vec) -> (Double, Double) {
  let mut u = 0.5
  let mut t = 0.5
  for _ in 0..<12 {
    let f = s.at(u, t)
    if f.du.cross(f.dv).length() < 1.0e-14 {
      break
    }
    let r = p.sub(f.point)
    let d = chart_delta(f, r)
    if d.length() < 1.0e-13 {
      if r.length() <= EPS {
        return (u, t)
      }
      break
    }
    u = (u + d.x).max(0).min(1)
    t = (t + d.y).max(0).min(1)
  }
  s.project(p)
}

///|
fn complete_tensor(s : @nurbs.Surface, patch : Patch) -> Bool {
  try {
    check_spline_wire(s, patch)
    true
  } catch {
    _ => false
  }
}

///|
// A straight edge in space can change speed abruptly in the UV chart.
// Locate a bracketed crossing in the original edge parameter. The
// station only guides subdivision. Each resulting interval still has
// to pass the same quadrature or full curve bound.
fn chart_cut(
  s : @nurbs.Surface,
  point : (Double) -> Vec,
  us : Array[Double],
  vs : Array[Double],
) -> Double {
  if us.length() == 2 && vs.length() == 2 {
    return 0.5
  }
  fn uv(t : Double) {
    let (x, y) = pullback(s, point(t))
    v(x, y, 0)
  }
  let a = uv(0)
  let b = uv(1)
  let mut best = 0.5
  let mut split = None
  for (axis, knots) in [(v(1, 0, 0), us), (v(0, 1, 0), vs)] {
    let x = a.dot(axis)
    let y = b.dot(axis)
    for i in 1..<(knots.length() - 1) {
      let k = knots[i]
      if (x - k) * (y - k) < 0 &&
        (x - k).abs() > 1.0e-12 &&
        (y - k).abs() > 1.0e-12 {
        let distance = ((k - x) / (y - x) - 0.5).abs()
        if distance < best {
          best = distance
          split = Some((axis, k, x < k))
        }
      }
    }
  }
  guard split is Some((axis, k, rising)) else { return 0.5 }
  let mut lo = 0.0
  let mut hi = 1.0
  for _ in 0..<50 {
    let t = (lo + hi) / 2
    if (uv(t).dot(axis) < k) == rising {
      lo = t
    } else {
      hi = t
    }
  }
  let t = (lo + hi) / 2
  if t > 1.0e-12 && t < 1 - 1.0e-12 {
    t
  } else {
    0.5
  }
}

///|
// Sweep each oriented p-curve from the chart centre. The signed
// Jacobian cancels overlaps and subtracts holes even for concave wires.
// Each cubic has its own integration interval, independent of display.
fn Integral::trimmed(
  acc : Integral,
  s : @nurbs.Surface,
  patch : Patch,
) -> Double raise {
  let o = v(0.5, 0.5, 0)
  let sign = if patch.positive { 1.0 } else { -1.0 }
  let us = s.u.breaks()
  let vs = s.v.breaks()
  fn sample(
    c : Curve,
    a : Double,
    w : Double,
    divisions : Int32,
    rule : Array[(Double, Double)],
    radial : Array[(Double, Double)],
  ) -> Array[Double] raise {
    let cell : Integral = { origin: acc.origin, moments: Array::make(11, 0.0), }
    for (t, wt) in rule {
      let k = a + w * t
      let p = c.at(k)
      let (u, y) = pullback(s, p)
      let edge = s.at(u, y)
      guard near(edge.point, p) && edge.du.cross(edge.dv).length() > 1.0e-14 else {
        fail("Invalid spline p-curve")
      }
      let ray = v(u, y, 0).sub(o)
      let jac = ray.cross(chart_delta(edge, c.derivative(k))).z
      // A ray can traverse many bicubic cells. Integrate each smooth
      // span directly instead of subdividing both quadrature axes at
      // every derivative break.
      // Integrate the whole ray at every boundary sample. A fixed
      // radial subdivision can cross a moving knot or a knot corner.
      // Splitting each knot interval instead keeps those terms together.
      let stops = [0.0, 1]
      fn split(knots : Array[Double], d : Double) -> Unit {
        if d.abs() < 1.0e-14 {
          return
        }
        for i in 1..<(knots.length() - 1) {
          let r = (knots[i] - 0.5) / d
          if r > 0 && r < 1 {
            stops.push(r)
          }
        }
      }
      split(us, ray.x)
      split(vs, ray.y)
      stops.sort()
      for i in 1..<stops.length() {
        let span = stops[i] - stops[i - 1]
        if span <= 0 {
          continue
        }
        let step = span / divisions.to_double()
        for j in 0..<divisions {
          for (x, wx) in radial {
            let r = stops[i - 1] + step * (j.to_double() + x)
            let q = o.add(ray.scale(r))
            let (point, n) = s.area_sample(q.x, q.y)
            guard n.length() > 1.0e-14 else { fail("Singular spline support") }
            let weight = wt * wx * w * step * r * jac
            cell.add(point, n, weight)
            cell.moments[10] += n.length() * weight * sign
          }
        }
      }
    }
    cell.moments
  }
  fn integrate(
    c : Curve,
    a : Double,
    w : Double,
    divisions : Int32,
    depth : Int32,
  ) -> Double raise {
    let lo = sample(c, a, w, divisions, gl4, gl4)
    let hi = sample(c, a, w, divisions, gl8, gl8)
    for i, m in hi {
      if (m - lo[i]).abs() > 1.0e-8 * (1 + m.abs()) {
        guard depth < 10 else { fail("Unresolved trimmed spline integration") }
        let mixed = sample(c, a, w, divisions, gl8, gl4)
        // A fitted edge already has many short spans. If the only
        // unresolved direction is the ray into the face, keep the
        // edge interval intact. Recheck both rules after refinement.
        let mut radial = false
        let mut tangent = false
        for j, value in hi {
          let tolerance = 1.0e-8 * (1 + value.abs())
          radial = radial || (value - mixed[j]).abs() > tolerance
          tangent = tangent || (mixed[j] - lo[j]).abs() > tolerance
        }
        let next = if radial { divisions * 2 } else { divisions }
        if radial && !tangent {
          return integrate(c, a, w, next, depth + 1)
        }
        let cut = w * chart_cut(s, t => c.at(a + w * t), us, vs)
        return integrate(c, a, cut, next, depth + 1) +
          integrate(c, a + cut, w - cut, next, depth + 1)
      }
    }
    for i in 0..<10 {
      acc.moments[i] += hi[i]
    }
    hi[10]
  }
  let mut area = 0.0
  let domain = patch.domain()
  for i, wire in patch.loops {
    guard (domain.area(wire) * sign > 0) == (i == 0) else {
      fail("Inverted spline trim")
    }
    for c in wire {
      let stops = c.partitions(1)
      for j in 1..<stops.length() {
        area += integrate(c, stops[j - 1], stops[j] - stops[j - 1], 1, 0)
      }
    }
  }
  guard area > 0 else { fail("Empty trimmed spline") }
  area
}
