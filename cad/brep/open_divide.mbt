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
pub struct SheetOverlap {
  area_mm2 : Double
  loops : Array[Array[SheetSeam]]
  priv face : SheetFace
}

///|
// The compiled chart stays local. A saved sheet rebuilds both parents.
pub impl ToJson for SheetOverlap with fn to_json(p) {
  { "area_mm2": p.area_mm2, "loops": p.loops }
}

///|
/// A unique open patch can be replayed without guessing an island or
/// choosing a periodic tile. Record the number of interior boundaries.
pub fn SheetDivision::shared_holes(d : SheetDivision) -> Int32? {
  if d.axis(false) == 0 && d.axis(true) == 0 && d.overlaps is [p] {
    Some(p.loops.length() - 1)
  } else {
    None
  }
}

///|
pub struct SheetDivision {
  touches : Array[SheetTouch]
  tangencies : Array[SheetSeam]
  overlaps : Array[SheetOverlap]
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
  let fields : Map[String, Json] = {
    "seams": Json(d.seams),
    "first": Json(d.first),
    "second": Json(d.second),
  }
  if d.axis(false) != 0 || d.axis(true) != 0 {
    fields["first_axis"] = Json(d.axis(false))
    fields["second_axis"] = Json(d.axis(true))
  }
  if !d.left.imprints.is_empty() || !d.right.imprints.is_empty() {
    fields["first_imprints"] = Json(d.left.imprints)
    fields["second_imprints"] = Json(d.right.imprints)
  }
  if !d.touches.is_empty() {
    fields["touches"] = Json(d.touches)
  }
  if !d.tangencies.is_empty() {
    fields["tangencies"] = Json(d.tangencies)
  }
  if !d.overlaps.is_empty() {
    fields["overlaps"] = Json(d.overlaps)
  }
  Json::object(fields)
}

///|
/// Zero-based indices in seams whose two sides belong to the same
/// region on this sheet. The opposite sheet can still be divided.
pub fn SheetDivision::imprints(
  d : SheetDivision,
  second : Bool,
) -> Array[Int32] {
  (if second { d.right } else { d.left }).imprints.copy()
}

///|
/// 0 is an ordinary chart. Axis 1 or 2 follows SheetChart's oriented
/// coordinates, with one turn per unit of U on the continuous cover.
/// Axis 3 uses the original U and V with both coordinates periodic.
pub fn SheetDivision::axis(d : SheetDivision, second : Bool) -> Int32 {
  if second {
    d.right.original.axis
  } else {
    d.left.original.axis
  }
}

///|
/// Holes on the input, excluding any boundaries introduced by this cut.
pub fn SheetDivision::openings(
  d : SheetDivision,
  second : Bool,
) -> Array[String] {
  let chart = if second { d.right } else { d.left }
  chart.original.loops.filter(w => !w.outer).map(w => w.name)
}

///|
/// Reduce U modulo one for a periodic chart and V as well for axis 3.
pub fn SheetDivision::support(
  d : SheetDivision,
  second : Bool,
) -> @nurbs.Surface {
  if second {
    d.right.original.support
  } else {
    d.left.original.support
  }
}

///|
priv struct DividedChart {
  imprints : Array[Int32]
  original : SheetDomain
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
  let (sa, la) = first.sheet_input()
  let (sb, lb) = second.sheet_input()
  let (a, ac) = division_tiles(sa, la, sb)
  let (b, bc) = division_tiles(sb, lb, sa)
  let seams = []
  let touches : Array[SheetTouch] = []
  let tangencies = []
  let overlaps = []
  let contacts = if a.axis == 3 {
    a.supporting_rings(b, false)
  } else {
    b.supporting_rings(a, true)
  }
  let traced = try {
    if a.axis != 0 {
      a.winding_sections(b, false)
    } else {
      b.winding_sections(a, true)
    }
  } catch {
    _ => None
  }
  if contacts is Some(rings) {
    tangencies.append(rings)
  } else if traced is Some(paths) {
    seams.append(paths)
  } else {
    for (f, start) in ac {
      for (g, next) in bc {
        fn lift(seam : SheetSeam) -> SheetSeam raise {
          {
            ..seam,
            first: a.lift_uv(seam.first, start),
            second: b.lift_uv(seam.second, next),
          }
        }
        let hit = SheetContacts::{ points: [], lines: [], patches: [], }
        seams.append(
          f
          .intersection(g, hit, natural_rims=a.axis == 0 && b.axis == 0)
          .map(lift),
        )
        for point in hit.points {
          if !touches.any(t => near(t.point, point.point)) {
            touches.push(point)
          }
        }
        tangencies.append(hit.lines.map(lift))
        for h in hit.patches {
          overlaps.push(SheetOverlap::{
            ..h,
            loops: h.loops.map(w => w.map(lift)),
          })
        }
      }
    }
  }
  guard !(seams.is_empty() &&
    touches.is_empty() &&
    tangencies.is_empty() &&
    overlaps.is_empty()) else {
    fail("No separating sheet intersection")
  }
  let (one, left) = a.divide_at(seams.map(e => e.first))
  let (two, right) = b.divide_at(seams.map(e => e.second))
  {
    touches,
    tangencies,
    overlaps,
    seams,
    first: one,
    second: two,
    left,
    right,
  }
}

///|
fn SheetFace::intersection(
  a : SheetFace,
  b : SheetFace,
  hit : SheetContacts,
  natural_rims~ : Bool,
) -> Array[SheetSeam] raise {
  if a.ruling_section(b, false) is Some(c) {
    return [c]
  }
  if b.ruling_section(a, true) is Some(c) {
    return [c]
  }
  if a.overlap_support(b, hit) {
    return []
  }
  // Restrict independently trimmed graph supports to their shared
  // rectangle before testing for repeated roots. Recover the reported
  // p-curves on the original surfaces, never in the temporary window.
  let chart = if !same_footprint(
      spline_limits(a.support),
      spline_limits(b.support),
    ) &&
    (roof_overlap(a.support, b.support) catch { _ => None }) is Some((x, y)) {
    if aligned_patch(x.net, y.net) {
      hit.patches.append(a.overlap_regions(b, x.net))
      return []
    }
    if recharted_patch(x.net, y.net) {
      hit.patches.append(a.overlap_regions(b, x.net, transfer=y.net))
      return []
    }
    shared_chart(x.net, y.net, v(0, 0, 1))
  } else {
    section_chart(a.support, b.support)
  }
  if chart is Some(field) &&
    field.common &&
    a.parallel_contacts(b, field, hit) is Some(cuts) {
    return cuts
  }
  // A transferred chart can certify a shared branch. Keep regular
  // tracing and isolated-contact inspection on the original supports.
  if chart is Some(field) && field.division_branches() is Some((support, lines)) {
    let cuts = []
    // In the common chart (F_v,-F_u) lifts parallel to the
    // second normal crossed with the first. Account for any
    // parameter reversals before choosing the first sheet's side.
    fn along(s : @nurbs.Surface) -> Double raise {
      s.at(0.5, 0.5).normal().dot(field.axis)
    }
    let reverse = along(support) * along(a.support) * along(b.support) > 0
    for line in lines {
      for e in a.clip_contact(b, line.edge) {
        if line.crossing {
          cuts.push(a.shared_edge(b, if reverse { e.reverse() } else { e }))
        } else {
          hit.lines.push(a.shared_edge(b, e))
        }
      }
    }
    return cuts
  }
  // A periodic tile ends at an artificial seam. It must be lifted
  // into the cover before deciding where a section can terminate.
  if natural_rims &&
    chart is None &&
    partial_section(a.support, b.support) is Some(result) {
    let cuts = []
    for t in result.touches {
      if a.domain().interior(t.point) && b.domain().interior(t.point) {
        hit.points.push(t)
      }
    }
    for edge in result.cuts {
      for c in a.clip_contact(b, edge) {
        cuts.push(a.shared_edge(b, c))
      }
    }
    for edge in result.contacts {
      for c in a.clip_contact(b, edge) {
        hit.lines.push(a.shared_edge(b, c))
      }
    }
    return cuts
  }
  if natural_rims &&
    chart is None &&
    (Some(
      joint_sections(
        a.support,
        b.support,
        first=a.loops,
        second=b.loops,
        touches=hit.points,
      ),
    ) catch {
      _ => None
    })
    is Some(seams) {
    return seams
  }
  let pair = Pair::new(a.domain(), b.domain())
  let curves = match chart {
    Some(field) => pair.clip_traces(field, None, open_contacts=hit.points)
    None => pair.sections()
  }
  curves.map(edge => {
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
    { edge: c, first: a.pull_section(c), second: b.pull_section(c), }
  })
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
fn SheetDomain::uses(
  f : SheetDomain,
  cuts : Array[@nurbs.Curve],
  omit~ : Array[Int32] = [],
) -> Array[SheetUse] raise {
  let all : Array[SheetUse] = []
  let ends = []
  for i, c in cuts {
    if omit.contains(i) {
      continue
    }
    ends.append([c.at(0).point, c.at(1).point])
    all.push({ curve: c, seam: i + 1, rim: None, span: (0, 1), })
    all.push({ curve: reversed_uv(c), seam: -1 - i, rim: None, span: (0, 1), })
  }
  for w in f.loops {
    let ties = if f.axis == 3 && w.name == "/band" {
      Some(band_links(w))
    } else {
      None
    }
    for j, c in w.edges {
      if ties is Some((a, b)) {
        if j == a || j == b {
          continue
        }
      } else if f.axis != 0 && ((w.name == "" && j % 2 == 1) || w.connector(c)) {
        continue
      }
      let stations = [0.0, 1.0]
      let curve = Curve::Rational(c, 0, 1)
      let (lo, hi) = if f.axis != 0 && !ends.is_empty() {
        curve.cut_range(v(0, 0, 0), v(1, 0, 0))
      } else {
        (0.0, 0.0)
      }
      let (bottom, top) = if f.axis == 3 && !ends.is_empty() {
        curve.cut_range(v(0, 0, 0), v(0, 1, 0))
      } else {
        (0.0, 0.0)
      }
      for point in ends {
        let shifts = if f.axis == 0 {
          [0.0]
        } else {
          turn_copies(point.x, point.x, lo, hi)
        }
        let rows = if f.axis == 3 {
          turn_copies(point.y, point.y, bottom, top)
        } else {
          [0.0]
        }
        for shift in shifts {
          for y in rows {
            let p = point.add(v(shift, y, 0))
            if curve.parameter(p) is Some(t) &&
              !stations.any(u => (u - t).abs() < 1.0e-11) {
              stations.push(t)
            }
          }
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
// On the first walk, return along a loose edge at an interior tip.
// A bridge can also join two closed contours with no loose tips.
fn sheet_walks(
  edges : Array[SheetUse],
  wrap~ : Bool,
  both~ : Bool = false,
  allow_tips~ : Bool = false,
) -> Array[Array[SheetUse]] raise {
  let next = edges.map(e => {
    let tip = e.curve.at(1)
    let back = tip.tangent.scale(-1).unit()
    let mut selected = -1
    let mut twin = -1
    let origin = junction_bend(e.curve, v(0, 0, 1), 1, 0)
    let mut best = (10.0, None)
    for j, c in edges {
      if e.seam != 0 && e.seam == -c.seam {
        twin = j
        continue
      }
      let start = c.curve.at(0)
      if !near(
          tip.point,
          if wrap {
            align_turn(start.point, tip.point, both~)
          } else {
            start.point
          },
        ) {
        continue
      }
      let forward = start.tangent.unit()
      let bend = junction_bend(c.curve, v(0, 0, 1), 0, 1)
      if clockwise_before(back, forward, v(0, 0, 1), origin, bend, best)
        is Some(turn) {
        best = turn
        selected = j
      }
    }
    if selected < 0 && allow_tips && twin >= 0 {
      return twin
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
    let ring : Array[SheetUse] = []
    while !used[i] {
      used[i] = true
      let edge = edges[i]
      if wrap && ring.last() is Some(prev) {
        let d = prev.curve.at(1).point.sub(edge.curve.at(0).point)
        ring.push(
          edge.translate_uv(
            v(d.x.round(), if both { d.y.round() } else { 0 }, 0),
          ),
        )
      } else {
        ring.push(edge)
      }
      i = next[i]
    }
    guard i == start else { fail("Nonmanifold sheet division") }
    rings.push(ring)
  }
  rings
}

///|
fn sheet_cycles(
  edges : Array[SheetUse],
  wrap~ : Bool = false,
  both~ : Bool = false,
) -> Array[Array[SheetUse]] raise {
  let rings = sheet_walks(edges, wrap~, both~)
  if both {
    closed_cycles(rings)
  } else if wrap {
    band_cycles(rings)
  } else {
    rings
  }
}

///|
fn SheetDomain::divide_at(
  f : SheetDomain,
  cuts : Array[@nurbs.Curve],
) -> (Array[SheetPiece], DividedChart) raise {
  let wrap = f.axis != 0
  let both = f.axis == 3
  let initial = f.uses(cuts)
  let walks = sheet_walks(initial, wrap~, both~, allow_tips=true)
  // Test incidence before opening the periodic cover. A section and
  // its twin in the same walk leave a trace but remove no material.
  let imprints = []
  for ring in walks {
    for edge in ring {
      if edge.seam > 0 && ring.any(e => e.seam == -edge.seam) {
        imprints.push(edge.seam - 1)
      }
    }
  }
  if both {
    let active = if imprints.is_empty() {
      walks
    } else {
      sheet_walks(f.uses(cuts, omit=imprints), wrap~, both~)
    }
    imprints.append(winding_imprints(active))
  }
  imprints.sort()
  // Reconstruct rim stations from separating curves alone. Otherwise
  // moving the tip of a trace could invalidate an unrelated region key.
  let (edges, rings) = if imprints.is_empty() {
    (
      initial,
      if both {
        closed_cycles(walks)
      } else if wrap {
        band_cycles(walks)
      } else {
        walks
      },
    )
  } else {
    let edges = f.uses(cuts, omit=imprints)
    (edges, sheet_cycles(edges, wrap~, both~))
  }
  let cells : Array[Array[Array[SheetUse]]] = []
  let holes = []
  let areas = []
  for ring in rings {
    let area = winding(ring.map(e => e.side()))
    guard area.abs() > 1.0e-14 else { fail("Collapsed sheet cell") }
    if area > 0 {
      cells.push([ring])
      areas.push(area)
    } else {
      holes.push(ring)
    }
  }
  // A collection of disks on a full torus also leaves the punctured
  // torus outside them. It has no physical outer boundary.
  if both &&
    !f.loops.any(w => w.outer) &&
    !rings.any(r => r.any(e => e.rim is None && e.seam == 0)) {
    cells.push([[]])
    areas.push(1.0)
  }
  guard cells.length() > 1 ||
    (cells.length() == 1 && imprints.length() == cuts.length()) else {
    fail("Inconsistent sheet partition")
  }
  let count = cells.length()
  let parent = Array::make(count, -1)
  let children = Array::makei(count, _ => [])
  let boxes : Map[Int32, RegionBox] = Map([])
  for ring in holes {
    let probe = ring[0].curve.at(0.5).point
    let mut best = -1
    let mut offset = v(0, 0, 0)
    for i, cell in cells {
      if both {
        if best >= 0 && areas[i] >= areas[best] {
          continue
        }
        if cell[0].is_empty() {
          best = i
          offset = v(0, 0, 0)
        } else if !cell[0].any(e => {
            e.seam != 0 && ring.any(h => h.seam == -e.seam)
          }) &&
          closed_hole_offset(ring, cell[0]) is Some(delta) {
          best = i
          offset = delta
        }
        continue
      }
      let boundary = cell[0].map(e => e.side())
      // A symmetric hole can put the midpoint exactly on a cut
      // introduced by connect_rims. Probe between true extrema,
      // away from both copies of that artificial edge.
      let mut p = probe
      if wrap && cell[0].any(e => e.seam == 0 && e.rim is None) {
        let start = cell[0][0].curve.at(0).point.x
        fn on_cut(q : Vec) {
          let x = q.x - start
          (x - x.round()).abs() <= EPS
        }
        if on_cut(p) {
          for edge in ring {
            let c = edge.side().curve
            let ts = c.extrema(v(1, 0, 0))
            for j in 1..<ts.length() {
              p = c.at((ts[j - 1] + ts[j]) / 2)
              if !on_cut(p) {
                break
              }
            }
            if !on_cut(p) {
              break
            }
          }
        }
      }
      let candidates = if f.axis == 0 {
        [0.0]
      } else {
        cover_offsets(boundary, p.x)
      }
      if (best < 0 || areas[i] < areas[best]) &&
        !cell[0].any(e => e.seam != 0 && ring.any(h => h.seam == -e.seam)) &&
        candidates.search_by(dx => inside(boundary, v(p.x + dx, p.y, p.z)))
        is Some(k) {
        best = i
        offset = v(candidates[k], 0, 0)
      }
    }
    guard best >= 0 else { fail("Detached inner sheet boundary") }
    cells[best].push(ring.map(e => e.translate_uv(offset)))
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
  // A bounded outline has a fixed authored start. Its successive
  // visits to the same cutter are distinct physical intervals.
  let bounded = wrap &&
    f.loops.any(w => w.outer && w.name != "" && w.name != "/band")
  let result = cells.mapi((i, cell) => {
    let (root, path) = paths[i]
    // On a full sleeve a spiral can traverse both natural ends
    // with the same side signature as its complement. Reference
    // the intervals on the original rims, never a tile index.
    let border = cells[root][0]
    let fixed = if !wrap ||
      both ||
      bounded ||
      border.any(e => e.seam == 0 && e.rim is None) {
      bounded
    } else {
      let (lo, hi) = cover_limits(border.map(e => e.side()))
      hi - lo >= 1 - EPS
    }
    let rim = []
    // Parallel cuts with different homology can have the same count,
    // side and empty physical rim. Never rebind across such an edit.
    if both {
      if border.is_empty() {
        rim.push(("periodic/3/exterior", 0, 0, 0))
      } else if border.search_by(e => e.seam == 0 && e.rim is None) is Some(i) {
        let d = border[i].curve.at(0).point.sub(border[0].curve.at(0).point)
        rim.push(
          ("periodic/3/winding", 0, d.x.round().to_int(), d.y.round().to_int()),
        )
      }
    }
    for edge in edges {
      if edge.rim is Some(key) && cells[root][0].any(e => e.rim == Some(key)) {
        if f.axis == 0 {
          rim.push(key)
        } else {
          let (name, j, from, to) = key
          let label = "periodic/" + f.axis.to_string() + "/" + name
          let token = if fixed {
            (label, j, from, to)
          } else {
            (label, j, 0, 0)
          }
          if !rim.contains(token) {
            rim.push(token)
          }
        }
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
    let (checked, value, hint) = f.measure(loops)
    guard value > 0 else { fail("Empty sheet piece") }
    area += value
    let diagram = footprint_patch(
      checked.map(w => w.edges.map(c => Rational(c, 0, 1))),
    )
    guard (if hint is Some(_) { hint } else { diagram.domain().sample(None) })
      is Some(label_uv) else {
      fail("No interior point on the sheet piece")
    }
    SheetPiece::{
      key,
      loops: checked,
      area_mm2: value,
      label_uv: if f.axis == 0 {
        label_uv
      } else {
        wrap_point(label_uv, both~)
      },
    }
  })
  guard (area - f.area_mm2).abs() <= EPS * f.area_mm2.max(1) else {
    fail("Sheet area changed during division")
  }
  (result, { original: f, cells, imprints, })
}
