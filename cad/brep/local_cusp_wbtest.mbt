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
