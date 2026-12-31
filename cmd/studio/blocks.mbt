///|
#derive(FromJson, ToJson)
priv struct Block {
  source : Int32
  shift : Vec
  project : Bool
  nodes : Array[(Int32, Int32)]
  shapes : Array[(Int32, Int32)]
}

///|
fn Profile::insert_block(
  p : Profile,
  d : Design,
  source : Int32,
  shift : Vec,
  project : Bool,
) -> Profile raise {
  guard d.timeline.sketches().get(source) is Some(q) &&
    !q.plan.entities.is_empty() else {
    fail("Choose a populated sketch")
  }
  let mut next = p
  let nodes = q.points.map(row => {
    let (updated, id) = next.add_point(row.1, snap=false)
    next = updated
    (row.0, id)
  })
  let shapes = q.plan.entities.map(e => {
    let id = next.plan.next
    next = next.entity(e.shape, construction=e.construction)
    (e.id, id)
  })
  let block : Block = { source, shift, project, nodes, shapes, }
  {
    ..next,
    blocks: Some(p.blocks.unwrap_or([]) + [block]),
    plan: { ..next.plan, free: p.plan.free, },
  }
}

///|
fn Block::apply(
  b : Block,
  d : Design,
  inv : @solid.Frame,
  rows : Array[(Int32, Vec)],
  entities : Array[@sketch.Entity],
  limit : Int32,
) -> Unit raise {
  guard b.source >= 0 &&
    b.source < limit &&
    d.timeline.sketches().get(b.source) is Some(q) else {
    fail("Block must reference an earlier sketch")
  }
  let layout = q.solve(d, limit=b.source)
  let f = if b.project { inv.then(q.plane.frame(d)) } else { @solid.identity() }
  let ids = Map([])
  for (key, target) in b.nodes {
    guard q.points.search_by(r => r.0 == key) is Some(i) &&
      rows.search_by(r => r.0 == target) is Some(j) else {
      fail("Block point changed")
    }
    ids[key] = target
    let a = f.point(layout.points[i]).add(b.shift)
    rows[j] = (target, v(a.x, a.y, 0))
  }
  fn node(id : Int32) -> Int32 raise {
    guard ids.get(id) is Some(k) else { fail("Block topology changed") }
    k
  }
  for (key, target) in b.shapes {
    guard layout.entities.search_by(e => e.id == key) is Some(i) &&
      entities.search_by(e => e.id == target) is Some(j) else {
      fail("Block entity changed")
    }
    let e = layout.entities[i]
    guard e.shape is (Line(_, _) | Cubic(_, _, _, _)) ||
      f.z.z.abs() > 1 - 1.0e-9 else {
      fail("Use parallel planes for conics")
    }
    if e.shape is (Ellipse(_, _, _) | Oval(_, _, _)) && f.x.y.abs() > 1.0e-9 {
      fail("Align ellipse axes")
    }
    let shape : @sketch.Shape = match e.shape {
      Line(a, c) => Line(node(a), node(c))
      Cubic(a, c, g, h) => Cubic(node(a), node(c), node(g), node(h))
      Circle(a, r) => Circle(node(a), r)
      Arc(a, c, h) => Arc(node(a), node(c), if f.z.z < 0 { -h } else { h })
      Ellipse(a, x, y) => Ellipse(node(a), x, y)
      Oval(a, x, y) => Oval(node(a), x, y)
    }
    entities[j] = { ..entities[j], shape, }
  }
}

///|
fn Profile::trim_cubic(
  p : Profile,
  i : Int32,
  u : Double,
  split : Bool,
) -> Profile raise {
  guard u > 0 &&
    u < 1 &&
    p.shape(i) is Cubic(a, b, c, d) &&
    !p.blocks
    .unwrap_or([])
    .any(g => g.shapes.any(pair => pair.1 == p.plan.entities[i].id)) else {
    fail("Select a local cubic and fraction between 0 and 1")
  }
  fn mix(x : Vec, y : Vec) {
    x.scale(1 - u).add(y.scale(u))
  }
  let left = mix(p.point(a), p.point(b))
  let centre = mix(p.point(b), p.point(c))
  let right = mix(p.point(c), p.point(d))
  let m = mix(left, centre)
  let n = mix(centre, right)
  let mut q = p
  fn add(x : Vec) -> Int32 {
    let (next, k) = q.add_point(x, snap=false)
    q = next
    k
  }
  let joint = add(mix(m, n))
  let first : @sketch.Shape = Cubic(a, add(left), add(m), joint)
  let entities = q.plan.entities.copy()
  entities[i] = { ..entities[i], shape: first, }
  q = { ..q, plan: { ..q.plan, entities, }, }
  if split {
    let last : @sketch.Shape = Cubic(joint, add(n), add(right), d)
    q = q.entity(last, construction=entities[i].construction)
  }
  let removed = [b, c, d].filter(id => {
    !q.plan.entities.any(e => {
      match e.shape {
        Line(x, y) | Arc(x, y, _) => id == x || id == y
        Cubic(x, y, z, w) => [x, y, z, w].contains(id)
        Ellipse(x, _, _) | Oval(x, _, _) | Circle(x, _) => id == x
      }
    }) &&
    !q.plan.rules.any(r => r.a == id || r.b == id || r.axis == id) &&
    !q.links.any(l => l.id == id) &&
    !q.blocks.unwrap_or([]).any(g => g.nodes.any(pair => pair.1 == id))
  })
  let free = q.plan.free.filter(x => {
    match x {
      X(k) | Y(k) => !removed.contains(k)
      Size(_) => true
    }
  })
  {
    ..q,
    points: q.points.filter(pair => !removed.contains(pair.0)),
    plan: { ..q.plan, free, },
  }
}
