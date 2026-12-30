///|
// Product coefficients in the Bernstein basis on [0,1].
fn bernstein_product(a : Array[Double], b : Array[Double]) -> Array[Double] {
  let m = a.length() - 1
  let n = b.length() - 1
  let x = a.mapi((i, c) => c * choose(m, i))
  let y = b.mapi((i, c) => c * choose(n, i))
  Array::makei(m + n + 1, k => {
    let mut value = 0.0
    for i in (k - n).max(0)..<=k.min(m) {
      value += x[i] * y[k - i]
    }
    value / choose(m + n, k)
  })
}

///|
// Matrices take the original poles to a common homogeneous basis.
// The running coordinate in the first chart is X/W. For a degree m
// polynomial in the other chart use C(m,j) X^j (W-X)^(m-j).
// Multiply each original rational numerator by W^(m-1).
priv struct ChartMap {
  source : Array[Array[Double]]
  target : Array[Array[Double]]
  weights : Array[Double]
}

///|
fn chart_map(
  row : Array[@nurbs.Pole],
  origin : Vec,
  axis : Vec,
  m : Int32,
) -> ChartMap? {
  let coord = row.map(p => p.point.sub(origin).dot(axis))
  guard coord[0].abs() < 1.0e-13 &&
    (coord[row.length() - 1] - 1).abs() < 1.0e-13 else {
    return None
  }
  for j in 1..<row.length() {
    if coord[j] <= coord[j - 1] {
      return None
    }
  }
  coord[0] = 0
  coord[row.length() - 1] = 1
  Some(chart_substitution(row, coord, m))
}

///|
// Algebraic substitution only. Surface pullback requires the ordered
// chart checked above. For a projected profile the curve extrema
// already establish monotonicity, even if its control polygon turns.
fn chart_substitution(
  row : Array[@nurbs.Pole],
  coord : Array[Double],
  m : Int32,
) -> ChartMap {
  let w = row.map(p => p.weight / row[0].weight)
  let x = w.mapi((i, c) => c * coord[i])
  let y = w.mapi((i, c) => c * (1 - coord[i]))
  fn powers(p : Array[Double]) -> Array[Array[Double]] {
    let r = [[1.0]]
    for i in 0..<m {
      r.push(bernstein_product(r[i], p))
    }
    r
  }
  let ws = powers(w)
  let xs = powers(x)
  let ys = powers(y)
  let source = w.mapi((i, _) => {
    bernstein_product(w.mapi((j, c) => if i == j { c } else { 0.0 }), ws[m - 1])
  })
  let target = Array::makei(m + 1, j => {
    let factor = choose(m, j)
    bernstein_product(xs[j], ys[m - j]).map(c => c * factor)
  })
  fn rows(cols : Array[Array[Double]]) -> Array[Array[Double]] {
    ws[m].mapi((i, s) => cols.map(col => col[i] / s))
  }
  { source: rows(source), target: rows(target), weights: ws[m], }
}

///|
// Reparameterize the affine projection of b to match a separable,
// strictly monotone rational projection of a. Both supports retain
// their exact point sets. These temporary nets only drive tracing.
fn pull_chart(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  axis : Vec,
  rescale~ : Bool = false,
) -> (@nurbs.Surface, @nurbs.Surface)? raise {
  for s in [a, b] {
    if s.net.length() != s.u.degree + 1 || s.net[0].length() != s.v.degree + 1 {
      return None
    }
  }
  let m = b.u.degree
  let n = b.v.degree
  let corner = b.net[0][0]
  let o = corner.point
  let dx = b.net[m][0].point.sub(o)
  let dy = b.net[0][n].point.sub(o)
  let det = dx.cross(dy).dot(axis)
  guard det.abs() > 1.0e-10 * dx.length() * dy.length() else { return None }
  let x = dy.cross(axis).scale(1 / det)
  let y = axis.cross(dx).scale(1 / det)
  // Weights C*k^i*l^j on a Bernstein net apply two fractional
  // linear changes of parameter. The polynomial net with the same
  // poles has exactly the same point set, including all four rims.
  let k = if rescale { b.net[1][0].weight / corner.weight } else { 1.0 }
  let l = if rescale { b.net[0][1].weight / corner.weight } else { 1.0 }
  let mut row_weight = corner.weight
  for i, row in b.net {
    let mut weight = row_weight
    for j, p in row {
      let d = p.point.sub(o)
      if (p.weight - weight).abs() > 1.0e-13 * p.weight ||
        (d.dot(x) - i.to_double() / m.to_double()).abs() > 1.0e-13 ||
        (d.dot(y) - j.to_double() / n.to_double()).abs() > 1.0e-13 {
        return None
      }
      weight *= l
    }
    row_weight *= k
  }
  for row in a.net {
    for j, p in row {
      let w = row[0].weight * a.net[0][j].weight / a.net[0][0].weight
      if (w - p.weight).abs() > 1.0e-13 * w ||
        p.point.sub(row[0].point).dot(x).abs() > 1.0e-13 ||
        p.point.sub(a.net[0][j].point).dot(y).abs() > 1.0e-13 {
        return None
      }
    }
  }
  guard chart_map(a.transpose().net[0], o, x, m) is Some(u) &&
    chart_map(a.net[0], o, y, n) is Some(t) else {
    return None
  }
  let bu = @nurbs.bezier(u.weights.length() - 1)
  let bv = @nurbs.bezier(t.weights.length() - 1)
  fn combine(
    s : @nurbs.Surface,
    rows : Array[Array[Double]],
    cols : Array[Array[Double]],
  ) -> @nurbs.Surface raise {
    let along = s.net.map(row => {
      cols.map(c => {
        let mut sum = v(0, 0, 0)
        for j, z in c {
          sum = sum.add(row[j].point.scale(z))
        }
        sum
      })
    })
    @nurbs.surface(
      bu,
      bv,
      rows.mapi((i, r) => {
        cols.mapi((j, _) => {
          let mut p = v(0, 0, 0)
          for k, z in r {
            p = p.add(along[k][j].scale(z))
          }
          { point: p, weight: u.weights[i] * t.weights[j], }
        })
      }),
    )
  }
  let s = combine(a, u.source, t.source)
  let q = combine(b, u.target, t.target)
  if matching_projection(s, q, axis) {
    Some((s, q))
  } else {
    None
  }
}

///|
fn shared_chart(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  axis : Vec,
) -> SectionField? raise {
  // A full-multiplicity knot joins independent Bezier spans.
  // Rescaling their parameter intervals leaves all poles unchanged.
  fn compatible(x : @nurbs.Basis, y : @nurbs.Basis) {
    if x == y {
      return true
    }
    guard x.degree == y.degree && x.knots.length() == y.knots.length() else {
      return false
    }
    let spans = x.breaks().length()
    x.degree * spans + 2 == x.knots.length() && y.breaks().length() == spans
  }
  if (a.u != b.u || a.v != b.v) &&
    compatible(a.u, b.u) &&
    compatible(a.v, b.v) &&
    matching_projection(a, b, axis) {
    return Some({
      net: a,
      other: Spline(@nurbs.surface(a.u, a.v, b.net)),
      axis,
      common: true,
    })
  }
  let (left, right) = a.aligned(b)
  let (x, y) = if matching_projection(left, right, axis) {
    (left, right)
  } else if pull_chart(a, b, axis) is Some(pair) {
    pair
  } else if pull_chart(b, a, axis) is Some((q, p)) {
    (p, q)
  } else if pull_chart(a, b, axis, rescale=true) is Some(pair) {
    pair
  } else if pull_chart(b, a, axis, rescale=true) is Some((q, p)) {
    (p, q)
  } else {
    return None
  }
  Some({ net: x, other: Spline(y), axis, common: true, })
}
