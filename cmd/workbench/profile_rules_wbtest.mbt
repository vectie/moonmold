///|
fn driven_outline(op : String) -> Desk raise {
  let d = Desk::open(sample())
  section_start(d, op)
  lines(d, [(0, 0), (8, 0), (8, 4), (0, 4)])
  for i in [2, 1] {
    revision(d, "action=pickpole&edge=\{i}&pole=0")
    revision(d, "action=allow&axis=x")
  }
  revision(d, "action=relate&kind=vertical&b=3")
  revision(d, "action=pickpole&edge=0&pole=0")
  revision(d, "action=relate&kind=length&d=10")
  d
}

///|
test "a driven section survives source and STEP, row insertion, undo, and conflict" {
  for op in ["newloft", "newsweep", "newsweep&driver=sketch"] {
    let d = driven_outline(op)
    let v = d.version
    let before = d.model.source
    for
      bad in [
        "relate&kind=length&d=9", "dimension&rule=1&d=1", "divide&knot=0.5", "drop",
      ] {
      assert_true(
        try {
          revision(d, "action=" + bad)
          false
        } catch {
          _ => true
        },
      )
      assert_eq(d.version, v)
      assert_eq(d.model.source, before)
    }
    revision(d, "action=language")
    assert_true(d.page(None).contains("截面约束"))
    revision(d, "action=dimension&rule=2&d=11")
    revision(d, "action=undo")
    revision(d, "action=useprofile")
    round_trip_volume(d, 480)
    let fresh = Desk::open(d.model.source)
    revision(fresh, "action=station&station=0.375")
    guard fresh.surface() is Some({ grid: Sections(s), .. }) else {
      fail("Missing loft")
    }
    assert_true(!s.binding(1).active() && s.binding(2).rules.length() == 2)
    revision(fresh, "action=locate&u=3&v=1")
    revision(fresh, "action=editprofile")
    revision(fresh, "action=dimension&rule=2&d=12")
    revision(fresh, "action=useprofile")
    guard fresh.surface() is Some({ grid: Sections(a), .. }) else {
      fail("Missing edited loft")
    }
    assert_true((a.rows[2][2].poles[0].point.x - 12).abs() < 1.0e-8)
    assert_true((a.rows[1][2].poles[0].point.x - 10).abs() < 1.0e-8)
    revision(fresh, "action=undo")
    round_trip_volume(fresh, 480)
  }
}

///|
test "a size row replays section and path constraints without overwriting source" {
  for op in ["newloft", "newsweep&driver=sketch"] {
    let d = driven_outline(op)
    revision(d, "action=useprofile")
    let sweep = op != "newloft"
    if sweep {
      revision(d, "action=branch&branch=1")
      revision(d, "action=dimension&rule=2&d=14")
      round_trip_volume(d, 560)
    }
    let source = d.model.source
    revision(d, "action=table")
    guard d.sizes is Some(s) else { fail("Missing table") }
    let options = s.grid.parameters(0, reset=false)
    for
      name in ["Section 1 #2", "Section 0 #2"] +
      (if sweep { ["Path2"] } else { [] }) {
      guard options.search_by(p => p.3 == name) is Some(i) else {
        fail("Missing " + name)
      }
      revision(d, "action=sizes&structure=add&parameter=\{options[i].0}")
    }
    revision(
      d,
      if sweep {
        "action=sizes&n0=12&n1=12&n2=18"
      } else {
        "action=sizes&n0=12&n1=12"
      },
    )
    guard s.selected() is Some(row) else { fail("Missing size") }
    round_trip_volume(Desk::open(row), if sweep { 864 } else { 576 })
    assert_eq(d.model.source, source)
    revision(d, "action=sizes&n1=-1")
    assert_true(s.selected() is None)
    revision(d, "action=undo")
    assert_eq(s.selected(), Some(row))
  }
}

///|
test "change a semicircle to the minor arc and preserve rational material" {
  let d = Desk::open(sample())
  section_start(d, "newloft")
  lines(d, [(0, 0), (10, 0), (10, 4), (0, 4)])
  revision(d, "action=pickpole&edge=1&pole=0")
  revision(d, "action=arc&angle=180")
  revision(d, "action=allow&axis=rise")
  revision(d, "action=relate&kind=radius&d=2.5")
  assert_true(
    try {
      revision(d, "action=dimension&rule=1&d=1")
      false
    } catch {
      _ => true
    },
  )
  revision(d, "action=useprofile")
  round_trip_volume(d, 12.0 * (40 + 6.25 * @math.atan2(2, 1.5) - 3))
  revision(d, "action=editprofile")
  revision(d, "action=pickpole&edge=1&pole=0")
  revision(d, "action=unrelate&rule=1")
  revision(d, "action=allow&axis=rise")
  revision(d, "action=useprofile")
  guard d.surface() is Some({ grid: Sections(s), .. }) else {
    fail("Missing loft")
  }
  assert_eq(s.bindings.length(), 1)
}

///|
test "tilted section solve preserves a weighted noncircular edge and moves its guide" {
  let frame = @solid.translation(@solid.v(5, 6, 7)).then(@solid.rx(90))
  let a = @solid.v(0, 0, 0)
  let b = @solid.v(8, 0, 0)
  let c = @solid.v(8, 4, 0)
  let d = @solid.v(0, 4, 0)
  let side = @nurbs.curve(@nurbs.bezier(2), [
    { point: b, weight: 1, },
    { point: @solid.v(11, 2, 0), weight: 0.75, },
    { point: c, weight: 1, },
  ])
  assert_true(@sketch.arc_rise(side) is None)
  let row = [straight(a, b), side, straight(c, d), straight(d, a)].map(e => {
    e.placed(frame)
  })
  let shift = @solid.translation(@solid.v(0, -10, 0))
  let rails = row.map(e => straight(e.at(0).point, shift.point(e.at(0).point)))
  let loft : @brep.Construction = Through(
    [0, 1],
    [row, row.map(e => e.placed(shift))],
    rails,
  )
  let plan : @sketch.SectionPlan = {
    station: 0,
    free: [X(2), X(3)],
    rules: [
      { kind: Length, a: 1, b: 0, axis: 0, value: 10, },
      { kind: Vertical, a: 2, b: 3, axis: 0, value: 0, },
    ],
  }
  let changed = @sketch.constrain_sections([plan], loft)
  guard changed is Through(_, rows, guides) else { fail("Missing loft") }
  assert_true(rows[0][1].poles[1].weight == 0.75)
  assert_true(
    rows[0][1].poles[1].point.sub(frame.point(@solid.v(13, 2, 0))).length() <
    1.0e-9,
  )
  assert_true(
    guides[1].at(0).point.sub(frame.point(@solid.v(10, 0, 0))).length() < 1.0e-9,
  )
  assert_true(guides[1].at(1).point == rails[1].at(1).point)
  guard @sketch.constrain_sections([plan], changed) is Through(_, again, g) else {
    fail("Lost loft")
  }
  assert_true(again == rows && g == guides)
  for bad in [[plan, plan], [{ ..plan, station: 0.3, }]] {
    assert_true(
      try {
        ignore(@sketch.constrain_sections(bad, loft))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "top scale maps linear dimensions, angles remain signed, tangency survives scaling" {
  let d = Desk::open(sample())
  revision(
    d, "action=newloft&profile=draw&count=3&width=20&depth=16&height=12&shift=0&top=50",
  )
  lines(d, [(0, 0), (10, 0), (10, 4), (0, 4)])
  revision(d, "action=pickpole&edge=1&pole=0")
  revision(d, "action=arc&angle=180")
  revision(d, "action=relate&kind=diameter&d=4")
  revision(d, "action=pickpole&edge=0&pole=0")
  revision(d, "action=relate&kind=left&b=2")
  revision(d, "action=relate&kind=angle&b=4&d=-90")
  revision(d, "action=useprofile")
  guard d.surface() is Some({ grid: Sections(s), .. }) else { fail("No loft") }
  assert_true(s.bindings.map(p => p.rules[0].value) == [4.0, 3.0, 2.0])
  assert_true(s.bindings.all(p => p.rules[2].value == -90))
  round_trip_volume(d, 7.0 * (40 + 2 * @math.PI))
}
