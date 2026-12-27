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
    b : Double,
    h : Double,
    rule : Array[(Double, Double)],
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
      let stops = [b, b + h]
      fn split(knots : Array[Double], d : Double) -> Unit {
        if d.abs() < 1.0e-14 {
          return
        }
        for i in 1..<(knots.length() - 1) {
          let r = (knots[i] - 0.5) / d
          if r > b && r < b + h {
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
        for (x, wx) in rule {
          let r = stops[i - 1] + span * x
          let q = o.add(ray.scale(r))
          let f = s.at(q.x, q.y)
          let n = f.du.cross(f.dv)
          guard n.length() > 1.0e-14 else { fail("Singular spline support") }
          let weight = wt * wx * w * span * r * jac
          cell.add(f.point, n, weight)
          cell.moments[10] += n.length() * weight * sign
        }
      }
    }
    cell.moments
  }
  fn integrate(
    c : Curve,
    a : Double,
    w : Double,
    b : Double,
    h : Double,
    depth : Int32,
  ) -> Double raise {
    let lo = sample(c, a, w, b, h, gl4)
    let hi = sample(c, a, w, b, h, gl8)
    for i, m in hi {
      if (m - lo[i]).abs() > 1.0e-8 * (1 + m.abs()) {
        guard depth < 10 else { fail("Unresolved trimmed spline integration") }
        let mut area = 0.0
        for x in [a, a + w / 2] {
          for y in [b, b + h / 2] {
            area += integrate(c, x, w / 2, y, h / 2, depth + 1)
          }
        }
        return area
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
      let n = match c {
        Trace(poles) => poles.length() / 3
        _ => 1
      }
      for j in 0..<n {
        area += integrate(
          c,
          j.to_double() / n.to_double(),
          1 / n.to_double(),
          0,
          1,
          0,
        )
      }
    }
  }
  guard area > 0 else { fail("Empty trimmed spline") }
  area
}
