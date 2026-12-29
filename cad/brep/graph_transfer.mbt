///|
// A polynomial in physical coordinates on the projection plane.
// The two surface coordinates can both vary along either grid line.
priv struct HeightGraph {
  origin : Vec
  x : Vec
  y : Vec
  axis : Vec
  degree : Int32
  powers : Array[(Int32, Int32)]
  coefficients : Array[Double]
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
// A triangular grid proposes the coefficients. It cannot establish
// equality between supports, even if the entire rim also agrees.
fn height_graph(s : @nurbs.Surface, axis : Vec, degree : Int32) -> HeightGraph? {
  let origin = s.net[0][0].point
  let dx = s.at(1, 0).point.sub(origin)
  let dy = s.at(0, 1).point.sub(origin)
  let area = dx.cross(dy).dot(axis)
  guard area.abs() > 1.0e-10 * dx.length() * dy.length() else { return None }
  let powers = []
  for i in 0..<=degree {
    for j in 0..<=(degree - i) {
      powers.push((i, j))
    }
  }
  let g : HeightGraph = {
    origin,
    axis,
    degree,
    powers,
    coefficients: [],
    x: dy.cross(axis).scale(1 / area),
    y: axis.cross(dx).scale(1 / area),
  }
  let n = degree.to_double()
  let rows = powers.map(pair => {
    let p = s.at(pair.0.to_double() / n, pair.1.to_double() / n).point
    g.terms(p) + [p.sub(origin).dot(axis)]
  })
  guard solve_branch_rows(rows) is Some(coefficients) else { return None }
  Some({ ..g, coefficients, })
}

///|
// Compare Z W^(d-1) with the sum of c_ij X^i Y^j W^(d-i-j).
// Bounding the residual by each corresponding positive coefficient
// of W^d bounds the physical height error everywhere on this cell.
fn HeightGraph::agrees(g : HeightGraph, cell : @nurbs.Surface) -> Bool {
  let scale = cell.net[0][0].weight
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
  let diff = coordinate(g.axis).product(ws[g.degree - 1])
  for k, pair in g.powers {
    let (i, j) = pair
    let term = xs[i].product(ys[j]).product(ws[g.degree - i - j])
    for r, row in term.0 {
      for c, value in row {
        diff.0[r][c] -= g.coefficients[k] * value
      }
    }
  }
  for i, row in diff.0 {
    for j, value in row {
      guard value.abs() <= 5.0e-13 * ws[g.degree].0[i][j] else { return false }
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
// A polynomial in space need not fit the parameter degree. Recheck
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
// Only use after independent_chart has proved equal projected domains
// and one-to-one projection on both. Keep the original operand order.
fn SectionField::graph_chart(field : SectionField) -> SectionField? raise {
  guard field.other is Spline(other) else { return None }
  let axis = field.axis
  for degree in 1..<=4 {
    for reversed in [false, true] {
      let (a, b) = if reversed {
        (other, field.net)
      } else {
        (field.net, other)
      }
      guard height_graph(b, axis, degree) is Some(graph) &&
        graph.covers(b) &&
        graph.transfer(a) is Some((x, y)) else {
        continue
      }
      let (net, target) = if reversed { (y, x) } else { (x, y) }
      return Some({ net, other: Spline(target), axis, common: true, })
    }
  }
  None
}

///|
fn HeightGraph::height(g : HeightGraph, p : Vec) -> Double {
  let mut h = 0.0
  for r, value in g.terms(p) {
    h += value * g.coefficients[r]
  }
  h
}
