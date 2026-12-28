///|
// The sharp ridge is straight. Independent scalar contact on its two
// parabolas determines the sphere at every prescribed longitudinal Y.
test "varying spatial radius follows a sphere envelope away from fit stations" {
  let stock = ridge_stock(0)
  let (key, guides) = boundary_for(stock).rolling_chains("part")[0]
  let form = Form::Direct("soft", key, VaryRadius(0.2, 0.55, 0.3), stock)
  let body = boundary_for(form)
  let volume = body.properties().volume_mm3
  assert_true(volume > ridge_material(0.55) && volume < ridge_material(0.2))
  let y0 = guides[0].at(0).y
  for result in [body, replay_round(form, body)] {
    let mut count = 0
    for face in result.faces {
      guard face.surface is Spline(s) &&
        s.iso(0).poles.length() == 3 &&
        s.transpose().iso(0).poles.length() > 3 else {
        continue
      }
      count += 1
      for i in 0..<=34 {
        let t = i.to_double() / 34
        let (a, b, u) = if t < 0.5 {
          (0.2, 0.55, t * 2)
        } else {
          (0.55, 0.3, t * 2 - 1)
        }
        let r = a + (b - a) * u * u * u * (10 - 15 * u + 6 * u * u)
        let mut h = 0.0
        for _ in 0..<24 {
          let m = 0.5 + 0.08 * h
          h = r * m / (1.0 + m * m).sqrt()
        }
        let z = 6.0 - 0.5 * h - 0.04 * h * h - (r * r - h * h).sqrt()
        let center = v(5, y0 + (8 - 2 * y0) * t, z)
        for w in [0.0, 0.21, 0.52, 0.84, 1] {
          let f = s.at(t, w)
          let d = f.point.sub(center)
          assert_true((d.length() - r).abs() < 1.0e-8)
          assert_true(d.add(f.normal().scale(r)).length() < 1.0e-7)
        }
      }
    }
    assert_eq(count, 1)
  }
}

///|
test "periodic law survives a changed support and rejects a radius seam" {
  let stock = rolling_stock(0.08, false)
  let (key, _) = boundary_for(stock).rolling_loops("part")[0]
  let constant = boundary_for(Direct("soft", key, Fillet(0.01, []), stock))
  assert_eq(
    Json(constant),
    Json(boundary_for(Direct("soft", key, VaryRadius(0.01, 0.01, 0.01), stock))),
  )
  assert_true(
    try {
      ignore(
        boundary_for(Direct("soft", key, VaryRadius(0.01, 0.02, 0.015), stock)),
      )
      false
    } catch {
      _ => true
    },
  )
  for h in [0.08, 0.081] {
    let form = Form::Direct(
      "soft",
      key,
      VaryRadius(0.01, 0.02, 0.01),
      rolling_stock(h, false),
    )
    let body = boundary_for(form)
    ignore(replay_round(form, body))
    let mut low = 1.0
    let mut high = 0.0
    for face in body.faces {
      guard face.sources.any(s => s.has_prefix("soft/round/")) &&
        face.surface is Spline(s) else {
        continue
      }
      for k in 0..<=53 {
        let t = k.to_double() / 53
        let x = s.at(t, 0)
        let y = s.at(t, 1)
        let r = x.point.sub(y.point).length() /
          x.normal().sub(y.normal()).length()
        low = low.min(r)
        high = high.max(r)
        let center = x.point.add(x.normal().scale(r))
        for w in [0.21, 0.63, 1] {
          let f = s.at(t, w)
          assert_true(
            f.point.add(f.normal().scale(r)).sub(center).length() < 1.0e-7,
          )
        }
      }
    }
    assert_true((low - 0.01).abs() < 1.0e-5 && (high - 0.02).abs() < 1.0e-5)
  }
}

///|
test "nonuniform stations on a concave ridge add material and preserve both seams" {
  let stock = Form::Join([ridge_pad(false), ridge_pad(true)])
  let original = boundary_for(stock)
  let (key, _) = original.rolling_chains("part")[0]
  let form = Form::Finish(
    "soft",
    key,
    RadiusLaw([(0, 0.2), (0.31, 0.29), (0.7, 0.18), (1, 0.22)]),
    stock,
  )
  let body = boundary_for(form)
  assert_true(body.properties().volume_mm3 > original.properties().volume_mm3)
  ignore(replay_round(form, body))
  for
    law in [
      [(0.0, 0.1), (0.45, 0.3), (0.45, 0.2), (1, 0.1)],
      [(0.0, 0.1), (0.25, 0.0), (1, 0.1)],
      [(0.0, 0.1), (0.75, 0.2)],
    ] {
    assert_true(
      try {
        ignore(boundary_for(Finish("soft", key, RadiusLaw(law), stock)))
        false
      } catch {
        _ => true
      },
    )
  }
}
