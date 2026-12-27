///|
test "curved stock keeps a hollow section, radial end trims, gusset and stock groups" {
  let m : CurvedMember = {
    radius: 50,
    degrees: 120,
    width: 8,
    depth: 6,
    wall: 1,
    trim_start: 4,
    trim_end: 5,
  }
  let g : Gusset = {
    width: 16,
    height: 20,
    thickness: 2,
    holes: [("bolt", 5, 5, 4)],
  }
  let forms = [
    Form::ArcMember(m),
    Move(v(0, 0, 20), ArcMember(m)),
    JointPlate(g),
    FoldedSheet(channel(2), false),
  ]
  let parts = forms.mapi((i, shape) => Component::{
    id: "stock" + i.to_string(),
    material: "steel",
    rgb: 1,
    presentation_only: false,
    shape,
  })
  let bodies = forms.map(boundary_for)
  let info = workshop(parts, bodies)
  assert_true(
    info.report
    is Some(
      {
        "curved_stock": [{ "quantity": 2, .. }],
        "joint_plates": [_],
        "developments": [
          { "bends": [_, _], "holes": [_, _, _], "reliefs": [_], .. },
        ],
        ..
      },
    ),
  )
  let flat = decode_scene(import_step(info.patterns[0].1).stringify())
  assert_true(
    (boundary_for(flat.objects[0].shape).properties().volume_mm3 -
    bodies[3].properties().volume_mm3).abs() <
    1.0e-6,
  )
  let saved = decode_scene(import_step(exported(forms)).stringify())
  for i, b in bodies {
    let volume = b.properties().volume_mm3
    if i < 2 {
      assert_true((volume - m.length() * 24).abs() < 1.0e-6)
    }
    if i == 2 {
      assert_true((volume - 320 + 8 * @math.PI).abs() < 1.0e-6)
    }
    assert_true(
      (boundary_for(saved.objects[i].shape).properties().volume_mm3 - volume).abs() <
      1.0e-6,
    )
  }
}
