///|
test "rounded and chamfered corners keep a closed plate and a tangent slot" {
  let q = rectangle_profile()
  let s = pad_for(q)
  let area = 80.0 * 48
  for rounded in [false, true] {
    let result = q.corner(0, 1, 4, rounded)
    let cells = result.solve(s.design).cells()
    let removed = if rounded { 16.0 - 4 * @math.PI } else { 8.0 }
    assert_eq(cells.length(), 1)
    assert_true((cells[0].area_mm2 - area + removed).abs() < 1.0e-6)
  }
  let line = empty_profile(XY).draw(Segment, [v(0, 0, 0), v(20, 0, 0)])
  let slot = line.slot(0, 3)
  let cells = slot.solve(s.design).cells()
  assert_eq(cells.length(), 1)
  assert_true((cells[0].area_mm2 - 120 - 9 * @math.PI).abs() < 1.0e-6)
  let mirrored = line.draw(Segment, [v(0, 0, 0), v(12, 12, 0)]).reflect(0, 1)
  guard mirrored.shape(2) is Line(_, end) else { fail("line") }
  assert_true(mirrored.point(end).sub(v(0, 20, 0)).length() < 1.0e-7)
}

///|
test "trim a circle and infer a line then drag a driving dimension as one edit" {
  let s = Studio::new(blank(), 900 - LEFT - RIGHT, 600 - TOP - FOOT)
  let pad = blank_pad(s)
  let q = empty_profile(XY)
    .draw(Circle, [v(0, 0, 0), v(5, 0, 0)])
    .draw(Segment, [v(-10, 0, 0), v(10, 0, 0)])
  let trim = q.cut_circle(0, 1)
  let solution = trim.solve(s.design)
  assert_true(solution.curves[0].1.at(0.5).sub(v(0, 5, 0)).length() < 1.0e-6)
  s.action(Draw(Segment))
  let (x, y) = pad.screen(v(-20, 0, 0))
  pad.press(s, x, y, 1)
  pad.press(s, x + 140, y, 1)
  assert_true(pad.model.plan.rules[0].kind is Horizontal)
  pad.amount = "36"
  pad.constrain(s, 2)
  s.action(Draw(Select))
  s.action(PadAction(18))
  let (u, w) = pad.dimension_anchor(pad.model.plan.rules[1]).unwrap()
  pad.press(s, u, w, 1)
  ignore(pad.move_pointer(s, u + (pad.scale * 6).round().to_int(), w))
  pad.release(s)
  assert_eq(pad.model.plan.rules[1].value, 42.0)
  pad.history(false, s.design)
  assert_eq(pad.model.plan.rules[1].value, 36.0)
  let paint = Paint::open(900, 600)
  defer paint.close()
  for lang in [false, true] {
    s.zh = lang
    let buttons = s.panel(paint)
    assert_true(buttons.any(b => b.action == PadAction(19)))
    if @env.get_env_var("MOONMOLD_PARAMETER_EVIDENCE") is Some(dir) {
      @fs.write_bytes_to_file(dir + "/refine.png", paint.canvas.png())
    }
  }
}

///|
test "editable construction lettering, count and pitch survive project reopen" {
  let s = Studio::new(blank(), 800, 600)
  let pad = blank_pad(s)
  pad.update(empty_profile(XY).draw(Circle, [v(0, 0, 0), v(2, 0, 0)]), s.design)
  pad.current = 0
  pad.amount = "5"
  pad.button(s, 20)
  pad.amount = "12"
  pad.button(s, 9)
  assert_eq(pad.model.plan.entities.length(), 5)
  pad.node = Some(1)
  pad.amount = "6"
  pad.button(s, 28)
  s.typed = "V50"
  s.key(13, false)
  assert_true(pad.model.plan.entities.length() > 10)
  s.action(PadAction(1))
  let opened = Studio::new(s.journal(), 800, 600)
  let p = opened.design.timeline.sketches()[0]
  assert_eq(p.solve(opened.design).cells().length(), 5)
}
