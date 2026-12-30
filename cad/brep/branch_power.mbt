///|
// If a line of order m and a simple curve of degree n exhaust
// the field, a single n-fold contact has a geometric progression
// of Bernstein gaps. Infer it from the ends in the physical chart.
// Require the complete constant-gain product, to the precision
// observed in its leading transverse coefficient. This prevents
// erasing a resolved small clearance in a precise input.
fn contact_power(
  s : @nurbs.Surface,
  line : RootGraph,
  ends : RootGraph,
  r : Double,
  q : Double,
  projected~ : Bool = false,
  at_end~ : Bool = false,
) -> (RootGraph, RootGraph)? {
  let m = line.order
  // Differentiation in v consumes one copy of the repeated
  // line. The homogeneous image determinant has degree 3d-1.
  let n = if projected { (s.u.degree + 1) / 3 - 1 - m } else { s.u.degree - m }
  let degree = if projected { 3 * (m + 2) - 1 } else { m + 1 }
  guard (if at_end { n >= 2 } else { m >= 2 && n >= 3 }) &&
    s.v.degree == degree &&
    s.net.length() == s.u.degree + 1 &&
    s.net[0].length() == s.v.degree + 1 else {
    return None
  }
  let l = line.b[0]
  let h = line.b[1] / r
  let d = ends.b[0] - l
  let e = ends.b[1] / r - h
  if at_end {
    guard (d == 0) != (e == 0) else { return None }
  } else {
    guard d != 0 && e != 0 && (d * e < 0) == (n % 2 == 1) else { return None }
  }
  let raw = s.net.mapi((i, row) => {
    row.mapi((j, p) => {
      p.point.z *
      p.weight /
      (@math.pow(r, i.to_double()) * @math.pow(q, j.to_double()))
    })
  })
  let leading = if projected {
    [1.0]
  } else {
    raw.map(row => power(row).0[m + 1])
  }
  let scatter = leading.fold(init=0.0, (x, y) => x.max((y - leading[0]).abs()))
  // A product of d linear factors accumulates rounding at each
  // multiplication even when the leading coefficients happen to agree.
  let rounding = s.u.degree.to_double() *
    2.220446049250313e-16 *
    leading[0].abs()
  let tol = (scatter.max(rounding) / s.net[0][0].weight)
    .max(1.0e-14)
    .min(1.0e-12)
  // At a strip junction the knot fixes the contact location.
  // Only the opposite end of the gap has a nonzero ordinate.
  let params = if at_end {
    [l, h, d + e, leading[0]]
  } else {
    [l, h, d, -@math.pow((e / d).abs(), 1.0 / n.to_double()), leading[0]]
  }
  let size = params.length()
  fn tracks(p : Array[Double]) {
    let b = []
    let mut z = p[2]
    for i in 0..<=n {
      let gap = if at_end {
        if (d == 0 && i == n) || (e == 0 && i == 0) {
          p[2]
        } else {
          0.0
        }
      } else {
        z
      }
      b.push(p[0] + (p[1] - p[0]) * i.to_double() / n.to_double() + gap)
      if !at_end {
        z *= p[3]
      }
    }
    ([p[0], p[1]], b)
  }
  fn values(p : Array[Double]) {
    let (a, b) = tracks(p)
    let linear = Net::Net(a.map(v => [-v, 1 - v]))
    let mut product = Net::Net(b.map(v => [-v, 1 - v]))
    for _ in 0..<m {
      product = product.product(linear)
    }
    if projected {
      // Restore the two projective denominators and the final
      // degree elevation after removing r^i q^j from each pole.
      let u = bernstein_product(Array::make(s.u.degree - m - n, 1.0), [1, 1 / r])
      let v = bernstein_product(Array::make(s.v.degree - m - 1, 1.0), [1, 1 / q])
      product = product.product(Net(u.map(x => v.map(y => x * y))))
    }
    product.0.map(row => row.map(z => p[size - 1] * z))
  }
  // Rounding of a STEP writer affects both endpoints. One linear
  // correction from all the original ordinates shares that error
  // across the two line controls, gap, ratio and common gain.
  if projected {
    params[size - 1] = raw[0][0] / values(params)[0][0]
  }
  let base = values(params)
  let deltas = params.mapi((k, _) => {
    let next = params.copy()
    next[k] += 1.0e-6
    values(next)
  })
  let rows = Array::makei(size, _ => Array::make(size + 1, 0.0))
  for i, row in raw {
    for j, x in row {
      let ds = deltas.map(net => (net[i][j] - base[i][j]) * 1.0e6)
      for k, dx in ds {
        for t, dy in ds {
          rows[k][t] += dx * dy
        }
        rows[k][size] += dx * (x - base[i][j])
      }
    }
  }
  guard solve_branch_rows(rows) is Some(step) else { return None }
  let fit = params.mapi((i, x) => x + step[i])
  guard at_end || fit[3] < 0 else { return None }
  let (a, b) = tracks(fit)
  fn graph(ys : Array[Double], order : Int32) {
    let b = ys.mapi((i, z) => z * @math.pow(r, i.to_double()))
    let a = b.mapi((i, z) => q * @math.pow(r, i.to_double()) + (1 - q) * z)
    RootGraph::{ a, b, order, positive: true, }
  }
  guard (a + b).all(t => t > 0 && t < 1) else { return None }
  // The caller tests the complete original determinant with
  // its own positive longitudinal multiplier.
  if projected {
    return Some((graph(b, 1), graph(a, m)))
  }
  let product = values(fit)
  for i, row in raw {
    for j, x in row {
      guard (product[i][j] - x).abs() <= tol * s.net[0][0].weight else {
        return None
      }
    }
  }
  Some((graph(b, 1), graph(a, m)))
}
