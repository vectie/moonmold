///|
test "compare manual and assisted feature inputs without editing the draft or relaxing hard ranges" {
  let base = compile_plan(
    None,
    "+Z",
    -1,
    plan([
      { "op": "box", "args": [100, 60, 6] },
      { "op": "corner_holes", "args": [5, 8] },
    ]),
  )
  let draft = {
    ..base,
    rules: [
      Range("width", 8, 140, 120),
      Link("depth", "width", 0.6, 0),
      Range("depth", 40, 80, 72),
    ],
  }
  let prior = Json(draft)
  let results = alternatives(draft, 0)
  assert_eq(results.length(), 4)
  assert_eq(results[0].value, 120.0)
  assert_eq(results[0].score, 0.0)
  assert_true(results[0].tree.unwrap().base is Box(120, 72, 6))
  assert_eq(results[1].value, 100.0)
  assert_true(results[2].tree is None && results[3].tree is None)
  assert_true(
    try {
      ignore(alternatives(draft, 2))
      false
    } catch {
      _ => true
    },
  )
  assert_eq(Json(draft), prior)
  let manual = decode(Json(draft))
  let winner = alternatives(manual, 0)[0].tree.unwrap()
  assert_eq(build(verified(winner)), build(results[0].tree.unwrap()))
}
