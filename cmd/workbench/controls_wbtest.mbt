///|
test "a blind floor carries editable controls and the through variant needs explicit repair" {
  let d = hollow_blank("newloft")
  revision(d, "action=limit&side=start&station=0.25")
  revision(d, "action=drawings")
  guard d.book is Some(book) else { fail("No drawing") }
  let body = book.current.bodies[0]
  let floor = body.faces
    .search_by(f => f.sources.contains("loft/passage/bore1/floor"))
    .unwrap()
  let start = body.faces
    .search_by(f => f.sources.contains("loft/start"))
    .unwrap()
  let wall = body.faces
    .search_by(f => f.sources.contains("loft/wall/0"))
    .unwrap()
  let add = "action=control&face=\{floor}&rule=Parallelism&datum=\{start}&zone=0.04"
  revision(d, add)
  assert_eq(book.view().pages(), 3)
  assert_eq(book.page, 2)
  let accepted = book.view().source
  let v = d.version
  for
    bad in [
      add,
      "action=control&rule=Parallelism&face=\{floor}&datum=\{wall}&zone=0.1",
      "action=control&rule=Flatness&face=\{floor}&zone=0",
    ] {
    assert_true(
      try {
        revision(d, bad)
        false
      } catch {
        _ => true
      },
    )
    assert_true(book.view().source == accepted && d.version == v)
  }
  revision(d, "action=apply")
  let saved = Desk::open(read_source(accepted.stringify()))
  assert_true(saved.page(None).contains("Parallelism"))
  revision(d, "action=control&row=0&face=\{floor}&rule=Flatness&zone=0.02")
  revision(d, "action=discard")
  assert_eq(book.view().source, accepted)
  revision(d, "action=close")
  revision(d, "action=branch&branch=1")
  revision(d, "action=limit&side=start&station=0.6")
  revision(d, "action=drawings")
  assert_eq(book.view().pages(), 3)
  revision(d, "action=apply")
  revision(d, "action=close")
  revision(d, "action=branch&branch=1")
  revision(d, "action=limit&side=through")
  revision(d, "action=drawings")
  assert_eq(book.view().control_issues.get(0), Some("target"))
  revision(d, "action=language")
  assert_true(d.page(None).contains("几何公差需要修复"))
  let stale = Desk::open(book.view().source)
  guard stale.book is Some(repair) else { fail("Missing repair") }
  assert_eq(repair.file("/review.pdf", stale.version), None)
  revision(stale, "action=drop-control&row=0")
  assert_eq(repair.view().pages(), 2)
  revision(stale, "action=apply")
  revision(stale, "action=undo")
  assert_eq(repair.view().pages(), 0)
  revision(stale, "action=control&row=0&face=\{wall}&rule=Flatness&zone=0.03")
  assert_eq(repair.view().pages(), 3)
  revision(
    stale, "action=preview&number=MM-REPAIRED&revision=B&detail=keep&section=0.5&visibility=mesh&section_method=mesh",
  )
  assert_true(
    repair.view().source
    is { "schema": "vectie.moonmold.drawing-plan.v7", "controls": [_], .. },
  )
  revision(stale, "action=apply")
  assert_true(repair.bundle().length() > 1000)
}

///|
test "the actual spline floor angle becomes a fixed requirement only on explicit preview" {
  let d = station_example("blind-passage")
  revision(d, "action=drawings")
  guard d.book is Some(book) else { fail("No drawing") }
  let faces = book.current.bodies[0].faces
  let a = faces
    .search_by(f => f.sources.contains("sweep/passage/bore1/floor"))
    .unwrap()
  let b = faces.search_by(f => f.sources.contains("sweep/start")).unwrap()
  let q = "action=control&face=\{a}&datum=\{b}&zone=0.08&rule=Angularity&angle="
  revision(d, q)
  guard book.view().controls[0].rule is Angularity(first) else {
    fail("Missing angle")
  }
  assert_true((first - 11.309932474020213).abs() < 1.0e-10)
  revision(d, "action=apply")
  let pdf = book.current.pdf()
  revision(d, "action=close")
  revision(d, "action=branch&branch=1")
  revision(d, "action=limit&side=start&station=0.625")
  revision(d, "action=drawings")
  assert_eq(book.view().pages(), 0)
  assert_true(d.page(None).contains("angle.svg"))
  assert_true(
    book.file("/angle.svg?v=\{d.version}", d.version) is Some((_, data)) &&
    data.contains("18.43494") &&
    data.contains("11.30993"),
  )
  assert_true(
    book.file("/review.pdf", d.version) == Some(("application/pdf", pdf)),
  )
  revision(d, q + "&row=0")
  guard book.view().controls[0].rule is Angularity(second) else {
    fail("Missing angle")
  }
  assert_true((second - 18.43494882292201).abs() < 1.0e-10)
  assert_true(book.file("/angle.svg?v=\{d.version}", d.version) is None)
  revision(d, "action=apply")
  assert_true(book.current.pdf() != pdf)
}

///|
test "one bore control spans the periodic seam without including the second bore" {
  let d = Desk::open(sample())
  revision(d, "action=drawings")
  guard d.book is Some(book) else { fail("No drawing") }
  let faces = book.view().bodies[0].faces
  let halves = faces
    .mapi((j, f) => (j, f.sources))
    .filter(pair => pair.1.any(k => k.has_prefix("left-bore/")))
  assert_eq(halves.length(), 2)
  let add = "action=control&rule=Cylindricity&zone=0.015&face="
  revision(d, add + halves[0].0.to_string())
  let v = d.version
  assert_true(
    try {
      revision(d, add + halves[1].0.to_string())
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.version, v)
  revision(d, "action=apply")
  revision(d, "action=close")
  revision(d, "action=apply&bore-0=10&bore-1=14&x=-5&y=10&z=3")
  revision(d, "action=drawings")
  guard book.view().report
    is Some(
      {
        "parts": [{ "controls": [{ "face_sources": Array(names), .. }], .. }],
        ..
      },
    ) else {
    fail("Lost bore control")
  }
  assert_eq(names.length(), 2)
  assert_true(names.all(n => n is String(s) && s.has_prefix("left-bore/")))
  let old = Desk::open(
    scene_of([
      part("plate", "alloy", 0x518290, [
        "Cut",
        ["Box", 90, 54, 12],
        [moved(15, 27, -1, ["Cylinder", 14, 14, 14, 64])],
      ]),
    ]),
  )
  let before = old.model.parts[0].volume
  revision(old, "action=apply&bore-0=10&x=0&y=0&z=0")
  assert_true(
    (old.model.parts[0].volume - before - 288 * @math.PI).abs() < 1.0e-6,
  )
}
