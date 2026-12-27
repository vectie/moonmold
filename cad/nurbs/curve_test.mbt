///|
test "weighted circular arc, projection and homogeneous refinement" {
  let q = @nurbs.curve(@nurbs.bezier(2), [
    { point: @solid.v(2, 0, 0), weight: 1, },
    { point: @solid.v(2, 2, 0), weight: 0.5.sqrt(), },
    { point: @solid.v(0, 2, 0), weight: 1, },
  ])
  let refined = q.insert(0.3).insert(0.7)
  assert_eq(refined.basis.continuity(0.3), 1)
  let lifted = refined.elevate()
  let (a, b) = refined.split(0.3)
  for i in 0..<=40 {
    let t = i.to_double() / 40
    let j = q.at(t)
    assert_true((j.point.length() - 2).abs() < 1.0e-12)
    assert_true((j.curvature() - 0.5).abs() < 1.0e-12)
    assert_true(j.tangent.dot(j.point).abs() < 1.0e-12)
    assert_true((refined.project(j.point.scale(1.5)) - t).abs() < 1.0e-10)
    let child = if t <= 0.3 { a.at(t / 0.3) } else { b.at((t - 0.3) / 0.7) }
    assert_true(j.point.sub(child.point).length() < 1.0e-12)
    for c in [lifted, refined] {
      let e = c.at(t)
      assert_true(e.point.sub(j.point).length() < 1.0e-12)
      assert_true(e.tangent.sub(j.tangent).length() < 1.0e-11)
      assert_true(e.acceleration.sub(j.acceleration).length() < 1.0e-10)
    }
  }
}
