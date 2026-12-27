///|
fn Scene::occurrences(scene : Scene) -> Map[String, @brep.Body] raise {
  let program = Program::new()
  let parts = scene.objects.filter(o => !o.presentation_only)
  let roots = parts.map(o => program.lower(o.shape, o.id, 0))
  let result = Map([])
  for i, body in program.boundaries(roots) {
    body.validate()
    result[parts[i].id] = body
  }
  result
}

///|
fn transitions(before : Scene, after : Scene) -> Json raise {
  let prior = before.occurrences()
  let current = after.occurrences()
  let objects : Array[Json] = []
  for id, body in prior {
    if current.get(id) is Some(next) {
      objects.push({
        "id": id,
        "change": "compared",
        "entities": Json(body.history(next, id)),
      })
    } else {
      objects.push({
        "id": id,
        "change": "deleted",
        "references": Json(body.catalog(id)),
      })
    }
  }
  for id, body in current {
    if !prior.contains(id) {
      objects.push({
        "id": id,
        "change": "generated",
        "references": Json(body.catalog(id)),
      })
    }
  }
  {
    "schema": "vectie.moonmold.topology-history.v1",
    "objects": Json::array(objects),
  }
}

///|
/// Compare two independent engineering scenes. Local indices refer to the
/// corresponding occurrence in the exchange files for each revision.
pub fn export_history(
  before : String,
  after : String,
  output : String,
) -> Unit raise {
  let old = decode_scene(@fs.read_file_to_string(before))
  let next = decode_scene(@fs.read_file_to_string(after))
  let history = transitions(old, next)
  @fs.write_string_to_file(output, history.stringify(indent=2))
}
