///|
test "construct a midplane in Studio, draw and rebuild against both parents" {
  let s = paired()
  s.action(OpenTool(Construct))
  let a = s.station.unwrap()
  a.choices[0] = 2
  a.picks.push(support(s.design, 0, "plate/top"))
  a.picks.push(support(s.design, 0, "plate/bottom"))
  a.command(s, 1)
  assert_eq(s.overlay().unwrap().strokes.length(), 6)
  a.command(s, 2)
  let pad = s.pad.unwrap()
  pad.update(pad.model.draw(Rectangle, [v(-3, -2, 0), v(3, 2, 0)]), s.design)
  s.action(PadAction(1))
  let t = s.design.timeline.make("", first_feature(s))
  let d = rebuild(t, None)
  assert_true((d.parts[2].body.bounds().0.z - 6).abs() < 1.0e-8)
  let larger = paired().design.change(
    support(s.design, 0, "plate/top"),
    Offset(4),
  )
  let raised = rebuild({ ..t, base: larger.source, }, Some(d))
  assert_true((raised.parts[2].body.bounds().0.z - 8).abs() < 1.0e-8)
  assert_eq(
    Studio::new(vise_journal(raised.timeline), 800, 600).design.source,
    raised.source,
  )
}

///|
test "frame intersections and inclined points reject degenerate selections" {
  let d = paired().design
  let x = vise_face(d, "base", v(1, 0, 0))
  let y = vise_face(d, "base", v(0, 1, 0))
  let z = vise_face(d, "base", v(0, 0, 1))
  let spec : WorkPlane = {
    keys: [x, y, z],
    basis: Corner,
    delta: v(0, 0, 0),
    degrees: 0,
    fraction: 0.5,
  }
  assert_true(spec.frame(d).origin.sub(v(80, 48, 12)).length() < 1.0e-7)
  let axis = WorkPlane::{ ..spec, basis: TwoPlanes, }.frame(d)
  assert_true(axis.z.z > 0.999)
  let tilted = WorkPlane::{ ..spec, basis: Tilt, degrees: 45, }.frame(d)
  assert_true((tilted.z.x - 0.5.sqrt()).abs() < 1.0e-6)
  assert_true(
    try {
      ignore(WorkPlane::{ ..spec, keys: [x, x, x], }.frame(d))
      false
    } catch {
      _ => true
    },
  )
}
