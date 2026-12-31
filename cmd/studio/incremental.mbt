///|
// Include indirect uses in display order. A draft may still contain a cycle.
fn Parameters::downstream(t : Parameters, name : String) -> Array[String] {
  let next : Map[String, Array[String]] = Map([])
  for p in t.rows {
    for dependency in p.source.reads() {
      next.get_or_init(dependency, () => []).push(p.name)
    }
  }
  let seen = Map([(name, true)])
  let ordered = [name]
  let mut i = 0
  while i < ordered.length() {
    for child in next.get(ordered[i]).unwrap_or([]) {
      if !seen.contains(child) {
        seen[child] = true
        ordered.push(child)
      }
    }
    i += 1
  }
  ordered
}

///|
fn Design::changes(
  d : Design,
  before : Design,
  family~ : Bool = true,
) -> Json raise {
  let old = before.timeline.table().values()
  let table = d.timeline.table()
  let now = table.values()
  let dimensions = d.timeline.sites()
  let edits : Array[Json] = []
  for p in table.rows {
    if old.get(p.name) != now.get(p.name) {
      let uses = []
      for b in table.bindings {
        if b.name == p.name &&
          dimensions.search_by(v => v.target == b.target) is Some(i) {
          uses.push(dimensions[i].label)
        }
      }
      edits.push({
        "name": p.name,
        "unit": Json(p.unit),
        "before": if old.get(p.name) is Some(n) {
          Json(n)
        } else {
          Json::null()
        },
        "after": now[p.name],
        "inputs": Json(p.source.reads()),
        "dimensions": Json(uses),
      })
    }
  }
  let steps : Array[Json] = []
  for step in d.timeline.steps {
    if d.lowered.get((step.part, step.id)) is Some(entry) {
      steps.push({ "part": step.part, "id": step.id, "reused": entry.reused })
    }
  }
  let parts : Array[Json] = []
  for i, p in d.parts {
    let retained = d.revision.unwrap().part(i).2
    parts.push({ "id": p.id, "retained": retained, "volume_mm3": p.volume })
  }
  {
    "parameters": Json(edits),
    "features": Json(steps),
    "parts": Json(parts),
    "topology": d.evolution(before),
    "downstream": d.downstream(before),
    "sizes": if family {
      d.configuration_impact(before)
    } else {
      Json::null()
    },
    "intent": d.intent_report(),
  }
}
