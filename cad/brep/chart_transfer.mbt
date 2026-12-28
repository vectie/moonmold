///|
// Tensor product of Bernstein polynomials. Convolve along the rows,
// then apply the product coefficients in the other direction.
fn Net::product(a : Net, b : Net) -> Net {
  let m = a.0.length() - 1
  let n = b.0.length() - 1
  let width = a.0[0].length() + b.0[0].length() - 1
  let rows = Array::makei(m + n + 1, _ => Array::make(width, 0.0))
  for i, x in a.0 {
    for j, y in b.0 {
      let scale = choose(m, i) * choose(n, j) / choose(m + n, i + j)
      for k, value in bernstein_product(x, y) {
        rows[i + j][k] += scale * value
      }
    }
  }
  Net(rows)
}

///|
// Homogeneous change of variables. Substituting (X/W,Y/W) into
// degree (m,n) multiplies the denominator by W^(m+n).
fn chart_terms(map : @nurbs.Surface, axis : Vec, degree : Int32) -> Array[Net] {
  fn powers(complement : Bool) {
    let net = Net::Net(
      map.net.map(row => {
        row.map(p => {
          let x = p.point.dot(axis)
          p.weight * (if complement { 1 - x } else { x })
        })
      }),
    )
    let out = [Net::Net([[1.0]])]
    for i in 0..<degree {
      out.push(out[i].product(net))
    }
    out
  }
  let x = powers(false)
  let y = powers(true)
  Array::makei(degree + 1, i => {
    let factor = choose(degree, i)
    let t = x[i].product(y[degree - i])
    Net(t.0.map(row => row.map(p => p * factor)))
  })
}

///|
fn lift_chart(s : @nurbs.Surface, map : @nurbs.Surface) -> @nurbs.Surface raise {
  let u = chart_terms(map, v(1, 0, 0), s.u.degree)
  let t = chart_terms(map, v(0, 1, 0), s.v.degree)
  let power = s.u.degree + s.v.degree
  let m = map.u.degree * power
  let n = map.v.degree * power
  let origin = s.net[0][0]
  let w = Array::makei(m + 1, _ => Array::make(n + 1, 0.0))
  let xyz = Array::makei(m + 1, _ => Array::make(n + 1, v(0, 0, 0)))
  for i, row in s.net {
    for j, p in row {
      let delta = p.point.sub(origin.point)
      let scale = p.weight / origin.weight
      for k, terms in u[i].product(t[j]).0 {
        for l, factor in terms {
          let r = scale * factor
          w[k][l] += r
          xyz[k][l] = xyz[k][l].add(delta.scale(r))
        }
      }
    }
  }
  @nurbs.surface(
    @nurbs.bezier(m),
    @nurbs.bezier(n),
    w.mapi((i, row) => {
      row.mapi((j, weight) => {
        guard weight > 0 && weight.is_finite() else {
          fail("Invalid chart weight")
        }
        { point: origin.point.add(xyz[i][j].scale(1 / weight)), weight, }
      })
    }),
  )
}

///|
// Project a grid only to propose a change of chart. Interpolate both
// coordinates together with their homogeneous denominator. Pin only
// exterior sides. A knot inside the patch can map to a curved path.
fn chart_candidate(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  degree : Int32,
  weighted : Bool,
  lo_u~ : Bool,
  hi_u~ : Bool,
  lo_v~ : Bool,
  hi_v~ : Bool,
) -> @nurbs.Surface raise {
  let exponent = 1.0 / (b.u.degree + b.v.degree).to_double()
  let values = Array::makei(degree + 1, i => {
    let u = i.to_double() / degree.to_double()
    let row = a.iso(u)
    uv_interpolant(
      Array::makei(degree + 1, j => {
        let t = j.to_double() / degree.to_double()
        let p = row.at(t).point
        let (x, y) = b.project(p)
        let r = if (lo_u && i == 0) || (hi_u && i == degree) { u } else { x }
        let s = if (lo_v && j == 0) || (hi_v && j == degree) { t } else { y }
        guard near(p, b.at(r, s).point) else { fail("Sheet misses chart") }
        let w = if weighted {
          @math.pow(path_weight(row, t) / path_weight(b.iso(r), s), exponent)
        } else {
          1.0
        }
        v(r, s, 1).scale(w)
      }),
    )
  })
  let basis = @nurbs.bezier(degree)
  let cols = Array::makei(degree + 1, j => {
    uv_interpolant(
      values.map(row => {
        let p = row[j]
        v(p.point.x, p.point.y, 1).scale(p.weight)
      }),
    )
  })
  let map = @nurbs.surface(basis, basis, cols).transpose()
  // Interpolation in homogeneous coordinates can round 1 away from
  // the side. The fit below must use the actual pinned coefficients.
  fn snap(t : Double) -> Double {
    if t >= -1.0e-11 && t <= 1 + 1.0e-11 {
      t.max(0).min(1)
    } else {
      t
    }
  }
  for i, row in map.net {
    for j, p in row {
      let x = if lo_u && i == 0 {
        0.0
      } else if hi_u && i == degree {
        1.0
      } else {
        snap(p.point.x)
      }
      let y = if lo_v && j == 0 {
        0.0
      } else if hi_v && j == degree {
        1.0
      } else {
        snap(p.point.y)
      }
      row[j] = { ..p, point: v(x, y, 0), }
    }
  }
  map
}

///|
// Use the same homogeneous seam on its two sides. For a whole chart
// the pinned exterior and positive Jacobians give degree one inside.
// For partial charts the caller checks the combined directed rim.
fn chart_grid(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  degree : Int32,
  weighted : Bool,
  tolerance : Double,
  whole : Bool,
) -> Bool raise {
  let us = a.u.breaks()
  let vs = a.v.breaks()
  let previous : Array[Array[@nurbs.Pole]] = []
  let up = v(0, 0, 1)
  for i in 1..<us.length() {
    let mut bottom = []
    for j in 1..<vs.length() {
      let cell = if us.length() == 2 && vs.length() == 2 {
        a
      } else {
        a.trim(us[i - 1], us[i], vs[j - 1], vs[j])
      }
      let map = chart_candidate(
        cell,
        b,
        degree,
        weighted,
        lo_u=whole && i == 1,
        hi_u=whole && i == us.length() - 1,
        lo_v=whole && j == 1,
        hi_v=whole && j == vs.length() - 1,
      )
      if i > 1 {
        map.net[0] = previous[j - 1]
      }
      if j > 1 {
        for k, row in map.net {
          row[0] = bottom[k]
        }
      }
      guard map.net.all(row => {
          row.all(p => {
            p.point.x >= 0 && p.point.x <= 1 && p.point.y >= 0 && p.point.y <= 1
          })
        }) &&
        map.at(0, 0).normal().dot(up) > 0 &&
        injective_projection(map, up) else {
        return false
      }
      // Reject a poor interpolant before multiplying high-degree nets.
      for t in [0.19, 0.71] {
        let q = map.at(t, 1 - t).point
        guard near(cell.at(t, 1 - t).point, b.at(q.x, q.y).point) else {
          return false
        }
      }
      let (x, y) = cell.aligned(lift_chart(b, map))
      guard fitted_patch(x, y, tolerance~) else { return false }
      if i == 1 {
        previous.push(map.net[degree])
      } else {
        previous[j - 1] = map.net[degree]
      }
      bottom = map.net.map(row => row[degree])
    }
  }
  true
}

///|
fn transferred_cell(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  tolerance : Double,
  whole~ : Bool = true,
) -> Bool {
  guard b.net.length() == b.u.degree + 1 && b.net[0].length() == b.v.degree + 1 else {
    return false
  }
  for x in [0.0, 1] {
    for y in [0.0, 1] {
      let p = a.at(x, y).point
      let (r, s) = if whole { (x, y) } else { b.project(p) }
      if !near(p, b.at(r, s).point) {
        return false
      }
    }
  }
  let power = b.u.degree + b.v.degree
  let rational = a.net.any(row => row.any(p => p.weight != a.net[0][0].weight))
  for degree in (if whole { [2, 3] } else { [1, 2, 3] }) {
    for weighted in [false, true] {
      if weighted &&
        (
          !rational ||
          a.u.degree < degree * power ||
          a.v.degree < degree * power
        ) {
        continue
      }
      if (chart_grid(a, b, degree, weighted, tolerance, whole) catch {
          _ => false
        }) {
        return true
      }
    }
  }
  false
}

///|
// Local unit intervals scale one-sided speeds by the original
// widths. This only proposes a domain for the full surface check.
fn chart_widths(paths : Array[@nurbs.Curve]) -> Array[Double] raise {
  let widths = [0.0]
  let mut h = 1.0
  let mut prior = 0.0
  for i, path in paths {
    if i > 0 {
      let tangent = path.at(0).tangent.length()
      guard prior > 0 && tangent > 0 else { fail("Stationary chart rim") }
      h *= tangent / prior
    }
    prior = path.at(1).tangent.length()
    widths.push(widths[i] + h)
  }
  let total = widths[widths.length() - 1]
  guard total > 0 && total.is_finite() else { fail("Unresolved chart width") }
  widths.map(t => t / total)
}

///|
// Extrapolate the widest piece to reduce roundoff. The returned
// index names its upper station.
fn chart_span(ts : Array[Double]) -> (Int32, Double, Double) {
  let mut k = 1
  for i in 2..<ts.length() {
    if ts[i] - ts[i - 1] > ts[k] - ts[k - 1] {
      k = i
    }
  }
  let start = ts[k - 1]
  let length = ts[k] - start
  (k, -start / length, (1 - start) / length)
}

///|
// A writer may insert knots on both sides of the comparison. Continue
// the widest span in homogeneous coordinates to propose a single net.
// The check against every original span below pays for this reduction.
fn chart_continuation(
  s : @nurbs.Surface,
  retime~ : Bool = false,
) -> @nurbs.Surface raise {
  if s.net[0].length() == s.v.degree + 1 {
    return s
  }
  let knots = s.v.breaks()
  let basis = @nurbs.bezier(s.v.degree)
  let ts = if retime {
    let pieces = s.iso(0).spans(0, 1)
    chart_widths(pieces.map(piece => @nurbs.curve(basis, piece.2)))
  } else {
    knots
  }
  let (k, lo, hi) = chart_span(ts)
  let rows = s.net.map(row => {
    let span = @nurbs.curve(s.v, row).spans(knots[k - 1], knots[k])[0].2
    @nurbs.curve(basis, span).spans(lo, hi)[0].2
  })
  @nurbs.surface(s.u, basis, rows)
}

///|
// Independently curved grids need not admit a low-degree substitution
// into each other. Prove both maps onto the same complete support.
fn common_chart_fit(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  tolerance : Double,
) -> Bool raise {
  let d = @nurbs.bezier(1)
  let corners = @nurbs.surface(
    d,
    d,
    [0.0, 1].map(u => [0.0, 1].map(t => { point: a.at(u, t).point, weight: 1, })),
  )
  fn fits(c : @nurbs.Surface) {
    transferred_cell(a, c, tolerance / 2) &&
    transferred_cell(b, c, tolerance / 2)
  }
  if fits(corners) {
    return true
  }
  for s in [a, b] {
    if s.net.length() == s.u.degree + 1 && s.net[0].length() == s.v.degree + 1 {
      continue
    }
    let c = try {
      let t = chart_continuation(s, retime=true)
      chart_continuation(t.transpose(), retime=true).transpose()
    } catch {
      _ => continue
    }
    if fits(c) {
      return true
    }
  }
  false
}

///|
// Pair stations on both opposing rims. Each rectangle must then
// cover its partner in full, including every interior seam.
fn chart_stations(a : @nurbs.Surface, b : @nurbs.Surface) -> Array[Double]? {
  let stops = b.v.breaks()
  let edge = a.iso(0)
  let result = [0.0]
  for i in 1..<(stops.length() - 1) {
    let t = stops[i]
    let p = b.at(0, t).point
    let u = recovery_station(edge, p)
    guard u > result[i - 1] &&
      u < 1 &&
      near(edge.at(u).point, p) &&
      near(a.at(1, u).point, b.at(1, t).point) else {
      return None
    }
    result.push(u)
  }
  result.push(1)
  Some(result)
}

///|
fn transferred_patch(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  tolerance : Double,
) -> Bool raise {
  if b.net.length() == b.u.degree + 1 && b.net[0].length() == b.v.degree + 1 {
    return transferred_cell(a, b, tolerance)
  }
  let continued = try {
    let c = chart_continuation(chart_continuation(b).transpose()).transpose()
    let (l, r) = b.aligned(c)
    fitted_patch(l, r, tolerance=tolerance / 4) &&
    transferred_cell(a, c, tolerance * 0.75)
  } catch {
    _ => false
  }
  if continued {
    return true
  }
  guard chart_stations(a, b) is Some(vs) &&
    chart_stations(a.transpose(), b.transpose()) is Some(us) else {
    return false
  }
  let xs = b.u.breaks()
  let ys = b.v.breaks()
  for i in 1..<us.length() {
    for j in 1..<vs.length() {
      let left = a.trim(us[i - 1], us[i], vs[j - 1], vs[j])
      let right = b.trim(xs[i - 1], xs[i], ys[j - 1], ys[j])
      let (l, r) = left.aligned(right)
      guard fitted_patch(l, r, tolerance~) ||
        transferred_cell(left, right, tolerance) else {
        return false
      }
    }
  }
  true
}
