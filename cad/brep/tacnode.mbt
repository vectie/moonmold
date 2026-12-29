///|
// On F_v=0, a contact with separation O(x^k) gives a ridge
// value vanishing to order 2k. Solve for its (2k-1)st derivative,
// whose zero is simple. Taylor coefficients through k of the
// stationary ordinate suffice: its error enters F quadratically.
fn GapPolynomial::touch_tip(g : GapPolynomial, seed : Vec, k : Int32) -> Vec? {
  let order = 2 * k
  let mut u = seed.x
  let mut y = seed.y
  let mut best = 1.0e-13
  let mut candidate = None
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
    if step.abs() < best && u > 0 && u < 1 && y > 0 && y < 1 {
      best = step.abs()
      candidate = Some(v(u, y, m))
      if best < 1.0e-14 {
        return candidate
      }
    }
    u = (u - step).clamp(min=0, max=1)
  }
  // Cancellation at a repeated root can keep the last few steps
  // oscillating. Return only a proposal for the full strip test.
  candidate
}

///|
// Interpolate the stationary ordinate with increasing degree.
// The samples only propose a centre. Require the full transverse
// derivative to vanish there, then test each strip independently.
fn GapPolynomial::curved_contacts(g : GapPolynomial) -> Array[CoupledCusp]? {
  let mut centre = Poly([0.0])
  let mut factor = Poly([1.0])
  for i, u in [0.0, 1, 0.5, 0.25, 0.75, 0.125] {
    let row = Poly(g.cols.map(p => p.value(u)))
    guard row.diff().roots() is [y] && y > 0 && y < 1 else { return None }
    centre = centre.plus(factor.scale((y - centre.value(u)) / factor.value(u)))
    factor = factor.times(Poly([-u, 1]))
    if i < 2 || centre.0[i].abs() <= 1.0e-13 {
      continue
    }
    let shifted = shift_columns(g.cols, centre)
    if shifted[1].controls().all(v => v.abs() <= g.tolerance) {
      return g.contacts(centre)
    }
  }
  None
}

///|
// A polynomial need only separate the two arms, even if the
// stationary ordinate is rational. Interpolate the position and
// slope at both ends. The resulting O(x²) displacement leaves
// the orders of the constant and linear terms eligible for the
// same strip proof. In particular a fit outside the arms fails P.
fn GapPolynomial::separator(
  g : GapPolynomial,
  a : Vec,
  b : Vec,
) -> Array[CoupledCusp]? {
  let dx = b.x - a.x
  guard dx.abs() > 1.0e-10 else { return None }
  let secant = (b.y - a.y) / dx
  let quadratic = (3.0 * secant - 2.0 * a.z - b.z) / dx
  let cubic = (a.z + b.z - 2.0 * secant) / (dx * dx)
  g.contacts(Poly([a.y, a.z, quadratic, cubic]).substitute(Poly([-a.x, 1])))
}

///|
// Zeros on the common centre propose a partition only. Each
// strip must prove its own factorization and positivity up to the
// shared endpoint. No zero may be skipped between certificates.
fn GapPolynomial::contacts(
  g : GapPolynomial,
  centre : Poly,
) -> Array[CoupledCusp]? {
  let roots = shift_columns(g.cols, centre)[0].roots()
  guard !roots.is_empty() && (roots.length() >= 2 || centre.0.length() > 2) else {
    return None
  }
  let contacts : Array[CoupledCusp] = []
  for i, h in roots {
    let a = if i == 0 { 0.0 } else { (roots[i - 1] + h) / 2 }
    let b = if i + 1 == roots.length() { 1.0 } else { (h + roots[i + 1]) / 2 }
    for k in 2..<=4 {
      if g.touch_tip(v(h, centre.value(h), 0), k) is Some(tip) &&
        tip.x > a &&
        tip.x < b &&
        (tip.y - centre.value(tip.x)).abs() < 1.0e-10 &&
        (tip.z - centre.diff().value(tip.x)).abs() < 1.0e-10 &&
        g.recognise(tip, contact=k, window=(a, b), ridge=centre) is Some(c) {
        contacts.push(c)
        break
      }
    }
    guard contacts.length() == i + 1 &&
      contacts[i].positive == contacts[0].positive else {
      return None
    }
  }
  Some(contacts)
}

///|
// Keep four directed half-edges at the double point. Each arm
// has w = side*|x|^k*r with r positive. F/w is strictly increasing
// on either side of the tangent, so the rim polynomial decides
// the complete set of intervals for that arm.
fn touch_paths(
  contacts : Array[CoupledCusp],
  gap : @nurbs.Surface,
) -> Array[@nurbs.Curve] raise {
  let paths = []
  let c = contacts[0]
  for i, wall in c.walls {
    let side = if i == 0 { -1.0 } else { 1.0 }
    let stops = [0.0, 1.0] + contacts.map(t => t.tip.x)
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
      let path = contact_arm(contacts, gap, a, b, side)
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
fn contact_arm(
  contacts : Array[CoupledCusp],
  gap : @nurbs.Surface,
  a : Double,
  b : Double,
  side : Double,
) -> @nurbs.Curve raise {
  fn sign(c : CoupledCusp, u : Double) {
    if c.contact % 2 == 1 && u <= c.tip.x {
      -side
    } else {
      side
    }
  }
  // The interval contains no contact in its interior. It can
  // cross at most one boundary between neighbouring charts.
  for i, c in contacts {
    let split = c.limit
    guard a < split else { continue }
    if b <= split {
      return fit_quintics(a - c.tip.x, b - c.tip.x, (lo, hi) => {
        c.span(lo, hi, side=sign(c, b))
      })
    }
    let next = contacts[i + 1]
    let y = c.sample(split - c.tip.x, side).y
    let jet = gap.at(split, y)
    guard jet.dv.z.abs() > EPS else { fail("Singular contact join") }
    let join = v(split, y, -jet.du.z / jet.dv.z)
    return fit_quintics(
      a,
      b,
      (lo, hi) => {
        let chart = if hi <= split { c } else { next }
        let seam = if lo == split || hi == split {
          Some((lo == split, join))
        } else {
          None
        }
        chart.span(
          lo - chart.tip.x,
          hi - chart.tip.x,
          side=sign(chart, hi),
          join=seam,
        )
      },
      split~,
    )
  }
  fail("Uncovered contact interval")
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
  straight : Bool
  departure : () -> Int32
  arm : (() -> Profile)?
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
  let dir = j.tangent.scale(if reverse { -1.0 / h } else { 1.0 / h })
  let axis = n.cross(dir)
  Some({
    straight: net.basis.degree == 1,
    curvature: if reverse {
      -k
    } else {
      k
    },
    departure: () => {
      guard net.spans(a, b) is [(_, _, row), ..] else { return 0 }
      departure_side(row, j.point, axis)
    },
    arm: Some(() => {
      let row = net.spans(a, b)[0].2
      Profile(
        row.map(p => {
          let d = p.point.sub(j.point)
          { ..p, point: v(d.dot(dir), d.dot(axis), 0), }
        }),
      )
    }),
  })
}

///|
fn Curve::section_bend(c : Curve, n : Vec, end : Bool) -> JunctionBend? {
  if c is Line(_, _) {
    return Some({ curvature: 0, straight: true, departure: () => 0, arm: None, })
  }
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
  // For a straight rim the side of the departing span determines
  // the order even when rounding perturbs its vanishing curvature.
  if x.straight || y.straight {
    let sign = if x.straight { -(y.departure)() } else { (x.departure)() }
    guard sign != 0 else { fail("Ambiguous straight contact") }
    return sign > 0
  }
  let delta = x.curvature - y.curvature
  if delta.abs() > 1.0e-9 * (1 + x.curvature.abs() + y.curvature.abs()) {
    return delta > 0
  }
  let first = (x.departure)()
  let second = (y.departure)()
  if first * second < 0 {
    return first > 0
  }
  // Equal curvature does not imply that the common tangent lies
  // between the arms. Compare both in their outgoing frames. A
  // gap separated from every chord on one arm fixes their order.
  if x.arm is Some(f) && y.arm is Some(g) {
    let a = f()
    let b = g()
    let gap = a.gap(b)
    if gap.search_by(p => p.x.abs().max(p.y.abs()) > 1.0e-12) is Some(i) &&
      i >= 3 &&
      gap[i].y.abs() > 1.0e-12 {
      let rest = gap[i:].to_owned()
      if a.separated(rest) || b.separated(rest) {
        return gap[i].y > 0
      }
    }
  }
  fail("Ambiguous tangent at contour junction")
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
