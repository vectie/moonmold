///|
fn section_set(d : Desk) -> Loft raise {
  guard d.surface() is Some({ grid: Sections(s), .. }) else {
    fail("No section editor")
  }
  s
}

///|
fn released_end(d : Desk, n : Int32) -> Unit raise {
  revision(d, "action=locate&u=\{n}&v=1")
  revision(d, "action=editprofile")
  revision(d, "action=unrelate&rule=2")
  revision(d, "action=useprofile")
}

///|
fn check_widths(d : Desk, widths : Array[Double]) -> Unit raise {
  let s = section_set(d)
  assert_eq(s.rows.length(), widths.length())
  for i, row in s.rows {
    for k in [1, 2] {
      let x = row[k].poles[0].point.x
      guard (x - widths[i]).abs() < 1.0e-7 else {
        fail("Section \{i} got \{x} expected \{widths[i]}")
      }
      if s.rails.get(k) is Some(c) {
        assert_true(
          c.at(s.ts[i]).point.sub(row[k].poles[0].point).length() < 1.0e-7,
        )
      }
    }
  }
}

///|
test "coupled widths move both ways and an inconsistent duplicate keeps the accepted body" {
  for op in ["newloft", "newsweep", "newsweep&driver=sketch"] {
    let d = driven_outline(op)
    revision(d, "action=useprofile")
    released_end(d, 2)
    released_end(d, 1)
    let add = "action=couple&other=2&end=1&metric=length&factor=1&delta=4"
    revision(d, add)
    check_widths(d, [8, 12])
    round_trip_volume(d, 480)
    assert_eq(section_set(d).status.0, 1)
    revision(d, add)
    assert_true(section_set(d).status.1 == [2])
    revision(d, "action=language")
    assert_true(d.page(None).contains("冗余约束"))
    let v = d.version
    let original = d.model.source
    for
      bad in [
        "action=relink&link=2&factor=1&delta=3", "action=couple&other=1&end=1&metric=length&factor=1&delta=1",
        "action=relink&link=1&factor=0&delta=4",
      ] {
      assert_true(
        try {
          revision(d, bad)
          false
        } catch {
          _ => true
        },
      )
      assert_true(d.version == v && d.model.source == original)
    }
    revision(d, "action=uncouple&link=2")
    revision(d, "action=locate&u=2&v=1")
    revision(d, "action=editprofile")
    revision(d, "action=relate&kind=length&d=14")
    revision(d, "action=useprofile")
    check_widths(d, [10, 14])
    assert_eq(section_set(d).status.0, 0)
    round_trip_volume(d, 576)
    let cold = Desk::open(d.model.source)
    revision(cold, "action=station&station=0.375")
    // Displacement along the editable guides has zero first and
    // second derivatives at both ends. A bare spine interpolates linearly.
    let t = 0.375
    let u = if op == "newsweep&driver=sketch" {
      t
    } else {
      t * t * t * (10 + t * (6 * t - 15))
    }
    let middle = 10.0 + 4 * u
    check_widths(cold, [10, middle, 14])
    revision(cold, "action=relink&link=1&factor=1&delta=2")
    check_widths(cold, [12, middle, 14])
    revision(cold, "action=uncouple&link=1")
    check_widths(cold, [12, middle, 14])
    assert_false(cold.model.source.stringify().contains("Coupled"))
    revision(cold, "action=undo")
    assert_eq(section_set(cold).links.length(), 1)
  }
}

///|
test "link scale, offset, local width and nonlinear path height in one size row" {
  let d = driven_outline("newsweep&driver=sketch")
  revision(d, "action=useprofile")
  released_end(d, 2)
  revision(d, "action=locate&u=1&v=1")
  revision(d, "action=couple&other=2&end=1&metric=length&factor=1&delta=0")
  revision(d, "action=branch&branch=1")
  revision(d, "action=dimension&rule=2&d=14")
  round_trip_volume(d, 560)
  let before = d.model.source
  revision(d, "action=table")
  guard d.sizes is Some(s) else { fail("No size table") }
  let options = s.grid.parameters(0, reset=false)
  for name in ["Link scale #1", "Path2", "Section 0 #2", "Link offset #1"] {
    guard options.search_by(p => p.3 == name) is Some(k) else {
      fail("Missing " + name)
    }
    revision(d, "action=sizes&structure=add&parameter=\{options[k].0}")
  }
  revision(d, "action=sizes&n0=1.5&n1=18&n2=8&n3=2")
  guard s.selected() is Some(row) else { fail("No variant") }
  let fresh = Desk::open(row)
  check_widths(fresh, [8, 14])
  // z = 12t + 6t². Integrate 4(8 + 6t) dz.
  round_trip_volume(fresh, 816)
  assert_eq(before, d.model.source)
  revision(d, "action=sizes&n0=0")
  assert_true(s.selected() is None)
  revision(d, "action=undo")
  assert_eq(s.selected(), Some(row))
}

///|
test "all section coordinates and chord length solve on a cycle with fixed and free rows" {
  let d = driven_outline("newloft")
  revision(d, "action=useprofile")
  revision(d, "action=station&station=0.5")
  let s = section_set(d)
  let first = s.binding(0)
  let middle : @sketch.SectionPlan = {
    station: 0.5,
    free: [X(2), X(3)],
    rules: [first.rules[0]],
  }
  let last : @sketch.SectionPlan = {
    station: 1,
    free: [X(2), X(3), Y(4)],
    rules: [first.rules[0]],
  }
  let x : @sketch.Coupling = {
    first: 0,
    second: 0.5,
    a: 2,
    b: 2,
    scale: 1,
    offset: 1,
    metric: X,
  }
  let chord = { ..x, first: 0.5, second: 1, a: 1, b: 1, metric: Chord, }
  let y = { ..x, first: 1, second: 0, a: 4, b: 4, metric: Y, offset: -2, }
  let result = @sketch.solve_sections([middle, last], [chord, y, x], s.source())
  let loft = Loft::read(result.construction)
  assert_eq(result.freedom, 0)
  assert_true((loft.rows[2][1].poles[0].point.x - 12).abs() < 1.0e-8)
  assert_true((loft.rows[2][3].poles[0].point.y - 6).abs() < 1.0e-8)
  for invalid in [{ ..x, second: 0.1, }, { ..x, a: 99, }, { ..x, second: 0, }] {
    assert_true(
      try {
        ignore(@sketch.solve_sections([middle, last], [invalid], s.source()))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "semicircle follows the other end radius and rotation uses directed local lines" {
  let d = Desk::open(sample())
  section_start(d, "newloft")
  lines(d, [(0, 0), (10, 0), (10, 4), (0, 4)])
  revision(d, "action=pickpole&edge=1&pole=0")
  revision(d, "action=arc&angle=180")
  revision(d, "action=useprofile")
  let spec = section_set(d).source()
  let rise : @sketch.SectionPlan = { station: 1, free: [Size(2)], rules: [], }
  let arc : @sketch.Coupling = {
    first: 0,
    second: 1,
    a: 2,
    b: 2,
    metric: Radius,
    scale: 1,
    offset: 0.5,
  }
  let result = @sketch.solve_sections([rise], [arc], spec)
  let edge = Loft::read(result.construction).rows[1][1]
  guard @sketch.arc_rise(edge) is Some(h) else { fail("Lost arc") }
  assert_true((h + 1).abs() < 1.0e-9)
  let rotate = { ..arc, a: 1, b: 1, metric: Turn, offset: 10, }
  let changed = @sketch.solve_sections(
    [{ ..rise, free: [Y(2)], }],
    [rotate],
    spec,
  )
  let point = Loft::read(changed.construction).rows[1][1].poles[0].point
  assert_true((point.y - 10 * @math.tan(@math.PI / 18)).abs() < 1.0e-8)
}

///|
test "replacing a target dimension is explicit, atomic and reversible" {
  let d = driven_outline("newsweep&driver=sketch")
  revision(d, "action=useprofile")
  revision(d, "action=locate&u=1&v=1")
  let before = d.model.source
  let v = d.version
  let add = "action=couple&other=2&end=1&metric=length&factor=1.2&delta=0"
  for
    invalid in [
      add, "action=couple&other=2&end=3&metric=length&factor=1.2&delta=0&replace=yes",
    ] {
    assert_true(
      try {
        revision(d, invalid)
        false
      } catch {
        _ => true
      },
    )
    assert_true(before == d.model.source && d.version == v)
  }
  revision(d, add + "&replace=yes")
  check_widths(d, [10, 12])
  assert_eq(section_set(d).binding(1).rules.length(), 1)
  revision(d, "action=undo")
  assert_eq(d.model.source, before)
  revision(d, "action=redo")
  revision(d, "action=locate&u=1&v=1")
  revision(d, "action=editprofile")
  assert_true(d.page(None).contains("Linked sections solve together"))
  revision(d, "action=dimension&rule=2&d=15")
  revision(d, "action=useprofile")
  check_widths(d, [15, 18])
  round_trip_volume(d, 792)
}

///|
test "one diameter change drives a linked radius, both remain circular through STEP" {
  let d = Desk::open(sample())
  section_start(d, "newloft")
  lines(d, [(0, 0), (10, 0), (10, 4), (0, 4)])
  for
    a in [
      "pickpole&edge=1&pole=0", "arc&angle=180", "allow&axis=rise", "relate&kind=diameter&d=4",
      "useprofile", "locate&u=1&v=2", "couple&other=2&end=2&metric=radius&factor=1&delta=0&replace=yes",
      "editprofile", "dimension&rule=1&d=5", "useprofile",
    ] {
    revision(d, "action=" + a)
  }
  round_trip_volume(d, 12.0 * (40 + 6.25 * @math.atan2(2, 1.5) - 3))
  let cold = Desk::open(d.model.source)
  let old = cold.model.source
  assert_true(
    try {
      revision(cold, "action=relink&link=1&factor=1&delta=-1")
      false
    } catch {
      _ => true
    },
  )
  assert_eq(cold.model.source, old)
}

///|
test "radius links carry the exact branch through reversed chains, shallow arcs and a semicircle" {
  let d = Desk::open(sample())
  revision(
    d, "action=newloft&profile=draw&count=3&width=20&depth=16&height=12&shift=0&top=100",
  )
  lines(d, [(0, 0), (10, 0), (10, 4), (0, 4)])
  revision(d, "action=pickpole&edge=1&pole=0")
  revision(d, "action=arc&angle=180")
  revision(d, "action=allow&axis=rise")
  revision(d, "action=relate&kind=radius&d=2.5")
  revision(d, "action=useprofile")
  let loft = section_set(d)
  let a : @sketch.Coupling = {
    first: 1,
    second: 0.5,
    a: 2,
    b: 2,
    scale: 1,
    metric: Radius,
    offset: 0,
  }
  let b = { ..a, first: 0, }
  for r in [2.0, 2.001, 2.5, 4, 16] {
    let rule = { ..loft.binding(0).rules[0], value: r, }
    let plans = loft.bindings.mapi((i, p) => {
      ..p,
      rules: if i == 0 {
        [rule]
      } else {
        []
      },
    })
    for links in [[a, b], [b, a]] {
      let solution = @sketch.solve_sections(plans, links, loft.source())
      let parts = Loft::read(solution.construction)
      let expected = -4.0 / (r + ((r - 2) * (r + 2)).sqrt())
      for row in parts.rows {
        guard @sketch.arc_rise(row[1]) is Some(h) else { fail("Missing arc") }
        assert_true((h - expected).abs() < 1.0e-11)
      }
    }
  }
}
