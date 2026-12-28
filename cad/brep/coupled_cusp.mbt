///|
// Coefficients of the signed homogeneous gap in increasing powers of v.
// One Bezier tile proposes a polynomial. Its blossom must agree with
// every original pole, even those across inserted knots.
priv struct GapPolynomial {
  cols : Array[Poly]
  tolerance : Double
}

///|
fn blossom_terms(b : @nurbs.Basis, i : Int32) -> Array[Double] {
  let sym = Array::make(b.degree + 1, 0.0)
  sym[0] = 1
  for k in 1..<=b.degree {
    for j = k; j >= 1; j = j - 1 {
      sym[j] += b.knots[i + k] * sym[j - 1]
    }
  }
  sym.mapi((j, x) => x / choose(b.degree, j))
}

///|
fn gap_polynomial(s : @nurbs.Surface) -> GapPolynomial? raise {
  fn widest(b : @nurbs.Basis) {
    let ts = b.breaks()
    let mut a = 0.0
    let mut len = 0.0
    let mut end = 0.0
    for i in 1..<ts.length() {
      if ts[i] - ts[i - 1] > len {
        a = ts[i - 1]
        end = ts[i]
        len = end - a
      }
    }
    (a, end, Poly([-a / len, 1 / len]))
  }
  let (u0, u1, x) = widest(s.u)
  let (v0, v1, y) = widest(s.v)
  let w = s.net[0][0].weight
  let tile = s.trim(u0, u1, v0, v1)
  let rows = tile.net.map(row => {
    power(row.map(p => p.point.z * (p.weight / w))).substitute(y)
  })
  let cols = Array::makei(s.v.degree + 1, j => {
    power(rows.map(r => r.0[j])).substitute(x)
  })
  let vs = Array::makei(s.net[0].length(), j => blossom_terms(s.v, j))
  let mut low = 1.0
  for i, row in s.net {
    let us = blossom_terms(s.u, i)
    let values = cols.map(p => {
      let mut z = 0.0
      for k, a in p.0 {
        z += a * us[k]
      }
      z
    })
    for j, p in row {
      let mut z = 0.0
      for k, a in values {
        z += vs[j][k] * a
      }
      guard (z * (w / p.weight) - p.point.z).abs() < 1.0e-12 else {
        return None
      }
      low = low.min(p.weight / w)
    }
  }
  Some({ cols, tolerance: low * 1.0e-12, })
}

///|
// Newton iteration on F_v and det(Hessian). At an ordinary cusp
// the gradient system itself has a singular Jacobian. This step
// only proposes the tip. The factor and sign checks decide acceptance.
fn GapPolynomial::candidate(g : GapPolynomial, start : Vec) -> Vec? {
  let mut u = start.x
  let mut y = start.y
  for _ in 0..<18 {
    fn jet(k : Int32) {
      Poly(
        g.cols.map(p => {
          let mut q = p
          for _ in 0..<k {
            q = q.diff()
          }
          q.value(u)
        }),
      )
    }
    let v1 = jet(0).diff()
    let v2 = v1.diff()
    let uv = jet(1).diff()
    let uu = jet(2)
    let a = uu.value(y)
    let b = uv.value(y)
    let c = v2.value(y)
    let j = uu.diff().value(y)
    let k = uv.diff().value(y)
    let p = jet(3).value(y) * c + a * k - 2 * b * j
    let q = j * c + a * v2.diff().value(y) - 2 * b * k
    let det = b * q - c * p
    guard det != 0 else { return None }
    let f = v1.value(y)
    let h = a * c - b * b
    let dx = (q * f - c * h) / det
    let dy = (b * h - p * f) / det
    u = (u - dx).clamp(min=0, max=1)
    y = (y - dy).clamp(min=0, max=1)
    if dx.abs() + dy.abs() < 1.0e-12 &&
      u > 0 &&
      u < 1 &&
      y > 0 &&
      y < 1 &&
      c != 0 {
      return Some(v(u, y, -b / c))
    }
  }
  None
}

///|
// Expand the polynomial in powers of w with v = centre(u) + w.
fn shift_columns(cols : Array[Poly], centre : Poly) -> Array[Poly] {
  let out = [cols[cols.length() - 1]]
  for i = cols.length() - 2; i >= 0; i = i - 1 {
    out.push(out[out.length() - 1])
    for j = out.length() - 2; j >= 1; j = j - 1 {
      out[j] = out[j].times(centre).plus(out[j - 1])
    }
    out[0] = out[0].times(centre).plus(cols[i])
  }
  out
}

///|
// Bound a polynomial on the whole chart and a thin collar around
// its v walls. The collar also encloses the root brackets at exits.
fn chart_lower_bound(cols : Array[Poly]) -> Double {
  let n = cols.fold(init=0, (n, p) => n.max(p.0.length()))
  let columns = cols.map(p => {
    Poly(p.0 + Array::make(n - p.0.length(), 0.0)).controls()
  })
  let net = Net::Net(
    Array::makei(n, i => {
      Poly(columns.map(c => c[i]))
      .substitute(Poly([-1.0e-6, 1.000002]))
      .controls()
    }),
  )
  fn bound(net : Net, depth : Int32) -> Double {
    let mut low = net.0[0][0]
    for row in net.0 {
      for x in row {
        low = low.min(x)
      }
    }
    if low > 0 || depth == 0 || net.0[0][0] <= 0 {
      return low
    }
    let halves = net.transpose().halves()
    bound(halves[0], depth - 1).min(bound(halves[1], depth - 1))
  }
  bound(net, 8)
}

///|
priv struct CoupledCusp {
  limit : Double
  contact : Int32
  tip : Vec
  centre : Poly
  direction : Double
  positive : Bool
  p : Poly
  q : Poly
  rest : Array[Poly]
  walls : Array[Poly]
}

///|
// In x = u-h and w = v-centre, write the normalized numerator as
// -d x³ P + x² Q w + w² R. On the inactive side completing the
// square excludes all roots. On the active side F(centre)<0 and
// w F_w - F = d x³ P + w²(R+w R_w)>0. Thus F/w increases on
// both sides of the centre. There is at most one root per arm.
fn GapPolynomial::recognise(
  g : GapPolynomial,
  tip : Vec,
  contact~ : Int32 = 0,
  window~ : (Double, Double) = (0, 1),
  ridge? : Poly,
) -> CoupledCusp? {
  let h = tip.x
  let centre = ridge.unwrap_or(Poly([tip.y - h * tip.z, tip.z]))
  guard centre.controls().all(y => y > 0 && y < 1) else { return None }
  let shifted = shift_columns(g.cols, centre)
  let sign = if shifted[2].value(h) > 0 { 1.0 } else { -1.0 }
  let cols = shifted.map(c => c.scale(sign))
  let f = cols[0].substitute(Poly([h, 1])).0
  let b = cols[1].substitute(Poly([h, 1])).0
  // In a two-sided contact F = -x^(2k) P + x^k Q w + w² R.
  // Check the cancelled coefficients before dividing by x.
  let touch = contact > 0
  let order = if touch { 2 * contact } else { 3 }
  let linear = if touch { contact } else { 2 }
  guard f.length() > order && b.length() >= linear else { return None }
  // Bound the dropped terms on the *actual* translated domain.
  // Use the furthest strip endpoint and |w| <= 1. The homogeneous
  // tolerance already accounts for the smallest weight.
  let radius = (h - window.0).max(window.1 - h)
  let mut residual = 0.0
  for i = order - 1; i >= 0; i = i - 1 {
    let constant = f[i].abs()
    let transverse = if i < linear { b[i].abs() } else { 0.0 }
    residual = radius * residual + constant + transverse
  }
  guard residual < g.tolerance else { return None }
  let direction = if f[order] < 0 { 1.0 } else { -1.0 }
  guard !touch || direction > 0 else { return None }
  let p = Poly(f[order:].to_owned()).scale(-direction)
  let q = Poly(b[linear:].to_owned())
  let rest = cols[2:].to_owned()
  let translated = centre.scale(-1)
  let low = chart_lower_bound(shift_columns(rest, translated))
  guard low > 0 &&
    chart_lower_bound(
      shift_columns(
        rest.mapi((i, a) => a.scale((i + 1).to_double())),
        translated,
      ),
    ) >
    0 else {
    return None
  }
  let left = if direction > 0 { -h } else { 1 - h }
  let domain = Poly([window.0 - h, window.1 - window.0])
  guard positive_controls(p.substitute(domain).controls(), 12) &&
    (
      touch ||
      positive_controls(
        p
        .scale(4 * low)
        .plus(q.square().times(Poly([0, direction])))
        .substitute(Poly([0, left]))
        .controls(),
        12,
      )
    ) else {
    return None
  }
  let walls = [g.cols[0], g.cols.fold(init=Poly([0.0]), (a, b) => a.plus(b))]
  Some({
    limit: window.1,
    contact,
    tip,
    centre,
    direction,
    positive: sign > 0,
    p,
    q,
    rest,
    walls,
  })
}

///|
fn coupled_cusp(s : @nurbs.Surface) -> CoupledCusp? raise {
  guard s.v.degree >= 3 && s.u.degree >= 2 && gap_polynomial(s) is Some(g) else {
    return None
  }
  for x in [0.5, 0.2, 0.8] {
    if g.candidate(v(x, 0.5, 0)) is Some(tip) && g.recognise(tip) is Some(c) {
      return Some(c)
    }
  }
  None
}

///|
// For a cusp put x=d t², w=t³ r. For two tangent branches use
// x=t, w=±t^k r. Removing the common power leaves a regular
// equation for the positive distance factor on both arms.
fn CoupledCusp::sample(c : CoupledCusp, t : Double, side : Double) -> Vec {
  let x = if side == 0 { c.direction * t * t } else { t }
  let u = c.tip.x + x
  let centre = c.centre.value(u)
  let mut factor = if side == 0 { t * t * t } else { side * t * t }
  for _ in 2..<c.contact {
    factor *= t
  }
  let p = c.p.value(x)
  let q = (if side == 0 { t } else { side }) * c.q.value(x)
  let coeff = Poly(c.rest.map(a => a.value(u)))
  if factor == 0 {
    let a = coeff.0[0]
    let rad = (q * q + 4 * a * p).sqrt()
    let r = if q > 0 { 2.0 * p / (q + rad) } else { (rad - q) / (2 * a) }
    return v(u, centre, r)
  }
  // Expand the local bracket only as far as the wall.
  let wall = if factor > 0 { (1.0 - centre) / factor } else { -centre / factor }
  let mut lo = 0.0
  let mut hi = wall.min(2 * (p / c.rest[0].value(c.tip.x)).sqrt())
  fn gap(r : Double) {
    r * (q + r * coeff.value(factor * r)) - p
  }
  while hi > 0 && hi < wall && gap(hi) < 0 {
    hi = (2.0 * hi).min(wall)
  }
  for _ in 0..<55 {
    let mid = (lo + hi) / 2
    if gap(mid) < 0 {
      lo = mid
    } else {
      hi = mid
    }
  }
  let r = (lo + hi) / 2
  v(u, centre + factor * r, r)
}

///|
// Enclose the root independently of the size of the physical gap.
// Check the signs on both sides of the interpolated r, then include
// the error in reconstructing the quintic v used by the kernel.
fn CoupledCusp::span(
  c : CoupledCusp,
  lo : Double,
  hi : Double,
  side~ : Double = 0,
  join~ : (Bool, Vec)? = None,
) -> Array[Vec]? {
  let dt = hi - lo
  let samples = Array::makei(6, i => {
    c.sample(if i == 5 { hi } else { lo + dt * i.to_double() / 5 }, side)
  })
  let row = bernstein_controls(samples)
  let t = Poly([lo, dt])
  let x = if side == 0 { t.square().scale(c.direction) } else { t }
  let u = x.plus(Poly([c.tip.x]))
  let factor = if side == 0 {
    t.square().times(t)
  } else {
    let mut z = t.square().scale(side)
    for _ in 2..<c.contact {
      z = z.times(t)
    }
    z
  }
  let centre = c.centre.substitute(u)
  let xs = u.0 + Array::make(6 - u.0.length(), 0.0)
  let us = Poly(xs).controls()
  for i, p in row {
    row[i] = v(us[i], p.y, p.z)
  }
  if lo == 0 || hi == 0 {
    let start = if lo == 0 { 0 } else { 5 }
    let step = if lo == 0 { 1 } else { -1 }
    // The first controls of a curved centre are its endpoint
    // Taylor coefficients in Bernstein form, not point samples.
    let baseline = Poly(centre.0 + Array::make(6 - centre.0.length(), 0.0)).controls()
    let jet = c.contact.max(2)
    for i in 0..<=jet {
      let k = start + step * i
      let a = if side != 0 {
        c.tip.x + step.to_double() * dt * i.to_double() / 5
      } else {
        c.tip.x + (if i == 2 { c.direction * dt * dt / 10 } else { 0.0 })
      }
      let displacement = if i == jet {
        let mut d = side * dt * dt
        for _ in 2..<jet {
          d *= step.to_double() * dt
        }
        d * row[start].z / choose(5, jet)
      } else {
        0.0
      }
      let y = if c.centre.0.length() > 2 {
        baseline[k]
      } else {
        c.centre.value(a)
      }
      row[k] = v(a, y + displacement, row[k].z)
    }
  }
  // A regular join between contact charts has one position and
  // one implicit slope. Include both in the whole-span bound.
  if join is Some((start, point)) {
    // A fourth-order tip and a regular end need seven poles.
    guard c.contact < 4 || (lo != 0 && hi != 0) else { return None }
    let i = if start { 0 } else { 5 }
    let j = if start { 1 } else { 4 }
    row[i] = v(point.x, point.y, row[i].z)
    row[j] = v(row[j].x, point.y + (row[j].x - point.x) * point.z, row[j].z)
  }
  let r = power(row.map(p => p.z))
  let y = power(row.map(p => p.y))
  let diff = y.plus(centre.scale(-1)).plus(factor.times(r).scale(-1))
  guard row.all(a => a.y >= -1.0e-7 && a.y <= 1.0000001) &&
    diff.controls().all(e => e.abs() < 5.0e-11) else {
    return None
  }
  let scale = lo.abs().max(hi.abs())
  let mut size = scale * scale
  for _ in 2..<(if side == 0 { 3 } else { c.contact }) {
    size *= scale
  }
  let delta = (4.0e-11 / size).min(1.0e-4)
  let p = c.p.substitute(x)
  let q = c.q.substitute(x).times(if side == 0 { t } else { Poly([side]) })
  let rest = c.rest.map(col => col.substitute(u))
  for sign in [-1.0, 1.0] {
    let side = r.plus(Poly([sign * delta]))
    guard side.controls().all(a => a > 0) else { return None }
    let w = factor.times(side)
    let a = rest.rev().fold(init=Poly([0.0]), (z, col) => z.times(w).plus(col))
    let bound = side.times(q.plus(side.times(a))).plus(p.scale(-1))
    guard bound.controls().all(z => z * sign > 0) else { return None }
  }
  Some(row.map(p => v(p.x, p.y, 0)))
}

///|
fn CoupledCusp::paths(
  c : CoupledCusp,
  gap : @nurbs.Surface,
) -> Array[@nurbs.Curve] raise {
  let limit = (if c.direction > 0 { 1.0 - c.tip.x } else { c.tip.x }).sqrt()
  let stops = [-limit, limit]
  for i, wall in c.walls {
    for u in wall.roots() {
      let x = c.direction * (u - c.tip.x)
      guard x > 0 else { continue }
      let t = if i == 0 { -x.sqrt() } else { x.sqrt() }
      if !stops.any(k => (k - t).abs() < 1.0e-12) {
        stops.push(t)
      }
    }
  }
  stops.sort()
  let paths = []
  for i in 1..<stops.length() {
    let a = stops[i - 1]
    let b = stops[i]
    let t = (a + b) / 2
    let u = c.tip.x + c.direction * t * t
    let side = if t < 0 { 0 } else { 1 }
    if (c.walls[side].value(u) > 0) == c.positive {
      let path = fit_quintics(a, b, (lo, hi) => c.span(lo, hi))
      guard lift_trim(gap, path).poles.all(p => p.point.z.abs() < EPS / 8) else {
        fail("Unresolved coupled trim")
      }
      paths.push(path)
    }
  }
  paths
}
