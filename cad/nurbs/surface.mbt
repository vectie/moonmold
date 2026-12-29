///|
/// Tensor product with control points indexed by [u][v].
#derive(Eq, Hash, FromJson, ToJson)
pub struct Surface {
  u : Basis
  v : Basis
  net : Array[Array[Pole]]
}

///|
pub fn Surface::validate(s : Surface) -> Unit raise {
  s.u.validate(s.net.length())
  for row in s.net {
    s.v.validate(row.length())
    guard row.all(p => p.valid()) else { fail("Invalid surface pole") }
  }
}

///|
pub fn surface(u : Basis, v : Basis, net : Array[Array[Pole]]) -> Surface raise {
  let s : Surface = { u, v, net: net.map(row => row.copy()), }
  s.validate()
  s
}

///|
pub struct Frame {
  point : Vec
  du : Vec
  dv : Vec
  duu : Vec
  duv : Vec
  dvv : Vec
}

///|
pub fn Frame::normal(f : Frame) -> Vec raise {
  let n = f.du.cross(f.dv)
  guard n.length() > 1.0e-14 else { fail("Singular surface point") }
  n.unit()
}

///|
/// Gaussian and signed mean curvature.
pub fn Frame::curvature(f : Frame) -> (Double, Double) raise {
  let n = f.normal()
  let e = f.du.dot(f.du)
  let g = f.dv.dot(f.dv)
  let m = f.du.dot(f.dv)
  let a = f.duu.dot(n)
  let b = f.duv.dot(n)
  let c = f.dvv.dot(n)
  let det = e * g - m * m
  guard det > 0 else { fail("Singular first fundamental form") }
  ((a * c - b * b) / det, (e * c + g * a - 2 * m * b) / (2 * det))
}

///|
fn Surface::jets(
  s : Surface,
  u : Double,
  t : Double,
  second : Bool,
  left_u~ : Bool = false,
  left_v~ : Bool = false,
) -> (Sum, Sum, Sum, Sum, Sum, Sum) {
  let x = s.u.jet(u.max(0).min(1), left=left_u)
  let y = s.v.jet(t.max(0).min(1), left=left_v)
  let a = sum()
  let b = sum()
  let c = sum()
  let d = sum()
  let e = sum()
  let f = sum()
  for i, ux in x.value {
    let row = s.net[x.start + i]
    for j, vy in y.value {
      let pole = row[y.start + j]
      a.add(pole, ux * vy)
      b.add(pole, x.first[i] * vy)
      c.add(pole, ux * y.first[j])
      if second {
        d.add(pole, x.second[i] * vy)
        e.add(pole, x.first[i] * y.first[j])
        f.add(pole, ux * y.second[j])
      }
    }
  }
  (a, b, c, d, e, f)
}

///|
/// Point and oriented differential area, without computing curvature.
///
/// ```mbt check
/// test {
///   let sample : (@nurbs.Surface, Double, Double) -> (@solid.Vec, @solid.Vec) = @nurbs.Surface::area_sample
///   ignore(sample)
/// }
/// ```
pub fn Surface::area_sample(s : Surface, u : Double, t : Double) -> (Vec, Vec) {
  let (a, b, c, _, _, _) = s.jets(u, t, false)
  let p = a.point()
  (p, b.derivative(p, a.w).cross(c.derivative(p, a.w)))
}

///|
pub fn Surface::at(s : Surface, u : Double, t : Double) -> Frame {
  s.one_sided(u, t, false, false)
}

///|
fn Surface::one_sided(
  s : Surface,
  u : Double,
  t : Double,
  left_u : Bool,
  left_v : Bool,
) -> Frame {
  let (a, b, c, d, e, f) = s.jets(u, t, true, left_u~, left_v~)
  let point = a.point()
  let du = b.derivative(point, a.w)
  let dv = c.derivative(point, a.w)
  let duu = d.derivative(point, a.w).sub(du.scale(2 * b.w / a.w))
  let duv = e
    .derivative(point, a.w)
    .sub(du.scale(c.w / a.w))
    .sub(dv.scale(b.w / a.w))
  let dvv = f.derivative(point, a.w).sub(dv.scale(2 * c.w / a.w))
  { point, du, dv, duu, duv, dvv, }
}

///|
pub fn Surface::transpose(s : Surface) -> Surface {
  {
    u: s.v,
    v: s.u,
    net: Array::makei(s.net[0].length(), j => s.net.map(row => row[j])),
  }
}

///|
pub fn Surface::placed(s : Surface, f : @solid.Frame) -> Surface {
  {
    ..s,
    net: s.net.map(row => row.map(p => { ..p, point: f.point(p.point), })),
  }
}

///|
/// Exact isoparametric curve with u fixed and v varying.
pub fn Surface::iso(s : Surface, t : Double) -> Curve {
  let b = s.u.jet(t.max(0).min(1))
  let poles = Array::makei(s.net[0].length(), j => {
    let a = sum()
    for i, x in b.value {
      a.add(s.net[b.start + i][j], x)
    }
    Pole::{ point: a.point(), weight: a.w, }
  })
  { basis: s.v, poles, }
}

///|
pub fn Surface::split(s : Surface, t : Double) -> (Surface, Surface) raise {
  let rows = s.transpose().net.map(row => curve(s.u, row).split(t))
  (
    surface(s.v, rows[0].0.basis, rows.map(r => r.0.poles)).transpose(),
    surface(s.v, rows[0].1.basis, rows.map(r => r.1.poles)).transpose(),
  )
}

///|
/// Closest candidate from the four boundaries and damped Gauss-Newton
/// iterations seeded in every knot cell. Verify distance for inversion.
pub fn Surface::project(s : Surface, p : Vec) -> (Double, Double) {
  let mut best = (0.0, 0.0)
  let mut distance = s.net[0][0].point.sub(p).length()
  fn consider(x : Double, y : Double) -> Unit {
    let d = s.at(x, y).point.sub(p).length()
    if d < distance {
      distance = d
      best = (x, y)
    }
  }
  let transposed = s.transpose()
  for t in [0.0, 1] {
    consider(t, s.iso(t).project(p))
    consider(transposed.iso(t).project(p), t)
  }
  fn improve(u : Double, v : Double) {
    let mut x = u
    let mut y = v
    for _ in 0..<32 {
      let f = s.at(x, y)
      let r = p.sub(f.point)
      let e = f.du.dot(f.du)
      let g = f.dv.dot(f.dv)
      let h = f.du.dot(f.dv)
      let det = e * g - h * h
      if det <= 1.0e-24 {
        break
      }
      let dx = (g * r.dot(f.du) - h * r.dot(f.dv)) / det
      let dy = (e * r.dot(f.dv) - h * r.dot(f.du)) / det
      if dx.abs() + dy.abs() < 1.0e-14 {
        break
      }
      let mut step = 1.0
      while step >= 1.0e-6 {
        let u = (x + step * dx).max(0).min(1)
        let t = (y + step * dy).max(0).min(1)
        if s.at(u, t).point.sub(p).length() < r.length() {
          x = u
          y = t
          break
        }
        step *= 0.5
      }
      if step < 1.0e-6 {
        break
      }
    }
    consider(x, y)
  }
  let a = s.u.breaks()
  let b = s.v.breaks()
  for i in 1..<a.length() {
    for j in 1..<b.length() {
      let u = (a[i - 1] + a[i]) / 2
      let v = (b[j - 1] + b[j]) / 2
      improve(u, v)
      // A single span can turn back on itself. Its centre can converge
      // to the wrong arm even for a point exactly on the other arm.
      // Retain the closest candidate across both sides of each turn.
      if distance > 1.0e-10 &&
        s.u.degree >= 2 &&
        s.at(a[i - 1], v).du.dot(s.at(a[i], v).du) < 0 {
        improve((u + a[i - 1]) / 2, v)
        improve((u + a[i]) / 2, v)
      }
      if distance > 1.0e-10 &&
        s.v.degree >= 2 &&
        s.at(u, b[j - 1]).dv.dot(s.at(u, b[j]).dv) < 0 {
        improve(u, (v + b[j - 1]) / 2)
        improve(u, (v + b[j]) / 2)
      }
    }
  }
  best
}
