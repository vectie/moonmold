///|
test "play, stop on first touch and inspect two mm of interference without committing" {
  let s = paired()
  ignore(couple(s))
  let original = s.journal()
  s.action(OpenTool(Travel))
  let a = s.station.unwrap()
  a.values[2] = "-2"
  a.values[3] = "7"
  a.command(s, 1)
  a.key(s, 32)
  assert_true(a.playing)
  while a.playing {
    a.seek(s, a.frame + 1)
  }
  assert_eq(a.frame, 5)
  a.key(s, 1073741903)
  a.key(s, 1073741903)
  let shown = s.show()
  let n = penetration(shown.body("base"), shown.body("puck"))
  assert_true((n.unwrap() - 2).abs() < 1.0e-7)
  let paint = Paint::open(1234, 730)
  defer paint.close()
  let buttons = s.panel(paint)
  assert_true(buttons.any(b => b.action == CommandAction(80)))
  if @env.get_env_var("MOONMOLD_REVIEW_EVIDENCE") is Some(dir) {
    @fs.write_bytes_to_file(dir + "/travel.png", paint.canvas.png())
  }
  a.command(s, 0)
  assert_true(s.journal() == original && s.show().source == s.design.source)
}
