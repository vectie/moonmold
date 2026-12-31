///|
test "open loft does not create material until an explicit linked thickening" {
  let s = path_session([0.0, 10.0].map(x => (v(x, 0, 0), v(x, 6, 0))))
  let a = s.station.unwrap()
  a.choices[0] = 4
  a.command(s, 1)
  let paint = Paint::open(900, 600)
  defer paint.close()
  ignore(s.panel(paint))
  a.command(s, 2)
  assert_true(s.design.parts.is_empty() && !s.design.grid.is_empty())
  let t = s.design.timeline
  let net = t.nets()[0].net
  let edits = t.sheets.unwrap() +
    [
      MovePoles(0, 0, net.length() * net[0].length(), v(0, 0, 2)),
      Crop(0, 0.1, 0.9, 0, 1),
      Divide(0, 0.5),
      MatchEdge(0, 1, 1, 0, 1),
    ]
  let changed = rebuild({ ..t, sheets: Some(edits), }, Some(s.design))
  let nets = changed.timeline.nets()
  assert_eq(nets.length(), 2)
  assert_true(nets[0].continuity(U1, nets[1], U0, false).gap_mm < 1.0e-7)
  s.accept(changed)
  let reopened = Studio::new(s.journal(), 800, 600)
  assert_true(reopened.design.parts.is_empty())
  reopened.action(OpenTool(Surfaces))
  let b = reopened.station.unwrap()
  b.choices[0] = 11
  b.command(reopened, 1)
  let solid = reopened.draft.unwrap()
  assert_true((solid.parts[0].volume - 24).abs() < 1.0e-5)
  let (lo, hi) = solid.parts[0].body.bounds()
  assert_true(
    (hi.z - lo.z - 1).abs() < 1.0e-6 &&
    ((lo.z - 2).abs() < 1.0e-6 || (hi.z - 2).abs() < 1.0e-6),
  )
}
