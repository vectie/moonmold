///|
test "coupled vise finds the two millimetre cube between V44 report samples" {
  let d = vise_design()
  let block = Instance::{
    slot: "stop",
    group: 0,
    pose: @solid.translation(v(183, 14, 25)),
    source: Local(
      scene_objects(stock(["Feature", "box", ["Box", 2, 2, 2]], "block"))[0],
    ),
  }
  let t = d.timeline
  let model = rebuild(
    {
      ..t,
      instances: Some(t.copies() + [block]),
      gauges: Some([Clearance("handle", "stop")]),
    },
    None,
  )
  let request : Study = {
    first: "handle",
    second: "stop",
    joint: 0,
    channel: 0,
    start: 0,
    stop: -44,
    allow_touch: false,
  }
  let result = request.search(model)
  assert_true(result.contact is Some(hit) && hit.at > 0 && hit.at < 8.8)
  let motion = model.slider_review().unwrap()
  assert_true(motion is { "overlaps": 0, "interval_reviews": 1, .. })
  if @env.get_env_var("MOONMOLD_MOTION_EVIDENCE") is Some(dir) {
    @fs.write_string_to_file(dir + "/obstacle.json", motion.stringify(indent=2))
  }
}

///|
test "travel study is stored, reports a limit and can reject an unsupported path" {
  let s = paired()
  ignore(couple(s))
  s.action(OpenTool(Travel))
  let a = s.station.unwrap()
  a.picks.clear()
  a.choices[0] = 1
  a.values[2] = "-2"
  a.command(s, 1)
  a.command(s, 2)
  let reopened = Studio::new(s.journal(), 800, 600)
  assert_true(
    reopened.design.findings[0].evidence
    is { "first_observed_input": Number(at, ..), .. } &&
    at.abs() < 0.01,
  )
}
