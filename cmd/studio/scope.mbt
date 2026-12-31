///|
fn Timeline::save_inputs(t : Timeline) -> Timeline raise {
  let sizes = t.family.unwrap_or([]).copy()
  guard t.active_size is Some(name) &&
    sizes.search_by(v => v.name == name) is Some(i) else {
    fail("Activate a size first")
  }
  let v = sizes[i]
  sizes[i] = v.updated(t.table())
  { ..t, family: Some(sizes), }
}

///|
fn Variant::updated(v : Variant, table : Parameters) -> Variant raise {
  let rows = table.rows
  let inputs = v.inputs.map(p => {
    guard rows.search_by(q => p.name == q.name && q.source is Fixed(_))
      is Some(j) else {
      fail("Missing input " + p.name)
    }
    rows[j]
  })
  { ..v, inputs, }
}

///|
fn Timeline::scope_report(t : Timeline) -> Json {
  let rows = t.table().rows
  for size in t.family.unwrap_or([]) {
    if Some(size.name) == t.active_size {
      let changed = size.inputs.filter(p => !rows.contains(p))
      return {
        "active": size.name,
        "saved_inputs": Json(size.inputs),
        "overrides": Json(changed.map(p => p.name)),
      }
    }
  }
  { "active": Json::null(), "scope": "current" }
}
