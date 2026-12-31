///|
#derive(FromJson, ToJson)
priv enum Support {
  XY
  XZ
  YZ
  Attached(@brep.Reference)
  Work(WorkPlane)
}

///|
#derive(FromJson, ToJson)
priv struct Projection {
  id : Int32
  source : @brep.Reference
  end : Bool
}

///|
#derive(FromJson, ToJson)
priv struct Profile {
  plane : Support
  points : Array[(Int32, Vec)]
  plan : @sketch.Plan
  links : Array[Projection]
  blocks : Array[Block]?
  rail : @sketch.Spatial?
}

///|
fn empty_profile(plane : Support) -> Profile {
  {
    plane,
    points: [],
    plan: { next: 1, entities: [], free: [], rules: [], },
    links: [],
    blocks: None,
    rail: None,
  }
}

///|
fn Design::resolve(
  d : Design,
  k : @brep.Reference,
) -> (@brep.Body, Int32) raise {
  for p in d.parts {
    if p.id == k.occurrence && !p.presentation {
      return (p.body, p.body.locate(p.id, k))
    }
  }
  fail("Unresolved projection on " + k.occurrence)
}

///|
fn Support::frame(plane : Support, d : Design) -> @solid.Frame raise {
  match plane {
    Work(w) => w.frame(d)
    XY => @solid.identity()
    XZ => { origin: v(0, 0, 0), x: v(1, 0, 0), y: v(0, 0, 1), z: v(0, -1, 0), }
    YZ => { origin: v(0, 0, 0), x: v(0, 1, 0), y: v(0, 0, 1), z: v(1, 0, 0), }
    Attached(k) => {
      let (body, i) = d.resolve(k)
      guard k.kind is Face && body.faces[i].surface is Plane(_, _) else {
        fail("Select a planar face")
      }
      body.datum(k.occurrence, k).frame
    }
  }
}

///|
fn Profile::solve(
  p : Profile,
  d : Design,
  limit~ : Int32 = 2147483647,
) -> @sketch.Layout raise {
  let inv = p.plane.frame(d).inverse()
  let rows = p.points.copy()
  for link in p.links {
    let (body, i) = d.resolve(link.source)
    let q = inv.point(
      match link.source.kind {
        Vertex => body.vertices[i]
        Edge => {
          guard body.edges[i].curve is Line(a, b) else {
            fail("Project a straight edge")
          }
          if link.end {
            b
          } else {
            a
          }
        }
        Face => fail("Project a vertex or a straight edge")
      },
    )
    guard rows.search_by(pair => pair.0 == link.id) is Some(index) else {
      fail("Missing projected point")
    }
    guard !p.plan.free.contains(X(link.id)) && !p.plan.free.contains(Y(link.id)) else {
      fail("Projected points are fixed")
    }
    rows[index] = (link.id, v(q.x, q.y, 0))
  }
  if p.rail is Some(r) {
    ignore(r.solve())
  }
  let entities = p.plan.entities.copy()
  for b in p.blocks.unwrap_or([]) {
    b.apply(d, inv, rows, entities, limit)
  }
  let plan = { ..p.plan, entities, }
  plan.solve(rows)
}

///|
fn Profile::settle(p : Profile, d : Design) -> Profile raise {
  let layout = p.solve(d)
  {
    ..p,
    points: p.points.mapi((i, row) => (row.0, layout.points[i])),
    plan: { ..p.plan, entities: layout.entities, },
  }
}

///|
fn Profile::point(p : Profile, id : Int32) -> Vec raise {
  guard p.points.search_by(row => row.0 == id) is Some(i) else {
    fail("Unknown point")
  }
  p.points[i].1
}

///|
fn Profile::add_point(
  p : Profile,
  point : Vec,
  link~ : Projection? = None,
  snap~ : Bool = true,
) -> (Profile, Int32) {
  let mut id = 1
  for (k, q) in p.points {
    if snap && link is None && q.sub(point).length() < 1.0e-7 {
      return (p, k)
    }
    id = id.max(k + 1)
  }
  let links = p.links.copy()
  let free = p.plan.free.copy()
  if link is Some(item) {
    links.push({ ..item, id, })
  } else {
    free.push(X(id))
    free.push(Y(id))
  }
  (
    { ..p, links, points: p.points + [(id, point)], plan: { ..p.plan, free, }, },
    id,
  )
}

///|
fn Profile::entity(
  p : Profile,
  shape : @sketch.Shape,
  construction~ : Bool = false,
) -> Profile {
  let id = p.plan.next
  let free = p.plan.free.copy()
  if shape is Circle(_, _) {
    free.push(Size(id))
  }
  {
    ..p,
    plan: {
      ..p.plan,
      next: id + 1,
      entities: p.plan.entities + [{ id, shape, construction, }],
      free,
    },
  }
}

///|
fn Profile::project(
  p : Profile,
  d : Design,
  key : @brep.Reference,
) -> Profile raise {
  let (a, i) = p.add_point(
    v(0, 0, 0),
    link=Some({ id: 0, source: key, end: false, }),
  )
  if key.kind is Vertex {
    return a.settle(d)
  }
  let (b, j) = a.add_point(
    v(0, 0, 0),
    link=Some({ id: 0, source: key, end: true, }),
  )
  b.entity(Line(i, j), construction=true).settle(d)
}

///|
fn Profile::drag(
  p : Profile,
  d : Design,
  id : Int32,
  position : Vec,
) -> Profile raise {
  guard !p.blocks.unwrap_or([]).any(b => b.nodes.any(pair => pair.1 == id)) &&
    !p.links.any(l => l.id == id) else {
    fail("Projected point follows the part")
  }
  let points = p.points.map(row => {
    if row.0 == id {
      (id, position)
    } else {
      row
    }
  })
  let free = p.plan.free.filter(x => x != X(id) && x != Y(id))
  let solved = Profile::{ ..p, points, plan: { ..p.plan, free, }, }.settle(d)
  { ..solved, plan: { ..solved.plan, free: p.plan.free, }, }
}

///|
fn Profile::rule(p : Profile, d : Design, r : @sketch.Rule) -> Profile raise {
  let candidate = { ..p, plan: { ..p.plan, rules: p.plan.rules + [r], }, }
  candidate.settle(d) catch {
    err => {
      let alternatives = []
      for i in 0..<p.plan.rules.length() {
        let rules = candidate.plan.rules.copy()
        ignore(rules.remove(i))
        try {
          ignore(Profile::{ ..p, plan: { ..p.plan, rules, }, }.solve(d))
          alternatives.push(i + 1)
        } catch {
          _ => ()
        }
      }
      if !alternatives.is_empty() {
        fail(
          err.to_string() +
          " · try removing one of " +
          Json(alternatives).stringify(),
        )
      }
      fail(err.to_string())
    }
  }
}

///|
fn Timeline::sketches(t : Timeline) -> Array[Profile] {
  t.profiles.unwrap_or([])
}

///|
fn Timeline::sketch(t : Timeline, index : Int32, p : Profile) -> Timeline raise {
  guard p.blocks.unwrap_or([]).all(b => b.source >= 0 && b.source < index) else {
    fail("Use an earlier sketch")
  }
  let profiles = t.sketches().copy()
  if index == profiles.length() {
    profiles.push(p)
  } else if profiles.get(index) is Some(_) {
    profiles[index] = p
  } else {
    fail("Missing sketch")
  }
  { ..t, profiles: Some(profiles), }
}
