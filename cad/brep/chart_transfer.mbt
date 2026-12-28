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
// coordinates together with their homogeneous denominator. Pin each
// boundary to the corresponding side of the unit square.
fn chart_candidate(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  degree : Int32,
  weighted : Bool,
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
        let r = if i == 0 || i == degree { u } else { x }
        let s = if j == 0 || j == degree { t } else { y }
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
  @nurbs.surface(basis, basis, cols).transpose()
}

///|
// A positive determinant everywhere and fixed oriented sides give a
// one-to-one map onto the entire rectangle. Lifting that map lets the
// ordinary control bounds check every point, including between probes.
fn transferred_cell(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  tolerance : Double,
) -> Bool raise {
  guard b.net.length() == b.u.degree + 1 && b.net[0].length() == b.v.degree + 1 else {
    return false
  }
  for x in [0.0, 1] {
    for y in [0.0, 1] {
      if !near(a.at(x, y).point, b.at(x, y).point) {
        return false
      }
    }
  }
  let power = b.u.degree + b.v.degree
  let rational = a.net.any(row => row.any(p => p.weight != a.net[0][0].weight))
  for degree in [2, 3] {
    for weighted in [false, true] {
      if weighted &&
        (
          !rational ||
          a.u.degree < degree * power ||
          a.v.degree < degree * power
        ) {
        continue
      }
      let map = chart_candidate(a, b, degree, weighted) catch { _ => continue }
      guard map.net.all(row => {
          row.all(p => {
            p.point.x >= 0 && p.point.x <= 1 && p.point.y >= 0 && p.point.y <= 1
          })
        }) &&
        injective_projection(map, v(0, 0, 1)) else {
        continue
      }
      // Reject a poor interpolant before multiplying high-degree nets.
      if ![0.19, 0.71].all(t => {
          let q = map.at(t, 1 - t).point
          near(a.at(t, 1 - t).point, b.at(q.x, q.y).point)
        }) {
        continue
      }
      let lifted = lift_chart(b, map) catch { _ => continue }
      let (x, y) = a.aligned(lifted)
      if fitted_patch(x, y, tolerance~) {
        return true
      }
    }
  }
  false
}

///|
// A writer may insert knots on both sides of the comparison. Continue
// the widest span in homogeneous coordinates to propose a single net.
// The check against every original span below pays for this reduction.
fn chart_continuation(s : @nurbs.Surface) -> @nurbs.Surface raise {
  if s.net[0].length() == s.v.degree + 1 {
    return s
  }
  let ts = s.v.breaks()
  let mut k = 1
  for i in 2..<ts.length() {
    if ts[i] - ts[i - 1] > ts[k] - ts[k - 1] {
      k = i
    }
  }
  let start = ts[k - 1]
  let length = ts[k] - start
  let basis = @nurbs.bezier(s.v.degree)
  let rows = s.net.map(row => {
    let span = @nurbs.curve(s.v, row).spans(start, ts[k])[0].2
    @nurbs.curve(basis, span).spans(-start / length, (1 - start) / length)[0].2
  })
  @nurbs.surface(s.u, basis, rows)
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
fn transferred_patch(a : @nurbs.Surface, b : @nurbs.Surface) -> Bool raise {
  if b.net.length() == b.u.degree + 1 && b.net[0].length() == b.v.degree + 1 {
    return transferred_cell(a, b, EPS)
  }
  let continued = try {
    let c = chart_continuation(chart_continuation(b).transpose()).transpose()
    let (l, r) = b.aligned(c)
    fitted_patch(l, r, tolerance=EPS / 4) && transferred_cell(a, c, EPS * 0.75)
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
      guard fitted_patch(l, r) || transferred_cell(left, right, EPS) else {
        return false
      }
    }
  }
  true
}
