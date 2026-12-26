///|
test "one linked product compiles into native assembly and two driven local features" {
  let p = design_proposal(
    native({
      "kind": "mooncode-task",
      "steps": [
        { "op": "enclosure", "args": [100, 60, 30, 2, 3, 0] },
        { "op": "mounts", "args": [8, 3, 10] },
        { "op": "wall_slot", "args": [12, 5, 0, 0] },
        { "op": "vent_row", "args": [4, 7, 15, 0] },
      ],
    }),
  )
  let result = construct(p.steps, 5)
  assert_eq(result.count, 6)
  assert_eq(text(result.actions, "0.kind"), "assembly")
  assert_eq(text(result.actions, "1.tree.rules.0.2"), "1.wall")
  assert_eq(text(result.actions, "2.id"), "i6")
  assert_eq(text(result.actions, "2.tree.rules.0.2"), "i5")
  assert_eq(text(result.actions, "2.tree.rules.0.3"), "width")
}

///|
test "ordered part scopes produce live parent mates and flag stock overlap" {
  let p = plan([
    { "op": "box", "args": [90, 50, 6] },
    { "op": "corner_holes", "args": [4, 8] },
    { "op": "box", "args": [45, 30, 3] },
    { "op": "stack", "args": [1, 8] },
    { "op": "follow_width", "args": [0.5, 0] },
    { "op": "cylinder", "args": [4, 14] },
    { "op": "hinge_x", "args": [2, -30, 90, 20] },
  ])
  let result = construct(p.steps, 9)
  assert_eq(result.count, 3)
  assert_eq(result.overlaps, 1)
  assert_eq(text(result.actions, "5.placement.1.size.0"), "Follow")
  assert_eq(text(result.actions, "8.placement.1.parent"), "i10")
  assert_eq(text(result.actions, "8.placement.1.joint.0"), "Revolute")
}

///|
test "reject disconnected, forward, invalid and ambiguous plans" {
  let box : Instruction = { op: "box", args: [50, 20, 4], }
  let stack : Instruction = { op: "stack", args: [1, 5], }
  for
    steps in [
      [],
      [box, box],
      [box, box, stack, stack],
      [box, box, { ..stack, args: [2, 3], }],
      [box, box, { ..stack, args: [1.1, 3], }],
      [box, box, { op: "slide_z", args: [1, 0, 10, 12], }],
      [box, { op: "shell", args: [12], }],
      [box, { op: "mounts", args: [4, 3, 6], }],
      [box, { op: "other", args: [], }],
    ] {
    try construct(steps, 1) catch {
      _ => continue
    } noraise {
      _ => fail("Accepted invalid plan")
    }
  }
  for
    raw in (
      [
        { "steps": [] },
        { "steps": [{ "op": "box", "args": [1, 2, 3], "target": "i1" }] },
        { "steps": [{ "op": "other", "args": [2] }] },
      ] : Array[Json]) {
    try design_proposal(native(raw)) catch {
      _ => continue
    } noraise {
      _ => fail("Unexpected answer accepted")
    }
  }
  let partial = design_proposal(
    native({
      "steps": [{ "op": "box", "args": [1, 2, 3] }],
      "question": "Confirm?",
    }),
  )
  assert_true(partial.steps.is_empty() && partial.question == "Confirm?")
  assert_eq(
    design_proposal(native({ "steps": [], "question": "Width?" })).question,
    "Width?",
  )
}

///|
test "warn on literal omissions and block contradictory width intent" {
  let p = plan([
    { "op": "box", "args": [90, 50, 6] },
    { "op": "box", "args": [45, 30, 3] },
    { "op": "stack", "args": [1, 8] },
  ])
  assert_true(
    review_brief("四角孔，上板宽度跟随底板", p.steps) != "",
  )
  assert_eq(review_brief("two boxes", p.steps), "")
  p.steps.push({ op: "follow_width", args: [0.7, 0], })
  try construct(p.steps, 1) catch {
    _ => ()
  } noraise {
    _ => fail("silently changed width")
  }
}

///|
test "MoonProj task selection checks version, digest and unique task identity" {
  let raw = native({
    "contract_id": "moonproj.project-plan-artifact.v1",
    "operation_ref": "moonproj/project.plan.prepare@0.1.0",
    "output_schema_ref": "moonproj/project-plan-artifact@1.0.0",
    "plan_request_id": "plan",
    "attempt_id": "run",
    "request_digest": "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "claim_ceiling": "digital-artifact",
    "tasks": [{ "task_id": "one", "name": "Design", "owner_id": "designer" }],
  })
  let tasks = project_tasks(raw)
  assert_eq(tasks[0].0.task_id, "one")
  assert_eq(tasks[0].1, "Design")
  for
    (key, bad) in [
      ("contract_id", v("future")),
      ("request_digest", v("x")),
      ("tasks", sequence([get(raw, "tasks.0"), get(raw, "tasks.0")])),
    ] {
    let changed = merge([obj([]), raw, obj([(key, bad)])])
    try project_tasks(changed) catch {
      _ => continue
    } noraise {
      _ => fail("accepted invalid project reference")
    }
  }
}
