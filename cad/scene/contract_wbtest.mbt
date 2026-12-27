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
  p.run([root], None).bodies[root].unwrap()
}
