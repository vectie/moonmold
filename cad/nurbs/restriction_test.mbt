///|
test "rational restrictions agree on unequal knot intervals in both directions" {
  let basis = @nurbs.basis(3, [0, 0, 0, 0, 0.19, 0.65, 0.65, 1, 1, 1, 1])
  let curve = @nurbs.curve(
    basis,
    Array::makei(7, i => {
      let x = i.to_double()
      { point: @solid.v(x, x * x, x / 4), weight: 1 + x / 9, }
    }),
  )
  for (a, b) in [(0.07, 0.91), (1.0, 0.19), (0.65, 0.1)] {
    let pieces = curve.spans(a, b)
    assert_true(pieces.length() >= 2)
    for (u, w, poles) in pieces {
      let q = @nurbs.curve(@nurbs.bezier(3), poles)
      for t in [0.0, 0.1, 0.51, 0.85, 1] {
        let expected = curve.at(a + (b - a) * (u + (w - u) * t))
        assert_true(expected.point.sub(q.at(t).point).length() < 1.0e-10)
        assert_true(
          expected.tangent
          .scale((b - a) * (w - u))
          .sub(q.at(t).tangent)
          .length() <
          1.0e-9,
        )
      }
    }
  }
}
