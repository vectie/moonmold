///|
test "region feature carries solved points, preserves selection across span edits and compiles to native cuts" {
  let s = link_sketch(new_section(1, New))
  let g = geometry_record(native(Json(geom_fixture([s]))))
  let session = SectionCompiler::new()
  let d = g.layers[0].drawing.unwrap()
  for length in [80.0, 100.0, 63.0] {
    d.plan.rules[0] = { ..d.plan.rules[0], value: length, }
    let result = compile_geometry(g, None, None, session~)
    assert_eq(compile_geometry(g, None, None).0, result.0)
    let angle = @math.asin(5.0 / length)
    let area = 25.0 * (length * length - 25).sqrt() +
      121.5 * @math.PI +
      125.0 * angle
    assert_volume(result.0, area * 6)
    assert_true(
      (session.values[1].solution.points[1].x - length).abs() < 1.0e-7,
    )
    ignore(compile_geometry(g, None, None, session~))
    assert_eq(session.lowered, 0)
  }
  let old = session.values[1].shape
  d.plan.entities[0] = { ..d.plan.entities[0], construction: true, }
  assert_true(
    try {
      ignore(compile_geometry(g, None, None, session~))
      false
    } catch {
      _ => true
    },
  )
  assert_eq(session.values[1].shape, old)
  d.plan.entities[0] = { ..d.plan.entities[0], construction: false, }
  ignore(compile_geometry(g, None, None, session~))
  assert_eq(session.sketches[1].cells.length(), 5)
  assert_eq(session.lowered, 0)
}

///|
test "region sketch geometry editing and v16 drivers use the same compiler" {
  let s = convert_path(new_section(1, New))
  let d = s.drawing.unwrap()
  let layout = d.plan.solve(sketch_input(s.nodes))
  let split = s.edit_geometry(layout, 1, 2, 0.5, 0)
  let plan = split.drawing.unwrap().plan
  let cells = plan.solve(sketch_input(split.nodes)).cells()
  assert_eq(cells.length(), 1)
  assert_true((cells[0].area_mm2 - 1440).abs() < 0.00001)
  let copied = s.edit_geometry(layout, 1, 1, 10, 0)
  let drawing = copied.drawing.unwrap()
  assert_eq(drawing.plan.solve(sketch_input(copied.nodes)).cells().length(), 2)
  let stock : Json = ["Box", 80, 60, 12]
  let bottom = plane_support(stock, "i1", "~/bottom")
  let links = { ..Links::new(), end: ToFace(bottom, -2), reverse: true, }
  let cut = {
    ..s,
    combine: Remove,
    anchor: plane_support(stock, "i1", "~/top").key(),
    shift: vec(-24, -15, 0),
    links: Some(links),
  }
  let g = { ..geom_fixture([cut]), create: false, }
  assert_volume(
    compile_geometry(g, Some(stock), None).0,
    80 * 60 * 12 - 1440 * 10,
  )
}

///|
test "trim and extend a shared line against mirrored guides without moving its neighbour" {
  let s = convert_path(new_section(1, New))
  fn solved(x : Section) -> @sketch.Layout raise {
    x.drawing.unwrap().plan.solve(sketch_input(x.nodes))
  }
  let inner = s.edit_geometry(solved(s), 2, 0, 36, 0)
  let cut = inner.edit_geometry(solved(inner), 1, 3, 1, 5)
  assert_eq(cut.nodes.last().unwrap().u, 24.0)
  assert_eq(cut.nodes[1].u, 48.0)
  let outer = cut.edit_geometry(solved(cut), 2, 0, 60, 0)
  let longer = outer.edit_geometry(solved(outer), 1, 4, 0, 6)
  assert_eq(longer.nodes.last().unwrap().u, 72.0)
  assert_true(solved(longer).entities[1].shape is Line(2, 3))
}

///|
test "disjoint selected islands become two solids with independent bores" {
  let s = link_sketch(new_section(1, New))
  let d = s.drawing.unwrap()
  let plan = {
    ..d.plan,
    entities: d.plan.entities.map(g => {
      if g.id == 3 || g.id == 4 {
        { ..g, construction: true, }
      } else {
        g
      }
    }),
  }
  let cells = plan.solve(sketch_input(s.nodes)).cells()
  let selected = cells.filter(c => c.loops.length() == 2).map(c => c.key)
  assert_eq(selected.length(), 2)
  let g = geom_fixture([{ ..s, drawing: Some({ plan, selected, }), }])
  assert_volume(compile_geometry(g, None, None).0, 284.0 * @math.PI * 6)
}
