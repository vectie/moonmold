///|
test "edit a definition in place, preserve an independent copy and reimport nested slots" {
  let s = bracket_stock()
  let original = s.design.parts[0].volume
  for i in 0..<=1 {
    s.action(OpenTool(Components))
    let a = s.station.unwrap()
    a.choices[0] = i
    a.values[1] = "1"
    a.values[2] = if i == 0 { "120" } else { "240" }
    a.command(s, 1)
    a.command(s, 2)
  }
  let t = s.design.timeline
  let d = rebuild(
    t.change(0, Redefine(t.steps[0].op.replace(0, 19))),
    Some(s.design),
  )
  assert_eq(d.parts[0].volume, d.parts[1].volume)
  assert_eq(d.parts[2].volume, original)
  assert_true(d.bom() is [{ "quantity": 2, .. }, { "quantity": 1, .. }])
  let replay = from_step(d.exchange_step(), 800, 600)
  let (ok, comparison, _) = d.compare_exchange(replay.design)
  guard ok else { fail(comparison.stringify()) }
  s.accept(d)
  s.action(OpenTool(Components))
  let a = s.station.unwrap()
  a.choices[0] = 3
  a.values[1] = "1"
  a.command(s, 1)
  a.command(s, 2)
  let fork = s.design.timeline
  let after = rebuild(
    fork.change(0, Redefine(fork.steps[0].op.replace(0, 22))),
    Some(s.design),
  )
  assert_eq(after.parts[1].volume, d.parts[1].volume)
  assert_true(after.parts[0].volume > after.parts[1].volume)
}

///|
test "explicit component refresh and standard fastener placement" {
  let s = paired()
  let source = bracket_stock().design
  let name = source.parts[0].id
  s.linked(source, name, 0)
  let before = s.design
  let t = source.timeline
  let changed = rebuild(
    t.change(0, Redefine(t.steps[0].op.replace(0, 21))),
    Some(source),
  )
  s.linked(changed, name, 1)
  assert_true(s.design.parts[2].volume > before.parts[2].volume)
  let opened = Studio::new(s.journal(), 800, 600)
  assert_eq(opened.design.source, s.design.source)
  s.action(OpenTool(Components))
  let tool = s.station.unwrap()
  tool.choices[0] = 2
  tool.command(s, 1)
  let placed = s.draft.unwrap()
  let (lo, hi) = placed.parts[3].body.bounds()
  assert_true((hi.x - lo.x - 9.6).abs() < 1.0e-6)
  assert_true((hi.z - lo.z - 23.6).abs() < 1.0e-6)
  assert_eq(placed.definition_id(placed.parts[3].id), "fastener-6x20")
}
