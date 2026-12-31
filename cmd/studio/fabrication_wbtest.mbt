///|
test "catalog stock previews, develops and reopens with an itemized cut list" {
  for k in 0..<6 {
    let s = if k == 5 { route_studio() } else { Studio::new(blank(), 800, 600) }
    s.action(OpenTool(Library))
    let a = s.station.unwrap()
    a.choices[0] = k
    a.defaults(0)
    if k == 5 {
      a.values[5] = "2"
    }
    if k == 0 {
      let paint = Paint::open(900 + LEFT + RIGHT, 600 + TOP + FOOT)
      defer paint.close()
      ignore(s.panel(paint))
      if @env.get_env_var("MOONMOLD_PARAMETER_EVIDENCE") is Some(dir) {
        @fs.write_bytes_to_file(dir + "/stock.png", paint.canvas.png())
      }
    }
    if k == 1 {
      a.values[6] = "2"
    }
    if k < 3 {
      a.command(s, 6)
      assert_true(a.flat)
      if k == 0 {
        let expected = (76.0 + @math.PI * 3.8) * 30 * 2
        assert_true(
          (s.draft.unwrap().parts[0].volume - expected).abs() < 1.0e-5,
        )
      }
    }
    a.command(s, 1)
    a.command(s, 2)
    let d = s.design
    assert_true(d.cut_list() is { "items": [{ "quantity": 1, .. }], .. })
    let reopened = Studio::new(s.journal(), 800, 600)
    assert_eq(reopened.design.source, d.source)
    if k == 0 {
      assert_true(
        (d.parts[0].volume - (76.0 + @math.PI * 4) * 30 * 2).abs() < 1.0e-5,
      )
      s.action(Inspect(0))
      s.action(OpenTool(Library))
      assert_eq(s.station.unwrap().editing, Some(0))
    }
  }
}

///|
test "parting edge candidates and editable hole presets" {
  let s = paired()
  let probe = Gauge::Survey(7, v(0, 0, 1), 0, 1).inspect(s.design)
  assert_true(
    probe.evidence is { "overlay": { "strokes": Array(edges), .. }, .. } &&
    edges.length() == 8,
  )
  let tool = Station::new(s, Drill)
  tool.choices[1] = 4
  tool.defaults(1)
  assert_eq(tool.values[0], "6.6")
}
