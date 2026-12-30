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

///|
// When every second derivative vanishes, try a translated even
// homogeneous form H(u-x,v-y). Degree n-1 gives two linear equations
// for the centre. Check all lower and higher coefficients, including
// mixed terms. On the unit square in the infinity norm it suffices
// to check H(1,t) and H(t,1) for -1 <= t <= 1 by central symmetry.
fn homogeneous_extremum(s : @nurbs.Surface, sign : Double) -> Vec? raise {
  guard s.u.degree >= 4 && s.v.degree >= 4 && gap_polynomial(s) is Some(g) else {
    return None
  }
  for n = 4; n <= s.u.degree.min(s.v.degree); n = n + 2 {
    let edge = Array::makei(n + 1, j => g.cols[j].0[n - j])
    let a = n.to_double() * edge[0]
    let b = edge[1]
    let c = edge[n - 1]
    let d = n.to_double() * edge[n]
    let det = a * d - b * c
    if a * sign <= g.tolerance ||
      d * sign <= g.tolerance ||
      det.abs() <= g.tolerance * (a.abs() + d.abs()) {
      continue
    }
    let r = -g.cols[0].0[n - 1]
    let t = -g.cols[n - 1].0[0]
    let x = (r * d - t * b) / det
    let y = (a * t - c * r) / det
    if !(x >= 0 && x <= 1 && y >= 0 && y <= 1) {
      continue
    }
    let shifted = shift_columns(g.cols, Poly([y]))
    let mut residual = 0.0
    let mut tail = 0.0
    for j, q in shifted {
      for i, z in q.substitute(Poly([x, 1])).0 {
        if i + j < n {
          residual += z.abs() *
            @math.pow(x.max(1 - x), i.to_double()) *
            @math.pow(y.max(1 - y), j.to_double())
        } else if i + j == n {
          edge[j] = z
        } else {
          tail += z.abs()
        }
      }
    }
    if residual >= g.tolerance * 0.1 {
      continue
    }
    fn positive(h : Array[Double]) {
      let row = Poly(h).scale(sign).substitute(Poly([-1, 2])).controls()
      positive_controls(row.map(q => q - tail - g.tolerance), 12)
    }
    if positive(edge) && positive(edge.rev()) {
      return Some(v(x, y, 0))
    }
  }
  None
}
