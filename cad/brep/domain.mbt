///|
// A trim has one shared space curve. Its two p-curves are the pullbacks
// through the incident face charts, so placement and subdivision commute.
// Chart axes are chosen from the outer wire to keep the cut off the patch.
priv struct Domain {
  patch : Patch
  basis : Frame
  meridian : Double
  trim_uv : Array[Array[Map[Double, Vec]]]?
}

///|
fn perpendicular(n : Vec) -> Vec {
  let hint = if n.x.abs() < 0.75 { v(1, 0, 0) } else { v(0, 1, 0) }
  hint.cross(n).unit()
}

///|
fn Patch::domain(p : Patch, cache_trims~ : Bool = false) -> Domain {
  let mut meridian = 0.0
  let basis = match p.surface {
    Plane(o, n) => axis(o, perpendicular(n), n)
    Extrusion(_, _) | Spline(_) => @solid.identity()
    Cylinder(f, _) | Cone(f, _, _) | Sphere(f, _) | Torus(f, _, _) => {
      let mut mean = v(0, 0, 0)
      let mut radial = v(0, 0, 0)
      for c in p.loops[0] {
        for i in 0..<8 {
          let d = c.at((i.to_double() + 0.5) / 8).sub(f.origin)
          let h = d.dot(f.z)
          let r = d.sub(f.z.scale(h))
          mean = mean.add(d)
          if r.length() > EPS {
            radial = radial.add(r.unit())
          }
        }
      }
      if p.surface is Sphere(_, _) {
        let z = if mean.length() > EPS { mean.unit() } else { f.z }
        axis(f.origin, perpendicular(z), z)
      } else {
        if p.surface is Torus(_, r, _) {
          let mut a = 0.0
          let mut b = 0.0
          for c in p.loops[0] {
            let d = f.inverse().point(c.at(0.5))
            a += (d.x * d.x + d.y * d.y).sqrt() - r
            b += d.z
          }
          meridian = @math.atan2(b, a)
        }
        axis(
          f.origin,
          if radial.length() > EPS {
            radial.unit()
          } else {
            f.x
          },
          f.z,
        )
      }
    }
  }
  // Index repeated containment queries by wire and oriented edge.
  // Identical parameters on adjacent faces need separate pullbacks.
  let trim_uv = if cache_trims && p.surface is Spline(_) {
    Some(p.loops.map(w => w.map(_ => Map([]))))
  } else {
    None
  }
  { patch: p, basis, meridian, trim_uv, }
}

///|
fn unwrap(a : Double) -> Double {
  if a > @math.PI {
    a - 2 * @math.PI
  } else if a < -@math.PI {
    a + 2 * @math.PI
  } else {
    a
  }
}

///|
fn Domain::uv(d : Domain, p : Vec) -> Vec {
  let q = d.basis.inverse().point(p)
  match d.patch.surface {
    Plane(_, _) => v(q.x, q.y, 0)
    Spline(net) => {
      let (x, y) = pullback(net, p)
      v(x, y, 0)
    }
    Extrusion(c, z) => {
      let h = p.sub(c.at(0)).dot(z)
      v(c.foot(p.sub(z.scale(h))), h, 0)
    }
    Cylinder(_, r) | Cone(_, r, _) =>
      v(@math.atan2(q.y, q.x) * r.max(EPS), q.z, 0)
    Sphere(_, r) => v(q.x, q.y, 0).scale(2 * r / (r + q.z).max(1.0e-13))
    Torus(_, r, t) => {
      let a = @math.atan2(q.z, (q.x * q.x + q.y * q.y).sqrt() - r)
      v(@math.atan2(q.y, q.x) * r, unwrap(a - d.meridian) * t, 0)
    }
  }
}

///|
fn Domain::point(d : Domain, p : Vec) -> Vec {
  let q = match d.patch.surface {
    Plane(_, _) => p
    Spline(net) => net.at(p.x, p.y).point
    Extrusion(c, z) => c.at(p.x).add(z.scale(p.y))
    Cylinder(_, r) | Cone(_, r, _) => {
      let a = p.x / r.max(EPS)
      let radius = match d.patch.surface {
        Cone(_, _, k) => r + k * p.y
        _ => r
      }
      v(radius * @math.cos(a), radius * @math.sin(a), p.y)
    }
    Sphere(_, r) => {
      let k = p.dot(p) / (4 * r * r)
      v(p.x, p.y, r * (1 - k)).scale(1 / (1 + k))
    }
    Torus(_, r, t) => {
      let b = p.y / t + d.meridian
      let a = p.x / r
      let radius = r + t * @math.cos(b)
      v(radius * @math.cos(a), radius * @math.sin(a), t * @math.sin(b))
    }
  }
  d.basis.point(q)
}

///|
fn Surface::normal(s : Surface, p : Vec) -> Vec {
  match s {
    Plane(_, n) => n
    Spline(net) => {
      let (x, y) = pullback(net, p)
      let j = net.at(x, y)
      j.du.cross(j.dv).unit()
    }
    Sphere(f, _) => p.sub(f.origin).unit()
    Cylinder(f, _) | Cone(f, _, _) | Torus(f, _, _) => {
      let d = p.sub(f.origin)
      let u = d.sub(f.z.scale(d.dot(f.z))).unit()
      match s {
        Cone(_, _, k) => u.sub(f.z.scale(k)).unit()
        Torus(_, r, _) => d.sub(u.scale(r)).unit()
        _ => u
      }
    }
    Extrusion(c, z) => {
      let t = c.foot(p.sub(z.scale(p.sub(c.at(0)).dot(z))))
      c.derivative(t).cross(z).unit()
    }
  }
}

///|
fn Patch::outward(p : Patch, q : Vec) -> Vec {
  p.surface.normal(q).scale(if p.positive { 1.0 } else { -1.0 })
}

///|
fn Curve::intervals(c : Curve) -> Int32 {
  match c {
    Line(_, _) => 1
    Arc(_, _, _, a) => (a * 6).ceil().to_int().max(4)
    Bezier(_, _, _, _) => 16
    Trace(poles) => poles.length() / 3
    Rational(net, _, _) => (net.poles.length() * 4).max(16)
  }
}

///|
// Refine the p-curve when chord error can change the crossing parity
// at the probe. A query far from a trim needs very few subdivisions.
fn Domain::encloses(d : Domain, wire : Array[Curve], q : Vec) -> Bool {
  d.encloses_uv(wire, d.uv(q), None)
}

///|
// Cache only the inverse image of an exact curve station. Refinement
// and crossing parity depend on the probe, including at a shared tip.
fn Domain::encloses_uv(
  d : Domain,
  wire : Array[Curve],
  p : Vec,
  cache : Array[Map[Double, Vec]]?,
) -> Bool {
  fn station(j : Int32, t : Double) -> Vec {
    guard cache is Some(maps) else { return d.uv(wire[j].at(t)) }
    let samples = maps[j]
    if samples.get(t) is Some(uv) {
      return uv
    }
    let uv = d.uv(wire[j].at(t))
    samples[t] = uv
    uv
  }
  let mut odd = false
  // Adjacent trims share one vertex. Evaluating each end separately
  // can put it on both sides of a ray through the vertex.
  if wire.is_empty() {
    return false
  }
  let first = station(0, 0).sub(p)
  let mut a = first
  for j, c in wire {
    fn visit(
      lo : Double,
      hi : Double,
      a : Vec,
      b : Vec,
      depth : Int32,
    ) -> Unit {
      let t = (lo + hi) / 2
      let m = station(j, t).sub(p)
      let dist = m.sub(a.add(b).scale(0.5)).length()
      if depth < 22 &&
        dist > EPS / 8 &&
        dist * 3 + m.sub(a).length().max(m.sub(b).length()) >= m.length() {
        visit(lo, t, a, m, depth + 1)
        visit(t, hi, m, b, depth + 1)
      } else if (a.y > 0) != (b.y > 0) &&
        (a.x * b.y - b.x * a.y) / (b.y - a.y) > 0 {
        odd = !odd
      }
    }
    let n = c.intervals()
    for i in 0..<n {
      let lo = i.to_double() / n.to_double()
      let hi = (i + 1).to_double() / n.to_double()
      let b = if j + 1 == wire.length() && i + 1 == n {
        first
      } else {
        station(j, hi).sub(p)
      }
      visit(lo, hi, a, b, 0)
      a = b
    }
  }
  odd
}

///|
fn Domain::contains(d : Domain, q : Vec) -> Bool {
  let p = d.uv(q)
  if !near(d.point(p), q) {
    return false
  }
  let mut odd = false
  for i, w in d.patch.loops {
    if d.encloses_uv(w, p, d.trim_uv.map(wires => wires[i])) {
      odd = !odd
    }
  }
  odd
}

///|
fn Domain::border(d : Domain, q : Vec) -> Bool {
  d.patch.loops.any(w => w.any(c => c.parameter(q) is Some(_)))
}

///|
fn Domain::area(d : Domain, wire : Array[Curve]) -> Double {
  let o = d.uv(wire[0].at(0))
  let mut sum = 0.0
  for c in wire {
    // Two fitted traces on either side of a narrow cusp can have
    // different span counts. Chords alone can reverse the winding.
    // Resolve the curvature even on a single surviving cubic.
    let n = if c is Trace(_) { c.intervals().max(16) } else { c.intervals() }
    let mut a = d.uv(c.at(0)).sub(o)
    for i in 1..<=n {
      let b = d.uv(c.at(i.to_double() / n.to_double())).sub(o)
      sum += a.cross(b).z
      a = b
    }
  }
  sum / 2
}
