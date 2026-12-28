///|
// Use the same typed configuration overrides, references and resolver for
// the workbench and batch builds. Journal only the user's choice.
#derive(FromJson, ToJson)
priv enum GuideCommand {
  Inspect
  Select(String)
  CopyTo(String)
  Set(Override)
  Bind(GuideLink)
  Release(String, String, Int32)
}

///|
priv struct GuideSource {
  scene : Scene
  links : Array[GuideLink]
  rows : Array[Configuration]?
}

///|
fn GuideSource::document(d : GuideSource, scene : Scene) -> Json {
  if d.links.is_empty() {
    Json(scene)
  } else {
    Json(GuidedAssembly::{
      schema: "vectie.moonmold.guided-assembly.v1",
      source: scene,
      links: d.links,
    })
  }
}

///|
fn GuideSource::read(raw : Json) -> GuideSource raise {
  let (source, rows) = if raw
    is {
      "schema": "vectie.moonmold.configurations.v1"
      | "vectie.moonmold.configurations.v2",
      ..
    } {
    let table : Table[Json] = @json.from_json(raw)
    let linked = table.source
      is { "schema": "vectie.moonmold.guided-assembly.v1", .. }
    guard Json(table) == raw &&
      !table.variants.is_empty() &&
      linked == (table.schema == "vectie.moonmold.configurations.v2") else {
      fail("Invalid configuration table")
    }
    let ids = Map([])
    for row in table.variants {
      guard valid_id(row.id) && !ids.contains(row.id) else {
        fail("Invalid or duplicate variant")
      }
      ids[row.id] = true
    }
    (table.source, Some(table.variants))
  } else {
    (raw, None)
  }
  let (scene, links) = if source
    is { "schema": "vectie.moonmold.guided-assembly.v1", .. } {
    let plan : GuidedAssembly = @json.from_json(source)
    guard Json(plan) == source && !plan.links.is_empty() else {
      fail("Invalid guided assembly")
    }
    (plan.source, plan.links)
  } else {
    let s : Scene = @json.from_json(source)
    guard Json(s) == source else { fail("Invalid scene") }
    (s, [])
  }
  guard scene.schema == "vectie.moonmold.native-scene.v3" else {
    fail("Expected a native v3 scene")
  }
  ignore(scene.checked_scene(source.stringify().length()))
  { scene, links, rows, }
}

///|
fn GuideSource::row(d : GuideSource, id : String) -> Configuration raise {
  if id == "" {
    return { id, changes: [], }
  }
  guard d.rows is Some(rows) && rows.search_by(r => r.id == id) is Some(k) else {
    fail("Unknown configuration " + id)
  }
  rows[k]
}

///|
fn GuideSource::update(
  d : GuideSource,
  selected : String,
  command : GuideCommand,
) -> (GuideSource, String) raise {
  let row = d.row(selected)
  match command {
    Inspect => (d, selected)
    Select(id) => (d, id)
    CopyTo(id) => {
      let rows = d.rows.unwrap_or([])
      guard valid_id(id) && !rows.any(r => r.id == id) else {
        fail("Invalid or duplicate variant")
      }
      ({ ..d, rows: Some(rows + [{ ..row, id, }]), }, id)
    }
    Set(change) => {
      let key = setting_key(change.setting)
      let changes = row.changes.filter(c => {
        c.object != change.object ||
        c.feature != change.feature ||
        setting_key(c.setting) != key
      })
      let revised = { ..row, changes: changes + [change], }
      if selected == "" {
        ({ ..d, scene: revised.instantiate(d.scene), }, selected)
      } else {
        let rows = d.rows
          .unwrap()
          .map(r => if r.id == selected { revised } else { r })
        ({ ..d, rows: Some(rows), }, selected)
      }
    }
    Bind(link) => {
      let links = d.links.filter(r => {
        r.target != link.target ||
        r.feature != link.feature ||
        r.guide != link.guide
      })
      ({ ..d, links: links + [link], }, selected)
    }
    Release(target, feature, guide) => {
      let links = d.links.filter(r => {
        r.target != target || r.feature != feature || r.guide != guide
      })
      guard links.length() + 1 == d.links.length() else {
        fail("Missing guide binding")
      }
      ({ ..d, links, }, selected)
    }
  }
}

///|
/// Evaluate one authoring operation. Keep the complete source separate
/// from the active editable row and the resolved native scene.
///
/// ```mbt check
/// test {
///   let edit : (Json, String, Json) -> Json raise = @scene.edit_guides
///   ignore(edit)
/// }
/// ```
pub fn edit_guides(
  raw : Json,
  selected : String,
  operation : Json,
) -> Json raise {
  let cmd : GuideCommand = @json.from_json(operation)
  guard Json(cmd) == operation else { fail("Unknown guide fields") }
  let (d, id) = GuideSource::read(raw).update(selected, cmd)
  let row = d.row(id)
  let scene = row.instantiate(d.scene)
  let active = d.document(scene)
  let resolved = decode_scene(active.stringify())
  let base = if id == "" { active } else { d.document(d.scene) }
  // A table opens on its original size. A shared change made in a
  // variant must leave that entry point resolvable too.
  if id != "" && cmd is (Bind(_) | Release(_, _, _)) {
    ignore(decode_scene(base.stringify()))
  }
  let document = d.table_document(base)
  {
    "document": document,
    "active": active,
    "scene": Json(resolved),
    "selected": id,
    "rows": Json(d.rows.unwrap_or([]).map(r => r.id)),
    "links": Json(d.links),
  }
}

///|
fn GuideSource::table_document(d : GuideSource, base : Json) -> Json {
  match d.rows {
    None => base
    Some(rows) => {
      let schema = if d.links.is_empty() {
        "vectie.moonmold.configurations.v1"
      } else {
        "vectie.moonmold.configurations.v2"
      }
      Json(Table::{ schema, source: base, variants: rows, })
    }
  }
}
