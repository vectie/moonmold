///|
// All rows must cover the same structural columns. Switching from A to B
// therefore has the same result as opening B from the original template.
#derive(FromJson, ToJson)
priv enum Setting {
  Feature(String, String, Bool)
  EnableAt(String, String, String, Double)
  Component(String, Definition)
  Material(String, String)
  Placement(String, @solid.Frame)
  JointGap(String, String, Double)
}

///|
fn Setting::column(s : Setting) -> (String, String, String) {
  match s {
    Feature(p, k, _) | EnableAt(p, k, _, _) => ("feature", p, k)
    Component(id, _) => ("component", id, "")
    Placement(id, _) => ("pose", id, "")
    Material(p, _) => ("material", p, "")
    JointGap(a, b, _) => ("gap", a, b)
  }
}

///|
fn Variant::configure(
  v : Variant,
  t : Timeline,
  inputs? : Parameters,
) -> Timeline raise {
  let table = if inputs is Some(p) { p } else { v.apply(t.table()) }
  let steps = t.steps.copy()
  let copies = t.copies().copy()
  let mates = t.joints().copy()
  let materials = t.materials.unwrap_or(Map([])).copy()
  for option in v.settings.unwrap_or([]) {
    match option {
      Feature(part, key, _) | EnableAt(part, key, _, _) => {
        let on = match option {
          Feature(_, _, active) => active
          EnableAt(_, _, name, minimum) => {
            guard table.rows.any(p => p.name == name && p.source is Fixed(_)) else {
              fail("Choose an independent configuration input")
            }
            table.values()[name] >= minimum
          }
          _ => fail("Expected a feature setting")
        }
        guard steps.search_by(f => f.id == key && f.part == part) is Some(i) else {
          fail("Unknown feature " + part + " / " + key)
        }
        steps[i] = { ..steps[i], enabled: on, }
      }
      Component(id, source) => {
        guard copies.search_by(c => c.name() == id) is Some(i) &&
          !(source is Sized(_, _)) else {
          fail("Choose an existing occurrence and non-recursive definition")
        }
        copies[i] = { ..copies[i], source, }
      }
      Placement(id, pose) => {
        guard copies.search_by(c => c.name() == id) is Some(i) else {
          fail("Missing occurrence " + id)
        }
        guard !table.bindings.any(b => {
          b.target is InstanceOffset(key, _) && key == id
        }) else {
          fail("Placement is driven by a dimension")
        }
        copies[i] = { ..copies[i], pose, }
      }
      JointGap(a, b, gap) => {
        let indices = []
        for j, m in mates {
          if m.base.occurrence == a && m.follower.occurrence == b {
            indices.push(j)
          }
        }
        guard indices is [j] &&
          !table.bindings.any(v => v.target == MateGap(a, b)) else {
          fail("Choose one independent joint gap")
        }
        mates[j] = { ..mates[j], gap, }
      }
      Material(id, value) => materials[id] = value
    }
  }
  {
    ..t,
    active_size: Some(v.name),
    steps,
    parameters: Some(table),
    instances: t.instances.map(_ => copies),
    mates: t.mates.map(_ => mates),
    materials: if materials.is_empty() {
      None
    } else {
      Some(materials)
    },
  }
}

///|
fn Timeline::assign_materials(t : Timeline, rows : Array[Json]) -> Unit raise {
  guard t.materials is Some(values) else { return }
  for id, value in values {
    if t.steps[t.cursor:].to_owned().any(f => f.part == id && f.op.creates()) {
      continue
    }
    guard rows.search_by(r => r is { "id": String(k), .. } && k == id)
      is Some(i) &&
      rows[i] is Object(fields) else {
      fail("Missing material definition " + id)
    }
    let row = fields.copy()
    row["material"] = Json(value)
    rows[i] = Json::object(row)
  }
}

///|
fn Timeline::select_size(t : Timeline, name : String) -> Timeline raise {
  let sizes = t.family.unwrap_or([])
  guard sizes.search_by(s => s.name == name) is Some(i) else {
    fail("Unknown configuration " + name)
  }
  sizes[i].configure(t)
}

///|
fn Design::configuration_impact(d : Design, before : Design) -> Json {
  let result : Array[Json] = []
  for size in d.timeline.family.unwrap_or([]) {
    let row : Json = try {
      let now = rebuild(size.configure(d.timeline), Some(d))
      let prior : Design? = Some(
        rebuild(before.timeline.select_size(size.name), Some(before)),
      ) catch {
        _ => None
      }
      {
        "name": size.name,
        "intent": now.intent_report(),
        "before_available": Json(prior is Some(_)),
        "changed": Json(prior.map(p => p.source != now.source).unwrap_or(true)),
        "bom": now.bom(),
        "drawing_links": now.drawing_links(),
      }
    } catch {
      err => { "name": size.name, "error": err.to_string() }
    }
    result.push(row)
  }
  Json(result)
}
