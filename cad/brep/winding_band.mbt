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
    let low = left.min(right)
    guard (right - left).abs() * EPS < 1 else {
      fail("Cannot separate winding stations")
    }
    let mut u = (low - phase).floor() + 1 + phase
    while u < left.max(right) - 1.0e-12 {
      if u > low + 1.0e-12 {
        stops.push(curve.root(a, b, x, u))
      }
      guard u + 1 > u else { fail("Cannot separate winding stations") }
      u += 1
    }
    if b < 1 && (right - phase - (right - phase).round()).abs() < 1.0e-12 {
      stops.push(b)
    }
  }
  stops.sort()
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
  let crossings = [0.0, 1]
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
        crossings.append([a - a.floor(), b - b.floor()])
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
  if width > EPS {
    return phase
  }
  // No single crossing. Stay off all vertices and extrema and let
  // each band choose a local connection between consecutive hits.
  crossings.sort()
  for i in 1..<crossings.length() {
    let a = crossings[i - 1]
    let b = crossings[i]
    if b - a > width {
      width = b - a
      phase = (a + b) / 2
    }
  }
  guard width > EPS else { fail("Cannot separate winding stations") }
  phase
}

///|
// Retain a continuous lift of each rim. Only crossing records are
// sorted by height. Sorting the edges themselves would reverse folds.
priv struct TurnRim {
  pieces : Array[SheetUse]
  hits : Array[(Double, Int32, Bool)]
}

///|
fn turn_rim(ring : Array[SheetUse], phase : Double) -> TurnRim raise {
  let pieces = []
  let hits = []
  for edge in ring {
    for c in split_turns(edge.curve, phase) {
      let p = c.at(0).point
      let dx = p.x - phase
      if (dx - dx.round()).abs() < 1.0e-10 {
        hits.push((p.y, pieces.length(), c.at(0.5).point.x > p.x))
      }
      pieces.push({ ..edge, curve: c, })
    }
  }
  guard !hits.is_empty() else { fail("Missing winding seam") }
  hits.sort_by((a, b) => a.0.compare(b.0))
  { pieces, hits, }
}

///|
// Start the traversal at the chosen crossing. Adjacent edges must
// stay together on the cover even when they leave the display turn.
fn TurnRim::walk(
  r : TurnRim,
  index : Int32,
  x : Double,
) -> Array[SheetUse] raise {
  let out : Array[SheetUse] = []
  let mut u = x
  for k in 0..<r.pieces.length() {
    let item = r.pieces[(index + k) % r.pieces.length()]
    let e = item.translate_u((u - item.curve.at(0).point.x).round())
    if out.last() is Some(prev) &&
      !near(prev.curve.at(1).point, e.curve.at(0).point) {
      fail("Broken winding rim")
    }
    out.push(e)
    u = e.curve.at(1).point.x
  }
  out
}

///|
// On a regular meridian each rim toggles sides at each crossing.
// Join only a consecutive lower exit and upper entry through material.
// Other branches of the same rim may pass above or below this gap.
fn connect_rims(
  low : TurnRim,
  high : TurnRim,
  phase : Double,
) -> Array[SheetUse] raise {
  let mut j = 0
  let mut best = EPS
  let mut picks = None
  for i, (y, a, right) in low.hits {
    while j < high.hits.length() && high.hits[j].0 <= y {
      j += 1
    }
    guard right && j < high.hits.length() else { continue }
    let (z, b, left_to_right) = high.hits[j]
    if !left_to_right &&
      z - y > best &&
      (i + 1 == low.hits.length() || low.hits[i + 1].0 > z) {
      best = z - y
      picks = Some((a, b))
    }
  }
  guard picks is Some((a, b)) else { fail("Collapsed sheet band") }
  let bottom = low.walk(a, phase)
  let top = high.walk(b, phase + 1)
  let p = bottom[0].curve.at(0).point
  let q = top[0].curve.at(0).point
  let r = bottom[bottom.length() - 1].curve.at(1).point
  let s = top[top.length() - 1].curve.at(1).point
  guard near(p.add(v(1, 0, 0)), r) && near(s.add(v(1, 0, 0)), q) else {
    fail("Broken winding rim")
  }
  bottom + [sheet_link(r, q)] + top + [sheet_link(s, p)]
}

///|
fn band_cycles(rings : Array[Array[SheetUse]]) -> Array[Array[SheetUse]] raise {
  let phase = meridian(rings)
  let result = []
  let up : Array[TurnRim] = []
  let down : Array[TurnRim] = []
  for ring in rings {
    let start = ring[0].curve.at(0).point
    let end = ring[ring.length() - 1].curve.at(1).point
    if near(start, end) {
      result.push(ring)
      continue
    }
    let delta = end.x - start.x
    guard (delta.abs() - 1).abs() < EPS else { fail("Ambiguous sheet winding") }
    let rim = turn_rim(ring, phase)
    if delta > 0 {
      up.push(rim)
    } else {
      down.push(rim)
    }
  }
  guard up.length() == down.length() else { fail("Unpaired winding rim") }
  // The first hit from the bottom orders disjoint essential loops,
  // even when a ray subsequently leaves and re-enters the material.
  for list in [up, down] {
    list.sort_by((a, b) => a.hits[0].0.compare(b.hits[0].0))
  }
  for i, low in up {
    result.push(connect_rims(low, down[i], phase))
  }
  result
}

///|
// The two artificial sides are reversed translates by one period.
// A physical vertical trim may now lie farther out than either side.
fn SheetLoop::cut_start(w : SheetLoop) -> Double {
  for c in w.edges {
    if w.connector(c) {
      return c.poles[0].point.x -
        (if c.poles[0].point.y < c.poles[c.poles.length() - 1].point.y {
          1
        } else {
          0
        })
    }
  }
  w.edges[0].poles[0].point.x
}

///|
pub fn SheetLoop::connector(
  w : SheetLoop,
  c : @nurbs.Curve,
  both~ : Bool = false,
) -> Bool {
  if w.name != "/band" {
    return false
  }
  // On a sleeve the two natural ends can be reversed translates in V.
  // Only a doubly periodic support identifies points in that direction.
  if both {
    guard c.poles.length() == 2 && !w.edges.is_empty() else { return false }
    try {
      let (i, j) = band_links(w)
      return c == w.edges[i] || c == w.edges[j]
    } catch {
      _ => return false
    }
  }
  let a = c.poles[0].point
  let b = c.poles[c.poles.length() - 1].point
  guard c.poles.all(p => (p.point.x - a.x).abs() < 1.0e-11) else {
    return false
  }
  let delta = v(if b.y < a.y { 1 } else { -1 }, 0, 0)
  w.edges.any(e => {
    near(e.poles[0].point, b.add(delta)) &&
    near(e.poles[e.poles.length() - 1].point, a.add(delta)) &&
    e.poles.all(p => (p.point.x - a.x - delta.x).abs() < 1.0e-11)
  })
}

///|
// All integer translations of [a,b] which can meet [lo,hi].
// The cover can run through several copies of the same strip.
fn turn_copies(
  a : Double,
  b : Double,
  lo : Double,
  hi : Double,
) -> Array[Double] {
  let first = (lo - b - EPS).ceil()
  let count = (hi - a + EPS).floor() - first + 1
  Array::makei(count.to_int().max(0), i => first + i.to_double())
}

///|
fn cover_limits(boundary : Array[Side]) -> (Double, Double) {
  let mut lo = 1.0e100
  let mut hi = -1.0e100
  for e in boundary {
    let (a, b) = e.curve.cut_range(v(0, 0, 0), v(1, 0, 0))
    lo = lo.min(a)
    hi = hi.max(b)
  }
  (lo, hi)
}

///|
fn cover_offsets(boundary : Array[Side], x : Double) -> Array[Double] {
  let (lo, hi) = cover_limits(boundary)
  turn_copies(x, x, lo, hi)
}

///|
/// Translates of the loop meeting the normalized periodic UV view.
/// Use the curve extrema, since a low-weight pole can lie far outside it.
pub fn SheetLoop::display_turns(w : SheetLoop) -> Array[Double] {
  if w.edges.is_empty() {
    return []
  }
  let (lo, hi) = cover_limits(
    w.edges.map(c => { curve: Rational(c, 0, 1), sources: [], }),
  )
  turn_copies(lo, hi, 0, 1)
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
  guard parts.any(e => {
    let p = e.curve.at(0.5)
    let x = p.x - start
    (x - x.round()).abs() > EPS &&
    cover_offsets(outer, p.x).any(dx => inside(outer, v(p.x + dx, p.y, 0)))
  }) else {
    fail("Opening lies outside the selected winding band")
  }
  let (lo, hi) = cover_limits(parts)
  for edge in band.edges {
    if band.connector(edge) {
      continue
    }
    let (a, b) = Curve::Rational(edge, 0, 1).cut_range(v(0, 0, 0), v(1, 0, 0))
    for k in turn_copies(a, b, lo, hi) {
      let c = Curve::Rational(remap_u(edge, k, 1), 0, 1)
      for part in parts {
        let mut contact = false
        crossings(c, part.curve, _ => contact = true)
        guard !contact else { fail("Opening crosses a winding rim") }
      }
    }
  }
}
