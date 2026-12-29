///|
// Taylor coefficients in u (or 1-u on the right). For an m-fold
// branch use the simple zero of the (m-1)st v derivative. Local
// knot spans fix both scales. These jets propose a correspondence
// only, even when every derivative happens to agree.
fn branch_jet(
  s : @nurbs.Surface,
  root : Double,
  m : Int32,
  right : Bool,
  n : Int32,
) -> Array[Double]? {
  let us = s.u.breaks()
  let vs = s.v.breaks()
  let i = if right { us.length() - 1 } else { 1 }
  guard vs.search_by(t => t > root) is Some(j) && j > 0 else { return None }
  let du = us[i] - us[i - 1]
  let dv = vs[j] - vs[j - 1]
  let v0 = (root - vs[j - 1]) / dv
  let cell = s.trim(us[i - 1], us[i], vs[j - 1], vs[j]) catch {
    _ => return None
  }
  let net = if right { cell.net.rev() } else { cell.net }
  let mut rows = net.map(row => {
    let mut v = row.map(p => p.point.z * p.weight)
    for _ in 1..<m {
      v = Array::makei(v.length() - 1, k => v[k + 1] - v[k])
    }
    v
  })
  // Expand the field at (0,v0) in both variables using forward
  // differences. Only terms of total degree <= n are needed.
  let field = []
  for k in 0..<=n.min(cell.u.degree) {
    let mut row = rows[0]
    let col = []
    let degree = row.length() - 1
    for l in 0..<=degree.min(n - k) {
      col.push(
        choose(cell.u.degree, k) * choose(degree, l) * view_value(row, v0),
      )
      row = Array::makei(row.length() - 1, h => row[h + 1] - row[h])
    }
    field.push(col)
    rows = Array::makei(rows.length() - 1, h => {
      rows[h].mapi((l, x) => rows[h + 1][l] - x)
    })
  }
  guard field[0].length() > 1 && field[0][1] != 0 else { return None }
  // [u^k] F(u,v(u)) depends on the unknown coefficient only
  // through F_v. Keep the already known powers of v(u)-v0.
  let powers = Array::makei(n + 1, _ => Array::make(n + 1, 0.0))
  powers[0][0] = 1
  let jet = [root]
  let mut scale = dv
  for k in 1..<=n {
    for l in 2..<=k {
      for h in 1..<k {
        powers[l][k] += powers[1][h] * powers[l - 1][k - h]
      }
    }
    let mut z = 0.0
    for h in 0..<=k.min(field.length() - 1) {
      for l, x in field[h] {
        z += x * powers[l][k - h]
      }
    }
    powers[1][k] = -z / field[0][1]
    scale /= du
    jet.push(scale * powers[1][k])
  }
  Some(jet)
}

///|
// Solve B = v A by Hermite interpolation at both ends. In the
// polynomial chart, A = q (1-u+ru)^n + (1-q) B. Otherwise fix
// A(0)=1 and solve for the n remaining denominator controls.
fn hermite_branch(
  left : Array[Double],
  right : Array[Double],
  n : Int32,
  m : Int32,
  r : Double,
  q : Double,
  rational : Bool,
) -> RootGraph? {
  let size = if rational { 2 * n + 1 } else { n + 1 }
  let rows = []
  for h in 0..<size {
    let k = h / 2
    let rev = h % 2 == 1
    let jet = if rev { right } else { left }
    let b = Array::make(n + 1, 0.0)
    let a = Array::make(n + 1, 0.0)
    for l in 0..<=k {
      for j in 0..<=l {
        let w = choose(n, l) *
          choose(l, j) *
          (if (l - j) % 2 == 0 { 1.0 } else { -1.0 })
        let i = if rev { n - j } else { j }
        if l == k {
          b[i] = w
        }
        a[i] += w * jet[k - l]
      }
    }
    if rational {
      rows.push(b + a[1:].to_owned().map(x => -x) + [a[0]])
    } else {
      let mut rhs = 0.0
      for i, x in a {
        rhs += x * q * @math.pow(r, i.to_double())
        b[i] += x * (q - 1)
      }
      rows.push(b + [rhs])
    }
  }
  guard solve_branch_rows(rows) is Some(xs) else { return None }
  let b = xs[:n + 1].to_owned()
  let a = if rational {
    [1.0] + xs[n + 1:].to_owned()
  } else {
    b.mapi((i, x) => q * @math.pow(r, i.to_double()) + (1 - q) * x)
  }
  for i, x in a {
    guard x.is_finite() && b[i] > 0 && b[i] < x else { return None }
  }
  Some({ a, b, order: m, positive: true, })
}

///|
// Try each pair of equal-order endpoints independently. Rank by
// distance to unordered interior slices. No slice has authority to
// create a cut. The caller checks the full homogeneous product.
fn endpoint_proposals(
  s : @nurbs.Surface,
  first : Array[(Double, Int32)],
  last : Array[(Double, Int32)],
  ru : Double,
  rv : Double,
  projected : Bool,
  accept : (Array[RootGraph]) -> Array[SingularBranch]? raise,
) -> Array[SingularBranch]? raise {
  let limit = s.u.degree.min(8)
  let left = first.map(x => branch_jet(s, x.0, x.1, false, limit))
  let right = last.map(x => branch_jet(s, x.0, x.1, true, limit))
  let probes = []
  for i in 1..<(2 * limit + 2) {
    let u = i.to_double() / (2 * limit + 2).to_double()
    let row = branch_slice(s, u)
    if row.length() == first.length() {
      probes.push((u, row))
    }
  }
  if probes.is_empty() {
    return None
  }
  let best : Array[(Double, Int32, RootGraph)?] = Array::make(
    first.length(),
    None,
  )
  for n in 1..<=limit {
    for rational in [false, true] {
      if !rational && (ru <= 0 || rv <= 0) {
        continue
      }
      let mut changed = false
      for i, (_, m) in first {
        guard left[i] is Some(l) else { continue }
        for j, (_, order) in last {
          guard m == order &&
            right[j] is Some(h) &&
            hermite_branch(l, h, n, m, ru, rv, rational) is Some(g) else {
            continue
          }
          let mut error = 0.0
          for (u, row) in probes {
            let y = view_value(g.b, u) / view_value(g.a, u)
            let e = row.fold(init=1.0, (e, x) => e.min((x.0 - y).abs()))
            error = error.max(e)
          }
          if best[i] is Some((prev, _, _)) && prev <= error + 1.0e-12 {
            continue
          }
          best[i] = Some((error, j, g))
          changed = true
        }
      }
      if !changed {
        continue
      }
      let used = []
      let gs : Array[RootGraph] = []
      for item in best {
        guard item is Some((_, j, g)) && !used.contains(j) else { break }
        used.push(j)
        gs.push(g)
      } nobreak {
        // A small height residual can still move a multiple
        // meeting by its cube root. Prefer the root sum before
        // accepting a fit from nearly coincident end data.
        for i, g in gs {
          if g.order == 1 {
            let sum = sum_branch(s, gs, i, g.a.length() - 1, ru, rv)
            if n == 1 &&
              !rational &&
              gs.length() == 2 &&
              contact_power(s, gs[1 - i], sum.unwrap_or(g), ru, rv, projected~)
              is Some((power, carrier)) {
              let pair = gs.copy()
              pair[i] = power
              pair[1 - i] = carrier
              if accept(pair) is Some(lines) {
                return Some(lines)
              }
            }
            guard sum is Some(h) else { continue }
            let improved = gs.copy()
            improved[i] = h
            if accept(improved) is Some(lines) {
              return Some(lines)
            }
          }
        }
        if accept(gs) is Some(lines) {
          return Some(lines)
        }
      }
    }
  }
  None
}

///|
// A simple zero close to a repeated one can lose several digits
// even at the boundary. Recover its ordinate from the sum of all
// roots, -F[m-1]/F[m], without dividing by their small separation.
// Undo the projective speed on the widest transverse knot span.
fn sum_branch(
  s : @nurbs.Surface,
  graphs : Array[RootGraph],
  index : Int32,
  n : Int32,
  r : Double,
  q : Double,
) -> RootGraph? {
  let m = s.v.degree
  guard r > 0 && q > 0 && graphs.fold(init=0, (x, g) => x + g.order) == m else {
    return None
  }
  fn physical(v : Double) {
    q * v / (1 - v + q * v)
  }
  let samples = []
  for i in 0..<=n {
    let x = i.to_double() / n.to_double()
    let u = x / (r * (1 - x) + x)
    let spans = s.iso(u).spans(0, 1)
    let (a, b, row) = spans.fold(init=spans[0], (p, z) => {
      if p.1 - p.0 > z.1 - z.0 {
        p
      } else {
        z
      }
    })
    let speed = (1.0 - b + q * b) / (1.0 - a + q * a)
    let f = power(
        row.mapi((j, p) => {
          p.point.z * p.weight / @math.pow(speed, j.to_double())
        }),
      ).0
    guard f[m] != 0 else { return None }
    let mut y = m.to_double() * physical(a) -
      (physical(b) - physical(a)) * f[m - 1] / f[m]
    for j, g in graphs {
      if j != index {
        y -= g.order.to_double() *
          physical(view_value(g.b, u) / view_value(g.a, u))
      }
    }
    samples.push(v(0, y / graphs[index].order.to_double(), 0))
  }
  let ys = bernstein_controls(samples)
  guard ys.all(p => p.y > 0 && p.y < 1) else { return None }
  let b = ys.mapi((i, p) => p.y * @math.pow(r, i.to_double()))
  let a = b.mapi((i, z) => q * @math.pow(r, i.to_double()) + (1 - q) * z)
  Some({ ..graphs[index], a, b, })
}
