///|
// A generation is a snapshot, including the index needed to relocate
// operands when a different occurrence is compiled first on the next edit.
priv struct Generation {
  program : Program
  roots : Array[Int32]
  bodies : Array[@solid.Solid?]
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
}

///|
fn Instruction::execute(
  op : Instruction,
  get : (Int32) -> @solid.Solid,
) -> @solid.Solid raise {
  match op {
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
) -> Generation raise {
  let count = p.ops.length()
  let prior = Array::make(count, -1)
  let bodies : Array[@solid.Solid?] = Array::make(count, None)
  let surfaces : Map[Int32, Surface] = Map([])
  let root_set : Map[Int32, Bool] = Map([])
  for r in roots {
    root_set[r] = true
  }
  let uses = p.use_counts(roots)
  let mut built = 0
  let mut reused = 0
  let mut dead = 0
  let mut retained = 0
  // Keep only one revision. Long histories can otherwise hold the full
  // intermediate geometry of every cut alive.
  let keep = Array::make(count, false)
  for id, op in p.ops {
    if uses[id] == 0 {
      dead += 1
      continue
    }
    if previous is Some(old) {
      let key = op.map_inputs(k => prior[k])
      if old.program.index.get(key) is Some(slot) {
        prior[id] = slot
        bodies[id] = old.bodies[slot]
        if root_set.contains(id) && old.surfaces.get(slot) is Some(surface) {
          surfaces[id] = surface
        }
      }
    }
    if bodies[id] is Some(_) {
      reused += 1
    } else {
      let value = op.execute(k => bodies[k].unwrap()) catch {
        err => fail(p.sites[id] + ": " + err.to_string())
      }
      bodies[id] = Some(value)
      built += 1
    }
    let cost = bodies[id].unwrap().faces.length()
    if retained + cost <= 100000 {
      keep[id] = true
      retained += cost
    }
    ignore(
      op.map_inputs(k => {
        uses[k] -= 1
        if uses[k] == 0 && !keep[k] {
          bodies[k] = None
        }
        k
      }),
    )
  }
  { program: p, roots, bodies, surfaces, built, reused, dead, }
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
fn Generation::surface(
  g : Generation,
  i : Int32,
  name : String,
) -> Surface raise {
  let id = g.roots[i]
  if g.surfaces.get(id) is Some(hit) {
    return hit
  }
  let body = g.bodies[id].unwrap()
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
  let surface = { mesh, repairs, span, topology, volume, }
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
    "reused": g.reused,
    "dead": g.dead,
    "roots": g.roots.length(),
  }
}
