///|
#derive(FromJson, ToJson)
priv enum Definition {
  Shared(String)
  Local(Json)
  Linked(String, Json)
  Fastener(Double, Double)
}

///|
#derive(FromJson, ToJson)
priv struct Instance {
  slot : String
  group : Int32
  source : Definition
  pose : @solid.Frame
}

///|
fn Instance::name(p : Instance) -> String {
  if p.group == 0 {
    p.slot
  } else {
    "module-" + p.group.to_string() + "." + p.slot
  }
}

///|
fn Timeline::copies(t : Timeline) -> Array[Instance] {
  t.instances.unwrap_or([])
}

///|
fn scene_objects(doc : Json) -> Array[Json] raise {
  guard doc is { "objects": Array(rows), .. } else { fail("Missing objects") }
  rows
}

///|
fn local_item(items : Array[Json], name : String) -> Json raise {
  for row in items {
    if row is { "id": String(id), "presentation_only": false, .. } && id == name {
      return row
    }
  }
  fail("Missing definition " + name)
}

///|
fn Instance::item(p : Instance, base : Array[Json]) -> Json raise {
  let obj = match p.source {
    Shared(id) => local_item(base, id)
    Local(row) | Linked(_, row) => row
    Fastener(d, l) => {
      guard d > 0 && l > 0 else {
        fail("Choose a positive nominal diameter and length")
      }
      let tool : Json = [
        "Join",
        [
          ["Feature", "stem", ["Cylinder", Json(d), Json(d), Json(l), 32]],
          [
            "Feature",
            "head",
            [
              "Move",
              Json(v(0, 0, l - d * 0.05)),
              ["Cylinder", Json(d * 1.6), Json(d * 1.6), Json(d * 0.65), 32],
            ],
          ],
        ],
      ]
      scene_objects(stock(tool, "screw"))[0]
    }
  }
  guard obj is { "presentation_only": false, "shape": _, .. } else {
    fail("Select an engineering definition")
  }
  obj
}

///|
fn placed_item(row : Json, id : String, pose : @solid.Frame) -> Json raise {
  guard row is Object(o) && o.get("shape") is Some(shape) else {
    fail("Missing local shape")
  }
  let result = o.copy()
  result["id"] = Json(id)
  if pose != @solid.identity() {
    result["shape"] = ["Transform", Json(pose), shape]
  }
  Json::object(result)
}

///|
fn Timeline::place(t : Timeline, source : Json) -> Json raise {
  let copies = t.copies()
  if copies.is_empty() {
    return source
  }
  guard t.exchange.bind(o => o.tree) is None else {
    fail("Keep the imported assembly tree intact")
  }
  let items = scene_objects(source)
  let rows = items.copy()
  for p in copies {
    guard p.group >= 0 else { fail("Use nonnegative module numbers") }
    rows.push(placed_item(p.item(items), p.name(), p.pose))
  }
  guard source is Object(doc) else { fail("Missing scene") }
  let next = if items.is_empty() && stock(Json::null(), "shell") is Object(base) {
    base
  } else {
    doc.copy()
  }
  next["objects"] = Json::array(rows)
  Json::object(next)
}

///|
fn Design::definitions(d : Design) -> Array[Json] raise {
  let rows = scene_objects(d.rest.unwrap_or(d).source)
  rows[:rows.length() - d.timeline.copies().length()].to_owned()
}

///|
fn Design::definition_id(d : Design, id : String) -> String {
  for c in d.timeline.copies() {
    if c.name() == id {
      match c.source {
        Shared(key) => return key
        Fastener(dia, length) =>
          return "fastener-" + dia.to_string() + "x" + length.to_string()
        _ => return id
      }
    }
  }
  id
}

///|
fn Design::bom(d : Design) -> Json {
  let groups : Map[String, Array[String]] = Map([])
  let volumes = Map([])
  for p in d.parts {
    if !p.presentation {
      let id = d.definition_id(p.id)
      groups.get_or_init(id, () => []).push(p.id)
      volumes[id] = p.volume
    }
  }
  let rows : Array[Json] = []
  for id, names in groups {
    rows.push({
      "definition": id,
      "occurrences": Json(names),
      "quantity": names.length(),
      "volume_mm3": volumes[id],
    })
  }
  Json(rows)
}

///|
fn Design::product_tree(d : Design) -> Json raise {
  let definitions : Array[Json] = []
  let root : Array[Json] = []
  let children : Map[Int32, Array[Json]] = Map([])
  let base = d.definitions()
  let known = Map([])
  fn insert(
    id : String,
    row : Json,
    pose : @solid.Frame,
    group : Int32,
    slot : String,
  ) -> Unit raise {
    let key = d.definition_id(id)
    let part = placed_item(row, "body", @solid.identity())
    if known.get(key) is Some(prior) {
      guard prior == part else { fail("Divergent shared definition " + key) }
    } else {
      definitions.push({ "id": "def-" + key, "parts": [part], "slots": [] })
      known[key] = part
    }
    let world = d.rig
      .bind(r => r.poses.get(id))
      .unwrap_or(@solid.identity())
      .then(pose)
    let placement : Json = {
      "id": slot,
      "child": "def-" + key,
      "pose": Json(world),
    }
    if group == 0 {
      root.push(placement)
    } else {
      children.get_or_init(group, () => []).push(placement)
    }
  }
  for row in base {
    if row is { "id": String(id), "presentation_only": false, .. } {
      insert(id, row, @solid.identity(), 0, id)
    }
  }
  for p in d.timeline.copies() {
    insert(p.name(), p.item(base), p.pose, p.group, p.slot)
  }
  for group, slots in children {
    let key = "module-" + group.to_string()
    definitions.push({ "id": key, "parts": [], "slots": Json(slots) })
    root.push({ "id": key, "child": key, "pose": Json(@solid.identity()) })
  }
  definitions.push({ "id": "assembly", "slots": Json(root), "parts": [] })
  {
    "schema": "vectie.moonmold.product-tree.v1",
    "units": "mm",
    "root": "assembly",
    "definitions": Json(definitions),
  }
}

///|
fn Station::component(s : Station, studio : Studio) -> Design raise {
  let d = studio.design
  let t = d.timeline
  let copies = t.copies().copy()
  let k = s.choices[0]
  let src = if k == 0 || k == 1 || k == 4 {
    let base = d.definitions()
    guard base.get(s.index(0)) is Some(row) &&
      row is { "id": String(id), "presentation_only": false, .. } else {
      fail("Select a source definition by number")
    }
    if k == 1 {
      Definition::Local(row)
    } else {
      Shared(id)
    }
  } else {
    Fastener(s.number(5), s.number(6))
  }
  let position = @solid.translation(v(s.number(2), s.number(3), s.number(4)))
  if k < 3 {
    let group = @string.parse_int(s.values[1])
    let slot = "copy-" + (copies.length() + 1).to_string()
    copies.push({ slot, group, source: src, pose: position, })
  } else {
    let i = s.index(1)
    guard copies.get(i) is Some(old) else { fail("Choose a placed component") }
    copies[i] = match k {
      3 => { ..old, source: Local(old.item(d.definitions())), }
      4 => { ..old, source: src, }
      _ => { ..old, pose: position, }
    }
  }
  rebuild({ ..t, instances: Some(copies), }, Some(d))
}

///|
// An explicitly supplied project or STEP is read once. Reopen never follows a file path.
fn Studio::linked(
  s : Studio,
  other : Design,
  part : String,
  index : Int32,
) -> Unit raise {
  let t = s.design.timeline
  let copies = t.copies().copy()
  let item = local_item(scene_objects(other.source), part)
  if index == 0 {
    copies.push({
      slot: "copy-" + (copies.length() + 1).to_string(),
      group: 0,
      pose: @solid.identity(),
      source: Linked(part, item),
    })
  } else {
    guard copies.get(index - 1) is Some(old) &&
      old.source is Linked(key, _) &&
      key == part else {
      fail("Select an existing link to the same part")
    }
    copies[index - 1] = { ..old, source: Linked(part, item), }
  }
  s.accept(rebuild({ ..t, instances: Some(copies), }, Some(s.design)))
}
