///|
test "finish shell follows the opening and variable rounds stay tangent after resizing" {
  let base = boundary_for(Feature("stock", Box(20, 16, 10)))
  let catalog = base.catalog("part")
  let opening = catalog.faces[base.faces
    .search_by(f => f.sources.contains("stock/top"))
    .unwrap()]
  let index = base.edges
    .search_by(e => e.curve.at(0).sub(e.curve.at(1)).z.abs() > 9)
    .unwrap()
  let rail = catalog.edges[index]
  let mut previous = None
  for h in [10.0, 15, 22] {
    let stock = Feature("stock", Box(20, 16, h))
    let forms : Array[Form] = [
      Finish("wall", opening, Shell(2), stock),
      Finish("rail", rail, VariableRound(1, 3), stock),
    ]
    let warm = compiled(forms, previous)
    let cold = compiled(forms, None)
    let expected : Array[Double] = [
      320 * h - 16 * 12 * (h - 2),
      320 * h - (1 - @math.PI / 4) * h * 13 / 3,
    ]
    for i, form in forms {
      let body = warm.exact.boundary(i)
      assert_eq(Json(body), Json(cold.exact.boundary(i)))
      body.validate()
      let props = body.properties()
      assert_true((props.volume_mm3 - expected[i]).abs() < 1.0e-7)
      let changed = boundary_for(Direct("grow", opening, Offset(1), form))
      let gain = if i == 0 {
        128.0
      } else {
        320.0 - (1 - @math.PI / 4) * 13 / 3
      }
      assert_true(
        (changed.properties().volume_mm3 - expected[i] - gain).abs() < 1.0e-7,
      )
      let mesh = body.mesh(density=24)
      assert_true(mesh.topology().orientation_errors == 0)
      let next = decode_scene(import_step(exported([form])).stringify())
      let restored = boundary_for(next.objects[0].shape).properties()
      assert_true((props.volume_mm3 - restored.volume_mm3).abs() < 1.0e-7)
      if i == 1 {
        guard body.faces.search_by(f => f.surface is Spline(_)) is Some(k) &&
          body.faces[k].surface is Spline(s) else {
          fail("Lost variable round")
        }
        for u in [0.0, 1] {
          let n = s.at(u, 0).normal()
          for t in [0.1, 0.5, 0.9, 1] {
            assert_true(s.at(u, t).normal().sub(n).length() < 1.0e-9)
          }
        }
      }
    }
    previous = Some(warm)
  }
  let stock = Feature("stock", Box(20, 16, 10))
  for
    bad in [
      Form::Finish("wall", opening, Shell(9), stock),
      Finish("rail", rail, VariableRound(1, 17), stock),
    ] {
    assert_true(
      try {
        ignore(boundary_for(bad))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "radius law follows an intermediate station and exact circular sections" {
  let stock = Form::Feature("stock", Box(20, 16, 10))
  let b = boundary_for(stock)
  let e = b.edges
    .search_by(e => e.curve.at(0).sub(e.curve.at(1)).z.abs() > 9)
    .unwrap()
  let key = b.catalog("part").edges[e]
  let shape = Form::Finish(
    "soft",
    key,
    RadiusLaw([(0, 1), (0.5, 3), (1, 1)]),
    stock,
  )
  let result = check_construction(shape)
  let edited = boundary_for(Direct("soft", key, VaryRadius(1, 3, 1), stock))
  assert_eq(Json(edited), Json(result))
  // Half profile with x = 2t is 1 + 3x - x³. Integral of
  // its square over [0,1] is 381/70.
  let loss = 10.0 * (1 - @math.PI / 4) * 381 / 70
  assert_true((3200.0 - result.properties().volume_mm3 - loss).abs() < 1.0e-7)
  for face in result.faces {
    if face.surface is Spline(s) {
      for t in [0.0, 0.2, 0.5, 0.85, 1] {
        let x = 2.0 * t.min(1 - t)
        let r = 1.0 + 3 * x - x * x * x
        for u in [0.0, 0.25, 0.5, 1] {
          let k = s.transpose().iso(t).at(u).curvature()
          assert_true((k * r - 1).abs() < 1.0e-9)
        }
      }
    }
  }
  for
    stations in [
      [(0.0, 1.0), (0.4, 0.0), (1.0, 1.0)],
      [(0, 1), (0.5, 17), (1, 1)],
    ] {
    assert_true(
      try {
        ignore(boundary_for(Finish("soft", key, RadiusLaw(stations), stock)))
        false
      } catch {
        _ => true
      },
    )
  }
}
