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

///|
test "edge corner exports analytic supports after a stock resize" {
  let box : Form = Box(40, 30, 10)
  let keys = boundary_for(box).catalog("i1").edges.filter(r => {
    r.owners.all(a => a == ["~/top"] || a == ["~/front"] || a == ["~/right"])
  })
  assert_eq(keys.length(), 3)
  for width in [40.0, 52.0] {
    let shape = Direct(
      "round",
      keys[0],
      Fillet(2, [keys[1], keys[2]]),
      Box(width, 30, 10),
    )
    let part : Component = {
      shape,
      id: "i1",
      material: "steel",
      rgb: 1,
      presentation_only: false,
    }
    let body = boundary_for(shape)
    let output = encode_step([part], [body])
    assert_true(output.contains("SPHERICAL_SURFACE"))
    assert_true(output.contains("CYLINDRICAL_SURFACE"))
    assert_eq(output, encode_step([part], [boundary_for(shape)]))
  }
}

///|
test "repair mixed radius corner through compilation and STEP readback" {
  let box = Form::Box(24, 15, 8)
  let b = boundary_for(box)
  fn edge(side : String) -> @brep.Reference raise {
    let i = b.catalog("part").edges
      .search_by(k => k.owners.contains(["~/top"]) && k.owners.contains([side]))
      .unwrap()
    b.bind("part", Edge, i)
  }
  let shape = Direct(
    "narrow",
    edge("~/right"),
    Fillet(1, []),
    Direct("wide", edge("~/front"), Fillet(3, []), box),
  )
  let step = exported([shape])
  let after = decode_scene(import_step(step).stringify())
  let body = boundary_for(after.objects[0].shape)
  body.validate()
  assert_true(
    (body.properties().volume_mm3 - boundary_for(shape).properties().volume_mm3).abs() <
    1.0e-6,
  )
  let old = compiled([shape], None)
  same_outputs(compiled([shape], Some(old)), [shape])
}
