///|
fn sheet_degree(body : @brep.Body) -> Int32 {
  let mut degree = 0
  for face in body.faces {
    if face.surface is Spline(s) {
      degree = degree.max(s.u.degree).max(s.v.degree)
    }
  }
  for edge in body.edges {
    if edge.curve is Rational(c, _, _) {
      degree = degree.max(c.basis.degree)
    }
  }
  degree
}

///|
/// Export an explicit compatibility copy alongside the editable recipe.
/// Normal scene delivery always retains the original spline degrees.
pub fn export_sheet_step(input : String, output : String) -> Unit raise {
  let text = @fs.read_file_to_string(input)
  let scene = decode_scene(text)
  guard scene.objects is [part] && !part.presentation_only else {
    fail("Choose one sheet body")
  }
  ignore(part.shape.recovered_sheet(None))
  let source = boundary(Json(part.shape))
  let files = sheet_step_files(part, text, source)
  prepare_directory(output)
  for (name, content) in files {
    @fs.write_string_to_file(output + "/" + name, content)
  }
}

///|
/// Whether the applied sheet needs a lower-degree exchange copy.
pub fn Revision::needs_sheet_copy(r : Revision) -> Bool {
  r.sheet is Some(_)
}

///|
/// Bundle the applied source, checked STEP copy and reduction report.
pub fn Revision::sheet_bundle(r : Revision) -> Array[(String, String)] raise {
  guard r.sheet is Some((part, text)) else {
    fail("No high-degree sheet selected")
  }
  sheet_step_files(part, text, r.bodies[0])
}

///|
fn sheet_step_files(
  part : Component,
  text : String,
  source : @brep.Body,
) -> Array[(String, String)] raise {
  let (copy, bound) = source.sheet_step_copy()
  let step = encode_step([part], [copy], sheet_source=source)
  let report : Json = {
    "schema": "moonmold.sheet-step.v1",
    "source": "source.scene.json",
    "derived": "exchange.step",
    "source_degree": Json(sheet_degree(source)),
    "exchange_degree": Json(sheet_degree(copy)),
    "bound_mm": Json(bound),
    "faces": Json(copy.faces.length()),
    "edges": Json(copy.edges.length()),
  }
  [
    ("source.scene.json", text),
    ("exchange.step", step),
    ("report.json", report.stringify(indent=2)),
  ]
}
