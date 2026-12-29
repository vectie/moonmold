///|
/// One edge-connected result on a sheet. The contributing keys remain
/// available even when the result covers the entire original face.
#derive(ToJson)
pub struct SheetComponent {
  keys : Array[SheetPieceKey]
  loops : Array[SheetLoop]
  area_mm2 : Double
}

///|
fn SheetUse::continues(a : SheetUse, b : SheetUse) -> Bool {
  a.rim is Some((wa, ia, _, _)) &&
  b.rim is Some((wb, ib, _, _)) &&
  wa == wb &&
  ia == ib &&
  a.span.1 == b.span.0
}

///|
// Removing a seam also removes its endpoints on an unbroken rim.
// Recover the complete original interval once, preserving knots and
// weights even when the run crosses the cyclic start of the walk.
fn SheetDomain::coalesce(
  f : SheetDomain,
  ring : Array[SheetUse],
) -> Array[@nurbs.Curve] raise {
  if f.axis == 3 {
    // Preserve the closing link as the last edge on the cover.
    return ring.map(e => e.curve)
  }
  if f.axis != 0 {
    // Unrolling can put an artificial vertex in either natural end rim.
    // Join those intervals in cover coordinates, including across U=0.
    let first = ring.search_by(e => e.rim is None).unwrap_or(0)
    let out = []
    for k = 0; k < ring.length(); {
      let edge = ring[(first + k) % ring.length()]
      let mut j = k + 1
      if edge.rim is Some(("", i, _, _)) {
        while j < ring.length() &&
              ring[(first + j) % ring.length()].rim is Some(("", h, _, _)) &&
              i == h {
          j += 1
        }
      }
      if j == k + 1 {
        out.push(edge.curve)
      } else {
        let end = ring[(first + j - 1) % ring.length()]
        out.push(
          sheet_link(edge.curve.at(0).point, end.curve.at(1).point).curve,
        )
      }
      continue j
    }
    return out
  }
  let n = ring.length()
  let mut start = 0
  while start < n && ring[(start + n - 1) % n].continues(ring[start]) {
    start += 1
  }
  guard start < n else { fail("Circular sheet interval") }
  let edges = []
  let mut i = start
  while i < start + n {
    let first = ring[i % n]
    let mut last = i
    while last + 1 < start + n && ring[last % n].continues(ring[(last + 1) % n]) {
      last += 1
    }
    if last == i {
      edges.push(first.curve)
    } else {
      guard first.rim is Some((name, index, _, _)) &&
        f.loops.search_by(w => w.name == name) is Some(k) else {
        fail("Missing sheet rim")
      }
      edges.push(
        subcurve_uv(
          f.loops[k].edges[index],
          first.span.0,
          ring[last % n].span.1,
        ),
      )
    }
    i = last + 1
  }
  edges
}

///|
fn SheetDomain::piece_loops(
  f : SheetDomain,
  cell : Array[Array[SheetUse]],
) -> Array[SheetLoop] raise {
  cell.mapi((k, ring) => {
    if ring.is_empty() {
      return natural_perimeter()
    }
    let name = if ring.any(e => e.seam == 0 && e.rim is None) {
      "/band"
    } else if ring.all(e => e.seam == 0) &&
      ring[0].rim is Some((label, _, _, _)) &&
      label != "" {
      label
    } else {
      let mut generated = "section-" + k.to_string()
      while f.loops.any(w => w.name == generated) {
        generated = "cut-" + generated
      }
      generated
    }
    { name, outer: k == 0, edges: f.coalesce(ring), }
  })
}

///|
fn DividedChart::combine(
  chart : DividedChart,
  pieces : Array[SheetPiece],
  group : Array[Int32],
  owner : Map[Int32, Int32],
) -> SheetComponent raise {
  let keys = group.map(i => pieces[i].key)
  let face = chart.original
  if group.length() == pieces.length() {
    return { keys, loops: face.loops, area_mm2: face.area_mm2, }
  }
  if group is [i] {
    return { keys, loops: pieces[i].loops, area_mm2: pieces[i].area_mm2, }
  }
  let edges = []
  let mut expected = 0.0
  for index in group {
    expected += pieces[index].area_mm2
    for ring in chart.cells[index] {
      for e in ring {
        if e.seam == 0 && e.rim is None {
          continue
        }
        if e.seam == 0 || !owner.contains(-e.seam) {
          edges.push(e)
        }
      }
    }
  }
  let outer = []
  let holes = []
  for ring in sheet_cycles(edges, wrap=face.axis != 0, both=face.axis == 3) {
    let area = winding(ring.map(e => e.side()))
    guard area.abs() > 1.0e-14 else { fail("Collapsed retained boundary") }
    if area > 0 {
      outer.push(ring)
    } else {
      holes.push(ring)
    }
  }
  if face.axis == 3 && outer.is_empty() {
    outer.push([])
  }
  guard outer.length() == 1 else {
    fail("Expected one outer boundary per retained component")
  }
  let (loops, actual, _) = face.measure(face.piece_loops(outer + holes))
  guard (actual - expected).abs() <= EPS * expected.max(1) else {
    fail("Area changed while joining selected sheet regions")
  }
  { keys, loops, area_mm2: actual, }
}

///|
/// Group by opposite uses of the same section. Point contact alone
/// never joins pieces. Every requested key must resolve exactly once.
pub fn SheetDivision::retain(
  division : SheetDivision,
  second : Bool,
  keys : Array[SheetPieceKey],
) -> Array[SheetComponent] raise {
  let (chart, pieces) = if second {
    (division.right, division.second)
  } else {
    (division.left, division.first)
  }
  let index : Map[SheetPieceKey, Int32] = Map([])
  for i, p in pieces {
    index[p.key] = i
  }
  let ids = []
  let owners : Map[Int32, Int32] = Map([])
  for key in keys {
    guard index.get(key) is Some(i) else {
      fail("Open sheet regions changed. Choose the piece again")
    }
    guard !ids.contains(i) else { fail("Repeated sheet region") }
    ids.push(i)
    for ring in chart.cells[i] {
      for e in ring {
        if e.seam != 0 {
          // A meridian may split the same use inside a single cell.
          guard !owners.contains(e.seam) || owners.get(e.seam) == Some(i) else {
            fail("Repeated directed section")
          }
          owners[e.seam] = i
        }
      }
    }
  }
  ids.sort()
  let neighbors = Array::makei(pieces.length(), _ => [])
  for seam, i in owners {
    if owners.get(-seam) is Some(j) {
      neighbors[i].push(j)
    }
  }
  let groups = connected(ids, i => neighbors[i])
  groups.map(group => {
    group.sort()
    chart.combine(pieces, group, owners)
  })
}

///|
/// Evaluate a whole selection on the compiled support in one pass.
pub fn SheetDivision::retained_faces(
  division : SheetDivision,
  second : Bool,
  keys : Array[SheetPieceKey],
) -> Array[SheetFace] raise {
  let face = if second {
    division.right.original
  } else {
    division.left.original
  }
  let faces = []
  for c in division.retain(second, keys) {
    let (s, loops) = face.localize(c.loops)
    faces.append(regular_faces(s, loops.filter(w => w.name != "")))
  }
  faces
}
