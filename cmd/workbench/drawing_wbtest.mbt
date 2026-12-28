///|
test "a deleted wall blocks delivery until a named replacement is previewed and applied" {
  let raw = read_source(
    @fs.read_file_to_string("fixtures/kernel/missing-detail.drawings.json"),
  )
  let d = Desk::open(raw)
  guard d.book is Some(book) else { fail("Missing drawing desk") }
  assert_eq(book.current.unresolved, ["part0"])
  assert_eq(book.current.pages(), 0)
  for
    path in [
      "/review.pdf", "/sheet-1.svg", "/drawings.json", "/drawing-plan.json",
    ] {
    assert_eq(book.file(path, 0), None)
  }
  assert_true(d.page(None).contains("panel/loop/drain/0"))
  revision(d, "action=language")
  let page = d.page(None)
  assert_true(page.contains("修复详图") && !page.contains("drawings.zip"))
  let body = book.current.bodies[0]
  let target = body.catalog("part").faces
    .search_by(k => k.owners == [["panel/loop/vent/0"]])
    .unwrap()
  revision(
    d,
    "action=preview&number=MM-CHART&revision=D&section=0.5&detail=f-\{target}",
  )
  assert_eq(book.view().pages(), 2)
  assert_eq(book.current.source, raw)
  assert_eq(book.file("/review.pdf", d.version), None)
  assert_true(
    book.file("/proof.svg?v=\{d.version}", d.version) is Some((_, svg)) &&
    svg.contains("REFERENCE"),
  )
  revision(d, "action=apply")
  let fixed = book.current.source
  assert_true(
    fixed
    is {
      "details": [
        { "reference": { "owners": [["panel/loop/vent/0"]], .. }, .. },
      ],
      ..
    },
  )
  let pdf = book.file("/review.pdf", d.version)
  assert_true(pdf is Some(("application/pdf", data)) && data.has_prefix("%PDF"))
  assert_true(book.bundle().length() > 1024)
  revision(
    d, "action=preview&number=MM-CHART&revision=E&section=0.3&detail=auto",
  )
  assert_true(book.view().source is { "details": [], .. })
  assert_eq(book.file("/review.pdf", d.version), pdf)
  revision(d, "action=discard")
  assert_eq(book.current.source, fixed)
  revision(d, "action=undo")
  assert_eq(book.current.source, raw)
  revision(d, "action=redo")
  assert_eq(book.current.source, fixed)
  let version = d.version
  assert_true(
    try {
      revision(d, "action=preview&number=MM&revision=NO&section=0&detail=auto")
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.version, version)
  assert_eq(book.view().source, fixed)
}

///|
test "size revisions keep both live guide links and the previous sheets until accepted" {
  let d = sizes_demo("linked-handle")
  revision(d, "action=drawings")
  guard d.book is Some(book) else { fail("Missing linked drawing") }
  let before = book.current.source
  assert_true(
    before
    is {
      "schema": "vectie.moonmold.drawing-plan.v2",
      "scene": { "links": [_, _], .. },
      ..
    },
  )
  assert_true(book.current.pages() >= 3)
  revision(d, "action=close")
  revision(d, "action=sizes&show=2&n1=95")
  revision(d, "action=drawings")
  assert_true(
    book.draft is Some(next) &&
    next.source != before &&
    next.source is { "scene": { "links": [_, _], .. }, .. },
  )
  assert_eq(book.current.source, before)
  revision(d, "action=apply")
  revision(d, "action=paper&page=2")
  assert_true(
    book.file("/sheet-3.dxf", d.version) is Some(("application/dxf", _)),
  )
  revision(d, "action=close")
  revision(d, "action=sizes&n1=0")
  assert_true(
    try {
      revision(d, "action=drawings")
      false
    } catch {
      _ => true
    },
  )
  assert_false(book.active)
}

///|
test "a custom section follows linked sizes and can return to the original Y plan" {
  let d = sizes_demo("linked-handle")
  revision(d, "action=drawings")
  guard d.book is Some(book) else { fail("Missing drawing") }
  let before = book.current.source
  let base = "action=preview&number=MM-001&revision=A&section=0.5&detail=keep"
  let zero = try {
    revision(d, base + "&nx=0&ny=0&nz=0")
    false
  } catch {
    _ => true
  }
  assert_true(zero && book.draft is None)
  revision(d, base + "&nx=1&ny=0&nz=1")
  let proof = book.view()
  assert_true(
    proof.source
    is {
      "schema": "vectie.moonmold.drawing-plan.v3",
      "scene": { "links": [_, _], .. },
      ..
    },
  )
  assert_true(d.page(None).contains("Plane offset"))
  revision(d, "action=apply")
  revision(d, base + "&nx=0&ny=1&nz=0")
  assert_eq(book.view().source, before)
  revision(d, "action=discard")
  revision(d, "action=close")
  revision(d, "action=sizes&show=2&n1=95")
  revision(d, "action=drawings")
  assert_true(
    book.view().source
    is {
      "section_normal": { "x": 1, "y": 0, "z": 1, .. },
      "scene": { "links": [_, _], .. },
      ..
    },
  )
  assert_true(book.view().report != proof.report)
}
