///|
test "draw a spiral from the original sleeve, revise, reject contact, reopen and exchange" {
  let json = read_source(
    @fs.read_file_to_string("fixtures/kernel/spiral.sheet-pair.json"),
  )
  let d = Desk::open(json)
  guard d.study is Some(s) else { fail("Missing sector") }
  let input = s.source
  let text = "-0.125 0.1\n0.125 0.1\n2.125 0.9\n1.875 0.9"
  fn outline(raw : String) -> Unit raise {
    d.edit({
      "version": d.version.to_string(),
      "action": "sector",
      "sheet": "a",
      "outline": raw,
    })
  }
  assert_true(d.page(None).contains("Wrapped outline"))
  revision(d, "action=unband&sheet=a")
  guard s.source.first is Turn(_, _, _, _) else { fail("Lost support") }
  outline(text)
  assert_eq(Json(s.source), Json(input))
  revision(d, "action=all&sheet=a")
  let selected = s.source
  let before = d.version
  assert_true((s.first.area_mm2 - 32.0 * @math.PI).abs() < 1.0e-5)
  for
    bad in ["0 0.2\n1 0.8", "0 0.1\n1 0.1\n3 0.9\n2 0.9", "0 0.1\n</textarea>"] {
    assert_true(
      try {
        outline(bad)
        false
      } catch {
        _ => true
      },
    )
    assert_eq(d.version, before)
    assert_eq(Json(s.source), Json(selected))
  }
  assert_true(
    d.page(Some("Enter turn and height per line")).contains("&lt;/textarea&gt;"),
  )
  outline("-0.25 0.1\n0.25 0.1\n2.25 0.9\n1.75 0.9")
  assert_true((s.first.area_mm2 - 64.0 * @math.PI).abs() < 1.0e-5)
  let wider = s.source
  revision(d, "action=undo")
  assert_eq(Json(s.source), Json(selected))
  revision(d, "action=redo")
  assert_eq(Json(s.source), Json(wider))
  outline("0.25 0.1\n0.5 0.1\n0.5 0.9\n0.25 0.9")
  assert_true(d.page(None).contains("Wrapped outline"))
  outline(text)
  revision(d, "action=all&sheet=a")
  let reopened = Desk::open(Json(s.source))
  revision(reopened, "action=language")
  assert_true(reopened.page(None).contains("绕面轮廓"))
  revision(reopened, "action=solid&sheet=a&distance=0.25&tol=0.001")
  let volume = reopened.model.parts[0].volume
  assert_true((volume - 32.0 * @math.PI * 0.253125).abs() < 0.05)
  round_trip_volume(reopened, volume)
}
