///|
// A generation is a snapshot, including the index needed to relocate
// operands when a different occurrence is compiled first on the next edit.
priv struct Generation {
  program : Program
  roots : Array[Int32]
  exact : Exact
  density : Array[Int32]
  polygons : Map[Int32, @solid.Solid]
  mut retained : Int32
  surfaces : Map[Int32, Surface]
  built : Int32
  reused : Int32
  dead : Int32
}

///|
priv struct Surface {
  mesh : @solid.Mesh
  repairs : Int32
  span : Double
  volume : Double
  topology : @solid.Topology
  engineering : Result[(@brep.Body, @brep.Properties), String]
}

///|
// This instruction has no independent display evaluator. Preserve the
// exact compiler's failing feature and cause through any parent operations.
priv suberror NeedsBoundary {
  NeedsBoundary
}

///|
fn Instruction::execute(
  op : Instruction,
  get : (Int32) -> @solid.Solid raise,
) -> @solid.Solid raise {
  match op {
    Sew(_)
    | Roof(_)
    | Construct(_, _, _, _)
    | TrimRegions(_, _, _)
    | FollowRegions(_, _, _)
    | TrimMaterial(_, _, _)
    | Skins(_)
    | Thickness(_, _)
    | FinishPart(_, _, _, _)
    | EditFace(_, _, _, _) => raise NeedsBoundary
    Producer(_, a) => get(a)
    Inspect(_, _) => fail("Review unresolved drawing references")
    SheetVolume(_, _) => fail("Check the sheet and its cut volumes")
    Lathe(profile, deg, n) =>
      @solid.from_boundary(
        @brep.revolve("~", profile, deg).body().mesh(density=n.max(4)),
      )
    Profile(profile, h) =>
      @solid.from_boundary(@brep.prism("~", profile, h).body().mesh())
    Block(w, d, h) => @solid.box(w, d, h)
    Frustum(a, b, h, n) => @solid.frustum(a, b, h, segments=n)
    RoundBox(w, d, h, r, n) => @solid.rounded_box(w, d, h, r, segments=n)
    Ruled(a, b) => @solid.loft(a, b)
    BlendRings(a, b) => @solid.blend(a, b)
    Turn(ring, deg, n) => @solid.revolve(ring, deg, n)
    Rail(ring, path) => @solid.sweep(ring, path)
    Place(f, a) => get(a).transform(f)
    Difference(a, b) => get(a).subtract(get(b)).simplify()
    Intersection(a, b) => get(a).intersect(get(b)).simplify()
    Union(parts) => @solid.union_all(parts.map(get)).simplify()
  }
}

///|
// Resolve the new graph against the last successful generation. An absent
// child maps to -1, which cannot equal a valid register. Hash collisions are
// resolved by full typed equality. Placement and object metadata stay separate.
fn Program::run(
  p : Program,
  roots : Array[Int32],
  previous : Generation?,
) -> Generation {
  let count = p.ops.length()
  let prior = Array::make(count, -1)
  let exact = p.evaluate(roots, previous.map(g => g.exact))
  let density = Array::make(count, 0)
  let surfaces : Map[Int32, Surface] = Map([])
  let root_set : Map[Int32, Bool] = Map([])
  for r in roots {
    root_set[r] = true
  }
  let uses = p.use_counts(roots)
  let mut built = 0
  let mut reused = 0
  let mut dead = 0
  for id, op in p.ops {
    if uses[id] == 0 {
      dead += 1
      continue
    }
    let key = op.map_inputs(k => {
      density[id] = density[id].max(density[k])
      prior[k]
    })
    match op {
      Frustum(_, _, _, n) | RoundBox(_, _, _, _, n) => density[id] = n
      Lathe(_, _, n) | Turn(_, _, n) => density[id] = n.max(4)
      Profile(_, _) => density[id] = 48
      _ => ()
    }
    if previous is Some(old) && old.program.index.get(key) is Some(slot) {
      prior[id] = slot
      reused += 1
      if root_set.contains(id) && old.surfaces.get(slot) is Some(surface) {
        surfaces[id] = surface
      }
    } else {
      built += 1
    }
  }
  {
    program: p,
    roots,
    exact,
    density,
    polygons: Map([]),
    retained: 0,
    surfaces,
    built,
    reused,
    dead,
  }
}

///|
fn Program::use_counts(p : Program, roots : Array[Int32]) -> Array[Int32] {
  let count = p.ops.length()
  let uses = Array::make(count, 0)
  for r in roots {
    uses[r] += 1
  }
  for i in 0..<count {
    let id = count - 1 - i
    if uses[id] > 0 {
      ignore(
        p.ops[id].map_inputs(k => {
          uses[k] += 1
          k
        }),
      )
    }
  }
  uses
}

///|
fn Scene::compile(scene : Scene, previous : Generation?) -> Generation raise {
  let p = Program::new()
  let roots = scene.objects.map(obj => p.lower(obj.shape, obj.id, 0))
  p.run(roots, previous)
}

///|
// Only unsupported roots request a polygon evaluation. Never read back
// polygon faces as analytic supports. Limit retention within one review.
fn Generation::polygon(g : Generation, id : Int32) -> @solid.Solid raise {
  if g.polygons.get(id) is Some(s) {
    return s
  }
  let value = g.program.ops[id].execute(k => g.polygon(k)) catch {
    NeedsBoundary => raise NeedsBoundary
    err => fail(g.program.sites[id] + ": " + detail(err))
  }
  let cost = value.faces.length()
  if g.retained + cost <= 100000 {
    g.polygons[id] = value
    g.retained += cost
  }
  value
}

///|
fn Generation::surface(
  g : Generation,
  i : Int32,
  name : String,
) -> Surface raise {
  let id = g.roots[i]
  if g.surfaces.get(id) is Some(hit) {
    return hit
  }
  let result = try {
    let boundary = g.exact.boundary(i)
    Ok((boundary, boundary.properties()))
  } catch {
    err => Err(detail(err))
  }
  let surface = match result {
    Ok((boundary, metrics)) => {
      let mesh = boundary.mesh(
        density=if g.density[id] == 0 { 48 } else { g.density[id] },
      )
      Surface::{
        mesh,
        repairs: 0,
        span: 0,
        volume: metrics.volume_mm3,
        topology: mesh.topology(),
        engineering: Ok((boundary, metrics)),
      }
    }
    Err(reason) => {
      let body = g.polygon(id) catch {
        NeedsBoundary => fail(reason)
        err => raise err
      }
      guard !body.faces.is_empty() else { fail("empty object: " + name) }
      let (mesh, repairs, span) = body.compact_mesh().seal_numerical_gaps()
      let topology = mesh.topology()
      let volume = body.volume()
      guard volume > 0 &&
        (volume - mesh.volume()).abs() < volume * 0.0001 &&
        topology.boundary_edges == 0 &&
        topology.orientation_errors == 0 &&
        topology.nonmanifold_edges == 0 else {
        fail("invalid solid " + name + " " + Json(topology).stringify())
      }
      { mesh, repairs, span, topology, volume, engineering: Err(reason), }
    }
  }
  g.surfaces[id] = surface
  surface
}

///|
fn Generation::stats(g : Generation) -> Json {
  let p = g.program
  {
    "schema": "moonmold.compiler-stats.v1",
    "visited": p.visits,
    "shared": p.shared,
    "folded": p.folded,
    "executed": g.built,
    "analytic_executed": g.exact.executed,
    "analytic_reused": g.exact.reused,
    "reused": g.reused,
    "dead": g.dead,
    "roots": g.roots.length(),
  }
}
