///|
fn routed_section() -> Section raise {
  let s = guided_section()
  guard s.form is GuidedLoft(rows, _) else { fail("Missing loft") }
  let route = LoftPath::{
    points: [vec(0, 0, 0), vec(0, 0, 24), vec(0, 0, 48)],
    axis: vec(1, 0, 0),
    twist: 0,
  }
  { ..s, form: PathLoft(rows, [], route), }
}

///|
test "path loft keeps sketch guides local and reads transported seams" {
  let s = routed_section()
  let g = geom_fixture([s])
  let session = SectionCompiler::new()
  let flat = compile_geometry(g, None, None, session~).0
  assert_true(
    (@scene.boundary(flat).properties().volume_mm3 - 58320).abs() < 1.0e-6,
  )
  let (plain, _, _) = session.values[1].seam_reading(2, 1)
  assert_true((plain[8].x - 39.75).abs() < 1.0e-7)
  let op = s.form.revise_freeform({ op: "guide", args: [2, 1, 3, 0], })
  g.layers[0] = { ..s, form: op, }
  let straight = compile_geometry(g, None, None, session~).0
  assert_true(
    (@scene.boundary(straight).properties().volume_mm3 - 58695.65217391304).abs() <
    1.0e-6,
  )
  guard op is PathLoft(_, _, route) else { fail("Lost path") }
  route.points[1] = vec(4, -2, 60)
  route.points[2] = vec(12, 6, 120)
  let bent = compile_geometry(g, None, None, session~).0
  assert_true(bent != straight)
  assert_eq(bent, compile_geometry(g, None, None).0)
  let suggestion = freeform_suggestion(
    g.layers[0],
    "Set total twist to 15 degrees",
    {
      "schema": "moonmold.freeform-plan.v1",
      "model": "qwen3:4b-instruct",
      "plan": { "steps": [{ "op": "twist", "args": [15] }] },
    },
  )
  g.layers[0] = suggestion
  let twisted = compile_geometry(g, None, None, session~).0
  assert_true(twisted != bent)
  assert_eq(
    twisted,
    compile_geometry(geometry_record(native(Json(g))), None, None).0,
  )
  let (path, gap, angle) = session.values[1].seam_reading(2, 1)
  assert_true(gap < 1.0e-8 && angle > 0)
  assert_true((path[8].x - 42.75).abs() < 1.0e-7 && path[8].y.abs() < 1.0e-7)
  let moved = suggestion.form.revise_freeform({ op: "position", args: [2, 45], })
  g.layers[0] = { ..s, form: moved, }
  let revised = compile_geometry(g, None, None, session~).0
  assert_true(revised != twisted)
  assert_eq(revised, compile_geometry(g, None, None).0)
  let last = session.values[1].shape
  g.layers[0] = {
    ..s,
    form: moved.revise_freeform({ op: "point", args: [2, 0, 0, 0], }),
  }
  assert_true(
    try {
      ignore(compile_geometry(g, None, None, session~))
      false
    } catch {
      _ => true
    },
  )
  assert_eq(session.values[1].shape, last)
}

///|
test "path loft keeps both endpoint parameters fixed" {
  let s = routed_section()
  for
    step in (
      [
        { op: "position", args: [1, 30], },
        { op: "position", args: [3, 50], },
        { op: "position", args: [2, 100], },
        { op: "station_height", args: [2, 30], },
      ] : Array[Instruction]) {
    assert_true(
      try {
        ignore(s.form.revise_freeform(step))
        false
      } catch {
        _ => true
      },
    )
  }
}
