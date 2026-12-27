///|
fn test_key(body : @brep.Body, name : @brep.Reference) -> String raise {
  Support::{ reference: name, role: body.datum(name.occurrence, name).role, }.key()
}

///|
test "topology workplane resolves its prefix and preserves the last complete rebuild on failure" {
  let base = new_section(1, New)
  let first = compile_geometry(geom_fixture([base]), None, None).0
  let body = @scene.boundary(first)
  let names = body.catalog("i1")
  let top = body.faces
    .search_by(f => f.surface is Plane(_, n) && n.z > 0.99)
    .unwrap()
  let key = test_key(body, names.faces[top])
  let second = {
    ..new_section(2, Remove),
    anchor: key,
    shift: vec(0, 0, -3),
    nodes: rectangle_nodes(-3, -2, 6, 4),
  }
  let g = geometry_record(native(Json(geom_fixture([base, second]))))
  let session = SectionCompiler::new()
  let (before, _) = compile_geometry(g, None, None, session~)
  assert_true(
    (@scene.boundary(before).properties().volume_mm3 -
    (48 * 30 * 8 - 72).to_double()).abs() <
    1.0e-6,
  )
  assert_true(session.values[2].frame.origin == vec(24, 15, 5))
  g.layers[0] = {
    ..base,
    form: Prism(15, 0),
    nodes: rectangle_nodes(0, 0, 64, 30),
  }
  let (after, _) = compile_geometry(g, None, None, session~)
  assert_true(session.values[2].frame.origin == vec(32, 15, 12))
  assert_eq(after, compile_geometry(g, None, None).0)
  let old = session.supports[2].pose
  for
    bad in [
      key + " ",
      key.replace_all(old="i1", new="i2"),
      key.replace_all(old="Planar", new="Point"),
    ] {
    g.layers[1] = { ..second, anchor: bad, }
    assert_true(
      try {
        ignore(compile_geometry(g, None, None, session~))
        false
      } catch {
        _ => true
      },
    )
    assert_true(session.supports[2].pose == old)
  }
  g.layers[1] = second
  g.layers[0] = { ..base, id: 4, }
  assert_true(
    try {
      ignore(compile_geometry(g, None, None, session~))
      false
    } catch {
      _ => true
    },
  )
  g.layers[1] = { ..second, anchor: key.replace_all(old="g1/", new="g4/"), }
  ignore(compile_geometry(g, None, None, session~))
  assert_true(session.values[2].frame.origin == vec(24, 15, 5))
}

///|
test "topology mates compose occurrence placement once and follow driven stock" {
  let parent = {
    ..fixture_part("base", Cylinder(20, 20, 18, 48)),
    pose: { ..identity(), origin: vec(10, 20, 30), },
  }
  let child = fixture_part("pin", Box(6, 8, 12))
  let a = @scene.boundary(parent.shape())
  let b = @scene.boundary(child.shape())
  let j = a.faces.search_by(f => f.surface is Cylinder(_, _)).unwrap()
  let source = test_key(a, a.catalog("base").faces[j])
  for name in [b.catalog("pin").vertices[0], b.catalog("pin").edges[1]] {
    let target = test_key(b, name)
    let link = mate("pin", { ..fixture_link(Fixed), source, target, })
    let result = resolve_mates([parent, child], [link])
    let anchor = result[1].pose.compose(result[1].mount_point(target))
    assert_true(anchor.origin == vec(10, 20, 39))
    let resized = {
      ..parent,
      tree: fixture_part("base", Cylinder(30, 30, 26, 24)).tree,
    }
    let next = resolve_mates([resized, result[1]], [link])
    assert_true(
      next[1].pose.compose(next[1].mount_point(target)).origin ==
      vec(10, 20, 43),
    )
    assert_true(
      try {
        ignore(child.mount_point(source))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "a split or merged cap cannot inherit a section by proximity" {
  let stock : Json = ["Feature", "base", ["Box", 40, 20, 4]]
  let a = @scene.boundary(stock)
  let top = a.catalog("owner").faces.filter(f => f.owners == [["base/top"]])[0]
  let key = test_key(a, top)
  let split : Json = [
    "Cut",
    stock,
    [
      [
        "Move",
        { "x": 16, "y": -2, "z": -1 },
        ["Feature", "slot", ["Box", 8, 24, 6]],
      ],
    ],
  ]
  let merged : Json = [
    "Join",
    [
      stock,
      [
        "Move",
        { "x": 40, "y": 0, "z": 0 },
        ["Feature", "neighbor", ["Box", 8, 20, 4]],
      ],
    ],
  ]
  for changed in [split, merged] {
    let body = @scene.boundary(changed)
    assert_true(
      try {
        ignore(resolved_pose(changed, "owner", key))
        false
      } catch {
        _ => true
      },
    )
    // An explicitly selected surviving wall remains usable.
    let wall = body.catalog("owner").faces.filter(f => {
      f.owners == [["base/left"]]
    })
    assert_eq(wall.length(), 1)
    let replacement = test_key(body, wall[0])
    assert_true(replacement != key)
    ignore(resolved_pose(changed, "owner", replacement))
  }
}
