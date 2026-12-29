///|
// The stationary ridge is tilted. Reverse the sign of the leading
// term to turn an isolated extremum into two genuine crossing arms.
test "the complete transverse term distinguishes a flat extremum from a crossing" {
  for k in 2..<=4 {
    fn gap(a : Double) -> @nurbs.Surface raise {
      let s = tangent_roof(0.375, a, 0.125, k)
      @nurbs.surface(
        s.u,
        s.v,
        s.net.map(row => row.map(p => { ..p, point: p.point.sub(v(0, 0, 4)), })),
      )
    }
    let isolated = gap(-0.5)
    guard flat_extremum(isolated, -1) is Some(p) else {
      fail("Missing stationary point of order " + (2 * k).to_string())
    }
    assert_true(near(p, v(0.375, 0.5, 0)))
    assert_true(flat_extremum(gap(0.5), -1) is None)
    // Negative constant on the centre alone is insufficient. The
    // mixed term here is large enough to produce a pair of roots.
    assert_true(flat_extremum(gap(-0.001), -1) is None)
  }
}

///|
// A small real turn precedes a stationary end. Moving the same
// span away from the origin must not insert another stationary point.
test "translated cubic keeps its interior extremum and its end station" {
  let y = [
    0.9189845188154072, 0.9189845696594736, 0.9189845563960262, 0.9189845563960262,
  ]
  for offset in [0.0, -y[0], 100.0] {
    let c = @nurbs.curve(
      @nurbs.bezier(3),
      y.mapi((i, z) => { point: v(i.to_double(), z + offset, 0), weight: 1, }),
    )
    let path = Curve::Rational(c, 0, 1)
    guard path.extrema(v(0, 1, 0)) is [0, t, 1] else {
      fail("Wrong extremum count")
    }
    assert_true(t > 0.65 && t < 0.67)
  }
}
