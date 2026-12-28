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

///|
test "duplicate a repaired size and suppress and restore its finish independently" {
  let d = sizes_demo("corner")
  guard d.sizes is Some(s) else { fail("Missing sizes") }
  let source = s.grid.source
  let page = d.page(None)
  assert_true(page.contains("Duplicate") && page.contains("Suppress"))
  revision(d, "action=sizes&show=3")
  let version = d.version
  for id in ["", "base", "bad%20name"] {
    assert_true(
      try {
        revision(d, "action=sizes&structure=copy&variant=\{id}&n5=6")
        false
      } catch {
        _ => true
      },
    )
    assert_eq(s.grid.source, source)
    assert_eq(d.version, version)
  }
  revision(d, "action=sizes&structure=copy&variant=spare&n5=6")
  assert_eq(s.active, 7)
  let rows = size_rows(s.grid)
  guard rows[3] is { "scene": a, .. } &&
    rows[7] is { "scene": b, "id": "spare", .. } else {
    fail("No copied row")
  }
  assert_eq(a, b)
  let copied = s.grid.source
  revision(d, "action=undo")
  assert_eq(s.grid.source, source)
  assert_eq(s.active, 3)
  assert_true(s.selected() is None)
  revision(d, "action=redo")
  guard s.grid.tools.features.search_by(f => f == ("plate", "along")) is Some(k) else {
    fail("No finish")
  }
  revision(d, "action=sizes&structure=suppress&feature=\{k}")
  assert_true(s.selected() is Some(c) && c != a)
  assert_true(size_rows(s.grid)[3] is { "scene": other, .. } && other == a)
  assert_true(d.page(None).contains("Restore"))
  let saved = s.grid.source
  let copy = Desk::open(saved)
  guard copy.sizes is Some(r) else { fail("Missing saved table") }
  assert_eq(r.grid.report, s.grid.report)
  revision(d, "action=sizes&structure=restore&suppressed=\{k}")
  assert_eq(s.grid.source, copied)
  revision(d, "action=undo")
  assert_eq(s.grid.source, saved)
}

///|
test "release and recreate both oriented guides across the table schema boundary" {
  let d = sizes_demo("linked-handle")
  guard d.sizes is Some(s) else { fail("Missing guide table") }
  let before = s.grid.source
  let report = s.grid.report
  let links = s.grid.tools.links
  assert_eq(links.length(), 2)
  assert_true(d.page(None).contains("base/bottom"))
  assert_true(d.page(None).contains("name=release value='1'"))
  revision(d, "action=sizes&release=0")
  let once = s.grid.source
  assert_eq(s.grid.tools.links.length(), 1)
  revision(d, "action=sizes&release=0")
  assert_true(
    s.grid.source is { "schema": "vectie.moonmold.configurations.v1", .. },
  )
  assert_true(s.grid.tools.links.is_empty())
  for i, (object, feature, n, edge, start) in links {
    guard s.grid.tools.guides.search_by(g => g == (object, feature, n))
      is Some(k) &&
      s.grid.tools.edges.search_by(e => e == (edge, start)) is Some(j) else {
      fail("Missing directed rail")
    }
    if i == 1 {
      let prior = s.grid.source
      let version = d.version
      guard s.grid.tools.edges.search_by(e => e.0 == edge && e.1 != start)
        is Some(wrong) else {
        fail("Missing other direction")
      }
      for bad in [wrong, 999] {
        assert_true(
          try {
            revision(
              d,
              "action=sizes&structure=bind&guide=\{k}&driver=\{bad}&n1=95",
            )
            false
          } catch {
            _ => true
          },
        )
        assert_eq(s.grid.source, prior)
        assert_eq(d.version, version)
      }
    }
    revision(d, "action=sizes&structure=bind&guide=\{k}&driver=\{j}")
  }
  assert_eq(s.grid.source, before)
  assert_eq(s.grid.report, report)
  revision(d, "action=language")
  assert_true(d.page(None).contains("绑定到所有配置"))
  for _ in 0..<3 {
    revision(d, "action=undo")
  }
  assert_eq(s.grid.source, once)
}

///|
test "a new producer starts with its authored law and reset removes the whole law" {
  let d = sizes_demo("corner")
  guard d.sizes is Some(s) else { fail("No sizes") }
  let before = s.grid.source
  let model = s.selected()
  let options = s.grid.parameters(0, reset=false)
  guard options.search_by(p => p.2 == "along" && p.3 == "RadiusProfile")
    is Some(i) else {
    fail("Missing radius")
  }
  let k = options[i].0
  revision(d, "action=sizes&structure=add&parameter=\{k}")
  assert_eq(s.selected(), model)
  assert_eq(s.grid.cells[0].length(), 3)
  assert_eq(s.grid.cells[0][1].station, Some(0.5))
  assert_false(s.grid.parameters(0, reset=false).any(p => p.0 == k))
  let version = d.version
  assert_true(
    try {
      revision(d, "action=sizes&structure=add&parameter=\{k}")
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.version, version)
  revision(d, "action=sizes&n1=2.5")
  assert_true(s.selected() is Some(_) && s.selected() != model)
  revision(d, "action=sizes&structure=reset&override=0")
  assert_eq(s.grid.source, before)
  assert_eq(s.selected(), model)
  revision(d, "action=undo")
  assert_eq(s.grid.cells[0][1].value, Some(2.5))
}
