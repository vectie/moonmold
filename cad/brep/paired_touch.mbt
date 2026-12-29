///|
// Local coordinates are retained until both trim loops have been checked.
priv struct PairedTouch {
  left : Vec
  right : Vec
  hit : SheetTouch
}

///|
// A common point forces two tangential components of the homogeneous
// gap H = Wa Wb (A - B) to vanish. A chord to any other solution lies
// in the kernel of the mean 2x4 Jacobian on that chord. Bound a basis
// of that kernel by its minors. Strict definiteness of the remaining
// component's Hessian on this plane excludes a second root by Taylor's
// theorem, even if neither surface is convex on its own.
fn contact_side(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  n : Vec,
  axis : Vec,
) -> Vec? {
  let dims = [
    a.net.length(),
    a.net[0].length(),
    b.net.length(),
    b.net[0].length(),
  ]
  let poles = []
  for row in a.net {
    for p in row {
      for line in b.net {
        for q in line {
          poles.push(p.point.sub(q.point).scale(p.weight * q.weight))
        }
      }
    }
  }
  let bound = patch_bounds(dims, poles)
  let x = Array::makei(4, i => bound(i, -1, axis))
  let y = Array::makei(4, i => bound(i, -1, n.cross(axis)))
  fn minor(i : Int32, j : Int32) -> PatchRange {
    let u = x[i].times(y[j])
    let w = x[j].times(y[i])
    { lo: u.lo - w.hi, hi: u.hi - w.lo, }
  }
  let det = minor(0, 1)
  guard det.lo > 0 || det.hi < 0 else { return None }
  let zero = PatchRange::{ lo: 0, hi: 0, }
  let r = [minor(1, 2), minor(2, 0), det, zero]
  let s = [minor(1, 3), minor(3, 0), zero, det]
  let h = Array::makei(4, i => {
    Array::makei(4, j => bound(i.min(j), i.max(j), n))
  })
  fn form(u : Array[PatchRange], w : Array[PatchRange]) -> PatchRange {
    let mut lo = 0.0
    let mut hi = 0.0
    let mut scale = 0.0
    for i, p in u {
      for j, q in w {
        let z = h[i][j].times(p).times(q)
        lo += z.lo
        hi += z.hi
        scale += z.lo.abs().max(z.hi.abs())
      }
    }
    { lo: lo - 1.0e-10 * scale, hi: hi + 1.0e-10 * scale, }
  }
  let aa = form(r, r)
  let bb = form(s, s)
  let ab = form(r, s)
  let square = ab.lo.abs().max(ab.hi.abs())
  guard aa.times(bb).lo > square * square else { return None }
  Some(if aa.lo > 0 { n } else { n.scale(-1) })
}

///|
// Solve for coincidence in the tangent plane and for both derivatives
// of B to be tangent to A. Eliminate the first two unknowns using A's
// frame. The remaining 2x2 system is the difference of the two second
// fundamental forms, pulled back to B. Check the omitted normal gap
// independently so that a nearby minimum never becomes a crossing.
fn stationary_pair(a : WallCell, b : WallCell) -> PairedTouch? {
  let mut p = v(0.5, 0.5, 0)
  let mut q = p
  for _ in 0..<18 {
    let f = a.net.at(p.x, p.y)
    let g = b.net.at(q.x, q.y)
    let m = f.du.cross(f.dv)
    let k = g.du.cross(g.dv)
    guard m.length() > 1.0e-12 * f.du.length() * f.dv.length() &&
      k.length() > 1.0e-12 * g.du.length() * g.dv.length() else {
      return None
    }
    let n = m.scale(1 / m.length())
    let gap = g.point.sub(f.point)
    guard crossing_step(f, n, gap) is Some(d) &&
      crossing_step(f, n, g.du) is Some(r) &&
      crossing_step(f, n, g.dv) is Some(s) else {
      return None
    }
    fn form(x : Vec, y : Vec) {
      f.duu.dot(n) * x.x * y.x +
      f.duv.dot(n) * (x.x * y.y + x.y * y.x) +
      f.dvv.dot(n) * x.y * y.y
    }
    let h = g.duu.dot(n) - form(r, r)
    let l = g.dvv.dot(n) - form(s, s)
    let j = g.duv.dot(n) - form(r, s)
    let det = h * l - j * j
    guard det > 1.0e-12 * (h * l).abs() else { return None }
    let x = form(d, r) - n.dot(g.du)
    let y = form(d, s) - n.dot(g.dv)
    let ds = (l * x - j * y) / det
    let dt = (h * y - j * x) / det
    let du = d.x + r.x * ds + s.x * dt
    let dv = d.y + r.y * ds + s.y * dt
    if du.abs().max(dv.abs()).max(ds.abs()).max(dt.abs()) < 1.0e-10 &&
      gap.length() <= 1.0e-13 {
      guard n.cross(k).length() <= 1.0e-10 * k.length() &&
        contact_side(a.net, b.net, n, f.du.scale(1 / f.du.length()))
        is Some(normal) else {
        return None
      }
      fn uv(c : WallCell, t : Vec) {
        v(c.u0 + (c.u1 - c.u0) * t.x, c.v0 + (c.v1 - c.v0) * t.y, 0)
      }
      return Some({
        left: uv(a, p),
        right: uv(b, q),
        hit: { point: f.point, normal, },
      })
    }
    fn limit(t : Double) {
      t.clamp(min=0, max=1)
    }
    let next = v(limit(p.x + du), limit(p.y + dv), 0)
    let other = v(limit(q.x + ds), limit(q.y + dt), 0)
    if next == p && other == q {
      return None
    }
    p = next
    q = other
  }
  None
}

///|
fn TraceDomain::active_touch(f : TraceDomain, uv : Vec) -> Bool {
  if uv.x <= 0 || uv.x >= 1 || uv.y <= 0 || uv.y >= 1 {
    return false
  }
  for loop_ in f.loops {
    if loop_.name == "" {
      continue
    }
    let sides = loop_.edges.map(edge => Side::{
      curve: Rational(edge, 0, 1),
      sources: [],
    })
    if sides.any(e => e.curve.parameter(uv) is Some(_)) ||
      inside(sides, uv) != loop_.outer {
      return false
    }
  }
  true
}
