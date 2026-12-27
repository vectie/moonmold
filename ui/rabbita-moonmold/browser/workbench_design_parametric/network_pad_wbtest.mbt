///|
test "network pad edits a shared crossing and keeps an exact rectangular datum" {
  let layer = new_section(1, New)
  let heights = [6.0, 9, 6, 9, 14, 9, 6, 9, 6]
  let grid = ShapeOp::HeightGrid(heights, 0.45, 0.5)
  let next = grid.revise_freeform({ op: "height", args: [2, 2, 18], })
  assert_eq(heights[4], 14)
  for form in [grid, next] {
    let g = geom_fixture([{ ..layer, form, }])
    let (solid, _) = compile_geometry(
      geometry_record(native(Json(g))),
      None,
      None,
    )
    guard solid is ["Transform", _, ["Feature", "g1", ["Freeform", spec]]] else {
      fail("Missing network")
    }
    let construction : @brep.Construction = @json.from_json(spec)
    guard construction is NetworkPad(u, rows, w, guides) else {
      fail("Expected both families")
    }
    let patch = @nurbs.network(u, rows, w, guides)
    assert_true(
      (patch.at(0.45, 0.5).point.z - (if form == grid { 14.0 } else { 18.0 })).abs() <
      1.0e-8,
    )
    let b = @brep.construct("g1", construction).body()
    b.validate()
    assert_true(b.properties().volume_mm3 > 48 * 30 * 6)
  }
  for args in [[0.0, 1, 10], [2.5, 1, 10], [1, 2, 0], [2, 2]] {
    assert_true(
      (Some(grid.revise_freeform({ op: "height", args, })) catch { _ => None })
      is None,
    )
  }
}

///|
test "intersected network pads share a shell opening across manual and proposed edits" {
  let a = {
    ..new_section(1, New),
    form: HeightGrid([6, 9, 12, 7, 10, 13, 6, 9, 12], 0.5, 0.5),
  }
  let b = {
    ..new_section(2, Common),
    form: HeightGrid([12, 9, 6, 13, 10, 7, 12, 9, 6], 0.5, 0.5),
  }
  let stock = compile_geometry(geom_fixture([a, b]), None, None).0
  let body = @scene.boundary(stock)
  let i = body.faces.search_by(f => f.sources.contains("g1/bottom")).unwrap()
  let key = Support::{ reference: body.bind("i1", Face, i), role: Planar, }.key()
  let section = direct_layer(3, key, Hollow(1, None))
  let edit = face_suggestion(section, "Use 0.5 mm walls", {
    "schema": "moonmold.face-plan.v1",
    "model": "qwen3:4b-instruct",
    "plan": { "steps": [{ "op": "shell", "args": [0.5] }] },
  })
  let g = geom_fixture([a, b, edit])
  let session = SectionCompiler::new()
  let cold = compile_geometry(
      geometry_record(native(Json(g))),
      None,
      None,
      session~,
    ).0
  let shell = @scene.boundary(cold)
  let volume = shell.properties().volume_mm3
  // The ridge coincides with a repeated knot in both networks.
  for density in [12, 48] {
    let mesh = shell.mesh(density~).topology()
    assert_eq(
      mesh.boundary_edges + mesh.nonmanifold_edges + mesh.orientation_errors,
      0,
    )
  }
  assert_true(volume > 0 && volume < body.properties().volume_mm3)
  g.layers[2] = direct_layer(3, key, Hollow(0.5, None))
  assert_eq(cold, compile_geometry(g, None, None, session~).0)
  let before = session.values[3].shape
  g.layers[2] = direct_layer(3, key, Hollow(15, None))
  assert_true(
    try {
      ignore(compile_geometry(g, None, None, session~))
      false
    } catch {
      _ => true
    },
  )
  assert_eq(before, session.values[3].shape)
  g.layers[2] = edit
  assert_eq(cold, compile_geometry(g, None, None, session~).0)
}
