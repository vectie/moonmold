///|
// On F_v=0, a contact with separation O(x^k) gives a ridge
// value vanishing to order 2k. Solve for its (2k-1)st derivative,
// whose zero is simple. Taylor coefficients through k of the
// stationary ordinate suffice: its error enters F quadratically.
fn GapPolynomial::touch_tip(g : GapPolynomial, seed : Vec, k : Int32) -> Vec? {
  let order = 2 * k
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
    let cols = g.cols.map(p => p.substitute(Poly([u, 1])))
    let ridge = Array::make(k + 1, 0.0)
    ridge[0] = y
    fn coefficient(n : Int32, derivative : Bool) {
      // Horner composition truncated after the requested term.
      let series = Array::make(n + 1, 0.0)
      let stop = if derivative { 1 } else { 0 }
      for i = cols.length() - 1; i >= stop; i = i - 1 {
        let scale = if derivative { i.to_double() } else { 1.0 }
        for j = n; j >= 0; j = j - 1 {
          let mut a = scale * cols[i].0.get(j).unwrap_or(0.0)
          for r in 0..<=j.min(k) {
            a += ridge[r] * series[j - r]
          }
          series[j] = a
        }
      }
      series[n]
    }
    for i in 1..<=k {
      ridge[i] = -coefficient(i, true) / c
    }
    let m = ridge[1]
    let lead = coefficient(order, false)
    guard lead.abs() > g.tolerance else { return None }
    let step = coefficient(order - 1, false) / (order.to_double() * lead)
    // Resolve the tip more tightly than the coefficient tolerance.
    // Stopping one Newton update early can put the two end jets
    // on different spans of a knot inserted at the contact.
    if step.abs() < 1.0e-14 && u > 0 && u < 1 && y > 0 && y < 1 {
      return Some(v(u, y, m))
    }
    u = (u - step).clamp(min=0, max=1)
  }
  None
}

///|
// Keep four directed half-edges at the double point. Each arm
// has w = side*|x|^k*r with r positive. F/w is strictly increasing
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
      // For odd order, x^k reverses sign on the left arm.
      let sign = if c.contact % 2 == 1 && b <= c.tip.x { -side } else { side }
      let path = fit_quintics(a - c.tip.x, b - c.tip.x, (lo, hi) => {
        c.span(lo, hi, side=sign)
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
// For equal curvature use a separating tangent, with no choice
// of sampling distance. Positive Bernstein weights make every
// interior point lie strictly on the side of the nonzero poles.
// Permit roundoff only in the initial collinear run.
fn departure_side(row : Array[@nurbs.Pole], origin : Vec, axis : Vec) -> Int32 {
  let mut side = 0
  for p in row {
    let d = p.point.sub(origin).dot(axis)
    if side == 0 && d.abs() <= 1.0e-13 * (1 + origin.length()) {
      continue
    }
    let sign = if d > 0 { 1 } else if d < 0 { -1 } else { 0 }
    if side != 0 && sign * side < 0 {
      return 0
    }
    if sign != 0 {
      side = sign
    }
  }
  side
}

///|
priv struct JunctionBend {
  curvature : Double
  departure : () -> Int32
}

///|
// At distance d along an outgoing branch its polar angle is
// tangent_angle + signed_curvature*d/2 + O(d²). This orders
// regular arms independently of the curve parameter speed.
fn junction_bend(
  net : @nurbs.Curve,
  n : Vec,
  a : Double,
  b : Double,
) -> JunctionBend? {
  let j = net.at(a)
  let reverse = a > b
  let h = j.tangent.length()
  guard h > EPS else { return None }
  let k = j.tangent.cross(j.acceleration).dot(n) / (h * h * h)
  Some({
    curvature: if reverse {
      -k
    } else {
      k
    },
    departure: () => {
      let axis = n
        .cross(j.tangent)
        .scale(if reverse { -1.0 / h } else { 1.0 / h })
      guard net.spans(a, b) is [(_, _, row), ..] else { return 0 }
      departure_side(row, j.point, axis)
    },
  })
}

///|
fn Curve::section_bend(c : Curve, n : Vec, end : Bool) -> JunctionBend? {
  guard c is Rational(net, a, b) else { return None }
  if end {
    junction_bend(net, n, b, a)
  } else {
    junction_bend(net, n, a, b)
  }
}

///|
fn greater_bend(a : JunctionBend?, b : JunctionBend?) -> Bool raise {
  guard a is Some(x) && b is Some(y) else { fail("Missing regular tangent") }
  let delta = x.curvature - y.curvature
  if delta.abs() > 1.0e-9 * (1 + x.curvature.abs() + y.curvature.abs()) {
    return delta > 0
  }
  let first = (x.departure)()
  let second = (y.departure)()
  guard first * second < 0 else {
    fail("Ambiguous tangent at contour junction")
  }
  first > 0
}

///|
fn clockwise_before(
  back : Vec,
  forward : Vec,
  n : Vec,
  origin : JunctionBend?,
  bend : JunctionBend?,
  best : (Double, JunctionBend?),
) -> (Double, JunctionBend?)? raise {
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
