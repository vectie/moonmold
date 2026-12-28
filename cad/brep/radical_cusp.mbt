///|
// Substitute one polynomial into another. Keep the degree for
// comparisons with elevated Bernstein control rows.
fn Poly::substitute(p : Poly, x : Poly) -> Poly {
  let mut q = Poly([p.0[p.0.length() - 1]])
  for i = p.0.length() - 2; i >= 0; i = i - 1 {
    q = q.times(x)
    q.0[0] += p.0[i]
  }
  q
}

///|
fn Poly::controls(p : Poly) -> Array[Double] {
  let n = p.0.length() - 1
  Array::makei(n + 1, i => {
    let mut y = 0.0
    for j in 0..<=i {
      y += p.0[j] * choose(i, j) / choose(n, j)
    }
    y
  })
}

///|
fn positive_controls(row : Array[Double], depth : Int32) -> Bool {
  if row.all(x => x > 0) {
    return true
  }
  if depth == 0 || row[0] <= 0 || row[row.length() - 1] <= 0 {
    return false
  }
  Net::Net([row]).halves().all(net => positive_controls(net.0[0], depth - 1))
}

///|
// Recover the global signed numerator Av²+2Bv+C. A temporary Bezier
// span proposes the polynomial. Evaluate its blossom at every original
// control address to rule out a hidden piece or higher v powers.
priv struct QuadraticGap {
  a : Poly
  b : Poly
  c : Poly
  min_weight : Double
  positive : Bool
}

///|
fn quadratic_gap(s : @nurbs.Surface) -> QuadraticGap? raise {
  guard s.v.degree >= 2 && s.u.degree >= 2 else { return None }
  let weight = s.net[0][0].weight

  let n = s.u.degree
  let rows = s.net.map(row => {
    fn z(i : Int32) {
      row[i].point.z * (row[i].weight / weight)
    }
    let c = z(0)
    let b = (z(1) - c) *
      s.v.degree.to_double() /
      (2 * s.v.knots[s.v.degree + 1])
    v(z(row.length() - 1) - 2 * b - c, b, c)
  })
  let factor = if rows[0].x > 0 { 1.0 } else { -1.0 }
  let spans = @nurbs.curve(
    s.u,
    rows.map(p => { point: p.scale(factor), weight: 1.0, }),
  ).spans(0, 1)
  let (lo, hi, span) = spans.fold(init=spans[0], (a, b) => {
    if a.1 - a.0 >= b.1 - b.0 {
      a
    } else {
      b
    }
  })
  let axis = Poly([-lo / (hi - lo), 1 / (hi - lo)])
  let a = power(span.map(p => p.point.x)).substitute(axis)
  let b = power(span.map(p => p.point.y)).substitute(axis)
  let c = power(span.map(p => p.point.z)).substitute(axis)
  guard positive_controls(a.controls(), 12) else { return None }
  let vs = Array::makei(s.net[0].length(), j => shifted_moments(s.v, j, 0))
  for i, row in s.net {
    let sym = Array::make(n + 1, 0.0)
    sym[0] = 1
    for k in 1..<=n {
      for j = k; j >= 1; j = j - 1 {
        sym[j] += s.u.knots[i + k] * sym[j - 1]
      }
    }
    fn blossom(q : Poly) {
      let mut value = 0.0
      for j in 0..<=n {
        value += q.0[j] * sym[j] / choose(n, j)
      }
      value
    }
    let x = blossom(a)
    let y = blossom(b)
    let z = blossom(c)
    for j, p in row {
      let (v1, v2, _) = vs[j]
      guard ((x * v2 + 2 * y * v1 + z) * factor * (weight / p.weight) -
        p.point.z).abs() <=
        1.0e-12 else {
        return None
      }
    }
  }
  let mut min_weight = 1.0
  for row in s.net {
    for p in row {
      min_weight = min_weight.min(p.weight / weight)
    }
  }
  Some({ a, b, c, min_weight, positive: factor > 0, })
}

///|
// B²-AC = (direction*(u-h))^m P(u). The remaining factor must
// stay strictly positive on the entire chart, including the side
// without real roots. This accounts for every real arm.
priv struct RadicalCusp {
  gap : QuadraticGap
  h : Double
  direction : Double
  m : Int32
  rest : Poly
}

///|
fn QuadraticGap::cusp(g : QuadraticGap) -> RadicalCusp? {
  let disc = g.b.square().plus(g.a.times(g.c).scale(-1))
  let limit = g.a.scale(1.0e-12 * g.min_weight)
  let mut deriv = disc
  let candidates = []
  for m in 1..<disc.0.length() {
    if m >= 3 && m % 2 == 1 {
      for h in deriv.roots() {
        if h > 0 && h < 1 && g.b.value(h) < 0 && g.b.value(h) + g.a.value(h) > 0 {
          candidates.push((h, m))
        }
      }
    }
    deriv = deriv.diff()
  }
  for (h, m) in candidates.rev() {
    let shift = disc.substitute(Poly([h, 1]))
    let error = Poly(shift.0[:m].to_owned()).substitute(Poly([-h, 1]))
    guard positive_controls(limit.plus(error).controls(), 12) &&
      positive_controls(limit.plus(error.scale(-1)).controls(), 12) else {
      continue
    }
    let direction = if shift.0[m] > 0 { 1.0 } else { -1.0 }
    let rest = Poly(shift.0[m:].to_owned())
      .substitute(Poly([-h, 1]))
      .scale(direction)
    if positive_controls(rest.controls(), 12) {
      return Some({ gap: g, h, direction, m, rest, })
    }
  }
  None
}

///|
// Replace u by h+direction*t². The two branches of the square root
// become one smooth path indexed by signed t. Fit the ordinate and
// separately enclose sqrt(P) so a tiny implicit residual at the tip
// cannot disguise a large error in the position of the seam.
fn RadicalCusp::span(c : RadicalCusp, lo : Double, hi : Double) -> Array[Vec]? {
  let t = Poly([lo, hi - lo])
  let u = t.square().scale(c.direction).plus(Poly([c.h]))
  let a = c.gap.a.substitute(u)
  let b = c.gap.b.substitute(u)
  let p = c.rest.substitute(u)
  let mut power_t = Poly([1.0])
  for _ in 0..<c.m {
    power_t = power_t.times(t)
  }
  let samples = Array::makei(6, i => {
    let x = i.to_double() / 5
    let r = p.value(x).max(0).sqrt()
    v(u.value(x), (power_t.value(x) * r - b.value(x)) / a.value(x), r)
  })
  let row = bernstein_controls(samples)
  // The first two derivatives at the tip are shared by both arms.
  let k = if lo == 0 { 0 } else if hi == 0 { 5 } else { -1 }
  if k >= 0 {
    let d = if k == 0 { 1 } else { -1 }
    let y = -c.gap.b.value(c.h) / c.gap.a.value(c.h)
    let slope = -(c.gap.b.diff().value(c.h) + y * c.gap.a.diff().value(c.h)) /
      c.gap.a.value(c.h)
    let z = c.direction * (hi - lo) * (hi - lo) / 10
    row[k] = v(c.h, y, row[k].z)
    row[k + d] = v(c.h, y, row[k + d].z)
    row[k + 2 * d] = v(c.h + z, y + slope * z, row[k + 2 * d].z)
  }
  fn low(values : Array[Double]) {
    values.fold(init=values[0], (a, b) => a.min(b))
  }
  fn high(q : Poly) {
    q.controls().fold(init=0.0, (a, b) => a.max(b.abs()))
  }
  let min_a = low(a.controls())
  let min_p = low(p.controls())
  let min_r = low(row.map(v => v.z))
  guard min_p > 0 && min_r > 0 && min_a > 0 else { return None }
  let r = power(row.map(v => v.z))
  let error = high(r.square().plus(p.scale(-1))) / (min_p.sqrt() + min_r)
  let residual = a
    .times(power(row.map(v => v.y)))
    .plus(b)
    .plus(power_t.times(r).scale(-1))
  guard high(residual) + high(power_t) * error < 1.0e-10 * min_a else {
    return None
  }
  Some(row.map(p => v(p.x, p.y, 0)))
}

///|
fn fit_quintics(
  a : Double,
  b : Double,
  fit : (Double, Double) -> Array[Vec]?,
  split~ : Double = 0,
) -> @nurbs.Curve raise {
  let knots = [0.0]
  let poles : Array[@nurbs.Pole] = []
  fn add(lo : Double, hi : Double, depth : Int32) -> Unit raise {
    if lo >= split || hi <= split {
      if fit(lo, hi) is Some(row) {
        for i, p in row {
          if i > 0 || poles.is_empty() {
            poles.push({ point: p, weight: 1.0, })
          }
        }
        knots.append(Array::make(5, (lo - a) / (b - a)))
        return
      }
    }
    guard depth > 0 else { fail("Cannot bound the fitted trim") }
    let mid = if lo < split && hi > split { split } else { (lo + hi) / 2 }
    add(lo, mid, depth - 1)
    add(mid, hi, depth - 1)
  }
  add(a, b, 14)
  knots.append(Array::make(6, 1.0))
  @nurbs.curve(@nurbs.basis(5, knots), poles)
}

///|
fn RadicalCusp::paths(
  c : RadicalCusp,
  gap : @nurbs.Surface,
) -> Array[@nurbs.Curve] raise {
  let g = c.gap
  let limit = (if c.direction > 0 { 1.0 - c.h } else { c.h }).sqrt()
  let stops = [-limit, limit]
  for (y, wall) in [(0.0, g.c), (1.0, g.c.plus(g.b.scale(2)).plus(g.a))] {
    for u in wall.roots() {
      let x = (u - c.h) * c.direction
      guard x > 0 else { continue }
      let t = if g.a.value(u) * y + g.b.value(u) > 0 {
        x.sqrt()
      } else {
        -x.sqrt()
      }
      if !stops.any(s => (s - t).abs() < 1.0e-12) {
        stops.push(t)
      }
    }
  }
  stops.sort()
  let paths = []
  for i in 1..<stops.length() {
    let t = (stops[i - 1] + stops[i]) / 2
    let u = c.h + c.direction * t * t
    let y = (
        @math.pow(t.abs(), c.m.to_double()) *
        (if t < 0 { -1.0 } else { 1.0 }) *
        c.rest.value(u).sqrt() -
        g.b.value(u)
      ) /
      g.a.value(u)
    if y > 0 && y < 1 {
      let path = fit_quintics(stops[i - 1], stops[i], (lo, hi) => c.span(lo, hi))
      guard lift_trim(gap, path).poles.all(p => p.point.z.abs() < EPS / 8) else {
        fail("Unresolved radical gap")
      }
      paths.push(path)
    }
  }
  paths
}
