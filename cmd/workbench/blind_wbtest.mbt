///|
test "blind openings preserve the source, exact volume and floor across revisions" {
  for op in ["newloft", "newsweep", "newsweep&driver=sketch"] {
    let d = hollow_blank(op)
    revision(d, "action=station&station=0.375")
    let through = d.model.source
    revision(d, "action=limit&side=start&station=0.25")
    let first = d.model.source
    round_trip_volume(d, 3768)
    assert_true(d.page(None).contains("From start · t = 0.25"))
    revision(d, "action=limit&side=end&station=0.25")
    round_trip_volume(d, 3624)
    revision(d, "action=undo")
    assert_eq(d.model.source, first)
    revision(d, "action=branch&branch=1")
    revision(d, "action=limit&side=through")
    assert_eq(d.model.source, through)
    round_trip_volume(d, 3552)
    let v = d.version
    for
      query in [
        "start&station=0", "end&station=1", "start&station=-0.2", "x&station=0.1",
      ] {
      assert_true(
        try {
          revision(d, "action=limit&side=" + query)
          false
        } catch {
          _ => true
        },
      )
      assert_true(d.version == v && d.model.source == through)
    }
  }
}

///|
test "a twisted blind passage keeps its stop when the underlying profile changes" {
  let d = station_example("offset-passage")
  revision(d, "action=branch&branch=1")
  let v = d.model.parts[0].volume
  revision(d, "action=limit&side=start&station=0.375")
  let cut = d.model.parts[0]
  assert_true(cut.volume > v)
  guard section_set(d).sweep is Some(route) else { fail("Missing spine") }
  let jet = route.path.at(0.375)
  for w in cut.surfaces[1].walls {
    for pole in w.iso(0.375).poles {
      assert_true(
        pole.point.sub(jet.point).dot(jet.tangent.unit()).abs() < 1.0e-8,
      )
    }
  }
  round_trip_volume(d, cut.volume)
  let fresh = Desk::open(read_source(d.model.source.stringify()))
  revision(fresh, "action=language")
  revision(fresh, "action=branch&branch=1")
  assert_true(fresh.page(None).contains("首端开口"))
  revision(fresh, "action=locate&u=3&v=1")
  assert_true(fresh.page(None).contains("当前截面位于孔底之外"))
  revision(fresh, "action=locate&u=1&v=1")
  revision(fresh, "action=contour&cx=0&cy=0&sx=90&sy=90&angle=0")
  assert_true(
    section_set(fresh).stop is Some({ from_start: true, station: 0.375, }),
  )
  assert_true(fresh.model.parts[0].surfaces[0].walls == cut.surfaces[0].walls)
  assert_true(fresh.model.parts[0].volume > cut.volume)
}

///|
test "a floor size drives a single passage and a failing row leaves the source intact" {
  let d = hollow_blank("newloft")
  revision(d, "action=limit&side=end&station=0.25")
  let source = d.model.source
  revision(d, "action=table")
  guard d.sizes is Some(grid) else { fail("Missing table") }
  let options = grid.grid.parameters(0, reset=false)
  guard options.search_by(p => p.2 == "loft:bore1" && p.3 == "Floor") is Some(i) else {
    fail("Missing floor station")
  }
  revision(d, "action=sizes&structure=add&parameter=\{options[i].0}")
  revision(d, "action=sizes&n0=0.75")
  guard grid.selected() is Some(row) else { fail("Missing size") }
  round_trip_volume(Desk::open(row), 3768)
  revision(d, "action=sizes&n0=1")
  assert_true(grid.selected() is None)
  revision(d, "action=language")
  assert_true(d.page(None).contains("小于 1 的孔底位置"))
  assert_eq(d.model.source, source)
}
