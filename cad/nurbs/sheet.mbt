///|
/// A ruled patch between rational curves. Align dissimilar bases
/// by degree elevation and knot insertion. The input
/// parameters remain the v coordinates of both boundaries.
pub fn ruled(a : Curve, b : Curve) -> Surface raise {
  bezier_rows([a, b])
}

///|
/// Build a Bézier surface in U from control curves in V. Preserve
/// each row's rational weights and its parameter under refinement.
///
/// ```mbt check
/// test {
///   let build : (Array[@nurbs.Curve]) -> @nurbs.Surface raise = @nurbs.bezier_rows
///   ignore(build)
/// }
/// ```
pub fn bezier_rows(rows : Array[Curve]) -> Surface raise {
  guard rows.length() >= 2 else { fail("Provide at least two control rows") }
  let net = if rows.all(c => c.basis == rows[0].basis) {
    rows
  } else {
    compatible(rows)
  }
  surface(bezier(net.length() - 1), net[0].basis, net.map(c => c.poles))
}

///|
fn Basis::greville(b : Basis, i : Int32) -> Double {
  let mut t = 0.0
  for k in 1..<=b.degree {
    t += b.knots[i + k]
  }
  t / b.degree.to_double()
}

///|
/// Transfinite Coons interpolation. Opposite sides run in the same
/// direction. Greville abscissae reproduce the affine blending factors
/// for compatible polynomial curves. Use Gordon blending otherwise.
pub fn fill(
  bottom : Curve,
  top : Curve,
  left : Curve,
  right : Curve,
) -> Surface raise {
  for c in [bottom, top, left, right] {
    c.validate()
  }
  guard bottom.basis == top.basis &&
    left.basis == right.basis &&
    [bottom, top, left, right].all(c => c.poles.all(p => p.weight == 1)) else {
    return network([0, 1], [left, right], [0, 1], [bottom, top])
  }
  let corners = [
    bottom.at(0).point,
    bottom.at(1).point,
    top.at(0).point,
    top.at(1).point,
  ]
  for
    i, p in [
      left.at(0).point,
      right.at(0).point,
      left.at(1).point,
      right.at(1).point,
    ] {
    guard corners[i].sub(p).length() < 1.0e-8 else { fail("Open patch corner") }
  }
  fn lerp(a : Vec, b : Vec, t : Double) -> Vec {
    a.scale(1 - t).add(b.scale(t))
  }
  let net = bottom.poles.mapi((i, b) => {
    let u = bottom.basis.greville(i)
    left.poles.mapi((j, l) => {
      let t = left.basis.greville(j)
      let bilinear = lerp(
        lerp(corners[0], corners[1], u),
        lerp(corners[2], corners[3], u),
        t,
      )
      let point = lerp(b.point, top.poles[i].point, t)
        .add(lerp(l.point, right.poles[j].point, u))
        .sub(bilinear)
      Pole::{ point, weight: 1, }
    })
  })
  surface(bottom.basis, left.basis, net)
}

///|
fn Surface::range(s : Surface, a : Double, b : Double) -> Surface raise {
  guard a >= 0 && b <= 1 && b > a else { fail("Invalid trim interval") }
  let head = if b == 1 { s } else { s.split(b).0 }
  if a == 0 {
    head
  } else {
    head.split(a / b).1
  }
}

///|
/// Trim an isoparametric rectangle, preserving the underlying surface.
pub fn Surface::trim(
  s : Surface,
  u0 : Double,
  u1 : Double,
  v0 : Double,
  v1 : Double,
) -> Surface raise {
  s.range(u0, u1).transpose().range(v0, v1).transpose()
}

///|
/// Extend the high-u boundary by a tangent strip. The returned patch
/// owns its own domain. Crossing the original seam retains the tangent.
pub fn Surface::tangent_strip(s : Surface, scale : Double) -> Surface raise {
  guard scale > 0 && scale.is_finite() else {
    fail("Positive extension required")
  }
  let k = s.net.length() - 1
  let step = scale * s.u.degree.to_double() / (1 - s.u.knots[k])
  let row = s.net[k]
  let far = row.mapi((i, p) => {
    let q = s.net[k - 1][i]
    guard p.weight == q.weight else { fail("Nonlinear cross-boundary weights") }
    { ..p, point: p.point.add(p.point.sub(q.point).scale(step)), }
  })
  surface(bezier(1), s.v, [row, far])
}

///|
/// Match position and the first cross-boundary derivative of a previous
/// sheet at the low-u end. Preserve the opposite boundary.
pub fn Surface::match_start(s : Surface, previous : Surface) -> Surface raise {
  guard s.net.length() >= 3 && previous.v == s.v else {
    fail("Insufficient matching rows")
  }
  let tangent = previous.tangent_strip(
    s.u.knots[s.u.degree + 1] / s.u.degree.to_double(),
  )
  let net = s.net.copy()
  net[0] = tangent.net[0]
  net[1] = tangent.net[1]
  surface(s.u, s.v, net)
}

///|
/// Exact normal offset for a planar net. Curved supports need an
/// explicit approximation tolerance or a dedicated parallel surface.
pub fn Surface::plane_offset(s : Surface, distance : Double) -> Surface raise {
  let f = s.at(0.5, 0.5)
  let n = f.normal()
  guard distance.is_finite() &&
    s.net.all(row => row.all(p => p.point.sub(f.point).dot(n).abs() < 1.0e-9)) else {
    fail("Expected a planar sheet")
  }
  s.placed(@solid.translation(n.scale(distance)))
}
