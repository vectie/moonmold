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
fn DrawingReview::deliver(proof : DrawingReview) -> (Array[Sheet], Json) raise {
  guard proof.report is Some(report) else {
    fail("Unresolved drawing detail for " + proof.unresolved.join(", "))
  }
  (proof.sheets, report)
}

///|
fn read_drawing_plan(raw : Json) -> DrawingPlan raise {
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
  plan
}

///|
/// A checked drawing revision. A missing reference is recoverable but
/// no sheet or report from that revision is available for delivery.
pub struct DrawingReview {
  source : Json
  number : String
  revision : String
  section_fraction : Double
  objects : Array[String]
  bodies : Array[@brep.Body]
  details : Map[String, @brep.Reference]
  unresolved : Array[String]
  report : Json?
  priv sheets : Array[Sheet]
}

///|
/// Keep the original linked assembly in the plan while evaluating the
/// same engineering bodies and pages as the file exporter.
pub fn drawing_review(raw : Json) -> DrawingReview raise {
  if raw
    is {
      "schema": "vectie.moonmold.drawing-plan.v3",
      "section_normal": vector,
      "scene": scene,
      ..
    } &&
    raw is Object(fields) {
    let direction : Vec = @json.from_json(vector)
    guard vector == Json(direction) else { fail("Invalid section normal") }
    let normal = section_normal(direction)
    let values = fields.copy()
    values.remove("section_normal")
    values["schema"] = if scene
      is { "schema": "vectie.moonmold.guided-assembly.v1", .. } {
      "vectie.moonmold.drawing-plan.v2"
    } else {
      "vectie.moonmold.drawing-plan.v1"
    }
    read_drawing_plan(Json::object(values)).review(raw, Some(normal))
  } else {
    read_drawing_plan(raw).review(raw, None)
  }
}

///|
pub fn DrawingReview::pages(r : DrawingReview) -> Int32 {
  r.sheets.length()
}

///|
pub fn DrawingReview::svg(r : DrawingReview, index : Int32) -> String? {
  r.sheets.get(index).map(sheet => sheet.svg())
}

///|
pub fn DrawingReview::dxf(r : DrawingReview, index : Int32) -> String? {
  r.sheets.get(index).map(sheet => sheet.dxf())
}

///|
pub fn DrawingReview::pdf(r : DrawingReview) -> String raise {
  guard r.report is Some(_) else { fail("Repair the drawing details first") }
  drawing_pdf(r.sheets)
}

///|
fn DrawingPlan::review(
  plan : DrawingPlan,
  source : Json,
  direction : Vec?,
) -> DrawingReview raise {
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
  guard !parts.is_empty() else { fail("No engineering parts for drawings") }
  let details = Map([])
  let unresolved = []
  let objects = parts.map(p => p.id)
  for pick in plan.details {
    guard valid_id(pick.object) && !details.contains(pick.object) else {
      fail("Invalid or duplicate detail occurrence")
    }
    details[pick.object] = pick.reference
    guard objects.search_by(id => id == pick.object) is Some(i) else {
      unresolved.push(pick.object)
      continue
    }
    ignore(bodies[i].datum("part", pick.reference)) catch {
      _ => unresolved.push(pick.object)
    }
  }
  let review : DrawingReview = {
    source,
    number: plan.number,
    revision: plan.revision,
    section_fraction: plan.section_fraction,
    objects,
    bodies,
    details,
    unresolved,
    report: None,
    sheets: [],
  }
  if !unresolved.is_empty() {
    return review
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
    let (lo, hi) = b.bounds()
    let cut = drawing_section(lo, hi, plan.section_fraction, direction)
    guard plan.views(p, b, displays[i], cut) is Some(sheet) else {
      unresolved.push(p.id)
      return review
    }
    sheets.push(sheet)
    let row : Map[String, Json] = {
      "object": Json(p.id),
      "page": Json(sheets.length()),
      "dimensions": Json(dims),
      "limits_mm": Json([lo, hi]),
    }
    if cut.auxiliary {
      row["section"] = {
        "normal": cut.normal,
        "offset_mm": cut.offset,
        "right": cut.right,
        "up": cut.up,
        "intersects": sheet.lines.any(l => l.ink is CutLine),
      }
    } else {
      row["section_y_mm"] = Json(cut.offset)
    }
    items.push(Json::object(row))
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
    "schema": if direction is Some(_) {
      "vectie.moonmold.drawings.v2"
    } else {
      "vectie.moonmold.drawings.v1"
    },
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
  { ..review, sheets, report: Some(report), }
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
  let (sheets, report) = drawing_review(raw).deliver()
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
