///|
test "overlapping cutter footprints retain different choices by depth and replay AI edits" {
  let points = [
    (0.0, 0.0),
    (48, 0),
    (48, 6),
    (8, 6),
    (8, 24),
    (48, 24),
    (48, 30),
    (0, 30),
  ]
  let first = {
    ..new_section(1, New),
    form: Prism(30, 0),
    angles: vec(90, 0, 0),
    shift: vec(0, 30, 0),
    cursor: 9,
    nodes: points.mapi((i, p) => knot(i + 1, p.0, p.1)),
  }
  let second = {
    ..new_section(2, Remove),
    form: Prism(34, 0),
    nodes: rectangle_nodes(0, 0, 20, 34),
    shift: vec(32, -2, -2),
  }
  let g = geom_fixture([first, second])
  let session = SectionCompiler::new()
  let (base, _) = compile_geometry(g, None, None, session~)
  guard base is ["Cut", stock, [tool]] else { fail("Expected a cut") }
  let draft : Json = ["TrimMaterial", stock, tool, []]
  let rows = session.inspect_material(2, draft, [])
  assert_eq(rows.length(), 2)
  for r in rows {
    assert_eq(snap(r.volume), 2880)
    assert_eq(snap(r.centre.x), 40)
    assert_eq(snap(r.centre.y), 15)
  }
  assert_eq(snap((rows[0].centre.z - rows[1].centre.z).abs()), 24)
  let choices = rows.map(r => @brep.MaterialChoice::{
    faces: r.faces,
    remove: false,
  })
  let current = { ..second, combine: Selective(choices), }
  let edited = freeform_suggestion(current, "Cut region 1", {
    "schema": "moonmold.freeform-plan.v1",
    "model": "qwen3:4b-instruct",
    "plan": { "steps": [{ "op": "cut_region", "args": [1] }], "question": "" },
  })
  assert_true(
    { ..edited, suggestion: None, } == current.material_choice(0, true),
  )
  g.layers[1] = edited
  let saved = geometry_record(native(Json(g)))
  let shape = compile_geometry(saved, None, None, session~).0
  let result = @scene.boundary(shape).properties()
  assert_eq(snap(result.volume_mm3), 18720)
  assert_true((result.centroid_mm.z > 15) == (rows[0].centre.z < 15))
  assert_true(
    {
      ..edited.with_freeform_step({ op: "keep_region", args: [1], }),
      suggestion: None,
    } ==
    current,
  )
  for args in [[0.0], [1.5], [3], [1, 2]] {
    assert_true(
      (Some(current.with_freeform_step({ op: "cut_region", args, })) catch {
        _ => None
      })
      is None,
    )
  }
}

///|
// Circular 270 degree return, 10/20 mm radii. The cubic blade
// is x = 2.5 + 0.004 z² in part coordinates.
test "two editable lofts retain the lower end of a spring clip" {
  let r = 10.0 * 0.5.sqrt()
  fn profile(
    id : Int32,
    y : Double,
    h : Double,
    nodes : Array[Knot],
    combine : Combine,
  ) {
    {
      ..new_section(id, combine),
      nodes,
      shift: vec(0, y, 0),
      angles: vec(90, 0, 0),
      form: SmoothLoft([vec(1, 1, 0), vec(1, 1, h)]),
    }
  }
  let stock = profile(
    1,
    30,
    30,
    [
      { ..knot(1, 2 * r, 2 * r), edge: Arc(-20 - 2 * r), },
      knot(2, 2 * r, -2 * r),
      { ..knot(3, r, -r), edge: Arc(10 + r), },
      knot(4, r, r),
    ],
    New,
  )
  let tool = profile(
    2,
    32,
    34,
    [
      { ..knot(1, 4.804, 24), edge: Cubic(-3.072, -16, -3.072, 16), },
      knot(2, 4.804, -24),
      knot(3, 24, -24),
      knot(4, 24, 24),
    ],
    Remove,
  )
  let g = geom_fixture([stock, tool])
  let session = SectionCompiler::new()
  let (base, _) = compile_geometry(g, None, None, session~)
  guard base is ["Cut", a, [b]] else { fail("Expected a cut") }
  let rows = session.inspect_material(2, ["TrimMaterial", a, b, []], [])
  assert_eq(rows.length(), 2)
  let choices = rows.map(row => @brep.MaterialChoice::{
    faces: row.faces,
    remove: row.centre.z > 0,
  })
  g.layers[1] = { ..tool, combine: Selective(choices), }
  for
    (dx, volume) in [
      (0.0, 18696.67414),
      (-0.5, 18546.85830),
      (0.5, 18847.18880),
    ] {
    g.layers[1] = { ..g.layers[1], shift: vec(dx, 32, 0), }
    let shape = compile_geometry(g, None, None, session~).0
    let m = @scene.boundary(shape).properties()
    assert_true((m.volume_mm3 - volume).abs() < 0.0001)
    assert_true(m.centroid_mm.z < 0)
  }
}
