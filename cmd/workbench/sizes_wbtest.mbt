///|
fn sizes_demo(name : String) -> Desk raise {
  Desk::open(
    read_source(
      @fs.read_file_to_string(
        "fixtures/kernel/" + name + ".configurations.json",
      ),
    ),
  )
}

///|
test "review every failed row and repair radius stations and bore together" {
  let d = sizes_demo("corner")
  guard d.sizes is Some(s) else { fail("No size table") }
  let before = s.grid.source
  let page = d.page(None)
  assert_true(
    page.contains("2 to review") &&
    page.contains("require equal radii") &&
    page.contains("radius reaches hole"),
  )
  assert_false(page.contains("<script"))
  revision(d, "action=sizes&show=2")
  assert_true(s.selected() is None)
  assert_false(d.page(None).contains("/model.step"))
  assert_true(
    try {
      ignore(d.viewport())
      false
    } catch {
      _ => true
    },
  )
  revision(d, "action=sizes&n2=1&n3=2.5&n4=1&n5=6")
  assert_true(d.page(None).contains("7 of 7 built"))
  guard s.selected() is Some(scene) else { fail("No repaired model") }
  assert_true(@scene.step_text(scene.stringify()).contains("ISO-10303-21"))
  assert_true(d.viewport().png().length() > 100)
  let saved = s.grid.source
  revision(d, "action=undo")
  assert_eq(s.grid.source, before)
  assert_true(s.selected() is None)
  revision(d, "action=redo")
  assert_eq(s.grid.source, saved)
  let copy = Desk::open(saved)
  guard copy.sizes is Some(reopened) else { fail("No saved table") }
  assert_eq(reopened.grid.report, s.grid.report)
  revision(d, "action=language")
  assert_true(d.page(None).contains("7 / 7 已生成"))
}

///|
test "linked rails follow a shared height across two sizes and retain the guide source" {
  let d = sizes_demo("linked-handle")
  guard d.sizes is Some(s) else { fail("Missing assembly table") }
  let before = s.grid.source
  assert_true(d.page(None).contains("plate/move/base"))
  let version = d.version
  for bad in ["link1=on", "fill=90", "show=99", "n0=NaN"] {
    assert_true(
      try {
        revision(d, "action=sizes&" + bad)
        false
      } catch {
        _ => true
      },
    )
    assert_eq(d.version, version)
    assert_eq(s.grid.source, before)
  }
  revision(d, "action=sizes&show=2&fill=95&link1=on&link2=on&n0=85&n1=0&n2=115")
  guard s.selected() is Some(model) &&
    model
    is {
      "schema": "vectie.moonmold.guided-assembly.v1",
      "links": Array(links),
      ..
    } else {
    fail("Lost guide links")
  }
  assert_eq(links.length(), 2)
  let rows = size_rows(s.grid)
  assert_true(
    rows[2] is { "parts": a, .. } && rows[3] is { "parts": b, .. } && a == b,
  )
  assert_true(
    rows[1]
    is {
      "parts": [_, { "properties": { "volume_mm3": Number(v, ..), .. }, .. }],
      ..
    } &&
    (v - 6800).abs() < 1.0e-6,
  )
  assert_true(
    rows[2]
    is {
      "parts": [_, { "properties": { "volume_mm3": Number(v, ..), .. }, .. }],
      ..
    } &&
    (v - 7600).abs() < 1.0e-6,
  )
  assert_true(d.viewport().png().length() > 100)
  ignore(@scene.import_step(@scene.step_text(model.stringify())))
  revision(d, "action=sizes&n1=0")
  assert_true(s.selected() is None)
  assert_true(size_rows(s.grid)[3] is { "ok": true, .. })
  revision(d, "action=undo")
  assert_true(s.selected() is Some(restored) && restored == model)
}

///|
test "change both spatial constraints across two sizes without shifting their addresses" {
  let d = sizes_demo("elbow")
  guard d.sizes is Some(s) else { fail("Missing spatial table") }
  revision(d, "action=sizes&fill=12&link0=on&link1=on&link2=on&link3=on")
  let rows = size_rows(s.grid)
  assert_true(
    rows[1] is { "scene": a, .. } && rows[2] is { "scene": b, .. } && a == b,
  )
  assert_true(
    s.grid.cells[2][0].field == "Path1" && s.grid.cells[2][1].field == "Path2",
  )
  assert_true(
    rows[1]
    is {
      "parts": [{ "properties": { "volume_mm3": Number(v, ..), .. }, .. }],
      ..
    } &&
    (v - 59.217626).abs() < 0.001,
  )
  revision(d, "action=close")
  assert_true(d.sizes is None)
}
