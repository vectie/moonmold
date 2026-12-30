///|
fn DrawingPlan::tables(
  plan : DrawingPlan,
  part : Component,
  readings : Array[Reading],
  limits : Array[DrawingTolerance],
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
      if limits.search_by(t => t.dimension == dimension_key(r)) is Some(j) {
        s.label(277, y, "T" + (j + 1).to_string(), 3.1, Measure)
      }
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
  guard proof.control_issues.is_empty() else {
    fail("Unresolved surface controls for " + proof.unresolved.join(", "))
  }
  guard proof.missing_limits.is_empty() else {
    fail("Unresolved drawing tolerance for " + proof.missing_limits.join(", "))
  }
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
  section_offset_mm : Double?
  measures : Map[String, Array[DrawingMeasure]]
  missing_limits : Array[String]
  controls : Array[SurfaceControl]
  control_issues : Map[Int32, String]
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
      "schema": "vectie.moonmold.drawing-plan.v3"
      | "vectie.moonmold.drawing-plan.v4"
      | "vectie.moonmold.drawing-plan.v5"
      | "vectie.moonmold.drawing-plan.v6"
      | "vectie.moonmold.drawing-plan.v7"
      | "vectie.moonmold.drawing-plan.v8",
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
    let axes = raw is { "schema": "vectie.moonmold.drawing-plan.v8", .. }
    let geometric = axes ||
      raw is { "schema": "vectie.moonmold.drawing-plan.v7", .. }
    let controls = if geometric {
      guard values.get("controls") is Some(entries) else {
        fail("Missing surface controls")
      }
      values.remove("controls")
      read_controls(entries, axes)
    } else {
      []
    }
    let section_method = if geometric ||
      raw is { "schema": "vectie.moonmold.drawing-plan.v6", .. } {
      guard values.get("section_method") is Some(String(policy)) &&
        (
          policy == "boundary" ||
          policy == "auto" ||
          (geometric && policy == "mesh")
        ) else {
        fail("Invalid section method")
      }
      values.remove("section_method")
      policy
    } else {
      "mesh"
    }
    let mode = if geometric ||
      section_method != "mesh" ||
      raw is { "schema": "vectie.moonmold.drawing-plan.v5", .. } {
      guard values.get("visibility") is Some(String(value)) &&
        (
          value == "boundary" ||
          value == "auto" ||
          ((geometric || section_method != "mesh") && value == "mesh")
        ) else {
        fail("Invalid drawing visibility")
      }
      values.remove("visibility")
      value
    } else {
      "mesh"
    }
    let advanced = geometric ||
      mode != "mesh" ||
      section_method != "mesh" ||
      raw is { "schema": "vectie.moonmold.drawing-plan.v4", .. }
    let limits = if advanced {
      guard values.get("tolerances") is Some(entries) else {
        fail("Missing tolerances")
      }
      values.remove("tolerances")
      read_deviations(entries)
    } else {
      []
    }
    let offset = if advanced && values.get("section_offset_mm") is Some(value) {
      guard value is Number(d, ..) &&
        d.is_finite() &&
        !values.contains("section_fraction") else {
        fail("Invalid section offset")
      }
      values.remove("section_offset_mm")
      values["section_fraction"] = 0.5
      Some(d)
    } else {
      None
    }
    values["schema"] = if scene
      is { "schema": "vectie.moonmold.guided-assembly.v1", .. } {
      "vectie.moonmold.drawing-plan.v2"
    } else {
      "vectie.moonmold.drawing-plan.v1"
    }
    read_drawing_plan(Json::object(values)).review(
      raw,
      Some(normal),
      offset,
      limits,
      advanced,
      mode,
      section_method,
      controls~,
    )
  } else {
    read_drawing_plan(raw).review(raw, None, None, [], false, "mesh", "mesh")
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
  offset : Double?,
  limits : Array[DrawingTolerance],
  advanced : Bool,
  mode : String,
  section_method : String,
  controls~ : Array[SurfaceControl] = [],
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
  let readings = parts.mapi((i, p) => {
    if p.shape is Dimensioned(d, _) {
      measure_dimensions(bodies[i], d)
    } else {
      []
    }
  })
  let measures = Map([])
  for i, id in objects {
    measures[id] = drawing_measures(bodies[i], readings[i])
  }
  let missing_limits = []
  for t in limits {
    if t.resolve(measures.get(t.object).unwrap_or([])) is None &&
      !missing_limits.contains(t.object) {
      missing_limits.push(t.object)
      if !unresolved.contains(t.object) {
        unresolved.push(t.object)
      }
    }
  }
  let control_issues = Map([])
  let resolved = resolve_controls(controls, objects, bodies, control_issues)
  for i, c in controls {
    if control_issues.contains(i) && !unresolved.contains(c.object) {
      unresolved.push(c.object)
    }
  }
  let axes = source is { "schema": "vectie.moonmold.drawing-plan.v8", .. }
  let geometric = axes ||
    source is { "schema": "vectie.moonmold.drawing-plan.v7", .. }
  let review : DrawingReview = {
    controls,
    control_issues,
    measures,
    missing_limits,
    section_offset_mm: offset,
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
  let job : DrawingProjection = { mode, views: [], sampled: 0, }
  let overview = job.lines("assembly", objects, bodies, displays, iso_view)
  for i in 0..<((groups.length() + 13) / 14) {
    sheets.push(plan.overview(overview, groups, i))
  }
  let cuts = bodies.map(b => {
    let (lo, hi) = b.bounds()
    drawing_section(lo, hi, plan.section_fraction, direction, offset?)
  })
  let paths = displays.mapi((i, display) => {
    cuts[i].path(objects[i], bodies[i], display, section_method)
  })
  let assembly = if offset is Some(_) {
    Some(plan.assembly_sections(objects, cuts[0], paths, sheets))
  } else {
    None
  }
  let joint = mode != "mesh" && objects.length() > 1
  let ortho_page = sheets.length() + 1
  if joint {
    sheets.push(plan.orthographic(job, objects, bodies, displays))
  }
  let items : Array[Json] = []
  for i, p in parts {
    let b = bodies[i]
    let dims = readings[i]
    let (lo, hi) = b.bounds()
    let cut = cuts[i]
    let tolerances = limits.filter(t => t.object == p.id)
    guard plan.views(p, b, displays[i], cut, paths[i], tolerances, job)
      is Some(sheet) else {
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
      row["section"] = paths[i].record()
    } else {
      row["section_y_mm"] = Json(cut.offset)
    }
    plan.tables(p, dims, tolerances, sheets)
    if advanced {
      row["tolerances"] = Json(
        plan.limit_tables(p, measures[p.id], tolerances, sheets),
      )
    }
    if geometric {
      row["controls"] = Json(
        plan.control_sheets(
          p,
          b,
          displays[i],
          resolved.get(p.id).unwrap_or([]),
          sheets,
        ),
      )
    }
    items.push(Json::object(row))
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
    "schema": if axes {
      "vectie.moonmold.drawings.v7"
    } else if geometric {
      "vectie.moonmold.drawings.v6"
    } else if section_method != "mesh" {
      "vectie.moonmold.drawings.v5"
    } else if mode != "mesh" {
      "vectie.moonmold.drawings.v4"
    } else if advanced {
      "vectie.moonmold.drawings.v3"
    } else if direction is Some(_) {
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
  if (mode != "mesh" || section_method != "mesh") && report is Object(entries) {
    if joint {
      entries["orthographic_page"] = Json(ortho_page)
    }
    entries["projection"] = "per-view"
    if section_method == "mesh" {
      entries["sections"] = "derived-mesh"
    } else {
      entries["sections"] = {
        "policy": section_method,
        "sampled_parts": paths.filter(path => path.loops is None).length(),
      }
    }
    entries["visibility"] = {
      "policy": mode,
      "sampled_views": job.sampled,
      "views": job.views,
    }
  }
  if assembly is Some(info) && report is Object(fields) {
    fields["assembly_section"] = info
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
