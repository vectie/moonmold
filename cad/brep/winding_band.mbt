///|
// Put a vertex at the chosen meridian. Both fragments of an edge
// retain the same signed section ID until the band is materialized.
fn split_turns(c : @nurbs.Curve, phase : Double) -> Array[@nurbs.Curve] raise {
  let curve = Curve::Rational(c, 0, 1)
  let x = v(1, 0, 0)
  let ts = curve.extrema(x)
  let stops = [0.0]
  for j in 1..<ts.length() {
    let a = ts[j - 1]
    let b = ts[j]
    let left = curve.at(a).x
    let right = curve.at(b).x
    let u = (left.min(right) - phase).floor() + 1 + phase
    if u < left.max(right) - 1.0e-12 && u > left.min(right) + 1.0e-12 {
      stops.push(curve.root(a, b, x, u))
    }
    if b < 1 && (right - phase - (right - phase).round()).abs() < 1.0e-12 {
      stops.push(b)
    }
  }
  stops.push(1)
  let pieces = []
  for i in 1..<stops.length() {
    pieces.push(subcurve_uv(c, stops[i - 1], stops[i]))
  }
  pieces
}

///|
fn sheet_link(p : Vec, q : Vec) -> SheetUse raise {
  let c = @nurbs.curve(@nurbs.bezier(1), [
    { point: p, weight: 1, },
    { point: q, weight: 1, },
  ])
  { curve: c, rim: None, seam: 0, span: (0, 1), }
}

///|
// Locate a meridian crossed exactly once by each winding rim. Between
// consecutive projected extrema the number of crossings is constant.
// Avoid reverse runs, so a fold may pass through the authored U seam.
fn meridian(rings : Array[Array[SheetUse]]) -> Double raise {
  let forbidden = []
  let events = [0.0, 1]
  for ring in rings {
    let delta = ring[ring.length() - 1].curve.at(1).point.x -
      ring[0].curve.at(0).point.x
    if delta.abs() < 0.5 {
      continue
    }
    for edge in ring {
      let c = edge.side().curve
      let ts = c.extrema(v(1, 0, 0))
      for j in 1..<ts.length() {
        let a = c.at(ts[j - 1]).x
        let b = c.at(ts[j]).x
        if (b - a) * delta > 0 {
          continue
        }
        let low = a.min(b)
        let lo = low - low.floor()
        let hi = lo + (b - a).abs()
        forbidden.push((lo, hi))
        events.push(lo)
        events.push(hi - hi.floor())
      }
    }
  }
  fn available(x : Double) {
    !forbidden.any(range => {
      let (lo, hi) = range
      (x >= lo - EPS && x <= hi + EPS) ||
      (x + 1 >= lo - EPS && x + 1 <= hi + EPS)
    })
  }
  if available(0) {
    return 0
  }
  events.sort()
  let mut width = 0.0
  let mut phase = 0.0
  for i in 1..<events.length() {
    let x = events[i - 1]
    let y = events[i]
    let mid = (x + y) / 2
    if y - x > width && available(mid) {
      width = y - x
      phase = mid
    }
  }
  guard width > EPS else {
    fail("Winding rims need a common single-crossing meridian")
  }
  phase
}

///|
// A walk with winding number one is a rim. Preserve traversal order
// through folds and rotate only the starting vertex. The two connectors
// close the display window and carry neither a rim ID nor a section ID.
fn band_cycles(rings : Array[Array[SheetUse]]) -> Array[Array[SheetUse]] raise {
  let phase = meridian(rings)
  let result = []
  let up : Array[Array[SheetUse]] = []
  let down : Array[Array[SheetUse]] = []
  fn first(r : Array[SheetUse]) {
    r[0].curve.at(0).point
  }
  fn last(r : Array[SheetUse]) {
    r[r.length() - 1].curve.at(1).point
  }
  for ring in rings {
    if near(first(ring), last(ring)) {
      result.push(ring)
      continue
    }
    let delta = last(ring).x - first(ring).x
    guard (delta.abs() - 1).abs() < EPS else { fail("Ambiguous sheet winding") }
    let forward = delta > 0
    let pieces = []
    for edge in ring {
      for c in split_turns(edge.curve, phase) {
        let item = { ..edge, curve: c, }
        pieces.push(item.translate_u(-(c.at(0.5).point.x - phase).floor()))
      }
    }
    let origin = if forward { phase } else { phase + 1 }
    guard pieces.search_by(e => (e.curve.at(0).point.x - origin).abs() < 1.0e-10)
      is Some(index) else {
      fail("Missing winding seam")
    }
    let edges = pieces[index:].to_owned() + pieces[:index].to_owned()
    for i in 1..<edges.length() {
      guard near(edges[i - 1].curve.at(1).point, edges[i].curve.at(0).point) else {
        fail("Broken winding rim")
      }
    }
    if forward {
      up.push(edges)
    } else {
      down.push(edges)
    }
  }
  guard up.length() == down.length() else { fail("Unpaired winding rim") }
  up.sort_by((a, b) => first(a).y.compare(first(b).y))
  down.sort_by((a, b) => last(a).y.compare(last(b).y))
  for i, low in up {
    let high = down[i]
    guard first(low).y < last(high).y else { fail("Collapsed sheet band") }
    result.push(
      low +
      [sheet_link(last(low), first(high))] +
      high +
      [sheet_link(last(high), first(low))],
    )
  }
  result
}

///|
// /band is reserved for a closed walk cut open for display. The two
// depth edges on its meridian do not belong to the physical support.
fn SheetLoop::cut_start(w : SheetLoop) -> Double {
  let mut lo = w.edges[0].poles[0].point.x
  for edge in w.edges {
    lo = lo.min(edge.poles[0].point.x)
  }
  lo
}

///|
pub fn SheetLoop::connector(w : SheetLoop, c : @nurbs.Curve) -> Bool {
  if w.name != "/band" {
    return false
  }
  let x = c.poles[0].point.x
  let start = w.cut_start()
  ((x - start).abs() < 1.0e-11 || (x - start - 1).abs() < 1.0e-11) &&
  c.poles.all(p => (p.point.x - x).abs() < 1.0e-11)
}

///|
// Holes are checked on the continuous cover. Test a point away from
// the diagram cut and compare against physical rims in adjacent turns.
fn SheetLoop::contains_hole(
  band : SheetLoop,
  parts : Array[Side],
) -> Unit raise {
  let outer = band.edges.map(c => Side::{
    curve: Rational(c, 0, 1),
    sources: [],
  })
  let start = band.cut_start()
  let probe = parts.map(e => align_turn(e.curve.at(0.5), v(start + 0.5, 0, 0)))
  guard probe.any(p => {
    p.x > start + EPS && p.x < start + 1 - EPS && inside(outer, p)
  }) else {
    fail("Opening lies outside the selected winding band")
  }
  for edge in band.edges {
    if band.connector(edge) {
      continue
    }
    for k in [-1.0, 0.0, 1.0] {
      let c = Curve::Rational(remap_u(edge, k, 1), 0, 1)
      for part in parts {
        let mut contact = false
        crossings(c, part.curve, _ => contact = true)
        guard !contact else { fail("Opening crosses a winding rim") }
      }
    }
  }
}
