///|
test "independent open sheets keep choices through edits, undo and document reload" {
  let d = Desk::open(sample())
  let saved = d.model.source
  revision(d, "action=demo-pair")
  guard d.study is Some(s) else { fail("No sheet document") }
  let fixture = read_source(
    @fs.read_file_to_string("fixtures/kernel/crossing.sheet-pair.json"),
  )
  assert_eq(Json(s.source), fixture)
  revision(d, "action=keep&sheet=a&index=0")
  revision(d, "action=keep&sheet=b&index=1")
  let first = s.source
  let area = s.division.first[0].area_mm2
  revision(d, "action=offset&sheet=b&dx=0.5&dy=0&dz=0")
  assert_true((area - s.division.first[0].area_mm2).abs() > 1)
  revision(d, "action=adjust&net=0&sheet=a&u=2&v=2&dx=0&dy=0&dz=0.4")
  assert_true(first.first != s.source.first && first.second != s.source.second)
  assert_true(
    first.keep_first == s.source.keep_first &&
    first.keep_second == s.source.keep_second,
  )
  let both = Json(s.source)
  let copy = Desk::open(read_source(both.stringify()))
  guard copy.study is Some(reopened) else { fail("Lost pair") }
  for second in [false, true] {
    guard reopened.source.selected(reopened.division, second) is Some(piece) else {
      fail("Lost selection")
    }
    assert_true(piece.face().area_mm2 > 0)
  }
  revision(d, "action=undo")
  assert_true(s.source.first == first.first)
  revision(d, "action=redo")
  assert_eq(Json(s.source), both)
  let version = d.version
  for
    bad in [
      "offset&sheet=b&dx=100&dy=0&dz=0", "keep&sheet=a&index=-1", "adjust&sheet=b&net=0&u=0&v=1&dx=0&dy=0&dz=1",
    ] {
    assert_true(
      try {
        revision(d, "action=" + bad)
        false
      } catch {
        _ => true
      },
    )
    assert_eq(Json(s.source), both)
    assert_eq(d.version, version)
  }
  let page = copy.page(None)
  assert_true(page.contains("/a.sheet.json") && page.contains("/b.sheet.json"))
  assert_false(page.contains("<script"))
  revision(d, "action=language")
  assert_true(d.page(None).contains("公共交线"))
  revision(d, "action=close")
  assert_eq(d.model.source, saved)
  assert_true(d.undo.is_empty())
  revision(copy, "action=solid&sheet=a&distance=0.25&tol=0.001")
  assert_true(copy.study is None)
  assert_true(
    copy.model.parts[0].shape
    is ["Freeform", ["SheetSkin", ["Divide", _, _, false, _], _, _]],
  )
  round_trip_volume(copy, copy.model.parts[0].volume)
}

///|
test "existing net inputs retain world placement and a missing key requires explicit reselection" {
  let pair = crossing_example()
  guard pair.first is Net(a) && pair.second is Net(b) else {
    fail("Missing supports")
  }
  let doc = scene_of(
    [
      part("panel", "alloy", 12, [
        "Feature",
        "roof",
        ["SplinePad", Json(a.placed(@solid.translation(@solid.v(10, 10, 5))))],
      ]),
      part(
        "wall",
        "alloy",
        35,
        moved(10, 10, 5, ["Freeform", ["NormalSkin", Json(b), 0.25, 0.001]]),
      ),
    ],
    analytic=true,
  )
  let d = Desk::open(doc)
  assert_true(d.page(None).contains("value='divide'"))
  revision(d, "action=divide&first=0&second=1")
  guard d.study is Some(s) else { fail("No study") }
  assert_true(s.division.seams.all(e => e.edge.at(0.5).x >= 11.0 - 1.0e-7))
  revision(d, "action=keep&sheet=a&index=0")
  let draft = { ..s.source, first: Swap(s.source.first), }
  s.apply(draft)
  assert_true(s.source.selected(s.division, false) is None)
  assert_true(d.page(None).contains("Pick again"))
  assert_true(
    try {
      revision(d, "action=solid&sheet=a&distance=0.1&tol=0.01")
      false
    } catch {
      _ => true
    },
  )
  revision(d, "action=keep&sheet=a&index=1")
  assert_true(s.source.selected(s.division, false) is Some(_))
}
