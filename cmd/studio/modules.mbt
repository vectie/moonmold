///|
#derive(FromJson, ToJson)
priv struct Module {
  id : Int32
  parent : Int32
  pose : @solid.Frame
}

///|
fn Timeline::branch(t : Timeline, id : Int32) -> Module {
  let modules = t.modules.unwrap_or([])
  if modules.search_by(m => m.id == id) is Some(i) {
    modules[i]
  } else {
    { id, parent: 0, pose: @solid.identity(), }
  }
}

///|
fn Timeline::path(t : Timeline, group : Int32) -> Array[Int32] raise {
  let mut next = group
  let ids = []
  while next != 0 {
    guard next > 0 && !ids.contains(next) else {
      fail("Module cycle or invalid number")
    }
    ids.push(next)
    next = t.branch(next).parent
  }
  ids.rev()
}

///|
fn Timeline::placement(t : Timeline, group : Int32) -> @solid.Frame raise {
  let mut f = @solid.identity()
  for id in t.path(group) {
    f = f.then(t.branch(id).pose)
  }
  f
}

///|
fn Station::nest(a : Station, d : Design) -> Design raise {
  let t = d.timeline
  let id = a.index(0) + 1
  let parent = @string.parse_int(a.values[1])
  let pose = @solid.translation(v(a.number(2), a.number(3), a.number(4))).then(
    @solid.rz(a.number(5)),
  )
  let modules = t.modules.unwrap_or([]).filter(m => m.id != id) +
    [{ id, parent, pose, }]
  rebuild({ ..t, modules: Some(modules), }, Some(d))
}

///|
fn Timeline::configured(t : Timeline, id : String, size : String) -> Json raise {
  let sizes = t.family.unwrap_or([])
  guard sizes.search_by(s => s.name == size) is Some(i) else {
    fail("Missing size " + size)
  }
  let parameters = sizes[i].apply(t.table())
  let copies = t
    .copies()
    .map(p => {
      if p.source is Sized(key, _) {
        { ..p, source: Shared(key), }
      } else {
        p
      }
    })
  let variant = Timeline::{
    ..t,
    instances: Some(copies),
    parameters: Some(parameters),
  }.measured(None)
  local_item(scene_objects(variant.source()), id)
}

///|
// Retain a stable occurrence identifier across reparenting. Selection of
// a shared instance resolves against unique source owners in definition space.
fn Design::author_key(d : Design, p : Pick) -> @brep.Reference raise {
  let original = d.reference(p)
  for copy in d.timeline.copies() {
    if copy.name() == original.occurrence {
      guard copy.source is Shared(id) else {
        fail("Edit the source or choose a shared occurrence")
      }
      let part = d.body(id)
      guard Json(original.plain()) is Object(fields) else {
        fail("Missing selection")
      }
      fields["occurrence"] = Json(id)
      let index = part.locate(id, @json.from_json(Json::object(fields)))
      return part.bind(id, p.kind, index)
    }
  }
  original
}

///|
fn Design::product_path(d : Design, key : String) -> String raise {
  for p in d.timeline.copies() {
    if p.name() == key {
      let parts = d.timeline.path(p.group).map(id => "module-" + id.to_string())
      return (parts + [p.slot, "body"]).join(".")
    }
  }
  key + ".body"
}
