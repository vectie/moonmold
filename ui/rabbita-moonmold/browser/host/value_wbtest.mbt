///|
test "host fixture lookups retain encoded values and allow absent fixtures" {
  let payload = "{\"name\":\"A&B\"}"
  let fixture = obj([
    ("env", obj([("MOONMOLD_BRIEF_HOST_FIXTURE", v(payload))])),
  ])
  assert_eq(text(fixture, "env.MOONMOLD_BRIEF_HOST_FIXTURE"), payload)
  assert_eq(text(fixture, "env.MOONMOLD_READER_HOST_FIXTURE"), "")
  assert_eq(text(obj([]), "env.MOONMOLD_BRIEF_HOST_FIXTURE"), "")
}

///|
test "optional fields preserve zero and handle missing or null cutouts" {
  let recipe = obj([("height", v(0)), ("cutout", absent)])
  assert_false(exists(opt(recipe, "cutout")))
  assert_false(exists(opt(recipe, "missing")))
  assert_true(exists(opt(recipe, "height")))
  assert_eq(number(opt(recipe, "height")), 0.0)
  assert_false(same(v("0"), v(0)))
}
