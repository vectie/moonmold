///|
// The blossom of (x - h)^r at a control address is the average
// product over r distinct local knots. This also handles refinement
// and degree elevation without fitting samples.
fn shifted_moments(
  b : @nurbs.Basis,
  i : Int32,
  h : Double,
) -> (Double, Double, Double) {
  let mut a = 0.0
  let mut q = 0.0
  let mut c = 0.0
  for j in 1..<=b.degree {
    let x = b.knots[i + j] - h
    c += q * x
    q += a * x
    a += x
  }
  (
    a / b.degree.to_double(),
    q / choose(b.degree, 2),
    if b.degree >= 3 {
      c / choose(b.degree, 3)
    } else {
      0.0
    },
  )
}

///|
// Recover an ordinary cusp from a signed homogeneous plane gap
// A [(v - f(u))² - k (u - h)³], where f is affine. The two end
// rows determine a candidate. Check every coefficient before
// concluding that both real branches and no other roots are present.
fn cusp_path(s : @nurbs.Surface) -> (@nurbs.Curve, Bool)? raise {
  guard s.u.degree >= 3 && s.v.degree >= 2 else { return None }
  let m = s.net.length() - 1
  let n = s.net[0].length() - 1
  let w = s.net[0][0].weight
  fn z(i : Int32, j : Int32) {
    let p = s.net[i][j]
    p.point.z * (p.weight / w)
  }
  let dv = s.v.knots[s.v.degree + 1] / s.v.degree.to_double()
  let a = z(0, n) - z(0, 0) - (z(0, 1) - z(0, 0)) / dv
  guard a.abs() > 1.0e-12 else { return None }
  fn center(i : Int32) {
    (1.0 - (z(i, n) - z(i, 0)) / a) / 2
  }
  let b = center(0)
  let slope = center(m) - b
  let left = b * b - z(0, 0) / a
  let right = center(m) * center(m) - z(m, 0) / a
  guard left * right < 0 else { return None }
  let h = 1.0 / (1.0 + @math.pow((right / left).abs(), 1.0 / 3))
  let y = b + slope * h
  guard h > 0 && h < 1 && y > 0 && y < 1 else { return None }
  let d = if right > 0 { 1.0 - h } else { -h }
  let k = if h < 0.5 {
    right / ((1.0 - h) * (1.0 - h) * (1.0 - h))
  } else {
    -left / (h * h * h)
  }
  let vs = Array::makei(n + 1, j => shifted_moments(s.v, j, y))
  for i, row in s.net {
    let (u, u2, u3) = shifted_moments(s.u, i, h)
    for j, p in row {
      let (t, t2, _) = vs[j]
      let expected = a *
        (t2 - 2.0 * slope * u * t + slope * slope * u2 - k * u3)
      guard (expected * (w / p.weight) - p.point.z).abs() <= 1.0e-12 else {
        return None
      }
    }
  }
  // t in [-1,1] gives u=h+d t² and v=f(u)+width t³.
  // (gap_v, -gap_u) agrees with the path when A*d > 0.
  let width = (if right > 0 { right } else { left }).sqrt()
  let path = @nurbs.curve(
    @nurbs.bezier(3),
    [1.0, -1.0 / 3, -1.0 / 3, 1].mapi((i, t2) => {
      let u = h + d * t2
      let t3 = if i % 2 == 0 { -1.0 } else { 1.0 }
      { point: v(u, b + slope * u + width * t3, 0), weight: 1, }
    }),
  )
  Some((path, a * d > 0))
}
