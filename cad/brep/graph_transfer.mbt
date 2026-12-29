///|
// A quotient P/Q in physical coordinates on the projection plane.
// The two surface coordinates can both vary along either grid line.
priv struct HeightGraph {
  origin : Vec
  x : Vec
  y : Vec
  axis : Vec
  degree : Int32
  powers : Array[(Int32, Int32)]
  coefficients : Array[Double]
  denominator : Array[Double]
}

///|
fn HeightGraph::terms(g : HeightGraph, p : Vec) -> Array[Double] {
  let d = p.sub(g.origin)
  let x = d.dot(g.x)
  let y = d.dot(g.y)
  let us = [1.0]
  let vs = [1.0]
  for i in 0..<g.degree {
    us.push(us[i] * x)
    vs.push(vs[i] * y)
  }
  g.powers.map(pair => us[pair.0] * vs[pair.1])
}

///|
// A multiple root is sensitive to noise in the higher powers. Rotate
// every extra row into the system instead of selecting a square subset
// or squaring the condition number with normal equations.
fn quotient_fit(rows : Array[Array[Double]]) -> Array[Double]? {
  let n = rows[0].length() - 1
  for i in 0..<n {
    let a = rows[i]
    for j in (i + 1)..<rows.length() {
      let b = rows[j]
      if b[i] == 0 {
        continue
      }
      let norm = (a[i] * a[i] + b[i] * b[i]).sqrt()
      let c = a[i] / norm
      let s = b[i] / norm
      a[i] = norm
      for k in (i + 1)..<=n {
        let p = a[k]
        a[k] = c * p + s * b[k]
        b[k] = c * b[k] - s * p
      }
    }
    guard a[i].abs() > 1.0e-13 else { return None }
  }
  let result = Array::make(n, 0.0)
  for i = n - 1; i >= 0; i = i - 1 {
    let row = rows[i]
    let mut x = row[n]
    for j in (i + 1)..<n {
      x -= row[j] * result[j]
    }
    result[i] = x / row[i]
  }
  Some(result)
}

///|
// A grid proposes the coefficients. It cannot establish
// equality between supports, even if the entire rim also agrees.
fn height_graph(
  s : @nurbs.Surface,
  axis : Vec,
  degree : Int32,
  divisor~ : Int32 = 0,
) -> HeightGraph? {
  let origin = s.net[0][0].point
  let dx = s.at(1, 0).point.sub(origin)
  let dy = s.at(0, 1).point.sub(origin)
  let area = dx.cross(dy).dot(axis)
  guard area.abs() > 1.0e-10 * dx.length() * dy.length() else { return None }
  let powers = []
  for d in 0..<=degree {
    for i in 0..<=d {
      powers.push((i, d - i))
    }
  }
  let g : HeightGraph = {
    origin,
    axis,
    degree,
    powers,
    coefficients: [],
    denominator: [1],
    x: dy.cross(axis).scale(1 / area),
    y: axis.cross(dx).scale(1 / area),
  }
  // Keep direct interpolation for planes and quadrics. For cubics
  // and above, extrapolating from half the chart perturbs repeated
  // roots on the far rim. Rational fits also need the whole square.
  let direct = divisor == 0 && degree <= 2
  let count = (divisor + 1) * (divisor + 2) / 2
  let steps = degree + divisor
  let n = steps.to_double()
  let rows = []
  for i in 0..<=steps {
    let last = if direct { steps - i } else { steps }
    for j in 0..<=last {
      let p = s.at(i.to_double() / n, j.to_double() / n).point
      let z = p.sub(origin).dot(axis)
      let terms = g.terms(p)
      for k in 1..<count {
        terms.push(-z * terms[k])
      }
      terms.push(z)
      rows.push(terms)
    }
  }
  let fit = if direct { solve_branch_rows(rows) } else { quotient_fit(rows) }
  guard fit is Some(coefficients) else { return None }
  let split = powers.length()
  Some({
    ..g,
    coefficients: coefficients[:split].to_owned(),
    denominator: [1.0] + coefficients[split:].to_owned(),
  })
}

///|
// Homogenize P to degree d and Q to degree d-1. Test ZQ-P against
// WQ, including the positivity of every denominator coefficient.
// This bounds height error over the cell and excludes hidden poles.
fn HeightGraph::residual(
  g : HeightGraph,
  cell : @nurbs.Surface,
  scale : Double,
) -> (Net, Net) {
  let w = Net::Net(cell.net.map(row => row.map(p => p.weight / scale)))
  fn coordinate(axis : Vec) {
    Net::Net(
      cell.net.map(row => {
        row.map(p => p.point.sub(g.origin).dot(axis) * (p.weight / scale))
      }),
    )
  }
  fn powers(a : Net) {
    let ps = [Net::Net([[1.0]]), a]
    for i in 1..<g.degree {
      ps.push(ps[i].product(a))
    }
    ps
  }
  let ws = powers(w)
  let xs = powers(coordinate(g.x))
  let ys = powers(coordinate(g.y))
  let q = Net::Net(ws[g.degree - 1].0.map(row => row.copy()))
  for k in 1..<g.denominator.length() {
    let (i, j) = g.powers[k]
    let term = xs[i].product(ys[j]).product(ws[g.degree - 1 - i - j])
    for r, row in term.0 {
      for c, value in row {
        q.0[r][c] += g.denominator[k] * value
      }
    }
  }
  let bound = w.product(q)
  let diff = coordinate(g.axis).product(q)
  for k, pair in g.powers {
    let (i, j) = pair
    let term = xs[i].product(ys[j]).product(ws[g.degree - i - j])
    for r, row in term.0 {
      for c, value in row {
        diff.0[r][c] -= g.coefficients[k] * value
      }
    }
  }
  (diff, bound)
}

///|
fn HeightGraph::agrees(g : HeightGraph, cell : @nurbs.Surface) -> Bool {
  let (diff, bound) = g.residual(cell, cell.net[0][0].weight)
  for i, row in diff.0 {
    for j, value in row {
      let scale = bound.0[i][j]
      guard scale.is_finite() && scale > 0 && value.abs() <= 5.0e-13 * scale else {
        return false
      }
    }
  }
  true
}

///|
fn HeightGraph::covers(g : HeightGraph, s : @nurbs.Surface) -> Bool raise {
  // Reject a poor proposal before constructing the tensor products.
  for (u, t) in [(1.0, 1.0), (0.37, 0.73)] {
    let p = s.at(u, t).point
    guard (g.height(p) - p.sub(g.origin).dot(g.axis)).abs() <= 1.0e-11 else {
      return false
    }
  }
  let xs = s.u.breaks()
  let ys = s.v.breaks()
  for i in 1..<xs.length() {
    for j in 1..<ys.length() {
      let cell = s.trim(xs[i - 1], xs[i], ys[j - 1], ys[j])
      guard cell.net.length() == s.u.degree + 1 &&
        cell.net[0].length() == s.v.degree + 1 &&
        g.agrees(cell) else {
        return false
      }
    }
  }
  true
}

///|
// Reproduce the height in the source basis with its original weights.
// A quotient in space need not fit the parameter degree. Recheck
// every assembled block including the shared rows and columns.
fn HeightGraph::transfer(
  g : HeightGraph,
  s : @nurbs.Surface,
) -> (@nurbs.Surface, @nurbs.Surface)? raise {
  let mut a = s
  for (along_u, basis) in [(true, s.u), (false, s.v)] {
    for t in basis.breaks() {
      for _ in 0..<basis.continuity(t) {
        a = a.refine(along_u~, knot=t)
      }
    }
  }
  let rows = a.net.map(row => row.copy())
  let xs = a.u.breaks()
  let ys = a.v.breaks()
  let m = a.u.degree
  let n = a.v.degree
  for i in 1..<xs.length() {
    for j in 1..<ys.length() {
      let cell = a.trim(xs[i - 1], xs[i], ys[j - 1], ys[j])
      let samples = Array::makei(m + 1, k => {
        let row = cell.iso(k.to_double() / m.to_double())
        bernstein_controls(
          Array::makei(n + 1, l => {
            let t = l.to_double() / n.to_double()
            v(0, 0, g.height(row.at(t).point) * path_weight(row, t))
          }),
        )
      })
      for l in 0..<=n {
        let col = bernstein_controls(samples.map(row => row[l]))
        for k, z in col {
          let r = (i - 1) * m + k
          let c = (j - 1) * n + l
          let p = a.net[r][c]
          let delta = z.z / p.weight - p.point.sub(g.origin).dot(g.axis)
          rows[r][c] = { ..p, point: p.point.add(g.axis.scale(delta)), }
        }
      }
    }
  }
  let b = @nurbs.surface(a.u, a.v, rows)
  guard g.covers(b) && matching_projection(a, b, g.axis) else { return None }
  Some((a, b))
}

///|
// If the destination cannot reproduce the quotient, compose just
// the signed gap. A common scale across cells keeps both copies of
// each shared homogeneous edge identical. Lift on the original net.
fn HeightGraph::gap(
  g : HeightGraph,
  s : @nurbs.Surface,
  reverse : Bool,
) -> @nurbs.Surface? raise {
  let scale = s.net[0][0].weight
  section_blocks(s, g.degree, cell => {
    let (diff, bound) = g.residual(cell, scale)
    let rows = []
    for i, row in diff.0 {
      let poles = []
      for j, d in row {
        let weight = bound.0[i][j]
        guard weight > 0 && weight.is_finite() else { return None }
        let z = (if reverse { -d } else { d }) / weight
        poles.push(@nurbs.Pole::{ point: v(0, 0, z), weight, })
      }
      rows.push(poles)
    }
    Some(rows)
  })
}

///|
fn verified_height(s : @nurbs.Surface, axis : Vec) -> HeightGraph? raise {
  for divisor in 0..<4 {
    for degree in (divisor + 1)..<=4 {
      if height_graph(s, axis, degree, divisor~) is Some(g) && g.covers(s) {
        return Some(g)
      }
    }
  }
  None
}

///|
// Only divide after independent_chart has proved equal projected
// domains and one-to-one projection on both. A cut that does not
// factor in one grid can have a simple representation in the other.
fn SectionField::division_branches(
  field : SectionField,
) -> (@nurbs.Surface, Array[SingularBranch])? raise {
  if field.common {
    return field.singular_branches().map(lines => (field.net, lines))
  }
  guard field.other is Spline(other) else { return None }
  for reverse in [false, true] {
    let (a, b) = if reverse { (other, field.net) } else { (field.net, other) }
    guard (verified_height(b, field.axis) catch { _ => None }) is Some(g) else {
      continue
    }
    if (g.transfer(a) catch { _ => None }) is Some((x, y)) {
      let (net, target) = if reverse { (y, x) } else { (x, y) }
      let common = SectionField::{
        ..field,
        net,
        other: Spline(target),
        common: true,
      }
      if common.singular_branches() is Some(lines) {
        return Some((net, lines))
      }
    } else if g.gap(a, reverse) is Some(gap) &&
      singular_branches(a, gap) is Some(lines) {
      return Some((a, lines))
    }
  }
  None
}

///|
fn HeightGraph::height(g : HeightGraph, p : Vec) -> Double {
  let mut h = 0.0
  let mut w = 0.0
  let terms = g.terms(p)
  for r, value in terms {
    h += value * g.coefficients[r]
  }
  for i, c in g.denominator {
    w += c * terms[i]
  }
  h / w
}
