///|
fn sheet_line(a : Vec, b : Vec) -> @nurbs.Curve raise {
  @nurbs.curve(@nurbs.bezier(1), [
    { point: a, weight: 1, },
    { point: b, weight: 1, },
  ])
}

///|
test "reopen a named cylindrical sector sewn from turned and linear sheets" {
  let origin = v(0, 0, 0)
  let z = v(0, 0, 1)
  fn ring(r : Double) -> @brep.Sheet raise {
    Turn(sheet_line(v(r, 0, 0), v(r, 0, 6)), origin, z, 90)
  }
  fn cap(h : Double) -> @brep.Sheet raise {
    Turn(sheet_line(v(3, 0, h), v(5, 0, h)), origin, z, 90)
  }
  let faces : Array[(String, @brep.Sheet, Bool)] = [
    ("outside", ring(5), true),
    ("inside", ring(3), false),
    ("base", cap(0), true),
    ("lid", cap(6), false),
    ("start", Extrude(sheet_line(v(3, 0, 0), v(5, 0, 0)), v(0, 0, 6)), false),
    ("end", Extrude(sheet_line(v(0, 3, 0), v(0, 5, 0)), v(0, 0, 6)), true),
  ]
  let b = check_construction(Feature("elbow", Freeform(Sewn(faces))))
  assert_true((b.properties().volume_mm3 - 24 * @math.PI).abs() < 1.0e-6)
  assert_true(b.faces.any(f => f.sources.contains("elbow/inside")))
  ignore(faces.pop())
  assert_true(
    (Some(boundary_for(Freeform(Sewn(faces)))) catch { _ => None }) is None,
  )
}

///|
test "trim, untrim and thicken rebuild from the original editable sheet" {
  let base = @brep.Sheet::Extrude(
    sheet_line(v(0, 0, 0), v(0, 8, 0)),
    v(10, 0, 0),
  )
  let crop = @brep.Sheet::Trim(base, 0.1, 0.7, 0.25, 0.75)
  let restore = @brep.Sheet::Untrim(crop)
  for
    (recipe, area) in [
      (crop, 24.0),
      (restore, 80),
      (Offset(restore, 2, 0.001), 80),
      (Extend(base, 0.25), 180),
    ] {
    let f = Form::Freeform(SheetSkin(recipe, 1.5, 0.001))
    let b = check_construction(f)
    assert_true((b.properties().volume_mm3 - area * 1.5).abs() < 1.0e-6)
  }
  assert_true(
    (Some(@brep.Sheet::Untrim(base).build()) catch { _ => None }) is None,
  )
}
