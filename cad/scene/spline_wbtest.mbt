///|
fn roof(h : Double, w : Double) -> Form raise {
  let b = @nurbs.bezier(2)
  let s = @nurbs.surface(
    b,
    b,
    [0.0, 5, 10].mapi((i, x) => {
      [0.0, 4, 8].mapi((j, y) => {
        let rise = if i == 1 && j == 1 { h } else { 0.0 }
        {
          point: @solid.v(x, y, 2 + rise),
          weight: if i == 1 {
            w
          } else {
            1.0
          },
        }
      })
    }),
  )
  Feature("crown", SplinePad(s))
}

///|
test "spline pad weighted and polynomial STEP replay, integral and live rebuild" {
  let mut old = None
  for w in [1.0, 0.6] {
    for h in [4.0, 9.0] {
      let shape = roof(h, w)
      let warm = compiled([shape, Box(1, 1, 1)], old)
      let cold = compiled([shape, Box(1, 1, 1)], None)
      if old is Some(_) {
        assert_true(warm.exact.reused >= 1)
      }
      let b = warm.exact.boundary(0)
      assert_eq(Json(b), Json(cold.exact.boundary(0)))
      b.validate()
      let m = b.properties()
      let height = 2.0 + h * w / (2 * (1 + w))
      assert_true((b.bounds().1.z - height).abs() < 1.0e-8)
      if h == 9 && w == 0.6 {
        assert_true(drawing(b, "crown").contains("Z 3.6875"))
      }
      assert_true(
        (m.centroid_mm.x - 5).abs() < 1.0e-9 &&
        (m.centroid_mm.y - 4).abs() < 1.0e-9,
      )
      if w == 1 {
        assert_true((m.volume_mm3 - 80 * (2 + h / 9)).abs() < 1.0e-8)
      } else {
        // Integrate the height field directly. For w = 3/5,
        // x/5-1 = 2s/(1.6+0.4s²), s = 2u-1. Integration by parts
        // followed by s = 2 tan(theta) gives this mean basis value.
        let mean = 0.6 * (@math.atan(0.5) - 0.24) / 0.512
        assert_true((m.volume_mm3 - 80 * (2 + h * mean / 3)).abs() < 1.0e-8)
      }
      let step = exported([shape])
      assert_eq(step.contains("RATIONAL_B_SPLINE_SURFACE"), w != 1)
      let back = decode_scene(import_step(step).stringify())
      let body = boundary_for(back.objects[0].shape)
      let p = body.properties()
      assert_true((m.volume_mm3 - p.volume_mm3).abs() < 1.0e-8)
      assert_true((m.area_mm2 - p.area_mm2).abs() < 1.0e-8)
      assert_true(body.faces.any(f => f.surface is Spline(_)))
      let mesh = b.mesh(density=24)
      assert_true(
        mesh.topology().boundary_edges == 0 &&
        mesh.topology().nonmanifold_edges == 0,
      )
      assert_true((mesh.volume() - m.volume_mm3).abs() < 0.01 * m.volume_mm3)
      old = Some(warm)
    }
  }
}

///|
test "spline pad preserves placement and rejects ambiguous controls" {
  let shape = roof(4, 1)
  let offset = @solid.v(-15, 6, 12)
  let placed = Move(offset, shape)
  let a = boundary_for(shape).properties()
  let b = boundary_for(
    decode_scene(import_step(exported([placed])).stringify()).objects[0].shape,
  ).properties()
  assert_true(a.centroid_mm.add(offset).sub(b.centroid_mm).length() < 1.0e-8)
  assert_true((a.volume_mm3 - b.volume_mm3).abs() < 1.0e-8)
  // The centre basis reaches only 1/4, so a pole at -1 mm leaves
  // 1.25 mm of material. At h = -8 the surface touches the floor.
  let dip = roof(-3, 1)
  let volume = 80.0 * (2 - 3.0 / 9)
  let valid = boundary_for(dip)
  assert_true((valid.properties().volume_mm3 - volume).abs() < 1.0e-8)
  let reopened = decode_scene(import_step(exported([dip])).stringify())
  let restored = boundary_for(reopened.objects[0].shape)
  assert_true((restored.properties().volume_mm3 - volume).abs() < 1.0e-8)
  for bad in [roof(-8, 1), roof(-9, 1), roof(4, 0.8)] {
    guard bad is Feature(_, SplinePad(net)) else { fail("Expected spline") }
    let row = net.net[1]
    if row[1].point.z > 0 {
      row[1] = { ..row[1], weight: 0.45, }
    }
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
