///|
// A cross-section only proposes branches. For a generic interior
// value of u, each repeated zero is shared with successive derivatives.
// Work on the original Bernstein rows, even at a multiple knot.
fn branch_slice(s : @nurbs.Surface, u : Double) -> Array[(Double, Int32)] {
  let path = s.iso(u)
  let roots = []
  for (a, b, ps) in path.spans(0, 1) {
    let row = ps.map(p => p.point.z * p.weight)
    for t in span_stations(ps, row, a > 0) {
      let mut order = 1
      let mut r = row
      while r.length() > 2 {
        r = Array::makei(r.length() - 1, i => r[i + 1] - r[i])
        let scale = r.fold(init=0.0, (m, x) => m.max(x.abs()))
        if view_value(r, t).abs() > 1.0e-9 * scale {
          break
        }
        order += 1
      }
      roots.push((a + (b - a) * t, order))
    }
  }
  // A simple zero beside a repeated zero can have a very small
  // slope. On a single polynomial span reserve one degree for it
  // when the other root already accounts for all remaining degrees.
  // This only proposes factors. Verify their full product below.
  if path.poles.length() == s.v.degree + 1 &&
    roots is [(x, m), (y, n)] &&
    m + n > s.v.degree &&
    m != n &&
    m.max(n) == s.v.degree - 1 {
    return if m > n { [(x, m), (y, 1)] } else { [(x, 1), (y, n)] }
  }
  roots
}

///|
// Form P = product (A_i v-B_i)^m_i. F and P may differ by a
// nonzero factor in u. Compare every coefficient of F_j P_0 -
// P_j F_0 on every original U interval, including all V knots.
// A strictly signed pivot is essential: it excludes a missing
// vertical branch or a whole cell of coincident points.
fn verified_factors(
  s : @nurbs.Surface,
  graphs : Array[RootGraph],
  speed : Double,
  determinant : Bool,
) -> Bool? raise {
  let mut product = Net::Net([[1.0]])
  for g in graphs {
    let term = Net::Net(g.a.mapi((i, x) => [-g.b[i], x - g.b[i]]))
    for _ in 0..<g.order {
      product = product.product(term)
    }
  }
  let degree = product.0[0].length() - 1
  guard degree <= s.v.degree else { return None }
  // The image determinant in degree m has a formal degree 3m-1.
  // W³ contributes 3m powers of the projective denominator and
  // the derivative consumes two. Elevate once after restoring it.
  let elevate = determinant && s.v.degree > degree
  let extra = Array::makei(
    s.v.degree - degree + (if elevate { 0 } else { 1 }),
    i => @math.pow(speed, i.to_double()),
  )
  let extra = if elevate { bernstein_product(extra, [1, 1]) } else { extra }
  let rows = product.0.map(row => {
    let vals = bernstein_product(row, extra)
    if s.net[0].length() == vals.length() {
      return vals
    }
    let mut path = @nurbs.curve(
      @nurbs.bezier(s.v.degree),
      vals.map(z => { point: v(0, 0, z), weight: 1, }),
    )
    for t in s.v.knots {
      if t > 0 && t < 1 {
        path = path.insert(t)
      }
    }
    path.poles.map(p => p.point.z)
  })
  let cols = Net::Net(rows).transpose().0
  let us = s.u.breaks()
  let positive = s.net[0][0].point.z > 0
  let sign = if positive { 1.0 } else { -1.0 }
  for i in 1..<us.length() {
    let a = us[i - 1]
    let b = us[i]
    let block = s.trim(a, b, 0, 1)
    let g = if us.length() == 2 {
      cols
    } else {
      cols.map(row => {
        let c = @nurbs.curve(
          @nurbs.bezier(rows.length() - 1),
          row.map(z => { point: v(0, 0, z), weight: 1, }),
        )
        subcurve_uv(c, a, b).poles.map(p => p.point.z)
      })
    }
    let f = Net::Net(block.net.map(row => row.map(p => p.point.z * p.weight))).transpose().0
    let w = block.net.map(row => {
      row.fold(init=row[0].weight, (x, p) => x.min(p.weight))
    })
    guard positive_controls(f[0].mapi((k, z) => z * sign - 1.0e-12 * w[k]), 8) else {
      return None
    }
    if scaled_product(block, g) {
      continue
    }
    let pivot = if degree % 2 == 0 { g[0] } else { g[0].map(x => -x) }
    guard pivot.all(x => x > 0) else { return None }
    let bound = bernstein_product(pivot, w)
    for j in 1..<g.length() {
      let left = bernstein_product(f[j], g[0])
      let right = bernstein_product(f[0], g[j])
      for k, z in left {
        guard (z - right[k]).abs() <= 1.0e-12 * bound[k] else { return None }
      }
    }
  }
  Some(positive)
}

///|
// Test a single nonzero scale directly when the multiplier is
// constant. Comparing against the weight of each original pole
// avoids magnifying rounding of the first column by division.
fn scaled_product(block : @nurbs.Surface, g : Array[Array[Double]]) -> Bool {
  let n = block.net.length()
  if g[0].length() > n {
    return false
  }
  let mut j = 0
  for k, col in g {
    if col[0].abs() > g[j][0].abs() {
      j = k
    }
  }
  let p = block.net[0][j]
  let c = p.point.z * p.weight / g[j][0]
  guard c.is_finite() && c != 0 else { return false }
  let elevate = Array::make(n - g[0].length() + 1, 1.0)
  for k, col in g {
    for i, x in bernstein_product(col, elevate) {
      let p = block.net[i][k]
      guard (c * x - p.point.z * p.weight).abs() <= 1.0e-12 * p.weight else {
        return false
      }
    }
  }
  true
}

///|
fn mixed_branches(
  base : @nurbs.Surface,
  gap : @nurbs.Surface,
) -> Array[SingularBranch]? raise {
  if factored_branches(base, gap, false, false) is Some(lines) {
    return Some(lines)
  }
  factored_branches(base.transpose(), gap.transpose(), true, false)
}

///|
// The order of equal-multiplicity roots can reverse across the
// chart. Endpoint pairings are proposals until the complete field
// has been checked.
fn factored_branches(
  base : @nurbs.Surface,
  s : @nurbs.Surface,
  flip : Bool,
  projected : Bool,
) -> Array[SingularBranch]? raise {
  guard s.v.degree >= 3 else { return None }
  let first = branch_slice(s, 0)
  // A multiple point can be isolated even when each branch is
  // simple at the boundary. Keep ordinary single curves and
  // two-branch saddles on their existing paths.
  let repeated = first.any(r => r.1 > 1)
  let degree = if projected { base.v.degree - 1 } else { s.v.degree }
  guard first.length() >= 2 && (repeated || first.length() == degree) else {
    return None
  }
  let last = branch_slice(s, 1)
  let orders = first.map(r => r.1)
  guard last.length() == orders.length() else { return None }
  let end = branch_positions(last, orders)
  guard orders.fold(init=0, (n, m) => n + m) <= s.v.degree else { return None }
  fn accept(
    graphs : Array[RootGraph],
    q : Double,
  ) -> Array[SingularBranch]? raise {
    guard verified_factors(s, graphs, q, projected) is Some(initial) &&
      orient_factors(base, graphs, initial, flip, projected) is Some(lines) &&
      (repeated || lines.length() > graphs.length()) else {
      return None
    }
    Some(lines)
  }
  let charts = factor_charts(base)
  for (r, q) in charts {
    // Try lower degrees first. A rounded interior slice can give a
    // high-degree fit for a simple quadratic. After lifting, each
    // extra degree adds a full column of poles per transverse degree.
    let fits = []
    for n in 1..<=s.u.degree.min(8).max(2) {
      // At a given degree the endpoint fit is polynomial in the
      // trial chart. A rational fit can require an extra degree
      // to represent u with the same denominator.
      if n <= 2 {
        if end is Some(xs) {
          fits.push((n, Some(xs), 0))
          if orders == orders.rev() {
            fits.push((n, Some(xs.rev()), 0))
          }
        }
        if orders.length() > 2 &&
          paired_ends(s, first, last, n, r, q) is Some(xs) &&
          !fits.contains((n, Some(xs), 0)) {
          fits.push((n, Some(xs), 0))
        }
      }
      if end is None {
        continue
      }
      fits.push((n, None, 0))
      // Two equal orders leave no multiplicity label to follow. Try
      // a single change of order between adjacent interpolation rows.
      if orders.length() == 2 && orders[0] == orders[1] {
        for k in 1..<=(2 * n) {
          fits.push((n, None, k))
        }
      }
    }
    let cache = Map([])
    for (n, ends, swap) in fits {
      guard propose_factors(
          s,
          orders,
          n,
          r,
          q,
          swap~,
          ends~,
          boundary=ends is Some(_),
          cache~,
        )
        is Some(graphs) else {
        continue
      }
      if accept(graphs, q) is Some(lines) {
        return Some(lines)
      }
    }
  }
  let (ru, rv) = charts[0]
  endpoint_proposals(s, first, last, ru, rv, projected, gs => accept(gs, rv))
}

///|
// Find each incident station and whether it changes the order
// of the two graphs. Both curves must use the same root value.
fn factor_meetings(
  g : RootGraph,
  h : RootGraph,
  projected : Bool,
) -> Array[(Double, Bool)]? {
  let left = bernstein_product(g.a, h.b)
  let right = bernstein_product(g.b, h.a)
  let gap = left.mapi((k, x) => x - right[k])
  let scale = bernstein_product(g.a, h.a)
  if positive_controls(gap.mapi((k, x) => x - 1.0e-12 * scale[k]), 8) {
    return Some([])
  }
  // All lower differences must vanish at the same station.
  // The first resolved difference gives the order of contact.
  // Near misses and close pairs cannot be rounded into one cut.
  let noise = scale.fold(init=scale[0], (a, b) => a.min(b)) * 5.0e-14
  let ts = station_roots(gap, noise~)
  let n = gap.length() - 1
  let slope = Array::makei(n, k => gap[k + 1] - gap[k])
  let contacts = []
  if !projected {
    guard !ts.is_empty() else { return None }
    // Match the unscaled differences and error propagation
    // used by station_roots, including its choice of bracket.
    for t in station_roots(slope, noise=2 * noise) {
      let w = view_value(scale, t)
      let distance = view_value(gap, t).abs()
      if distance <= 1.0e-12 * w {
        guard distance <= noise && ts.contains(t) else { return None }
        let mut diff = slope
        let mut bound = 2.0 * noise
        let mut scale = n.to_double()
        for order in 2..<=n {
          diff = Array::makei(diff.length() - 1, i => diff[i + 1] - diff[i])
          bound *= 2
          scale *= (n - order + 1).to_double()
          let z = view_value(diff, t).abs()
          if z <= bound && station_roots(diff, noise=bound).contains(t) {
            continue
          }
          guard z > bound && z * scale > 1.0e-9 * w else { return None }
          contacts.push((t, order % 2 == 1))
          break
        } nobreak {
          return None
        }
      }
    }
  }
  let result = []
  for t in ts {
    if contacts.search_by(pair => pair.0 == t) is Some(i) {
      result.push(contacts[i])
    } else {
      guard projected ||
        n.to_double() * view_value(slope, t).abs() >
        1.0e-10 * view_value(scale, t) else {
        return None
      }
      result.push((t, true))
    }
  }
  Some(result)
}

///|
// A transverse intersection of two odd factors reverses the
// material side on both. Solve once in the common chart before
// lifting, since projection can reduce the separation to roundoff.
fn orient_factors(
  base : @nurbs.Surface,
  graphs : Array[RootGraph],
  initial : Bool,
  flip : Bool,
  projected : Bool,
) -> Array[SingularBranch]? raise {
  let stops = Array::makei(graphs.length(), _ => [])
  for i, g in graphs {
    if g.order % 2 == 0 {
      continue
    }
    for j in (i + 1)..<graphs.length() {
      let h = graphs[j]
      if h.order % 2 == 0 {
        continue
      }
      guard factor_meetings(g, h, projected) is Some(meetings) else {
        return None
      }
      for (t, changes) in meetings {
        stops[i].push((t, j, changes))
        stops[j].push((t, i, changes))
      }
    }
  }
  let lines : Array[SingularBranch] = []
  let mut sign = initial
  for i, g in graphs {
    let crossing = g.order % 2 == 1
    if !crossing && projected {
      continue
    }
    let net = lift_trim(base, g.path())
    if crossing {
      sign = !sign
    }
    let mut side = sign
    let mut start = 0.0
    let events = stops[i]
    events.sort_by((a, b) => a.0.compare(b.0))
    let mut k = 0
    while k <= events.length() {
      let end = if k == events.length() { 1.0 } else { events[k].0 }
      guard end - start > 1.0e-12 else { return None }
      let c = Curve::Rational(net, start, end)
      lines.push({
        edge: if projected || !crossing || side != flip {
          c
        } else {
          c.reverse()
        },
        crossing,
      })
      if k == events.length() {
        break
      }
      // Split only once at a common vertex, but count the sign
      // change of every incident odd factor. Check each incidence
      // at the retained parameter before collapsing roundoff.
      let previous = k
      while k < events.length() && events[k].0 - end <= 1.0e-12 {
        if k > previous {
          let peer = events[k].1
          for l in previous..<k {
            guard events[l].1 != peer else { return None }
          }
          let h = graphs[peer]
          let a = view_value(g.b, end) / view_value(g.a, end)
          let b = view_value(h.b, end) / view_value(h.a, end)
          guard (a - b).abs() <= 1.0e-12 else { return None }
        }
        if events[k].2 {
          side = !side
        }
        k += 1
      }
      start = end
    }
  }
  Some(lines)
}

///|
// At degree d, B(t)=h(t) A(t) gives 2d+1 linear equations after
// fixing A(0)=1. Use the polynomial candidate first: a lower degree
// graph can have infinitely many rational representations. Neither
// interpolation nor the conditioning of this system certifies a root.
fn root_ratio(values : Array[Double]) -> (Array[Double], Array[Double])? {
  let n = values.length() / 2
  let samples = Array::makei(n + 1, i => v(0, values[2 * i], 0))
  let h = bernstein_controls(samples).map(p => p.y)
  let size = 2 * n + 1
  fn t(i : Int32) {
    i.to_double() / (size - 1).to_double()
  }
  let mut polynomial = true
  for i in 0..<n {
    if (view_value(h, t(2 * i + 1)) - values[2 * i + 1]).abs() > 1.0e-13 {
      polynomial = false
      break
    }
  }
  if polynomial {
    return Some((Array::make(n + 1, 1.0), h))
  }
  let rows = values.mapi((i, y) => {
    let x = t(i)
    let basis = Array::makei(n + 1, k => {
      choose(n, k) *
      @math.pow(x, k.to_double()) *
      @math.pow(1 - x, (n - k).to_double())
    })
    basis + basis[1:].to_owned().map(b => -b * y) + [basis[0] * y]
  })
  guard solve_branch_rows(rows) is Some(xs) else { return None }
  Some(([1.0] + xs[n + 1:].to_owned(), xs[:n + 1].to_owned()))
}

///|
// In a fractional chart followed by a projective transform the rim
// weights are proportional to r^j (1 + j h). The first two normalized
// Bernstein coefficients therefore satisfy r² - 2 w1 r + w2 = 0.
// Undo knot insertion at the start before proposing either root.
// Only verified_factors can accept the resulting branches.
fn factor_charts(base : @nurbs.Surface) -> Array[(Double, Double)] {
  let origin = base.net[0][0].weight
  fn speeds(b : @nurbs.Basis, weight : (Int32) -> Double) {
    let n = b.degree
    let t = b.knots[n + 1]
    let delta = (weight(1) / origin - 1) / t
    let first = 1.0 + delta
    let out = [first]
    if n < 2 {
      return out
    }
    let u = b.knots[n + 2]
    let second = (weight(2) / origin - 1 - (t + u) * delta) / (t * u)
    let disc = delta * delta - second
    if disc > 1.0e-14 {
      let last = weight(b.knots.length() - n - 2) / origin
      for r in [first - disc.sqrt(), first + disc.sqrt()] {
        let end = @math.pow(r, (n - 1).to_double()) *
          (r + n.to_double() * (first - r))
        if r > 0 && (last - end).abs() <= 1.0e-10 * last {
          out.push(r)
        }
      }
    }
    out
  }
  let us = speeds(base.u, i => base.net[i][0].weight)
  let vs = speeds(base.v, j => base.net[0][j].weight)
  // Projecting a bowed rim can give quadratic weights even if its
  // parameter is affine. Keep the other direction's speed in that case.
  if !us.contains(1.0) {
    us.push(1.0)
  }
  if !vs.contains(1.0) {
    vs.push(1.0)
  }
  let charts = [(1.0, 1.0)]
  for i, r in us {
    for j, q in vs {
      if r > 0 && q > 0 && (r != 1 || q != 1) {
        if i == 0 && j == 0 {
          charts.insert(0, (r, q))
        } else {
          charts.push((r, q))
        }
      }
    }
  }
  charts
}

///|
fn solve_branch_rows(rows : Array[Array[Double]]) -> Array[Double]? {
  let size = rows.length()
  for i in 0..<size {
    let mut pivot = i
    for k in (i + 1)..<size {
      if rows[k][i].abs() > rows[pivot][i].abs() {
        pivot = k
      }
    }
    let row = rows[pivot]
    guard row[i].abs() > 1.0e-13 else { return None }
    rows[pivot] = rows[i]
    rows[i] = row
    for j in (i + 1)..<=size {
      row[j] /= row[i]
    }
    for k in 0..<size {
      if k == i {
        continue
      }
      let r = rows[k]
      for j in (i + 1)..<=size {
        r[j] -= r[i] * row[j]
      }
    }
  }
  Some(rows.map(row => row[size]))
}

///|
// A slice through an encounter sees just one zero with the sum
// of the orders. Try both directions along the slice. An incorrect
// assignment still has to pass the full product identity.
fn branch_positions(
  row : Array[(Double, Int32)],
  orders : Array[Int32],
) -> Array[Double]? {
  for reverse in [false, true] {
    let positions = []
    let mut j = 0
    for i in 0..<row.length() {
      let (t, order) = row[if reverse { row.length() - 1 - i } else { i }]
      let mut remaining = order
      while remaining > 0 && j < orders.length() {
        remaining -= orders[j]
        positions.push(t)
        j += 1
      }
      if remaining != 0 {
        break
      }
    } nobreak {
      if j == orders.length() {
        return Some(positions)
      }
    }
  }
  None
}

///|
// For a zero of multiplicity m, the (m-1)st transverse derivative
// has a simple root. Implicit differentiation gives its slope at
// the end of the span. The common derivative scale cancels.
fn end_slope(s : @nurbs.Surface, t : Double, m : Int32, last : Bool) -> Double? {
  guard s.u.degree + 1 == s.net.length() && s.v.degree + 1 == s.net[0].length() else {
    // Recover the local end jet on the one cell containing the
    // root, then convert its derivative back to the full chart.
    let us = s.u.breaks()
    let vs = s.v.breaks()
    let i = if last { us.length() - 1 } else { 1 }
    let a = us[i - 1]
    let b = us[i]
    for j in 1..<vs.length() {
      let c = vs[j - 1]
      let d = vs[j]
      if t >= c && t <= d {
        let cell = s.trim(a, b, c, d) catch { _ => return None }
        guard cell.u.degree + 1 == cell.net.length() &&
          cell.v.degree + 1 == cell.net[0].length() &&
          end_slope(cell, (t - c) / (d - c), m, last) is Some(slope) else {
          return None
        }
        return Some(slope * (d - c) / (b - a))
      }
    }
    return None
  }
  fn row(i : Int32) {
    let mut x = s.net[i].map(p => p.point.z * p.weight)
    for _ in 1..<m {
      x = Array::makei(x.length() - 1, k => x[k + 1] - x[k])
    }
    x
  }
  let y = row(if last { s.u.degree } else { 0 })
  let z = row(if last { s.u.degree - 1 } else { 1 })
  let dx = view_value(z.mapi((j, q) => q - y[j]), t) * s.u.degree.to_double()
  let dy = view_value(Array::makei(y.length() - 1, k => y[k + 1] - y[k]), t) *
    (y.length() - 1).to_double()
  if dy == 0 {
    None
  } else {
    Some(if last { dx / dy } else { -dx / dy })
  }
}

///|
// A subset of the roots may exchange places. For a line the left
// tangent predicts the far endpoint. For a quadratic each tangent
// predicts the same middle pole. Pair equal orders by sorting those
// predictions, then test the complete product as for every other fit.
fn paired_ends(
  s : @nurbs.Surface,
  first : Array[(Double, Int32)],
  last : Array[(Double, Int32)],
  n : Int32,
  r : Double,
  q : Double,
) -> Array[Double]? {
  fn ranked(
    row : Array[(Double, Int32)],
    right : Bool,
  ) -> Array[(Int32, Double, Int32)]? {
    let keys = []
    for i, (t, m) in row {
      let w = 1.0 - t + q * t
      let h = q * t / w
      let value = if right && n == 1 {
        h
      } else {
        guard end_slope(s, t, m, right) is Some(d) else { return None }
        let speed = if right { -r } else { 1 / r }
        h + speed * q * d / (n.to_double() * w * w)
      }
      keys.push((m, value, i))
    }
    keys.sort()
    Some(keys)
  }
  guard ranked(first, false) is Some(l) && ranked(last, true) is Some(h) else {
    return None
  }
  let xs = Array::make(l.length(), 0.0)
  for k, (m, _, i) in l {
    guard h[k].0 == m else { return None }
    xs[i] = last[h[k].2].0
  }
  Some(xs)
}

///|
fn propose_factors(
  s : @nurbs.Surface,
  orders : Array[Int32],
  n : Int32,
  r : Double,
  q : Double,
  swap~ : Int32 = 0,
  ends~ : Array[Double]? = None,
  boundary~ : Bool = false,
  cache~ : Map[(Int32, Int32), Array[Double]?] = {},
) -> Array[RootGraph]? {
  let stations = []
  for i in 0..<=(2 * n) {
    if boundary && i != 0 && i != 2 * n {
      continue
    }
    if i == 2 * n && ends is Some(xs) {
      stations.push(xs)
      continue
    }
    let t = i.to_double() / (2 * n).to_double()
    let key = (n, i)
    if !cache.contains(key) {
      let row = branch_slice(s, t / (r * (1 - t) + t))
      cache[key] = branch_positions(row, orders)
    }
    guard cache[key] is Some(values) else { return None }
    stations.push(if swap > 0 && i >= swap { values.rev() } else { values })
  }
  let graphs = []
  for j, order in orders {
    let values = stations.map(row => {
      let t = row[j]
      q * t / (1 - t + q * t)
    })
    let (a, b) = if boundary {
      let b = if n == 1 {
        values
      } else {
        let l = stations[0][j]
        let h = stations[1][j]
        guard end_slope(s, l, order, false) is Some(dx) &&
          end_slope(s, h, order, true) is Some(dy) else {
          return None
        }
        let x = 1.0 - l + q * l
        let y = 1.0 - h + q * h
        // In the trial chart each endpoint derivative determines
        // the middle quadratic pole. Average the two estimates.
        let first = values[0] + q * dx / (2.0 * r * x * x)
        let last = values[1] - q * r * dy / (2.0 * y * y)
        [values[0], (first + last) / 2, values[1]]
      }
      (Array::make(n + 1, 1.0), b)
    } else {
      guard root_ratio(values) is Some(pair) else { return None }
      pair
    }
    for i, x in a {
      guard x.is_finite() && b[i] > 0 && b[i] < x else { return None }
    }
    graphs.push(RootGraph::{
      a: a.mapi((i, x) => @math.pow(r, i.to_double()) * (q * (x - b[i]) + b[i])),
      b: b.mapi((i, y) => @math.pow(r, i.to_double()) * y),
      order,
      positive: true,
    })
  }
  Some(graphs)
}
