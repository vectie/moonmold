///|
// Split an arc into positive-weight spans of at most a quarter turn.
// Internal knots are not seams and consume no extra guide.
pub fn circular_edge(
  a : @solid.Vec,
  b : @solid.Vec,
  angle : Double,
) -> @nurbs.Curve raise {
  guard angle.abs() >= 0.001 && angle.abs() < 360 else {
    fail("Use an arc angle between 0 and 360 degrees in either direction")
  }
  let chord = b.sub(a)
  let theta = angle * @math.PI / 180
  let side = @solid.v(-chord.y, chord.x, 0)
  let mid = a.add(b).scale(0.5)
  let centre = if angle.abs() == 180 {
    mid
  } else {
    mid.add(side.scale(0.5 * @math.cos(theta / 2) / @math.sin(theta / 2)))
  }
  let x = a.sub(centre)
  let y = @solid.v(-x.y, x.x, 0)
  let n = @math.ceil(angle.abs() / 90).to_int()
  let w = @math.cos(theta / (2 * n.to_double()))
  let knots = [0.0, 0, 0]
  let poles : Array[@nurbs.Pole] = [{ point: a, weight: 1, }]
  for i in 1..<=(2 * n) {
    let t = i.to_double() / (2 * n.to_double())
    let weight = if i % 2 == 1 { w } else { 1.0 }
    let point = if i == 2 * n {
      b
    } else if angle.abs() == 180 {
      let normal = side.scale(if angle > 0 { -0.5 } else { 0.5 })
      (if i == 1 { a } else if i == 2 { mid } else { b }).add(normal)
    } else {
      centre
      .add(x.scale(@math.cos(theta * t) / weight))
      .add(y.scale(@math.sin(theta * t) / weight))
    }
    poles.push({ point, weight, })
    if i % 2 == 0 {
      knots.append([t, t])
    }
  }
  knots.push(1)
  @nurbs.curve(@nurbs.basis(2, knots), poles)
}

///|
// Work on a flat_row plane through the first seam, keeping ordinary XY
// sections in model coordinates. The longest baseline avoids deriving
// a normal from a near-tangent first span.
pub fn profile_plane(paths : Array[@nurbs.Curve]) -> @solid.Frame raise {
  guard paths.get(0) is Some(c) else { return @solid.identity() }
  for edge in paths {
    edge.validate()
  }
  let o = c.poles[0].point
  let mut u = @solid.v(0, 0, 0)
  for edge in paths {
    for p in edge.poles {
      let v = p.point.sub(o)
      if u.length() < v.length() {
        u = v
      }
    }
  }
  let mut n = @solid.v(0, 0, 0)
  for edge in paths {
    for p in edge.poles {
      let v = u.cross(p.point.sub(o))
      if n.length() < v.length() {
        n = v
      }
    }
  }
  guard n.length() > 1.0e-14 else { fail("Select a planar section") }
  let z = n.unit()
  let x = if z.x.abs() < 0.999999 {
    @solid.v(1, 0, 0)
  } else {
    @solid.v(0, 1, 0)
  }
  let y = z.cross(x).unit()
  let plane = @solid.Frame::{ origin: z.scale(o.dot(z)), x: y.cross(z), y, z, }
  let flat = paths.map(e => e.placed(plane.inverse()))
  let area = @brep.profile_area(flat)
  if area < 0 {
    { ..plane, y: y.scale(-1), z: z.scale(-1), }
  } else {
    plane
  }
}

///|
// Keep untouched source points bit-identical. A round trip through
// a tilted frame must not create a microscopic rail displacement.
pub fn restore_section(
  plane : @solid.Frame,
  edges : Array[@nurbs.Curve],
  original : Array[@nurbs.Curve],
) -> Array[@nurbs.Curve] raise {
  guard edges.length() == original.length() else {
    fail("Keep the existing seams")
  }
  edges.mapi((i, c) => {
    let old = original[i]
    let next = c.placed(plane)
    let last = c.poles.length() - 1
    @nurbs.curve(
      c.basis,
      next.poles.mapi((k, p) => {
        let previous = if k == last {
          old.poles.last()
        } else if k == 0 || old.basis == c.basis {
          old.poles.get(k)
        } else {
          None
        }
        if previous is Some(q) && q.point.sub(p.point).length() < 1.0e-12 {
          { ..p, point: q.point, }
        } else {
          p
        }
      }),
    )
  })
}

///|
// Station parameters survive inserting another row. Vertex i is the
// first pole of directed edge i. Neither ID depends on pole count.
#derive(Eq, FromJson, ToJson)
pub(all) struct SectionPlan {
  station : Double
  free : Array[Variable]
  rules : Array[Rule]
}

///|
pub fn SectionPlan::active(p : SectionPlan) -> Bool {
  !p.rules.is_empty() || !p.free.is_empty()
}

///|
pub fn Rule::dimension(r : Rule) -> Bool {
  r.kind is (Length | Radius | Diameter | Angle | Distance | Offset)
}

///|
pub fn SectionPlan::at(
  p : SectionPlan,
  station : Double,
  scale : Double,
) -> SectionPlan {
  let rules = p.rules.map(r => {
    if r.dimension() && r.kind != Angle {
      { ..r, value: r.value * scale, }
    } else {
      r
    }
  })
  { ..p, station, rules, }
}

///|
fn arc_from_rise(a : Vec, b : Vec, h : Double) -> @nurbs.Curve raise {
  let theta = -4.0 * @math.atan2(2 * h, b.sub(a).length()) * 180 / @math.PI
  let quarter = 90.0 * @math.round(theta / 90)
  circular_edge(
    a,
    b,
    if (quarter - theta).abs() < 1.0e-11 {
      quarter
    } else {
      theta
    },
  )
}

///|
// Check the complete rational representation. Three points alone would
// incorrectly promote an ellipse or a polynomial quadratic to a circle.
pub fn arc_rise(c : @nurbs.Curve) -> Double? {
  guard c.basis.degree == 2 && c.poles.length() >= 3 else { return None }
  let a = c.poles[0].point
  let b = c.poles[c.poles.length() - 1].point
  let d = b.sub(a)
  guard d.length() > 1.0e-6 else { return None }
  let h = c.at(0.5).point.sub(a.add(b).scale(0.5)).dot(left(d.unit()))
  guard h.abs() > 1.0e-6 else { return None }
  let arc = arc_from_rise(a, b, h) catch { _ => return None }
  guard c.basis == arc.basis else { return None }
  for i, q in arc.poles {
    let p = c.poles[i]
    if (p.weight - q.weight).abs() > 1.0e-12 ||
      p.point.sub(q.point).length() > 1.0e-10 {
      return None
    }
  }
  Some(h)
}

///|
pub fn keep_arc(
  original : @nurbs.Curve,
  edited : @nurbs.Curve,
) -> @nurbs.Curve raise {
  guard arc_rise(original) is Some(h) else { return edited }
  guard original.poles[0].weight == edited.poles[0].weight else {
    fail("Release the arc before editing its weight")
  }
  return arc_from_rise(edited.poles[0].point, edited.at(1).point, h)
}

///|
fn rise_for_radius(h : Double, half : Double, radius : Double) -> Double {
  guard radius >= half && half > 0 else { return h }
  let major = radius + ((radius - half) * (radius + half)).sqrt()
  let next = if h.abs() > half + 1.0e-10 { major } else { half * half / major }
  if h < 0 {
    -next
  } else {
    next
  }
}

///|
// Radius has zero derivative in the rise direction at a semicircle.
// Seed the selected branch analytically, then solve the whole system.
fn SectionPlan::seed(
  p : SectionPlan,
  id : Int32,
  h : Double,
  half : Double,
) -> Double {
  if p.free.contains(Size(id)) {
    for r in p.rules {
      if r.a == id && r.kind is (Radius | Diameter) {
        let radius = if r.kind is Diameter { r.value / 2 } else { r.value }
        return rise_for_radius(h, half, radius)
      }
    }
  }
  h
}

///|
pub fn SectionPlan::solve(
  p : SectionPlan,
  edges : Array[@nurbs.Curve],
) -> (Array[@nurbs.Curve], Layout) raise {
  let flat = p.prepare(edges)
  let layout = flat.plan.solve(flat.input)
  (flat.rebuild(layout), layout)
}

///|
priv struct FlatProfile {
  edges : Array[@nurbs.Curve]
  input : Array[(Int32, Vec)]
  rises : Array[Double?]
  plan : Plan
}

///|
fn SectionPlan::prepare(
  p : SectionPlan,
  edges : Array[@nurbs.Curve],
) -> FlatProfile raise {
  let n = edges.length()
  guard n >= 2 else { fail("Close the section first") }
  let input = edges.mapi((i, c) => {
    c.validate()
    let a = c.poles[0].point
    (i + 1, v(a.x, a.y, 0))
  })
  let entities : Array[Entity] = []
  let rises = edges.map(arc_rise)
  for i, c in edges {
    let id = i + 1
    let end = id % n + 1
    let shape : Shape = if c.basis.degree == 1 && c.poles.length() == 2 {
      Line(id, end)
    } else if rises[i] is Some(h) {
      let half = input[i].1.sub(input[end - 1].1).length() / 2
      Arc(id, end, p.seed(id, h, half))
    } else {
      continue
    }
    entities.push({ id, shape, construction: false, })
  }
  {
    edges,
    input,
    rises,
    plan: { next: n + 1, entities, free: p.free, rules: p.rules, },
  }
}

///|
fn FlatProfile::rebuild(
  flat : FlatProfile,
  layout : Layout,
) -> Array[@nurbs.Curve] raise {
  let { edges, input, rises, .. } = flat
  let n = edges.length()
  let out = edges.mapi((i, c) => {
    let j = (i + 1) % n
    let a = layout.points[i]
    let b = layout.points[j]
    let da = a.sub(input[i].1)
    let db = b.sub(input[j].1)
    let fixed = da.length() < 1.0e-12 && db.length() < 1.0e-12
    if rises[i] is Some(h) {
      for e in layout.entities {
        if e.id == i + 1 && e.shape is Arc(_, _, rise) {
          if fixed && (h - rise).abs() < 1.0e-12 {
            return c
          }
          return arc_from_rise(a, b, rise)
        }
      }
    }
    if fixed {
      return c
    }
    let poles = c.poles.mapi((k, q) => {
      let t = k.to_double() / (c.poles.length() - 1).to_double()
      { ..q, point: q.point.add(da.scale(1 - t)).add(db.scale(t)), }
    })
    @nurbs.curve(c.basis, poles)
  })
  guard @brep.profile_area(out) > 0 else {
    fail("Use a counterclockwise profile for constraints")
  }
  out
}

///|
pub fn constrain_sections(
  plans : Array[SectionPlan],
  source : @brep.Construction,
) -> @brep.Construction raise {
  solve_sections(plans, [], source).construction
}

///|
pub fn solve_sections(
  plans : Array[SectionPlan],
  links : Array[Coupling],
  source : @brep.Construction,
) -> SectionSolution raise {
  let (ts, profiles, guides) = match source {
    Through(ts, rows, rails) | GuidedSpine(ts, rows, rails, _, _, _, _) =>
      (ts, rows, rails)
    Spine(ts, rows, _, _, _, _) => (ts, rows, [])
    _ => fail("Select a loft or sweep")
  }
  let rows = @brep.correspond(profiles)
  guard ts.length() == rows.length() &&
    (!plans.is_empty() || !links.is_empty()) &&
    profiles.all(r => r.length() == rows[0].length()) &&
    (guides.is_empty() || guides.length() == rows[0].length()) else {
    fail("Check section correspondence")
  }
  let mut rails = guides
  let mut count = 0
  let slices : Array[Slice] = []
  let mut freedom = 0
  for i, t in ts {
    guard t >= 0 && t <= 1 && (i == 0 || ts[i - 1] < t) else {
      fail("Check section stations")
    }
    let coupled = links.any(c => c.first == t || c.second == t)
    let plan : SectionPlan = if plans.search_by(p => p.station == t) is Some(k) {
      guard plans[k].active() else { fail("Empty section plan") }
      count += 1
      plans[k]
    } else if coupled {
      { station: t, free: [], rules: [], }
    } else {
      continue
    }
    let row = rows[i]
    let plane = profile_plane(row)
    let flat_row = row.map(c => c.placed(plane.inverse()))
    guard flat_row.all(c => c.poles.all(q => q.point.z.abs() < 1.0e-8)) else {
      fail("Select a planar section")
    }
    if coupled {
      let flat = plan.prepare(flat_row)
      slices.push({ i, t, plane, flat, state: flat.plan.start(flat.input), })
      continue
    }
    let (edges, layout) = plan.solve(flat_row) catch {
      e => fail("Section t=" + t.to_string() + " " + e.to_string())
    }
    freedom += layout.freedom
    rows[i] = restore_section(plane, edges, row)
  }
  guard count == plans.length() else {
    fail("Unknown or repeated section station")
  }
  let (remaining, redundant) = solve_together(slices, links, rows)
  for i, solved in rows {
    let row = profiles[i]
    if solved == row {
      continue
    }
    rails = rails.mapi((j, c) => {
      c.move_station(ts, i, solved[j].poles[0].point.sub(row[j].poles[0].point))
    })
  }
  let construction : @brep.Construction = match source {
    Through(_, _, _) => Through(ts, rows, rails)
    GuidedSpine(_, _, _, path, x, a, tol) =>
      GuidedSpine(ts, rows, rails, path, x, a, tol)
    Spine(_, _, path, x, a, tol) => Spine(ts, rows, path, x, a, tol)
    _ => fail("Select a loft or sweep")
  }
  { construction, freedom: freedom + remaining, redundant, }
}
