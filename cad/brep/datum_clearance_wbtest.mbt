///|
// The minimum is away from the corners, knot lines and centre.
// One control is below the floor even with positive clearance.
fn datum_dish(clearance : Double) -> @nurbs.Surface raise {
  fn square(a : Double) {
    [a * a, a * (a - 1), (1.0 - a) * (1.0 - a)]
  }
  @nurbs.surface(
    @nurbs.bezier(2),
    @nurbs.bezier(2),
    square(0.31).mapi((i, x) => {
      square(0.63).mapi((j, y) => {
        point: v(5 * i.to_double(), 4 * j.to_double(), clearance + x + y),
        weight: 1,
      })
    }),
  )
}

///|
test "control hull below the floor admits a strictly positive dish" {
  let net = datum_dish(0.09)
  assert_true(net.net[1][1].point.z < 0)
  let a = 0.31
  let b = 0.63
  let volume = 80.0 * (0.09 + 2.0 / 3 - a - b + a * a + b * b)
  for
    s in [
      net,
      net.refine(along_u=true, knot=0.21).refine(along_u=false, knot=0.77),
    ] {
    let part = spline_pad("dish", s)
    let body = part.body()
    body.validate()
    close(body.properties().volume_mm3, volume)
    close(cut_area(body.section(v(0, 0, 1), 0.04)), 80)
    let floor = block("floor", 10, 8, 0.04)
    close(part.combine(floor, Common).body().properties().volume_mm3, 3.2)
  }
}

///|
test "a narrow penetration, a kiss and sub-tolerance clearance cannot close a pad" {
  for height in [-0.000001, 0, EPS / 2] {
    let s = datum_dish(height)
    assert_true(s.at(0.5, 0.5).point.z > 0)
    let refused = try {
      ignore(spline_pad("low", s))
      false
    } catch {
      _ => true
    }
    assert_true(refused)
  }
}
