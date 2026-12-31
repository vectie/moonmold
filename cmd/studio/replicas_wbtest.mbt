///|
test "mirror a body, change to grid and rebuild after source edit" {
  let s = paired()
  s.action(OpenTool(Replicate))
  let a = s.station.unwrap()
  a.choices[0] = 2
  a.command(s, 1)
  a.command(s, 2)
  let d = s.design
  assert_eq(d.parts.length(), 3)
  let (low, high) = d.parts[2].body.bounds()
  assert_true((low.z + 12).abs() < 1.0e-7 && high.z.abs() < 1.0e-7)
  s.focus = Some(0)
  s.action(OpenTool(Replicate))
  let b = s.station.unwrap()
  assert_eq(b.choices[0], 2)
  b.choices[0] = 0
  let grid = b.build(s)
  assert_true((grid.parts[2].volume - 2 * d.parts[0].volume).abs() < 1.0e-6)
  let t = grid.timeline
  let moved = {
    ..t,
    base: stock(["Feature", "plate", ["Box", 60, 48, 10]], "base"),
  }
  let r = rebuild(moved, Some(grid))
  assert_true((r.parts[1].volume - 2 * 60 * 48 * 10).abs() < 1.0e-6)
  assert_eq(r.source, rebuild(moved, None).source)
}

///|
test "repeat a subtractive feature by its stable id" {
  let s = paired()
  let d = s.design
  let h = d.change(
    support(d, 0, "plate/top"),
    Drill({ u: 0, v: 0, diameter: 4, depth: None, entry: Plain, }),
  )
  let t = h.timeline
  let r : Series = {
    source: "base",
    features: [t.steps[0].id],
    mode: Subtract,
    kind: 0,
    frame: -1,
    columns: 2,
    rows: 1,
    pitch: 10,
    spacing: 0,
  }
  let patterned = t.add("base", Repeat(r))
  let out = rebuild(patterned, Some(h))
  assert_true(
    (d.parts[0].volume - out.parts[0].volume - 3 * 4 * @math.PI * 12).abs() <
    1.0e-5,
  )
  assert_eq(patterned.dependents(0), [1])
}
