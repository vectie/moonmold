///|
test "inspect every face, review thin walls, invalidate on change and move a section" {
  let s = paired()
  let d = s.design
  let pull = v(0, 0, 1)
  let wall = Gauge::Survey(0, pull, 10, 2)
  let f = wall.inspect(d)
  assert_eq(f.disposition, "review")
  assert_true(
    f.evidence is { "data": Array(samples), .. } && samples.length() == 12,
  )
  let reviewed = rebuild({ ..d.timeline, gauges: Some([wall]), }, Some(d))
  let updated = reviewed.change(support(reviewed, 0, "plate/top"), Offset(-3))
  assert_true(updated.findings[0].evidence != f.evidence)
  let pairs = Gauge::Survey(6, pull, 20, 1).inspect(d)
  assert_true(
    pairs.evidence
    is { "data": [{ "distance": { "gap_mm": Number(gap, ..), .. }, .. }], .. } &&
    (gap - 10).abs() < 1.0e-6,
  )
  s.action(OpenTool(SurveyModel))
  let a = s.station.unwrap()
  let paint = Paint::open(800 + LEFT + RIGHT, 600 + TOP + FOOT)
  defer paint.close()
  for mode in 0..<=6 {
    a.choices[1] = mode
    a.command(s, 1)
    ignore(s.panel(paint))
    let overlay = s.overlay().unwrap()
    if mode == 4 {
      assert_true(overlay.zebra)
    }
    if mode == 5 {
      assert_true(!overlay.strokes.is_empty())
      a.key(s, 1073741906)
      assert_true(s.overlay().unwrap().strokes[0].0.z == 2.0)
    }
    if mode == 1 && @env.get_env_var("MOONMOLD_PARAMETER_EVIDENCE") is Some(dir) {
      @fs.write_bytes_to_file(dir + "/survey.png", paint.canvas.png())
    }
  }
}

///|
test "all-pair travel includes a separate obstacle and every sampled pose" {
  let s = paired()
  ignore(couple(s))
  let t = s.design.timeline
  let obstacle : Instance = {
    slot: "fixture",
    group: 0,
    source: Shared("puck"),
    pose: @solid.translation(v(35, 0, 0)),
  }
  let d = rebuild({ ..t, instances: Some([obstacle]), }, Some(s.design))
  let samples = d.trajectory(0, 0, 12, 2)
  assert_eq(samples.length(), 3)
  assert_true(
    samples.all(r => {
      r.pairs.length() == 3 &&
      r.pairs.any(p => p.second == "fixture" || p.first == "fixture")
    }),
  )
}
