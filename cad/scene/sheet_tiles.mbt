///|
// When both partitions change, no original face need contain a
// complete replacement. Refine full tensor faces at the union of
// boundary stations. This grid exists only during correspondence.
priv struct SheetTile {
  owner : Int32
  support : @nurbs.Surface
}

///|
fn sheet_tiles(
  body : @brep.Body,
  ids : Array[Int32],
  points : Array[Vec],
) -> Array[SheetTile] raise {
  let tiles = []
  for i in ids {
    let f = body.faces[i]
    guard f.surface is Spline(net) && f.loops.length() == 1 else {
      fail("Expected a whole tensor patch")
    }
    let s = if f.positive { net } else { net.transpose() }
    let t = s.transpose()
    let expected = [t.iso(0), s.iso(1)]
    for c in [t.iso(1), s.iso(0)] {
      expected.append(recovery_spans(Rational(c, 1, 0)))
    }
    guard sheet_boundaries_agree(sheet_perimeter(body, [i]), expected) else {
      fail("A trim crosses the common grid")
    }
    fn breaks(q : @nurbs.Surface) -> Array[Double] {
      let xs = [0.0, 1.0]
      for h in [0.0, 1] {
        let edge = q.iso(h)
        for p in points {
          if p.sub(edge.poles[0].point).length() < 1.0e-7 ||
            p.sub(edge.poles[edge.poles.length() - 1].point).length() < 1.0e-7 {
            continue
          }
          let x = edge.project(p)
          if x > 0 &&
            x < 1 &&
            edge.at(x).point.sub(p).length() <= 1.0e-7 &&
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
          owner: i,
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
    if p.point.sub(a.net[0][0].point).length() > 1.0e-7 {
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
fn sheet_grid(
  before : @brep.Body,
  after : @brep.Body,
  left : Array[Int32],
  right : Array[Int32],
) -> Array[(Int32, Int32)] raise {
  let points = []
  for (body, ids) in [(before, left), (after, right)] {
    for i in ids {
      for wire in body.faces[i].loops {
        for e in wire {
          let edge = body.edges[e.edge]
          points.push(
            body.vertices[if e.forward { edge.start } else { edge.end }],
          )
        }
      }
    }
  }
  let a = sheet_tiles(before, left, points)
  let b = sheet_tiles(after, right, points)
  guard a.length() == b.length() else { fail("Unpaired surface cells") }
  let pairs = []
  let used = Array::make(b.length(), false)
  for tile in a {
    let matches = []
    for j, t in b {
      if same_tile(tile.support, t.support) {
        matches.push(j)
      }
    }
    guard matches is [j] && !used[j] else { fail("Ambiguous surface cell") }
    used[j] = true
    let key = (tile.owner, b[j].owner)
    if !pairs.contains(key) {
      pairs.push(key)
    }
  }
  pairs
}
