///|
test "sheets split by station, sewn, thickened, reimported and edited" {
  guard roof(4, 1) is Feature(_, SplinePad(s)) else { fail("Missing roof") }
  let (u, c) = @brep.sheet_section(s, 4)
  let (l, r) = s.split(u)
  assert_true((u - 0.4).abs() < 1.0e-12)
  for t in [0.0, 0.2, 0.8, 1] {
    assert_true(c.at(t).point.sub(l.at(1, t).point).length() < 1.0e-9)
    assert_true(c.at(t).point.sub(r.at(0, t).point).length() < 1.0e-9)
  }
  let mut previous = None
  for h in [0.5, 2.0, 3.0] {
    let f = @solid.translation(@solid.v(0, 0, h))
    let shapes = [
      Form::Sheets([(l, l.placed(f)), (r, r.placed(f))]),
      Thicken(s, h),
    ]
    let warm = compiled(shapes, previous)
    let after = decode_scene(import_step(exported(shapes)).stringify())
    for i, item in after.objects {
      let b = warm.exact.boundary(i)
      b.validate()
      let p = b.properties()
      assert_true((p.volume_mm3 - 80 * h).abs() < 1.0e-7)
      let q = boundary_for(item.shape).properties()
      assert_true((q.volume_mm3 - p.volume_mm3).abs() < 1.0e-7)
      assert_true((q.area_mm2 - p.area_mm2).abs() < 1.0e-7)
      assert_true(b.mesh(density=16).topology().boundary_edges == 0)
      assert_eq(b.faces.length(), if i == 0 { 10 } else { 6 })
    }
    previous = Some(warm)
  }
  let up = @solid.translation(@solid.v(0, 0, 2))
  for
    bad in [
      Form::Sheets([]),
      Thicken(s, 0),
      Sheets([(s, s)]),
      Sheets([(s.placed(up), s)]),
      Sheets([(r, r.placed(up)), (l, l.placed(up))]),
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
