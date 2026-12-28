///|
fn accepts(text : String) -> Bool {
  try {
    ignore(decode_scene(text))
    true
  } catch {
    _ => false
  }
}

///|
test "strict scene contract rejects unknown keys, unsafe names and ambiguous requests" {
  let scene =
    #|{"schema":"vectie.moonmold.native-scene.v1","coordinate_frame":"z-up-right-handed","units":"mm",
    #|"objects":[{"id":"block","material":"grey","rgb":42,"presentation_only":false,"shape":["Box",2,4,8]}],
    #|"views":[{"name":"hero","width":128,"height":128,"eye":{"x":1,"y":1,"z":1},"up":{"x":0,"y":0,"z":1},"hide":[]}]}
  assert_true(accepts(scene))
  for
    (old, replacement) in [
      ("hero", "../hero"),
      ("128", "2049"),
      ("false", "true"),
      ("42", "42,\"extra\":0"),
      ("42", "42,\"rgb\":42"),
      ("Box", "Script"),
      ("\"units\":\"mm\"", "\"units\":\"m\""),
      ("\"hide\":[]", "\"hide\":[\"missing\"]"),
    ] {
    assert_false(
      accepts(scene.replace_all(old~, new=replacement)),
      msg=replacement,
    )
  }
}

///|
test "section solids require v2 even inside a transform or boolean" {
  let scene =
    #|{"schema":"vectie.moonmold.native-scene.v2","coordinate_frame":"z-up-right-handed","units":"mm",
    #|"objects":[{"id":"clip","material":"grey","rgb":42,"presentation_only":false,"shape":["Move",{"x":0,"y":0,"z":0},["Common",["Box",4,4,2],["Box",2,2,4]]]}],
    #|"views":[{"name":"hero","width":128,"height":128,"eye":{"x":1,"y":1,"z":1},"up":{"x":0,"y":0,"z":1},"hide":[]}]}
  let s = decode_scene(scene)
  assert_true((test_body(s.objects[0].shape).volume() - 8).abs() < 1.0e-6)
  assert_false(accepts(scene.replace_all(old=".v2", new=".v1")))
  assert_false(accepts(scene.replace_all(old="Common", new="Unknown")))
}

///|
fn test_body(shape : Form) -> @solid.Solid raise {
  let p = Program::new()
  let root = p.lower(shape, "sample", 0)
  p.run([root], None).polygon(root)
}

///|
test "v3 producer scopes, strict nested schemas and occurrence history" {
  let scene =
    #|{"schema":"vectie.moonmold.native-scene.v3","coordinate_frame":"z-up-right-handed","units":"mm",
    #|"objects":[{"id":"piece","material":"grey","rgb":42,"presentation_only":false,"shape":["Feature","stock",["Box",12,8,3]]}],
    #|"views":[{"name":"view","width":120,"height":120,"eye":{"x":1,"y":1,"z":1},"up":{"x":0,"y":0,"z":1},"hide":[]}]}
  let first = decode_scene(scene)
  for v in [".v1", ".v2"] {
    assert_false(accepts(scene.replace_all(old=".v3", new=v)))
  }
  assert_false(accepts(scene.replace_all(old="Feature", new="Evaluate")))
  let wider = decode_scene(scene.replace_all(old="12,8,3", new="16,8,3"))
  let report = transitions(first, wider).stringify()
  assert_true(report.contains("Modified") && report.contains("Preserved"))
  let replaced = decode_scene(scene.replace_all(old="piece", new="copy"))
  let changes = transitions(first, replaced).stringify()
  assert_true(changes.contains("deleted") && changes.contains("generated"))
  let twin = Feature("same", Box(10, 4, 2))
  assert_true(
    try {
      ignore(compiled([Join([twin, twin])], None))
      false
    } catch {
      e => e.to_string().contains("duplicate")
    },
  )
  let anonymous = boundary_for(drill(4, 0)).catalog("legacy")
  let key = anonymous.faces.filter(r => r.owners == [["~tool/barrel/0"]])[0]
  assert_true(
    try {
      ignore(anonymous.resolve(key))
      false
    } catch {
      e => e.to_string().contains("Anonymous")
    },
  )
}

///|
test "dense imported faces use the STEP budget without enlarging the ordinary scene allowance" {
  let scene = decode_scene(import_step(exported([Box(2, 3, 4)])).stringify())
  let part = scene.objects[0]
  guard part.shape is Imported(faces) else { fail("missing face data") }
  let payload = Json(faces).stringify().length()
  let plain = { ..scene, objects: [{ ..part, shape: Box(2, 3, 4), }], }
  assert_true(plain.within_budget(SCENE_LIMIT))
  assert_false(plain.within_budget(SCENE_LIMIT + 1))
  let wrapped = {
    ..part,
    shape: Move(@solid.v(5, 0, 2), Feature("plate", part.shape)),
  }
  let mixed = {
    ..scene,
    objects: [
      wrapped,
      { ..part, id: "other", shape: Cut(part.shape, [Box(1, 1, 1)]), },
    ],
  }
  assert_true(mixed.within_budget(SCENE_LIMIT + 2 * payload))
  assert_false(mixed.within_budget(SCENE_LIMIT + 2 * payload + 1))
  assert_false(mixed.within_budget(EXCHANGE_LIMIT + 1))
  assert_false(
    accepts(
      Json(scene).stringify().replace_all(old="unspecified", new="bad/part"),
    ),
  )
}
