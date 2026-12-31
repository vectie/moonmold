///|
test "place, move and re-evaluate a linked dimension after changing a solid" {
  let s = paired()
  s.action(OpenTool(Drawings))
  let a = s.station.unwrap()
  let b = a.board.unwrap()
  let d = s.design
  a.picks.append([support(d, 0, "plate/bottom"), support(d, 0, "plate/top")])
  b.target = 1
  a.command(s, 23)
  b.place(a, s, 205, 177)
  let leaf = b.leaves[0]
  let l = leaf.layout(d, 1, 1, 1)
  assert_true(l.paper.svg().contains(">12</text>"))
  assert_true(l.conflicts.is_empty())
  b.layout = Some(l)
  b.place(a, s, 206, 175)
  let (x, y, k) = b.fit(s)
  assert_true(s.motion((x + 212 * k).to_int(), (y + 182 * k).to_int()))
  assert_true(b.leaves[0].marks[0].x > 209)
  a.command(s, 1)
  let next = s.design.change(support(d, 0, "plate/top"), Offset(-2))
  s.accept(next)
  let r = Studio::new(@json.parse(s.journal().stringify()), 800, 600)
  let page = r.design.timeline.book.unwrap().sheets[0]
  let revised = page.layout(r.design, 1, 1, 2)
  assert_true(revised.paper.svg().contains(">10</text>"))
  assert_true(revised.paper.svg().contains("REV 2"))
  assert_true(@scene.paper_pdf([l.paper, revised.paper]).contains("/Count 2"))
}

///|
test "block clashes and lost references before writing, cancel edits and escape text" {
  let s = paired()
  let d = s.design
  let key = d.parts[1].body.bind("base", Face, 0)
  s.action(OpenTool(Drawings))
  let a = s.station.unwrap()
  let b = a.board.unwrap()
  let leaf = b.leaves[0]
  let note : Mark = { x: 54, y: 56, view: 0, item: Note("A&B <修订>"), }
  b.replace({ ..leaf, marks: [note, note], })
  let sheet = b.leaves[0].layout(d, 1, 1, 1)
  assert_true(!sheet.conflicts.is_empty())
  assert_true(sheet.paper.svg().contains("A&amp;B &lt;修订&gt;"))
  let blocked = try {
    ignore(b.book(d, true).issue(d, "must-never-write"))
    false
  } catch {
    _ => true
  }
  assert_true(blocked)
  let stale : Mark = { ..note, item: Balloon(key), }
  b.replace({ ..leaf, marks: [stale], })
  let broken = try {
    ignore(b.leaves[0].layout(d, 1, 1, 1))
    false
  } catch {
    _ => true
  }
  assert_true(broken)
  a.command(s, 0)
  assert_true(s.design.timeline.book is None)
}

///|
test "add a sheet from a picked component, cancel a label edit and remove a view" {
  let s = paired()
  s.action(OpenTool(Drawings))
  let a = s.station.unwrap()
  let b = a.board.unwrap()
  a.picks.push(support(s.design, 0, "plate/top"))
  a.command(s, 7)
  assert_eq(b.leaves[1].part, Some("base"))
  a.command(s, 30)
  s.typed = "Machined"
  s.key(13, false)
  a.command(s, 26)
  b.place(a, s, 16, 20)
  a.command(s, 30)
  s.typed = "Drop"
  s.key(27, false)
  assert_true(b.leaves[1].marks[0].item is Note("Machined"))
  a.command(s, 5)
  a.command(s, 9)
  assert_eq(b.leaves[0].views.length(), 3)
  a.command(s, 1)
  assert_eq(s.design.timeline.book.unwrap().sheets.length(), 2)
  s.action(Undo)
  assert_true(s.design.timeline.book is None)
}

///|
test "issue the mounted bracket and detail after the revised inspection" {
  let s = Studio::new(
    @json.parse(@fs.read_file_to_string("fixtures/studio/reviewed.mold.json")),
    800,
    600,
  )
  let d = s.design
  guard d.findings[1].request is Distance(zero, cap) else {
    fail("Missing height")
  }
  s.action(OpenTool(Drawings))
  let a = s.station.unwrap()
  let b = a.board.unwrap()
  let first = b.leaves[0]
  let views = first.views.copy()
  ignore(views.pop())
  let marks : Array[Mark] = [
    { x: 210, y: 192, view: 1, item: Size(zero, cap, true), },
    { x: 267, y: 50, view: 0, item: ListParts, },
    { x: 220, y: 60, view: 0, item: Balloon(cap), },
    { x: 20, y: 137, view: 0, item: Note("VERIFY FIT BEFORE RELEASE"), },
    { x: 0, y: 0, view: 0, item: Center(cap), },
    { x: 237, y: 115, view: 1, item: Leader(cap, "DATUM A"), },
  ]
  b.replace({ ..first, title: "Mounting bracket", views, marks, })
  b.leaves.push(template(d, Some(cap.occurrence), true))
  let paint = Paint::open(1234, 730)
  defer paint.close()
  ignore(s.panel(paint))
  let l = b.layout.unwrap()
  assert_eq(l.conflicts.join(","), "")
  assert_true(l.paper.svg().contains(">24</text>"))
  let book = b.book(d, true)
  s.accept({ ..d, timeline: { ..d.timeline, book: Some(book), }, })
  if @env.get_env_var("MOONMOLD_STUDIO_EVIDENCE") is Some(dir) {
    @fs.write_bytes_to_file(dir + "/drawing.png", paint.canvas.png())
    assert_true(book.issue(d, fresh_file(dir + "/drawings", ".r1")))
    @fs.write_string_to_file(
      dir + "/issued.mold.json",
      s.journal().stringify(indent=2) + "\n",
    )
  }
}

///|
test "linked overall dimensions, quantity and explicit drawing repair" {
  let d = rails_at(24)
  let t = d.dimension_sheet("rail")
  let a = rebuild(t, Some(d))
  let report = a.drawing_review()
  assert_true(
    report
    is {
      "sheets": [
        {
          "dimensions": [{ "mm": 104, .. }, { "mm": 24, .. }, { "mm": 6, .. }],
          "conflicts": [],
          ..
        },
      ],
      "bom": [{ "quantity": 2, .. }],
      ..
    },
  )
  let page = t.book.unwrap().sheets[0]
  let svg = page.layout(a, 1, 1, 1).paper.svg()
  assert_true(svg.contains("rail"))
  let top = page.marks[2].item.references()[1]
  let bad = a.repair_mark(
    0,
    2,
    1,
    a.reference({ part: 0, kind: Face, index: a.effects()[3].faces[0] - 1, }),
  )
  let moved = rebuild(
    { ..bad, parameters: rails_at(32).timeline.parameters, },
    None,
  )
  assert_true(moved.drawing_review() is { "sheets": [{ "error": _, .. }], .. })
  let repaired = rebuild(moved.repair_mark(0, 2, 1, top), Some(moved))
  assert_true(
    repaired.drawing_review() is { "sheets": [{ "conflicts": [], .. }], .. },
  )
}
