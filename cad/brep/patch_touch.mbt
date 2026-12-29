///|
// The curve can be tangent to a patch even when the two sheets
// cross transversely. Solve the two tangential position equations
// and the normal component of the curve velocity. Check the omitted
// distance on the original patches before accepting the candidate.
fn stationary_crossing(
  a : @nurbs.Surface,
  b : @nurbs.Curve,
  start : Vec,
) -> Vec? {
  let mut p = start
  for _ in 0..<16 {
    let f = a.at(p.x, p.y)
    let e = b.at(p.z)
    let gap = e.point.sub(f.point)
    let n = f.du.cross(f.dv)
    guard n.length() > 1.0e-12 * f.du.length() * f.dv.length() &&
      crossing_step(f, n, gap) is Some(d) &&
      crossing_step(f, n, e.tangent) is Some(r) else {
      return None
    }
    let u = f.duu.scale(r.x).add(f.duv.scale(r.y))
    let w = f.duv.scale(r.x).add(f.dvv.scale(r.y))
    let velocity = n.dot(e.tangent)
    let curvature = n.dot(e.acceleration.sub(u.scale(r.x)).sub(w.scale(r.y)))
    guard curvature.abs() > 1.0e-12 * n.length() * e.tangent.length() else {
      return None
    }
    let dt = (n.dot(u.scale(d.x).add(w.scale(d.y))) - velocity) / curvature
    let step = v(d.x + dt * r.x, d.y + dt * r.y, dt)
    if step.length() < 1.0e-13 {
      guard gap.length() <= 1.0e-14 &&
        velocity.abs() <= 1.0e-13 * n.length() * e.tangent.length() else {
        return None
      }
      return Some(p)
    }
    fn limit(x : Double) {
      x.clamp(min=0, max=1)
    }
    p = v(limit(p.x + step.x), limit(p.y + step.y), limit(p.z + dt))
  }
  None
}

///|
priv struct PatchRange {
  lo : Double
  hi : Double
}

///|
fn PatchRange::times(a : PatchRange, b : PatchRange) -> PatchRange {
  let x = a.lo * b.lo
  let y = a.lo * b.hi
  let z = a.hi * b.lo
  let w = a.hi * b.hi
  { lo: x.min(y).min(z).min(w), hi: x.max(y).max(z).max(w), }
}

///|
// The axes are independent Bezier coordinates, with the last index
// varying fastest. j < 0 requests a first derivative.
fn patch_bounds(
  dims : Array[Int32],
  poles : Array[Vec],
) -> (Int32, Int32, Vec) -> PatchRange {
  let strides = Array::make(dims.length(), 1)
  for k = dims.length() - 2; k >= 0; k = k - 1 {
    strides[k] = strides[k + 1] * dims[k + 1]
  }
  fn bound(i : Int32, j : Int32, direction : Vec) -> PatchRange {
    let d = dims[i] - 1
    let e = if j < 0 { 1 } else if i == j { d - 1 } else { dims[j] - 1 }
    if e == 0 {
      return { lo: 0, hi: 0, }
    }
    let s = strides[i]
    let t = if j < 0 { 0 } else { strides[j] }
    let mut lo = 1.0e100
    let mut hi = -lo
    for k, p in poles {
      if k / s % dims[i] >= d || (j >= 0 && k / t % dims[j] >= e) {
        continue
      }
      let delta = poles[k + s].sub(p)
      let h = if j < 0 {
        delta
      } else {
        poles[k + s + t].sub(poles[k + t]).sub(delta)
      }
      let v = h.dot(direction) * (d * e).to_double()
      lo = lo.min(v)
      hi = hi.max(v)
    }
    { lo, hi, }
  }
  bound
}

///|
// H = Wpatch Wedge (patch - edge). Its tensor Bernstein poles are
// just the weighted pairwise differences. The displacement to any
// other root must be in the null space of the mean Jacobian along
// the connecting chord. Project onto two tangent axes and bound
// the three minors giving that direction. Along every admissible
// chord the normal component starts with zero value and slope.
// Strict one-sided curvature therefore excludes a second root.
fn isolated_patch_touch(
  a : @nurbs.Surface,
  b : @nurbs.Curve,
  n : Vec,
  axis : Vec,
) -> Bool {
  let dims = [a.net.length(), a.net[0].length(), b.poles.length()]
  let poles = []
  for row in a.net {
    for p in row {
      for q in b.poles {
        poles.push(p.point.sub(q.point).scale(p.weight * q.weight))
      }
    }
  }
  let bound = patch_bounds(dims, poles)
  let x = Array::makei(3, i => bound(i, -1, axis))
  let y = Array::makei(3, i => bound(i, -1, n.cross(axis)))
  let minors = Array::makei(3, k => {
    let i = (k + 1) % 3
    let j = (k + 2) % 3
    let a = x[i].times(y[j])
    let b = x[j].times(y[i])
    PatchRange::{ lo: a.lo - b.hi, hi: a.hi - b.lo, }
  })
  guard minors[2].lo > 0 || minors[2].hi < 0 else { return false }
  let mut lo = 0.0
  let mut hi = 0.0
  let mut magnitude = 0.0
  for i in 0..<3 {
    for j in i..<3 {
      let delta = bound(i, j, n).times(minors[i]).times(minors[j])
      let factor = if i == j { 1.0 } else { 2.0 }
      lo += delta.lo * factor
      hi += delta.hi * factor
      magnitude += delta.lo.abs().max(delta.hi.abs()) * factor
    }
  }
  lo > 1.0e-10 * magnitude || hi < -1.0e-10 * magnitude
}

///|
// Differentiate A(u,v) = B(s,r) twice with respect to s.
// The same nonsingular matrix gives the slope and acceleration.
fn PatchStation::acceleration(
  j : PatchStation,
  a : @nurbs.Surface,
  b : @nurbs.Surface,
) -> Vec raise {
  let f = a.at(j.p.x, j.p.y)
  let g = b.at(j.s, j.p.z)
  let t = j.slope
  let rhs = g.duu
    .add(g.duv.scale(2 * t.z))
    .add(g.dvv.scale(t.z * t.z))
    .sub(f.duu.scale(t.x * t.x))
    .sub(f.duv.scale(2 * t.x * t.y))
    .sub(f.dvv.scale(t.y * t.y))
  guard crossing_step(f, g.dv, rhs) is Some(d) else {
    fail("Singular patch turn")
  }
  d
}
