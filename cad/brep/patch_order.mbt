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
// three increments from p. All degrees belong to the source patches.
priv struct PatchGap(Array[Array[Array[Vec]]])

///|
fn patch_gap(a : @nurbs.Surface, b : @nurbs.Curve, p : Vec) -> PatchGap {
  let t = a.net.map(row => {
    row.map(q => {
      patch_taylor(
        b.poles.map(r => q.point.sub(r.point).scale(q.weight * r.weight)),
        p.z,
      )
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
// Project the edge into the tangent plane and solve for the UV
// coefficients one order at a time. At an m-fold root the (m-1)st
// normal coefficient has a simple zero. Iterate on that equation
// and the two projected position equations, then check all lower
// coefficients on the original cell.
fn patch_order(
  a : @nurbs.Surface,
  b : @nurbs.Curve,
  initial : Vec,
  order : Int32,
) -> PatchOrder? {
  let mut p = initial
  for _ in 0..<12 {
    let g = patch_gap(a, b, p)
    let x = g.0[1][0][0]
    let y = g.0[0][1][0]
    let cross = x.cross(y)
    guard cross.length() > 1.0e-10 * x.length() * y.length() else {
      return None
    }
    let n = cross.unit()
    let dx = y.cross(n).scale(1 / cross.length())
    let dy = n.cross(x).scale(1 / cross.length())
    let u = [0.0]
    let w = [0.0]
    let mut prev = 0.0
    let mut lead = 0.0
    for k in 1..<=order {
      let c = g.substitute_path(u, w, k)[k]
      u.push(-dx.dot(c))
      w.push(-dy.dot(c))
      prev = lead
      lead = n.dot(c)
    }
    guard lead.abs() > 1.0e-10 * (x.length() + y.length()) else { return None }
    let dt = -prev / (order.to_double() * lead)
    let d = g.0[0][0][0]
    let delta = v(dt * u[1] - dx.dot(d), dt * w[1] - dy.dot(d), dt)
    if delta.length() < 1.0e-13 {
      guard a.at(p.x, p.y).point.sub(b.at(p.z).point).length() <= 1.0e-14 else {
        return None
      }
      let degree = order * (a.u.degree + a.v.degree) + b.basis.degree
      let residual = g.substitute_path(u, w, degree)
      for k in 0..<order {
        guard residual[k].length() <= 1.0e-12 * (x.length() + y.length()) else {
          return None
        }
      }
      return Some({ p, order, gap: g, u, w, residual, })
    }
    let next = p.add(delta)
    guard [next.x, next.y, next.z].all(t => {
      t.is_finite() && t >= -0.1 && t <= 1.1
    }) else {
      return None
    }
    p = v(
      next.x.clamp(min=0, max=1),
      next.y.clamp(min=0, max=1),
      next.z.clamp(min=0, max=1),
    )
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
  let r = (lo - p.z).abs().max((hi - p.z).abs())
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
