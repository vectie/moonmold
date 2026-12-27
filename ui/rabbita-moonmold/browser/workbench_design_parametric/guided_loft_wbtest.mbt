///|
fn guided_section() -> Section {
  let s = new_section(1, New)
  let middle = local_profile(rectangle_nodes(0, 0, 36, 30), 24)
  { ..s, form: GuidedLoft([middle, local_profile(s.nodes, 48)], []), }
}

///|
test "guided loft changes an independent section and measures the shared wall" {
  let s = guided_section()
  let g = geom_fixture([s])
  let session = SectionCompiler::new()
  let first = compile_geometry(g, None, None, session~).0
  // Mean width of the natural cubic through 48,36,48 is 40.5.
  let volume = @scene.boundary(first).properties().volume_mm3
  assert_true((volume - 58320).abs() < 1.0e-6, msg=volume.to_string())
  let (_, gap, angle) = session.values[1].seam_reading(2, 1)
  assert_true(
    gap < 1.0e-8 && (angle - 90).abs() < 1.0e-6,
    msg=angle.to_string(),
  )
  let step : Instruction = { op: "guide", args: [2.0, 1, 3, 0], }
  let changed = freeform_suggestion(s, "Guide P2 span 1, X 3 and Y 0", {
    "schema": "moonmold.freeform-plan.v1",
    "model": "qwen3:4b-instruct",
    "plan": { "steps": [Json(step)] },
  })
  g.layers[0] = changed
  let cold = compile_geometry(geometry_record(native(Json(g))), None, None).0
  let live = compile_geometry(g, None, None, session~).0
  assert_eq(live, cold)
  let (path, gap, _) = session.values[1].seam_reading(2, 1)
  assert_true(gap < 1.0e-8)
  assert_true((path[8].x - 42.75).abs() < 1.0e-7, msg=path[8].x.to_string())
  assert_true((path[16].x - 36).abs() < 1.0e-7)
  // Integrate the natural cubic through X=48,42.75,36,48 at
  // Z=0,12,24,48 on one side and the original spline on the other.
  assert_true(
    (@scene.boundary(live).properties().volume_mm3 - 58695.65217391304).abs() <
    1.0e-6,
  )
  guard changed.form is GuidedLoft(rows, bends) else {
    fail("Missing profiles")
  }
  rows[0].nodes[1] = { ..rows[0].nodes[1], u: 39, }
  let revised = compile_geometry(g, None, None, session~).0
  assert_true(revised != live)
  assert_eq(revised, compile_geometry(g, None, None).0)
  assert_eq(session.values[1].source.nodes[1].u, 48)
  assert_eq(rows[1].nodes[1].u, 48)
  let valid = session.values[1].shape
  bends[0] = { ..bends[0], vertex: 33, }
  g.layers[0] = { ..changed, suggestion: None, }
  assert_true(
    try {
      ignore(compile_geometry(g, None, None, session~))
      false
    } catch {
      _ => true
    },
  )
  assert_eq(session.values[1].shape, valid)
}

///|
test "guided loft resolves earlier sketch identities and invalidates a changed source" {
  let source = new_section(1, New)
  let g = geom_fixture([
    source,
    {
      ..guided_section(),
      id: 2,
      combine: Add,
      form: GuidedLoft(
        [{ ..local_profile(source.nodes, 24), sketch: Some(1), }],
        [],
      ),
    },
  ])
  let live = SectionCompiler::new()
  ignore(compile_geometry(g, None, None, session=live))
  let cached = live.values[2].shape
  ignore(compile_geometry(g, None, None, session=live))
  assert_eq(live.lowered, 0)
  source.nodes[1] = { ..source.nodes[1], u: 43, }
  let shape = compile_geometry(g, None, None, session=live).0
  assert_true(live.values[2].shape != cached)
  assert_eq(shape, compile_geometry(g, None, None).0)
  guard g.layers[1].form is GuidedLoft(rows, _) else { fail("Missing link") }
  rows[0] = { ..rows[0], sketch: Some(3), }
  let error = try {
    ignore(compile_geometry(g, None, None, session=live))
    ""
  } catch {
    e => message(e)
  }
  assert_true(error.contains("g3"), msg=error)
  rows[0] = { ..rows[0], sketch: Some(1), }
  assert_eq(shape, compile_geometry(g, None, None, session=live).0)
}

///|
test "guided loft preserves a selected seam after rotating an independent profile" {
  let s = guided_section()
  guard s.form is GuidedLoft(rows, _) else { fail("Missing sections") }
  let guides = [
    { vertex: 2, span: 1, dx: 3.0, dy: 0.0, },
    { vertex: 3, span: 2, dx: 0, dy: 1, },
  ]
  let g = geom_fixture([{ ..s, form: GuidedLoft(rows, guides), }])
  let expected = compile_geometry(g, None, None).0
  let row = rows[0]
  let nodes = row.nodes
  rows[0] = { ..row, nodes: [nodes[2], nodes[3], nodes[0], nodes[1]], }
  assert_eq(compile_geometry(g, None, None).0, expected)
  rows[0] = { ..row, seam: 95, }
  let reason = try {
    ignore(compile_geometry(g, None, None))
    ""
  } catch {
    e => message(e)
  }
  assert_true(reason.contains("2"), msg=reason)
  rows[0] = row
  let op = g.layers[0].form
  let revised = op.revise_freeform({ op: "station_height", args: [2, 25], })
  assert_true(revised is GuidedLoft([{ z: 25, .. }, _], _))
  assert_true(op is GuidedLoft([{ z: 24, .. }, _], _))
  for
    step in [
      Instruction::{ op: "guide", args: [1.5, 1, 0, 0], },
      { op: "guide", args: [1, 3, 0, 0], },
      { op: "station_height", args: [1, 30], },
      { op: "guide", args: [1, 1, 2], },
    ] {
    assert_true((Some(op.revise_freeform(step)) catch { _ => None }) is None)
  }
}

///|
test "guided loft aligns unequal edge counts without sampling the input profiles" {
  let s = guided_section()
  let middle = [
    knot(1, 0, 0),
    knot(2, 36, 0),
    knot(5, 42, 15),
    knot(3, 36, 30),
    knot(4, 0, 30),
  ]
  let g = geom_fixture([
    {
      ..s,
      cursor: 6,
      form: GuidedLoft([local_profile(middle, 48)], [
        { vertex: 2, span: 1, dx: 1, dy: 0, },
      ]),
    },
  ])
  let session = SectionCompiler::new()
  let shape = compile_geometry(g, None, None, session~).0
  let part = @scene.boundary(shape)
  assert_eq(part.faces.filter(f => f.surface is Spline(_)).length(), 8)
  let (_, gap, _) = session.values[1].seam_reading(2, 1)
  assert_true(gap < 1.0e-8)
  assert_eq(part.mesh(density=24).topology().boundary_edges, 0)
}

///|
test "guided loft preserves circular section weights with a curved guide" {
  let layer = guided_section()
  guard layer.form is GuidedLoft(rows, _) else { fail("Missing sections") }
  for nodes in [layer.nodes, rows[0].nodes, rows[1].nodes] {
    nodes[0] = { ..nodes[0], edge: Arc(-4), }
  }
  let g = geom_fixture([
    {
      ..layer,
      form: GuidedLoft(rows, [{ vertex: 2, span: 1, dx: 2, dy: 0, }]),
    },
  ])
  let body = @scene.boundary(compile_geometry(g, None, None).0)
  assert_true(
    body.faces.any(f => {
      f.surface is Spline(net) &&
      net.net.any(row => row.any(p => p.weight != 1))
    }),
  )
  assert_eq(body.mesh(density=24).topology().boundary_edges, 0)
}
