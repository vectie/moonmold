///|
// Near a cusp use the signed square root of the longitudinal
// coordinate. Elsewhere use ordinary implicit graphs, even when
// a distant branch returns over the same longitudinal interval.
priv struct CuspWindow {
  a : Double
  b : Double
  c : Double
  d : Double
}

///|
fn CuspWindow::place(
  box : CuspWindow,
  path : @nurbs.Curve,
  swap : Bool,
  forward : Bool,
) -> @nurbs.Curve raise {
  let poles = path.poles.map(p => {
    let x = if swap { p.point.y } else { p.point.x }
    let y = if swap { p.point.x } else { p.point.y }
    {
      ..p,
      point: v(box.a + (box.b - box.a) * x, box.c + (box.d - box.c) * y, 0),
    }
  })
  let uv = @nurbs.curve(path.basis, poles)
  if forward {
    uv
  } else {
    reversed_uv(uv)
  }
}

///|
// Isolate ordinary arcs by monotonicity. Check a whole quintic
// against the implicit equation using its Bernstein coefficients.
// A lower bound on the derivative converts this residual into a
// position bound. The free coordinate is linear on each span.
fn CuspWindow::regular(
  box : CuspWindow,
  net : Net,
  paths : Array[@nurbs.Curve],
  depth : Int32,
) -> Unit raise {
  let tol = 1.0e-13
  if net.0.all(r => r.all(x => x > tol)) || net.0.all(r => r.all(x => x < -tol)) {
    return
  }
  fn margin(a : Net) {
    if !a.monotone(tol) {
      return 0.0
    }
    let diff = a.du()
    let mut low = diff.0[0][0].abs()
    for row in diff.0 {
      for x in row {
        low = low.min(x.abs())
      }
    }
    low
  }
  let transposed = net.transpose()
  let m = margin(net)
  let n = margin(transposed)
  let low = m.max(n)
  // A nearly stationary corner can make a whole rectangle's
  // derivative bound too weak. Tighten the hull in both directions
  // before increasing the number of curve spans.
  let mut scale = 0.0
  for row in net.0 {
    for x in row {
      scale = scale.max(x.abs())
    }
  }
  if low == 0 || (depth > 0 && low * 16 < scale) {
    guard depth > 0 else { fail("Unresolved branch outside cusp") }
    let x = (box.a + box.b) / 2
    let y = (box.c + box.d) / 2
    for i, r in net.halves() {
      for j, col in r.transpose().halves() {
        let next = CuspWindow::{
          a: if j == 0 {
            box.a
          } else {
            x
          },
          b: if j == 0 {
            x
          } else {
            box.b
          },
          c: if i == 0 {
            box.c
          } else {
            y
          },
          d: if i == 0 {
            y
          } else {
            box.d
          },
        }
        next.regular(col.transpose(), paths, depth - 1)
      }
    }
    return
  }
  let swap = m >= n
  let graph = if swap { net } else { transposed }
  let positive = graph.0[1][0] > graph.0[0][0]
  let rows = graph.0.map(power)
  let cols = Array::makei(rows[0].0.length(), i => power(rows.map(r => r.0[i])))
  graph.graphs(tol, fn(sample) raise {
    let path = fit_quintics(0, 1, (lo, hi) => {
      let samples = Array::makei(6, i => {
        sample(lo + (hi - lo) * i.to_double() / 5)
      })
      let row = bernstein_controls(samples)
      let x = Poly([samples[0].x, samples[5].x - samples[0].x])
      for i, p in row {
        row[i] = v(x.value(i.to_double() / 5), p.y, 0)
      }
      // Preserve the implicit tangent at each endpoint. Otherwise an
      // extremum on a cell wall can become two nearby interior roots.
      for k in [0, 5] {
        let edge = samples[k]
        let j = if k == 0 { 1 } else { 4 }
        let dx = Poly(cols.map(c => c.value(edge.y))).diff().value(edge.x)
        let dy = Poly(cols.map(c => c.diff().value(edge.y))).value(edge.x)
        let y = edge.y - (row[j].x - edge.x) * dx / dy
        row[j] = v(row[j].x, y, 0)
      }
      // At a higher-order rim contact interpolation can move a
      // control point outside the chart. Constrain the hull before
      // bounding the complete residual, including both end jets.
      for k, p in row {
        row[k] = v(p.x, p.y.clamp(min=0, max=1), 0)
      }
      let y = power(row.map(p => p.y))
      let residual = cols
        .rev()
        .fold(init=Poly([0.0]), (r, c) => r.times(x).plus(c.substitute(y)))
      guard residual.controls().all(a => a.abs() < low * 1.0e-10) else {
        return None
      }
      Some(row)
    })
    paths.push(box.place(path, swap, positive != swap))
  })
}

///|
// Reconnect artificial seams only when one incoming edge has
// exactly one outgoing partner. Preserve all quintic spans without
// sampling and verify the assembled path on the original surface.
fn stitch_cusp(
  paths : Array[@nurbs.Curve],
  s : @nurbs.Surface,
  contacts : Array[Vec],
) -> Array[@nurbs.Curve] raise {
  let out = []
  let n = paths.length()
  let next = Array::make(n, -1)
  let prior = Array::make(n, -1)
  fn terminal(p : Vec) {
    contacts.any(t => t.sub(p).length() < 1.0e-10) ||
    p.x.abs() < 1.0e-10 ||
    p.y.abs() < 1.0e-10 ||
    (p.x - 1).abs() < 1.0e-10 ||
    (p.y - 1).abs() < 1.0e-10
  }
  for i, a in paths {
    let end = a.at(1).point
    if contacts.any(t => t.sub(end).length() < 1.0e-10) {
      continue
    }
    for j, b in paths {
      if end.sub(b.at(0).point).length() < 1.0e-10 {
        guard i != j && next[i] < 0 && prior[j] < 0 else {
          fail("Ambiguous cusp join")
        }
        next[i] = j
        prior[j] = i
      }
    }
  }
  let used = Array::make(n, false)
  for seed in 0..<n {
    if prior[seed] >= 0 {
      continue
    }
    guard terminal(paths[seed].at(0).point) else { fail("Open cusp chain") }
    let poles : Array[@nurbs.Pole] = []
    let knots = [0.0]
    let mut i = seed
    while i >= 0 {
      let path = paths[i]
      for k, p in path.poles {
        if k > 0 && (k - 1) % 5 == 0 {
          knots.append(Array::make(5, (knots.length() / 5).to_double()))
        }
        if k > 0 || poles.is_empty() {
          poles.push(p)
        }
      }
      used[i] = true
      i = next[i]
    }
    guard terminal(poles[poles.length() - 1].point) else {
      fail("Incomplete cusp chain")
    }
    let count = (knots.length() / 5).to_double()
    knots.append(Array::make(6, count))
    let path = @nurbs.curve(@nurbs.basis(5, knots.map(x => x / count)), poles)
    guard lift_trim(s, path).poles.all(p => p.point.z.abs() < EPS / 8) else {
      fail("Unresolved joined cusp")
    }
    out.push(path)
  }
  guard used.all(x => x) else { fail("Closed cusp chain") }
  out
}

///|
// Trace every remaining knot rectangle. Only artificial cuts can
// be joined. Keep all incident half-edges at a certified contact.
fn complete_branches(
  paths : Array[@nurbs.Curve],
  s : @nurbs.Surface,
  contacts : Array[Vec],
  covered? : CuspWindow,
) -> Array[@nurbs.Curve] raise {
  let us = s.u.breaks()
  let vs = s.v.breaks()
  if covered is Some(centre) {
    us.append([centre.a, centre.b])
    vs.append([centre.c, centre.d])
    us.sort()
    vs.sort()
  }
  for i in 1..<us.length() {
    for j in 1..<vs.length() {
      let box = CuspWindow::{ a: us[i - 1], b: us[i], c: vs[j - 1], d: vs[j], }
      if box.a == box.b ||
        box.c == box.d ||
        (
          covered is Some(centre) &&
          box.a >= centre.a &&
          box.b <= centre.b &&
          box.c >= centre.c &&
          box.d <= centre.d
        ) {
        continue
      }
      let part = s.trim(box.a, box.b, box.c, box.d)
      let net = Net::Net(
        part.net.map(row => {
          row.map(p => p.point.z * (p.weight / s.net[0][0].weight))
        }),
      )
      box.regular(net, paths, 10)
    }
  }
  stitch_cusp(paths, s, contacts)
}

///|
fn GapPolynomial::touch_charts(
  g : GapPolynomial,
  s : @nurbs.Surface,
  separate : Bool,
  tips : Array[Vec],
) -> Array[CoupledCusp]? {
  // A quintic must keep one pole free beyond the contact jet
  // to interpolate the far endpoint of the span.
  for k in 2..<=4 {
    guard 2 * k <= s.u.degree + s.v.degree else { break }
    for seed in [0.5, 0.2, 0.8] {
      guard g.touch_tip(v(seed, 0.5, 0), k) is Some(tip) else { continue }
      if separate {
        let p = s.at(tip.x, tip.y)
        if p.point.z.abs() < 1.0e-11 &&
          p.du.z.abs() + p.dv.z.abs() < 1.0e-10 &&
          !tips.any(t => (t.x - tip.x).abs() + (t.y - tip.y).abs() < 1.0e-10) {
          tips.push(tip)
        }
      }
      // A second zero can be lifted just above zero by rounding
      // during translation. Test the unshifted ridge first.
      if s.u.degree + s.v.degree >= 8 &&
        g.contacts(Poly([tip.y - tip.z * tip.x, tip.z])) is Some(charts) {
        return Some(charts)
      }
      if g.recognise(tip, contact=k) is Some(c) {
        return Some([c])
      }
    }
  }
  if g.curved_contacts() is Some(charts) {
    return Some(charts)
  }
  for i, a in tips {
    for j in 0..<i {
      if g.separator(a, tips[j]) is Some(charts) {
        return Some(charts)
      }
    }
  }
  None
}

///|
fn coupled_paths(
  s : @nurbs.Surface,
  separate~ : Bool = true,
) -> (Array[@nurbs.Curve], Bool)? raise {
  guard s.v.degree >= 2 && s.u.degree >= 2 && gap_polynomial(s) is Some(g) else {
    return None
  }
  let tips = []
  if g.touch_charts(s, separate, tips) is Some(charts) {
    return Some((touch_paths(charts, s), true))
  }
  guard s.v.degree >= 3 else { return None }
  // A third transverse branch may turn back into one of the
  // contact arms. Restrict the two-arm proof to a narrower band.
  let tried : Array[Double] = []
  for tip in tips {
    if tried.any(y => (y - tip.y).abs() < 1.0e-10) {
      continue
    }
    tried.push(tip.y)
    for radius in [0.16, 0.08, 0.04, 0.02] {
      let band = CuspWindow::{
        a: 0,
        b: 1,
        c: (tip.y - radius).max(0),
        d: (tip.y + radius).min(1),
      }
      let tile = s.trim(0, 1, band.c, band.d)
      guard gap_polynomial(tile) is Some(inner) &&
        inner.touch_charts(tile, true, []) is Some(charts) else {
        continue
      }
      let paths = touch_paths(charts, tile).map(p => band.place(p, false, true))
      let stops = charts.map(t => {
        v(t.tip.x, band.c + (band.d - band.c) * t.tip.y, 0)
      })
      return Some((complete_branches(paths, s, stops, covered=band), true))
    }
  }
  for seed in [0.5, 0.2, 0.8] {
    guard g.candidate(v(seed, 0.5, 0)) is Some(tip) else { continue }
    if g.recognise(tip) is Some(c) {
      return Some((c.paths(s), c.positive == (c.direction > 0)))
    }
    let point = s.at(tip.x, tip.y)
    guard point.point.z.abs() < 1.0e-11 &&
      point.du.z.abs() + point.dv.z.abs() < 1.0e-10 else {
      continue
    }
    // Shrink a window around the candidate until both arms can
    // be isolated there. All remaining cells must verify separately.
    for radius in [0.16, 0.08, 0.04, 0.02] {
      let centre = CuspWindow::{
        a: (tip.x - radius).max(0),
        b: (tip.x + radius).min(1),
        c: (tip.y - radius).max(0),
        d: (tip.y + radius).min(1),
      }
      let tile = s.trim(centre.a, centre.b, centre.c, centre.d)
      guard coupled_cusp(tile) is Some(cusp) else { continue }
      let paths = []
      for uv in cusp.paths(tile) {
        paths.push(
          centre.place(uv, false, cusp.positive == (cusp.direction > 0)),
        )
      }
      return Some((complete_branches(paths, s, [], covered=centre), true))
    }
  }
  // A high-order zero on a straight rim need not be a singular
  // point of the surface gap. At a regular transverse derivative,
  // split the graph at the wall and preserve the rim vertex.
  if separate && s.u.degree >= 3 {
    let stops = []
    for side in [0.0, 1.0] {
      let wall = if side == 0 {
        g.cols[0]
      } else {
        g.cols.fold(init=Poly([0.0]), (x, y) => x.plus(y))
      }
      for x in wall.roots() {
        guard x > 0 &&
          x < 1 &&
          wall.diff().value(x).abs() < 1.0e-10 &&
          wall.diff().diff().value(x).abs() < 1.0e-9 else {
          continue
        }
        let point = s.at(x, side)
        if point.point.z.abs() < 1.0e-12 && point.dv.z.abs() > EPS {
          stops.push(v(x, side, 0))
        }
      }
    }
    if !stops.is_empty() {
      let pieces = complete_branches([], s, stops)
      for p in stops {
        guard pieces.any(c => c.at(0).point.sub(p).length() < 1.0e-10) &&
          pieces.any(c => c.at(1).point.sub(p).length() < 1.0e-10) else {
          return None
        }
      }
      return Some((pieces, true))
    }
  }
  None
}
