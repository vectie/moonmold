///|
test "direct push regenerates a downstream workplane, retains the good cache and follows stock" {
  let stock : Json = ["Box", 40, 30, 10]
  let key = plane_support(stock, "i1", "~/top").key()
  let push = direct_layer(1, key, Offset(3))
  let pocket = {
    ..new_section(2, Remove),
    anchor: key,
    shift: vec(0, 0, -2),
    nodes: rectangle_nodes(-2, -2, 4, 4),
  }
  let g = { ..geom_fixture([push, pocket]), create: false, }
  let session = SectionCompiler::new()
  for w in [40.0, 60.0] {
    let base : Json = ["Box", w, 30, 10]
    let result = compile_geometry(g, Some(base), None, session~)
    assert_volume(result.0, w * 30 * 13 - 32)
    assert_true(session.values[2].frame.origin == vec(w / 2, 15, 11))
    assert_eq(result.0, compile_geometry(g, Some(base), None).0)
    ignore(compile_geometry(g, Some(base), None, session~))
    assert_eq(session.lowered, 0)
  }
  let previous = session.values[1].shape
  for
    bad in [
      { ..push, nodes: pocket.nodes, },
      { ..push, shift: vec(1, 0, 0), },
      direct_layer(1, key, Offset(-12)),
      direct_layer(1, key, Divide(@solid.v(1, 0, 0), 0)),
    ] {
    g.layers[0] = bad
    assert_true(
      try {
        ignore(compile_geometry(g, Some(stock), None, session~))
        false
      } catch {
        _ => true
      },
    )
    assert_eq(previous, session.values[1].shape)
  }
}

///|
test "direct edits drive topology mates in the regenerated occurrence frame" {
  let parent = fixture_part("base", Box(40, 30, 10))
  let child = fixture_part("pin", Box(6, 8, 12))
  let key = plane_support(parent.shape(), "base", "~/top").key()
  let joint = mate("pin", { ..fixture_link(Fixed), source: key, })
  for h in [2.0, 6.0] {
    let g = {
      ..geom_fixture([direct_layer(1, key, Offset(h))]),
      id: "base",
      create: false,
    }
    let result = resolve_mates([{ ..parent, geometry: Some(g), }, child], [
      joint,
    ])
    let target = result[1].pose.compose(result[1].mount_point("-Z"))
    assert_true(target.origin == vec(20, 15, 10 + h))
  }
}

///|
test "direct face proposals cannot switch target or replay a mismatched receipt" {
  let stock : Json = ["Box", 40, 30, 10]
  let key = plane_support(stock, "i1", "~/top").key()
  let s = direct_layer(1, key, Offset(1))
  fn parse(step : Json) -> Section raise {
    face_suggestion(s, "Push out 4 mm", {
      "schema": "moonmold.face-plan.v1",
      "model": "qwen3:4b-instruct",
      "plan": { "steps": [step] },
    })
  }
  let suggested = parse({ "op": "offset", "args": [4] })
  let g = { ..geom_fixture([suggested]), create: false, }
  assert_volume(compile_geometry(g, Some(stock), None).0, 16800)
  g.layers[0] = { ..suggested, form: Direct(Offset(6)), }
  assert_true(
    try {
      ignore(compile_geometry(g, Some(stock), None))
      false
    } catch {
      _ => true
    },
  )
  let wrong : Array[Json] = [
    { "op": "offset", "args": [1, 2] },
    { "op": "diameter", "args": [4] },
    { "op": "eval", "args": [] },
    { "op": "offset", "args": [1], "face": "other" },
  ]
  for step in wrong {
    assert_true(
      try {
        ignore(parse(step))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "edge assistant keeps the named set and cannot apply a face operation" {
  let stock : Json = ["Box", 24, 15, 8]
  let b = @scene.boundary(stock)
  let edges = b.catalog("i1").edges
  let k = Support::{ reference: edges[0], role: Tangent, }.key()
  let s = direct_layer(1, k, Chamfer(1, [edges[1]]))
  fn suggest(op : String) -> Section raise {
    face_suggestion(s, "Round both edges to 2 mm", {
      "schema": "moonmold.face-plan.v1",
      "model": "qwen3:4b-instruct",
      "plan": { "steps": [{ "op": Json(op), "args": [2] }] },
    })
  }
  let next = suggest("fillet")
  assert_true(next.form == Direct(Fillet(2, [edges[1]])))
  let parts = { ..geom_fixture([next]), create: false, }
  ignore(compile_geometry(parts, Some(stock), None))
  assert_true(
    try {
      ignore(suggest("offset"))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "direct shell proposal replays with its original planar opening" {
  let base : Json = ["Box", 40, 30, 10]
  let key = plane_support(base, "i1", "~/top").key()
  let s = face_suggestion(
    direct_layer(1, key, Offset(1)),
    "Shell inward 2 mm",
    {
      "schema": "moonmold.face-plan.v1",
      "model": "qwen3:4b-instruct",
      "plan": { "steps": [{ "op": "shell", "args": [2] }] },
    },
  )
  let g = { ..geom_fixture([s]), create: false, }
  assert_volume(compile_geometry(g, Some(base), None).0, 12000 - 36 * 26 * 8)
}

///|
test "three radii require a single selected edge" {
  let step : Instruction = { op: "vary_radius", args: [1, 3, 1], }
  assert_true(
    face_instruction(step, Tangent, Fillet(1, [])) == VaryRadius(1, 3, 1),
  )
  let body = @brep.block("stock", 10, 8, 4).body()
  let other = body.catalog("part").edges[0]
  for op in [@brep.Edit::Fillet(1, [other]), Offset(2)] {
    assert_true(
      try {
        ignore(face_instruction(step, Tangent, op))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "drill proposal retains face coordinates and a typed seat" {
  let spec : Instruction = { op: "counterbore", args: [1, 2, 4, 0, 8, 2], }
  let edit = face_instruction(spec, Planar, Offset(1))
  assert_true(
    edit ==
    Drill({ u: 1, v: 2, diameter: 4, depth: None, entry: Counterbore(8, 2), }),
  )
  for
    bad in [
      { ..spec, op: "drill", },
      { ..spec, op: "round_thread", },
      { ..spec, args: [1, 2, 4, 0, 8], },
    ] {
    assert_true(
      try {
        ignore(face_instruction(bad, Planar, Offset(1)))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "seam proposals can only change the continuity and scale of the chosen pair" {
  let other = @brep.block("stock", 10, 8, 4).body().catalog("i1").faces[0]
  let old : @brep.Edit = MatchFace(other, 1, 1)
  let step : Instruction = { op: "match_surface", args: [2, 0.8], }
  assert_true(face_instruction(step, Swept, old) == MatchFace(other, 2, 0.8))
  for
    bad in [
      { ..step, args: [2], },
      { ..step, args: [0, 0.7], },
      { ..step, args: [1.5, 1], },
      { ..step, args: [2, -1], },
      { ..step, op: "move", },
    ] {
    assert_true(
      try {
        ignore(face_instruction(bad, Swept, old))
        false
      } catch {
        _ => true
      },
    )
  }
  assert_true(
    try {
      ignore(face_instruction(step, Planar, Offset(1)))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "bridge proposals preserve opposite references and require both conditions" {
  let faces = @brep.block("stock", 10, 8, 4).body().catalog("i1").faces
  let old : @brep.Edit = MatchBand(faces[0], 1, 1, faces[1], 1, 1)
  let step : Instruction = { op: "match_band", args: [2, 0.8, 1, 0.95], }
  let edited = face_instruction(step, Swept, old)
  assert_true(edited == MatchBand(faces[0], 2, 0.8, faces[1], 1, 0.95))
  let instruction = edited.for_part(faces[2]).1
  guard instruction is MatchBand(a, _, _, b, _, _) else { fail("Missing band") }
  assert_true(a.occurrence == "part" && b.occurrence == "part")
  for
    invalid in [
      { ..step, args: [2, 0.8], },
      { ..step, args: [2, 0.8, 1, 0], },
      { ..step, args: [1, 1, 3, 1], },
      { op: "match_surface", args: [2, 1], },
    ] {
    assert_true(
      try {
        ignore(face_instruction(invalid, Swept, old))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "three selected edge proposals replay the manual corner and isolate a conflicting change" {
  let stock : Json = ["Box", 24, 15, 8]
  let edges = @scene.boundary(stock).catalog("i1").edges
  let manual = []
  let suggestions = []
  for
    i, (a, b, r) in [
      ("~/front", "~/right", 1.5),
      ("~/top", "~/right", 1.75),
      ("~/front", "~/top", 2.0),
    ] {
    guard edges.filter(k => k.owners.contains([a]) && k.owners.contains([b]))
      is [reference] else {
      fail("Expected one edge")
    }
    let k = Support::{ reference, role: Tangent, }.key()
    manual.push(direct_layer(i + 1, k, VaryRadius(1, r, 1)))
    suggestions.push(
      face_suggestion(
        direct_layer(i + 1, k, Fillet(1, [])),
        "Set the midpoint radius to " +
        r.to_string() +
        " mm and both ends to 1 mm",
        {
          "schema": "moonmold.face-plan.v1",
          "model": "qwen3:4b-instruct",
          "plan": {
            "steps": [{ "op": "vary_radius", "args": [1, Json(r), 1] }],
          },
        },
      ),
    )
  }
  let plain = { ..geom_fixture(manual), create: false, }
  let g = { ..geom_fixture(suggestions), create: false, }
  let session = SectionCompiler::new()
  for w in [24.0, 30, 24] {
    let base : Json = ["Box", w, 15, 8]
    let good = compile_geometry(g, Some(base), None, session~).0
    assert_eq(good, compile_geometry(plain, Some(base), None).0)
    let last = g.layers[2]
    g.layers[2] = direct_layer(last.id, last.anchor, VaryRadius(2, 3, 2))
    assert_true(
      (Some(compile_geometry(g, Some(base), None, session~)) catch {
        _ => None
      })
      is None,
    )
    assert_eq(session.values[3].shape, good)
    g.layers[2] = last
    assert_eq(compile_geometry(g, Some(base), None, session~).0, good)
  }
}
