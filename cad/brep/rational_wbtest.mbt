///|
test "rational edge finds repeated tangent roots and trims exactly" {
  let curve = @nurbs.curve(@nurbs.bezier(2), [
    { point: v(1, 0, 0), weight: 1, },
    { point: v(1, 1, 0), weight: 0.5.sqrt(), },
    { point: v(0, 1, 0), weight: 1, },
  ])
  let edge = Curve::Rational(curve, 0, 1)
  let axis = v(1, 1, 0).unit()
  let tangent = edge.pierce(Plane(axis, axis))
  assert_eq(tangent.length(), 1)
  assert_true((tangent[0] - 0.5).abs() < 1.0e-8)
  let cuts = edge.trim(0.9, 0.1).pierce(Plane(axis.scale(0.95), axis))
  assert_eq(cuts.length(), 2)
  for t in cuts {
    assert_true((curve.at(0.9 - 0.8 * t).point.dot(axis) - 0.95).abs() < 1.0e-8)
  }
  assert_true(edge.extrema(axis).any(k => (k - 0.5).abs() < 1.0e-9))
}
