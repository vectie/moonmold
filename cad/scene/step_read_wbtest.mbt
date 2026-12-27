///|
fn exported(forms : Array[Form]) -> String raise {
  let parts = forms.mapi((i, shape) => Component::{
    shape,
    id: "part" + i.to_string(),
    material: "steel",
    rgb: 1,
    presentation_only: false,
  })
  encode_step(parts, forms.map(f => boundary_for(f)))
}

///|
test "STEP reopens placed solids with a bore and re-exports a direct edit" {
  let forms = [drill(4, 50), Move(@solid.v(5, 10, -6), Cylinder(8, 8, 12, 32))]
  let scene = decode_scene(import_step(exported(forms)).stringify())
  assert_eq(scene.objects.length(), 2)
  for i, part in scene.objects {
    let a = boundary_for(forms[i])
    let b = boundary_for(part.shape)
    assert_eq(b.edges.length(), a.edges.length())
    assert_eq(b.faces.length(), a.faces.length())
    assert_true(
      (b.properties().volume_mm3 - a.properties().volume_mm3).abs() < 1.0e-6,
    )
    assert_true(b.bounds().0.sub(a.bounds().0).length() < 1.0e-6)
  }
  let part = scene.objects[0]
  let body = boundary_for(part.shape)
  let key = body.catalog("part").faces
  let top = body.faces
    .search_by(f => f.surface is Plane(p, n) && n.z.abs() > 0.9 && p.z > 5)
    .unwrap()
  let edit = Direct("g1", key[top], Offset(2), part.shape)
  let saved = decode_scene(import_step(exported([edit])).stringify())
  let volume = boundary_for(saved.objects[0].shape).properties().volume_mm3
  assert_true((volume - (1200 - 4 * @math.PI) * 8).abs() < 1.0e-6)
}

///|
test "STEP unit conversion, syntax, support failures and precision" {
  let file = exported([Box(4, 3, 2)])
  let cm = file
    .replace_all(old=".MILLI.", new=".CENTI.")
    .replace_all(old="DATA;", new="DATA; /* #0=(''); */")
  let s = decode_scene(import_step(cm).stringify())
  let b = boundary_for(s.objects[0].shape)
  assert_true((b.properties().volume_mm3 - 24000).abs() < 1.0e-6)
  for
    bad in [
      file.replace_all(old="PLANE(", new="UNSUPPORTED("),
      file.replace_all(old="ENDSEC;", new=""),
      file.replace_all(old="CLOSED_SHELL(", new="OPEN_SHELL("),
      file.replace_all(old=".MILLI.", new=".OTHER."),
      file.replace_all(old="DATA;", new="DATA;#1=POINT();"),
    ] {
    assert_true(
      try {
        ignore(import_step(bad))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "STEP round trip preserves cylindrical blends and spherical corners" {
  let box : Form = Box(40, 30, 10)
  let keys = boundary_for(box).catalog("part").edges
  let shape = Direct("finish", keys[0], Fillet(2, keys[1:].to_owned()), box)
  let step = exported([shape])
  let second = decode_scene(import_step(step).stringify())
  let body = boundary_for(second.objects[0].shape)
  assert_true(
    (body.properties().volume_mm3 - boundary_for(shape).properties().volume_mm3).abs() <
    1.0e-6,
  )
}

///|
#cfg(target="native")
test "STEP Open CASCADE plate retains seam, bore, units and face names" {
  let data = @fs.read_file_to_string("fixtures/geometry/plate.step")
  let shape = decode_scene(import_step(data).stringify()).objects[0].shape
  let body = boundary_for(shape)
  let names = body.catalog("part")
  assert_eq(body.faces.length(), 8)
  assert_true(
    (body.properties().volume_mm3 - (1200 - 16 * @math.PI) * 6).abs() < 1.0e-6,
  )
  let wall = names.faces.filter(f => f.owners == [["step/402/0"]])[0]
  let edited = Direct("g1", wall, Diameter(10), shape)
  let second = decode_scene(import_step(exported([edited])).stringify())
  let changed = boundary_for(second.objects[0].shape)
  assert_true(
    (changed.properties().volume_mm3 - (1200 - 25 * @math.PI) * 6).abs() <
    1.0e-6,
  )
}

///|
#cfg(target="native")
test "STEP repeated Open CASCADE definition expands to two editable occurrences" {
  let data = @fs.read_file_to_string("fixtures/geometry/plate-pair.stp")
  let parts = decode_scene(import_step(data).stringify()).objects
  assert_eq(parts.length(), 2)
  assert_true(parts[0].id != parts[1].id)
  let a = boundary_for(parts[0].shape)
  let b = boundary_for(parts[1].shape)
  assert_true((b.bounds().0.z - a.bounds().0.z - 14).abs() < 1.0e-7)
  let gap = a.clearance(b)
  assert_true((gap.gap_mm - 8).abs() < 1.0e-7)
  let rotated = data.replace_all(
    old="#22 = DIRECTION('',(1.,0.,-0.))",
    new="#22 = DIRECTION('',(0.,1.,0.))",
  )
  let right = decode_scene(import_step(rotated).stringify()).objects[1]
  assert_true((boundary_for(right.shape).bounds().1.y - 20).abs() < 1.0e-7)
}
