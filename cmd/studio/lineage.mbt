///|
// Gather inputs at the consumer cursor. The final shape can hide its own support.
fn Timeline::supports(t : Timeline, i : Int32) -> Array[@brep.Reference] {
  let f = t.steps[i]
  let keys = f.op.keys().copy()
  if f.op is Repeat(r) &&
    !r.follows_path() &&
    t.sketches().get(r.frame) is Some(p) {
    match p.plane {
      Attached(k) => keys.push(k)
      Work(w) => keys.append(w.keys)
      _ => ()
    }
  }
  if f.op is Build(r) && t.sketches().get(r.sketch) is Some(p) {
    match p.plane {
      Attached(k) => keys.push(k)
      Work(w) => keys.append(w.keys)
      _ => ()
    }
    for link in p.links {
      keys.push(link.source)
    }
  }
  keys
}

///|
fn Timeline::prefix(t : Timeline, i : Int32) -> Design raise {
  guard i >= 0 && i < t.steps.length() else { fail("Unknown feature") }
  let resolved = Timeline::{ ..t, cursor: i, }.measured(None)
  let input = resolved.definition_space()
  evaluate(input, input.source(), None)
}

///|
fn Design::describe_reference(d : Design, k : @brep.Reference) -> Json raise {
  let b = d.body(k.occurrence)
  let candidates = b.catalog(k.occurrence)
  let rows = match k.kind {
    Face => candidates.faces
    Edge => candidates.edges
    Vertex => candidates.vertices
  }
  let options : Array[Json] = []
  let (state, chosen) : (String, Int32?) = try {
    let (j, changed) = b.binding(k.occurrence, k)
    (if changed { "descendant" } else { "retained" }, Some(j + 1))
  } catch {
    _ => ("needs-pick", None)
  }
  if state != "retained" || k.witness is None {
    for j, r in rows {
      if r.same_supports(k) || r == k.plain() {
        let item : Json = try {
          let candidate = b.bind(k.occurrence, k.kind, j)
          {
            "entity": j + 1,
            "key": Json(candidate),
            "point": Json(b.datum(k.occurrence, candidate).frame.origin),
          }
        } catch {
          _ => { "entity": j + 1, "ambiguous": true }
        }
        options.push(item)
      }
    }
  }
  {
    "key": Json(k),
    "status": state,
    "resolved": Json(chosen),
    "related": Json(options),
  }
}

///|
fn Timeline::trace_references(t : Timeline) -> Json {
  let items : Array[Json] = []
  for i, f in t.steps {
    let keys = t.supports(i)
    if f.op is Repeat(r) {
      items.push({
        "feature": i + 1,
        "id": f.id,
        "part": f.part,
        "source": r.source,
        "producers": Json(r.features),
        "members": Json(Array::makei(r.count(), k => r.copy_key(f.id, k))),
        "references": Json(keys),
      })
      continue
    }
    if keys.is_empty() {
      continue
    }
    let item : Json = try {
      let d = t.prefix(i)
      let inputs = keys.map(k => d.describe_reference(k))
      {
        "feature": i + 1,
        "id": f.id,
        "part": f.part,
        "references": Json(inputs),
      }
    } catch {
      err =>
        {
          "feature": i + 1,
          "id": f.id,
          "part": f.part,
          "error": err.to_string(),
        }
    }
    items.push(item)
  }
  { "schema": "vectie.moonmold.lineage.v1", "features": Json(items) }
}

///|
// Explicit request to replace one exact semantic key within one consumer.
// Decode immediately into the closed operation/profile type.
fn Timeline::repair_pick(
  t : Timeline,
  i : Int32,
  slot : Int32,
  entity : Int32,
) -> Timeline raise {
  let before = t.prefix(i)
  guard t.supports(i).get(slot) is Some(key) else { fail("Unknown support") }
  let id = key.occurrence
  let next = before.body(id).bind(id, key.kind, entity)
  let needle = Json(key)
  fn substitute(raw : Json) -> Json {
    if raw == needle {
      return Json(next)
    }
    match raw {
      Array(xs) => Json::array(xs.map(substitute))
      Object(fields) => {
        let result = fields.copy()
        for k, v in fields {
          result[k] = substitute(v)
        }
        Json::object(result)
      }
      _ => raw
    }
  }
  let f = t.steps[i]
  if f.op is Repeat(r) &&
    !r.follows_path() &&
    t.sketches().get(r.frame) is Some(p) {
    return t.sketch(r.frame, @json.from_json(substitute(Json(p))))
  }
  if f.op is Build(r) && slot >= f.op.keys().length() {
    let p = t.sketches()[r.sketch]
    return t.sketch(r.sketch, @json.from_json(substitute(Json(p))))
  }
  t.change(i, Redefine(@json.from_json(substitute(Json(f.op)))))
}

///|
fn Design::evolution(d : Design, old : Design) -> Json {
  let prior = Map([])
  for p in old.parts {
    if !p.presentation {
      prior[p.id] = p.body
    }
  }
  let changes : Array[Json] = []
  for p in d.parts {
    if p.presentation {
      continue
    }
    if prior.get(p.id) is Some(body) {
      prior.remove(p.id)
      let events = body.history(p.body, p.id).filter(e => e.change != Preserved)
      if !events.is_empty() {
        changes.push({ "part": p.id, "changes": Json(events) })
      }
    } else {
      changes.push({ "part": p.id, "added": true })
    }
  }
  for id, _ in prior {
    changes.push({ "part": id, "removed": true })
  }
  Json(changes)
}
