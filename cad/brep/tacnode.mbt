///|
// At a tacnode the two regular curves have a common tangent.
// Along the ridge F_v=0 the value of F vanishes through order
// three. Its third derivative has a simple zero even when the
// gradient and the Hessian determinant both have repeated roots.
fn GapPolynomial::touch_tip(g : GapPolynomial, seed : Vec) -> Vec? {
  let mut u = seed.x
  let mut y = seed.y
  for _ in 0..<16 {
    let row = Poly(g.cols.map(p => p.value(u)))
    let roots = row.diff().roots()
    guard !roots.is_empty() else { return None }
    y = roots.fold(init=roots[0], (a, b) => {
      if (a - y).abs() < (b - y).abs() {
        a
      } else {
        b
      }
    })
    let c = row.diff().diff().value(y)
    guard c.abs() > g.tolerance else { return None }
    fn partial(i : Int32, j : Int32) {
      let mut p = Poly(
        g.cols.map(col => {
          let mut q = col
          for _ in 0..<i {
            if q.0.length() <= 1 {
              return 0.0
            }
            q = q.diff()
          }
          q.value(u)
        }),
      )
      for _ in 0..<j {
        if p.0.length() <= 1 {
          return 0.0
        }
        p = p.diff()
      }
      p.value(y)
    }
    let m = -partial(1, 1) / c
    let a = partial(2, 1)
    let b = partial(1, 2)
    let d = partial(0, 3)
    let third = partial(3, 0) + m * (3 * a + m * (3 * b + m * d))
    let cross = a + m * (2 * b + m * d)
    let fourth = partial(4, 0) +
      m *
      (
        4 * partial(3, 1) +
        m * (6 * partial(2, 2) + m * (4 * partial(1, 3) + m * partial(0, 4)))
      ) -
      3 * cross * cross / c
    guard fourth.abs() > g.tolerance else { return None }
    let step = third / fourth
    if step.abs() < 1.0e-12 && u > 0 && u < 1 && y > 0 && y < 1 {
      return Some(v(u, y, m))
    }
    u = (u - step).clamp(min=0, max=1)
  }
  None
}

///|
// Keep four directed half-edges at the double point. Each arm
// has w = side*x²*r with r positive. F/w is strictly increasing
// on either side of the tangent, so the rim polynomial decides
// the complete set of intervals for that arm.
fn CoupledCusp::touch_paths(
  c : CoupledCusp,
  gap : @nurbs.Surface,
) -> Array[@nurbs.Curve] raise {
  let paths = []
  for i, wall in c.walls {
    let side = if i == 0 { -1.0 } else { 1.0 }
    let stops = [0.0, c.tip.x, 1.0]
    for u in wall.roots() {
      if !stops.any(x => (x - u).abs() < 1.0e-12) {
        stops.push(u)
      }
    }
    stops.sort()
    for j in 1..<stops.length() {
      let a = stops[j - 1]
      let b = stops[j]
      guard (wall.value((a + b) / 2) > 0) == c.positive else { continue }
      let path = fit_quintics(a - c.tip.x, b - c.tip.x, (lo, hi) => {
        c.span(lo, hi, side~)
      })
      guard lift_trim(gap, path).poles.all(p => p.point.z.abs() < EPS / 8) else {
        fail("Unresolved tangential trim")
      }
      paths.push(
        if c.positive == (side > 0) {
          path
        } else {
          reversed_uv(path)
        },
      )
    }
  }
  paths
}

///|
// At distance d along an outgoing branch its polar angle is
// tangent_angle + signed_curvature*d/2 + O(d²). This orders
// regular arms independently of the curve parameter speed.
fn junction_bend(j : @nurbs.Jet, n : Vec, reverse : Bool) -> Double? {
  let h = j.tangent.length()
  guard h > EPS else { return None }
  let k = j.tangent.cross(j.acceleration).dot(n) / (h * h * h)
  Some(if reverse { -k } else { k })
}

///|
fn Curve::section_bend(c : Curve, n : Vec, end : Bool) -> Double? {
  guard c is Rational(net, a, b) else { return None }
  junction_bend(net.at(if end { b } else { a }), n, end == (b > a))
}

///|
fn greater_bend(a : Double?, b : Double?) -> Bool raise {
  guard a is Some(x) &&
    b is Some(y) &&
    (x - y).abs() > 1.0e-9 * (1 + x.abs() + y.abs()) else {
    fail("Ambiguous tangent at contour junction")
  }
  x > y
}

///|
fn clockwise_before(
  back : Vec,
  forward : Vec,
  n : Vec,
  origin : Double?,
  bend : Double?,
  best : (Double, Double?),
) -> (Double, Double?)? raise {
  let a = @math.atan2(forward.cross(back).dot(n), forward.dot(back))
  let angle = if a.abs() <= 1.0e-10 {
    if greater_bend(origin, bend) {
      0.0
    } else {
      2 * @math.PI
    }
  } else if a < 0 {
    a + 2 * @math.PI
  } else {
    a
  }
  let precedes = if (angle - best.0).abs() <= 1.0e-10 {
    greater_bend(bend, best.1)
  } else {
    angle < best.0
  }
  if precedes {
    Some((angle, bend))
  } else {
    None
  }
}
