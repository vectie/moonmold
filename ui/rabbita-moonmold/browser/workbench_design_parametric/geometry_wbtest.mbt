///|
fn geom_fixture(layers : Array[Section]) -> Geometry {
  { kind: "geometry", id: "i1", create: true, next: 10, layers, }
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
  assert_true(solid is [String("Transform"), _, [String("Loft"), _, _]])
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
        ignore(bad.solid())
        false
      } catch {
        _ => true
      },
    )
  }
}
