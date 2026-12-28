///|
// Put a vertex at every turn of the cover before assigning incidence.
// The two directions of a split section always get opposite IDs.
fn split_turns(c : @nurbs.Curve) -> Array[@nurbs.Curve] raise {
  let curve = Curve::Rational(c, 0, 1)
  let x = v(1, 0, 0)
  let ts = curve.extrema(x)
  let stops = [0.0]
  for j in 1..<ts.length() {
    let a = ts[j - 1]
    let b = ts[j]
    let left = curve.at(a).x
    let right = curve.at(b).x
    let u = left.min(right).floor() + 1
    if u < left.max(right) - 1.0e-12 && u > left.min(right) + 1.0e-12 {
      stops.push(curve.root(a, b, x, u))
    }
    if b < 1 && (right - right.round()).abs() < 1.0e-12 {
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
// A walk with winding number one is a rim, not a disc. Pair increasing
// and decreasing runs at the same meridian. The two connectors are
// solely a UV drawing cut and carry neither a rim ID nor a section ID.
fn band_cycles(rings : Array[Array[SheetUse]]) -> Array[Array[SheetUse]] raise {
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
    let edges = ring.map(e => {
      let a = e.curve.at(0).point.x
      let b = e.curve.at(1).point.x
      let path = e.side().curve
      let ts = path.extrema(v(1, 0, 0))
      for k in 1..<ts.length() {
        guard (path.at(ts[k]).x - path.at(ts[k - 1]).x) * delta > 0 else {
          fail("Folded winding section")
        }
      }
      e.translate_u(-((a + b) * 0.5).floor())
    })
    edges.sort_by((x, y) => {
      (x.curve.at(0).point.x * delta).compare(y.curve.at(0).point.x * delta)
    })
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
// The generated /band marker is reserved to the kernel. Its vertical
// connectors never produce material. Split the physical rims at U=1/2
// and add one matching chart edge at each end of each bounded patch.
fn winding_layout(s : @nurbs.Surface, band : SheetLoop) -> PeriodicLayout raise {
  let (verified, _) = band.check()
  let strips = []
  for start in [0.0, 0.5] {
    let sides : Array[Side] = []
    let left = []
    let right = []
    for i, c in verified.edges {
      let path = Curve::Rational(c, 0, 1)
      let a = path.at(0).x
      let b = path.at(1).x
      if (a - b).abs() < 1.0e-12 {
        continue
      }
      let stops = [0.0, 1.0]
      if a.min(b) < 0.5 - 1.0e-12 && a.max(b) > 0.5 + 1.0e-12 {
        stops.insert(1, path.root(0, 1, v(1, 0, 0), 0.5))
      }
      for j in 1..<stops.length() {
        let u = stops[j - 1]
        let w = stops[j]
        let x = path.at((u + w) / 2).x
        if x < start || x > start + 0.5 {
          continue
        }
        let uv = remap_u(subcurve_uv(c, u, w), -2 * start, 2)
        for p in [uv.at(0).point, uv.at(1).point] {
          if p.x.abs() < 1.0e-10 {
            left.push(p.y)
          }
          if (p.x - 1).abs() < 1.0e-10 {
            right.push(p.y)
          }
        }
        sides.push({
          curve: Rational(uv, 0, 1),
          sources: ["band/" + i.to_string()],
        })
      }
    }
    for (x, ys) in [(0.0, left), (1.0, right)] {
      ys.sort()
      guard ys is [lo, hi] && hi > lo else { fail("Missing band endpoint") }
      let p = v(x, lo, 0)
      let q = v(x, hi, 0)
      sides.push({
        curve: if x == 0 {
          Line(q, p)
        } else {
          Line(p, q)
        },
        sources: [],
      })
    }
    strips.push(PeriodicBand::{ start, faces: regions(sides), })
  }
  { surface: s, axis: 1, bands: strips, }
}
