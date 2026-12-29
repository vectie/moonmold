///|
test "create and edit a returning band with the native form, replay, undo and retain a failed draft" {
  let json = read_source(
    @fs.read_file_to_string("fixtures/kernel/folded-band.sheet-pair.json"),
  )
  let d = Desk::open(json)
  guard d.study is Some(s) else { fail("Missing periodic pair") }
  let original = s.source
  assert_true(d.page(None).contains("Winding band"))
  assert_eq(s.division.first.length(), 2)
  revision(d, "action=unband&sheet=a")
  let bare = s.source
  guard bare.first is Turn(_, _, _, _) else { fail("Lost the sleeve") }
  let low = "0 0.1\n0.8 0.1\n0.8 0.2\n0.15 0.2\n0.15 0.3\n1 0.3"
  let top = "0.5 0.65\n1.3 0.65\n1.3 0.75\n0.65 0.75\n0.65 0.85\n1.5 0.85"
  fn band(a : String, b : String) -> Unit raise {
    d.edit({
      "version": d.version.to_string(),
      "action": "band",
      "sheet": "a",
      "lower": a,
      "upper": b,
    })
  }
  band(low, top)
  assert_eq(Json(s.source), Json(original))
  revision(d, "action=all&sheet=a")
  let selected = s.source
  assert_true((s.first.area_mm2 - 88 * @math.PI).abs() < 1.0e-5)
  let version = d.version
  for
    bad in [
      "0 1.02", "0 0.1\n0.8 0.3\n0.8 0.1\n0 0.3", "0 0.90", "0 0.4\n</textarea>",
    ] {
    assert_true(
      try {
        band(bad, top)
        false
      } catch {
        _ => true
      },
      msg=bad,
    )
    assert_eq(d.version, version)
    assert_eq(Json(s.source), Json(selected))
  }
  assert_true(
    d.page(Some("Enter turn and height per line")).contains("&lt;/textarea&gt;"),
  )
  band(low, "0.5 0.7\n1.3 0.7\n1.3 0.8\n0.65 0.8\n0.65 0.9\n1.5 0.9")
  assert_true((s.first.area_mm2 - 96 * @math.PI).abs() < 1.0e-5)
  let edited = Json(s.source)
  revision(d, "action=undo")
  assert_eq(Json(s.source), Json(selected))
  revision(d, "action=redo")
  assert_eq(Json(s.source), edited)
  let next = Desk::open(edited)
  revision(next, "action=language")
  assert_true(next.page(None).contains("环带边界"))
  revision(next, "action=solid&sheet=a&distance=0.25&tol=0.001")
  let actual = next.model.parts[0].volume
  assert_true((actual - 96 * @math.PI * 0.25 * 1.0125).abs() < 0.05)
  round_trip_volume(next, actual)
}

///|
test "retain knot spacing when sewing a V seam across an elliptic band" {
  let d = Desk::open(
    read_source(
      @fs.read_file_to_string("fixtures/kernel/elliptic-band.sheet-pair.json"),
    ),
  )
  guard d.study is Some(s) else { fail("Missing elliptic pair") }
  revision(d, "action=all&sheet=b")
  assert_true((s.second.area_mm2 - 237.959255331704).abs() < 1.0e-6)
  d.edit({
    "version": d.version.to_string(),
    "action": "band",
    "sheet": "b",
    "lower": "0.5 0.3\n1.3 0.3\n1.3 0.2\n0.65 0.2\n0.65 0.1\n1.5 0.1",
    "upper": "0 0.9\n0.8 0.9\n0.8 0.8\n0.15 0.8\n0.15 0.7\n1 0.7",
  })
  assert_true((s.second.area_mm2 - 259.719263723103).abs() < 1.0e-6)
  revision(d, "action=solid&sheet=b&distance=0.25&tol=0.001")
  let volume = d.model.parts[0].volume
  assert_true(volume > 0)
  round_trip_volume(d, volume)
}
