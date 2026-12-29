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
  loops : Array[SheetLoop]
}

///|
fn ClosedTile::support(
  tile : ClosedTile,
  s : @nurbs.Surface,
) -> @nurbs.Surface raise {
  let col = periodic_window(s, tile.u, tile.width)
  periodic_window(col.transpose(), tile.v, tile.height).transpose()
}

///|
// Find two clear cuts on a circle. Use the ordinary half turns when
// possible. Otherwise place cuts in distinct gaps or on either side
// of the largest gap. No opening may touch an artificial chart edge.
fn closed_cuts(ranges : Array[(Double, Double)]) -> (Double, Double) raise {
  let intervals = []
  for (a, b) in ranges {
    guard b - a < 1 - 4 * EPS else {
      fail("No free chart cut through the closed sheet")
    }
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
    return (0, 0.5)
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
  guard gaps is [(a, w), ..] else {
    fail("Openings leave no clear cut around the sheet")
  }
  if w > 0.5 + 4 * EPS {
    let start = a + (w - 0.5) / 2
    return (start, start + 0.5)
  }
  if gaps.length() == 1 {
    return (a + w / 3, a + 2 * w / 3)
  }
  let x = a + w / 2
  let y = gaps[1].0 + gaps[1].1 / 2
  (x.min(y), x.max(y))
}

///|
// U varies first, then V. Translate each complete UV loop by whole
// turns before checking it in its owning tile, so equivalent copies
// collide and an opening across either original seam stays one loop.
fn closed_tiles(input : Array[SheetLoop]) -> Array[ClosedTile] raise {
  fn extent(loop_ : SheetLoop, axis : Vec) -> (Double, Double) raise {
    let mut low = 1.0e100
    let mut high = -1.0e100
    guard !loop_.outer && !loop_.edges.is_empty() else {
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
  let (a, b) = closed_cuts(us)
  let (c, d) = closed_cuts(vs)
  let tiles : Array[ClosedTile] = []
  for (y, h) in [(c, d - c), (d, 1 - (d - c))] {
    for (x, w) in [(a, b - a), (b, 1 - (b - a))] {
      tiles.push({ u: x, v: y, width: w, height: h, loops: [], })
    }
  }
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
    tile.loops.push({ ..loop_, edges, })
  }
  tiles.map(tile => { ..tile, loops: verify_sheet_loops(tile.loops), })
}

///|
fn closed_layout(
  s : @nurbs.Surface,
  input : Array[SheetLoop],
) -> Array[ClosedTile]? raise {
  if !input.any(w => w.outer) && double_period(s) {
    Some(closed_tiles(input))
  } else {
    None
  }
}
