///|
fn double_period(s : @nurbs.Surface) -> Bool {
  closes_u(s) && closes_u(s.transpose())
}

///|
// The coordinates live on the universal cover. A local parameter t
// maps to start + t * width, reduced modulo one on the original net.
priv struct ClosedTile {
  u : Double
  v : Double
  width : Double
  height : Double
  region : ClosedRegion
}

///|
priv enum ClosedRegion {
  Intact(Array[SheetLoop])
  Clipped(Array[Array[Side]])
}

///|
fn ClosedTile::support(
  tile : ClosedTile,
  s : @nurbs.Surface,
) -> @nurbs.Surface raise {
  if tile.region is Clipped(_) {
    return half_window(half_window(s, tile.u).transpose(), tile.v).transpose()
  }
  let col = periodic_window(s, tile.u, tile.width)
  periodic_window(col.transpose(), tile.v, tile.height).transpose()
}

///|
// Find two clear cuts on a circle. Use the ordinary half turns when
// possible. Otherwise place cuts in distinct gaps or on either side
// of the largest gap. No opening may touch an artificial chart edge.
fn closed_cuts(ranges : Array[(Double, Double)]) -> (Double, Double)? {
  let intervals = []
  for (a, b) in ranges {
    guard b - a < 1 - 4 * EPS else { return None }
    let lo = a - a.floor()
    let hi = b - a.floor()
    intervals.push((lo, hi.min(1)))
    if hi >= 1 {
      intervals.push((0.0, hi - 1))
    }
  }
  if intervals.all(r => {
      r.0 > EPS && r.1 < 1 - EPS && (r.1 < 0.5 - EPS || r.0 > 0.5 + EPS)
    }) {
    return Some((0, 0.5))
  }
  intervals.sort_by((a, b) => a.0.compare(b.0))
  let gaps = []
  let mut end = intervals[0].1
  for (lo, hi) in intervals {
    if lo - end > 4 * EPS {
      gaps.push((end, lo - end))
    }
    end = end.max(hi)
  }
  let gap = 1.0 + intervals[0].0 - end
  if gap > 4 * EPS {
    gaps.push((end, gap))
  }
  gaps.sort_by((a, b) => b.1.compare(a.1))
  guard gaps is [(a, w), ..] else { return None }
  if w > 0.5 + 4 * EPS {
    let start = a + (w - 0.5) / 2
    return Some((start, start + 0.5))
  }
  if gaps.length() == 1 {
    return Some((a + w / 3, a + 2 * w / 3))
  }
  let x = a + w / 2
  let y = gaps[1].0 + gaps[1].1 / 2
  Some((x.min(y), x.max(y)))
}

///|
fn closed_grid(
  a : Double,
  b : Double,
  c : Double,
  d : Double,
) -> Array[ClosedTile] {
  let tiles : Array[ClosedTile] = []
  for (y, h) in [(c, d - c), (d, 1 - (d - c))] {
    for (x, w) in [(a, b - a), (b, 1 - (b - a))] {
      tiles.push({ u: x, v: y, width: w, height: h, region: Intact([]), })
    }
  }
  tiles
}

///|
// U varies first, then V. Translate each complete UV loop by whole
// turns before checking it in its owning tile, so equivalent copies
// collide and an opening across either original seam stays one loop.
fn closed_tiles(
  s : @nurbs.Surface,
  input : Array[SheetLoop],
) -> Array[ClosedTile] raise {
  fn extent(loop_ : SheetLoop, axis : Vec) -> (Double, Double) raise {
    let mut low = 1.0e100
    let mut high = -1.0e100
    guard !loop_.edges.is_empty() else {
      fail("Expected named openings on a closed sheet")
    }
    for edge in loop_.edges {
      edge.validate()
      let (a, b) = Curve::Rational(edge, 0, 1).cut_range(v(0, 0, 0), axis)
      low = low.min(a)
      high = high.max(b)
    }
    (low, high)
  }
  let us = input.map(w => extent(w, v(1, 0, 0)))
  let vs = input.map(w => extent(w, v(0, 1, 0)))
  guard !input.any(w => w.outer) &&
    closed_cuts(us) is Some((a, b)) &&
    closed_cuts(vs) is Some((c, d)) else {
    return clip_closed_sheet(s, input)
  }
  // Clear cuts are arbitrary within the gap. Symmetric hole bounds
  // can put the midpoint a few ulps off a support knot. Choose the
  // actual station before mapping the hole and both adjacent windows.
  fn station(x : Double, basis : @nurbs.Basis) {
    let turn = x.floor()
    for knot in basis.knots {
      let t = turn + knot
      if (t - x).abs() < 1.0e-12 {
        return t
      }
    }
    x
  }
  let a = station(a, s.u)
  let b = station(b, s.u)
  let c = station(c, s.v)
  let d = station(d, s.v)
  let tiles = closed_grid(a, b, c, d)
  let buckets : Array[Array[SheetLoop]] = tiles.map(_ => [])
  for i, loop_ in input {
    let dx = (us[i].0 - a).floor()
    let dy = (vs[i].0 - c).floor()
    let col = if us[i].0 - dx < b { 0 } else { 1 }
    let row = if vs[i].0 - dy < d { 0 } else { 2 }
    let tile = tiles[row + col]
    let edges = loop_.edges.map(edge => {
      @nurbs.curve(
        edge.basis,
        edge.poles.map(p => {
          let q = p.point
          {
            ..p,
            point: v(
              (q.x - dx - tile.u) / tile.width,
              (q.y - dy - tile.v) / tile.height,
              q.z,
            ),
          }
        }),
      )
    })
    buckets[row + col].push({ ..loop_, edges, })
  }
  tiles.mapi((i, tile) => {
    ..tile,
    region: Intact(verify_sheet_loops(buckets[i])),
  })
}

///|
fn closed_layout(
  s : @nurbs.Surface,
  input : Array[SheetLoop],
) -> Array[ClosedTile]? raise {
  guard double_period(s) else { return None }
  // Preserve the original single-chart path for ordinary local disks.
  if input.any(w => w.outer && w.name != "/band") &&
    input.all(w => {
      w.edges.all(e => {
        e.poles.all(p => {
          p.point.x > EPS &&
          p.point.x < 1 - EPS &&
          p.point.y > EPS &&
          p.point.y < 1 - EPS
        })
      })
    }) {
    return None
  }
  Some(closed_tiles(s, input))
}
