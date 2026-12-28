///|
/// A point in the common XY projection, the local order of the two
/// supports, and the support to retain. No transient face index is saved.
#derive(Eq, Hash, ToJson, FromJson)
pub(all) struct RegionPick {
  x : Double
  y : Double
  first_above : Bool
  use_second : Bool
}

///|
/// Oriented outer wire followed by holes on each original sheet.
/// Area and centroid refer to the projected footprint, in mm.
pub struct SheetRegion {
  pick : RegionPick
  first : Array[Array[Curve]]
  second : Array[Array[Curve]]
  projected_area_mm2 : Double
  projected_centroid : Vec
}

///|
priv struct TrimMap {
  a : @nurbs.Surface
  b : @nurbs.Surface
  cells : Array[SheetRegion]
  rim : Array[(Curve, Curve, Int32)]
  contacts : Array[RimContact]
}

///|
// The only rational edges here are rectangular sides. Their projections
// are straight even when the two parameter speeds differ. Keep the exact
// space curves for sewing and use the planar curves only for containment.
fn footprint(c : Curve) -> Curve {
  match c {
    Trace(poles) => Trace(poles.map(p => { ..p, z: 0, }))
    _ => floor_edge(c)
  }
}

///|
fn footprint_patch(loops : Array[Array[Curve]]) -> Patch {
  {
    surface: Plane(v(0, 0, 0), v(0, 0, 1)),
    positive: true,
    sources: [],
    loops,
  }
}

///|
// Green's theorem on each cubic span. Translate to the first vertex
// before accumulating moments to avoid subtracting large world values.
fn footprint_moments(p : Patch) -> (Double, Vec) raise {
  let o = p.loops[0][0].at(0)
  let mut area = 0.0
  let mut moment = v(0, 0, 0)
  for wire in p.loops {
    for c in wire {
      let n = c.intervals()
      for i in 0..<n {
        for (t, w) in gl8 {
          let u = (i.to_double() + t) / n.to_double()
          let q = c.at(u).sub(o)
          let d = q.cross(c.derivative(u)).z * w / n.to_double()
          area += d / 2
          moment = moment.add(q.scale(d / 3))
        }
      }
    }
  }
  guard area > 0 else { fail("Invalid sheet region") }
  (area, o.add(moment.scale(1 / area)))
}

///|
// A centroid can lie in a hole, or in the narrow neck between two
// holes just before contact. Prefer an interior point with room to move.
fn region_seed(
  d : Domain,
  centre : Vec,
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  above : Bool,
) -> Vec raise {
  let z = v(0, 0, 1)
  let candidates = [centre]
  for c in d.patch.loops[0] {
    for t in [0.25, 0.5, 0.75] {
      let p = c.at(t)
      candidates.push(p.scale(0.75).add(centre.scale(0.25)))
    }
  }
  if d.sample(None) is Some(s) {
    candidates.push(s)
  }
  let mut best = 0.0
  let mut found = None
  for p in candidates {
    let mut clearance = 1.0e60
    for wire in d.patch.loops {
      for c in wire {
        clearance = clearance.min(c.at(c.foot(p)).sub(p).length())
      }
    }
    if clearance <= best || !d.interior(p) {
      continue
    }
    let gap = transverse(b, z, p).0 - transverse(a, z, p).0
    if gap.abs() > EPS && (gap > 0) == above {
      found = Some(p)
      best = clearance
    }
  }
  guard found is Some(p) else { fail("Unresolved sheet region interior") }
  p
}

///|
fn trim_map(a : @nurbs.Surface, b : @nurbs.Surface) -> TrimMap raise {
  graph_grid(a)
  graph_grid(b)
  let same = same_footprint(spline_limits(a), spline_limits(b))
  let (u, w) = if same {
    (a, b)
  } else {
    guard roof_overlap(a, b) is Some((l, r)) else {
      fail("Sheet footprints do not overlap")
    }
    (l.net, r.net)
  }
  let z = v(0, 0, 1)
  let field = shared_chart(u, w, z).unwrap_or(SectionField::new(u, Spline(w)))
  let contacts = []
  let touches = []
  let sections = if same {
    field.traces(touches~)
  } else {
    field.window_sections(touches, contacts)
  }
  let events = touches.map(t => t.point) + contacts.map(t => t.point)
  let x = spline_wire(u)
  let y = spline_wire(w)
  let lower = []
  let upper = []
  let sides : Map[Curve, (Curve, Curve)] = Map([])
  for c in sections {
    let p = c.at(0.5)
    let n = Surface::Spline(u).normal(p).cross(Surface::Spline(w).normal(p))
    guard n.length() > 1.0e-9 else { fail("Tangent spline roofs") }
    let forward = if n.dot(c.derivative(0.5)) > 0 { c } else { c.reverse() }
    let e = footprint(forward)
    lower.push(e)
    upper.push(e.reverse())
    sides[e] = (forward, forward)
    sides[e.reverse()] = (forward.reverse(), forward.reverse())
    events.append([c.at(0), c.at(1)])
  }
  let rim = []
  for i, edge in x {
    let l = split_curve_at(edge, events)
    let r = split_curve_at(y[i], events)
    guard l.length() == r.length() else {
      fail("Inconsistent spline wall events")
    }
    for j, c in l {
      let d = r[j]
      let e = floor_edge(c)
      guard e.same(floor_edge(d)) else {
        fail("Inconsistent spline wall events")
      }
      let gap = transverse(w, z, c.at(0.5)).0
      guard gap.abs() > EPS else { fail("Unresolved spline wall order") }
      if gap > 0 {
        upper.push(e)
      } else {
        lower.push(e)
      }
      sides[e] = (c, d)
      rim.push((c, d, i))
    }
  }
  let cells = []
  let domain = footprint_patch([x.map(floor_edge)]).domain()
  let mut total = 0.0
  for (edges, above) in [(lower, false), (upper, true)] {
    if edges.is_empty() {
      continue
    }
    for island in domain.islands(edges, true, separate=true) {
      let (area, centre) = footprint_moments(island)
      total += area
      let p = region_seed(island.domain(), centre, u, w, above)
      let pick = RegionPick::{
        x: p.x,
        y: p.y,
        first_above: above,
        use_second: above,
      }
      let first = island.loops.map(r => r.map(e => sides[e].0))
      let second = island.loops.map(r => r.map(e => sides[e].1))
      cells.push(SheetRegion::{
        pick,
        first,
        second,
        projected_area_mm2: area,
        projected_centroid: centre,
      })
    }
  }
  let delta = u.at(1, 1).point.sub(u.at(0, 0).point)
  guard (total - delta.x * delta.y).abs() <= EPS * total.max(1) else {
    fail("Incomplete sheet partition")
  }
  { cells, rim, contacts, a: u, b: w, }
}

///|
// A bijection between picks and current regions is necessary. A merge
// may leave two old points inside one loop. A split can strand a new
// island without any point. Neither has an implicit material choice.
fn TrimMap::resolve(
  m : TrimMap,
  picks : Array[RegionPick],
  geometric_order~ : Bool = false,
) -> Array[SheetRegion] raise {
  let why = "Sheet regions changed. Select the regions again"
  guard picks.length() == m.cells.length() else { fail(why) }
  let domains = m.cells.map(c => {
    footprint_patch(c.first.map(w => w.map(footprint))).domain()
  })
  let used = Array::make(m.cells.length(), false)
  let ordered = m.cells.copy()
  for j, p in picks {
    let pos = v(p.x, p.y, 0)
    let z = v(0, 0, 1)
    let gap = transverse(m.b, z, pos).0 - transverse(m.a, z, pos).0
    guard gap.abs() > EPS && (gap > 0) == p.first_above else { fail(why) }
    let mut found = None
    for i, cell in m.cells {
      if cell.pick.first_above == p.first_above && domains[i].interior(pos) {
        guard found is None else { fail(why) }
        found = Some(i)
      }
    }
    guard found is Some(i) && !used[i] else { fail(why) }
    used[i] = true
    ordered[if geometric_order { i } else { j }] = { ..m.cells[i], pick: p, }
  }
  ordered
}

///|
/// Inspect both sets of trimmed wires on the common rectangle of two
/// XY height fields. With no saved picks the lower surface is selected.
/// With picks the result follows their order or raises on lost identity.
///
/// ```mbt check
/// test {
///   let b = @nurbs.bezier(1)
///   fn ramp(k : Double) -> @nurbs.Surface raise {
///     @nurbs.surface(
///       b,
///       b,
///       [0.0, 10].map(x => {
///         [0.0, 8].map(y => { point: @solid.v(x, y, 6 + k * (x - 5)), weight: 1, })
///       }),
///     )
///   }
///   let cells = @brep.sheet_regions(ramp(0.1), ramp(-0.1))
///   assert_eq(cells.length(), 2)
/// }
/// ```
pub fn sheet_regions(
  first : @nurbs.Surface,
  second : @nurbs.Surface,
  picks? : Array[RegionPick],
) -> Array[SheetRegion] raise {
  let m = trim_map(first, second)
  if picks is Some(keys) {
    m.resolve(keys)
  } else {
    m.cells
  }
}
