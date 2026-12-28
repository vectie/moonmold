///|
test "manual and proposed region changes agree after save and cannot reuse a stale selection" {
  let a = {
    ..new_section(1, New),
    form: HeightGrid([12, 10, 8, 10, 10, 10, 8, 10, 12], 0.5, 0.5),
  }
  let picks : Array[@brep.RegionPick] = [
    { x: 12, y: 22.5, first_above: false, use_second: false, },
    { x: 36, y: 7.5, first_above: false, use_second: false, },
    { x: 36, y: 22.5, first_above: true, use_second: true, },
    { x: 12, y: 7.5, first_above: true, use_second: true, },
  ]
  let b = {
    ..new_section(2, Regions(1, picks)),
    form: HeightGrid([8, 10, 12, 10, 10, 10, 12, 10, 8], 0.5, 0.5),
  }
  let proposal = freeform_suggestion(b, "Keep region 1 on g2", {
    "schema": "moonmold.freeform-plan.v1",
    "model": "qwen3:4b-instruct",
    "plan": { "steps": [{ "op": "region", "args": [1, 2] }], "question": "" },
  })
  let g = { ..geom_fixture([a, proposal]), create: false, }
  let session = SectionCompiler::new()
  let result = compile_geometry(
      geometry_record(native(Json(g))),
      None,
      None,
      session~,
    ).0
  assert_true(
    (@scene.boundary(result).properties().volume_mm3 - 14040).abs() < 1.0e-7,
  )
  assert_false(picks[0].use_second)
  let manual = picks.copy()
  manual[0] = { ..picks[0], use_second: true, }
  g.layers[1] = { ..b, combine: Regions(1, manual), }
  assert_eq(result, compile_geometry(g, None, None, session~).0)
  manual[0] = picks[0]
  assert_true(session.values[2].source.combine != g.layers[1].combine)
  assert_true(
    (@scene.boundary(compile_geometry(g, None, None, session~).0).properties().volume_mm3 -
    13680).abs() <
    1.0e-7,
  )
  for
    bad in [
      { ..b, suggestion: proposal.suggestion, },
      { ..b, combine: Regions(9, picks), },
    ] {
    g.layers[1] = bad
    assert_true(
      (Some(compile_geometry(g, None, None, session~)) catch { _ => None })
      is None,
    )
  }
  for args in [[0.0, 2], [5, 2], [1, 3], [1.5, 1], [1], [1, 2, 3]] {
    assert_true(
      (Some(b.with_freeform_step({ op: "region", args, })) catch { _ => None })
      is None,
    )
  }
  let changed = b.with_freeform_step({ op: "height", args: [2, 2, 9.5], })
  assert_true(changed.combine == b.combine)
  g.layers[1] = changed
  assert_true(
    try {
      ignore(@scene.boundary(compile_geometry(g, None, None, session~).0))
      false
    } catch {
      err => message(err).contains("Sheet regions changed")
    },
  )
  g.layers[1] = proposal
  assert_eq(result, compile_geometry(g, None, None, session~).0)
}
