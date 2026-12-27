///|
fn off_center_peak(cx : Double, cy : Double) -> Form raise {
  let bx = [cx * cx, cx * (cx - 10), (cx - 10) * (cx - 10)]
  let by = [cy * cy, cy * (cy - 8), (cy - 8) * (cy - 8)]
  let poles = bx.mapi((i, x) => {
    by.mapi((j, y) => @nurbs.Pole::{
      point: v(i.to_double() * 5, j.to_double() * 4, 6 - 0.08 * (x + y)),
      weight: 1,
    })
  })
  let b = @nurbs.bezier(2)
  Feature("peak", SplinePad(@nurbs.surface(b, b, poles)))
}

///|
// A quadratic with a maximum away from the parameter grid. Near
// tangency the volume loss becomes smaller than integration error,
// so verify the cap incidence and the lifted trim radius directly.
test "grazing plane keeps an isolated loop through edits and reports point contact" {
  let roof = off_center_peak(4.75, 3.25)
  let volume = 80.0 * (6 - 0.08 * (164.0 / 12 + 0.25 * 0.25 + 0.75 * 0.75))
  let mut prior = None
  let mut saved = None
  for
    h in [
      0.2, 0.02, 0.002, 0.0002, 0.00002, 0.000002, 0.0000002, 0, -0.002, 0.002,
    ] {
    let shape = Form::Common(roof, Box(10, 8, 6 - h))
    let live = compiled([shape], prior)
    prior = Some(live)
    if h == 0 {
      assert_true(live.exact.values[live.exact.roots[0]] is Err(_))
      continue
    }
    let body = live.exact.boundary(0)
    body.validate()
    let removed = if h > 0 { @math.PI * h * h / 0.16 } else { 0.0 }
    assert_true(
      (body.properties().volume_mm3 - volume + removed).abs() < 1.0e-8,
    )
    if h < 0 {
      assert_eq(body.faces.length(), 6)
      continue
    }
    assert_eq(body.faces.length(), 7)
    let arcs = body.edges.filter(e => e.curve is Trace(_))
    assert_true(arcs.length() >= 2)
    let center = v(4.75, 3.25, 6 - h)
    let radius = (h / 0.08).sqrt()
    for arc in arcs {
      for k in 0..<=128 {
        let p = arc.curve.at(k.to_double() / 128)
        assert_true((p.z - center.z).abs() < 1.0e-7)
        assert_true((p.sub(center).length() - radius).abs() < 1.0e-7)
      }
    }
    if h == 0.002 {
      if saved is Some(old) {
        assert_eq(Json(body), old)
      }
      saved = Some(Json(body))
    }
  }
}

///|
test "grazing plane crosses the surface while touching an internal subdivision line" {
  for
    (cx, cy) in [
      (5.751, 5.3),
      (4.249, 5.3),
      (5.751, 2.7),
      (5.751, 5.2),
      (4.95, 5.301),
      (5.05, 5.301),
    ] {
    let shape = Form::Common(off_center_peak(cx, cy), Box(10, 8, 5.9998))
    let body = boundary_for(shape)
    let arcs = body.edges.filter(e => e.curve is Trace(_))
    assert_eq(arcs.length(), 2)
    for e in arcs {
      for i in 0..<=128 {
        let r = e.curve.at(i.to_double() / 128).sub(v(cx, cy, 5.9998)).length()
        assert_true((r - 0.05).abs() < 1.0e-7)
      }
    }
  }
}
