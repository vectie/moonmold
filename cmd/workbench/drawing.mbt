///|
// Revisions are source documents. Cache only the current compilation
// and its draft. An unresolved draft can be repaired over several edits.
priv struct DrawingDesk {
  mut current : @scene.DrawingReview
  mut draft : @scene.DrawingReview?
  mut part : String
  mut page : Int32
  mut active : Bool
  standalone : Bool
  undo : Array[Json]
  redo : Array[Json]
}

///|
fn is_drawing(source : Json) -> Bool {
  source
  is {
    "schema": "vectie.moonmold.drawing-plan.v1"
    | "vectie.moonmold.drawing-plan.v2"
    | "vectie.moonmold.drawing-plan.v3"
    | "vectie.moonmold.drawing-plan.v4"
    | "vectie.moonmold.drawing-plan.v5"
    | "vectie.moonmold.drawing-plan.v6"
    | "vectie.moonmold.drawing-plan.v7"
    | "vectie.moonmold.drawing-plan.v8",
    ..
  }
}

///|
fn drawing_schema(source : Json) -> String {
  if source is { "schema": "vectie.moonmold.guided-assembly.v1", .. } {
    "vectie.moonmold.drawing-plan.v2"
  } else {
    "vectie.moonmold.drawing-plan.v1"
  }
}

///|
fn DrawingDesk::open(
  source : Json,
  standalone~ : Bool = false,
) -> DrawingDesk raise {
  let current = @scene.drawing_review(source)
  {
    current,
    standalone,
    active: true,
    draft: None,
    undo: [],
    redo: [],
    page: 0,
    part: current.unresolved.get(0).unwrap_or(current.objects[0]),
  }
}

///|
fn DrawingDesk::view(book : DrawingDesk) -> @scene.DrawingReview {
  book.draft.unwrap_or(book.current)
}

///|
fn DrawingDesk::select_part(book : DrawingDesk, id : String) -> Unit {
  let review = book.view()
  book.part = review.unresolved
    .get(0)
    .unwrap_or(if review.objects.contains(id) { id } else { review.objects[0] })
  book.page = 0
  if review.report is Some({ "parts": Array(rows), .. }) {
    for row in rows {
      if row is { "object": String(key), "page": Number(n, ..), .. } &&
        key == book.part {
        book.page = n.to_int() - 1
      }
    }
  }
}

///|
fn DrawingDesk::preview(
  book : DrawingDesk,
  source : Json,
  control? : Int32,
) -> Unit raise {
  let before = book.view()
  let next = @scene.drawing_review(source)
  if control is Some(i) && next.control_issues.get(i) is Some(issue) {
    fail("Control " + issue)
  }
  let changed_limits = next.source is { "tolerances": Array(new_rows), .. } &&
    new_rows != book.tolerance_rows()
  let was_assembly = before.report
    is Some(
      {
        "assembly_section": {
          "first_page": Number(a, ..),
          "last_page": Number(b, ..),
          ..
        },
        ..
      },
    ) &&
    book.page + 1 >= a.to_int() &&
    book.page + 1 <= b.to_int()
  book.draft = Some(next)
  book.select_part(book.part)
  if control is Some(i) && next.report is Some({ "parts": Array(parts), .. }) {
    let ordinal = next.controls[:i]
      .to_owned()
      .filter(c => c.object == book.part)
      .length()
    for item in parts {
      if item is { "object": String(id), "controls": Array(rows), .. } &&
        id == book.part &&
        rows.get(ordinal) is Some({ "page": Number(n, ..), .. }) {
        book.page = n.to_int() - 1
      }
    }
  } else if next.report
    is Some({ "assembly_section": { "first_page": Number(n, ..), .. }, .. }) &&
    (was_assembly || next.section_offset_mm != before.section_offset_mm) {
    book.page = n.to_int() - 1
  } else if changed_limits && next.report is Some({ "parts": Array(parts), .. }) {
    for row in parts {
      if row
        is {
          "object": String(id),
          "tolerances": [{ "page": Number(n, ..), .. }, ..],
          ..
        } &&
        id == book.part {
        book.page = n.to_int() - 1
      }
    }
  }
}

///|
fn DrawingDesk::rebase(book : DrawingDesk, scene : Json) -> Unit raise {
  guard book.view().source is Object(fields) else {
    fail("Missing drawing plan")
  }
  if fields.get("scene") != Some(scene) {
    let next = fields.copy()
    if !next.contains("section_normal") {
      next["schema"] = Json(drawing_schema(scene))
    }
    next["scene"] = scene
    book.preview(Json::object(next))
  }
}

///|
fn Desk::drawings(d : Desk) -> Unit raise {
  let scene = if d.sizes is Some(s) {
    guard s.selected() is Some(value) else { fail("Choose a valid size") }
    value
  } else {
    d.model.source
  }
  if d.book is Some(book) {
    book.rebase(scene)
    book.active = true
  } else {
    let plan : Json = {
      "schema": "vectie.moonmold.drawing-plan.v6",
      "section_method": "auto",
      "visibility": "auto",
      "section_normal": Json(@solid.v(0, 1, 0)),
      "tolerances": [],
      "number": "MM-001",
      "revision": "A",
      "section_fraction": 0.5,
      "scene": scene,
      "details": [],
    }
    let book = DrawingDesk::open(plan)
    if d.sizes is None {
      book.select_part(d.model.parts[d.selected].id)
    }
    d.book = Some(book)
  }
}

///|
fn DrawingDesk::detail(book : DrawingDesk, choice : String) -> Json raise {
  let review = book.view()
  let id = book.part
  guard review.source is Object(fields) &&
    fields.get("details") is Some(Array(items)) else {
    fail("Missing drawing details")
  }
  let next = fields.copy()
  let details = items.filter(item => {
    !(item is { "object": String(key), .. } && key == id)
  })
  if choice != "auto" {
    guard review.objects.search_by(n => n == id) is Some(i) &&
      choice.split_once("-") is Some((tag, index)) else {
      fail("Choose a drawing reference")
    }
    let kind : @brep.Kind = match tag.to_owned() {
      "f" => Face
      "e" => Edge
      "v" => Vertex
      _ => fail("Choose a drawing reference")
    }
    let body = review.bodies[i]
    let n = @string.parse_int(index.to_owned())
    // Persist a producer-based name for an unambiguous entity. A
    // repeated name needs an actual witness on the selected fragment.
    let pick = body.bind("part", kind, n)
    let reference = if (try body.locate("part", pick.plain()) == n catch {
        _ => false
      }) {
      pick.plain()
    } else {
      pick
    }
    guard body.locate("part", reference) == n else { fail("Ambiguous detail") }
    details.push({ "object": id, "reference": Json(reference) })
  }
  next["details"] = Json::array(details)
  Json::object(next)
}

///|
fn Desk::drawing_edit(
  d : Desk,
  book : DrawingDesk,
  action : String,
  fields : Map[String, String],
) -> Unit raise {
  fn field(name : String) -> String raise {
    guard fields.get(name) is Some(value) else { fail("Missing drawing input") }
    value
  }
  let review = book.view()
  match action {
    "language" => d.zh = !d.zh
    "close" => {
      guard !book.standalone && book.draft is None else {
        fail("Apply or discard the draft first")
      }
      book.active = false
    }
    "paper" => {
      let page = @string.parse_int(field("page"))
      guard page >= 0 && page < review.pages() else { fail("Unknown sheet") }
      book.page = page
      if review.report is Some({ "parts": Array(parts), .. }) {
        for part in parts {
          if part is { "object": String(key), "page": Number(n, ..), .. } &&
            n.to_int() - 1 <= page {
            book.part = key
          }
        }
      }
    }
    "part" => {
      let id = field("object")
      guard review.objects.contains(id) else { fail("Unknown part") }
      book.select_part(id)
    }
    "control" | "drop-control" =>
      book.edit_control(fields, action == "drop-control")
    "clear-missing" => {
      guard review.missing_limits.contains(book.part) &&
        review.source is Object(values) else {
        fail("No missing tolerance")
      }
      let next = values.copy()
      next["tolerances"] = Json(
        book.tolerance_rows().filter(row => !book.missing(row)),
      )
      book.preview(Json::object(next))
    }
    "drawing-input" => book.rebase(read_source(field("text")))
    "preview" => {
      let choice = field("detail")
      let source = if choice == "keep" {
        review.source
      } else {
        book.detail(choice)
      }
      guard source is Object(values) else { fail("Missing drawing plan") }
      let next = values.copy()
      next["number"] = Json(field("number"))
      next["revision"] = Json(field("revision"))
      book.settings(next, fields)
      book.preview(Json::object(next))
    }
    "apply" => {
      guard book.draft is Some(next) && next.report is Some(_) else {
        fail("Repair all details first")
      }
      book.undo.push(book.current.source)
      book.redo.clear()
      book.current = next
      book.draft = None
    }
    "discard" => {
      book.draft = None
      book.select_part(book.part)
    }
    "undo" | "redo" => {
      guard book.draft is None else { fail("Apply or discard the draft first") }
      let (prev, next) = if action == "undo" {
        (book.undo, book.redo)
      } else {
        (book.redo, book.undo)
      }
      guard prev.last() is Some(value) else { fail("No previous revision") }
      let restored = @scene.drawing_review(value)
      next.push(book.current.source)
      ignore(prev.pop())
      book.current = restored
      book.select_part(book.part)
    }
    _ => fail("Unknown drawing action")
  }
}

///|
// Preview uses the pending layout. Stable delivery URLs always read
// the applied revision, even while a different reference is on screen.
fn DrawingDesk::file(
  book : DrawingDesk,
  path : String,
  version : Int32,
) -> (String, String)? raise {
  if path == "/proof.svg?v=\{version}" {
    return book.view().svg(book.page).map(value => ("image/svg+xml", value))
  }
  if path == "/position.svg?v=\{version}" {
    return book
      .view()
      .position_preview(book.part)
      .map(svg => ("image/svg+xml", svg))
  }
  if path == "/angle.svg?v=\{version}" {
    let svg = book.view().angle_preview(book.part) catch { _ => return None }
    return Some(("image/svg+xml", svg))
  }
  let current = book.current
  guard current.report is Some(report) else { return None }
  match path {
    "/drawing-plan.json" =>
      Some(("application/json", current.source.stringify(indent=2)))
    "/drawings.json" => Some(("application/json", report.stringify(indent=2)))
    "/review.pdf" => Some(("application/pdf", current.pdf()))
    _ => {
      for i in 0..<current.pages() {
        if path == "/sheet-\{i+1}.svg" {
          return current.svg(i).map(value => ("image/svg+xml", value))
        }
        if path == "/sheet-\{i+1}.dxf" {
          return current.dxf(i).map(value => ("application/dxf", value))
        }
      }
      None
    }
  }
}

///|
fn DrawingDesk::bundle(book : DrawingDesk) -> Bytes raise {
  let current = book.current
  guard current.report is Some(report) else { fail("No applied drawing") }
  let files = [
    ("drawing-plan.json", @utf8.encode(current.source.stringify(indent=2))),
    ("drawings.json", @utf8.encode(report.stringify(indent=2))),
    ("review.pdf", @utf8.encode(current.pdf())),
  ]
  for i in 0..<current.pages() {
    guard current.svg(i) is Some(svg) && current.dxf(i) is Some(dxf) else {
      fail("Missing drawing page")
    }
    files.push(("sheet-\{i+1}.svg", @utf8.encode(svg)))
    files.push(("sheet-\{i+1}.dxf", @utf8.encode(dxf)))
  }
  @format.zip(files)
}

///|
fn DrawingDesk::tolerance_rows(book : DrawingDesk) -> Array[Json] {
  match book.view().source {
    { "tolerances": Array(rows), .. } => rows
    _ => []
  }
}

///|
fn DrawingDesk::missing(book : DrawingDesk, row : Json) -> Bool {
  row is { "object": String(id), "dimension": String(key), .. } &&
  id == book.part &&
  !book.view().measures.get(id).unwrap_or([]).any(m => m.dimension == key)
}

///|
fn DrawingDesk::settings(
  book : DrawingDesk,
  next : Map[String, Json],
  fields : Map[String, String],
) -> Unit raise {
  fn number(key : String, message : String) -> Double raise {
    guard fields.get(key) is Some(value) else { fail(message) }
    let x = @string.parse_double(value) catch { _ => fail(message) }
    guard x.is_finite() else { fail(message) }
    x
  }
  let review = book.view()
  let fixed = match fields.get("position") {
    Some("fixed") => true
    Some("fraction") => false
    None => review.section_offset_mm is Some(_)
    _ => fail("Invalid section offset")
  }
  if fixed {
    next.remove("section_fraction")
    next["section_offset_mm"] = Json(number("offset", "Invalid section offset"))
  } else {
    next.remove("section_offset_mm")
    next["section_fraction"] = Json(number("section", "Invalid drawing plan"))
  }
  let normal = if fields.contains("nx") ||
    fields.contains("ny") ||
    fields.contains("nz") {
    let error = "Invalid section normal"
    Json(
      @solid.v(number("nx", error), number("ny", error), number("nz", error)),
    )
  } else {
    next.get("section_normal").unwrap_or(Json(@solid.v(0, 1, 0)))
  }
  let mut limits = book.tolerance_rows()
  for i, m in review.measures.get(book.part).unwrap_or([]) {
    let lower = "lower" + i.to_string()
    let upper = "upper" + i.to_string()
    if !fields.contains(lower) && !fields.contains(upper) {
      continue
    }
    let old = limits.search_by(row => {
      row is { "object": String(id), "dimension": String(name), .. } &&
      id == book.part &&
      name == m.dimension
    })
    if fields.get(lower) == Some("") && fields.get(upper) == Some("") {
      if old is Some(j) {
        limits = limits.filter(item => item != limits[j])
      }
    } else {
      let error = "Invalid drawing tolerance"
      let item : Json = {
        "object": book.part,
        "dimension": m.dimension,
        "lower_mm": number(lower, error),
        "upper_mm": number(upper, error),
      }
      let copy = limits.copy()
      if old is Some(j) {
        copy[j] = item
      } else {
        copy.push(item)
      }
      limits = copy
    }
  }
  let policy = fields
    .get("visibility")
    .unwrap_or(
      match review.source {
        { "visibility": String(mode), .. } => mode
        _ => "mesh"
      },
    )
  let section = fields
    .get("section_method")
    .unwrap_or(
      match review.source {
        { "section_method": String(value), .. } => value
        _ => "mesh"
      },
    )
  next.remove("visibility")
  next.remove("section_method")
  if next.contains("controls") {
    if next.get("schema") != Some(Json("vectie.moonmold.drawing-plan.v8")) {
      next["schema"] = "vectie.moonmold.drawing-plan.v7"
    }
    next["visibility"] = Json(policy)
    next["section_method"] = Json(section)
    next["section_normal"] = normal
    next["tolerances"] = Json::array(limits)
  } else if fixed || !limits.is_empty() || policy != "mesh" || section != "mesh" {
    if section != "mesh" {
      next["schema"] = "vectie.moonmold.drawing-plan.v6"
      next["visibility"] = Json(policy)
      next["section_method"] = Json(section)
    } else if policy == "mesh" {
      next["schema"] = "vectie.moonmold.drawing-plan.v4"
    } else {
      next["schema"] = "vectie.moonmold.drawing-plan.v5"
      next["visibility"] = Json(policy)
    }
    next["section_normal"] = normal
    next["tolerances"] = Json::array(limits)
  } else {
    next.remove("tolerances")
    if normal == Json(@solid.v(0, 1, 0)) && next.get("scene") is Some(scene) {
      next.remove("section_normal")
      next["schema"] = Json(drawing_schema(scene))
    } else {
      next["schema"] = "vectie.moonmold.drawing-plan.v3"
      next["section_normal"] = normal
    }
  }
}
