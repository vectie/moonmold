///|
// Immutable journal entries contain operations and stable feature keys.
// A cursor is independent of undo and suppression. Moving the cursor
// never removes the operations to its right.
#derive(ToJson, FromJson)
priv struct Timeline {
  base : Json
  parameters : Parameters?
  requirements : Array[Requirement]?
  family : Array[Variant]?
  active_size : String?
  materials : Map[String, String]?
  modules : Array[Module]?
  instances : Array[Instance]?
  sheets : Array[SheetEdit]?
  profiles : Array[Profile]?
  mates : Array[Mate]?
  groups : Array[RigidSet]?
  gauges : Array[Gauge]?
  exchange : Origin?
  book : Book?
  steps : Array[Step]
  cursor : Int32
}

///|
#derive(ToJson, FromJson)
priv struct Step {
  offset : Vec?
  part : String
  id : String
  label : String
  enabled : Bool
  op : Op
}

///|
#derive(ToJson, FromJson)
priv enum Op {
  Perimeter(@brep.Reference, Double, Bool)
  BevelPair(@brep.Reference, @brep.Reference, Double, Double)
  Repeat(Series)
  Thicken(Int32, Double)
  SewSheets(Array[(String, Int32, Bool)])
  Skin(Patch)
  Routed(Route)
  Formed(Stock)
  Mold(@brep.Reference, Molding)
  Build(Feature)
  Row(@brep.Reference, Row)
  Direct(@brep.Reference, @brep.Edit)
  Finish(@brep.Reference, @brep.Finish)
}

///|
fn Op::creates(op : Op) -> Bool {
  op
  is (Build({ mode: Create, .. })
  | Formed(_)
  | Repeat({ mode: Create, .. })
  | Thicken(_, _)
  | SewSheets(_)
  | Skin(_)
  | Routed({ kind: Sweep | Loft, .. }))
}

///|
fn Op::keys(op : Op) -> Array[@brep.Reference] {
  match op {
    BevelPair(edge, side, _, _) => [edge, side]
    Perimeter(k, _, _) => [k]
    Formed(_)
    | Routed(_)
    | Thicken(_, _)
    | Skin(_)
    | Repeat(_)
    | SewSheets(_) => []
    Mold(k, _) | Row(k, _) => [k]
    Build(recipe) => if recipe.stop is Some(k) { [k] } else { [] }
    Direct(
      k,
      Replace(b, _)
      | MatchFace(b, _, _)
      | Merge(b)
      | Hollow(_, Some(b)),
    ) => [k, b]
    Direct(k, MatchBand(a, _, _, b, _, _)) => [k, a, b]
    Direct(k, Chamfer(_, more) | Fillet(_, more))
    | Finish(k, Openings(more, _)) => [k] + more
    Finish(k, ThroughShell(b, _, _)) => [k, b]
    Direct(k, _) | Finish(k, _) => [k]
  }
}

///|
fn Step::lower(f : Step, body : Json, t : Timeline, doc : Json) -> Json raise {
  match f.op {
    Perimeter(k, n, round) => {
      guard k.occurrence == f.part && k.kind is Face && n > 0 else {
        fail("Pick a face and positive edge size")
      }
      let (b, i) = evaluate(t, doc, None).resolve(k)
      guard b.faces[i].surface is Plane(_, _) &&
        b.faces[i].loops.get(0) is Some(wire) &&
        !wire.is_empty() else {
        fail("Select a planar outer perimeter")
      }
      let edges = wire.map(e => b.bind(f.part, Edge, e.edge))
      let rest = edges[1:].to_owned()
      let edit : @brep.Edit = if round {
        Fillet(n, rest)
      } else {
        Chamfer(n, rest)
      }
      ["Direct", f.id, Json(edges[0]), Json(edit), body]
    }
    BevelPair(edge, side, x, y) =>
      evaluate(t, doc, None).bevel_pair(f.id, body, edge, side, x, y)
    Formed(recipe) => {
      let shape = recipe.compile(false, timeline=t).0
      if f.offset is Some(p) {
        ["Move", Json(p), shape]
      } else {
        shape
      }
    }
    Repeat(_) => fail("Missing pattern operands")
    Routed(r) => r.lower(t, body, f.id)
    Thicken(i, wall) =>
      ["Feature", Json(f.id), ["Freeform", Json(t.skin(i, wall))]]
    SewSheets(rows) => {
      let sheets = t.patches()
      let faces = rows.map(row => {
        guard sheets.get(row.1) is Some(sheet) else {
          fail("Choose a sheet for " + row.0)
        }
        (row.0, sheet, row.2)
      })
      [
        "Feature",
        Json(f.id),
        ["Freeform", Json(@brep.Construction::Sewn(faces))],
      ]
    }
    Skin(p) => ["Feature", Json(f.id), ["Freeform", Json(p.surfaces(t).0)]]
    Mold(k, recipe) => recipe.lower(k, f.id, body, evaluate(t, doc, None))
    Row(k, r) => r.lower(k, f.id, body)
    Build(r) => {
      guard t.sketches().get(r.sketch) is Some(profile) else {
        fail("Missing profile")
      }
      let linked = profile.plane is (Attached(_) | Work(_)) ||
        profile.blocks is Some(_) ||
        !profile.links.is_empty() ||
        r.stop is Some(_) ||
        r.tool == Through
      let seed = evaluate(t, if linked { doc } else { blank() }, None)
      let shape = r.shape(f.id, t, seed)
      match r.mode {
        Create => shape
        Union => ["Join", [body, shape]]
        Subtract => ["Cut", body, [shape]]
        Intersect => ["Common", body, shape]
      }
    }
    Direct(k, edit) => ["Direct", f.id, Json(k), Json(edit), body]
    Finish(k, edit) => {
      // Keep occurrence keys in the journal. The solid evaluator receives
      // part-local keys for every opening, including additional picks.
      fn within(pick : @brep.Reference) -> @brep.Reference raise {
        guard pick.occurrence == k.occurrence && Json(pick) is Object(fields) else {
          fail("Choose openings on one part")
        }
        fields["occurrence"] = "part"
        @json.from_json(Json::object(fields))
      }
      let finish = match edit {
        Openings(others, wall) =>
          @brep.Finish::Openings(others.map(within), wall)
        ThroughShell(end, wall, tol) => ThroughShell(within(end), wall, tol)
        _ => edit
      }
      ["Finish", f.id, Json(within(k)), Json(finish), body]
    }
  }
}

///|
fn Timeline::read(source : Json) -> Timeline raise {
  guard source is Object(doc) && doc.get("objects") is Some(Array(items)) else {
    fail("Expected a scene with parts")
  }
  let steps = []
  let base = doc.copy()
  let rows = items.map(item => {
    guard item is Object(row) &&
      item is { "id": String(part), "shape": shape, .. } else {
      fail("Expected a part and its shape")
    }
    let reverse = []
    let mut current = shape
    while current is [String(tag), String(id), key, args, child] &&
          (tag == "Direct" || tag == "Finish") {
      let op : Op = if tag == "Direct" {
        Direct(@json.from_json(key), @json.from_json(args))
      } else {
        Finish(@json.from_json(key), @json.from_json(args))
      }
      reverse.push(Step::{
        part,
        id,
        label: id,
        enabled: true,
        op,
        offset: None,
      })
      current = child
    }
    steps.append(reverse.rev())
    let obj = row.copy()
    obj["shape"] = current
    Json::object(obj)
  })
  base["objects"] = Json::array(rows)
  {
    base: Json::object(base),
    parameters: None,
    requirements: None,
    family: None,
    active_size: None,
    materials: None,
    modules: None,
    instances: None,
    sheets: None,
    profiles: None,
    mates: None,
    groups: None,
    gauges: None,
    exchange: None,
    book: None,
    steps,
    cursor: steps.length(),
  }
}

///|
fn Step::uses(f : Step, other : Step) -> Bool {
  if f.op is Repeat(r) &&
    other.part == r.source &&
    (r.features.contains(other.id) || other.op.creates()) {
    return true
  }
  if f.part == other.part && other.op.creates() {
    return true
  }
  f.part == other.part &&
  f.op
  .keys()
  .any(key => {
    key.owners.any(group => {
      group.any(name => {
        name.has_prefix(other.id + "/") ||
        name == other.id ||
        (other.op is Row(_, _) && name.has_prefix(other.id + "-hole-")) ||
        (other.op is Repeat(_) && name.has_prefix(other.id + "-copy-"))
      })
    })
  })
}

///|
fn Timeline::dependents(t : Timeline, index : Int32) -> Array[Int32] {
  let seen = [index]
  let result = []
  for i in (index + 1)..<t.steps.length() {
    let inputs = t.supports(i)
    if seen.any(k => {
        t.steps[i].uses(t.steps[k]) ||
        inputs.any(key => {
          key.occurrence == t.steps[k].part &&
          (
            t.steps[k].op.creates() ||
            key.owners.any(group => {
              group.any(n => {
                n.has_prefix(t.steps[k].id + "/") ||
                (
                  t.steps[k].op is Repeat(_) &&
                  n.has_prefix(t.steps[k].id + "-copy-")
                )
              })
            })
          )
        })
      }) {
      result.push(i)
      seen.push(i)
    }
  }
  result
}

///|
priv struct Lowering {
  operation : Json
  profile : Json
  input : Json
  references : Array[Json]
  output : Json
  reused : Bool
}

///|
fn Timeline::source(
  t : Timeline,
  prior~ : Map[(String, String), Lowering] = Map([]),
  lowered~ : Map[(String, String), Lowering] = Map([]),
) -> Json raise {
  guard t.cursor >= 0 &&
    t.cursor <= t.steps.length() &&
    t.base is Object(base) &&
    base.get("objects") is Some(Array(items)) else {
    fail("Invalid timeline")
  }
  let rows = items.copy()
  let indices = Map([])
  for i, item in rows {
    guard item is { "id": String(name), .. } else {
      fail("Missing part identifier")
    }
    indices[name] = i
  }
  let names = Map([])
  for j, f in t.steps {
    if f.op.creates() {
      guard !indices.contains(f.part) else { fail("Duplicate part") }
      indices[f.part] = -1
    }
    guard indices.contains(f.part) &&
      !names.contains((f.part, f.id)) &&
      !f.id.is_empty() else {
      fail("Missing part or duplicate feature " + f.id)
    }
    names[(f.part, f.id)] = j
  }
  fn doc() -> Json {
    if rows.is_empty() {
      return blank()
    }
    let next = if base.get("schema") ==
      Some(Json::string("vectie.moonmold.sketch-space.v1")) {
      guard stock(Json::null(), "placeholder") is Object(m) else {
        return blank()
      }
      m
    } else {
      base.copy()
    }
    next["objects"] = Json::array(rows.copy())
    Json::object(next)
  }
  fn lower(f : Step, body : Json) -> Json raise {
    let key = (f.part, f.id)
    let operation = Json((f.op, f.offset))
    let refs = f.op.keys().copy()
    let profile = if f.op is (Thicken(_, _) | SewSheets(_)) {
      Json((t.profiles, t.sheets))
    } else if f.op is Repeat(r) {
      Json((doc(), r.operands(lowered), t.sketches().get(r.frame)))
    } else if f.op is Formed(Catalog(stock)) && stock.form == PathStock {
      Json(t.sketches().get(stock.radius.to_int() - 1).bind(p => p.rail))
    } else if f.op is Skin(p) {
      guard p.first >= 0 &&
        p.count >= 2 &&
        p.count <= t.sketches().length() - p.first else {
        fail("Check surface paths")
      }
      Json(Array::makei(p.count, i => t.sketches()[p.first + i].rail))
    } else if f.op is Routed(r) {
      let profiles = t.sketches()
      let inputs = r.regions.mapi((i, _) => Json(profiles.get(r.start + i)))
      if r.path >= 0 {
        for j in r.path..<profiles.length() {
          inputs.push(Json(profiles[j].rail))
          if r.kind != Loft {
            break
          }
        }
      }
      Json(inputs)
    } else if f.op is Build(r) && t.sketches().get(r.sketch) is Some(p) {
      if p.plane is Attached(k) {
        refs.push(k)
      } else if p.plane is Work(w) {
        refs.append(w.keys)
      }
      for projection in p.links {
        refs.push(projection.source)
      }
      if p.blocks is Some(_) || r.tool == Through {
        Json((t.profiles, doc()))
      } else {
        Json(p)
      }
    } else {
      Json::null()
    }
    let references = refs.map(k => {
      if indices.get(k.occurrence) is Some(i) && rows.get(i) is Some(item) {
        item
      } else {
        Json::null()
      }
    })
    if prior.get(key) is Some(old) &&
      old.operation == operation &&
      old.profile == profile &&
      old.input == body &&
      old.references == references {
      lowered[key] = { ..old, reused: true, }
      return old.output
    }
    let needs_parts = f.op
      is (Mold(_, _) | BevelPair(_, _, _, _) | Perimeter(_, _, _)) ||
      (
        f.op is Build(r) &&
        (
          !refs.is_empty() ||
          r.tool == Through ||
          t.sketches().get(r.sketch) is Some({ blocks: Some(_), .. })
        )
      )
    let output = try {
      if f.op is Repeat(r) {
        r.lower(t, doc(), body, f.id, lowered)
      } else {
        f.lower(body, t, if needs_parts { doc() } else { blank() })
      }
    } catch {
      err => fail(f.part + " / " + f.label + " · " + err.to_string())
    }
    lowered[key] = {
      operation,
      profile,
      input: body,
      references,
      output,
      reused: false,
    }
    output
  }
  for j, f in t.steps {
    for k, producer in t.steps {
      if j != k &&
        f.uses(producer) &&
        (k >= j || (f.enabled && j < t.cursor && !producer.enabled)) {
        fail(f.label + " needs " + producer.label)
      }
    }
    for key in f.op.keys() {
      for group in key.owners {
        for name in group {
          let tag = name.split("/").next().unwrap().to_owned()
          if names.get((f.part, tag)) is Some(i) &&
            (i >= j || (f.enabled && j < t.cursor && !t.steps[i].enabled)) {
            fail(f.label + " needs " + t.steps[i].label)
          }
        }
      }
    }
    if j >= t.cursor || !f.enabled {
      continue
    }
    if f.op.creates() {
      let shape = lower(f, Json::null())
      indices[f.part] = rows.length()
      rows.push({
        "id": Json(f.part),
        "shape": shape,
        "material": "steel",
        "presentation_only": false,
        "rgb": 9222832,
      })
      continue
    }
    let i = indices[f.part]
    guard i >= 0 else { fail("Missing upstream solid") }
    guard rows[i] is Object(row) && row.get("shape") is Some(body) else {
      fail("Missing body for " + f.label)
    }
    let obj = row.copy()
    obj["shape"] = lower(f, body)
    rows[i] = Json::object(obj)
  }
  t.assign_materials(rows)
  t.place(doc())
}

///|
fn Timeline::next_id(t : Timeline) -> String {
  let base = t.base.stringify()
  for k = 1; ; k = k + 1 {
    let name = "edit-" + k.to_string()
    if !t.steps.any(f => f.id == name) && !base.contains("\"" + name + "\"") {
      break name
    }
  }
}

///|
fn Timeline::add(t : Timeline, part : String, op : Op) -> Timeline {
  let steps = t.steps.copy()
  let id = t.next_id()
  steps.insert(t.cursor, {
    part,
    id,
    label: id,
    op,
    enabled: true,
    offset: None,
  })
  { ..t, steps, cursor: t.cursor + 1, }
}

///|
priv enum Change {
  Rename(String)
  Toggle
  Duplicate
  Reorder(Int32)
  Remove
  Roll(Int32)
  Redefine(Op)
}

///|
fn Timeline::change(
  t : Timeline,
  i : Int32,
  modification : Change,
) -> Timeline raise {
  if modification is Roll(n) {
    guard n >= 0 && n <= t.steps.length() else {
      fail("Unknown history position")
    }
    return { ..t, cursor: n, }
  }
  guard t.steps.get(i) is Some(f) else { fail("Select a feature") }
  let steps = t.steps.copy()
  let mut cursor = t.cursor
  match modification {
    Rename(name) => {
      guard !name.trim().is_empty() && name.length() <= 96 else {
        fail("Enter a feature name")
      }
      steps[i] = { ..f, label: name, }
    }
    Toggle => steps[i] = { ..f, enabled: !f.enabled, }
    Duplicate => {
      let id = t.next_id()
      steps.insert(i + 1, {
        ..f,
        part: if f.op.creates() {
          "part-" + id
        } else {
          f.part
        },
        id,
        label: f.label + " 2",
        enabled: false,
      })
      if cursor > i {
        cursor += 1
      }
    }
    Reorder(j) => {
      guard j >= 0 && j < steps.length() else {
        fail("Unknown feature position")
      }
      ignore(steps.remove(i))
      steps.insert(j, f)
    }
    Remove => {
      guard t.dependents(i).is_empty() else {
        fail("Rebind dependent features before deletion")
      }
      ignore(steps.remove(i))
      if cursor > i {
        cursor -= 1
      }
    }
    Redefine(op) => steps[i] = { ..f, op, }
    Roll(_) => ()
  }
  { ..t, steps, cursor, }
}

///|
#derive(ToJson, FromJson)
priv struct Journal {
  schema : String
  undo : Array[Timeline]
  design : Timeline
  redo : Array[Timeline]
}

///|
const BOOK : String = "vectie.moonmold.studio-project.v1"
