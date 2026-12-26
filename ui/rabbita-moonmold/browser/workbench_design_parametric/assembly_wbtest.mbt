///|
fn sample_case() -> Assembly raise {
  compile_assembly(
    None,
    plan([
      { "op": "enclosure", "args": [100, 60, 30, 2, 3, 0.5] },
      { "op": "mounts", "args": [8, 3, 8] },
    ]),
  )
}

///|
test "assembly follows shared axes, wall and gap without changing the original" {
  let initial = sample_case()
  let updated = compile_assembly(
    Some(initial),
    plan([
      { "op": "width", "args": [120] },
      { "op": "base", "args": [3] },
      { "op": "gap", "args": [1] },
      { "op": "bore", "args": [4] },
    ]),
  )
  let before = initial.members()
  let after = updated.members()
  assert_eq(after.length(), 6)
  assert_eq(before[3].origin, xyz(92, 8, 2))
  assert_eq(after[3].origin, xyz(112, 8, 3))
  assert_eq(after[2].origin, xyz(8, 8, 3))
  assert_eq(after[1].origin, xyz(0, 0, 31))
  assert_eq(initial.mounts[1], 3.0)
  assert_true(after[0].tree.base is Box(120, 60, 30))
  assert_true(after[1].tree.base is Box(120, 60, 3))
  assert_true(after[5].tree.base is Cylinder(8, 8, 27, 48))
  guard after[1].tree.steps[0].operation is Through(s) && s.profile is Circle(4) else {
    fail("Expected four holes in lid")
  }
  let axes = placements(plane(after[1].tree.base, "+Z"), s)
  for i, p in axes {
    let post = after[i + 2]
    assert_eq(post.origin, xyz(p.u, p.v, 3))
    guard post.tree.steps[0].operation is Through(sk) else {
      fail("Missing bore")
    }
    assert_eq(Json(sk.profile), Json(s.profile))
  }
  for part in after {
    ignore(build(verified(decode(Json(part.tree)))))
  }
}

///|
test "both plate patterns share the support axes and move with the assembly" {
  let stack = compile_assembly(
    None,
    plan([
      { "op": "plates", "args": [120, 70, 20, 5, 3, 0] },
      { "op": "mounts", "args": [10, 4, 12] },
    ]),
  )
  let moved = { ..stack, origin: [3.5, -4, 1], }
  let parts = moved.members()
  assert_eq(parts[0].origin, xyz(3.5, -4, 1))
  assert_eq(parts[1].origin, xyz(3.5, -4, 26))
  assert_eq(parts[5].origin, xyz(111.5, 54, 6))
  assert_eq(Json(parts[0].tree.steps), Json(parts[1].tree.steps))
  let plain = { ..stack, family: "enclosure", mounts: [], }
  assert_eq(plain.members().length(), 2)
}

///|
test "reject conflicting fits, ambiguous plans and changes to missing mounts" {
  let a = sample_case()
  for
    invalid in [
      { ..a, base: 30, },
      { ..a, gap: -1, },
      { ..a, mounts: [6, 6, 6], },
      { ..a, mounts: [8, 3, 5], },
      { ..a, mounts: [8, 3, 28], },
      { ..a, family: "plates", mounts: [], },
      { ..a, origin: [0, 0, 2000000], },
    ] {
    try invalid.members() catch {
      _ => ()
    } noraise {
      _ => fail("Accepted invalid fit")
    }
  }
  for
    p in [
      plan([{ "op": "width", "args": [120] }, { "op": "width", "args": [121] }]),
      plan([{ "op": "width", "args": [100] }]),
      plan([{ "op": "diameter", "args": [4] }]),
      plan([{ "op": "unknown", "args": [4] }]),
      proposal({
        "steps": [{ "op": "width", "args": [150] }],
        "question": "Confirm?",
      }),
    ] {
    try compile_assembly(Some({ ..a, mounts: [], }), p) catch {
      _ => ()
    } noraise {
      _ => fail("Accepted ambiguous change")
    }
  }
}
