///|
test "an associative arc follows a changed drill radius" {
  let d = rails_at(24)
  let b = d.parts[0].body
  let i = b.edges
    .search_by(e => e.curve is Arc(_, _, _, _) && e.curve.at(0).z > 5.9)
    .unwrap()
  let k = b.bind("rail", Edge, i)
  let q = empty_profile(XY).project(d, k)
  let t = RevisionEdit::Set("Diameter", 10).plan(d)
  let next = rebuild(t, Some(d))
  guard q.solve(next).entities[0].shape is Arc(_, _, h) else {
    fail("Projected arc")
  }
  assert_true((h.abs() - 5).abs() < 1.0e-6)
}

///|
test "accepting a linked sketch dimension grip updates its driver and undo restores both" {
  let s = example()
  let pad = blank_pad(s)
  pad.update(mounting_profile(), s.design)
  pad.current = 0
  pad.amount = "88"
  pad.constrain(s, 2)
  let key = pad.model.plan.rules.last().unwrap()
  pad.button(s, 1)
  let t = s.design.timeline
  let table = t
    .table()
    .assign({ name: "Width", unit: Millimetres, source: Fixed(88), })
    .bind(SketchRule(0, { ..key, value: 0, }), Some("Width"))
  s.accept(rebuild({ ..t, parameters: Some(table), }, Some(s.design)))
  s.open_pad(0)
  let p = s.pad.unwrap()
  let q = p.model
  let rules = q.plan.rules.copy()
  rules[rules.length() - 1] = { ..key, value: 90, }
  p.update({ ..q, plan: { ..q.plan, rules, }, }, s.design)
  p.button(s, 1)
  assert_eq(s.design.timeline.table().values()["Width"], 90.0)
  s.restore(false)
  assert_eq(s.design.timeline.table().values()["Width"], 88.0)
}
