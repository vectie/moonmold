///|
test "Gordon preserves independently weighted guides, knots and derivatives" {
  let us = [0.0, 0.37, 1]
  fn rail(t : Double, w : Double) -> @nurbs.Curve raise {
    @nurbs.curve(@nurbs.bezier(2), [
      { point: @solid.v(0, t, 2), weight: 2, },
      { point: @solid.v(4, t, 6), weight: w * 2, },
      { point: @solid.v(10, t, 3), weight: 2, },
    ])
  }
  let a = rail(0, 0.75).insert(0.49)
  let b = rail(8, 1.25)
  let rows = us.map(t => {
    @nurbs.curve(@nurbs.bezier(2), [
      { point: a.at(t).point, weight: 1, },
      { point: @solid.v(10 * t, 4, 7), weight: 0.5.sqrt(), },
      { point: b.at(t).point, weight: 1 + t, },
    ])
  })
  let s = @nurbs.network(us, rows, [0, 1], [a, b])
  for k in 0..<=40 {
    let t = k.to_double() / 40
    for i, u in us {
      let p = s.at(u, t)
      let q = rows[i].at(t)
      assert_true(p.point.sub(q.point).length() < 1.0e-10)
      assert_true(p.dv.sub(q.tangent).length() < 1.0e-9)
    }
    for j, g in [a, b] {
      let p = s.at(t, j.to_double())
      let q = g.at(t)
      assert_true(p.point.sub(q.point).length() < 1.0e-10)
      assert_true(p.du.sub(q.tangent).length() < 1.0e-9)
    }
    // Two guide stations give linear interpolation across v.
    let values = rows.map(c => c.at(t).point)
    let base = @nurbs.spline(us, values).at(t).point
    let correction = [a, b].map(g => {
      g.at(t).point.sub(
        @nurbs.spline(us, us.map(u => g.at(u).point)).at(t).point,
      )
    })
    let expected = base
      .add(correction[0].scale(1 - t))
      .add(correction[1].scale(t))
    assert_true(s.at(t, t).point.sub(expected).length() < 1.0e-10)
  }
}
