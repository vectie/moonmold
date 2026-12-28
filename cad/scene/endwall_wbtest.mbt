///|
fn bored_crown(d : Double, top~ : Double = 2.4) -> Form raise {
  let cutter = Form::Move(
    v(5.25 + d / 2, 4, -1),
    Feature("boring", Cylinder(d, top, 9, 48)),
  )
  Cut(rolling_stock(0.08, false), [cutter])
}

///|
test "end both rails and the midline on the inside of a bore" {
  let stock = bored_crown(2.4)
  let original = boundary_for(stock)
  guard original.rolling_chains("part") is [(key, _)] else {
    fail("No bored crown")
  }
  let form = Form::Direct("soft", key, VaryRadius(0.12, 0.25, 0.16), stock)
  let body = boundary_for(form)
  assert_true(body.properties().volume_mm3 < original.properties().volume_mm3)
  let i = body.faces.search_by(f => f.sources.contains("soft/round/0")).unwrap()
  let line = body.rolling_midline(i)
  for t in [0.0, 1] {
    let p = line.at(t)
    let x = p.x - 6.45
    let y = p.y - 4
    assert_true(((x * x + y * y).sqrt() - 1.2).abs() < 1.0e-7)
  }
  check_step_traces(form, 8)
  ignore(replay_round(form, body))
}

///|
fn cross_wall() -> Form raise {
  let b = @nurbs.bezier(2)
  let net = [36.0, -36, 36].mapi((i, x2) => {
    [4.0, -16, 64].mapi((j, z2) => {
      let x = i.to_double() * 6 - 1
      let y = j.to_double() * 5
      @nurbs.Pole::{ point: v(x, y, 7 - 0.012 * x2 - 0.008 * z2), weight: 1, }
    })
  })
  Transform(
    { ..@solid.rx(-90), origin: v(0, -1, 8), },
    Feature("wall", SplinePad(@nurbs.surface(b, b, net))),
  )
}

///|
test "end a parabolic ridge on a crossing spline face" {
  let stock = Form::Common(ridge_stock(0), cross_wall())
  let original = boundary_for(stock)
  let paths = original.rolling_chains("part")
  assert_eq(paths.length(), 3)
  guard paths.search_by(p => p.1[0].at(0.5).y < 5) is Some(k) else {
    fail("No ridge")
  }
  let form = Form::Direct("soft", paths[k].0, Fillet(0.3, []), stock)
  let body = boundary_for(form)
  assert_true(body.properties().volume_mm3 < original.properties().volume_mm3)
  let i = body.faces.search_by(f => f.sources.contains("soft/round/0")).unwrap()
  let line = body.rolling_midline(i)
  let p = if line.at(0).y > 1 { line.at(0) } else { line.at(1) }
  assert_true(
    (p.y - 6 + 0.012 * (p.x - 5) * (p.x - 5) + 0.008 * (p.z - 6) * (p.z - 6)).abs() <
    1.0e-7,
  )
  check_step_traces(form, 6)
  for result in [body, replay_round(form, body)] {
    assert_true(
      (result.properties().volume_mm3 - cross_material(0.3)).abs() < 1.0e-7,
    )
  }
}

///|
// Integrate the wall depth in z analytically, then use Simpson's
// rule in x on each side of the circular contact with the parabola.
fn cross_material(r : Double) -> Double {
  let mut h = 0.0
  for _ in 0..<24 {
    let m = 0.5 + 0.08 * h
    h = r * m / (1.0 + m * m).sqrt()
  }
  let center = 6.0 - 0.5 * h - 0.04 * h * h - (r * r - h * h).sqrt()
  let mut volume = 0.0
  for (a, b) in [(0.0, h), (h, 5.0)] {
    let dx = (b - a) / 1024
    for i in 0..<=1024 {
      let x = a + i.to_double() * dx
      let z = if x < h {
        center + (r * r - x * x).sqrt()
      } else {
        6.0 - 0.5 * x - 0.04 * x * x
      }
      let u = z - 6
      let section = (6.0 - 0.012 * x * x) * z - 0.008 * (u * u * u + 216) / 3
      let k = if i == 0 || i == 1024 {
        1.0
      } else if i % 2 == 0 {
        2.0
      } else {
        4.0
      }
      volume += 2 * dx * k * section / 3
    }
  }
  volume
}

///|
test "tapered wall preserves axial heights at the spatial edge parameters" {
  let stock = bored_crown(2.4, top=3)
  let (key, _) = boundary_for(stock).rolling_chains("part")[0]
  let form = Form::Direct("soft", key, VaryRadius(0.12, 0.25, 0.16), stock)
  let body = boundary_for(form)
  check_step_traces(form, 8)
  ignore(replay_round(form, body))
}
