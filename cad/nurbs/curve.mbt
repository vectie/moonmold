///|
#derive(Eq, Hash, FromJson, ToJson)
pub(all) struct Pole {
  point : Vec
  weight : Double
}

///|
fn Pole::valid(p : Pole) -> Bool {
  p.weight > 0 &&
  p.weight.is_finite() &&
  p.point.x.is_finite() &&
  p.point.y.is_finite() &&
  p.point.z.is_finite()
}

///|
fn Pole::mix(a : Pole, b : Pole, t : Double) -> Pole {
  let x = a.weight * (1 - t)
  let y = b.weight * t
  {
    point: a.point.scale(x).add(b.point.scale(y)).scale(1 / (x + y)),
    weight: x + y,
  }
}

///|
#derive(Eq, Hash, FromJson, ToJson)
pub struct Curve {
  basis : Basis
  poles : Array[Pole]
}

///|
pub fn Curve::validate(c : Curve) -> Unit raise {
  c.basis.validate(c.poles.length())
  guard c.poles.all(p => p.valid()) else {
    fail("Invalid control point or weight")
  }
}

///|
pub fn curve(basis : Basis, poles : Array[Pole]) -> Curve raise {
  let c : Curve = { basis, poles: poles.copy(), }
  c.validate()
  c
}

///|
pub struct Jet {
  point : Vec
  tangent : Vec
  acceleration : Vec
}

///|
pub fn Jet::curvature(j : Jet) -> Double raise {
  let h = j.tangent.length()
  guard h > 0 else { fail("Stationary curve") }
  j.tangent.cross(j.acceleration).length() / (h * h * h)
}

///|
priv struct Sum {
  mut x : Double
  mut y : Double
  mut z : Double
  mut w : Double
}

///|
fn sum() -> Sum {
  { x: 0, y: 0, z: 0, w: 0, }
}

///|
fn Sum::point(a : Sum) -> Vec {
  v(a.x, a.y, a.z).scale(1 / a.w)
}

///|
fn Sum::add(a : Sum, p : Pole, b : Double) -> Unit {
  let w = b * p.weight
  a.x += p.point.x * w
  a.y += p.point.y * w
  a.z += p.point.z * w
  a.w += w
}

///|
fn Sum::derivative(a : Sum, x : Vec, w : Double) -> Vec {
  v(a.x - x.x * a.w, a.y - x.y * a.w, a.z - x.z * a.w).scale(1 / w)
}

///|
pub fn Curve::at(c : Curve, t : Double) -> Jet {
  let b = c.basis.jet(t.max(0).min(1))
  let a = sum()
  let d = sum()
  let dd = sum()
  for i, x in b.value {
    let p = c.poles[b.start + i]
    a.add(p, x)
    d.add(p, b.first[i])
    dd.add(p, b.second[i])
  }
  let point = a.point()
  let tangent = d.derivative(point, a.w)
  let acceleration = dd.derivative(point, a.w).sub(tangent.scale(2 * d.w / a.w))
  { point, tangent, acceleration, }
}

///|
/// Project with span-bounded Newton steps. Include all knot and endpoint
/// candidates, since a closest point may not have a unique tangent.
pub fn Curve::project(c : Curve, p : Vec) -> Double {
  let breaks = c.basis.breaks()
  let mut best = 0.0
  let mut dist = c.at(0).point.sub(p).length()
  fn consider(t : Double) -> Unit {
    let d = c.at(t).point.sub(p).length()
    if d < dist {
      dist = d
      best = t
    }
  }
  for i in 1..<breaks.length() {
    let lo = breaks[i - 1]
    let hi = breaks[i]
    consider(hi)
    for k in 0..<=c.basis.degree {
      let mut t = lo +
        (hi - lo) * (k.to_double() + 0.5) / (c.basis.degree + 1).to_double()
      for _ in 0..<20 {
        let j = c.at(t)
        let r = j.point.sub(p)
        let h = j.tangent.dot(j.tangent) + r.dot(j.acceleration)
        if h.abs() < 1.0e-20 {
          break
        }
        let u = (t - r.dot(j.tangent) / h).max(lo).min(hi)
        if (t - u).abs() < 1.0e-14 {
          break
        }
        t = u
      }
      consider(t)
    }
  }
  best
}

///|
/// Insert one interior knot in homogeneous coordinates.
pub fn Curve::insert(c : Curve, t : Double) -> Curve raise {
  let b = c.basis
  guard t > 0 && t < 1 && b.continuity(t) > 0 else {
    fail("Knot already saturated or outside interval")
  }
  let k = b.span(t)
  let knots = b.knots.copy()
  knots.insert(k + 1, t)
  let poles = Array::makei(c.poles.length() + 1, i => {
    if i <= k - b.degree {
      c.poles[i]
    } else if i > k {
      c.poles[i - 1]
    } else {
      c.poles[i - 1].mix(
        c.poles[i],
        (t - b.knots[i]) / (b.knots[i + b.degree] - b.knots[i]),
      )
    }
  })
  curve({ ..b, knots, }, poles)
}

///|
/// Restrict and normalize each piece back to the unit interval.
pub fn Curve::split(c : Curve, t : Double) -> (Curve, Curve) raise {
  guard t > 0 && t < 1 else { fail("Interior split required") }
  let mut x = c
  for _ in 0..<c.basis.continuity(t) {
    x = x.insert(t)
  }
  let p = x.basis.degree
  let k = x.basis.span(t)
  let left = x.basis.knots[:k + 1].to_owned().map(u => u / t)
  left.push(1)
  let right = [0.0] +
    x.basis.knots[k - p + 1:].to_owned().map(u => (u - t) / (1 - t))
  (
    curve(basis(p, left), x.poles[:k - p + 1].to_owned()),
    curve(basis(p, right), x.poles[k - p:].to_owned()),
  )
}

///|
/// Degree elevation on Bezier spans. Shared endpoints are stored once.
/// The elevated representation retains the extra knots at span joins.
pub fn Curve::elevate(c : Curve) -> Curve raise {
  let breaks = c.basis.breaks()
  let mut x = c
  for i in 1..<(breaks.length() - 1) {
    let t = breaks[i]
    for _ in 0..<c.basis.continuity(t) {
      x = x.insert(t)
    }
  }
  let p = c.basis.degree
  let poles = [x.poles[0]]
  let knots = Array::make(p + 2, 0.0)
  for j in 1..<breaks.length() {
    for i in 1..<=p {
      let k = (j - 1) * p + i
      poles.push(
        x.poles[k].mix(x.poles[k - 1], i.to_double() / (p + 1).to_double()),
      )
    }
    poles.push(x.poles[j * p])
    knots.append(Array::make(p + 1, breaks[j]))
  }
  knots.push(1)
  curve(basis(p + 1, knots), poles)
}

///|
/// Interpolate a sequence using chord-length parameters and a C1
/// cubic Hermite fit. Return parameters so callers can check residuals.
pub fn interpolate(points : Array[Vec]) -> (Curve, Array[Double]) raise {
  let n = points.length()
  guard n >= 2 else { fail("At least two samples required") }
  let times = [0.0]
  for i in 1..<n {
    let h = points[i].sub(points[i - 1]).length()
    guard h > 0 && h.is_finite() else { fail("Invalid chord") }
    times.push(times[i - 1] + h)
  }
  let ts = times.map(t => t / times[n - 1])
  let slopes = points.mapi((i, _) => {
    let a = (i - 1).max(0)
    let b = (i + 1).min(n - 1)
    points[b].sub(points[a]).scale(1 / (ts[b] - ts[a]))
  })
  let poles : Array[Pole] = [{ point: points[0], weight: 1, }]
  let knots = Array::make(4, 0.0)
  for i in 1..<n {
    let scale = (ts[i] - ts[i - 1]) / 3
    poles.push({
      point: points[i - 1].add(slopes[i - 1].scale(scale)),
      weight: 1,
    })
    poles.push({ point: points[i].sub(slopes[i].scale(scale)), weight: 1, })
    poles.push({ point: points[i], weight: 1, })
    knots.append(Array::make(3, ts[i]))
  }
  knots.push(1)
  (curve(basis(3, knots), poles), ts)
}
