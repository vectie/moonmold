///|
// A p-curve has homogeneous coordinates (U,V,W). In a knot cell
// [a,b], substitute (U-aW)/(b-a) and (bW-U)/(b-a) directly into
// the Bernstein basis. This keeps circular and oblique trims rational.
fn along_trim(
  poles : Array[@nurbs.Pole],
  axis : Vec,
  a : Double,
  b : Double,
  degree : Int32,
) -> Array[Array[Double]] {
  let t = poles.map(p => (p.point.dot(axis) - a) / (b - a))
  fn powers(base : Array[Double]) -> Array[Array[Double]] {
    let out = [[1.0]]
    for i in 0..<degree {
      out.push(bernstein_product(out[i], base))
    }
    out
  }
  let x = powers(poles.mapi((i, p) => t[i] * p.weight))
  let y = powers(poles.mapi((i, p) => (1 - t[i]) * p.weight))
  Array::makei(degree + 1, i => {
    let k = choose(degree, i)
    bernstein_product(x[i], y[degree - i]).map(a => a * k)
  })
}

///|
fn trim_stations(
  c : Curve,
  axis : Vec,
  knots : Array[Double],
) -> Array[Double] raise {
  let ts = c.extrema(axis)
  let result = []
  for i, t in ts {
    let x = c.at(t).dot(axis)
    guard x >= -1.0e-12 && x <= 1 + 1.0e-12 else {
      fail("Trim leaves the sheet parameter domain")
    }
    if i == 0 {
      continue
    }
    let last = ts[i - 1]
    let y = c.at(last).dot(axis)
    for j in 1..<(knots.length() - 1) {
      let k = knots[j]
      if (x - k).abs() < 1.0e-12 {
        result.push(t)
      } else if (y - k).abs() > 1.0e-12 && (x - k) * (y - k) < 0 {
        result.push(c.root(last, t, axis, k))
      }
    }
  }
  result
}

///|
fn trim_cell(knots : Array[Double], x : Double) -> (Double, Double) {
  for i in 1..<knots.length() {
    if x <= knots[i] {
      return (knots[i - 1], knots[i])
    }
  }
  (knots[knots.length() - 2], 1)
}

///|
// Do not turn knot crossings into new topological corners. Each
// Bezier piece has the same parameter as the corresponding UV span.
fn lift_trim(s : @nurbs.Surface, uv : @nurbs.Curve) -> @nurbs.Curve raise {
  let c = Curve::Rational(uv, 0, 1)
  let x = v(1, 0, 0)
  let y = v(0, 1, 0)
  let us = s.u.breaks()
  let vs = s.v.breaks()
  let ts = uv.basis.breaks() + trim_stations(c, x, us) + trim_stations(c, y, vs)
  ts.sort()
  let degree = uv.basis.degree * (s.u.degree + s.v.degree)
  let knots = Array::make(degree + 1, 0.0)
  let out : Array[@nurbs.Pole] = []
  let mut start = 0.0
  for stop in ts {
    if (stop <= start + 1.0e-12 && stop < 1) || stop <= start {
      continue
    }
    let mid = c.at((start + stop) / 2)
    let (u, r) = trim_cell(us, mid.x)
    let (w, t) = trim_cell(vs, mid.y)
    let tile = s.trim(u, r, w, t)
    guard uv.spans(start, stop) is [(_, _, row)] &&
      tile.net.length() == s.u.degree + 1 &&
      tile.net[0].length() == s.v.degree + 1 else {
      fail("Cannot isolate a sheet trim at a knot")
    }
    let a = along_trim(row, x, u, r, s.u.degree)
    let b = along_trim(row, y, w, t, s.v.degree)
    let numerators = Array::make(degree + 1, v(0, 0, 0))
    let weights = Array::make(degree + 1, 0.0)
    for i, line in tile.net {
      for j, p in line {
        for k, f in bernstein_product(a[i], b[j]) {
          let q = p.weight * f
          weights[k] += q
          numerators[k] = numerators[k].add(p.point.scale(q))
        }
      }
    }
    for k, d in weights {
      guard d > 0 else { fail("Unresolved weight on a trimmed sheet") }
      let p = numerators[k].scale(1 / d)
      if k == 0 && !out.is_empty() {
        guard near(p, out[out.length() - 1].point) else {
          fail("Discontinuous lifted trim")
        }
      } else {
        out.push({ point: p, weight: d, })
      }
    }
    knots.append(Array::make(degree, stop))
    start = stop
  }
  knots.push(1)
  @nurbs.curve(@nurbs.basis(degree, knots), out)
}
