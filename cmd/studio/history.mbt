///|
// Immutable journal entries contain operations and stable feature keys.
// A cursor is independent of undo and suppression. Moving the cursor
// never removes the operations to its right.
#derive(ToJson, FromJson)
priv struct Timeline {
  base : Json
  profiles : Array[Profile]?
  steps : Array[Step]
  cursor : Int32
}

///|
#derive(ToJson, FromJson)
priv struct Step {
  part : String
  id : String
  label : String
  enabled : Bool
  op : Op
}

///|
#derive(ToJson, FromJson)
priv enum Op {
  Direct(@brep.Reference, @brep.Edit)
  Finish(@brep.Reference, @brep.Finish)
}

///|
fn Op::keys(op : Op) -> Array[@brep.Reference] {
  match op {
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
fn Step::lower(f : Step, body : Json) -> Json {
  match f.op {
    Direct(k, edit) => ["Direct", f.id, Json(k), Json(edit), body]
    Finish(k, edit) => ["Finish", f.id, Json(k), Json(edit), body]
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
      reverse.push(Step::{ part, id, label: id, enabled: true, op, })
      current = child
    }
    steps.append(reverse.rev())
    let obj = row.copy()
    obj["shape"] = current
    Json::object(obj)
  })
  base["objects"] = Json::array(rows)
  { base: Json::object(base), profiles: None, steps, cursor: steps.length(), }
}

///|
fn Step::uses(f : Step, other : Step) -> Bool {
  f.part == other.part &&
  f.op
  .keys()
  .any(key => {
    key.owners.any(group => {
      group.any(name => name.has_prefix(other.id + "/") || name == other.id)
    })
  })
}

///|
fn Timeline::dependents(t : Timeline, index : Int32) -> Array[Int32] {
  let seen = [index]
  let result = []
  for i in (index + 1)..<t.steps.length() {
    if seen.any(k => t.steps[i].uses(t.steps[k])) {
      result.push(i)
      seen.push(i)
    }
  }
  result
}

///|
fn Timeline::source(t : Timeline) -> Json raise {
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
    guard indices.contains(f.part) &&
      !names.contains((f.part, f.id)) &&
      !f.id.is_empty() else {
      fail("Missing part or duplicate feature " + f.id)
    }
    names[(f.part, f.id)] = j
  }
  for j, f in t.steps {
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
    let i = indices[f.part]
    guard rows[i] is Object(row) && row.get("shape") is Some(body) else {
      fail("Missing body for " + f.label)
    }
    let obj = row.copy()
    obj["shape"] = f.lower(body)
    rows[i] = Json::object(obj)
  }
  let next = base.copy()
  next["objects"] = Json::array(rows)
  Json::object(next)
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
  steps.insert(t.cursor, { part, id, label: id, op, enabled: true, })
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
      steps.insert(i + 1, { ..f, id, label: f.label + " 2", enabled: false, })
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
