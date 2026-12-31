///|
// Resolve the whole new subgraph at once, including edges declared before
// their producers. Geometry-valued inputs are refreshed by measured().
fn Timeline::connect(
  t : Timeline,
  params : Array[Parameter],
  links : Array[Binding],
) -> Timeline raise {
  let mut table = t.table()
  let added = Map([])
  for p in params {
    guard !added.contains(p.name) else { fail("Duplicate input " + p.name) }
    added[p.name] = true
    table = table.assign(p)
  }
  let used = []
  for b in links {
    guard !used.contains(b.target) else {
      fail("Multiple producers for " + Json(b.target).stringify())
    }
    used.push(b.target)
    table = table.bind(b.target, Some(b.name))
  }
  let next = Timeline::{ ..t, parameters: Some(table), }
  if next.active_size is Some(name) {
    let rows = next.family.unwrap_or([])
    guard rows.search_by(r => r.name == name) is Some(i) else {
      fail("Missing active size")
    }
    rows[i].configure(next, inputs=table)
  } else {
    next
  }
}

///|
fn Timeline::dependency_report(t : Timeline) -> Json raise {
  let table = t.table()
  let numbers = table.values()
  let rows : Array[Json] = table.rows.map(p => {
    let affected = table.downstream(p.name)
    let targets = table.bindings.filter(b => affected.contains(b.name))
    let definitions : Array[String] = []
    for b in targets {
      if b.target is (FeatureField(part, _, _, _) | StockOffset(part, _, _)) &&
        !definitions.contains(part) {
        definitions.push(part)
      }
    }
    let copies = t
      .copies()
      .filter(c => c.source is Shared(k) && definitions.contains(k))
    {
      "parameter": p.name,
      "source": Json(p.source),
      "value": numbers[p.name],
      "downstream": Json(affected),
      "bindings": Json(targets),
      "definitions": Json(definitions),
      "shared": Json(copies.map(c => c.name())),
    }
  })
  {
    "configuration": t.scope_report(),
    "parameters": Json(rows),
    "references": t.trace_references(),
  }
}
