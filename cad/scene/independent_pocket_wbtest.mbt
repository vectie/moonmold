///|
// Pocket volumes are from the section integral in independent_sections_wbtest.
// Edit one control height, lose the solid at exact tangency, then restore it.
#cfg(target="native")
test "independent pocket replays through collapse and STEP readback" {
  let scene = decode_scene(
    @fs.read_file_to_string("fixtures/kernel/independent-pocket.scene.json"),
  )
  guard scene.objects[0].shape is Cut(base, [Feature(id, SplinePad(tool))]) else {
    fail("Expected a cut by a spline pad")
  }
  let mut prior = None
  let mut original = None
  for
    (h, volume) in [
      (0.2, 0.00006710401840829639),
      (0.19, 0.0000212805025550291),
      (8.0 / 45, 0.0),
      (0.24, 0.0004444118874938882),
      (0.2, 0.00006710401840829639),
    ] {
    let poles = tool.net.map(row => row.copy())
    let p = poles[3][3]
    poles[3][3] = { ..p, point: p.point.add(v(0, 0, 0.2 - h)), }
    let edited = Form::Feature(
      id,
      SplinePad(@nurbs.surface(tool.u, tool.v, poles)),
    )
    let form = Form::Cut(base, [edited])
    let live = compiled([form], prior)
    prior = Some(live)
    if volume == 0 {
      guard live.exact.values[live.exact.roots[0]] is Err(reason) else {
        fail("A point contact cannot retain the previous solid")
      }
      let message = try {
        ignore(live.surface(0, "pocket"))
        "Unexpected display fallback"
      } catch {
        err => detail(err)
      }
      assert_eq(message, reason)
      continue
    }
    let body = live.exact.boundary(0)
    body.validate()
    assert_true((body.properties().volume_mm3 - volume).abs() < 2.0e-11)
    if h == 0.2 {
      if original is Some(saved) {
        assert_eq(Json(body), saved)
      }
      original = Some(Json(body))
    }
    let read = decode_scene(import_step(exported([form])).stringify())
    assert_eq(read.objects.length(), 1)
    let back = boundary_for(read.objects[0].shape)
    back.validate()
    assert_eq(back.faces.length(), body.faces.length())
    assert_true((back.properties().volume_mm3 - volume).abs() < 2.0e-11)
  }
}
