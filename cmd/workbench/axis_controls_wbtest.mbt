///|
test "capture a position, preserve it across sheet edits and repair a moved hole without overwriting the old issue" {
  let source = read_source(
    @fs.read_file_to_string("fixtures/kernel/plate-controls.drawings.json"),
  )
  let d = Desk::open(source)
  guard d.book is Some(book) else { fail("No drawing") }
  let old = book.current.pdf()
  fn pick(name : String) {
    book.view().bodies[0].faces
    .search_by(f => f.sources.contains(name))
    .unwrap()
  }
  let face = pick("left-bore/barrel/0")
  let top = pick("~/top")
  let left = pick("~/left")
  let front = pick("~/front")
  let q = "action=control&face=\{face}&rule=Position&zone=0.1&datum=\{top}&secondary=\{left}&tertiary=\{front}"
  for invalid in [q + "&basic_x=15", q + "&basic_x=14&basic_y=27"] {
    assert_true(
      try {
        revision(d, invalid)
        false
      } catch {
        _ => true
      },
    )
    assert_true(book.draft is None)
  }
  revision(d, q)
  assert_eq(book.page, 5)
  assert_eq(book.current.pdf(), old)
  assert_true(
    book.view().controls[3].rule is Position({ x_mm: 15, y_mm: 27, .. }),
  )
  revision(d, "action=preview&number=MM-LOC&revision=B&section=0.5&detail=keep")
  revision(d, "action=apply")
  assert_true(
    book.current.source is { "schema": "vectie.moonmold.drawing-plan.v8", .. },
  )
  let revised = book.current.pdf()
  revision(d, "action=undo")
  assert_eq(book.current.pdf(), old)
  revision(d, "action=redo")
  assert_eq(book.current.pdf(), revised)
  guard @json.parse(source.stringify()) is { "scene": scene, .. } &&
    scene
    is {
      "objects": [{ "shape": ["Cut", _, [["Move", Object(delta), _], _]], .. }],
      ..
    } else {
    fail("Plate")
  }
  delta["x"] = 18
  book.rebase(scene)
  assert_eq(book.view().control_issues.get(3), Some("position"))
  revision(d, "action=language")
  assert_true(d.page(None).contains("轴线或基准已移动"))
  assert_true(d.page(None).contains("/position.svg"))
  let (_, proof) = book.file("/position.svg?v=\{d.version}", d.version).unwrap()
  assert_true(
    proof.contains("SHIFT    X 3") && proof.contains("No drawing issued"),
  )
  assert_true(d.page(None).contains("当前模型 · X 18 / Y 27 mm"))
  assert_true(
    try {
      revision(d, "action=apply")
      false
    } catch {
      _ => true
    },
  )
  assert_eq(book.current.pdf(), revised)
  revision(d, q + "&row=3")
  assert_true(
    book.view().controls[3].rule is Position({ x_mm: 18, y_mm: 27, .. }),
  )
  revision(d, "action=apply")
  let restored = Desk::open(read_source(book.current.source.stringify()))
  assert_eq(restored.book.unwrap().current.report, book.current.report)
}

///|
test "runout changes scope in a preview and supports cancellation, removal and undo" {
  let d = Desk::open(
    read_source(@fs.read_file_to_string("fixtures/kernel/runout.drawings.json")),
  )
  guard d.book is Some(book) else { fail("No drawing") }
  let body = book.current.bodies[0]
  let target = body.faces
    .search_by(f => f.sources.contains("outer/barrel/1"))
    .unwrap()
  let datum = body.faces
    .search_by(f => f.sources.contains("bore/barrel/0"))
    .unwrap()
  let q = "action=control&face=\{target}&datum=\{datum}&rule=TotalRunout&zone=0.05&row=0"
  revision(d, q)
  assert_true(book.view().controls[0].rule is TotalRunout)
  revision(d, "action=discard")
  assert_true(book.view().controls[0].rule is CircularRunout)
  revision(d, "action=drop-control&row=1")
  revision(d, "action=apply")
  assert_eq(book.current.pages(), 3)
  revision(d, "action=undo")
  assert_eq(book.current.pages(), 4)
}
