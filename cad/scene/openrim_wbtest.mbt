///|
test "cutting first creates a bounded rolling path with the same material as cutting a finished loop" {
  let stock = rolling_stock(0.08, false)
  let key = boundary_for(stock).rolling_loops("part")[0].0
  let round = Form::Direct("soft", key, Fillet(0.3, []), stock)
  for x in [4.75, 5.25] {
    let tool = Form::Move(v(x, -1, -1), Feature("cut", Box(9, 12, 10)))
    let sharp = Form::Cut(stock, [tool])
    let body = boundary_for(sharp)
    let paths = body.rolling_chains("part")
    guard paths is [(pick, curves)] else { fail("Missing chain") }
    assert_eq(curves.length(), 2)
    assert_true(body.rolling_loops("part").is_empty())
    let revised = Form::Direct("soft", pick, Fillet(0.3, []), sharp)
    let after = boundary_for(revised)
    let before = boundary_for(Cut(round, [tool]))
    let a = after.properties().volume_mm3
    let b = before.properties().volume_mm3
    assert_true((a - b).abs() < 1.0e-8)
    assert_true(a < body.properties().volume_mm3)
    check_ball(after, 0.3, strips_expected=1)
    let opened = replay_round(revised, after)
    for result in [after, opened] {
      let mut ends = 0
      for k, e in result.edges {
        guard e.faces.any(i => {
          result.faces[i].surface is Spline(net) && net.u.degree == 8
        }) else {
          continue
        }
        if e.faces.any(i => result.faces[i].surface is Plane(_, _)) {
          ends += 1
          for j in 0..<=12 {
            let sample = result.trim_sample(k, j.to_double() / 12)
            assert_true(
              (sample.point.x - x).abs() < 1.0e-8 && sample.residual_mm < 1.0e-7,
            )
          }
        }
      }
      assert_eq(ends, 2)
    }
    if x == 4.75 {
      let other = body.edges.search_by(e => e.curve == curves[1]).unwrap()
      let second = body.bind("part", Edge, other)
      let reselected = boundary_for(
        Direct("soft", second, Fillet(0.3, []), sharp),
      )
      assert_true((reselected.properties().volume_mm3 - a).abs() < 1.0e-9)
    }
  }
}
