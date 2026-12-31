///|
fn paired() -> Studio raise {
  guard stock(["Feature", "plate", ["Box", 80, 48, 12]], "base") is Object(doc) &&
    doc.get("objects") is Some(Array(items)) else {
    fail("fixture")
  }
  items.push({
    "id": "puck",
    "material": "steel",
    "rgb": 13539426,
    "presentation_only": false,
    "shape": [
      "Move",
      Json(v(90, 12, 0)),
      ["Feature", "rider", ["Box", 16, 16, 8]],
    ],
  })
  Studio::new(Json::object(doc), 800, 600)
}

///|
fn support(d : Design, part : Int32, tag : String) -> Pick raise {
  guard d.parts[part].body.faces.search_by(f => f.sources.contains(tag))
    is Some(index) else {
    fail("Missing " + tag)
  }
  { part, kind: Face, index, }
}

///|
fn couple(s : Studio) -> Station raise {
  s.action(OpenTool(Attach))
  let a = s.station.unwrap()
  a.picks.push(support(s.design, 0, "plate/top"))
  a.picks.push(support(s.design, 1, "rider/bottom"))
  a.choices[0] = 2
  a.values[0] = "5"
  a.command(s, 1)
  a.command(s, 2)
  a
}

///|
test "mate opposed planar faces and change the source height without losing the slider" {
  let s = paired()
  ignore(couple(s))
  let d = s.design
  let (low, high) = d.parts[1].body.bounds()
  assert_true(
    low.sub(v(32, 16, 17)).length() < 1.0e-6 &&
    high.sub(v(48, 32, 25)).length() < 1.0e-6,
  )
  let after = d.change(support(d, 0, "plate/top"), Offset(3))
  assert_true((after.parts[1].body.bounds().0.z - 20).abs() < 1.0e-6)
  s.accept(after)
  let r = Studio::new(@json.parse(s.journal().stringify()), 800, 600)
  assert_eq(r.design.source, after.source)
  assert_eq(r.design.rig.unwrap().mobility, 1)
  r.action(Undo)
  assert_eq(r.design.source, d.source)
}

///|
test "trace contact, reject out of range drive, detach and recover" {
  let s = paired()
  ignore(couple(s))
  s.action(OpenTool(Travel))
  let a = s.station.unwrap()
  a.values[2] = "-2"
  a.values[3] = "7"
  a.command(s, 1)
  assert_eq(a.samples.length(), 8)
  assert_true(a.samples[0].distance.contact is Separated)
  assert_true(a.samples[5].distance.contact is Touching)
  assert_true(a.samples[7].distance.contact is Interference)
  let paint = Paint::open(1234, 730)
  defer paint.close()
  ignore(s.panel(paint))
  if @env.get_env_var("MOONMOLD_STUDIO_EVIDENCE") is Some(dir) {
    @fs.write_bytes_to_file(dir + "/travel.png", paint.canvas.png())
  }
  let before = s.journal()
  s.action(OpenTool(Actuate))
  let b = s.station.unwrap()
  b.values[2] = "188"
  let rejected = try {
    b.command(s, 1)
    false
  } catch {
    _ => true
  }
  assert_true(rejected && s.draft is None && s.journal() == before)
  b.values[2] = "2"
  b.command(s, 1)
  b.command(s, 2)
  assert_true((s.design.parts[1].body.bounds().0.z - 14).abs() < 1.0e-7)
  s.action(OpenTool(Actuate))
  let c = s.station.unwrap()
  c.choices[0] = 3
  c.command(s, 1)
  c.command(s, 2)
  assert_true(s.design.timeline.joints().is_empty())
}
