///|
fn return_gap(g : Double) -> @nurbs.Surface raise {
  let net = [1.0, -1.0 / 3, -1.0 / 3, 1.0]
  let cube = [-1.0, 1.0, -1.0, 1.0]
  @nurbs.surface(
    @nurbs.bezier(3),
    @nurbs.bezier(3),
    net.mapi((i, f) => {
      net.mapi((j, h) => {
        let z = (cube[i] - (1 + g * f) * h + 2 * cube[j]) / 4
        { point: v(0, 0, z), weight: 1.0, }
      })
    }),
  )
}

///|
test "the remote branch returns over the same section as the two cusp arms" {
  for g in [0.25, 0.5, 0.75] {
    let s = return_gap(g)
    guard coupled_cusp(s) is None && coupled_paths(s) is Some(([uv], true)) else {
      fail("Expected one connected return")
    }
    let c = Curve::Rational(uv, 0, 1)
    // F(0,y) has a double root at y=0 and a simple root at y=1/2.
    assert_true(c.parameter(v(0.5, 0.5, 0)) is Some(_))
    assert_true(c.parameter(v(0.5, 0.75, 0)) is Some(_))
    let plane = Surface::Plane(v(0.6, 0, 0), v(1, 0, 0))
    let roots = c.pierce(plane)
    assert_eq(roots.length(), 3)
    for t in roots {
      let p = c.at(t)
      close(p.x, 0.6)
      close(s.at(p.x, p.y).point.z, 0)
    }
  }
}

///|
test "a knot through a regular return does not change the component count" {
  let s = return_gap(0.5)
    .refine(along_u=true, knot=0.375)
    .refine(along_u=false, knot=0.625)
  guard coupled_paths(s) is Some(([uv], true)) else {
    fail("Missing joined path")
  }
  let c = Curve::Rational(uv, 0, 1)
  assert_true(c.parameter(v(0.5, 0.75, 0)) is Some(_))
  for i in 0..<=100 {
    let p = c.at(i.to_double() / 100)
    close(s.at(p.x, p.y).point.z, 0)
  }
}

///|
// The upper arm returns to the same vertex. Both lower arms
// end at the rim. An inserted knot must not split the return.
test "a regular fold can reconnect two arms at one tangential contact" {
  let square = [1.0, -1.0 / 3, -1.0 / 3, 1]
  let cube = [-1.0, 1, -1, 1]
  let gap = @nurbs.surface(
    @nurbs.bezier(4),
    @nurbs.bezier(3),
    Array::makei(5, i => {
      square.mapi((j, y) => {
        let x = if i % 2 == 0 { 1.0 } else { -1.0 }
        { point: v(0, 0, x / 8 - y / 2 + 0.6 * cube[j]), weight: 1.0, }
      })
    }),
  )
  for s in [gap, gap.refine(along_u=true, knot=0.375)] {
    guard coupled_paths(s) is Some((paths, true)) else {
      fail("Missing tangential return")
    }
    assert_eq(paths.length(), 3)
    let tip = v(0.5, 0.5, 0)
    let mut arms = 0
    let mut rings = 0
    for path in paths {
      let start = near(tip, path.at(0).point)
      let end = near(tip, path.at(1).point)
      assert_true(start || end)
      if start && end {
        rings += 1
        let c = Curve::Rational(path, 0, 1)
        let top = v(0.5, 0.5 + 5.0 / 12, 0)
        guard c.parameter(top) is Some(t) else { fail("Missing top of return") }
        assert_true(near(c.at(t), top))
        assert_true(c.parameter(v(0.5, 0.75, 0)) is None)
      } else {
        arms += 1
      }
      assert_true(lift_trim(s, path).poles.all(p => p.point.z.abs() < EPS / 8))
    }
    assert_eq(arms, 2)
    assert_eq(rings, 1)
  }
}
