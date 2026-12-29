///|
using @solid {type Vec, type Frame, v}

///|
// Distances in mm. This tolerance does not depend on display quality.
const EPS : Double = 0.0000001

///|
fn near(a : Vec, b : Vec) -> Bool {
  a.sub(b).length() <= EPS
}

///|
/// Every edge has an oriented parameter domain [0,1]. An ellipse uses
/// conjugate radii and a positive angular span. Trace is a fitted output
/// edge with 3n + 1 poles for n connected cubic spans. Only Line, Arc
/// and Bezier may enter an authored profile.
#derive(Eq, Hash, ToJson, FromJson)
pub(all) enum Curve {
  Line(Vec, Vec)
  Arc(Vec, Vec, Vec, Double)
  Bezier(Vec, Vec, Vec, Vec)
  Trace(Array[Vec])
  Rational(@nurbs.Curve, Double, Double)
}

///|
fn span_at(poles : Array[Vec], i : Int32) -> Curve {
  let k = i * 3
  Bezier(poles[k], poles[k + 1], poles[k + 2], poles[k + 3])
}

///|
fn span_parameter(poles : Array[Vec], t : Double) -> (Curve, Double) {
  let n = poles.length() / 3
  let u = t * n.to_double()
  let i = u.floor().to_int().clamp(min=0, max=n - 1)
  (span_at(poles, i), u - i.to_double())
}

///|
/// Evaluate a bounded curve. A trace assigns one equal interval to
/// each span, independently of display resolution.
///
/// ```mbt check
/// test {
///   let p = @solid.v(0, 0, 0)
///   let c = @brep.Curve::Trace([
///     p,
///     @solid.v(1, 0, 0),
///     @solid.v(2, 0, 0),
///     @solid.v(3, 0, 0),
///   ])
///   assert_eq(c.at(0.5).x, 1.5)
/// }
/// ```
pub fn Curve::at(c : Curve, t : Double) -> Vec {
  let s = 1.0 - t
  match c {
    Rational(net, a, b) => net.at(a * (1 - t) + b * t).point
    Trace(poles) => {
      let (c, u) = span_parameter(poles, t)
      c.at(u)
    }
    Line(a, b) => a.scale(s).add(b.scale(t))
    Arc(o, x, y, a) =>
      o.add(x.scale(@math.cos(t * a))).add(y.scale(@math.sin(t * a)))
    Bezier(a, b, p, q) =>
      a
      .scale(s * s * s)
      .add(b.scale(3 * s * s * t))
      .add(p.scale(3 * s * t * t))
      .add(q.scale(t * t * t))
  }
}

///|
/// First derivative in the same bounded parameter as `at`.
pub fn Curve::derivative(c : Curve, t : Double) -> Vec {
  let s = 1.0 - t
  match c {
    Rational(net, a, b) => net.at(a + (b - a) * t).tangent.scale(b - a)
    Trace(poles) => {
      let (c, u) = span_parameter(poles, t)
      c.derivative(u).scale((poles.length() / 3).to_double())
    }
    Line(a, b) => b.sub(a)
    Arc(_, x, y, a) =>
      y.scale(a * @math.cos(t * a)).sub(x.scale(a * @math.sin(t * a)))
    Bezier(a, b, p, q) =>
      b
      .sub(a)
      .scale(3 * s * s)
      .add(p.sub(b).scale(6 * s * t))
      .add(q.sub(p).scale(3 * t * t))
  }
}

///|
// Exact reparameterization, including reversed subintervals.
fn Curve::trim(c : Curve, a : Double, b : Double) -> Curve {
  c.trim_recorded(a, b, None)
}

///|
// A clipped trace gives every remaining cubic equal time, including
// shortened end spans. Record their source parameters for fold rays.
fn Curve::trim_recorded(
  c : Curve,
  a : Double,
  b : Double,
  stations : Array[Double]?,
) -> Curve {
  let p = c.at(a)
  let q = c.at(b)
  let k = (b - a) / 3
  match c {
    Rational(net, u, w) =>
      Rational(net, u * (1 - a) + w * a, u * (1 - b) + w * b)
    Trace(poles) => {
      if a == 1 && b == 0 {
        return Trace(poles.rev())
      }
      if a > b {
        return c.trim(b, a).reverse()
      }
      let n = poles.length() / 3
      let path = [p]
      if stations is Some(ts) {
        ts.push(a)
      }
      for i in 0..<n {
        let lo = (a * n.to_double() - i.to_double()).max(0)
        let hi = (b * n.to_double() - i.to_double()).min(1)
        if hi > lo + 1.0e-12 &&
          span_at(poles, i).trim(lo, hi) is Bezier(_, m, r, end) {
          path.append([m, r, end])
          if stations is Some(ts) {
            ts.push((i.to_double() + hi) / n.to_double())
          }
        }
      }
      if path.length() == 1 {
        Line(p, q)
      } else {
        Trace(path)
      }
    }
    Line(_, _) => Line(p, q)
    Arc(o, _, _, s) =>
      Arc(
        o,
        p.sub(o),
        c.derivative(a).scale((if b > a { 1.0 } else { -1.0 }) / s),
        s * (b - a).abs(),
      )
    Bezier(_, _, _, _) =>
      Bezier(
        p,
        p.add(c.derivative(a).scale(k)),
        q.sub(c.derivative(b).scale(k)),
        q,
      )
  }
}

///|
pub fn Curve::reverse(c : Curve) -> Curve {
  c.trim(1, 0)
}

///|
fn Curve::placed(c : Curve, f : Frame) -> Curve {
  match c {
    Rational(net, a, b) => Rational(net.placed(f), a, b)
    Trace(poles) => Trace(poles.map(p => f.point(p)))
    Line(a, b) => Line(f.point(a), f.point(b))
    Arc(o, x, y, a) => Arc(f.point(o), f.direction(x), f.direction(y), a)
    Bezier(a, b, p, q) => Bezier(f.point(a), f.point(b), f.point(p), f.point(q))
  }
}

///|
fn Curve::same(c : Curve, b : Curve) -> Bool {
  if c is Trace(a) && b is Trace(d) {
    if a.length() != d.length() {
      return false
    }
    for i, p in a {
      if !near(p, d[i]) {
        return false
      }
    }
    return true
  }
  [0.0, 0.25, 0.5, 0.75, 1.0].all(t => near(c.at(t), b.at(t)))
}

///|
#derive(Eq, Hash, ToJson, FromJson)
pub(all) enum Surface {
  Plane(Vec, Vec)
  Cylinder(Frame, Double)
  Cone(Frame, Double, Double)
  Sphere(Frame, Double)
  Torus(Frame, Double, Double)
  Extrusion(Curve, Vec)
  Spline(@nurbs.Surface)
}

///|
fn Surface::placed(s : Surface, f : Frame) -> Surface {
  match s {
    Plane(p, n) => Plane(f.point(p), f.direction(n))
    Cylinder(a, r) => Cylinder(f.then(a), r)
    Cone(a, r, k) => Cone(f.then(a), r, k)
    Sphere(a, r) => Sphere(f.then(a), r)
    Torus(a, r, t) => Torus(f.then(a), r, t)
    Extrusion(c, d) => Extrusion(c.placed(f), f.direction(d))
    Spline(net) => Spline(net.placed(f))
  }
}

///|
// Trimming and directed uses retain the rail parameter. A STEP
// writer may also reverse the control row and reflect the knots.
// Both candidates must pass the same spatial check as projection.
fn Surface::on_edge(s : Surface, c : Curve, t : Double) -> Bool {
  let p = c.at(t)
  if s is Spline(net) && c is Rational(edge, a, b) {
    let r = a * (1 - t) + b * t
    if r >= 0 && r <= 1 {
      fn on_rim(k : Double) {
        (
          net.u.degree == edge.basis.degree &&
          (near(net.at(k, 0).point, p) || near(net.at(k, 1).point, p))
        ) ||
        (
          net.v.degree == edge.basis.degree &&
          (near(net.at(0, k).point, p) || near(net.at(1, k).point, p))
        )
      }
      if on_rim(r) || on_rim(1 - r) {
        return true
      }
    }
  }
  s.on(p)
}

///|
fn Surface::on(s : Surface, p : Vec) -> Bool {
  match s {
    Plane(o, n) => n.dot(p.sub(o)).abs() <= EPS
    Spline(net) => {
      let (x, y) = pullback(net, p)
      near(net.at(x, y).point, p)
    }
    Cylinder(f, r) | Cone(f, r, _) | Sphere(f, r) | Torus(f, r, _) => {
      let local_point = f.inverse().point(p)
      let radius = (local_point.x * local_point.x +
      local_point.y * local_point.y).sqrt()
      let delta = match s {
        Cone(_, _, k) => radius - r - k * local_point.z
        Sphere(_, _) => local_point.length() - r
        Torus(_, _, t) =>
          ((radius - r) * (radius - r) + local_point.z * local_point.z).sqrt() -
          t
        _ => radius - r
      }
      delta.abs() <= EPS
    }
    Extrusion(c, d) => {
      let q = p.sub(d.scale(d.dot(p.sub(c.at(0)))))
      near(c.at(c.foot(q)), q)
    }
  }
}

///|
fn Curve::foot(c : Curve, q : Vec) -> Double {
  let mut t = 0.0
  let mut best = 1.0e60
  for i in 0..<=16 {
    let u = i.to_double() / 16
    let dist = c.at(u).sub(q).length()
    if dist < best {
      t = u
      best = dist
    }
  }
  for _ in 0..<16 {
    let diff = c.at(t).sub(q)
    if diff.length() <= EPS / 100 {
      return t
    }
    let v = c.derivative(t)
    if v.dot(v) < 1.0e-20 {
      break
    }
    t = (t - v.dot(diff) / v.dot(v)).clamp(min=0, max=1)
  }
  t
}
