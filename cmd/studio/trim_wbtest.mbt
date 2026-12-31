///|
test "a retained open region drives thickening after journal replay" {
  guard read_record("fixtures/kernel/crossing.sheet-pair.json")
    is { "first": x, "second": y, .. } else {
    fail("pair")
  }
  let a : @brep.Sheet = @json.from_json(x)
  let b : @brep.Sheet = @json.from_json(y)
  let key = a.divide(b).first[0].key
  let s = Studio::new(blank(), 800, 600)
  let edits : Array[RevisionEdit] = [
    Sheet(Load(a)),
    Sheet(Load(b)),
    Sheet(Retain(0, 1, [key])),
    Thicken("shell", 0, 0.25),
  ]
  let request : Json = {
    "schema": "vectie.moonmold.revision.v1",
    "edits": Json(edits),
  }
  let d = Studio::new(s.propose(request, true), 800, 600).design
  assert_true(d.parts[0].volume > 0 && !d.grid.is_empty())
  let returned = from_step(d.exchange_step(), 800, 600).design
  assert_true((returned.parts[0].volume - d.parts[0].volume).abs() < 1.0e-6)
}

///|
test "a sketch trim recomputes when the source sketch changes" {
  let s = path_session([0.0, 10.0].map(x => (v(x, 0, 0), v(x, 6, 0))))
  let a = s.station.unwrap()
  a.choices[0] = 4
  a.command(s, 1)
  a.command(s, 2)
  let t = s.design.timeline
  let i = t.sketches().length()
  fn rectangle(w : Double) -> Profile raise {
    empty_profile(XY).draw(Rectangle, [v(1, 1, 0), v(w, 5, 0)])
  }
  let q = rectangle(9)
  let key = q.solve(s.design).cells()[0].key
  let next = t.sketch(i, q)
  let cut = {
    ..next,
    sheets: Some(t.sheets.unwrap() + [SketchTrim(0, i, key)]),
  }
  let d = rebuild(cut.add("panel", Thicken(0, 1)), None)
  assert_true((d.parts[0].volume - 32).abs() < 1.0e-5)
  let e = rebuild(d.timeline.sketch(i, rectangle(7)), Some(d))
  assert_true((e.parts[0].volume - 24).abs() < 1.0e-5)
}
