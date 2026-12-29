///|
// A rank-one Hessian permits an isolated minimum or maximum when
// the gap along the stationary ridge vanishes to an even order.
// In x=u-h and w=v-centre the signed gap is
//    x^(2k) P + x^k w Q + w^2 R.
// Verify positive definiteness in (x^k,w) over the entire cell.
fn GapPolynomial::isolated_tip(
  g : GapPolynomial,
  tip : Vec,
  sign : Double,
  k : Int32,
) -> Bool {
  let h = tip.x
  let centre = Poly([tip.y - h * tip.z, tip.z])
  let shifted = shift_columns(g.cols, centre).map(c => c.scale(sign))
  let f = shifted[0].substitute(Poly([h, 1])).0
  let b = shifted[1].substitute(Poly([h, 1])).0
  guard f.length() > 2 * k && b.length() > k && f[2 * k] > g.tolerance else {
    return false
  }
  // Account for the full cell, including a sloped centre outside
  // the chart. The constant also passes the tighter physical test.
  let radius = h.max(1 - h)
  let limit = centre
    .controls()
    .fold(init=0.0, (a, y) => a.max(y.abs()).max((1.0 - y).abs()))
  let mut residual = 0.0
  for i = 2 * k - 1; i >= 0; i = i - 1 {
    residual = radius * residual +
      f[i].abs() +
      (if i < k { b[i].abs() * limit } else { 0.0 })
  }
  guard residual < g.tolerance && residual - f[0].abs() < g.tolerance * 0.01 else {
    return false
  }
  let rr = chart_lower_bound(
    shift_columns(shifted[2:].to_owned(), centre.scale(-1)),
  )
  guard rr > g.tolerance else { return false }
  let p = Poly(f[2 * k:].to_owned())
  let q = Poly(b[k:].to_owned())
  positive_controls(
    p
    .scale(4 * rr)
    .plus(q.square().scale(-1))
    .substitute(Poly([-h, 1]))
    .controls(),
    12,
  )
}

///|
// The stationary point may be on the divider of two cells. Test
// both walls explicitly. Interior candidates come from the same
// ridge derivatives used for two branches with equal tangents.
fn flat_extremum(s : @nurbs.Surface, sign : Double) -> Vec? raise {
  guard s.u.degree >= 2 && s.v.degree >= 2 && gap_polynomial(s) is Some(g) else {
    return None
  }
  for k in 2..<=4 {
    if 2 * k > s.u.degree + s.v.degree {
      break
    }
    for x in [0.0, 1, 0.5] {
      let row = Poly(g.cols.map(p => p.value(x)))
      for y in row.diff().roots() {
        let q = s.at(x, y)
        if q.dvv.z * sign <= g.tolerance {
          continue
        }
        let candidate = if q.point.z.abs() < g.tolerance &&
          q.du.z.abs() < g.tolerance {
          Some(v(x, y, -q.duv.z / q.dvv.z))
        } else if x == 0.5 {
          g.touch_tip(v(x, y, 0), k)
        } else {
          None
        }
        if candidate is Some(p) && g.isolated_tip(p, sign, k) {
          return Some(v(p.x, p.y, 0))
        }
      }
    }
  }
  None
}
