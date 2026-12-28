///|
fn ridge_stock(bow : Double) -> Form raise {
  fn roof(sign : Double) -> Form raise {
    let b = @nurbs.bezier(2)
    let net = [25.0, -25, 25].mapi((i, x2) => {
      [16.0, -16, 16].mapi((j, y2) => {
        let x = 5.0 * i.to_double()
        let z = 6.0 + sign * 0.5 * (x - 5) - 0.04 * x2 + bow * y2
        @nurbs.Pole::{ point: v(x, j.to_double() * 4, z), weight: 1, }
      })
    })
    Feature(
      if sign > 0 {
        "east"
      } else {
        "west"
      },
      SplinePad(@nurbs.surface(b, b, net)),
    )
  }
  Common(roof(1), roof(-1))
}

///|
test "open ridge bounded by two different planes" {
  for bow in [0.0, 0.025] {
    let stock = ridge_stock(bow)
    let b = boundary_for(stock)
    let paths = b.rolling_chains("part")
    guard paths is [(key, _)] else { fail("Missing ridge") }
    let form = Form::Direct("edge", key, Fillet(0.3, []), stock)
    let result = boundary_for(form)
    assert_true(result.properties().volume_mm3 < b.properties().volume_mm3)
    if bow == 0 {
      assert_true(
        (result.properties().volume_mm3 - ridge_material(0.3)).abs() < 1.0e-8,
      )
    }
    ignore(replay_round(form, result))
  }
}

///|
// Integrate the original parabola up to its contact with the ball
// and the circular arc from there to the line of symmetry.
fn ridge_material(r : Double) -> Double {
  let mut h = 0.0
  for _ in 0..<24 {
    let m = 0.5 + 0.08 * h
    h = r * m / (1.0 + m * m).sqrt()
  }
  let d = (r * r - h * h).sqrt()
  let center = 6.0 - 0.5 * h - 0.04 * h * h - d
  let arc = center * h + (h * d + r * r * @math.asin(h / r)) / 2
  fn roof(x : Double) {
    6.0 * x - 0.25 * x * x - 0.04 * x * x * x / 3
  }
  16.0 * (roof(5) - roof(h) + arc)
}

///|
test "convex and concave open rounds keep end partitions in either support order" {
  let a = ridge_pad(false)
  let b = ridge_pad(true)
  for i, stock in [Form::Common(a, b), Common(b, a), Join([a, b]), Join([b, a])] {
    let original = boundary_for(stock)
    guard original.rolling_chains("part") is [(key, _)] else {
      fail("Missing path")
    }
    let f = Form::Direct("crown", key, Fillet(0.25, []), stock)
    let body = boundary_for(f)
    let volume = body.properties().volume_mm3
    let expected = if i < 2 { 120.69770661948284 } else { 133.12254029748024 }
    assert_true((volume - expected).abs() < 1.0e-8)
    check_ball(
      body,
      if i < 2 {
        0.25
      } else {
        -0.25
      },
      feature="crown",
      strips_expected=1,
    )
    assert_eq(volume < original.properties().volume_mm3, i < 2)
    ignore(replay_round(f, body))
  }
}
