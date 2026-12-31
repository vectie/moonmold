///|
test "active size survives journal reload, probes and deliberate save or detach" {
  let s = open_design("fixtures/studio/mounting-rails.mold.json", 800, 600)
  let j = s.propose(
    read_record("fixtures/studio/rails.configuration.json"),
    true,
  )
  let d = Studio::new(j, 800, 600).design
  assert_eq(d.timeline.active_size, Some("Pilot"))
  assert_true(d.probe_value("Pitch", 28) is Some(_))
  let next = d.revise([Set("Pitch", 24)])
  assert_eq(next.effects().length(), 8)
  assert_eq(
    next.source,
    d.revise([ConfigureInputs("Pilot", [("Pitch", 24)])]).source,
  )
  assert_eq(next.revise([Activate("Pilot")]).effects().length(), 2)
  assert_eq(next.revise([SaveInputs, Activate("Pilot")]).effects().length(), 8)
  assert_eq(d.revise([DetachSize, Set("Pitch", 24)]).effects().length(), 2)
  assert_eq(ParameterEditor::new(next.timeline).size, 1)
  let editor = ParameterEditor::new(d.timeline)
  editor.table = next.timeline.table()
  editor.row = 1
  s.zh = true
  editor.edit(s, Preview)
  assert_true(s.notice.contains("临时输入"))
  assert_eq(s.draft.unwrap().source, next.source)
  let p = Paint::open(1234, 730)
  defer p.close()
  ignore(editor.panel(s, p))
  if @env.get_env_var("MOONMOLD_REVIEW_EVIDENCE") is Some(dir) {
    @fs.write_bytes_to_file(dir + "/pilot.png", p.canvas.png())
  }
  editor.edit(s, SaveSize)
  editor.edit(s, Preview)
  assert_true(s.notice.contains("已重算规格规则"))
  editor.edit(s, NewSize)
  s.typed = "Spare"
  editor.edit(s, Set)
  assert_eq(editor.sizes[2].inputs.length(), 1)
  editor.edit(s, Preview)
  editor.edit(s, Commit)
  assert_eq(s.design.revise([Activate("Pilot")]).effects().length(), 8)
}
