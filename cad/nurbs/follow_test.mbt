///|
test "follow transports positions and derivatives through independent rational bases" {
  fn rail(w : Double, x : Double) -> @nurbs.Curve raise {
    @nurbs.curve(@nurbs.bezier(2), [
      { point: @solid.v(0, x, 0), weight: 1, },
      { point: @solid.v(x, x, 6), weight: w, },
      { point: @solid.v(0, x, 12), weight: 1, },
    ])
  }
  let a = rail(0.75, 4).insert(0.43)
  let b = rail(1.25, 2).insert(0.4301)
  let c = rail(0.5, 3).insert(0.64)
  let moved = c.follow(a, b)
  for t in Array::makei(129, i => i.to_double() / 128) + [0.43, 0.43005, 0.4301] {
    let from = a.at(t)
    let to = b.at(t)
    let orig = c.at(t)
    let actual = moved.at(t)
    assert_true(
      actual.point.sub(orig.point).sub(to.point.sub(from.point)).length() <
      1.0e-9,
    )
    assert_true(
      actual.tangent
      .sub(orig.tangent)
      .sub(to.tangent.sub(from.tangent))
      .length() <
      1.0e-8,
    )
  }
  let m = @solid.translation(@solid.v(0, 0, 2))
  assert_true(c.follow(a, a) == c)
  let d = rail(1.5, 4)
  assert_true(c.follow(d, d.placed(m)) == c.placed(m))
}
