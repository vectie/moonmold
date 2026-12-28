///|
fn DrawingPlan::tables(
  plan : DrawingPlan,
  part : Component,
  readings : Array[Reading],
  sheets : Array[Sheet],
) -> Unit {
  for page in 0..<((readings.length() + 13) / 14) {
    let s = plan.sheet(
      "Dimensions   /   " + short_label(part.id, 54),
      short_label(part.material, 40),
    )
    for (x, t) in [(20.0, "NAME"), (288, "REFERENCE"), (346, "VALUE   /   MM")] {
      s.label(x, 45, t, 3.8, Measure)
    }
    s.line(20, 49, 400, 49, Border)
    for i in (page * 14)..<((page + 1) * 14).min(readings.length()) {
      let r = readings[i]
      let y = 58.0 + 13 * (i % 14).to_double()
      let kind = match r.source {
        Length(_, _) => "LENGTH"
        Diameter(_, _) => "DIAMETER"
        Distance(_, _, _, _) => "DISTANCE"
      }
      s.label(20, y, r.name, 3.3, Object)
      s.label(288, y, kind, 3.3, Measure)
      s.label(346, y, dimension_text(r.mm), 3.3, Object)
      s.line(20, y + 4, 400, y + 4, Guide)
    }
    s.label(
      20,
      243,
      "Measured from named references in this revision",
      3.2,
      Border,
    )
    sheets.push(s)
  }
}

///|
fn DrawingPlan::compile(plan : DrawingPlan) -> (Array[Sheet], Json) raise {
  guard plan.schema == "vectie.moonmold.drawing-plan.v1" &&
    valid_id(plan.number) &&
    plan.number.length() <= 52 &&
    valid_id(plan.revision) &&
    plan.revision.length() <= 25 &&
    plan.section_fraction > 0 &&
    plan.section_fraction < 1 else {
    fail("Invalid drawing plan")
  }
  let scene = decode_scene(Json(plan.scene).stringify())
  let (parts, bodies) = exchange_geometry(scene)
  let used = Map([])
  for pick in plan.details {
    guard !used.contains(pick.object) && parts.any(p => p.id == pick.object) else {
      fail("Unresolved detail occurrence")
    }
    used[pick.object] = true
  }
  let displays = bodies.map(b => b.display(density=64))
  let groups = bill(parts, bodies)
  let sheets = []
  for i in 0..<((groups.length() + 13) / 14) {
    sheets.push(plan.overview(displays, groups, i))
  }
  let items : Array[Json] = []
  for i, p in parts {
    let b = bodies[i]
    let dims = if p.shape is Dimensioned(d, _) {
      measure_dimensions(b, d)
    } else {
      []
    }
    sheets.push(plan.views(p, b, displays[i]))
    let (lo, hi) = b.bounds()
    items.push({
      "object": p.id,
      "page": sheets.length(),
      "dimensions": Json(dims),
      "limits_mm": [lo, hi],
      "section_y_mm": lo.y + (hi.y - lo.y) * plan.section_fraction,
    })
    plan.tables(p, dims, sheets)
  }
  let pages = sheets.mapi((i, s) => {
    let id = "sheet-" + (i + 1).to_string()
    s.label(
      345,
      277,
      (i + 1).to_string() + " / " + sheets.length().to_string(),
      5.1,
      Object,
    )
    ({ "page": i + 1, "svg": id + ".svg", "dxf": id + ".dxf" } : Json)
  })
  let report : Json = {
    "schema": "vectie.moonmold.drawings.v1",
    "source": "drawing-plan.json",
    "pdf": "review.pdf",
    "revision": plan.revision,
    "pages": pages,
    "parts": items,
    "bom": groups.map(g => {
      (
        {
          "material": g.material,
          "objects": g.ids,
          "quantity": g.ids.length(),
          "unit_mm3": g.volume,
        } : Json)
    }),
    "projection": "derived-mesh",
    "dimension_source": "analytic-body",
    "construction_release": false,
  }
  (sheets, report)
}

///|
/// Build an A3 review set from a typed scene and named references.
/// Resolve all views before opening the output directory.
///
/// ```mbt check
/// test {
///   let run : (String, String) -> Unit raise = @scene.export_drawings
///   ignore(run)
/// }
/// ```
pub fn export_drawings(input : String, output : String) -> Unit raise {
  let text = @fs.read_file_to_string(input)
  let raw = @json.parse(text, reject_duplicate_keys=true)
  let prepared = if raw
    is { "schema": "vectie.moonmold.drawing-plan.v2", "scene": scene, .. } &&
    raw is Object(fields) {
    let values = fields.copy()
    values["scene"] = Json(resolve_guides(scene, scene.stringify().length()))
    values["schema"] = "vectie.moonmold.drawing-plan.v1"
    Json::object(values)
  } else {
    raw
  }
  let plan : DrawingPlan = @json.from_json(prepared)
  guard prepared == Json(plan) else { fail("Unexpected drawing fields") }
  let (sheets, report) = plan.compile()
  let pdf = drawing_pdf(sheets)
  prepare_directory(output)
  for i, s in sheets {
    let base = output + "/sheet-" + (i + 1).to_string()
    @fs.write_string_to_file(base + ".svg", s.svg())
    @fs.write_string_to_file(base + ".dxf", s.dxf())
  }
  @fs.write_string_to_file(output + "/drawing-plan.json", text)
  @fs.write_string_to_file(output + "/review.pdf", pdf)
  @fs.write_string_to_file(
    output + "/drawings.json",
    report.stringify(indent=2),
  )
}
