///|
// Write the signed homogeneous gap as sum f_j(u) v^j. A repeated
// graph F = A (v - B/A)^m satisfies (A v - B) F_v = m A F.
// Conversely the coefficient recurrence fixes every lower term.
// Check each identity in the Bernstein basis along the entire span.
priv struct RootGraph {
  a : Array[Double]
  b : Array[Double]
  order : Int32
  positive : Bool
}

///|
fn repeated_branch(
  tile : @nurbs.Surface,
  lo : Double,
  hi : Double,
) -> RootGraph? {
  let d = tile.v.degree
  guard d >= 2 && tile.net[0].length() == d + 1 else { return None }
  let w = tile.net[0][0].weight
  let rows = tile.net.map(row => {
    power(row.map(p => p.point.z * (p.weight / w))).0
  })
  let scales = tile.net.map(row => {
    row.fold(init=row[0].weight, (low, p) => low.min(p.weight)) / w
  })
  let cols = Array::makei(d + 1, j => rows.map(row => row[j]))
  let mut m = d
  while m >= 2 &&
        cols[m].mapi((i, x) => x.abs() <= 1.0e-13 * scales[i]).all(t => t) {
    m -= 1
  }
  guard m >= 2 else { return None }
  let a = cols[m]
  let sign = if a[0] > 0 { 1.0 } else { -1.0 }
  for i, x in a {
    guard x * sign > 1.0e-12 * scales[i] else { return None }
  }
  let b = cols[m - 1].map(x => -x / m.to_double())
  let bound = bernstein_product(a, scales)
  for j in 0..<(m - 1) {
    let left = bernstein_product(a, cols[j])
    let right = bernstein_product(b, cols[j + 1])
    for i, x in left {
      let error = x * (m - j).to_double() + right[i] * (j + 1).to_double()
      guard error.abs() <= 1.0e-12 * bound[i].abs() else { return None }
    }
  }
  Some({
    a,
    b: b.mapi((i, x) => lo * a[i] + (hi - lo) * x),
    order: m,
    positive: sign > 0,
  })
}

///|
// An inserted v knot changes the local coefficients. Compare the
// actual rational roots before using one graph on the whole strip.
fn RootGraph::agrees(a : RootGraph, b : RootGraph) -> Bool {
  guard a.order == b.order && a.positive == b.positive else { return false }
  let left = bernstein_product(a.b, b.a)
  let right = bernstein_product(a.a, b.b)
  let scale = bernstein_product(a.a, b.a)
  for i, x in left {
    if (x - right[i]).abs() > 1.0e-12 * scale[i] {
      return false
    }
  }
  true
}

///|
fn RootGraph::path(g : RootGraph) -> @nurbs.Curve raise {
  let a = g.a
  let b = g.b
  let sign = if g.positive { 1.0 } else { -1.0 }
  let x = bernstein_product(a, [0, 1])
  let y = bernstein_product(b, [1, 1])
  let w = bernstein_product(a, [1, 1])
  // Undo redundant degree elevation before composing with the support.
  let mut h = x.mapi((i, k) => v(k, y[i], w[i]).scale(sign))
  while h.length() > 2 {
    let n = h.length() - 1
    let row = [h[0]]
    for i in 1..<n {
      let t = i.to_double() / n.to_double()
      row.push(h[i].sub(row[i - 1].scale(t)).scale(1 / (1 - t)))
    }
    guard row[n - 1].sub(h[n]).length() <= 1.0e-13 * h[n].z &&
      row.all(p => p.z > 0) else {
      break
    }
    h = row
  }
  @nurbs.curve(
    @nurbs.bezier(h.length() - 1),
    h.map(p => { point: v(p.x / p.z, p.y / p.z, 0), weight: p.z / h[0].z, }),
  )
}

///|
// Join exact graph spans before clipping. Knot insertion in a
// support must not turn one seam into several disconnected cuts.
fn repeated_graph(s : @nurbs.Surface) -> (@nurbs.Curve, Bool, Bool)? raise {
  guard s.v.degree >= 2 else { return None }
  let us = s.u.breaks()
  let vs = s.v.breaks()
  let spans = []
  let mut positive = false
  let mut odd = false
  for i in 1..<us.length() {
    let mut graph : RootGraph? = None
    for j in 1..<vs.length() {
      let lo = vs[j - 1]
      let hi = vs[j]
      guard repeated_branch(s.trim(us[i - 1], us[i], lo, hi), lo, hi) is Some(g) else {
        return None
      }
      if graph is Some(prior) && !prior.agrees(g) {
        return None
      }
      graph = Some(g)
    }
    guard graph is Some(g) else { return None }
    if i > 1 && (positive != g.positive || odd != (g.order % 2 == 1)) {
      return None
    }
    positive = g.positive
    odd = g.order % 2 == 1
    let span = remap_u(g.path(), us[i - 1], us[i] - us[i - 1])
    spans.push(span)
  }
  guard join_graph_spans(spans) is Some(path) else { return None }
  Some((path, positive, odd))
}

///|
// Each piece is already in the full UV chart. Preserve its u
// parameter, normalized over the part of the support it covers.
fn join_graph_spans(spans : Array[@nurbs.Curve]) -> @nurbs.Curve? raise {
  if spans.length() == 1 {
    return Some(spans[0])
  }
  let degree = spans.fold(init=1, (d, p) => d.max(p.basis.degree))
  let lo = spans[0].poles[0].point.x
  let hi = spans[spans.length() - 1].poles.last().unwrap().point.x
  let knots = [0.0]
  let poles : Array[@nurbs.Pole] = []
  for i, span in spans {
    let mut path = span
    while path.basis.degree < degree {
      path = path.elevate()
    }
    let mut scale = 1.0
    if poles.last() is Some(prev) {
      guard prev.point.sub(path.poles[0].point).length() <= 1.0e-12 else {
        return None
      }
      scale = prev.weight / path.poles[0].weight
    }
    for j, p in path.poles {
      if i == 0 || j > 0 {
        poles.push({ ..p, weight: p.weight * scale, })
      }
    }
    knots.append(Array::make(degree, (span.poles[0].point.x - lo) / (hi - lo)))
  }
  knots.append(Array::make(degree + 1, 1.0))
  Some(@nurbs.curve(@nurbs.basis(degree, knots), poles))
}

///|
// Each crossing is directed along (F_v, -F_u) in the original
// chart. Even multiplicity gives a contact without separation.
priv struct SingularBranch {
  edge : Curve
  crossing : Bool
}

///|
fn singular_branches(
  net : @nurbs.Surface,
  gap : @nurbs.Surface,
) -> Array[SingularBranch]? raise {
  // When the parameter speed is removable, try the separator in
  // the polynomial chart. This keeps the original spans and paper
  // tessellation invariant under a change of speed.
  let chart = polynomial_poles(net, gap)
  if branches_in_chart(net, gap, separate=chart is None) is Some(edges) {
    return Some(edges)
  }
  guard chart is Some(flat) else { return None }
  let heights = gap.net.map(row => row.map(p => { ..p, weight: 1, }))
  branches_in_chart(
    @nurbs.surface(net.u, net.v, flat),
    @nurbs.surface(gap.u, gap.v, heights),
    separate=true,
  )
}

///|
fn polynomial_poles(
  net : @nurbs.Surface,
  gap : @nurbs.Surface,
) -> Array[Array[@nurbs.Pole]]? {
  // A fractional chart can turn a polynomial ridge into a rational
  // one. Only remove weights if both nets share the same positive
  // substitution on the entire Bezier tile. Lift in that same chart.
  guard net.net.length() == net.u.degree + 1 &&
    net.net[0].length() == net.v.degree + 1 &&
    gap.u == net.u &&
    gap.v == net.v &&
    net.net.any(row => row.any(p => p.weight != net.net[0][0].weight)) else {
    return None
  }
  let flat = net.net.map(row => row.map(p => { ..p, weight: 1, }))
  guard equivalent_weights(net.net, flat, tolerance=1.0e-10) else {
    return None
  }
  for i, row in gap.net {
    for j, p in row {
      guard p.weight == net.net[i][j].weight else { return None }
    }
  }
  Some(flat)
}

///|
fn branches_in_chart(
  net : @nurbs.Surface,
  gap : @nurbs.Surface,
  separate~ : Bool,
) -> Array[SingularBranch]? raise {
  if mixed_branches(net, gap) is Some(lines) {
    return Some(lines)
  }
  if span_branches(net, gap, false) is Some(lines) {
    return Some(lines)
  }
  if gap.v.knots.length() > 2 * (gap.v.degree + 1) &&
    span_branches(net.transpose(), gap.transpose(), true) is Some(lines) {
    return Some(lines)
  }
  for flip in [false, true] {
    let s = if flip { gap.transpose() } else { gap }
    let (paths, positive, crossing) = if cubic_cusp(s) is Some(c) {
      (c.paths(s), c.positive, true)
    } else if repeated_graph(s) is Some((path, positive, odd)) {
      (clip_v_domain(path), positive, odd)
    } else if quadratic_gap(s) is Some(g) && g.cusp() is Some(c) {
      (c.paths(s), g.positive == (c.direction > 0), true)
    } else if coupled_paths(s, separate~) is Some((cuts, positive)) {
      (cuts, positive, true)
    } else {
      continue
    }
    let base = if flip { net.transpose() } else { net }
    let edges = []
    for path in paths {
      let c = Curve::Rational(lift_trim(base, path), 0, 1)
      edges.push(SingularBranch::{
        edge: if positive != flip || !crossing {
          c
        } else {
          c.reverse()
        },
        crossing,
      })
    }
    if !edges.is_empty() {
      return Some(edges)
    }
  }
  None
}

///|
fn SectionField::singular_branches(
  field : SectionField,
) -> Array[SingularBranch]? raise {
  guard field.common && field.other is Spline(other) else { return None }
  let s = field.net
  let gap = @nurbs.surface(
    s.u,
    s.v,
    s.net.mapi((i, row) => {
      row.mapi((j, p) => {
        let height = p.point.sub(other.net[i][j].point).dot(field.axis)
        { ..p, point: v(0, 0, height), }
      })
    }),
  )
  singular_branches(s, gap)
}

///|
// The path already lies in the U interval. Split at both V walls
// before lifting, keeping only open spans inside the support.
fn clip_v_domain(path : @nurbs.Curve) -> Array[@nurbs.Curve] raise {
  let graph = Curve::Rational(path, 0, 1)
  let y = v(0, 1, 0)
  let stops = [0.0, 1.0]
  for t in [0.0, 1] {
    stops.append(graph.pierce(Plane(y.scale(t), y)))
  }
  stops.sort()
  let paths = []
  for i in 1..<stops.length() {
    let a = stops[i - 1]
    let b = stops[i]
    if b - a <= 1.0e-12 {
      continue
    }
    let t = graph.at((a + b) / 2).y
    if t > 0 && t < 1 {
      paths.push(subcurve_uv(path, a, b))
    }
  }
  paths
}
