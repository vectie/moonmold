///|
test "ruling speed changes neither area nor oriented moments" {
  fn wall(speed : Double, twist : Double) -> @nurbs.Surface raise {
    @nurbs.surface(
      @nurbs.bezier(2),
      @nurbs.bezier(1),
      Array::makei(3, i => {
        let x = 1.5 * i.to_double()
        [
          { point: v(x, 0, 2), weight: 1, },
          { point: v(x, 4, 2 + x * twist), weight: speed * (1 + x), },
        ]
      }),
    )
  }
  fn measure(
    s : @nurbs.Surface,
    positive : Bool,
  ) -> (Double, Array[Double]) raise {
    let acc : Integral = { origin: v(0, 0, 0), moments: Array::make(10, 0.0), }
    let patch = skin(s, spline_wire(s), positive, ["rail"])
    (acc.spline(s, patch), acc.moments)
  }
  let (area, moments) = measure(wall(1024, 0), true)
  assert_true((area - 12).abs() < 1.0e-9)
  assert_true((moments[0] - 8).abs() < 1.0e-9)
  let (a, reference) = measure(wall(1, 0.5), true)
  for speed in [1024.0, 1.0 / 1024] {
    let s = wall(speed, 0.5)
    for (surface, positive) in [(s, true), (s.transpose(), false)] {
      let (b, actual) = measure(surface, positive)
      assert_true((b - a).abs() < 1.0e-9)
      for i, m in reference {
        assert_true((m - actual[i]).abs() < 1.0e-9)
      }
    }
  }
}

///|
test "a reversed partial rail still needs a point on the surface" {
  fn rail(y : Double, lift : Double) -> @nurbs.Curve raise {
    @nurbs.curve(@nurbs.bezier(2), [
      { point: v(0, y, 0), weight: 1, },
      { point: v(1, y, lift), weight: 2, },
      { point: v(2, y, 0), weight: 3, },
    ])
  }
  let sheet = @nurbs.ruled(rail(0, 0), rail(2, 0))
  for s in [Surface::Spline(sheet), Spline(sheet.transpose())] {
    for y in [0.0, 1.0, 2.0] {
      let c = Curve::Rational(rail(y, 0), 0.875, 0.25)
      assert_true(s.on_edge(c, 0.125))
      // A reversed STEP edge can arrive with reversed controls
      // even when its own parameter interval is increasing.
      let reverse = Curve::Rational(reversed_uv(rail(y, 0)), 0.125, 0.75)
      assert_true(near(reverse.at(0.125), c.at(0.125)))
      assert_true(s.on_edge(reverse, 0.125))
      assert_false(
        s.on_edge(Rational(reversed_uv(rail(y, 0.01)), 0.125, 0.75), 0.125),
      )
      assert_false(s.on_edge(Rational(rail(y, 0.01), 0.875, 0.25), 0.125))
    }
  }
}
