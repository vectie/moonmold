///|
test "shared regions drive independent pads, cuts and intersections after edits and replay" {
  let source = link_sketch(new_section(1, New))
  let d = source.drawing.unwrap()
  let cells = d.plan.solve(sketch_input(source.nodes)).cells()
  let left = cells.filter(c => c.contains(@solid.v(12, 0, 0)))[0]
  let right = cells.filter(c => c.contains(@solid.v(80, 7, 0)))[0]
  let pad = shared_section(2, Add, 1, [left.key])
  let pocket = shared_section(3, Remove, 1, [right.key])
  let keep = shared_section(4, Common, 1, [right.key])
  let session = SectionCompiler::new()
  for length in [80.0, 100.0, 63.0] {
    d.plan.rules[0] = { ..d.plan.rules[0], value: length, }
    let g = geometry_record(native(Json(geom_fixture([source, pad, pocket]))))
    let shape = compile_geometry(g, None, None, session~).0
    let base = @scene.boundary(
        compile_geometry(geom_fixture([source]), None, None).0,
      ).properties().volume_mm3
    assert_volume(shape, base + (left.area_mm2 - right.area_mm2) * 2)
    assert_eq(compile_geometry(g, None, None).0, shape)
    assert_eq(compile_geometry(g, None, None, session~).0, shape)
    assert_eq(session.lowered, 0)
    for n in [2, 3] {
      assert_true(
        (session.values[n].solution.points[1].x - length).abs() < 0.000001,
      )
      assert_true(session.values[n].source.nodes.is_empty())
    }
    g.layers.push(keep)
    assert_volume(
      compile_geometry(g, None, None, session~).0,
      2 * right.area_mm2,
    )
  }
}

///|
test "shared region consumers reject missing, cyclic, mixed and stale references" {
  let source = link_sketch(new_section(1, New))
  let pad = shared_section(2, Add, 1, source.drawing.unwrap().selected)
  let session = SectionCompiler::new()
  let g = geom_fixture([source, pad])
  let shape = compile_geometry(g, None, None, session~).0
  for
    bad in [
      shared_section(2, Add, 2, ["stale"]),
      shared_section(2, Add, 3, ["stale"]),
      shared_section(2, Add, 1, ["stale"]),
      { ..pad, drawing: source.drawing, },
      { ..pad, form: Prism(5, 2), },
    ] {
    assert_true(
      try {
        ignore(
          compile_geometry(geom_fixture([source, bad]), None, None, session~),
        )
        false
      } catch {
        _ => true
      },
    )
    assert_eq(compile_geometry(g, None, None, session~).0, shape)
    assert_eq(session.lowered, 0)
  }
}
