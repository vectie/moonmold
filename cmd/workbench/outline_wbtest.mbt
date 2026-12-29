///|
fn section_start(d : Desk, op : String) -> Unit raise {
  revision(
    d,
    "action=" +
    op +
    "&profile=draw&count=2&width=20&depth=16&height=12&shift=0&top=100&twist=0",
  )
}

///|
fn lines(d : Desk, points : Array[(Int32, Int32)]) -> Unit raise {
  for (x, y) in points {
    revision(d, "action=vertex&px=\{x}&py=\{y}")
  }
  revision(d, "action=closepath")
}

///|
test "concave outlines in either winding sweep without changing the ordered path" {
  let d = Desk::open(sample())
  let corners = [(0, 0), (8, 0), (8, 2), (3, 2), (3, 6), (0, 6)]
  for op in ["newloft", "newsweep", "newsweep&driver=sketch"] {
    let initial = d.model.source
    section_start(d, op)
    lines(d, if op == "newloft" { corners.rev() } else { corners })
    assert_eq(d.model.source, initial)
    revision(d, "action=useprofile")
    round_trip_volume(d, 336)
    guard d.surface() is Some({ grid: Sections(s), .. }) else {
      fail("Missing loft")
    }
    assert_eq(s.rows[0].length(), 6)
    revision(d, "action=undo")
    assert_eq(d.model.source, initial)
    revision(d, "action=redo")
    round_trip_volume(d, 336)
  }
}

///|
test "keyway with a true semicircle survives shape preserving refinement" {
  let d = Desk::open(sample())
  section_start(d, "newloft")
  lines(d, [(0, 0), (10, 0), (10, 4), (0, 4)])
  revision(d, "action=pickpole&edge=1&pole=0")
  revision(d, "action=arc&angle=180")
  revision(d, "action=useprofile")
  let v = 12.0 * (40.0 + 2.0 * @math.PI)
  round_trip_volume(d, v)
  revision(d, "action=locate&u=2&v=2")
  revision(d, "action=editprofile")
  revision(d, "action=raise")
  revision(d, "action=refine&knot=0.375")
  revision(d, "action=useprofile")
  round_trip_volume(d, v)
}

///|
test "crossed contour stays a draft and cancel restores committed source" {
  let d = Desk::open(sample())
  let original = d.model.source
  section_start(d, "newsweep")
  lines(d, [(0, 0), (8, 5), (8, 0), (0, 5)])
  let v = d.version
  assert_true(
    try {
      revision(d, "action=useprofile")
      false
    } catch {
      _ => true
    },
  )
  assert_true(v == d.version && d.pending is Some(Profile(_)))
  revision(d, "action=cancel")
  assert_true(d.undo.is_empty() && d.model.source == original)
}

///|
test "a new longitudinal seam follows the bent wall rather than a chord" {
  let d = Desk::open(sample())
  revision(
    d, "action=newloft&profile=rectangle&count=3&width=10&depth=8&height=12&top=100&shift=0",
  )
  revision(d, "action=locate&u=1&v=2")
  revision(d, "action=guide&gx=12&gy=0&gz=3")
  let before = d.model.source
  revision(d, "action=seam&knot=0.25")
  guard d.surface() is Some(e) && e.grid is Sections(s) else {
    fail("Missing split")
  }
  assert_true(d.selected_point(e) == (0, 2))
  assert_eq(s.rails.length(), 5)
  assert_true(
    s.rails[2].at(0.25).point.sub(@solid.v(11.5, 2, 3)).length() < 1.0e-8,
  )
  round_trip_volume(d, 984)
  revision(d, "action=undo")
  assert_eq(before, d.model.source)
}

///|
test "snap, direct pole edit, seam split and length change keep the constraint plan" {
  let d = Desk::open(sample())
  section_start(d, "newsweep&driver=sketch")
  revision(d, "action=grid&cx=0&cy=0&step=1")
  revision(d, "action=plot&x=192&y=264")
  revision(d, "action=smallplot&x=192&y=132")
  revision(d, "action=vertex&px=4&py=2")
  revision(d, "action=vertex&px=-4&py=2")
  revision(d, "action=closepath")
  revision(d, "action=raise")
  revision(d, "action=vertex&px=0&py=-5&weight=1")
  revision(d, "action=undo")
  revision(d, "action=redo")
  revision(d, "action=language")
  let page = d.page(None)
  assert_true(
    page.contains("生成扫掠") &&
    page.contains("网格") &&
    !page.contains("<script"),
  )
  // A quadratic with the middle pole 3 mm below the baseline adds
  // 8 * 3 * integral 2t(1-t) dt = 8 square millimetres.
  revision(d, "action=useprofile")
  round_trip_volume(d, 480)
  revision(d, "action=locate&u=1&v=1")
  revision(d, "action=seam&knot=0.375")
  round_trip_volume(d, 480)
  revision(d, "action=branch&branch=1")
  revision(d, "action=dimension&rule=2&d=18")
  round_trip_volume(d, 720)
}

///|
test "a weighted conic remains circular after dividing a guided sweep" {
  let d = Desk::open(sample())
  revision(
    d, "action=newsweep&profile=ellipse&count=3&width=10&depth=10&height=12&top=100&shift=0&twist=0",
  )
  revision(d, "action=seam&knot=0.29")
  round_trip_volume(d, 300 * @math.PI)
  revision(d, "action=sleeve&wall=1&tolerance=0.001")
  round_trip_volume(d, 108 * @math.PI)
  let source = d.model.source
  assert_true(
    try {
      revision(d, "action=seam&knot=0.5")
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.model.source, source)
}

///|
test "editing a sloped profile preserves its plane, untouched seams and placement" {
  let frm = @solid.translation(@solid.v(4, 8, 20)).then(@solid.rx(37))
  let a = [
    @solid.v(-3, -2, 0),
    @solid.v(3, -2, 0),
    @solid.v(3, 2, 0),
    @solid.v(-3, 2, 0),
  ]
  let row = a.mapi((i, p) => straight(p, a[(i + 1) % 4]).placed(frm))
  let b = SketchBoard::open(Revise(1), row, 0)
  assert_true(b.restore(row) == row)
  let p = b.now.edges[0].at(0).point
  b.change(b.now.shift_pole(p.add(@solid.v(-1, 0, 0)), 1))
  let changed = b.restore(row)
  assert_true(changed[1] == row[1])
  assert_true(changed[2] == row[2])
  assert_true(
    changed[0].at(0).point.sub(frm.point(@solid.v(-4, -2, 0))).length() <
    1.0e-10,
  )
  assert_true(
    changed[0].at(0).point.sub(changed[3].at(1).point).length() < 1.0e-10,
  )
}

///|
test "arc spans keep their circle, sign and area at a nonzero datum" {
  let a = @solid.v(107, 200, 3)
  let b = @solid.v(100, 207, 3)
  for angle in [90.0, -270] {
    let arc = @sketch.circular_edge(a, b, angle)
    for i in 0..<=60 {
      assert_true(
        (arc.at(i.to_double() / 60).point.sub(@solid.v(100, 200, 3)).length() -
        7).abs() <
        1.0e-10,
      )
    }
    let area = @brep.profile_area([arc, straight(b, a)])
    let rad = angle * @math.PI / 180
    assert_true((area - 49 * (rad - @math.sin(rad)) / 2).abs() < 1.0e-8)
  }
}
