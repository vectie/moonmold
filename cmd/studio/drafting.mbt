///|
priv struct Board {
  cache : Map[(String?, Int32), (@scene.Linework, Vec, Double, Double)]
  leaves : Array[Leaf]
  mut page : Int32
  mut layout : Layout?
  mut tool : Int32
  mut focus : Int32
  mut target : Int32
  mut picking : Bool
  mut text : String
  mut drag : (Double, Double)?
}

///|
fn Board::new(d : Design) -> Board raise {
  let leaves = if d.timeline.book is Some(b) && !b.sheets.is_empty() {
    b.sheets.copy()
  } else {
    [template(d, None, false)]
  }
  {
    cache: Map([]),
    leaves,
    page: 0,
    layout: None,
    tool: 0,
    focus: 0,
    target: 0,
    picking: false,
    text: "",
    drag: None,
  }
}

///|
fn Board::book(b : Board, d : Design, issue : Bool) -> Book {
  let rev = d.timeline.book.map(u => u.revision).unwrap_or(0)
  { sheets: b.leaves.copy(), revision: if issue { rev + 1 } else { rev }, }
}

///|
fn Book::issue(book : Book, d : Design, dir : String) -> Bool raise {
  let sheets = []
  for i, s in book.sheets {
    let sheet = s.layout(d, i + 1, book.sheets.length(), book.revision)
    guard sheet.conflicts.is_empty() else {
      fail("Sheet " + (i + 1).to_string() + "   " + sheet.conflicts.join(", "))
    }
    sheets.push(sheet.paper)
  }
  let pdf = Some(@scene.paper_pdf(sheets)) catch { _ => None }
  @fs.create_dir(dir)
  fn write(file : String, data : String) -> Unit raise {
    @fs.write_file(
      dir + "/" + file,
      @utf8.encode(data)[:],
      create_mode=CreateNew,
    )
  }
  for i, p in sheets {
    let stem = "sheet-" + (i + 1).to_string()
    write(stem + ".svg", p.svg())
    if pdf is Some(_) {
      write(stem + ".dxf", p.dxf())
    }
  }
  if pdf is Some(text) {
    write("set.pdf", text)
  }
  let record : Json = {
    "schema": "vectie.moonmold.drawing-issue.v1",
    "design": Json(Timeline::{ ..d.timeline, book: Some(book), }),
    "scene": d.source,
    "formats": if pdf is Some(_) {
      ["svg", "dxf", "pdf"]
    } else {
      ["svg"]
    },
  }
  write("issue.json", record.stringify(indent=2) + "\n")
  pdf is Some(_)
}

///|
fn Board::replace(b : Board, leaf : Leaf) -> Unit {
  b.leaves[b.page] = leaf
  b.layout = None
}

///|
fn Board::fit(b : Board, s : Studio) -> (Double, Double, Double) {
  let w = s.width.to_double()
  let h = s.height.to_double()
  let k = ((w - 16) / 420).min((h - 16) / 297)
  if b.picking {
    return (0, 0, 1)
  }
  ((w - 420 * k) / 2, (h - 297 * k) / 2, k)
}

///|
fn Board::place(
  b : Board,
  a : Station,
  s : Studio,
  x : Double,
  y : Double,
) -> Unit raise {
  guard x >= 0 && x < 420 && y >= 0 && y < 297 else { return }
  let leaf = b.leaves[b.page]
  let n = leaf.views.length()
  if b.tool == 0 {
    guard b.layout is Some(l) else { return }
    for i in 0..<l.areas.length() {
      let j = l.areas.length() - i - 1
      let box = l.areas[j]
      if x >= box.x - 1 &&
        x <= box.right + 1 &&
        y >= box.y - 1 &&
        y <= box.bottom + 1 {
        b.focus = j
        if j < n {
          b.target = j
          b.drag = Some((leaf.views[j].x - x, leaf.views[j].y - y))
        } else {
          let m = leaf.marks[j - n]
          if !(m.item is Center(_)) {
            b.drag = Some((m.x - x, m.y - y))
          }
          match m.item {
            Note(t) | Leader(_, t) => b.text = t
            _ => ()
          }
        }
        return
      }
    }
    return
  }
  if b.tool == 1 {
    let views = leaf.views.copy()
    views.push({
      direction: a.choices[0],
      x,
      y,
      scale: leaf.views[b.target].scale,
    })
    b.focus = n
    b.target = n
    b.replace({ ..leaf, views, })
  } else {
    let item : Symbol = match b.tool {
      2 => Size(a.key_at(s, 0), a.key_at(s, 1), false)
      3 => Size(a.key_at(s, 0), a.key_at(s, 1), true)
      4 => Center(a.key_at(s, 0))
      5 => Leader(a.key_at(s, 0), b.text)
      6 => Note(b.text)
      7 => Balloon(a.key_at(s, 0))
      9 =>
        Section(
          a.key_at(s, 0),
          if b.text.is_empty() {
            0.5
          } else {
            @string.parse_double(b.text)
          },
        )
      10 => Detail(a.key_at(s, 0))
      11 =>
        Control(
          a.key_at(s, 0),
          if a.picks.length() > 1 {
            Some(a.key_at(s, 1))
          } else {
            None
          },
          @string.parse_double(b.text),
        )
      _ => ListParts
    }
    let marks = leaf.marks.copy()
    marks.push({ item, x, y, view: b.target, })
    b.focus = n + marks.length() - 1
    let next = { ..leaf, marks, }
    ignore(
      next.layout(
        s.design,
        b.page + 1,
        b.leaves.length(),
        b.book(s.design, true).revision,
        cache=b.cache,
      ),
    )
    b.replace(next)
  }
  b.tool = 0
}

///|
fn Board::move_pointer(b : Board, s : Studio, x : Int32, y : Int32) -> Bool {
  guard b.drag is Some((dx, dy)) else { return false }
  let (x0, y0, k) = b.fit(s)
  let u = ((x.to_double() - x0) / k + dx).max(8).min(412)
  let w = ((y.to_double() - y0) / k + dy).max(8).min(263)
  let leaf = b.leaves[b.page]
  let views = leaf.views.copy()
  let marks = leaf.marks.copy()
  if b.focus < views.length() {
    views[b.focus] = { ..views[b.focus], x: u, y: w, }
  } else {
    let i = b.focus - views.length()
    marks[i] = { ..marks[i], x: u, y: w, }
  }
  b.replace({ ..leaf, views, marks, })
  true
}

///|
fn Board::act(b : Board, a : Station, s : Studio, id : Int32) -> Unit raise {
  let leaf = b.leaves[b.page]
  let views = leaf.views.copy()
  let marks = leaf.marks.copy()
  let j = b.focus - views.length()
  b.drag = None
  if id == 30 || id == 31 {
    if s.field is None {
      s.field = Some(if id == 30 { -3 } else { -4 })
      s.typed = if id == 30 { b.text } else { leaf.title }
      return
    }
    if !s.typed.is_empty() {
      if s.field == Some(-4) {
        b.replace({ ..leaf, title: s.typed, })
      } else {
        b.text = s.typed
        if b.tool == 0 && j >= 0 {
          let item = match marks[j].item {
            Note(_) => Symbol::Note(b.text)
            Leader(k, _) => Leader(k, b.text)
            other => other
          }
          marks[j] = { ..marks[j], item, }
          b.replace({ ..leaf, marks, })
        }
      }
    }
    s.cancel()
    return
  }
  s.cancel()
  match id {
    1 | 2 => {
      let book = b.book(s.design, id == 2)
      let path = fresh_file(
        "MoonMold-R" + book.revision.to_string(),
        ".drawings",
      )
      let full = if id == 2 { book.issue(s.design, path) } else { false }
      let d = s.design
      s.station = None
      s.filter = None
      s.accept({ ..d, timeline: { ..d.timeline, book: Some(book), }, })
      if id == 2 && !s.problem {
        s.message(
          (if full {
            "PDF  DXF  SVG   "
          } else {
            s.l("SVG only · label encoding   ", "仅 SVG · 文字编码   ")
          }) +
          path,
        )
      }
    }
    3 => {
      a.picks.clear()
      s.selected = None
    }
    4 => b.picking = !b.picking
    5 | 6 | 7 | 8 => {
      if id == 5 {
        b.page = (b.page + 1) % b.leaves.length()
      }
      if id == 6 || id == 7 {
        let part = if id == 7 { Some(a.key_at(s, 0).occurrence) } else { None }
        b.leaves.push(template(s.design, part, id == 7))
        b.page = b.leaves.length() - 1
      }
      if id == 8 {
        guard b.leaves.length() > 1 else { fail("Keep one sheet") }
        ignore(b.leaves.remove(b.page))
        b.page = 0
      }
      b.focus = 0
      b.target = 0
      b.layout = None
    }
    9 => {
      if j >= 0 {
        ignore(marks.remove(j))
      } else {
        guard views.length() > 1 &&
          !marks.any(m => {
            m.view == b.focus &&
            !(m.item is (ListParts | HoleTable | BoreViews | Note(_)))
          }) else {
          fail("Remove dependent annotations first")
        }
        ignore(views.remove(b.focus))
        for i, m in marks {
          if m.view >= b.focus {
            marks[i] = { ..m, view: (m.view - 1).max(0), }
          }
        }
      }
      b.focus = 0
      b.target = 0
      b.replace({ ..leaf, views, marks, })
    }
    10 | 11 => {
      let q = views[b.target]
      let scale = if id == 10 { q.scale / 2 } else { q.scale * 2 }
      guard scale <= 1000 && scale >= 0.00001 else {
        fail("Scale outside range")
      }
      views[b.target] = { ..q, scale, }
      b.replace({ ..leaf, views, })
    }
    12 => {
      b.focus = (b.focus + 1) % (views.length() + marks.length())
      if b.focus < views.length() {
        b.target = b.focus
      }
    }
    13 => a.choices[0] = (a.choices[0] + 1) % 4
    _ =>
      if (id >= 20 && id <= 29) || id == 32 || id == 33 {
        b.tool = if id > 31 { id - 22 } else { id - 20 }
        b.picking = false
      }
  }
}
