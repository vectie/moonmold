///|
/// A spatial section and its two directed images in independent UV charts.
/// The images may have different speeds. Only their orientation is shared.
#derive(ToJson)
pub struct SheetSeam {
  edge : Curve
  first : @nurbs.Curve
  second : @nurbs.Curve
}

///|
/// Original loop name, edge, interval from the start and interval from
/// the end. A closed interior region inherits the rim of its ancestor.
#derive(Eq, Hash, ToJson, FromJson)
pub struct SheetPieceKey {
  rim : Array[(String, Int32, Int32, Int32)]
  path : Array[LoopPosition]
  holes : Int32
  count : Int32
  side : Int32
}

///|
#derive(ToJson)
pub struct SheetPiece {
  key : SheetPieceKey
  label_uv : Vec
  loops : Array[SheetLoop]
  area_mm2 : Double
}

///|
pub struct SheetDivision {
  seams : Array[SheetSeam]
  first : Array[SheetPiece]
  second : Array[SheetPiece]
  priv left : DividedChart
  priv right : DividedChart
}

///|
// Incidence belongs to the compiled partition. The wire format stays
// independent of traversal order, internal seam IDs and cached inputs.
pub impl ToJson for SheetDivision with fn to_json(d) {
  { "seams": d.seams, "first": d.first, "second": d.second }
}

///|
priv struct DividedChart {
  original : SheetFace
  cells : Array[Array[Array[SheetUse]]]
}

///|
fn SheetFace::domain(f : SheetFace) -> Domain {
  Patch::{
    surface: Spline(f.support),
    loops: f.wires,
    positive: true,
    sources: [],
  }.domain()
}

///|
// A Trace is a sequence of cubics on equal intervals. Preserve these
// intervals in one curve so that fitting a pullback cannot reset t to
// zero at every internal join.
fn section_path(edge : Curve) -> Curve raise {
  guard edge is Trace(ps) else { return edge }
  let n = ps.length() / 3
  let knots = Array::make(4, 0.0)
  for i in 1..<=n {
    knots.append(Array::make(3, i.to_double() / n.to_double()))
  }
  knots.push(1)
  let path = @nurbs.curve(
    @nurbs.basis(3, knots),
    ps.map(point => { point, weight: 1, }),
  )
  Rational(path, 0, 1)
}

///|
fn SheetFace::pull_section(f : SheetFace, c : Curve) -> @nurbs.Curve raise {
  guard c.exchange_pcurve(f.support) is Some(uv) else {
    fail("Cannot verify section in sheet coordinates")
  }
  let poles = uv.poles.copy()
  // Adopt the original rim station exactly at a trim event. Reject any
  // correction which changes the verified image of the spatial section.
  for (k, t) in [(0, 0.0), (poles.length() - 1, 1.0)] {
    let p = c.at(t)
    for i, wire in f.wires {
      for j, boundary in wire {
        if boundary.parameter(p) is Some(u) {
          let q = f.loops[i].edges[j].at(u).point
          guard near(poles[k].point, q) else {
            fail("Ambiguous image of a sheet endpoint")
          }
          poles[k] = { ..poles[k], point: q, }
        }
      }
    }
  }
  if poles == uv.poles {
    return uv
  }
  let aligned = @nurbs.curve(uv.basis, poles)
  guard c.matches_pcurve(f.support, aligned) else {
    fail("Section misses the active sheet boundary")
  }
  aligned
}

///|
/// Imprint one shared spatial intersection on both original open sheets.
/// No datum, offset, tessellated proxy or closed body participates.
pub fn Sheet::divide(first : Sheet, second : Sheet) -> SheetDivision raise {
  let a = first.face()
  let b = second.face()
  a.divide_faces(b)
}

///|
fn SheetFace::divide_faces(a : SheetFace, b : SheetFace) -> SheetDivision raise {
  let pair = Pair::new(a.domain(), b.domain())
  let curves = match section_chart(a.support, b.support) {
    Some(field) => pair.clip_traces(field, None)
    None => pair.sections()
  }
  guard !curves.is_empty() else { fail("No separating sheet intersection") }
  let seams = curves.map(edge => {
    let t = pair.station(edge)
    let p = edge.at(t)
    let d = pair.a.patch.outward(p).cross(pair.b.patch.outward(p))
    guard d.length() > 1.0e-9 && !pair.a.border(p) && !pair.b.border(p) else {
      fail("Expected a transverse intersection inside both sheets")
    }
    let c = section_path(
      if d.dot(edge.derivative(t)) > 0 {
        edge
      } else {
        edge.reverse()
      },
    )
    SheetSeam::{ edge: c, first: a.pull_section(c), second: b.pull_section(c), }
  })
  let (first, left) = a.divide_at(seams.map(e => e.first))
  let (second, right) = b.divide_at(seams.map(e => e.second))
  { seams, first, second, left, right, }
}

///|
// Directed use in the parameter chart. Positive and negative seam
// numbers refer to opposite directions on exactly the same p-curve.
priv struct SheetUse {
  curve : @nurbs.Curve
  seam : Int32
  span : (Double, Double)
  rim : (String, Int32, Int32, Int32)?
}

///|
fn SheetUse::side(e : SheetUse) -> Side {
  { curve: Rational(e.curve, 0, 1), sources: [], }
}

///|
fn SheetFace::uses(
  f : SheetFace,
  cuts : Array[@nurbs.Curve],
) -> Array[SheetUse] raise {
  let all : Array[SheetUse] = []
  let ends = []
  for i, c in cuts {
    ends.append([c.at(0).point, c.at(1).point])
    all.push({ curve: c, seam: i + 1, rim: None, span: (0, 1), })
    all.push({ curve: reversed_uv(c), seam: -1 - i, rim: None, span: (0, 1), })
  }
  for w in f.loops {
    for j, c in w.edges {
      let stations = [0.0, 1.0]
      for p in ends {
        if Curve::Rational(c, 0, 1).parameter(p) is Some(t) &&
          !stations.any(u => (u - t).abs() < 1.0e-11) {
          stations.push(t)
        }
      }
      stations.sort()
      for i in 1..<stations.length() {
        let span = subcurve_uv(c, stations[i - 1], stations[i])
        all.push({
          curve: span,
          seam: 0,
          span: (stations[i - 1], stations[i]),
          rim: Some((w.name, j, i - 1, stations.length() - 1 - i)),
        })
      }
    }
  }
  all
}

///|
// Keep the incident face to the left. At a junction take the first
// outgoing half edge clockwise from the reversed incoming tangent.
// An interior loose end cannot divide a sheet.
fn sheet_cycles(edges : Array[SheetUse]) -> Array[Array[SheetUse]] raise {
  let next = edges.map(e => {
    let tip = e.curve.at(1)
    let back = tip.tangent.scale(-1).unit()
    let mut selected = -1
    let mut best = 10.0
    for j, c in edges {
      if e.seam != 0 && e.seam == -c.seam {
        continue
      }
      let start = c.curve.at(0)
      if !near(tip.point, start.point) {
        continue
      }
      let forward = start.tangent.unit()
      let a = @math.atan2(forward.cross(back).z, forward.dot(back))
      let angle = if a < 0 { a + 2 * @math.PI } else { a }
      guard angle > 1.0e-10 && (angle - best).abs() > 1.0e-10 else {
        fail("Ambiguous tangent at sheet junction")
      }
      if angle < best {
        selected = j
        best = angle
      }
    }
    guard selected >= 0 else { fail("Intersection ends inside an open sheet") }
    selected
  })
  let rings = []
  let used = Array::make(edges.length(), false)
  for start in 0..<edges.length() {
    if used[start] {
      continue
    }
    let mut i = start
    let ring = []
    while !used[i] {
      used[i] = true
      ring.push(edges[i])
      i = next[i]
    }
    guard i == start else { fail("Nonmanifold sheet division") }
    rings.push(ring)
  }
  rings
}

///|
fn SheetFace::divide_at(
  f : SheetFace,
  cuts : Array[@nurbs.Curve],
) -> (Array[SheetPiece], DividedChart) raise {
  let edges = f.uses(cuts)
  let cells : Array[Array[Array[SheetUse]]] = []
  let holes = []
  let areas = []
  for ring in sheet_cycles(edges) {
    let area = winding(ring.map(e => e.side()))
    guard area.abs() > 1.0e-14 else { fail("Collapsed sheet cell") }
    if area > 0 {
      cells.push([ring])
      areas.push(area)
    } else {
      holes.push(ring)
    }
  }
  guard cells.length() > 1 else {
    fail("The section does not divide both sheets")
  }
  let count = cells.length()
  let parent = Array::make(count, -1)
  let children = Array::makei(count, _ => [])
  let boxes : Map[Int32, RegionBox] = Map([])
  for ring in holes {
    let p = ring[0].curve.at(0.5).point
    let mut best = -1
    for i, cell in cells {
      if (best < 0 || areas[i] < areas[best]) &&
        !cell[0].any(e => e.seam != 0 && ring.any(h => h.seam == -e.seam)) &&
        inside(cell[0].map(e => e.side()), p) {
        best = i
      }
    }
    guard best >= 0 else { fail("Detached inner sheet boundary") }
    cells[best].push(ring)
    for i, cell in cells {
      if cell[0].any(e => e.seam != 0 && ring.any(h => h.seam == -e.seam)) {
        guard parent[i] < 0 && i != best else {
          fail("Conflicting sheet boundary owners")
        }
        parent[i] = best
        children[best].push(i)
        boxes[i] = region_box(cell[0].map(e => e.side().curve))
      }
    }
  }
  let paths = loop_paths(parent, children, boxes)
  let seen : Map[SheetPieceKey, Bool] = Map([])
  let mut area = 0.0
  let result = cells.mapi((i, cell) => {
    let (root, path) = paths[i]
    let rim = []
    for edge in edges {
      if edge.rim is Some(key) && cells[root][0].any(e => e.rim == Some(key)) {
        rim.push(key)
      }
    }
    let mut side = 0
    for ring in cell {
      for e in ring {
        if e.seam > 0 {
          side = side.lor(1)
        }
        if e.seam < 0 {
          side = side.lor(2)
        }
      }
    }
    let loops = f.piece_loops(cell)
    let key = SheetPieceKey::{
      rim,
      path,
      side,
      holes: loops.length() - 1,
      count,
    }
    guard !seen.contains(key) else { fail("Ambiguous sheet pieces") }
    seen[key] = true
    let checked = verify_sheet_loops(loops)
    let value = open_sheet_face(f.support, checked).area_mm2
    guard value > 0 else { fail("Empty sheet piece") }
    area += value
    let diagram = footprint_patch(
      checked.map(w => w.edges.map(c => Rational(c, 0, 1))),
    )
    guard diagram.domain().sample(None) is Some(label_uv) else {
      fail("No interior point on the sheet piece")
    }
    SheetPiece::{ key, loops: checked, area_mm2: value, label_uv, }
  })
  guard (area - f.area_mm2).abs() <= EPS * f.area_mm2.max(1) else {
    fail("Sheet area changed during division")
  }
  (result, { original: f, cells, })
}
