///|
test "through loft follows a section edit, a guide and a new nonuniform station" {
  let d = Desk::open(sample())
  revision(
    d, "action=newloft&profile=rectangle&count=3&width=10&depth=8&height=12&top=100&shift=0",
  )
  round_trip_volume(d, 960)
  revision(d, "action=locate&u=2&v=2")
  revision(d, "action=contour&cx=5&cy=4&cz=6&sx=120&sy=100&angle=0")
  // A unit quintic displacement integrates to half its support.
  // The middle section adds 2 mm of width across the full depth.
  round_trip_volume(d, 1056)
  revision(d, "action=undo")
  revision(d, "action=locate&u=1&v=2")
  revision(d, "action=guide&gx=12&gy=0&gz=3")
  // Only the front right rail moves. Its triangular strip adds
  // 8 * 2 / 2 times the half-support integral 6 / 2.
  round_trip_volume(d, 984)
  let bent = d.model.source
  revision(d, "action=station&station=0.25")
  round_trip_volume(d, 984)
  guard d.surface() is Some(e) && e.grid is Sections(s) else {
    fail("Lost loft")
  }
  assert_true(d.selected_point(e) == (1, 1))
  assert_true(s.ts == [0.0, 0.25, 0.5, 1])
  assert_true(e.grid.point(1, 1).sub(@solid.v(12, 0, 3)).length() < 1.0e-9)
  let saved = d.model.source
  for
    op in [
      "action=station&station=0.25", "action=station&station=1", "action=contour&cx=5&cy=4&cz=6&sx=0&sy=100&angle=0",
    ] {
    let n = d.version
    let refused = try {
      revision(d, op)
      false
    } catch {
      _ => true
    }
    assert_true(refused && n == d.version && saved == d.model.source)
  }
  revision(d, "action=undo")
  assert_eq(d.model.source, bent)
  revision(d, "action=redo")
  assert_eq(d.model.source, saved)
}

///|
test "rational loft starts from closed conics and preserves them through insertion" {
  let d = Desk::open(sample())
  revision(
    d, "action=newloft&profile=ellipse&count=3&width=10&depth=8&height=12&top=50&shift=3",
  )
  let expected = 20.0 * 3.141592653589793 * 12 * (1.0 + 0.5 + 0.25) / 3
  round_trip_volume(d, expected)
  revision(d, "action=station&station=0.375")
  round_trip_volume(d, expected)
  guard d.surface() is Some(e) && e.grid is Sections(s) else {
    fail("Missing closed ellipses")
  }
  assert_eq(s.rows.length(), 4)
  assert_true(s.rows[0][0].poles[1].weight == 0.5.sqrt())
}

///|
test "a seam edit updates both sides and rejects a nonplanar end atomically" {
  let d = Desk::open(sample())
  revision(
    d, "action=newloft&profile=rectangle&count=3&width=10&depth=8&height=12&top=100&shift=0",
  )
  revision(d, "action=locate&u=2&v=2")
  revision(d, "action=point&px=12&py=0&pz=6")
  round_trip_volume(d, 1008)
  revision(d, "action=locate&u=1&v=1")
  let n = d.version
  let before = d.model.source
  assert_true(
    try {
      revision(d, "action=point&px=0&py=0&pz=1")
      false
    } catch {
      _ => true
    },
  )
  assert_true(n == d.version && before == d.model.source)
  revision(d, "action=language")
  let failure = d.page(Some("loft-1/loft: Nonplanar end section"))
  assert_true(failure.contains("loft-1/loft: 端面顶点必须共面"))
  let page = d.page(None)
  for
    text in [
      "弯曲导轨 1", "插入截面", "变换截面", "创建配置表",
    ] {
    assert_true(page.contains(text))
  }
  assert_false(page.contains("<script"))
  assert_true(page.contains("边线倒圆") && page.contains("class=pin"))
  revision(d, "action=handles")
  let edges = d.page(None)
  assert_false(edges.contains("边线倒圆") || edges.contains("class=pin"))
  assert_true(edges.contains("倒圆至端面"))
}

///|
test "bind a new transformed loft to another part and release without rewriting the scene" {
  let d = Desk::open(
    scene_of([part("plate", "alloy", 0x518290, ["Box", 30, 20, 12])]),
  )
  revision(
    d, "action=loft&profile=rectangle&count=3&width=10&depth=8&height=12&top=100&shift=0",
  )
  revision(d, "action=station&station=0.125")
  round_trip_volume(d, 960)
  let before = d.model.source
  revision(d, "action=table")
  guard d.sizes is Some(s) else { fail("Missing table") }
  let base = s.grid.source
  assert_eq(s.grid.tools.guides.length(), 4)
  guard s.grid.tools.edges.search_by(pair => {
      Json(pair.0).stringify().contains("/right") &&
      Json(pair.0).stringify().contains("/back") &&
      Json(pair.1).stringify().contains("/bottom")
    })
    is Some(j) else {
    fail("Missing vertical edge")
  }
  revision(d, "action=sizes&structure=bind&guide=0&driver=\{j}")
  assert_true(s.selected() is Some(scene) && scene != before)
  guard Desk::open(s.grid.source).sizes is Some(reopened) else {
    fail("Missing links")
  }
  assert_eq(reopened.grid.report, s.grid.report)
  revision(d, "action=sizes&release=0")
  assert_eq(s.grid.source, base)
  revision(d, "action=close")
  assert_eq(d.model.source, before)
}
