///|
test "the two parent sheets rebuild from separate trims, across preview, intent, cache and replay" {
  let s = TransitionSpec::initial()
  let base = { ..new_section(1, New), form: Transition(s), }
  let cache = SectionCompiler::new()
  fn compile(layer : Section) -> Json raise {
    let g = geometry_record(native(Json(geom_fixture([layer]))))
    let shape = compile_geometry(g, None, None, session=cache).0
    assert_eq(shape, compile_geometry(g, None, None).0)
    shape
  }
  fn edit(
    layer : Section,
    name : String,
    args : Array[Double],
  ) -> Section raise {
    freeform_suggestion(layer, name, {
      "schema": "moonmold.freeform-plan.v1",
      "model": "qwen3:4b-instruct",
      "plan": { "steps": [{ "op": name, "args": args }], "question": "" },
    })
  }
  let body = @scene.boundary(compile(base))
  body.validate()
  let moved = edit(base, "trim_bow", [1, 7])
  let joined = edit(moved, "trim_join", [2, 2, 0.8])
  let changed = @scene.boundary(compile(joined))
  changed.validate()
  assert_true(changed.properties().volume_mm3 > body.properties().volume_mm3)
  let partial = edit(joined, "trim_interval", [2, 94, 6])
  let raised = edit(partial, "sheet_rise", [2, 7])
  let thin = edit(raised, "thickness", [0.65])
  let result = @scene.boundary(compile(thin))
  result.validate()
  assert_true(result.properties().volume_mm3 < changed.properties().volume_mm3)
  assert_eq(compile(base), compile(edit(moved, "trim_bow", [1, 18])))
  for
    step in [
      ("trim_interval", [2.0, 50.0, 50.0]),
      ("trim_bow", [3.0, 1]),
      ("trim_join", [2.0, 1.5, 1]),
      ("trim_join", [2.0, 2, 0.0]),
      ("thickness", [0.0]),
    ] {
    assert_true((Some(edit(base, step.0, step.1)) catch { _ => None }) is None)
  }
}

///|
test "a saved sheet reopens as an independent source, preserving the named cut and its interval" {
  let spec = TransitionSpec::initial()
  let trims = []
  ignore(new_section(1, New).samples(trims~))
  let source = spec.first.sheet(false, trims)
  let file = Json(source).stringify()
  let port = {
    ..spec.first,
    parent: Some(read_parent(file)),
    shift: vec(0, 0, 0),
  }
  let imported = spec.replace(false, port)
  assert_true(imported.recipe(trims).build() == spec.recipe(trims).build())
  let invalid = imported.replace(false, {
    ..port,
    join: { ..port.join, loop_name: "deleted", },
  })
  assert_true((Some(invalid.recipe(trims).build()) catch { _ => None }) is None)
  assert_true((Some(read_parent("[\"Other\"]")) catch { _ => None }) is None)
}
