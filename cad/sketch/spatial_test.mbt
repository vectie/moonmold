///|
test "spatial constraints solve shared points and retain the seed" {
  let p : @sketch.Spatial = {
    points: [
      (1, @solid.v(0, 0, 0)),
      (2, @solid.v(3, 0, 0)),
      (3, @solid.v(1, 3, 3)),
      (4, @solid.v(1, 1, 2)),
      (5, @solid.v(1, 2, 4)),
      (6, @solid.v(2, 1, 3)),
    ],
    free: [
      (3, X),
      (3, Y),
      (3, Z),
      (4, X),
      (4, Y),
      (4, Z),
      (5, Z),
      (6, Y),
      (6, Z),
    ],
    rules: [
      Angle(2, 1, 3, 90),
      Offset(1, 3, Z, 3),
      Length(1, 3, 5),
      Midpoint(4, 2, 3),
      OnPlane(5, 1, 2, 3),
      OnLine(6, 1, 2),
      Length(1, 3, 5),
    ],
    rail: Interpolate([1, 2, 3]),
  }
  let s = p.solve()
  assert_eq(s.freedom, 0)
  assert_eq(s.redundant, [7])
  for
    i, v in [
      @solid.v(0, 4, 3),
      @solid.v(1.5, 2, 1.5),
      @solid.v(1, 2, 1.5),
      @solid.v(2, 0, 0),
    ] {
    assert_true(s.points[i + 2].1.sub(v).length() < 1.0e-8)
  }
  assert_true(s.curve.at(1).point.sub(@solid.v(0, 4, 3)).length() < 1.0e-8)
  assert_eq(p.points[2].1.x, 1)
  let invalid : Array[Array[@sketch.Relation]] = [
    [Length(1, 2, 10)],
    [OnPlane(3, 1, 1, 2)],
    [Coincident(3, 22)],
    [Angle(1, 2, 3, -2)],
  ]
  for rules in invalid {
    let bad = { ..p, rules, }
    assert_true((Some(bad.solve()) catch { _ => None }) is None)
  }
  let under = { ..p, rules: [Coincident(4, 1)], }
  assert_eq(under.solve().freedom, 6)
}
