///|
fn Form::recovered_sheet(f : Form, restore : String?) -> Form raise {
  match f {
    Feature(id, inner) => Feature(id, inner.recovered_sheet(restore))
    Move(delta, inner) => Move(delta, inner.recovered_sheet(restore))
    Transform(frame, inner) => Transform(frame, inner.recovered_sheet(restore))
    Freeform(SheetSkin(sheet, d, tol)) =>
      if restore is Some(name) {
        Freeform(SheetSkin(Restore(sheet, name), d, tol))
      } else {
        f
      }
    Freeform(Sewn(_)) if restore is None => f
    Imported(faces) if restore is None &&
      faces.all(face => face.surface is Spline(_)) => f
    _ => fail("Choose one sheet with its original thickness recipe")
  }
}

///|
/// Check the original single-sheet scene against a STEP rewrite. A
/// requested restoration produces a new scene only after complete,
/// unique correspondence. Inspection alone returns the face mapping.
///
/// ```mbt check
/// test {
///   let inspect : (String, String, String?) -> Json raise = @scene.recover_sheet
///   ignore(inspect)
/// }
/// ```
pub fn recover_sheet(
  source : String,
  step : String,
  restore : String?,
) -> Json raise {
  let scene = decode_scene(source)
  guard scene.objects is [original] && !original.presentation_only else {
    fail("Select one sheet and one STEP body")
  }
  let shape = original.shape.recovered_sheet(restore)
  let report = match_sheet(Json(original.shape), step)
  if restore is Some(_) {
    boundary(Json(shape)).validate()
    return Json(Scene::{ ..scene, objects: [{ ..original, shape, }], })
  }
  report
}

///|
/// Match a compiled sheet in part coordinates to a single STEP copy.
/// One-to-one correspondence preserves v1. A v2 row describes one
/// overlap, so either face index can occur in more than one row.
///
/// ```mbt check
/// test {
///   let match_copy : (Json, String) -> Json raise = @scene.match_sheet
///   ignore(match_copy)
/// }
/// ```
pub fn match_sheet(shape : Json, step : String) -> Json raise {
  let original : Form = @json.from_json(shape)
  ignore(original.recovered_sheet(None))
  let seeds = []
  let objects = read_exchange(step).components(seeds~)
  let imported = decode_scene(Json(step_scene(objects)).stringify())
  guard imported.objects is [received] && seeds is [previous] else {
    fail("Select one sheet and one STEP body")
  }
  let a = boundary(shape)
  let program = Program::new()
  let root = program.lower(received.shape, "support", 0)
  let b = program.evaluate([root], Some(previous)).boundary(0)
  let pairs = a.sheet_correspondence(b)
  let faces = pairs.map(pair => {
    let row : Json = {
      "source_face": pair.0,
      "step_face": pair.1,
      "sources": a.faces[pair.0].sources,
    }
    row
  })
  if pairs.length() == a.faces.length() && pairs.length() == b.faces.length() {
    { "schema": "moonmold.sheet-recovery.v1", "faces": faces }
  } else {
    {
      "schema": "moonmold.sheet-recovery.v2",
      "source_count": a.faces.length(),
      "step_count": b.faces.length(),
      "faces": faces,
    }
  }
}
