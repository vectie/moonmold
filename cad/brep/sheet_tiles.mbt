///|
// When both partitions change, no original face need contain a
// complete replacement. Refine supports at their shared stations.
// The support grid bounds possible pairs. Only retained area counts.
priv struct SheetTile {
  owner : Int32
  support : @nurbs.Surface
}

///|
fn sheet_tiles(
  supports : Array[SheetTile],
  points : Array[(Vec, Vec)],
) -> Array[SheetTile] raise {
  let tiles = []
  for tile in supports {
    let s = tile.support
    let t = s.transpose()
    fn breaks(q : @nurbs.Surface) -> Array[Double] raise {
      let xs = [0.0, 1.0]
      for h in [0.0, 1] {
        let edge = q.iso(h)
        for (p, n) in points {
          if p.sub(edge.poles[0].point).length() < EPS ||
            p.sub(edge.poles[edge.poles.length() - 1].point).length() < EPS {
            continue
          }
          // A corner of a transverse wall can lie on one chart's
          // boundary but inside the other. It cannot divide the skin.
          let x = recovery_station(edge, p)
          if x > 0 &&
            x < 1 &&
            edge.at(x).point.sub(p).length() <= EPS &&
            q.at(h, x).normal().cross(n).length() <= EPS &&
            !xs.any(a => (a - x).abs() < 1.0e-11) {
            xs.push(x)
          }
        }
      }
      xs.sort()
      xs
    }
    let us = breaks(t)
    let vs = breaks(s)
    for j in 1..<us.length() {
      for k in 1..<vs.length() {
        tiles.push(SheetTile::{
          owner: tile.owner,
          support: s.trim(us[j - 1], us[j], vs[k - 1], vs[k]),
        })
      }
    }
  }
  tiles
}

///|
fn same_tile(a : @nurbs.Surface, b : @nurbs.Surface) -> Bool raise {
  // Both supports now face outwards. Only the four positive chart
  // rotations are admissible.
  let u = b.net.length() - 1
  let v = b.net[0].length() - 1
  for
    (side, p) in [
      (@nurbs.U0, b.net[0][0]),
      (V0, b.net[u][0]),
      (U1, b.net[u][v]),
      (V1, b.net[0][v]),
    ] {
    if p.point.sub(a.net[0][0].point).length() > EPS {
      continue
    }
    let other = b.oriented(side, true, side is (U1 | V0))
    if equivalent_patch(a, other) {
      return true
    }
  }
  false
}

///|
fn sheet_candidates(
  left : Array[SheetTile],
  right : Array[SheetTile],
) -> Array[(Int32, Int32)]? raise {
  let points : Array[(Vec, Vec)] = []
  for tiles in [left, right] {
    for tile in tiles {
      let s = tile.support
      for u in [0.0, 1.0] {
        for v in [0.0, 1.0] {
          let frame = s.at(u, v)
          let p = frame.point
          let n = frame.normal()
          if !points.any(q => near(p, q.0) && n.cross(q.1).length() <= EPS) {
            points.push((p, n))
          }
        }
      }
    }
  }
  let a = sheet_tiles(left, points)
  let b = sheet_tiles(right, points)
  let candidates = []
  let used = Array::make(b.length(), false)
  for tile in a {
    let mut found = false
    for j, t in b {
      if same_tile(tile.support, t.support) {
        found = true
        used[j] = true
        let key = (tile.owner, t.owner)
        if !candidates.contains(key) {
          candidates.push(key)
        }
      }
    }
    guard found else { return None }
  }
  guard used.all(t => t) else { return None }
  Some(candidates)
}

///|
fn sheet_grid(
  before : Body,
  after : Body,
  left : Array[Int32],
  right : Array[Int32],
) -> Array[(Int32, Int32)] raise {
  fn compare(restrict : Bool) -> Array[(Int32, Int32)]? raise {
    sheet_candidates(
      sheet_supports(before, left, restrict, after),
      sheet_supports(after, right, restrict, before),
    )
  }
  let candidates = match compare(false) {
    Some(pairs) => pairs
    None => {
      guard compare(true) is Some(pairs) else {
        return curved_partitions(before, after, left, right)
      }
      pairs
    }
  }
  verify_regions(before, after, left, right, candidates, check_support=false)
}

///|
fn verify_regions(
  before : Body,
  after : Body,
  left : Array[Int32],
  right : Array[Int32],
  candidates : Array[(Int32, Int32)],
  check_support~ : Bool,
) -> Array[(Int32, Int32)] raise {
  let pairs = []
  // When the proposals come from overlap alone, each component must
  // also establish its own support. An unreduced graph cannot repair
  // a failed parent. Grid candidates already passed tile comparison.
  let offset = before.faces.length()
  let nodes = left + right.map(j => j + offset)
  let groups = connected(nodes, n => {
    let out = []
    for (i, j) in candidates {
      if n == i {
        out.push(j + offset)
      }
      if n == j + offset {
        out.push(i)
      }
    }
    out
  })
  guard !check_support || groups.length() > 1 else {
    fail("Changed partition interior")
  }
  for group in groups {
    let l = group.filter(i => i < offset)
    let r = group.filter(i => i >= offset).map(i => i - offset)
    // Exact face matches can split one support into several remaining
    // islands. Each must have a unique partner with the same rims.
    let available = sheet_islands(after, r)
    for source in sheet_islands(before, l) {
      let matches = []
      for k, target in available {
        if sheet_boundaries_agree(source.1.copy(), target.1.copy()) {
          matches.push(k)
        }
      }
      guard matches is [k] else { fail("Changed or ambiguous sheet perimeter") }
      let target = available.remove(k)
      if check_support {
        let a = sheet_supports(before, source.0, false, after)
        let b = sheet_supports(after, target.0, false, before)
        guard partition_support(a, b, source.1, target.1) else {
          fail("Changed span interior")
        }
      }
      for pair in partition_owners(before, source.0, after, target.0) {
        guard candidates.contains(pair) else {
          fail("Inconsistent trim ownership")
        }
        pairs.push(pair)
      }
    }
    guard available.is_empty() else { fail("Unexpected sheet region") }
  }
  guard !check_support || pairs.length() == candidates.length() else {
    fail("Inconsistent span ownership")
  }
  pairs
}
