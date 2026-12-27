///|
test "fit requirements preserve useful space across changes and survive round trips" {
  let t = compile_plan(
    None,
    "+Z",
    -1,
    plan([{ "op": "fit_box", "args": [80, 50, 30, 1, 2] }]),
  )
  assert_true(t.base is Box(86, 56, 32))
  let expected : Json = [
    "Cut",
    ["Box", 86, 56, 32],
    [
      [
        "Feature",
        "f1",
        ["Move", { "x": 2, "y": 2, "z": 2 }, ["Box", 82, 52, 32]],
      ],
    ],
  ]
  assert_eq(build(verified(decode(Json(t)))), expected)
  let wider = solve({ ..t, rules: [Fit(1, 100, 50, 30, 1)], })
  assert_true(wider.base is Box(106, 56, 32))
  let thicker = compile_plan(
    Some(wider),
    "+Z",
    1,
    plan([{ "op": "thickness", "args": [3] }]),
  )
  assert_true(thicker.base is Box(108, 58, 33))
  assert_true(t.base is Box(86, 56, 32))
  for
    p in [
      plan([{ "op": "width", "args": [80] }]),
      plan([{ "op": "remove", "args": [] }]),
      plan([{ "op": "suppress", "args": [] }]),
      plan([{ "op": "pad", "args": [15, 10, 1, 0, 0] }]),
    ] {
    let focus = match p.steps[0].op {
      "width" => 0
      "pad" => -1
      _ => 1
    }
    try compile_plan(Some(t), "+Z", focus, p) catch {
      _ => ()
    } noraise {
      _ => fail("Fit bypassed")
    }
  }
  try verified({ ..t, base: Box(80, 50, 30), }) catch {
    _ => ()
  } noraise {
    _ => fail("Stale dimensions")
  }
}

///|
test "stable keys connect named inputs, sketch dimensions and stock regardless of rule order" {
  let t = plate()
  let rules : Array[Rule] = [
    Link("2.v", "2.u", 1, 0),
    Link("2.u", "2.diameter", 1, 3),
    Link("2.diameter", "1.radius", 2, -2),
    Link("1.radius", "$radius", 1, 0),
    Input("radius", 3),
    Lock("height", 6),
    Link("depth", "width", 0.5, 10),
    Range("2.diameter", 3, 5, 4),
  ]
  let x = solve({ ..t, rules, })
  assert_true(x.base is Box(100, 60, 6))
  guard x.steps[1].operation is Through(s) else { fail("pattern") }
  assert_true(s.profile is Circle(4) && s.u == 7 && s.v == 7)
  let y = compile_plan(
    Some(x),
    "+Z",
    0,
    plan([{ "op": "width", "args": [120] }]),
  )
  assert_true(y.base is Box(120, 70, 6))
  assert_eq(Json(x), Json(verified(decode(Json(x)))))
  let changed = rules.copy()
  changed[4] = Input("radius", 3.5)
  let z = solve({ ..x, rules: changed, })
  assert_true(z.steps[0].operation is Round(3.5))
  guard z.steps[1].operation is Through(p) else { fail("pattern") }
  assert_true(p.profile is Circle(5) && p.u == 8 && p.v == 8)
  let swapped = solve({ ..x, steps: [x.steps[1], x.steps[0]], rules: changed, })
  assert_eq(Json(swapped.steps[0]), Json(z.steps[1]))
  assert_eq(Json(swapped.steps[1]), Json(z.steps[0]))
  assert_true(x.steps[0].operation is Round(3))
}

///|
test "conflicts, cycles, invalid bounds and broken dependencies stop the complete proposal" {
  let t = plate()
  let broken : Array[Array[Rule]] = [
    [Lock("height", 2), Link("height", "width", 1, 0)],
    [Link("depth", "width", 2, 3), Link("width", "depth", 0.5, -1.5)],
    [Link("width", "width", 1, 0)],
    [Input("x", 4), Input("x", 2)],
    [Link("height", "$unknown", 1, 0)],
    [Link("height", "9.diameter", 1, 0)],
    [Range("height", 6, 8, 7)],
    [Range("depth", 40, 65, 66)],
    [Range("height", 3, 7, 6), Range("height", 2, 8, 4)],
    [Link("height", "depth", 0, 0)],
    [Fit(1, 80, 50, 30, 1)],
  ]
  for rules in broken {
    try solve({ ..t, rules, }) catch {
      _ => ()
    } noraise {
      _ => fail("Conflict accepted")
    }
  }
  let constrained = solve({ ..t, rules: [Lock("height", 5)], })
  try
    solve({ ..constrained, base: Box(100, 60, 9), }, previous=Some(constrained))
  catch {
    _ => ()
  } noraise {
    _ => fail("Direct override")
  }
  assert_true(t.base is Box(100, 60, 5))
}

///|
test "cylinder stock keeps both diameters and a linear pattern keeps its pitch" {
  let t = plate()
  guard t.steps[1].operation is Through(s) else { fail("sketch") }
  let sk = {
    ..s,
    pattern: Linear(3, 10, 0),
    anchor_u: "mid",
    anchor_v: "mid",
    u: -10,
    v: 0,
  }
  let c = solve({
    base: Cylinder(50, 50, 5, 48),
    steps: [{ ..t.steps[1], operation: Through(sk), }],
    next_id: 3,
    rules: [
      Link("diameter", "height", 12, 0),
      Link("2.du", "diameter", 0.25, 0),
    ],
  })
  assert_true(c.base is Cylinder(60, 60, 5, 48))
  assert_true(build(c) is [String("Cut"), _, Array(cuts)] && cuts.length() == 3)
  guard c.steps[0].operation is Through(hole) else { fail("pattern") }
  assert_true(hole.pattern is Linear(3, 15, 0))
}

///|
test "alignment compares actual face coordinates across anchors and tracks stock size" {
  let p = plate()
  guard p.steps[1].operation is Through(s) else { fail("sketch") }
  let a = { ..s, pattern: Single, u: 10, v: 10, }
  let b = { ..a, anchor_u: "max", v: 30, }
  let t = solve({
    base: p.base,
    steps: [
      { id: 1, enabled: true, operation: Through(a), },
      { id: 2, enabled: true, operation: Through(b), },
    ],
    next_id: 3,
    rules: [Align(2, "u", 1, 5), Align(1, "u", 0, 0)],
  })
  let wide = solve({ ..t, base: Box(120, 60, 5), }, previous=Some(t))
  let face = plane(wide.base, "+Z")
  let x = placements(face, sketch_ref(wide, 1))[0]
  let y = placements(face, sketch_ref(wide, 2))[0]
  assert_eq(x.u, 60.0)
  assert_eq(y.u, 65.0)
  let shifted = {
    ..t,
    steps: [
      t.steps[0],
      { ..t.steps[1], operation: Through({ ..b, face: "-Z", }), },
    ],
  }
  try solve(shifted) catch {
    _ => ()
  } noraise {
    _ => fail("Cross-face alignment")
  }
  try
    solve({ ..t, rules: [Align(2, "u", 1, 0), Link("width", "2.u", 1, 0)], })
  catch {
    _ => ()
  } noraise {
    _ => fail("Extent cycle")
  }
}

///|
test "AI changes to the payload and per-side clearance leave the initial requirement intact" {
  let t = fit_box(80, 50, 30, 1, 2)
  let revised = compile_plan(
    Some(t),
    "+Z",
    -2,
    plan([
      { "op": "width", "args": [100] },
      { "op": "clearance", "args": [1.5] },
    ]),
  )
  assert_true(revised.base is Box(107, 57, 32))
  assert_true(t.rules[0] is Fit(1, 80, 50, 30, 1))
}
