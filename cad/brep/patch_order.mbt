///|
// Substitution t = k*s/(1-s+k*s) multiplies the ith Bernstein
// weight by k^i. Choose k so the two ends have equal weight.
fn balanced_edge(c : @nurbs.Curve) -> (@nurbs.Curve, Double) raise {
  let n = c.basis.degree
  let k = @math.pow(c.poles[0].weight / c.poles[n].weight, 1.0 / n.to_double())
  guard k != 1 && k > 0 && k.is_finite() else { return (c, 1.0) }
  let row = c.poles.mapi((i, q) => {
    ..q,
    weight: q.weight * @math.pow(k, i.to_double()),
  })
  guard row.all(q => q.weight.is_finite() && q.weight > 0) else {
    return (c, 1.0)
  }
  (@nurbs.curve(c.basis, row), k)
}

///|
// Taylor coefficients at t of a vector-valued Bernstein polynomial.
// At level k of the de Casteljau triangle take the kth difference.
fn patch_taylor(points : Array[Vec], t : Double) -> Array[Vec] {
  let n = points.length() - 1
  let row = points.copy()
  let result = Array::make(n + 1, v(0, 0, 0))
  for k = n; k >= 0; k = k - 1 {
    let mut sum = v(0, 0, 0)
    for i in 0..<=k {
      let term = row[i].scale(choose(k, i))
      sum = if (k - i) % 2 == 0 { sum.add(term) } else { sum.sub(term) }
    }
    result[k] = sum.scale(choose(n, k))
    for i in 0..<k {
      row[i] = row[i].scale(1 - t).add(row[i + 1].scale(t))
    }
  }
  result
}

///|
// H(u,v,t) = (A(u,v) - B(t)) WA(u,v) WB(t), expanded in the
// three increments from p. Use h = 2(t - p.z) so each finite
// difference in the edge direction is divided by two. Otherwise
// converting the alternating Bernstein controls of (2t-1)^m puts
// an artificial factor 2^m into the highest coefficient.
priv struct PatchGap(Array[Array[Array[Vec]]])

///|
fn patch_gap(a : @nurbs.Surface, b : @nurbs.Curve, p : Vec) -> PatchGap {
  let t = a.net.map(row => {
    row.map(q => {
      let coeff = patch_taylor(
        b.poles.map(r => q.point.sub(r.point).scale(q.weight * r.weight)),
        p.z,
      )
      let mut scale = 1.0
      for k, c in coeff {
        coeff[k] = c.scale(scale)
        scale *= 0.5
      }
      coeff
    })
  })
  let cols = Array::makei(b.poles.length(), k => {
    let y = t.map(row => patch_taylor(row.map(values => values[k]), p.y))
    Array::makei(a.net[0].length(), j => patch_taylor(y.map(row => row[j]), p.x))
  })
  PatchGap(
    Array::makei(a.net.length(), i => {
      Array::makei(a.net[0].length(), j => cols.map(column => column[j][i]))
    }),
  )
}

///|
// Evaluate H(U(h), V(h), h). The last evaluation keeps every term,
// including powers above the order of contact, for the exclusion test.
fn PatchGap::substitute_path(
  g : PatchGap,
  u : Array[Double],
  w : Array[Double],
  last : Int32,
) -> Array[Vec] {
  fn step(a : Array[Vec], x : Array[Double], b : Array[Vec]) {
    let out = Array::make(last + 1, v(0, 0, 0))
    for i in 0..<b.length().min(last + 1) {
      out[i] = b[i]
    }
    for i in 1..<x.length().min(last + 1) {
      for j in 0..<a.length().min(last + 1 - i) {
        out[i + j] = out[i + j].add(a[j].scale(x[i]))
      }
    }
    out
  }
  let mut sum = []
  for i = g.0.length() - 1; i >= 0; i = i - 1 {
    let mut row = []
    for j = g.0[i].length() - 1; j >= 0; j = j - 1 {
      row = step(row, w, g.0[i][j])
    }
    sum = step(sum, u, row)
  }
  sum
}

///|
priv struct PatchOrder {
  p : Vec
  order : Int32
  gap : PatchGap
  u : Array[Double]
  w : Array[Double]
  residual : Array[Vec]
}

///|
// One series for all candidate orders at a seed. powers[i][j][k]
// is the coefficient of h^k in U(h)^i V(h)^j. Since U(0)=V(0)=0,
// products of degree two and up depend only on earlier coefficients.
priv struct PatchJet {
  p : Vec
  gap : PatchGap
  powers : Array[Array[Array[Double]]]
  normal : Array[Double]
  n : Vec
  dx : Vec
  dy : Vec
  size : Double
}

///|
fn patch_jet(a : @nurbs.Surface, b : @nurbs.Curve, p : Vec) -> PatchJet? {
  let gap = patch_gap(a, b, p)
  let x = gap.0[1][0][0]
  let y = gap.0[0][1][0]
  let cross = x.cross(y)
  guard cross.length() > 1.0e-10 * x.length() * y.length() else { return None }
  let n = cross.unit()
  Some({
    p,
    gap,
    powers: gap.0.map(row => row.map(_ => [0.0])),
    normal: [0.0],
    n,
    dx: y.cross(n).scale(1 / cross.length()),
    dy: n.cross(x).scale(1 / cross.length()),
    size: x.length() + y.length(),
  })
}

///|
fn PatchJet::advance(jet : PatchJet, order : Int32) -> Bool {
  let powers = jet.powers
  let u = powers[1][0]
  let w = powers[0][1]
  for k in u.length()..<=order {
    let mut c = jet.gap.0[0][0].get(k).unwrap_or(v(0, 0, 0))
    for i, row in jet.gap.0 {
      for j, terms in row {
        let degree = i + j
        if degree == 0 {
          continue
        }
        let product = powers[i][j]
        if degree > 1 {
          let mut x = 0.0
          if degree <= k {
            let (left, right) = if i > 0 {
              (u, powers[i - 1][j])
            } else {
              (w, powers[i][j - 1])
            }
            for l in 1..<=(k - degree + 1) {
              x += left[l] * right[k - l]
            }
          }
          product.push(x)
        }
        // The only missing products are the two linear terms
        // containing U[k] and V[k]. Solve for them below.
        let first = if degree == 1 { 1 } else { 0 }
        for t in first..<terms.length().min(k + 1) {
          c = c.add(terms[t].scale(product[k - t]))
        }
      }
    }
    let lead = jet.n.dot(c)
    guard lead.is_finite() else { return false }
    jet.normal.push(lead)
    u.push(-jet.dx.dot(c))
    w.push(-jet.dy.dot(c))
  }
  true
}

///|
// Splitting a large control net can lose precision before the local
// coordinates become small. Account for the original span in model
// space, with the same absolute ceiling and full homogeneous check.
fn PatchJet::contact(
  jet : PatchJet,
  a : @nurbs.Surface,
  b : @nurbs.Curve,
  order : Int32,
  source_span : Double,
) -> PatchOrder? {
  let p = jet.p
  let x = a.at(p.x, p.y).point
  let y = b.at(p.z).point
  let levels = (a.u.degree + a.v.degree + b.basis.degree).to_double()
  let roundoff = 2.22e-16 * levels * (x.length() + y.length()).max(source_span)
  guard x.sub(y).length() <= roundoff.clamp(min=1.0e-14, max=1.0e-12) else {
    return None
  }
  let u = jet.powers[1][0]
  let w = jet.powers[0][1]
  let degree = order * (a.u.degree + a.v.degree) + b.basis.degree
  let residual = jet.gap.substitute_path(u, w, degree)
  for k in 0..<order {
    guard residual[k].length() <= 1.0e-12 * jet.size else { return None }
  }
  Some({ p, order, gap: jet.gap, u: u.copy(), w: w.copy(), residual, })
}

///|
// A transverse end already determines the station. Solving again
// for a free edge parameter can move a flat turn into a neighbour.
// This is only a candidate until PatchOrder::isolated succeeds.
fn patch_endpoint(
  a : @nurbs.Surface,
  b : @nurbs.Curve,
  p : Vec,
  bound : Int32,
  source_span : Double,
) -> PatchOrder? {
  guard (p.z == 0 || p.z == 1) && patch_jet(a, b, p) is Some(jet) else {
    return None
  }
  for order in 1..<=bound {
    guard jet.advance(order) else { return None }
    if jet.normal[order].abs() <= 1.0e-12 * jet.size {
      continue
    }
    guard order >= 3 && jet.normal[order].abs() > 1.0e-10 * jet.size else {
      return None
    }
    return jet.contact(a, b, order, source_span)
  }
  None
}

///|
// Project the edge into the tangent plane and solve for the UV
// coefficients one order at a time. At an m-fold root the (m-1)st
// normal coefficient has a simple zero. Iterate on that equation
// and the two projected position equations, then check all lower
// coefficients on the original cell.
fn patch_order(
  a : @nurbs.Surface,
  b : @nurbs.Curve,
  initial : PatchJet,
  order : Int32,
  source_span : Double,
) -> PatchOrder? {
  let mut jet = initial
  for _ in 0..<12 {
    let p = jet.p
    let g = jet.gap
    let u = jet.powers[1][0]
    let w = jet.powers[0][1]
    let prev = jet.normal[order - 1]
    let lead = jet.normal[order]
    guard lead.abs() > 1.0e-10 * jet.size else { return None }
    // A contact can be an endpoint of a subpatch. Apply the actual
    // constrained step to the two surface parameters as well.
    let dh = (-prev / (order.to_double() * lead)).clamp(
      min=-2 * p.z,
      max=2 * (1 - p.z),
    )
    let d = g.0[0][0][0]
    let delta = v(
      dh * u[1] - jet.dx.dot(d),
      dh * w[1] - jet.dy.dot(d),
      dh * 0.5,
    )
    if delta.length() < 1.0e-13 {
      return jet.contact(a, b, order, source_span)
    }
    let next = p.add(delta)
    guard [next.x, next.y, next.z].all(t => {
      t.is_finite() && t >= -0.1 && t <= 1.1
    }) else {
      return None
    }
    let next = v(
      next.x.clamp(min=0, max=1),
      next.y.clamp(min=0, max=1),
      next.z.clamp(min=0, max=1),
    )
    guard patch_jet(a, b, next) is Some(updated) && updated.advance(order) else {
      return None
    }
    jet = updated
  }
  None
}

///|
// If H vanishes again, subtract H(U(h), V(h), h) = h^m Q(h).
// Two mean derivative columns times the UV error must cancel the
// third column Q times h^m. Bound the columns in the basis at the
// contact. Strict column dominance excludes every nonzero solution,
// including one at h = 0. The box includes the whole predictor arc.
fn PatchOrder::isolated(
  root : PatchOrder,
  cell : WallCell,
  lo : Double,
  hi : Double,
) -> Bool {
  let p = root.p
  let g = root.gap.0
  let r = 2.0 * (lo - p.z).abs().max((hi - p.z).abs())
  fn radius(c : Array[Double], a : Double, b : Double) {
    let mut m = 0.0
    for x in c.rev() {
      m = m * r + x.abs()
    }
    m.max(a.abs()).max(b.abs())
  }
  let u = radius(root.u, cell.u0 - p.x, cell.u1 - p.x)
  let w = radius(root.w, cell.v0 - p.y, cell.v1 - p.y)
  let x = g[1][0][0]
  let y = g[0][1][0]
  let z = root.residual[root.order]
  let det = x.cross(y).dot(z).abs()
  // Scale each column independently. Changing the edge parameter
  // scales the leading residual by the mth power of its speed.
  let dual = [
    y.cross(z).scale(x.length()),
    z.cross(x).scale(y.length()),
    x.cross(y).scale(z.length()),
  ]
  fn norm(d : Vec) {
    dual[0].dot(d).abs() + dual[1].dot(d).abs() + dual[2].dot(d).abs()
  }
  let mut q = 0.0
  for k = root.residual.length() - 1; k > root.order; k = k - 1 {
    q = (q + norm(root.residual[k])) * r
  }
  guard q < det * z.length() * 0.99 else { return false }
  let mut du = 0.0
  let mut dv = 0.0
  let mut up = 1.0
  for i, row in g {
    let mut wp = 1.0
    for j, terms in row {
      let mut sum = 0.0
      for k = terms.length() - 1; k >= 0; k = k - 1 {
        sum = sum * r
        if i + j + k > 1 {
          sum += norm(terms[k])
        }
      }
      if i > 0 {
        du += i.to_double() * up * (if j == 0 { 1.0 } else { wp * w }) * sum
      }
      if j > 0 {
        dv += j.to_double() * wp * (if i == 0 { 1.0 } else { up * u }) * sum
      }
      if j > 0 {
        wp *= w
      }
    }
    if i > 0 {
      up *= u
    }
  }
  du < det * x.length() * 0.99 && dv < det * y.length() * 0.99
}
