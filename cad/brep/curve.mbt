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
// Every edge has a finite, oriented parameter domain [0,1]. An ellipse
// uses conjugate radii and a positive angular span. A full periodic edge
// is split before stitching, so no endpoints are identified by accident.
#derive(Eq, Hash, ToJson, FromJson)
pub(all) enum Curve {
  Line(Vec, Vec)
  Arc(Vec, Vec, Vec, Double)
  Bezier(Vec, Vec, Vec, Vec)
}

///|
pub fn Curve::at(c : Curve, t : Double) -> Vec {
  let s = 1.0 - t
  match c {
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
fn Curve::derivative(c : Curve, t : Double) -> Vec {
  let s = 1.0 - t
  match c {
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
  let p = c.at(a)
  let q = c.at(b)
  let k = (b - a) / 3
  match c {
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
fn Curve::reverse(c : Curve) -> Curve {
  c.trim(1, 0)
}

///|
fn Curve::placed(c : Curve, f : Frame) -> Curve {
  match c {
    Line(a, b) => Line(f.point(a), f.point(b))
    Arc(o, x, y, a) => Arc(f.point(o), f.direction(x), f.direction(y), a)
    Bezier(a, b, p, q) => Bezier(f.point(a), f.point(b), f.point(p), f.point(q))
  }
}

///|
fn Curve::same(c : Curve, b : Curve) -> Bool {
  [0.0, 0.25, 0.5, 0.75, 1.0].all(t => near(c.at(t), b.at(t)))
}

///|
#derive(Eq, ToJson)
pub(all) enum Surface {
  Plane(Vec, Vec)
  Cylinder(Frame, Double)
  Cone(Frame, Double, Double)
  Sphere(Frame, Double)
  Torus(Frame, Double, Double)
  Extrusion(Curve, Vec)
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
  }
}

///|
fn Surface::on(s : Surface, p : Vec) -> Bool {
  match s {
    Plane(o, n) => n.dot(p.sub(o)).abs() <= EPS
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
      // Project to the profile plane and minimize squared distance there.
      let q = p.sub(d.scale(d.dot(p.sub(c.at(0)))))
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
        if diff.length() <= EPS {
          return true
        }
        let v = c.derivative(t)
        if v.dot(v) < 1.0e-20 {
          break
        }
        t = (t - v.dot(diff) / v.dot(v)).clamp(min=0, max=1)
      }
      near(c.at(t), q)
    }
  }
}
