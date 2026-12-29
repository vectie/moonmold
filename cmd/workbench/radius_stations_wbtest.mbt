///|
test "an edge station travels from the configuration into the editable round and back" {
  let d = sizes_demo("radius-stations")
  guard d.sizes is Some(s) else { fail("Missing radius table") }
  let original = s.grid.source
  assert_true(size_rows(s.grid).all(row => row is { "ok": true, .. }))
  let first = s.selected().unwrap()
  revision(d, "action=sizes&show=1")
  let four = s.selected().unwrap()
  assert_true(d.page(None).contains("name=pos0-1"))
  revision(d, "action=sizes&station=drop-0-1")
  assert_eq(s.selected(), Some(first))
  revision(d, "action=sizes&station=add-0&at0=0.25&newr0=0.18")
  assert_eq(s.grid.source, original)
  assert_eq(s.selected(), Some(four))
  let opened = Desk::open(four)
  let f = opened.model.parts[0].rounds[0].step
  assert_eq(f.stations(), [(0.0, 0.12), (0.25, 0.18), (0.5, 0.25), (1, 0.16)])
  let panel = opened.page(None)
  assert_true(panel.contains("name='rad3'"))
  assert_true(
    panel.contains("Peak sample · 0.25 mm") &&
    panel.contains("t 0.25 · R 0.18 mm"),
  )
  assert_false(panel.contains("<script"))
  let direct = Desk::open(first)
  revision(
    direct, "band=0&radius=0.12&middle=0.25&end=0.16&station=add-0&at0=0.25&newr0=0.18",
  )
  assert_eq(direct.model.source, four)
  revision(d, "action=sizes&station=move-0-1&pos0-1=0.3&n1=0.19")
  revision(opened, "band=0&station=move-0-1&pos0-1=0.3&rad1=0.19")
  assert_eq(s.selected(), Some(opened.model.source))
  assert_eq(opened.model.parts[0].rounds[0].step.stations()[1], (0.3, 0.19))
  round_trip_volume(opened, opened.model.parts[0].volume)
  revision(opened, "action=undo")
  assert_eq(opened.model.source, four)
  revision(d, "action=undo")
  assert_eq(s.grid.source, original)
  revision(d, "action=redo")
  revision(opened, "action=redo")
  assert_eq(s.selected(), Some(opened.model.source))
  revision(opened, "action=language")
  assert_true(opened.page(None).contains("半径控制点"))
  revision(opened, "band=0&station=drop-0-1")
  assert_eq(opened.model.parts[0].rounds[0].step.stations(), [
    (0.0, 0.12),
    (0.5, 0.25),
    (1, 0.16),
  ])
}

///|
test "an inserted natural cubic sample preserves volume and coexists with a pending width" {
  let d = sizes_demo("handle")
  guard d.sizes is Some(s) else { fail("Missing size table") }
  revision(d, "action=sizes&show=1")
  let before = s.grid.source
  let version = d.version
  for
    bad in [
      "add-1&at1=0.5&newr1=1", "add-1&at1=0&newr1=3", "add-1&at1=0.6&newr1=0", "drop-1-2",
      "move-1-0&pos1-0=0.1", "move-1-1&pos1-1=1", "drop-0-1",
    ] {
    assert_true(
      try {
        revision(d, "action=sizes&n0=28&station=" + bad)
        false
      } catch {
        _ => true
      },
    )
    assert_eq(s.grid.source, before)
    assert_eq(d.version, version)
  }
  // Natural spline for radii 1,3,1 at t=0.25 gives 1 + 3/2 - 1/8.
  revision(d, "action=sizes&n0=28&n2=3&station=add-1&at1=0.25&newr1=2.375")
  let v = 28.0 * 16 * 10 - 10 * (1 - @math.PI / 4) * 381 / 70
  guard size_rows(s.grid)[1]
    is {
      "ok": true,
      "parts": [{ "properties": { "volume_mm3": Number(a, ..), .. }, .. }],
      ..
    } else {
    fail("Missing volume")
  }
  assert_true((v - a).abs() < 1.0e-7)
  let valid = s.grid.source
  revision(d, "action=sizes&station=add-1&at1=0.75&newr1=50")
  assert_eq(s.selected(), None)
  assert_true(size_rows(s.grid)[0] is { "ok": true, .. })
  revision(d, "action=sizes&station=drop-1-3")
  assert_eq(s.grid.source, valid)
  assert_true(s.selected() is Some(_))
}

///|
test "repair an open four-station band onto a closed rim without dropping its witness or law" {
  let table = sizes_demo("radius-stations")
  revision(table, "action=sizes&show=1")
  let d = Desk::open(table.sizes.unwrap().selected().unwrap())
  revision(d, "action=radius&rad3=0.12")
  let saved = d.model.source
  let points = d.model.parts[0].rounds[0].step.stations()
  guard @json.parse(saved.stringify()) is Object(root) &&
    root.get("objects") is Some([Object(item)]) &&
    item.get("shape") is Some(["Finish", name, key, op, ["Cut", base, _]]) else {
    fail("Expected an open roll")
  }
  item["shape"] = ["Finish", name, key, op, base]
  d.edit({
    "action": "source",
    "version": d.version.to_string(),
    "text": Json::object(root).stringify(),
  })
  assert_true(d.page(None).contains("R 0.18 @ 0.25"))
  revision(d, "action=preview-rim&rim=0")
  assert_eq(d.model.source, saved)
  revision(d, "action=accept-rim")
  let step = d.model.parts[0].rounds[0].step
  assert_eq(step.stations(), points)
  assert_true(step.key is { "occurrence": "part", "witness": _, .. })
  let closed = d.model.source
  assert_true(
    try {
      revision(d, "action=radius&rad3=0.16")
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.model.source, closed)
  revision(d, "action=undo")
  assert_eq(d.model.source, saved)
}
