///|
test "move a rational crossing with fixed derivatives and local support" {
  let c = curve(basis(2, [0, 0, 0, 0.42, 1, 1, 1]), [
    { point: v(0, 0, 1), weight: 1, },
    { point: v(2, 2, 4), weight: 0.65, },
    { point: v(3, 6, 2), weight: 1.7, },
    { point: v(4, 7, 1), weight: 1, },
  ])
  let ts = [0.0, 0.14, 0.3, 0.67, 1.0]
  let delta = v(0.7, -1, 3)
  for i, t in ts {
    let x = c.move_station(ts, i, delta)
    let y = x.move_station(ts, i, delta.scale(-1))
    assert_true(x.basis == y.basis)
    for j, u in ts {
      let p = c.at(u)
      let q = x.at(u)
      let expected = if i == j { p.point.add(delta) } else { p.point }
      assert_true(q.point.sub(expected).length() < 1.0e-10)
      assert_true(q.tangent.sub(p.tangent).length() < 1.0e-9)
      assert_true(q.acceleration.sub(p.acceleration).length() < 1.0e-8)
    }
    for n in 0..<=100 {
      let u = n.to_double() / 100
      let p = c.at(u).point
      assert_true(y.at(u).point.sub(p).length() < 1.0e-10)
      if u < ts[(i - 1).max(0)] ||
        u > ts[(i + 1).min(ts.length() - 1)] ||
        (u - 0.42) * (t - 0.42) < 0 {
        assert_true(x.at(u).point.sub(p).length() < 1.0e-10)
      }
    }
  }
}

///|
test "rational surface refinement preserves the parameterization" {
  let s = surface(
    bezier(3),
    bezier(2),
    Array::makei(4, i => {
      Array::makei(3, j => {
        point: v(i.to_double(), j.to_double(), (i * j).to_double()),
        weight: 1 + (i + j).to_double() / 3,
      })
    }),
  )
  let r = s
    .refine(along_u=true, knot=0.13)
    .refine(along_u=false, knot=0.8)
    .refine(along_u=false)
    .refine(along_u=true)
  for i in 0..<=10 {
    for j in 0..<=10 {
      let (u, t) = (i.to_double() / 10, j.to_double() / 10)
      assert_true(s.at(u, t).point.sub(r.at(u, t).point).length() < 1.0e-10)
    }
  }
}
