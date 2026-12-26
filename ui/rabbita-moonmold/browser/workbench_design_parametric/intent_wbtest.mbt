///|
fn plan(steps : Json) -> Proposal raise {
  proposal({ "steps": steps, "question": "" })
}

///|
test "a plate remains constrained across a stock edit and a targeted change" {
  let p = plan([
    { "op": "box", "args": [100, 60, 6] },
    { "op": "corner_holes", "args": [5, 8] },
  ])
  let t = compile_plan(None, "+Z", -1, p)
  let wide = compile_plan(
    Some(t),
    "+Z",
    0,
    plan([{ "op": "width", "args": [120] }]),
  )
  let edited = compile_plan(
    Some(wide),
    "+Z",
    1,
    plan([{ "op": "diameter", "args": [4] }, { "op": "inset", "args": [7] }]),
  )
  assert_true(t.base is Box(100, 60, 6))
  assert_eq(Json(t.steps), Json(wide.steps))
  guard edited.steps[0].operation is Through(s) else { fail("Missing pattern") }
  assert_true(s.profile is Circle(4) && s.pattern is Four)
  let centres = placements(plane(edited.base, s.face), s)
  assert_eq(centres[3].u, 113.0)
  assert_eq(centres[3].v, 53.0)
  let suppressed = compile_plan(
    Some(edited),
    "+Z",
    1,
    plan([{ "op": "suppress", "args": [] }]),
  )
  assert_eq(build(suppressed), Json(edited.base))
  let resumed = compile_plan(
    Some(suppressed),
    "+Z",
    1,
    plan([{ "op": "resume", "args": [] }]),
  )
  assert_eq(Json(resumed), Json(edited))
  let removed = compile_plan(
    Some(resumed),
    "+Z",
    1,
    plan([{ "op": "remove", "args": [] }]),
  )
  assert_true(removed.next_id == 2 && removed.steps.is_empty())
}

///|
test "stock recipes use the native operations and respect the selected face" {
  let bracket = compile_plan(
    None,
    "+Z",
    -1,
    plan([{ "op": "bracket", "args": [60, 35, 45, 4] }]),
  )
  assert_true(bracket.base is Box(60, 35, 4))
  assert_true(bracket.steps[0].operation is Extrude(_, 41))
  assert_true(build(bracket) is [String("Join"), _])
  let box = compile_plan(
    None,
    "+Z",
    -1,
    plan([
      { "op": "box", "args": [80, 50, 30] },
      { "op": "round", "args": [4] },
      { "op": "shell", "args": [2] },
    ]),
  )
  let slot = compile_plan(
    Some(box),
    "-Y",
    -1,
    plan([{ "op": "slot", "args": [12, 4, 0, 0] }]),
  )
  guard slot.steps[2].operation is Through(s) else { fail("Slot") }
  assert_eq(s.face, "-Y")
  let hub = compile_plan(
    None,
    "+Z",
    -1,
    plan([
      { "op": "cylinder", "args": [60, 5] },
      { "op": "hole_ring", "args": [4, 20, 6] },
    ]),
  )
  guard build(hub) is [String("Cut"), _, Array(cuts)] else { fail("Ring") }
  assert_eq(cuts.length(), 6)
}

///|
test "a partial, out-of-scope or invalid plan leaves the source intact" {
  let t = plate()
  let saved = Json(t)
  for
    (focus, steps) in [
      (-1, ([] : Json)),
      (-1, [{ "op": "box", "args": [4, 4, 4] }]),
      (-1, [{ "op": "hole", "args": [5] }]),
      (-1, [{ "op": "hole", "args": [4, 0, 0], "face": "-Y" }]),
      (-1, [{ "op": "hole_ring", "args": [4, 10, 3.5] }]),
      (-1, [{ "op": "script", "args": [] }]),
      (-1, [{ "op": "remove", "args": [] }]),
      (0, [{ "op": "width", "args": [4] }]),
      (1, [{ "op": "diameter", "args": [3] }]),
      (
        2,
        [{ "op": "diameter", "args": [4] }, { "op": "diameter", "args": [500] }],
      ),
      (2, [{ "op": "width", "args": [200] }]),
      (3, [{ "op": "remove", "args": [] }]),
    ] {
    try compile_plan(Some(t), "+Z", focus, plan(steps)) catch {
      _ => assert_eq(Json(t), saved)
    } noraise {
      _ => fail("Unsafe plan accepted")
    }
  }
  let q = proposal({
    "steps": [{ "op": "box", "args": [1, 2, 3] }],
    "question": "How tall?",
  })
  try compile_plan(None, "+Z", -1, q) catch {
    _ => ()
  } noraise {
    _ => fail("Unresolved question")
  }
}
