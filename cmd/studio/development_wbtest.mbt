///|
test "recognize a returned single bend and compare developed length" {
  let s = Studio::new(blank(), 800, 600)
  let r = Stock::Fold(56, 18, 26, 2, 90, 3, 0.4, false, false)
  let d = rebuild(s.design.timeline.add("fold", Formed(r)), None)
  let (p, report) = d.flat_review("fold", 0.2)
  assert_true(p.svg().contains("B1") && p.dxf().contains("B1"))
  guard report is { "length_mm": Number(length, ..), "authored": true, .. } else {
    fail("development")
  }
  let read = from_step(d.exchange_step(), 800, 600).design
  let (_, inferred) = read.flat_review(read.parts[0].id, 0.4)
  assert_true(
    inferred is { "length_mm": Number(result, ..), "authored": false, .. } &&
    (result - length).abs() < 1.0e-5,
  )
  assert_true(
    try {
      ignore(paired().design.flat_review("base", 0.4))
      false
    } catch {
      _ => true
    },
  )
  if @env.get_env_var("MOONMOLD_FLAT_EVIDENCE") is Some(dir) {
    d.flat_files("fold", 0.4, dir + "/fold")
  }
}

///|
test "attach a section, detail, tolerance and grouped table to model references" {
  let s = paired()
  let d = s.design
  let top = d.reference(support(d, 0, "plate/top"))
  let bottom = d.reference(support(d, 0, "plate/bottom"))
  let leaf : Leaf = {
    title: "PLATE",
    part: None,
    views: [{ direction: 0, x: 80, y: 50, scale: 1, }],
    marks: [
      { view: 0, x: 220, y: 50, item: Section(top, 0.5), },
      { view: 0, x: 330, y: 50, item: Detail(top), },
      { view: 0, x: 80, y: 135, item: Control(top, Some(bottom), 0.0004), },
      { view: 0, x: 180, y: 175, item: ListParts, },
    ],
  }
  let sheet = leaf.layout(d, 1, 1, 1)
  assert_true(sheet.conflicts.is_empty())
  let svg = sheet.paper.svg()
  for label in ["CUT", "DETAIL", "PARALLEL", "0.0004", "QTY"] {
    assert_true(svg.contains(label))
  }
  assert_true(@scene.paper_pdf([sheet.paper]).contains("PDF"))
}
