///|
fn group_case(index : Int32) -> Context raise {
  let a = sample_case()
  let members = { ..a, origin: [10, -30, 5], }.members()
  {
    serial: 7,
    index,
    members,
    trees: members.map(m => m.tree),
    names: ["body", "lid", "a", "b", "c", "d"],
  }
}

///|
fn with_hole(t : Tree, rules : Array[Rule]) -> Tree {
  let steps = t.steps.copy()
  steps.push({
    id: t.next_id,
    enabled: true,
    operation: Through(centred("+Z", Circle(2), 0, 0)),
  })
  { ..t, steps, rules, next_id: t.next_id + 1, }
}

///|
test "project stock faces, support axes and patterned holes in translated frames" {
  let c = group_case(1)
  let t = with_hole(c.trees[1], [
    Reference("2.u", "i10", "X.mid", 1, -12),
    Reference("2.v", "i7", "+Y", 1, -15),
    Reference("2.diameter", "i7", "1.wall", 1.5, 0),
  ])
  let lid = resolve_group(c, t)[1]
  guard lid.steps[1].operation is Through(hole) else { fail("lid") }
  assert_eq(hole.u, 30.0)
  assert_eq(hole.v, 15.0)
  assert_true(hole.profile is Circle(3))
  let post = { ..c, index: 2, }
  let cap = with_hole(post.trees[2], [
    Reference("2.u", "i8", "1:0:X", 1, 2.5),
    Reference("2.v", "i8", "1:0:Y", 1, 0),
  ])
  let result = resolve_group(post, cap)
  assert_true(result[2].steps[1].operation is Through({ u: 2.5, v: 0, .. }))
  let mirror = with_hole(c.trees[1], [Reference("2.u", "i10", "X.mid", 1, -10)])
  mirror.steps[1] = {
    ..mirror.steps[1],
    operation: Through({ ..hole, anchor_u: "max", }),
  }
  assert_true(
    resolve_group(c, mirror)[1].steps[1].operation is Through({ u: 18, .. }),
  )
}

///|
test "a local feature drives a second member and updates in dependency order" {
  let c = group_case(0)
  let lid = with_hole(c.trees[1], [])
  let body = with_hole(c.trees[0], [
    Reference("2.diameter", "i8", "2.diameter", 2, 0),
    Link("2.u", "2.diameter", 2, 0),
  ])
  c.trees[1] = lid
  let first = resolve_group(c, body)
  assert_true(
    first[0].steps[1].operation is Through({ profile: Circle(4), u: 8, .. }),
  )
  let edit = { ..c, index: 1, trees: first, }
  let larger = compile_plan(
    Some(lid),
    "+Z",
    2,
    plan([{ "op": "diameter", "args": [4] }]),
    context=Some(edit),
  )
  let second = resolve_group(edit, larger)
  assert_true(
    second[0].steps[1].operation is Through({ profile: Circle(8), u: 16, .. }),
  )
  let copy = independent(second[0])
  assert_eq(copy.rules.length(), 1)
  assert_eq(build(verified(copy)), build(second[0]))
  let suppressed = { ..lid, steps: lid.steps.copy(), }
  suppressed.steps[1] = { ..suppressed.steps[1], enabled: false, }
  for
    invalid in [
      { ..lid, steps: [lid.steps[0]], },
      suppressed,
      { ..lid, rules: [Reference("2.diameter", "i7", "2.diameter", 1, 0)], },
    ] {
    try resolve_group(edit, invalid) catch {
      _ => ()
    } noraise {
      _ => fail("Lost a reference")
    }
  }
  assert_true(first[1].steps[1].enabled)
}

///|
test "reject stale geometry, foreign sources and edits to shared dimensions" {
  let c = group_case(1)
  let t = with_hole(c.trees[1], [])
  for
    invalid in [
      { ..t, base: Box(105, 60, 3), },
      { ..t, steps: [t.steps[1]], },
      { ..t, rules: [Lock("1.diameter", 3)], },
      { ..t, rules: [Reference("width", "i7", "width", 1, 0)], },
      { ..t, rules: [Reference("2.diameter", "i15", "width", 1, 0)], },
      { ..t, rules: [Reference("2.u", "i7", "+Y", 1, 0)], },
      { ..t, rules: [Reference("2.diameter", "i7", "width", 0.05, 0)], },
      {
        ..t,
        rules: [
          Reference("2.diameter", "i7", "width", 0.02, 0),
          Lock("2.diameter", 2),
        ],
      },
    ] {
    try resolve_group(c, invalid, strict=true) catch {
      _ => ()
    } noraise {
      _ => fail("Invalid member edit")
    }
  }
}

///|
test "one wall port and a vent array preserve design intent through assembly changes" {
  let c = group_case(0)
  let side = compile_plan(
    Some(c.trees[0]),
    "-X",
    -1,
    plan([{ "op": "wall_slot", "args": [10, 4, 0, 0] }]),
    context=Some(c),
  )
  c.trees[0] = side
  let cover = compile_plan(
    Some(c.trees[1]),
    "+Z",
    -1,
    plan([{ "op": "vent_row", "args": [3, 5, 20, 0] }]),
    context=Some({ ..c, index: 1, }),
  )
  c.trees[1] = cover
  let a = sample_case()
  let changed = { ..a, width: 140, base: 3, mounts: [8, 4, 8], }
  let members = changed.members()
  let trees = Array::makei(6, i => rebase_local(c.trees[i], members[i].tree))
  let result = resolve_group({ ..c, members, trees, }, trees[0])
  assert_true(result[0].steps[1].operation is Pocket({ face: "-X", .. }, 3))
  assert_true(
    result[1].steps[1].operation is Through({ pattern: Linear(5, 25, 0), .. }),
  )
  assert_true(
    result[1].steps[0].operation is Through({ profile: Circle(4), .. }),
  )
}

///|
test "projected profile edges follow the source diameter independently of its centre" {
  let c = group_case(0)
  let lid = with_hole(c.trees[1], [])
  c.trees[1] = lid
  let body = with_hole(c.trees[0], [
    Reference("2.u", "i8", "2:0:X:max", 1, 5),
    Reference("2.v", "i8", "2:0:Y:min", 1, -5),
  ])
  let first = resolve_group(c, body)
  assert_true(first[0].steps[1].operation is Through({ u: 6, v: -6, .. }))
  let edit = { ..c, index: 1, trees: first, }
  let larger = compile_plan(
    Some(lid),
    "+Z",
    2,
    plan([{ "op": "diameter", "args": [4] }]),
    context=Some(edit),
  )
  let second = resolve_group(edit, larger)
  assert_true(second[0].steps[1].operation is Through({ u: 7, v: -7, .. }))
}
