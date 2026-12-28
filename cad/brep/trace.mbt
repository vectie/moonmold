///|
// A ruling of a cone or cylinder is linear in height. Substitution in
// a second quadric gives A(u)h²+B(u)h+C(u), with rational angular u.
// Branches can appear only at a fold, a degree change or a trim event.
// This also finds closed sections having no boundary seeds.
priv struct Pencil {
  a : Poly
  b : Poly
  c : Poly
  disc : Poly
  frame : Frame
  radius : Double
  slope : Double
}

///|
fn Pencil::new(f : Frame, r : Double, k : Double, s : Surface) -> Pencil raise {
  let w = Poly([1, 0, 1])
  fn path(z : Double) -> Path {
    let o = f.origin.add(f.z.scale(z))
    let x = f.x.scale(r + k * z)
    let y = f.y.scale(2 * (r + k * z))
    { coeff: [o.add(x), y, o.sub(x)], weight: w, }
  }
  let c = s.implicit(path(0))
  let b = s.implicit(path(1)).plus(s.implicit(path(-1)).scale(-1)).scale(0.5)
  let a = match s {
    Plane(_, _) => Poly([0])
    Torus(_, _, _) | Extrusion(_, _) | Spline(_) =>
      fail("Non-quadratic ruling target")
    _ =>
      s.implicit({
        coeff: [f.z.add(f.x.scale(k)), f.y.scale(2 * k), f.z.sub(f.x.scale(k))],
        weight: Poly([0]),
      })
  }
  let disc = b.square().plus(a.times(c).scale(-4))
  { frame: f, radius: r, slope: k, a, b, c, disc, }
}

///|
fn Pencil::height(e : Pencil, t : Double, sign : Double) -> Double {
  let a = e.a.value(t)
  let b = e.b.value(t)
  let c = e.c.value(t)
  let disc = e.disc.value(t)
  let d = if disc.abs() <= 1.0e-12 * (b * b + (4.0 * a * c).abs()) {
    0.0
  } else {
    disc.max(0).sqrt() * sign
  }
  if b * d > 0 || a.abs() < 1.0e-16 {
    -2 * c / (b + d)
  } else {
    (d - b) / (2 * a)
  }
}

///|
fn Pencil::point(e : Pencil, t : Double, sign : Double) -> Vec {
  let z = e.height(t, sign)
  let r = (e.radius + z * e.slope) / (1 + t * t)
  e.frame.point(v(r * (1 - t * t), 2 * t * r, z))
}

///|
// Fit in space, verify against both implicit supports and the actual
// branch between interpolation nodes. Cosine spacing regularizes the
// square-root singularity at a simple fold.
fn Pair::fit(
  pair : Pair,
  e : Pencil,
  lo : Double,
  hi : Double,
  sign : Double,
) -> Curve raise {
  fn fold(t : Double) {
    e.disc.value(t).abs() <= 1.0e-12 * e.b.value(t) * e.b.value(t)
  }
  let left = fold(lo)
  let right = fold(hi)
  fn point(u : Double) {
    let w = if left && right {
      (1.0 - @math.cos(@math.PI * u)) / 2
    } else if left {
      u * u
    } else if right {
      u * (2.0 - u)
    } else {
      u
    }
    let t = if u == 0 { lo } else if u == 1 { hi } else { lo + (hi - lo) * w }
    let p = e.point(t, sign)
    if u == 0 || u == 1 {
      for q in pair.events {
        if near(p, q) {
          return q
        }
      }
    }
    p
  }
  pair.approximate(point)
}

///|
fn Pair::approximate(pair : Pair, point : (Double) -> Vec) -> Curve raise {
  fit_shared_curve(pair.a.patch.surface, pair.b.patch.surface, t => point(t))
}

///|
fn trace_station(stations : Array[Double], t : Double) -> Double {
  let n = stations.length() - 1
  let u = t * n.to_double()
  let i = u.floor().to_int().min(n - 1)
  stations[i] + (stations[i + 1] - stations[i]) * (u - i.to_double())
}

///|
fn fit_shared_curve(
  first : Surface,
  second : Surface,
  point : (Double) -> Vec raise,
) -> Curve raise {
  fit_space_trace(point, r => first.on(r) && second.on(r), [])
}

///|
// The curve parameter assigns equal time to each accepted cubic.
// Keep the original stations for consumers which also evaluate the
// exact branch between those knots.
fn fit_space_trace(
  point : (Double) -> Vec raise,
  accepts : (Vec) -> Bool,
  stations : Array[Double],
) -> Curve raise {
  stations.push(0)
  let poles = [point(0)]
  fn visit(
    a : Double,
    b : Double,
    x : Vec,
    y : Vec,
    depth : Int32,
  ) -> Unit raise {
    let m = point((2 * a + b) / 3).sub(x)
    let n = point((a + 2 * b) / 3).sub(x)
    let d = y.sub(x)
    let p = x.add(m.scale(3)).sub(n.scale(1.5)).add(d.scale(1.0 / 3))
    let q = x.add(n.scale(3)).sub(m.scale(1.5)).sub(d.scale(5.0 / 6))
    let c = Curve::Bezier(x, p, q, y)
    if [0.125, 0.25, 0.5, 0.75, 0.875].all(t => {
        let r = c.at(t)
        r.sub(point(a + (b - a) * t)).length() < EPS * 0.02 && accepts(r)
      }) {
      stations.push(b)
      poles.append([p, q, y])
      return
    }
    guard depth < 22 && poles.length() < 24000 else {
      fail("Unresolved intersection fit")
    }
    let mid = (a + b) / 2
    let z = point(mid)
    visit(a, mid, x, z, depth + 1)
    visit(mid, b, z, y, depth + 1)
  }
  visit(0, 1, poles[0], point(1), 0)
  Trace(poles)
}

///|
fn Pair::sweep(
  pair : Pair,
  f : Frame,
  r : Double,
  k : Double,
  s : Surface,
) -> Array[Curve] raise {
  let traces = []
  for x in [f.x, f.y, f.x.scale(-1), f.y.scale(-1)] {
    let g = axis(f.origin, x, f.z)
    let e = Pencil::new(g, r, k, s)
    let stops = [0.0, 1.0] + e.disc.roots() + e.a.roots() + e.b.roots()
    for p in pair.events {
      let q = g.inverse().point(p)
      let radius = r + k * q.z
      if q.x >= -EPS && q.y >= -EPS && radius > EPS {
        stops.push((q.y / (radius + q.x)).clamp(min=0, max=1))
      }
    }
    stops.sort()
    let mut lo = 0.0
    for hi in stops {
      if hi - lo < 1.0e-11 {
        continue
      }
      let mid = (lo + hi) / 2
      let a = e.a.value(mid)
      let b = e.b.value(mid)
      if a.abs() < 1.0e-15 && b.abs() < 1.0e-13 {
        if e.c.value(mid).abs() < EPS {
          fail("Coincident rulings")
        }
      } else if e.disc.value(mid) > 0 {
        for sign in [1.0, -1] {
          if a.abs() < 1.0e-15 && b * sign <= 0 {
            continue
          }
          let p = e.point(mid, sign)
          if pair.within(p) {
            let c = pair.fit(e, lo, hi, sign)
            if !near(c.at(0), c.at(1)) {
              traces.push(c)
            }
          }
        }
      }
      lo = hi
    }
  }
  pair.connect(traces)
}

///|
// Eliminate artificial quadrant and fold splits before making topology.
// Leave two edges on a closed loop and never cross a true trim event.
fn Pair::connect(pair : Pair, parts : Array[Curve]) -> Array[Curve] {
  let out = []
  while parts.pop() is Some(seed) {
    let mut curve = seed
    for ;; {
      let mut linked = false
      for reverse in [false, true] {
        let a = if reverse { curve.reverse() } else { curve }
        let end = a.at(1)
        if pair.events.any(p => near(end, p)) {
          continue
        }
        for i, c in parts {
          let b = if near(c.at(0), end) { c } else { c.reverse() }
          if near(b.at(0), end) &&
            !near(a.at(0), b.at(1)) &&
            a is Trace(p) &&
            b is Trace(q) {
            let poles = p.copy()
            for j in 1..<q.length() {
              poles.push(q[j])
            }
            curve = Trace(poles)
            ignore(parts.remove(i))
            linked = true
            break
          }
        }
        if linked {
          break
        }
      }
      if !linked {
        break
      }
    }
    out.push(curve)
  }
  out
}
