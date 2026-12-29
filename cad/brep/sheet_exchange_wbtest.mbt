///|
test "degree reduction bounds a complete weighted strip across shared subspans" {
  let rows = [0.0, 2, 4].map(y => {
    @nurbs.curve(
      @nurbs.bezier(27),
      Array::makei(28, i => {
        let x = i.to_double() / 27
        let bump = if i == 13 && y == 2 { 3.0 } else { 0.0 }
        { point: v(x, y, x * x + bump), weight: 1 + x * y, }
      }),
    )
  })
  let (fit, error) = exchange_rows(rows)
  assert_true(error > 0 && error <= 1.0e-9)
  assert_true(fit[0].basis.breaks().length() > 2)
  for i, c in fit {
    assert_true(c.basis == fit[0].basis && c.poles.all(p => p.weight > 0))
    assert_true(c.poles[0] == rows[i].poles[0])
    assert_true(c.poles.last() == rows[i].poles.last())
  }
  let a = @nurbs.bezier_rows(rows)
  let b = @nurbs.bezier_rows(fit)
  for i in 0..<=12 {
    for j in 0..<=83 {
      let u = i.to_double() / 12
      let t = j.to_double() / 83
      assert_true(
        a.at(u, t).point.sub(b.at(u, t).point).length() <= error + 1.0e-13,
      )
    }
  }
  // Equal endpoints on all three rails cannot conceal a change inside.
  let bad = rows.copy()
  bad[1] = @nurbs.curve(
    rows[1].basis,
    rows[1].poles.mapi((i, p) => {
      if i == 13 {
        { ..p, weight: 2 * p.weight, }
      } else {
        p
      }
    }),
  )
  assert_true(exchange_error(rows, bad) > 1)
}

///|
test "both tensor directions reduce without losing an interior bulge" {
  let basis = @nurbs.bezier(26)
  let net = @nurbs.surface(
    basis,
    basis,
    Array::makei(27, i => {
      Array::makei(27, j => {
        let x = i.to_double() / 26
        let y = j.to_double() / 26
        { point: v(x, y, x * (1 - x) * y * (1 - y)), weight: 1 + x * y, }
      })
    }),
  )
  let (copy, bound) = exchange_net(net)
  assert_true(copy.u.degree <= 25 && copy.v.degree <= 25 && bound <= 2.0e-9)
  for i in 0..<=20 {
    for j in 0..<=20 {
      let u = i.to_double() / 20
      let t = j.to_double() / 20
      assert_true(
        net.at(u, t).point.sub(copy.at(u, t).point).length() <= bound + 1.0e-13,
      )
    }
  }
  let (unchanged, zero) = exchange_net(copy)
  assert_true(unchanged == copy && zero == 0)
}

///|
test "different degrees require agreement across the whole strip and trim" {
  let c = @nurbs.curve(@nurbs.bezier(2), [
    { point: v(0, 0, 0), weight: 1, },
    { point: v(1, 0, 1), weight: 2, },
    { point: v(2, 0, 0), weight: 1, },
  ])
  let elevated = c.elevate()
  let bad = elevated.poles.copy()
  bad[1] = { ..bad[1], point: bad[1].point.add(v(0, 0, 0.01)), }
  let wrong = @nurbs.curve(elevated.basis, bad)
  let b = @nurbs.ruled(c, c.placed(@solid.translation(v(0, 1, 0))))
  let a = b.refine(along_u=false)
  assert_true(same_exchange_strip(a, b))
  assert_true(same_exchange_strip(a.transpose(), b.transpose()))
  assert_true(equivalent_path(c, elevated))
  assert_false(equivalent_path(c, wrong))
  assert_false(same_exchange_strip(@nurbs.ruled(wrong, a.iso(1)), b))
}

///|
test "an outlying trim point rules out a stale sheet before subdivision" {
  let (tube, _) = wrapped_cut(0)
  let tool = window_tool(0.8, 0.6, -4)
  fn piece(s : Sheet, index : Int32) -> Body raise {
    let d = tube.divide(s)
    let selected = Sheet::Divide(tube, s, true, d.second[index].key)
    construct("window", SheetSkin(selected, 0.25, 0.001)).body()
  }
  // The inner plug has a near-coincident UV knot and cell crossing.
  for i in [0, 1] {
    let original = piece(tool, i)
    let shifted = piece(Shift(tool, v(0.16, 0.12, 0)), i)
    assert_false(trim_outside_body(original, original))
    assert_false(
      trim_outside_body(
        original,
        original.transform(@solid.translation(v(0, EPS / 2, 0))),
      ),
    )
    assert_true(trim_outside_body(original, shifted))
  }
}
