///|
// One row per contour, one column per directed seam. Keep whole
// rational edges so selecting a corner never polygonizes a profile.
priv struct Loft {
  authored : Json?
  stop : @brep.PassageStop?
  group : WireGroup?
  links : Array[@sketch.Coupling]
  status : (Int32, Array[Int32])
  bindings : Array[@sketch.SectionPlan]
  ts : Array[Double]
  rows : Array[Array[@nurbs.Curve]]
  rails : Array[@nurbs.Curve]
  sweep : Sweep?
}

///|
priv struct Sweep {
  path : @nurbs.Curve
  x : @solid.Vec
  twist : Double
  tolerance : Double
  guided : Bool
  plan : @sketch.Spatial?
}

///|
fn Loft::read(
  c : @brep.Construction,
  links~ : Array[@sketch.Coupling] = [],
  status~ : (Int32, Array[Int32]) = (0, []),
  bindings~ : Array[@sketch.SectionPlan] = [],
  plan~ : @sketch.Spatial? = None,
) -> Loft raise {
  match c {
    Through(ts, profiles, rails) =>
      {
        stop: None,
        authored: None,
        group: None,
        links,
        status,
        bindings,
        ts,
        rows: @brep.correspond(profiles),
        rails,
        sweep: None,
      }
    Spine(ts, profiles, path, x, twist, tolerance)
    | GuidedSpine(ts, profiles, _, path, x, twist, tolerance) => {
      let rails = match c {
        GuidedSpine(_, _, guides, _, _, _, _) => guides
        _ => []
      }
      let guided = c is GuidedSpine(_, _, _, _, _, _, _)
      {
        stop: None,
        authored: None,
        group: None,
        links,
        status,
        bindings,
        ts,
        rows: @brep.correspond(profiles),
        rails,
        sweep: Some({ path, x, twist, tolerance, guided, plan, }),
      }
    }
    _ => fail("Select a loft or sweep")
  }
}

///|
fn Loft::source(s : Loft) -> @brep.Construction {
  match s.sweep {
    None => Through(s.ts, s.rows, s.rails)
    Some(p) if p.guided =>
      GuidedSpine(s.ts, s.rows, s.rails, p.path, p.x, p.twist, p.tolerance)
    Some(p) => Spine(s.ts, s.rows, p.path, p.x, p.twist, p.tolerance)
  }
}

///|
fn Loft::node(s : Loft) -> Json {
  let body : Json = if s.sweep is Some(p) && p.plan is Some(plan) {
    [
      "SpatialSweep",
      Json(plan),
      Json(s.ts),
      Json(s.rows),
      Json(p.x),
      Json(p.twist),
      Json(p.tolerance),
    ]
  } else {
    ["Freeform", Json(s.source())]
  }
  let node : Json = if !s.links.is_empty() {
    ["Coupled", Json(s.bindings), Json(s.links), body]
  } else if s.bindings.is_empty() {
    body
  } else {
    ["Sectioned", Json(s.bindings), body]
  }
  if s.stop is Some(limit) {
    ["Blind", Json(limit), node]
  } else {
    node
  }
}

///|
fn Loft::binding(s : Loft, i : Int32) -> @sketch.SectionPlan {
  for p in s.bindings {
    if p.station == s.ts[i] {
      return p
    }
  }
  { station: s.ts[i], free: [], rules: [], }
}

///|
fn Loft::with_plan(s : Loft, plan : @sketch.SectionPlan) -> Loft {
  let bindings = s.bindings.filter(p => p.station != plan.station)
  if plan.active() {
    bindings.push(plan)
  }
  bindings.sort_by((a, b) => a.station.compare(b.station))
  { ..s, bindings, }
}

///|
priv struct LoftSeed {
  profile : String
  count : Int32
  width : Double
  depth : Double
  height : Double
  top : Double
  shift : Double
  sweep : (Double, String, Int32)?
}

///|
fn LoftSeed::build(
  seed : LoftSeed,
  custom : Array[@nurbs.Curve]?,
  binding? : @sketch.SectionPlan,
) -> Json raise {
  let { profile, count, width, depth, height, top, shift, sweep, } = seed
  guard count >= 2 && count <= 8 else { fail("Use 2–8 sections") }
  guard custom is Some(_) || profile == "rectangle" || profile == "ellipse" else {
    fail("Choose a closed profile")
  }
  let ts = Array::makei(count, i => i.to_double() / (count - 1).to_double())
  let rows = ts.map(t => {
    let scale = 1.0 + t * (top / 100 - 1)
    fn vertex(x : Double, y : Double) {
      if sweep is Some(_) {
        return @solid.v(width * scale * x / 2, depth * scale * y / 2, 0)
      }
      @solid.v(
        width * (1 + scale * x) / 2 + shift * t,
        depth * (1 + scale * y) / 2,
        height * t,
      )
    }
    if custom is Some(edges) {
      edges.map(c => {
        @nurbs.curve(
          c.basis,
          c.poles.map(q => {
            let point = q.point
              .scale(scale)
              .add(
                if sweep is Some(_) {
                  @solid.v(0, 0, 0)
                } else {
                  @solid.v(shift * t, 0, height * t)
                },
              )
            { ..q, point, }
          }),
        )
      })
    } else if profile == "rectangle" {
      let corners = [vertex(-1, -1), vertex(1, -1), vertex(1, 1), vertex(-1, 1)]
      corners.mapi((j, p) => {
        @nurbs.curve(@nurbs.bezier(1), [
          { point: p, weight: 1, },
          { point: corners[(j + 1) % 4], weight: 1, },
        ])
      })
    } else {
      let ends = [vertex(1, 0), vertex(0, 1), vertex(-1, 0), vertex(0, -1)]
      let corners = [vertex(1, 1), vertex(-1, 1), vertex(-1, -1), vertex(1, -1)]
      ends.mapi((j, p) => {
        @nurbs.curve(@nurbs.bezier(2), [
          { point: p, weight: 1, },
          { point: corners[j], weight: 0.5.sqrt(), },
          { point: ends[(j + 1) % 4], weight: 1, },
        ])
      })
    }
  })
  let route = if sweep is Some((twist, driver, n)) {
    guard n >= 3 && n <= 8 else { fail("Use 3–8 path points") }
    guard driver == "guided" || driver == "sketch" || driver == "interpolate" else {
      fail("Unknown sweep path")
    }
    let mut path = @nurbs.curve(
      @nurbs.bezier(2),
      [0.0, 0.5, 1.0].map(t => {
        let point = @solid.v(
          (if custom is Some(_) { 0.0 } else { width / 2 }) +
          (if t == 1 { shift } else { 0 }),
          if custom is Some(_) {
            0.0
          } else {
            depth / 2
          },
          height * t,
        )
        { point, weight: 1, }
      }),
    )
    // Knot insertion adds editable poles without moving the initial quadratic.
    if driver != "interpolate" {
      for k in 1..<(n - 2) {
        path = path.insert(k.to_double() / (n - 2).to_double())
      }
    }
    let plan = if driver == "guided" {
      None
    } else {
      let ids = Array::makei(n, i => i + 1)
      let points = ids.mapi((i, id) => {
        let point = if driver == "interpolate" {
          path.at(i.to_double() / (n - 1).to_double()).point
        } else {
          path.poles[i].point
        }
        (id, point)
      })
      let free : Array[(Int32, @sketch.Axis)] = [(n, X), (n, Z)]
      let rules : Array[@sketch.Relation] = [
        Offset(1, n, X, shift),
        Offset(1, n, Z, height),
      ]
      for i in 1..<(n - 1) {
        free.push((i + 1, Z))
        rules.push(Offset(1, i + 1, Z, points[i].1.z))
      }
      let rail : @sketch.Rail = if driver == "interpolate" {
        Interpolate(ids)
      } else {
        Rational(ids, 2, path.basis.knots, path.poles.map(q => q.weight))
      }
      Some(@sketch.Spatial::{ points, free, rules, rail, })
    }
    Some(Sweep::{
      plan,
      path,
      x: @solid.v(1, 0, 0),
      twist,
      tolerance: 0.01,
      guided: plan is None,
    })
  } else {
    None
  }
  let rails = if route is Some({ guided: false, .. }) {
    []
  } else {
    Array::makei(rows[0].length(), j => {
      @nurbs.spline(ts, rows.map(row => row[j].poles[0].point))
    })
  }
  let bindings = if binding is Some(p) && p.active() {
    ts.map(t => p.at(t, 1.0 + t * (top / 100 - 1)))
  } else {
    []
  }
  let loft = Loft::{
    stop: None,
    authored: None,
    group: None,
    ts,
    rows,
    rails,
    sweep: route,
    bindings,
    links: [],
    status: (0, []),
  }
  ["Feature", if route is Some(_) { "sweep" } else { "loft" }, loft.node()]
}

///|
// The guide and both incident section edges share the corner.
// Preserve all other stations, the rational weights and the seam.
fn Loft::with_row(s : Loft, i : Int32, row : Array[@nurbs.Curve]) -> Loft raise {
  let rows = s.rows.copy()
  rows[i] = row
  let rails = s.rails.mapi((j, c) => {
    let delta = row[j].poles[0].point.sub(s.rows[i][j].poles[0].point)
    c.move_station(s.ts, i, delta)
  })
  { ..s, rows, rails, }
}

///|
fn Loft::corner(s : Loft, i : Int32, j : Int32, p : @solid.Vec) -> Loft raise {
  let row = s.rows[i].copy()
  let delta = p.sub(row[j].poles[0].point)
  for index in [j, (j + row.length() - 1) % row.length()] {
    let c = row[index]
    let last = c.poles.length() - 1
    let poles = c.poles.mapi((k, q) => {
      let step = if index == j { last - k } else { k }
      let point = if step == last {
        p
      } else {
        q.point.add(delta.scale(step.to_double() / last.to_double()))
      }
      { ..q, point, }
    })
    row[index] = @nurbs.curve(c.basis, poles)
  }
  s.with_row(i, row)
}

///|
fn Loft::centre(s : Loft, i : Int32) -> @solid.Vec {
  let row = s.rows[i]
  row
  .fold(init=@solid.v(0, 0, 0), (a, c) => a.add(c.poles[0].point))
  .scale(1.0 / row.length().to_double())
}

///|
fn Loft::transform(
  s : Loft,
  i : Int32,
  at : @solid.Vec,
  sx : Double,
  sy : Double,
  angle : Double,
  together : Bool,
) -> Loft raise {
  let origin = s.centre(i)
  let frame = @solid.rz(angle)
  fn transform_row(profile : Loft) -> Loft raise {
    let row = profile.rows[i].map(c => {
      let poles = c.poles.map(q => {
        let d = q.point.sub(origin)
        let point = at.add(
          frame.direction(@solid.v(d.x * sx / 100, d.y * sy / 100, d.z)),
        )
        { ..q, point, }
      })
      @nurbs.curve(c.basis, poles)
    })
    { ..profile.with_row(i, row), authored: None, }
  }
  if !together {
    return transform_row(s)
  }
  guard s.group is Some(g) && g.active == 0 else {
    fail("Select the outer profile")
  }
  WireGroup::{
    ..g,
    shell: transform_row(g.shell),
    holes: g.holes.map(h => (h.0, transform_row(h.1))),
  }.view()
}

///|
// A between-section handle deforms just one guide, with zero
// displacement and unchanged derivatives at each adjacent station.
fn Loft::midpoint(s : Loft, i : Int32) -> (Int32, Double) {
  let next = (i + 1).min(s.ts.length() - 1)
  (next, (s.ts[next - 1] + s.ts[next]) / 2)
}

///|
fn Loft::bend(s : Loft, i : Int32, j : Int32, p : @solid.Vec) -> Loft raise {
  guard s.rails.get(j) is Some(c) else { fail("Missing guide") }
  let (k, t) = s.midpoint(i)
  let ts = s.ts.copy()
  ts.insert(k, t)
  let rails = s.rails.copy()
  rails[j] = c.move_station(ts, k, p.sub(c.at(t).point))
  { ..s, rails, }
}

///|
// Positional wall names can be referenced by later features. Never
// renumber them under a cut, a dimension or a finish.
fn independent_sections(shape : Json) -> Bool {
  match shape {
    ["Move", _, child]
    | ["Transform", _, child]
    | ["Shift", child, _]
    | ["Stations", _, child]
    | ["Feature", _, child] => independent_sections(child)
    ["Freeform", ["Through" | "Spine" | "GuidedSpine", ..]]
    | ["SpatialSweep", ..] => true
    _ => false
  }
}

///|
// For a guided part the new seam follows an isocurve of the original
// wall in local coordinates. Interpolating only through the vertices
// would erase the displacement between two guide stations.
fn Loft::split_wall(s : Loft, j : Int32, t : Double) -> Loft raise {
  guard t > 0 && t < 1 else { fail("Use an interior edge parameter") }
  let rows = s.rows.map(row => {
    let (a, b) = row[j].split(t)
    let next = row.copy()
    next[j] = a
    next.insert(j + 1, b)
    next
  })
  let rails = s.rails.copy()
  if !rails.is_empty() {
    let k = (j + 1) % rails.length()
    let wall = @nurbs.network(s.ts, s.rows.map(r => r[j]), [0, 1], [
      rails[j],
      rails[k],
    ])
    rails.insert(j + 1, wall.transpose().iso(t))
  }
  { ..s, rows, rails, }
}

///|
fn Loft::beyond_floor(s : Loft, i : Int32) -> Bool {
  guard s.stop is Some(stop) else { return false }
  if stop.from_start {
    s.ts[i] > stop.station
  } else {
    s.ts[i] < stop.station
  }
}
