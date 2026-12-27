///|
test "a rational arch through a Gordon pad preserves analytic volume and both trims" {
  let stops = [0.0, 1]
  let rows = stops.map(x => {
    @nurbs.curve(@nurbs.bezier(2), [
      { point: v(10 * x, 0, 2), weight: 1, },
      { point: v(10 * x, 4, 6), weight: 0.6, },
      { point: v(10 * x, 8, 2), weight: 1, },
    ])
  })
  let guides = stops.map(y => {
    @nurbs.spline(stops, [v(0, 8 * y, 2), v(10, 8 * y, 2)])
  })
  let form = Form::Freeform(NetworkPad(stops, rows, stops, guides))
  let b = check_construction(form)
  let mean = 0.6 * (@math.atan(0.5) - 0.24) / 0.512
  assert_true((b.properties().volume_mm3 - 80 * (2 + 4 * mean)).abs() < 1.0e-7)
  assert_eq(b.edges.filter(e => e.curve is Rational(_, _, _)).length(), 2)
  assert_true(exported([form]).contains("RATIONAL_B_SPLINE_CURVE"))
}
