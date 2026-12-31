///|
fn blank_pad(s : Studio) -> Pad raise {
  s.action(Sketch(-1))
  s.pad.unwrap()
}

///|
fn mounting_profile() -> Profile raise {
  let q = empty_profile(XY).draw(Rectangle, [v(-44, -28, 0), v(44, 28, 0)])
  q
  .draw(Circle, [v(-24, 0, 0), v(-16, 0, 0)])
  .draw(Circle, [v(24, 0, 0), v(32, 0, 0)])
}

///|
test "mounting sketch recognizes two islands after save and reopen" {
  let s = example()
  let p = blank_pad(s)
  p.update(mounting_profile(), s.design)
  guard p.cells.any(c => {
    c.loops.length() == 3 && (c.area_mm2 - 4928 + 128 * @math.PI).abs() < 1.0e-6
  }) else {
    fail(p.issue)
  }
  let paint = Paint::open(900, 600)
  defer paint.close()
  s.resize(900, 600)
  p.fit(s.width, s.height)
  s.action(Language)
  p.current = 0
  let buttons = s.panel(paint)
  assert_true(buttons.any(b => b.action == Rule(2)))
  if @env.get_env_var("MOONMOLD_STUDIO_EVIDENCE") is Some(dir) {
    @fs.write_bytes_to_file(dir + "/sketch.png", paint.canvas.png())
  }
  s.action(PadAction(1))
  let opened = Studio::new(@json.parse(s.journal().stringify()), 800, 600)
  opened.action(Sketch(0))
  assert_eq(opened.pad.unwrap().cells.length(), p.cells.length())
  assert_eq(opened.pad.unwrap().layout.freedom, p.layout.freedom)
}

///|
test "drag preserves horizontal, length and previous solve after conflicting dimension" {
  let s = example()
  let p = blank_pad(s)
  p.update(mounting_profile(), s.design)
  p.current = 0
  p.amount = "88"
  p.constrain(s, 2)
  let old = p.model
  p.amount = "40"
  let failed = try {
    p.constrain(s, 2)
    false
  } catch {
    _ => true
  }
  assert_true(failed)
  assert_eq(Json(old), Json(p.model))
  let next = old.drag(s.design, 1, v(-43, -20, 0))
  let edge = next.point(2).sub(next.point(1))
  assert_true((edge.length() - 88).abs() < 1.0e-5 && edge.y.abs() < 1.0e-6)
}

///|
test "exact ellipse spans, cubic handles and three point arc are editable" {
  let s = example()
  let p = blank_pad(s)
  p.update(empty_profile(XZ).draw(Ellipse, [v(0, 0, 0), v(10, 5, 0)]), s.design)
  guard p.cells is [region] else { fail("Ellipse region: " + p.issue) }
  assert_true((region.area_mm2 - 50 * @math.PI).abs() < 1.0e-6)
  assert_true(region.contains(v(0, 0, 0)))
  for (_, c) in p.layout.curves {
    assert_true(c is Rational(_, _, _))
    let a = c.at(0.25)
    assert_true((a.x * a.x / 100 + a.y * a.y / 25 - 1).abs() < 1.0e-10)
  }
  p.current = 0
  p.amount = "8"
  p.button(s, 15)
  p.update(p.model.draw(Arc, [v(20, 0, 0), v(30, 0, 0), v(25, 3, 0)]), s.design)
  p.update(
    p.model.draw(Cubic, [v(30, 0, 0), v(31, 5, 0), v(38, -5, 0), v(40, 0, 0)]),
    s.design,
  )
  assert_eq(p.layout.curves.length(), 6)
  assert_true(p.layout.curves[4].1.at(0.5).sub(v(25, 3, 0)).length() < 1.0e-6)
}

///|
test "plane binding, linked vertex updates and removal rejection" {
  let s = example()
  s.begin(400, 300, 1)
  let hit = s.selected.unwrap()
  s.action(Sketch(-4))
  let p = s.pad.unwrap()
  assert_true((p.model.plane.frame(s.design).origin.z - 12).abs() < 1.0e-6)
  let b = s.design.parts[0].body
  for i, q in b.vertices {
    if q.x == 0 && q.z == 12 {
      let k = b.bind("mount", Vertex, i)
      let profile = empty_profile(XZ).project(s.design, k)
      let next = s.design.change(hit, Offset(3))
      assert_true((profile.solve(next).points[0].y - 15).abs() < 1.0e-6)
      let rejected = try {
        ignore(profile.drag(s.design, 1, v(4, 0, 0)))
        false
      } catch {
        _ => true
      }
      assert_true(rejected)
      return
    }
  }
  fail("Top vertex")
}

///|
test "trim extend offsets mirror and pattern respect geometry" {
  let s = example()
  let p = empty_profile(YZ)
    .draw(Segment, [v(0, 0, 0), v(10, 0, 0)])
    .draw(Segment, [v(7, -5, 0), v(7, 5, 0)])
  let q = p.meet(s.design, 0, 1, false)
  assert_true((q.point(2).x - 7).abs() < 1.0e-7)
  let expanded = q
    .draw(Segment, [v(11, -4, 0), v(11, 3, 0)])
    .meet(s.design, 0, 2, true)
  assert_true((expanded.point(2).x - 11).abs() < 1.0e-7)
  let copies = expanded
    .copy_entity(0, Offset(4))
    .copy_entity(1, Mirror)
    .copy_entity(1, Pattern(2, 15))
  let l = copies.solve(s.design)
  assert_eq(l.curves.length(), 7)
  assert_true((l.curves[3].1.at(0).y - 4).abs() < 1.0e-7)
}

///|
test "pointer input, snapping, local undo, spatial station heights and cancellation" {
  let s = example()
  let p = blank_pad(s)
  let z = s.journal()
  s.action(Draw(Segment))
  p.press(s, 400, 300, 1)
  p.press(s, 487, 301, 1)
  assert_true(p.model.point(2).y == 0)
  p.history(false, s.design)
  assert_true(p.layout.curves.is_empty())
  p.history(true, s.design)
  s.action(Draw(Path))
  for i in 0..<3 {
    p.amount = (i * i).to_string()
    p.press(s, 401 + i * 40, 321 - i * 25, 1)
  }
  let rail = p.model.rail.unwrap().solve()
  assert_true((rail.curve.at(1).point.z - 4).abs() < 1.0e-7)
  s.action(PadAction(0))
  assert_eq(s.journal(), z)
}

///|
test "blank project is sketch only, with no hidden engineering body" {
  let s = Studio::new(blank(), 800, 600)
  s.start = true
  let p = blank_pad(s)
  p.update(mounting_profile(), s.design)
  s.action(PadAction(1))
  assert_true(s.design.parts.is_empty() && s.design.revision is None)
  let opened = Studio::new(@json.parse(s.journal().stringify()), 800, 600)
  assert_true(opened.design.parts.is_empty())
  let paint = Paint::open(1234, 730)
  defer paint.close()
  let buttons = opened.panel(paint)
  assert_true(buttons.any(b => b.action == Save(false)))
  assert_true(
    !buttons.any(b => b.action == Save(true) || b.action == ExportScene),
  )
  let rejected = try {
    s.save(true)
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}

///|
test "old direct history opens without sketches" {
  let s = example()
  guard s.journal() is Object(book) && book.get("design") is Some(Object(e)) else {
    fail("project")
  }
  e.remove("profiles")
  let opened = Studio::new(Json::object(book), 800, 600)
  assert_eq(opened.design.source, s.design.source)
}

///|
test "type the exact location of the snapped bore center then undo" {
  let s = example()
  let p = blank_pad(s)
  p.update(mounting_profile(), s.design)
  let (x, y) = p.screen(v(-24, 0, 0))
  p.press(s, x, y, 1)
  p.release(s)
  p.button(s, 5)
  for ch in [45, 50, 54] {
    s.key(ch, false)
  }
  p.button(s, 16)
  assert_eq(p.model.point(5).x, -26.0)
  p.history(false, s.design)
  assert_eq(p.model.point(5).x, -24.0)
}
