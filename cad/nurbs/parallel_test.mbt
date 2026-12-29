///|
test "normal offset detects focal crossing even after both principal directions invert" {
  let b = @nurbs.bezier(2)
  let s = @nurbs.surface(
    b,
    b,
    [-1.0, 0, 1].map(x => {
      [-1.0, 0, 1].map(y => {
        point: @solid.v(x, y, x * x + y * y - 1),
        weight: 1,
      })
    }),
  )
  let mid = s.at(0.5, 0.5)
  assert_true((mid.curvature().1 - 1).abs() < 1.0e-10)
  for (d, tol) in [(1.0, 0.001), (2, 0.001), (-1, 0)] {
    assert_true(
      try {
        ignore(s.normal_offset(d, tol))
        false
      } catch {
        _ => true
      },
    )
  }
  let q = s.normal_offset(-0.1, 0.0001)
  let (x, y) = s.aligned(q)
  assert_true(x.u == y.u && x.v == y.v)
  for u in [0.075, 0.274, 0.701, 0.89] {
    for t in [0.033, 0.37, 0.59, 0.803] {
      let f = s.at(u, t)
      let (point, area) = s.area_sample(u, t)
      assert_true(point == f.point && area == f.du.cross(f.dv))
      assert_true(x.at(u, t).point.sub(f.point).length() < 1.0e-10)
      assert_true(
        y.at(u, t).point.sub(f.point).add(f.normal().scale(0.1)).length() <
        0.0001,
      )
    }
  }
}

///|
test "a steep extruded profile spends its offset grid on the curved direction" {
  let s = @nurbs.surface(
    @nurbs.bezier(10),
    @nurbs.basis(1, [0, 0, 0.5 + 9.75.sqrt() / 8, 1, 1]),
    Array::makei(11, i => {
      let x = if i % 2 == 0 { 521.5 } else { -502.5 }
      [-4.0, 9.75.sqrt(), 4].map(y => {
        point: @solid.v(x, y, 8 * i.to_double() / 10),
        weight: 1,
      })
    }),
  )
  for flip in [false, true] {
    let source = if flip { s.transpose() } else { s }
    let delta = if flip { -0.25 } else { 0.25 }
    let fit = source.normal_offset(delta, 0.001)
    let q = if flip { fit.transpose() } else { fit }
    assert_true(q.v.breaks() == s.v.breaks())
    for i in 0..<=512 {
      let u = i.to_double() / 512
      let f = s.at(u, 0.31)
      assert_true(
        q.at(u, 0.31).point.sub(f.point).sub(f.normal().scale(0.25)).length() <
        0.001,
      )
    }
  }
}
