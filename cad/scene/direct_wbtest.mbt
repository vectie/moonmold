///|
test "direct native edits use exact inputs across density, placement, and STEP" {
  let plate : Form = Box(40, 30, 10)
  let names = boundary_for(plate).catalog("i1")
  let key = names.faces.filter(r => r.owners == [["~/top"]])[0]
  fn pushed(n : Double) -> Form {
    Direct("g1", key, Offset(n), plate)
  }
  let a = compiled([pushed(3)], None)
  let forms = [Move(@solid.v(90, 0, 0), pushed(3)), pushed(5)]
  let b = compiled(forms, Some(a))
  same_outputs(b, forms)
  assert_eq(b.exact.reused, 2)
  assert_eq(b.exact.executed, 2)
  assert_true((b.surface(1, "plate").volume - 18000).abs() < 0.000001)
  let cylinder : Form = Cylinder(8, 8, 10, 24)
  let wall = boundary_for(cylinder).catalog("i1").faces.filter(r => {
      r.owners == [["~/barrel/0"]]
    })[0]
  let d = Direct("size", wall, Diameter(12), cylinder)
  let part : Component = {
    shape: d,
    id: "i1",
    material: "steel",
    rgb: 1,
    presentation_only: false,
  }
  let body = boundary_for(d)
  let fine = boundary_for(
    Direct("size", wall, Diameter(12), Cylinder(8, 8, 10, 64)),
  )
  let step = encode_step([part], [body])
  assert_eq(encode_step([part], [fine]), step)
  assert_true(step.contains("CYLINDRICAL_SURFACE"))
  for bad in [pushed(-15), Direct("bad", wall, Offset(1), plate)] {
    let invalid = compiled([bad], Some(a))
    assert_true(
      try {
        ignore(invalid.surface(0, "bad"))
        false
      } catch {
        _ => true
      },
    )
  }
  same_outputs(a, [pushed(3)])
}
