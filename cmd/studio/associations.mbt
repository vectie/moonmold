///|
fn Symbol::references(item : Symbol) -> Array[@brep.Reference] {
  match item {
    Note(_) | ListParts | HoleTable | BoreViews => []
    Size(a, b, _) | Control(a, Some(b), _) => [a, b]
    Balloon(k)
    | Leader(k, _)
    | Center(k)
    | Section(k, _)
    | Detail(k)
    | Control(k, None, _) => [k]
  }
}

///|
fn Design::drawing_links(d : Design) -> Json {
  let rows : Array[Json] = []
  for i, s in d.timeline.book.map(b => b.sheets).unwrap_or([]) {
    for j, m in s.marks {
      for k, key in m.item.references() {
        let data : Json = d.describe_reference(key) catch {
          e => { "status": "missing", "error": e.to_string() }
        }
        rows.push({ "sheet": i + 1, "mark": j + 1, "slot": k + 1, "link": data })
      }
    }
  }
  Json(rows)
}

///|
fn Design::dimension_sheet(d : Design, id : String) -> Timeline raise {
  let body = d.body(id)
  let (lo, hi) = body.bounds()
  let size = hi.sub(lo)
  let scale = (172.0 / size.x).min(80.0 / size.y).min(80.0 / size.z)
  let views : Array[Placement] = [
    { direction: 0, x: 126, y: 60, scale, },
    { direction: 1, x: 126, y: 184, scale, },
  ]
  let marks = []
  for
    (axis, view, vertical, x, y) in [
      (v(1, 0, 0), 0, false, 108.0, 126.0),
      (v(0, 1, 0), 0, true, 227, 60),
      (v(0, 0, 1), 1, true, 227, 184),
    ] {
    fn support_at(limit : Vec) -> @brep.Reference? raise {
      let candidates = []
      for i, face in body.faces {
        if face.surface is Plane(point, n) &&
          axis.cross(n.unit()).length() < 1.0e-8 &&
          axis.dot(point.sub(limit)).abs() < 1.0e-7 {
          candidates.push(i)
        }
      }
      guard candidates is [i] else { return None }
      Some(body.bind(id, Face, i))
    }
    if support_at(lo) is Some(a) && support_at(hi) is Some(b) {
      marks.push(Mark::{ view, x, y, item: Size(a, b, vertical), })
    }
  }
  guard !marks.is_empty() else {
    fail("Choose a part with unique planar extent faces")
  }
  marks.push({ view: 0, x: 271, y: 46, item: ListParts, })
  marks.push({ view: 0, x: 271, y: 78, item: HoleTable, })
  let sheet : Leaf = { title: id, part: Some(id), views, marks, }
  let book = d.timeline.book.unwrap_or({ sheets: [], revision: 0, })
  { ..d.timeline, book: Some({ ..book, sheets: book.sheets + [sheet], }), }
}

///|
fn Symbol::rebind(
  item : Symbol,
  slot : Int32,
  k : @brep.Reference,
) -> Symbol raise {
  guard item.references().get(slot) is Some(old) && old.kind == k.kind else {
    fail("Choose the same kind of drawing entity")
  }
  match item {
    Note(_) | ListParts | HoleTable | BoreViews => fail("No drawing reference")
    Size(a, b, h) => if slot == 0 { Size(k, b, h) } else { Size(a, k, h) }
    Control(a, b, n) =>
      if slot == 0 {
        Control(k, b, n)
      } else {
        Control(a, Some(k), n)
      }
    Leader(_, text) => Leader(k, text)
    Section(_, n) => Section(k, n)
    Detail(_) => Detail(k)
    Center(_) => Center(k)
    Balloon(_) => Balloon(k)
  }
}

///|
fn Design::repair_mark(
  d : Design,
  page : Int32,
  index : Int32,
  slot : Int32,
  key : @brep.Reference,
) -> Timeline raise {
  guard d.timeline.book is Some(book) &&
    book.sheets.get(page) is Some(sheet) &&
    sheet.marks.get(index) is Some(m) else {
    fail("Choose a drawing mark")
  }
  ignore(d.resolve(key))
  guard sheet.part is None || sheet.part == Some(key.occurrence) else {
    fail("Choose a part in this view")
  }
  let marks = sheet.marks.copy()
  marks[index] = { ..m, item: m.item.rebind(slot, key), }
  let sheets = book.sheets.copy()
  sheets[page] = { ..sheet, marks, }
  { ..d.timeline, book: Some({ ..book, sheets, }), }
}

///|
fn Design::drawing_review(d : Design) -> Json {
  let sheets : Array[Json] = []
  if d.timeline.book is Some(book) {
    for j, s in book.sheets {
      let outcome : Json = try {
        let layout = s.layout(d, j + 1, book.sheets.length(), book.revision)
        let dims : Array[Json] = []
        let covered = Map([])
        for i, m in s.marks {
          if m.item is Size(a, b, vertical) {
            let view = s.views[m.view]
            let span = view.project(d.datum(a).origin.sub(d.datum(b).origin))
            if s.part is Some(id) && view.direction != 3 {
              let axis = if vertical {
                if view.direction == 0 {
                  1
                } else {
                  2
                }
              } else if view.direction == 2 {
                1
              } else {
                0
              }
              let length = if vertical { span.y.abs() } else { span.x.abs() }
              if (length - span_mm(d.body(id), axis)).abs() < 1.0e-6 {
                covered[axis] = true
              }
            }
            dims.push({
              "mark": i + 1,
              "mm": if vertical {
                span.y.abs()
              } else {
                span.x.abs()
              },
            })
          }
        }
        let review : Json = if s.part is Some(id) {
          let table = d.schedule(id)
          let linked = s.marks.any(m => m.item is HoleTable)
          let missing = table.missing.copy()
          if !linked {
            for h in table.holes {
              missing.push(h.key)
            }
          }
          for k, name in ["X", "Y", "Z"] {
            if !covered.contains(k) {
              missing.push("Review overall " + name)
            }
          }
          {
            "linked_table": linked,
            "detail_and_section": s.marks.any(m => m.item is BoreViews),
            "schedule": Json(table),
            "unaccounted": Json(missing),
            "scope": "overall dimensions and plain bores",
          }
        } else {
          Json::null()
        }
        {
          "sheet": j + 1,
          "coverage": review,
          "dimensions": Json(dims),
          "conflicts": Json(layout.conflicts),
        }
      } catch {
        err => { "sheet": j + 1, "error": err.to_string() }
      }
      sheets.push(outcome)
    }
  }
  { "sheets": Json(sheets), "links": d.drawing_links(), "bom": d.bom() }
}
