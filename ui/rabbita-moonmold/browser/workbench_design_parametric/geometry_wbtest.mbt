///|
fn geom_fixture(layers : Array[Section]) -> Geometry {
  { kind: "geometry", id: "i1", create: true, next: 10, layers, }
}

///|
test "sweep recovery preserves the failing station or pair of spans" {
  assert_eq(
    sweep_recovery(
      "tube/handle: Sweep clearance unresolved between spans 7 and 21. Separate the path or reduce the profile",
    ),
    Some(
      "无法确认扫掠第 7 段与第 21 段的间隙。请拉开两段路径或缩小截面。",
    ),
  )
  assert_eq(
    sweep_recovery(
      "Sweep clearance unresolved at station 12. Reduce the profile or increase the bend radius",
    ),
    Some(
      "扫掠在站位 12 附近无法确认间隙。请缩小截面或增大弯曲半径。",
    ),
  )
  assert_eq(sweep_recovery("Stationary sweep path"), None)
}

///|
test "wall recovery names the section edge, pair or cap after a producer path" {
  let cases = [
    ("Offset collapses the opening. Reduce wall thickness", "减小壁厚"),
    ("Offset meets another roof. Reduce wall thickness", "相邻曲面"),
    ("Mixed inside and outside roof seams", "分开抽壳"),
    ("Ambiguous mixed roof seams", "裁剪顺序"),
    ("Unresolved mixed roof junction", "裁剪顺序"),
    ("Inconsistent roof seam", "转向不一致"),
    ("Choose an opening opposite the freeform face", "开口"),
    ("Extend the offset surfaces to their common ridge", "交线"),
    ("Tangent offset surfaces", "相切"),
    ("Expected adjacent freeform roofs", "相邻曲面"),
    (
      "Wall clearance unresolved on profile edge 4. Check section alignment and curve handles",
      "第 4 条边",
    ),
    (
      "Wall clearance unresolved between profile edges 1 and 6. Move the sections or adjust the guides",
      "第 1、6 条边",
    ),
    (
      "Cap clearance unresolved at start on profile edge 2. Move intermediate sections away from the cap",
      "起始端盖",
    ),
    (
      "Cap clearance unresolved at end on profile edge 3. Move intermediate sections away from the cap",
      "结束端盖",
    ),
    (
      "Wall rails disagree. Align the section weights or supply a common guide",
      "统一截面权重",
    ),
  ]
  for (reason, expected) in cases {
    guard wall_recovery("stock/loft: " + reason) is Some(zh) else {
      fail(reason)
    }
    assert_true(zh.contains(expected))
  }
  assert_eq(
    wall_recovery("Sweep clearance unresolved at station 3. Reduce the profile"),
    None,
  )
}

///|
test "directed sketch dimensions, arcs, cubic segments and selected rounds survive edits" {
  let s = new_section(1, New)
  let nodes = s.nodes
  let a = resolve_knots(nodes)
  assert_eq(a[2].x, 48.0)
  nodes[1] = { ..nodes[1], u: 60, }
  nodes[2] = { ..nodes[2], edge: Arc(10), }
  let r = contour(nodes)
  assert_true(r.any(p => p.y < 21 && p.x > 25 && p.x < 35))
  assert_eq(resolve_knots(nodes)[2].x, 60.0)
  nodes[2] = { ..nodes[2], edge: Cubic(-20, 6, 20, 6), }
  nodes[0] = { ..nodes[0], corner: 3, }
  nodes[1] = { ..nodes[1], corner: -1, }
  let ring = contour(nodes)
  assert_true(ring.any(p => p.y > 34))
  assert_true(ring.length() > 30)
  let g = geom_fixture([s])
  let decoded = geometry_record(native(Json(g)))
  let (solid, _) = compile_geometry(decoded, None, None)
  assert_true(
    solid
    is [
      String("Transform"),
      _,
      [String("Feature"), String("g1"), [String("Extrude"), _, _]],
    ],
  )
  nodes[0] = { ..nodes[0], from_u: 2, }
  assert_true(
    try {
      ignore(contour(nodes))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "arbitrary rigid planes, named downstream datums and local cuts follow height" {
  let first = {
    ..new_section(2, New),
    angles: vec(90, 0, 0),
    shift: vec(1, 2, 3),
  }
  let cut = {
    ..new_section(4, Remove),
    anchor: "g2.end",
    shift: vec(2, 2, -2),
    nodes: rectangle_nodes(0, 0, 4, 5),
  }
  let g = geom_fixture([first, cut])
  let (body, pts) = compile_geometry(g, None, None)
  assert_true(body is [String("Cut"), _, _])
  guard pts.search_by(p => p.key == "g4") is Some(i) else {
    fail("missing frame")
  }
  assert_eq(Json(pts[i].frame.origin), Json(vec(3, -4, 5)))
  g.layers[0] = { ..first, form: Prism(13, 4), }
  let (_, updated) = compile_geometry(g, None, None)
  assert_eq(updated[i].frame.origin.y, -9.0)
  for key in ["g9.end", "g2.p11", "g2.e2-4", "g4"] {
    g.layers[1] = { ..cut, anchor: key, }
    assert_true(
      try {
        ignore(compile_geometry(g, None, None))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "profile offset, open ribs, sweeps, turns and two-section lofts" {
  let s = new_section(1, New)
  let expanded = { ..s, offset: 2, }.samples()
  assert_eq(expanded[0].x, -2.0)
  assert_eq(expanded[2].y, 32.0)
  let rib = {
    ..s,
    form: Rib(8, 2),
    nodes: [knot(1, 0, 0), knot(2, 10, 0), knot(3, 10, 10)],
  }
  assert_true((winding(rib.samples()) - 80).abs() < 1.0e-6)
  for
    form in [
      Turn(240, 60),
      Rail([vec(0, 0, 0), vec(0, 0, 50)]),
      Loft(20, rectangle_nodes(4, 4, 20, 10)),
      Prism(15, -10),
    ] {
    let section = { ..s, form, combine: Common, }
    let (body, _) = compile_geometry(
      geom_fixture([section]),
      Some(["Box", 25, 50, 30]),
      None,
    )
    assert_true(body is [String("Common"), _, _])
  }
  for
    bad in [
      { ..s, offset: -20, },
      {
        ..s,
        nodes: [knot(1, 0, 0), knot(2, 5, 5), knot(3, 0, 5), knot(4, 5, 0)],
      },
      { ..s, form: Loft(5, rib.nodes), },
      { ..s, form: Turn(360, 2), },
    ] {
    assert_true(
      try {
        ignore(compile_geometry(geom_fixture([bad]), None, None))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "incremental section queries follow only changed local inputs and resolved datums" {
  let first = new_section(1, New)
  let cut = {
    ..new_section(2, Remove),
    anchor: "g1.end",
    shift: vec(0, 0, -4),
    nodes: rectangle_nodes(5, 5, 2, 2),
  }
  let g = geom_fixture([first, cut, new_section(3, Add)])
  let session = SectionCompiler::new()
  fn check(work : (Int32, Int32, Int32)) -> Unit raise {
    let (body, anchors) = compile_geometry(g, None, None, session~)
    let (cold, other) = compile_geometry(g, None, None)
    assert_eq(body, cold)
    assert_eq(Json(anchors.map(p => p.frame)), Json(other.map(p => p.frame)))
    assert_eq((session.sampled, session.lowered, session.placed), work)
  }
  check((3, 3, 3))
  check((0, 0, 0))
  g.layers[0] = { ..first, form: Prism(12, 0), }
  check((0, 1, 2))
  cut.nodes[1] = { ..cut.nodes[1], u: 4, }
  check((1, 1, 1))
  g.layers[1] = { ..cut, shift: vec(2, 1, -4), }
  check((0, 0, 1))
  let rail = [vec(0, 0, 0), vec(0, 0, 8)]
  g.layers[2] = { ..g.layers[2], form: Rail(rail), }
  check((0, 1, 1))
  rail[1] = vec(0, 0, 12)
  check((0, 1, 1))
  let before = first.nodes[0]
  first.nodes[0] = { ..before, from_u: 2, }
  let problem = try {
    ignore(compile_geometry(g, None, None, session~))
    ""
  } catch {
    e => message(e)
  }
  assert_true(problem.contains("g1") && problem.contains("P1.U"), msg=problem)
  first.nodes[0] = before
  check((0, 0, 0))
  ignore(g.layers.pop())
  check((0, 0, 0))
  assert_eq(session.values.length(), 2)
}

///|
test "freeform sections keep typed station edits, freeze and reject reversed order" {
  let s = new_section(1, New)
  let path = [vec(0, 0, 0), vec(1, 0, 50), vec(10, 3, 100)]
  let rows = [vec(1, 1, 0), vec(1.3, 0.8, 25), vec(1, 1, 60)]
  for form in [ShapeOp::SmoothLoft(rows), SmoothSweep(path, 20, 0.7)] {
    let g = geom_fixture([{ ..s, form, }])
    let decoded = geometry_record(native(Json(g)))
    let (solid, _) = compile_geometry(decoded, None, None)
    guard solid
      is [
        String("Transform"),
        _,
        [String("Feature"), String("g1"), [String("Freeform"), spec]],
      ] else {
      fail("Missing freeform instruction")
    }
    let body = @brep.construct("g1", @json.from_json(spec)).body()
    assert_true(body.properties().volume_mm3 > 1000)
    assert_true(body.faces.any(f => f.surface is Spline(_)))
  }
  let snap = { ..s, form: SmoothLoft(rows), }.freeze()
  rows[1] = vec(1, 1, 61)
  assert_true(snap.form != SmoothLoft(rows))
  let bad = geom_fixture([{ ..s, form: SmoothLoft(rows), }])
  assert_true(
    (Some(compile_geometry(bad, None, None)) catch { _ => None }) is None,
  )
}

///|
test "freeform suggestion replays only on its selected operation" {
  let s = {
    ..new_section(1, New),
    form: SmoothLoft([vec(1, 1, 0), vec(1, 1, 50)]),
  }
  let next = freeform_suggestion(s, "Section 2 scale X 1.4 Y 1.2 at 65 mm", {
    "schema": "moonmold.freeform-plan.v1",
    "model": "qwen3:4b-instruct",
    "plan": {
      "steps": [{ "op": "section", "args": [2, 1.4, 1.2, 65] }],
      "question": "",
    },
  })
  let g = geometry_record(native(Json(geom_fixture([next]))))
  ignore(compile_geometry(g, None, None))
  assert_eq(g.layers[0].form is SmoothLoft([_, { z: 65, .. }]), true)
  let stale = geom_fixture([{ ..next, form: s.form, }])
  assert_true(
    (Some(compile_geometry(stale, None, None)) catch { _ => None }) is None,
  )
  assert_true(
    (Some(s.form.revise_freeform({ op: "twist", args: [25], })) catch {
      _ => None
    })
    is None,
  )
}
