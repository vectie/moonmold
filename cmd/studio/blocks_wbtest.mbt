///|
test "reuse a rectangle and update projected dimensions after journal replay" {
  let d = Studio::new(blank(), 800, 600).design
  let t = d.timeline.sketch(0, rectangle_profile())
  let a = rebuild(t, None)
  let block = empty_profile(XY).insert_block(a, 0, v(100, 0, 0), false)
  let projection = empty_profile(XY).insert_block(a, 0, v(0, 0, 0), true)
  let linked = t.sketch(1, block).sketch(2, projection)
  let r = rebuild(linked, Some(a))
  let source = empty_profile(XY).draw(Rectangle, [v(0, 0, 0), v(10, 20, 0)])
  let next = rebuild(linked.sketch(0, source), Some(r))
  for profile in [block, projection] {
    assert_true((profile.solve(next).cells()[0].area_mm2 - 200).abs() < 1.0e-7)
  }
  assert_eq(block.solve(next).points[0].x, 100)
  assert_eq(projection.solve(next).points[0].x, 0)
  assert_true(
    try {
      ignore(t.sketch(0, block))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "split cubic with exact shared point and trim at a fraction" {
  let d = example().design
  let p = empty_profile(XY).draw(Cubic, [
    v(0, 0, 0),
    v(2, 6, 0),
    v(6, 6, 0),
    v(8, 0, 0),
  ])
  let original = p.solve(d).curves[0].1
  for split in [false, true] {
    let curves = p.trim_cubic(0, 0.4, split).solve(d).curves
    for t in [0.0, 0.2, 0.8, 1.0] {
      assert_true(curves[0].1.at(t).sub(original.at(0.4 * t)).length() < 1.0e-6)
      if split {
        assert_true(
          curves[1].1.at(t).sub(original.at(0.4 + 0.6 * t)).length() < 1.0e-6,
        )
      }
    }
  }
}
