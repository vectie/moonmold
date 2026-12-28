///|
test "tracked proposals survive save and fail before a dependent face looks up a stale trim" {
  let a = {
    ..new_section(1, New),
    form: HeightGrid([12, 10, 8, 10, 10, 10, 8, 10, 12], 0.5, 0.5),
  }
  let b = {
    ..new_section(2, Common),
    form: HeightGrid([8, 10, 12, 10, 10, 10, 12, 10, 8], 0.5, 0.5),
  }
  let g = geom_fixture([a, b])
  let session = SectionCompiler::new()
  ignore(compile_geometry(g, None, None, session~))
  let tracks = @brep.sheet_tracks(
    session.values[1].grid_sheet(),
    session.values[2].grid_sheet(),
  )
  let choices = tracks.map(t => @brep.RegionChoice::{
    key: t.0,
    use_second: t.1.pick.use_second,
  })
  let original = { ..b, combine: Follow(1, choices), }
  let proposal = freeform_suggestion(original, "Keep region 1 on g2", {
    "schema": "moonmold.freeform-plan.v1",
    "model": "qwen3:4b-instruct",
    "plan": { "steps": [{ "op": "region", "args": [1, 2] }], "question": "" },
  })
  assert_false(choices[0].use_second)
  assert_true(
    { ..proposal, suggestion: None, } == original.change_region(0, true),
  )
  g.layers[1] = proposal
  let saved = geometry_record(native(Json(g)))
  let shape = compile_geometry(saved, None, None, session~).0
  assert_true(shape is ["FollowTrim", _, _, _])
  assert_true(
    (@scene.boundary(shape).properties().volume_mm3 - 14040).abs() < 1.0e-7,
  )
  let before = session.values[2].source
  let mut reached = false
  g.layers[0] = a.with_freeform_step({ op: "height", args: [2, 2, 10.5], })
  g.layers.push(new_section(3, Add))
  let failed = try {
    ignore(
      compile_geometry(
        g,
        None,
        None,
        session~,
        review=fn(s, _) { if s.id == 3 { reached = true } },
        review_pair=fn(left, right) raise {
          let current = @brep.sheet_tracks(
            left.grid_sheet(),
            right.grid_sheet(),
          )
          ignore(ordered_tracks(current, choices))
        },
      ),
    )
    false
  } catch {
    err => message(err).contains("Sheet regions changed")
  }
  assert_true(failed && !reached && before == session.values[2].source)
  assert_eq(compile_geometry(saved, None, None, session~).0, shape)
  for
    corrupt in [
      [choices[0], choices[0], choices[2], choices[3]],
      choices[:3].to_owned(),
    ] {
    assert_true(
      (Some(ordered_tracks(tracks, corrupt)) catch { _ => None }) is None,
    )
  }
  for args in [[0.0, 2], [1.5, 1], [1, 3], [1], [2, 2, 3]] {
    assert_true(
      (Some(original.with_freeform_step({ op: "region", args, })) catch {
        _ => None
      })
      is None,
    )
  }
}
