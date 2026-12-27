///|
test "rational fill, loft and ruled sheet preserve distinct edge bases" {
  fn arc(z : Double) -> @nurbs.Curve raise {
    @nurbs.curve(@nurbs.bezier(2), [
      { point: @solid.v(2, 0, z), weight: 1, },
      { point: @solid.v(2, 2, z), weight: 0.5.sqrt(), },
      { point: @solid.v(0, 2, z), weight: 1, },
    ])
  }
  let a = arc(0)
  let b = arc(5).insert(0.3)
  let l = @nurbs.spline([0, 1], [a.at(0).point, b.at(0).point])
  let r = @nurbs.spline([0, 1], [a.at(1).point, b.at(1).point])
  let ts = [0.0, 1]
  let recipes : Array[@brep.Sheet] = [
    Fill(a, b, l, r),
    Swap(Rule(a, b)),
    Swap(Loft(ts, [a, b])),
    Network(ts, [l, r], ts, [a, b]),
  ]
  for recipe in recipes {
    let s = recipe.build()
    for i in 0..<=20 {
      let u = i.to_double() / 20
      let p = s.at(u, 0.37).point
      assert_true((p.z - 1.85).abs() < 1.0e-9)
      assert_true((p.x * p.x + p.y * p.y - 4).abs() < 1.0e-9)
    }
  }
}

///|
test "negative multi-span turn uses the requested offset axis" {
  let c = @nurbs.spline([0, 1], [@solid.v(5, 4, 0), @solid.v(5, 4, 3)])
  let o = @solid.v(3, 4, 0)
  let z = @solid.v(0, 0, 2)
  let sheet = @brep.Sheet::Turn(c, o, z, -270)
  let s = sheet.build()
  for i in 0..<=30 {
    let p = s.at(i.to_double() / 30, 0.3).point.sub(o)
    assert_true((p.x * p.x + p.y * p.y - 4).abs() < 1.0e-9)
  }
  assert_true(s.at(1, 0).point.sub(@solid.v(3, 6, 0)).length() < 1.0e-9)
  assert_true(
    (Some(@brep.Sheet::Turn(c, o, z, 361).build()) catch { _ => None }) is None,
  )
}
