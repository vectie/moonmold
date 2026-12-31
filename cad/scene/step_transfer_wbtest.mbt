///|
test "preserve inch geometry and degree cones through placed reissue" {
  let shape : Form = Move(@solid.v(12, 7, 5), Cylinder(10, 6, 8, 32))
  let scene = import_step(exported([shape]))
  let pose = { ..@solid.rz(41), origin: @solid.v(31, -22, 13), }
  let tree = transfer_tree(scene, Map([("part0", pose)]))
  let assembly = assembly_scene(tree.stringify())
  let text = write_transfer(assembly, Some(tree), 25.4, @math.PI / 180)
  let (read, structure, mm, rad) = read_transfer(text)
  assert_eq(mm, 25.4)
  assert_true((rad - @math.PI / 180).abs() < 1.0e-12)
  let next = write_transfer(read, structure, mm, rad)
  assert_true(next.contains("CONVERSION_BASED_UNIT('INCH'"))
  let (again, graph, _, _) = read_transfer(next)
  assert_true(graph is Some({ "root": "assembly", .. }))
  let expected = boundary_for(shape).transform(pose).properties()
  let actual = boundary_for(decode_scene(again.stringify()).objects[0].shape).properties()
  assert_true(actual.centroid_mm.sub(expected.centroid_mm).length() < 1.0e-7)
  assert_true((actual.volume_mm3 - expected.volume_mm3).abs() < 1.0e-6)
}

///|
test "divergent occurrences do not overwrite a shared definition" {
  let data = @fs.read_file_to_string("fixtures/geometry/plate-pair.stp")
  let (scene, tree, mm, rad) = read_transfer(data)
  guard tree is Some(_) else { fail("Missing shared definitions") }
  let model = decode_scene(scene.stringify())
  let replay = write_transfer(scene, tree, mm, rad)
  let again = read_transfer(replay)
  assert_eq(
    decode_scene(again.0.stringify()).objects.map(p => p.id),
    model.objects.map(p => p.id),
  )
  let a = model.objects[0]
  model.objects[0] = { ..a, shape: Move(@solid.v(0, 0, 1), a.shape), }
  let blocked = try {
    ignore(write_transfer(Json(model), tree, mm, rad))
    false
  } catch {
    e => e.to_string().contains("divergent")
  }
  assert_true(blocked)
}

///|
test "periodic trims and fillets stay in spatial units while parameter curves keep their domains" {
  let box : Form = Box(40, 30, 10)
  let keys = boundary_for(box).catalog("part").edges
  let blend = Direct("finish", keys[0], Fillet(2, keys[1:].to_owned()), box)
  for
    data in [
      @fs.read_file_to_string("fixtures/kernel/occt-periodic.step"),
      exported([blend]),
      exported([rational_cylinder()]),
    ] {
    let (scene, tree, _, _) = read_transfer(data)
    let text = write_transfer(scene, tree, 10, 1)
    let again = read_transfer(text)
    let src = boundary_for(decode_scene(scene.stringify()).objects[0].shape)
    let dst = boundary_for(decode_scene(again.0.stringify()).objects[0].shape)
    assert_eq(src.faces.length(), dst.faces.length())
    assert_eq(src.edges.length(), dst.edges.length())
    assert_true(
      (dst.properties().volume_mm3 - src.properties().volume_mm3).abs() < 1.0e-5,
    )
  }
}
