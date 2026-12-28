///|
test "certify a nonlinear speed change across unrelated knot partitions" {
  fn p(x : Double, y : Double) -> @nurbs.Pole {
    { point: v(x, y, 0), weight: 1, }
  }
  // A(t)=(t,t²), B(s)=A((s+s²)/2). Only the middle pole
  // of B departs from the exact quartic, inside model tolerance.
  let a = @nurbs.curve(@nurbs.bezier(2), [p(0, 0), p(0.5, 0), p(1, 1)]).insert(
    0.31,
  )
  fn fit(d : Double) -> @nurbs.Curve raise {
    @nurbs.curve(@nurbs.bezier(4), [
      p(0, 0),
      p(0.125, 0),
      p(1.0 / 3, 1.0 / 24 + d),
      p(0.625, 0.25),
      p(1, 1),
    ])
    .insert(0.27)
    .insert(0.79)
  }
  let close = fit(EPS * 1.25)
  assert_false(equivalent_path(a, close))
  assert_true(sheet_boundaries_agree([a], [close]))
  assert_true(sheet_boundaries_agree([close], [a]))
  let changed = fit(EPS * 4)
  assert_false(sheet_boundaries_agree([a], [changed]))
  assert_false(sheet_boundaries_agree([changed], [a]))
}

///|
test "the two chord departures share one distance budget" {
  fn bow(y : Double) -> @nurbs.Curve raise {
    @nurbs.curve(
      @nurbs.bezier(3),
      [v(0, 0, 0), v(1, y, 0), v(2, y, 0), v(3, 0, 0)].map(point => {
        point,
        weight: 1.0,
      }),
    )
  }
  let a = bow(0.9 * EPS)
  let b = bow(-0.9 * EPS)
  assert_true(straight_portion(a) && straight_portion(b))
  assert_false(sheet_boundaries_agree([a], [b]))
  assert_true(sheet_boundaries_agree([a], [bow(-0.2 * EPS)]))
}
