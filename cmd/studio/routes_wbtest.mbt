///|
fn route_studio() -> Studio raise {
  let q = empty_profile(XY).draw(Rectangle, [v(-2, -1, 0), v(2, 1, 0)])
  let s = pad_for(q)
  let path = empty_profile(XY)
    .draw(Path, [v(0, 0, 0)])
    .draw(Path, [v(0, 0, 15)])
  s.accept(rebuild(s.design.timeline.sketch(1, path), Some(s.design)))
  s.action(OpenTool(Routes))
  s
}

///|
test "create a rail sweep and edit its definition through the history selection" {
  let s = route_studio()
  s.action(CommandAction(1))
  assert_true((s.draft.unwrap().parts[0].volume - 120).abs() < 1.0e-6)
  s.action(CommandAction(2))
  s.action(Inspect(0))
  s.action(OpenTool(Solid))
  s.action(OpenTool(Routes))
  let tool = s.station.unwrap()
  assert_eq(tool.editing, Some(0))
  tool.values[5] = "10"
  tool.command(s, 1)
  assert_eq(s.draft.unwrap().timeline.steps.length(), 1)
  tool.command(s, 2)
  let reopened = Studio::new(s.journal(), 800, 600)
  assert_eq(reopened.design.source, s.design.source)
}

///|
test "three loft sections with correspondence and four spatial guides" {
  let s = route_studio()
  let q = s.design.timeline.sketches()[0]
  let mut t = s.design.timeline.sketch(1, q).sketch(2, q)
  let ring = q.solve(s.design).cells()[0].loops[0]
  for i, edge in ring {
    let a = edge.1.at(0)
    let rail = empty_profile(XY)
      .draw(Path, [a])
      .draw(Path, [a.add(v(0, 0, 20))])
    t = t.sketch(i + 3, rail)
  }
  s.accept(rebuild(t, Some(s.design)))
  s.action(OpenTool(Routes))
  s.action(Cycle(0, 5))
  let tool = s.station.unwrap()
  tool.values[2] = "3"
  tool.values[3] = "4"
  tool.command(s, 1)
  assert_true((s.draft.unwrap().parts[0].volume - 160).abs() < 1.0e-5)
  tool.values[3] = "5"
  assert_true(
    try {
      tool.command(s, 1)
      false
    } catch {
      _ => true
    },
  )
  assert_true(s.draft is None)
}

///|
test "grid, polar and path features cut exact tool volumes and reopen" {
  let s = bracket_stock()
  let q = empty_profile(XY).draw(Rectangle, [v(5, 4, 0), v(7, 6, 0)])
  let path = empty_profile(XY)
    .draw(Path, [v(-20, 0, 0)])
    .draw(Path, [v(10, 0, 0)])
  s.accept(
    rebuild(s.design.timeline.sketch(1, q).sketch(2, path), Some(s.design)),
  )
  for k in 2..<=4 {
    let a = top_station(s, Routes)
    a.choices[0] = k
    a.defaults(0)
    a.values[0] = "2"
    a.values[3] = "3"
    let d = a.build(s)
    assert_true((d.parts[0].volume - 12 * (88 * 56 - 4 * 4)).abs() < 1.0e-5)
    assert_eq(rebuild(d.timeline, None).source, d.source)
  }
}
