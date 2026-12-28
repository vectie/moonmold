///|
// Power coefficients in increasing order. All root isolation is on a
// bounded interval. Splitting first at stationary points also finds
// repeated roots where a sign-change scan would miss contact.
priv struct Poly(Array[Double])

///|
fn Poly::value(p : Poly, x : Double) -> Double {
  let mut y = 0.0
  for i = p.0.length() - 1; i >= 0; i = i - 1 {
    y = y * x + p.0[i]
  }
  y
}

///|
fn Poly::plus(a : Poly, b : Poly) -> Poly {
  Poly(
    Array::makei(a.0.length().max(b.0.length()), i => {
      a.0.get(i).unwrap_or(0.0) + b.0.get(i).unwrap_or(0.0)
    }),
  )
}

///|
fn Poly::scale(a : Poly, s : Double) -> Poly {
  Poly(a.0.map(x => x * s))
}

///|
fn Poly::times(a : Poly, b : Poly) -> Poly {
  let c = Array::make(a.0.length() + b.0.length() - 1, 0.0)
  for i, x in a.0 {
    for j, y in b.0 {
      c[i + j] += x * y
    }
  }
  Poly(c)
}

///|
fn Poly::square(p : Poly) -> Poly {
  p.times(p)
}

///|
fn Poly::roots(p : Poly) -> Array[Double] {
  let mut scale = 0.0
  for x in p.0 {
    scale += x.abs()
  }
  if scale == 0 {
    return []
  }
  let tol = scale * 2.0e-14
  let mut n = p.0.length() - 1
  while n > 0 && p.0[n].abs() <= tol {
    n -= 1
  }
  if n == 0 {
    return []
  }
  let d = Poly(Array::makei(n, i => (i + 1).to_double() * p.0[i + 1]))
  let stops = [0.0] + d.roots() + [1.0]
  let out = []
  for i, t in stops {
    let y = p.value(t)
    if i > 0 {
      let mut lo = stops[i - 1]
      let mut hi = t
      let x = p.value(lo)
      if x * y < 0 && x.abs() > tol && y.abs() > tol {
        for _ in 0..<54 {
          let mid = (lo + hi) / 2
          if p.value(mid) * x > 0 {
            lo = mid
          } else {
            hi = mid
          }
        }
        out.push((lo + hi) / 2)
      }
    }
    if y.abs() <= tol && (i == 0 || t > stops[i - 1] + 1.0e-13) {
      out.push(t)
    }
  }
  out
}

///|
// Homogeneous parameterization. Circular and elliptical spans use the
// tangent of half the angle. No roots are inferred from a tessellation.
priv struct Path {
  coeff : Array[Vec]
  weight : Poly
}

///|
fn Path::dot(p : Path, d : Vec) -> Poly {
  Poly(p.coeff.map(q => q.dot(d)))
}

///|
fn Path::relative(p : Path, o : Vec, d : Vec) -> Poly {
  p.dot(d).plus(p.weight.scale(-o.dot(d)))
}

///|
fn Surface::implicit(s : Surface, p : Path) -> Poly raise {
  match s {
    Plane(o, n) => p.relative(o, n)
    Spline(_) => fail("Spline intersection needs a parametric solver")
    Extrusion(c, z) => p.wall_equation(c, z)
    Cylinder(f, r) | Cone(f, r, _) | Sphere(f, r) | Torus(f, r, _) => {
      let x = p.relative(f.origin, f.x)
      let y = p.relative(f.origin, f.y)
      let z = p.relative(f.origin, f.z)
      let w = p.weight
      let rr = x.square().plus(y.square())
      match s {
        Cone(_, _, k) => rr.plus(w.scale(r).plus(z.scale(k)).square().scale(-1))
        Sphere(_, _) => rr.plus(z.square()).plus(w.square().scale(-r * r))
        Torus(_, _, t) =>
          rr
          .plus(z.square())
          .plus(w.square().scale(r * r - t * t))
          .square()
          .plus(rr.times(w.square()).scale(-4 * r * r))
        _ => rr.plus(w.square().scale(-r * r))
      }
    }
  }
}

///|
fn Curve::pierce(c : Curve, s : Surface) -> Array[Double] raise {
  if s is Spline(net) {
    if c is Trace(poles) {
      return trace_roots(poles, piece => piece.spline_hits(net))
    }
    return c.spline_hits(net)
  }
  c.polynomial_roots(p => s.implicit(p))
}

///|
fn trace_roots(
  poles : Array[Vec],
  solve : (Curve) -> Array[Double] raise,
) -> Array[Double] raise {
  let ts = []
  let n = poles.length() / 3
  for i in 0..<n {
    for t in solve(span_at(poles, i)) {
      ts.push((t + i.to_double()) / n.to_double())
    }
  }
  ts
}

///|
// Use the same bounded parameter maps for incidence and tangency.
fn Curve::polynomial_roots(
  c : Curve,
  equation : (Path) -> Poly raise,
) -> Array[Double] raise {
  match c {
    Rational(net, a, b) => {
      let out = []
      for (u, w, poles) in net.spans(a, b) {
        for t in equation(homogeneous_span(poles)).roots() {
          out.push(u + t * (w - u))
        }
      }
      out
    }
    Trace(poles) =>
      trace_roots(poles, piece => piece.polynomial_roots(equation))
    Arc(o, x, y, a) => {
      if a > @math.PI * 0.6 {
        return c.trim(0, 0.5).polynomial_roots(equation).map(t => t / 2) +
          c.trim(0.5, 1).polynomial_roots(equation).map(t => (1 + t) / 2)
      }
      let k = @math.tan(a / 2)
      let p : Path = {
        coeff: [o.add(x), y.scale(2 * k), o.sub(x).scale(k * k)],
        weight: Poly([1, 0, k * k]),
      }
      equation(p).roots().map(t => 2 * @math.atan(k * t) / a)
    }
    Line(a, b) => equation({ coeff: [a, b.sub(a)], weight: Poly([1]), }).roots()
    Bezier(a, b, d, e) => {
      let v0 = b.sub(a)
      let v1 = d.sub(b)
      let v2 = e.sub(d)
      equation({
        coeff: [
          a,
          v0.scale(3),
          v1.sub(v0).scale(3),
          v2.add(v0).sub(v1.scale(2)),
        ],
        weight: Poly([1]),
      }).roots()
    }
  }
}

///|
// Eliminate the planar cubic parameter with its two-coordinate Bézout
// determinant. A real root still has to project into the bounded profile.
fn Path::wall_equation(p : Path, c : Curve, z : Vec) -> Poly raise {
  guard c is Bezier(a, b, d, e) else { fail("Expected cubic extrusion") }
  let x = perpendicular(z)
  let y = z.cross(x)
  let u = p.relative(a, x)
  let v = p.relative(a, y)
  let f = b.sub(a).scale(3)
  let g = d.sub(b).scale(3).sub(f)
  let h = e.sub(a).sub(f).sub(g)
  fn entry(k : Vec) {
    u.scale(k.dot(y)).plus(v.scale(-k.dot(x)))
  }
  fn cross(i : Vec, j : Vec) {
    p.weight.scale(i.cross(j).dot(z))
  }
  let aa = entry(f)
  let ab = entry(g)
  let ac = entry(h)
  if f.cross(g).length() + f.cross(h).length() + g.cross(h).length() < 1.0e-13 {
    return entry(e.sub(a))
  }
  if h.length() < 1.0e-12 {
    return aa.times(cross(g, f)).plus(ab.square().scale(-1))
  }
  let bb = ac.plus(cross(g, f))
  let bc = cross(h, f)
  let cc = cross(h, g)
  cubic_determinant(aa, ab, ac, bb, bc, cc)
}

///|
fn cubic_determinant(
  aa : Poly,
  ab : Poly,
  ac : Poly,
  bb : Poly,
  bc : Poly,
  cc : Poly,
) -> Poly {
  aa
  .times(bb.times(cc).plus(bc.square().scale(-1)))
  .plus(ab.times(bc).times(ac).scale(2))
  .plus(ab.square().times(cc).scale(-1))
  .plus(ac.square().times(bb).scale(-1))
}
