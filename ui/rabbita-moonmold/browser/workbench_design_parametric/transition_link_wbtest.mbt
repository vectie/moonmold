///|
fn housing_shape(
  x : Double,
  restore~ : Bool = false,
  split~ : Bool = false,
) -> Json raise {
  let ps = [
    vec(x, 0.38, 0),
    vec(0.38, 0.4, 0),
    vec(0.36, 0.62, 0),
    vec(x, 0.6, 0),
  ]
  if split {
    ps.insert(1, vec(0.29, 0.33, 0))
  }
  let spec = PanelSpec::{
    next: 2,
    thickness: 1.2,
    loops: [
      { id: 1, outer: false, restored: restore, curve: Outline(ps, false), },
    ],
  }
  let s = {
    ..new_section(1, New),
    form: Panel([6, 8, 6, 6, 9, 6, 6, 8, 6], 0.5, 0.5, spec),
  }
  compile_geometry(geom_fixture([s]), None, None).0
}

///|
fn insert_layer(session : SectionCompiler, id : String) -> Section raise {
  let body = @scene.boundary(session.peers[id].shape)
  let i = body.faces.search_by(f => f.sources == ["g1/source"]).unwrap()
  let face = body.bind(id, Face, i)
  let hit = session.trim_face(face, identity())
  fn side(end : Bool) -> BridgeEnd raise {
    let p = BridgeEnd::initial(end)
    let edge = hit.edge_key(face, "L1", if end { 2 } else { 0 })
    {
      ..p,
      shift: vec(0, 0, 0),
      live: Some(edge),
      join: { ..p.join, edge: -1, loop_name: "", scale: 0.08, },
    }
  }
  {
    ..new_section(1, New),
    form: Transition({ first: side(false), last: side(true), thickness: 1, }),
  }
}

///|
test "a new part follows the exact two sides of an upstream cut in the owner frame" {
  let parent = Peer::{ shape: housing_shape(0.18), pose: identity(), }
  let cache = SectionCompiler::new(peers=Map([("i2", parent)]))
  let layer = insert_layer(cache, "i2")
  let g = geometry_record(native(Json(geom_fixture([layer]))))
  assert_eq(g.dependencies(), ["i2"])
  assert_eq(g.consumers("i2", "g1"), ["i1 · g1"])
  fn run() -> Json raise {
    let result = compile_geometry(g, None, None, session=cache).0
    assert_eq(
      result,
      compile_geometry(
        g,
        None,
        None,
        session=SectionCompiler::new(peers=cache.peers),
      ).0,
    )
    result
  }
  let initial = run()
  let a = @scene.boundary(initial)
  a.validate()
  assert_eq(run(), initial)
  assert_eq(cache.lowered, 0)
  cache.peers["i2"] = { ..parent, shape: housing_shape(0.12), }
  let wider = run()
  assert_eq(cache.lowered, 1)
  let b = @scene.boundary(wider)
  b.validate()
  assert_true(b.properties().volume_mm3 > a.properties().volume_mm3)
  cache.peers["i2"] = {
    ..parent,
    pose: placement_frame(vec(7, 11, 3), vec(2, 4, 17)),
  }
  let moved = run()
  let delta = @scene.boundary(moved).properties().centroid_mm.sub(
    cache.peers["i2"].pose.native_frame().point(a.properties().centroid_mm),
  )
  assert_true(delta.length() < 1.0e-6)
  g.layers[0] = { ..layer, shift: vec(6, -1, 3), angles: vec(5, 8, -16), }
  let local_part = @scene.boundary(run())
  assert_true(
    local_part.properties().centroid_mm
    .sub(@scene.boundary(moved).properties().centroid_mm)
    .length() <
    1.0e-6,
  )
  g.layers[0] = layer
  cache.peers["i2"] = { ..parent, shape: housing_shape(0.18, restore=true), }
  assert_true((Some(run()) catch { _ => None }) is None)
  cache.peers["i2"] = parent
  assert_eq(run(), initial)
  assert_true(
    (Some(compile_geometry(g, None, None)) catch { _ => None }) is None,
  )
  assert_true(
    (Some(layer.with_freeform_step({ op: "trim_bow", args: [1, 15], })) catch {
      _ => None
    })
    is None,
  )
}

///|
test "reselect after a changed wire even when both side wall names are still present" {
  let initial = housing_shape(0.18)
  let parent = Peer::{ shape: initial, pose: identity(), }
  let session = SectionCompiler::new(peers=Map([("i2", parent)]))
  let g = geom_fixture([insert_layer(session, "i2")])
  let before = compile_geometry(g, None, None, session~).0
  let changed = housing_shape(0.18, split=true)
  session.peers["i2"] = { ..parent, shape: changed, }
  assert_true(
    (Some(compile_geometry(g, None, None, session~)) catch { _ => None })
    is None,
  )
  let draft = RepairDraft::new(undef(), "i2")
  draft.peers.push(g)
  for _ in 0..<2 {
    draft.first = None
    assert_true(
      (try {
        draft.downstream("i2", changed)
        true
      } catch {
        _ => false
      }) ==
      false,
    )
    let issue = draft.first.unwrap()
    assert_true(!issue.recovered && issue.key.kind is Edge)
    (issue.replace)(issue.key)
  }
  draft.first = None
  draft.downstream("i2", changed)
  assert_true(draft.first is None)
  let after = compile_geometry(g, None, None, session~).0
  assert_true(
    (@scene.boundary(before).properties().volume_mm3 -
    @scene.boundary(after).properties().volume_mm3).abs() <
    1.0e-7,
  )
  assert_eq(draft.changed[0], "g:i1")
}

///|
test "assembly traversal resolves a live bridge in either order and refuses a cycle" {
  let shape = housing_shape(0.18)
  let parent = {
    ..fixture_part("i2", Box(1, 1, 1)),
    tree: None,
    seed: Some(shape),
  }
  let session = SectionCompiler::new(
    peers=Map([("i2", Peer::{ shape, pose: identity(), })]),
  )
  let g = geom_fixture([insert_layer(session, "i2")])
  let part = {
    ..fixture_part("i1", Box(1, 1, 1)),
    tree: None,
    geometry: Some(g),
  }
  let a = resolve_mates([part, parent], [])[0]
  let b = resolve_mates([parent, part], [])[1]
  assert_eq(a.shape(), b.shape())
  let loopback = mate("i2", {
    ..fixture_link(Fixed),
    parent: "i1",
    source: "origin",
    target: "origin",
  })
  assert_true(
    (Some(resolve_mates([parent, part], [loopback])) catch { _ => None })
    is None,
  )
  assert_true((Some(resolve_mates([part], [])) catch { _ => None }) is None)
}
