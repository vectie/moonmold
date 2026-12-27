///|
fn section(
  a : @solid.Vec,
  b : @solid.Vec,
  c : @solid.Vec,
) -> @nurbs.Curve raise {
  @nurbs.curve(@nurbs.bezier(2), [a, b, c].map(point => { point, weight: 1, }))
}

///|
test "Coons patch interpolates four sides, exact subdomain and tangent match" {
  let a = @solid.v(0, 0, 0)
  let b = @solid.v(2, 0, 0)
  let c = @solid.v(0, 2, 0)
  let d = @solid.v(2, 2, 0)
  let bottom = section(a, @solid.v(1, 0, 1), b)
  let top = section(c, @solid.v(1, 2, 2), d)
  let left = section(a, @solid.v(0, 1, 1), c)
  let right = section(b, @solid.v(2, 1, 2), d)
  let s = @nurbs.fill(bottom, top, left, right)
  let crop = s.trim(0.25, 0.75, 0.2, 0.6)
  let strip = s.tangent_strip(0.5)
  let next = s.placed(@solid.translation(@solid.v(2, 0, 0))).match_start(s)
  for i in 0..<=10 {
    let t = i.to_double() / 10
    assert_true(s.at(t, 0).point.sub(bottom.at(t).point).length() < 1.0e-9)
    assert_true(s.at(t, 1).point.sub(top.at(t).point).length() < 1.0e-9)
    assert_true(s.at(0, t).point.sub(left.at(t).point).length() < 1.0e-9)
    assert_true(s.at(1, t).point.sub(right.at(t).point).length() < 1.0e-9)
    assert_true(
      s.at(0.25 + 0.5 * t, 0.2 + 0.4 * t).point
      .sub(crop.at(t, t).point)
      .length() <
      1.0e-9,
    )
    let j = s.at(1, t)
    assert_true(j.du.sub(next.at(0, t).du).length() < 1.0e-9)
    assert_true(j.point.sub(next.at(0, t).point).length() < 1.0e-9)
    assert_true(j.du.scale(0.5).sub(strip.at(0, t).du).length() < 1.0e-9)
  }
  let plane = @nurbs.ruled(
    section(a, @solid.v(0, 1, 0), c),
    section(b, @solid.v(2, 1, 0), d),
  )
  assert_eq(plane.plane_offset(3).at(0.5, 0.5).point.z, 3.0)
  assert_true(
    try {
      ignore(s.plane_offset(1))
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(s.trim(0.5, 0.2, 0, 1))
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(@nurbs.fill(top, bottom, left, right))
      false
    } catch {
      _ => true
    },
  )
}
