///|
fn radial_roof(
  n : Int32,
  gain : Double,
  mix~ : Double = 0,
) -> @nurbs.Surface raise {
  let x = [-0.375, 0.625]
  let y = [-0.5625, 0.4375]
  let xx = bernstein_product(x, x)
  let yy = bernstein_product(y, y)
  let r = Net::Net(
    xx.mapi((i, u) => {
      yy.mapi((j, w) => {
        u + w + mix * (i.to_double() / 2 - 0.375) * (j.to_double() / 2 - 0.5625)
      })
    }),
  )
  let mut a = Net::Net([[1.0]])
  for _ in 0..<n {
    a = a.product(r)
  }
  let b = @nurbs.bezier(n * 2)
  @nurbs.surface(
    b,
    b,
    a.0.mapi((i, row) => {
      row.mapi((j, h) => {
        point: v(
          10 * i.to_double() / (2 * n).to_double(),
          8 * j.to_double() / (2 * n).to_double(),
          3 + gain * h,
        ),
        weight: 1,
      })
    }),
  )
}

///|
test "isolated flat contact with zero Hessian" {
  for n in [2, 3] {
    for gain in [1.0, -1] {
      let s = radial_roof(n, gain)
      let f = radial_roof(n, 0)
      let hit = sheet_intersection(s, f)
      assert_eq(hit.touches.length(), 1)
      assert_eq(hit.curves.length(), 0)
      assert_true(near(hit.touches[0].point, v(3.75, 4.5, 3)))
      let body = spline_pad("radial", s).body()
      let (loops, points) = body.section_with_contacts(v(0, 0, 1), 3)
      assert_eq(points.length(), 1)
      assert_true(near(points[0].point, v(3.75, 4.5, 3)))
      assert_eq(loops.length(), if gain > 0 { 1 } else { 0 })
    }
  }
}

///|
test "a flat contact opens into an elliptical section" {
  for n in [2, 3] {
    for gain in [1.0, -1] {
      let s = radial_roof(n, gain)
      let body = spline_pad("radial", s).body()
      let h = @math.pow(0.0625, n.to_double())
      let cut = body.section(v(0, 0, 1), 3 + gain * h)
      let area = @math.PI * 5
      assert_eq(cut.length(), if gain > 0 { 2 } else { 1 })
      assert_true(
        (cut_area(cut) - (if gain > 0 { 80 - area } else { area })).abs() <
        0.00001,
      )
    }
  }
}

///|
test "contacts of orders seven through ten keep both sectors" {
  for n in [7, 8, 9, 10] {
    let gain = if n == 10 { 18.0 } else { 5.0 }
    check_contact(n, 0.5, 1, -gain)
    check_contact(n, 0.5, 1, gain)
  }
}

///|
test "a shifted plane, crossing zero lines and a zero ridge fail the isolated point proof" {
  for
    (m, passes) in [
      (0.0, true),
      (0.5, true),
      (-1.0, true),
      (2.0, false),
      (2.25, false),
    ] {
    let net = radial_roof(2, 1, mix=m)
    for h in [3.0, 3.0 - 4.0e-13, 3.0 + 4.0e-13] {
      let field = SectionField::new(
        net,
        Plane(v(0, 0, h), v(0, 0, 1)),
        common=true,
      )
      guard field.numerator() is Some(gap) else { fail("No polynomial") }
      assert_eq(homogeneous_extremum(gap, 1) is Some(_), passes && h == 3)
    }
  }
}

///|
test "high grazing across curved stations" {
  for k in [6, 7, 8] {
    for gain in [1.0, -1] {
      let s = bent_station(k, gain)
      let body = spline_pad("bent", s).body()
      let loops = body.section(v(0, 0, 1), 3)
      let fraction = if k % 2 == 0 { 1.0 } else { 2.0 / 3 }
      close(
        cut_area(loops),
        80 * (if gain > 0 { fraction } else { 1 - fraction }),
      )
    }
  }
}

///|
test "a rounded wall span recovers the simple companion of a triple root" {
  // Right end of z = 3 + 5(v-a)^3(v-a-(u-1/2)^9), a = 0.38 + 0.04u,
  // converted independently from powers to Bernstein coefficients.
  let row = [
    3.156308315625, 2.7845763234375003, 3.296895112500003, 2.590823276562505, 3.563919409375004,
  ].map(z => z - 3)
  guard station_roots(row, noise=1.0e-12) is [x, y] &&
    companion_root(row, x, y, 1.0e-13) is Some((1, t)) else {
    fail("Missing companion")
  }
  assert_true((t - (0.42 + 1.0 / 512)).abs() < 1.0e-11)
  row[2] += 1.0e-10
  assert_true(companion_root(row, x, y, 1.0e-13) is None)
}
