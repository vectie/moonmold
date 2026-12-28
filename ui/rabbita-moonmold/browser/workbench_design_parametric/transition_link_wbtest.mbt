///|
fn housing_shape(
  x : Double,
  restore~ : Bool = false,
  split~ : Bool = false,
  divide~ : Bool = false,
  rotate~ : Int32 = 0,
  smooth~ : Bool = false,
  kink~ : Bool = false,
  lift~ : Double = 0,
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
  if divide || kink {
    ps.push(vec(if kink { x - 0.01 } else { x }, 0.49, 0))
  }
  for _ in 0..<rotate {
    ps.push(ps.remove(0))
  }
  let spec = PanelSpec::{
    next: 2,
    thickness: 1.2,
    loops: [
      { id: 1, outer: false, restored: restore, curve: Outline(ps, smooth), },
    ],
  }
  let s = {
    ..new_section(1, New),
    form: Panel([6, 8, 6, 6, 9 + lift, 6, 6, 8, 6], 0.5, 0.5, spec),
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
test "legacy links require explicit repair on changed wires and gain interval evidence when reselected" {
  let initial = housing_shape(0.18)
  let parent = Peer::{ shape: initial, pose: identity(), }
  let session = SectionCompiler::new(peers=Map([("i2", parent)]))
  let g = geom_fixture([insert_layer(session, "i2")])
  guard g.layers[0].form is Transition(pair) else { fail("transition") }
  fn legacy(p : BridgeEnd) -> BridgeEnd {
    { ..p, live: p.live.map(link => { ..link, path: None, }), }
  }
  g.layers[0] = {
    ..g.layers[0],
    form: Transition({
      ..pair,
      first: legacy(pair.first),
      last: legacy(pair.last),
    }),
  }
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
  assert_true(g.layers[0].form.trim_links().all(link => link.path is Some(_)))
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

///|
test "a live join uses the current chart through splits, edits, cyclic changes and a bend requiring repair" {
  let parent = Peer::{ shape: housing_shape(0.18), pose: identity(), }
  let session = SectionCompiler::new(peers=Map([("i2", parent)]))
  let g = geometry_record(
    native(Json(geom_fixture([insert_layer(session, "i2")]))),
  )
  let saved = Json(g).stringify()
  fn build(shape : Json) -> Json raise {
    session.peers["i2"] = { ..parent, shape, }
    let warm = compile_geometry(g, None, None, session~).0
    let cold = compile_geometry(
        geometry_record(native(Json(g))),
        None,
        None,
        session=SectionCompiler::new(peers=session.peers),
      ).0
    assert_eq(warm, cold)
    @scene.boundary(warm).validate()
    warm
  }
  let original = build(parent.shape)
  let draft = RepairDraft::new(undef(), "i2")
  draft.peers.push(g)
  for
    shape in [
      housing_shape(0.18, divide=true),
      housing_shape(0.18, divide=true, rotate=2),
      housing_shape(0.18, rotate=1),
      housing_shape(0.18, split=true),
    ] {
    let now = build(shape)
    let current = @scene.boundary(now).properties()
    let before = @scene.boundary(original).properties()
    assert_true((current.volume_mm3 - before.volume_mm3).abs() < 1.0e-7)
    assert_true(current.centroid_mm.sub(before.centroid_mm).length() < 1.0e-7)
    draft.first = None
    draft.downstream("i2", shape)
    assert_true(draft.first is Some(item) && item.recovered)
    assert_true(draft.changed.is_empty())
  }
  let edited = build(housing_shape(0.12, divide=true, rotate=3, lift=0.8))
  let expected = build(housing_shape(0.12, lift=0.8))
  let props = @scene.boundary(edited).properties()
  assert_true(
    (props.volume_mm3 - @scene.boundary(expected).properties().volume_mm3).abs() <
    1.0e-7,
  )
  assert_true(
    props.volume_mm3 > @scene.boundary(original).properties().volume_mm3 + 1,
  )
  let kink = housing_shape(0.18, kink=true)
  assert_true((Some(build(kink)) catch { _ => None }) is None)
  draft.first = None
  assert_true((Some(draft.downstream("i2", kink)) catch { _ => None }) is None)
  assert_true(
    draft.first is Some(item) && !item.recovered && item.key.kind is Edge,
  )
  assert_eq(build(parent.shape), original)
  assert_eq(Json(g).stringify(), saved)
}

///|
test "a live smooth insert follows an added interpolation point and the opposite reinterpolated side" {
  let parent = Peer::{
    shape: housing_shape(0.18, smooth=true),
    pose: identity(),
  }
  let session = SectionCompiler::new(peers=Map([("i2", parent)]))
  let g = geom_fixture([insert_layer(session, "i2")])
  let saved = Json(g)
  fn compute(shape : Json) -> Json raise {
    session.peers["i2"] = { ..parent, shape, }
    let warm = compile_geometry(g, None, None, session~).0
    let cold = compile_geometry(
        geometry_record(native(saved)),
        None,
        None,
        session=SectionCompiler::new(peers=session.peers),
      ).0
    assert_eq(warm, cold)
    @scene.boundary(warm).validate()
    warm
  }
  let original = compute(parent.shape)
  let five = housing_shape(0.18, smooth=true, divide=true)
  let extra = compute(five)
  let moved = compute(housing_shape(0.18, smooth=true, kink=true))
  fn volume(body : Json) -> Double raise {
    @scene.boundary(body).properties().volume_mm3
  }
  assert_true((volume(original) - volume(extra)).abs() > 0.01)
  assert_true((volume(moved) - volume(extra)).abs() > 0.01)
  let draft = RepairDraft::new(undef(), "i2")
  draft.peers.push(g)
  draft.downstream("i2", five)
  assert_true(draft.first is Some(item) && item.recovered)
  assert_true(draft.changed.is_empty())
  let rotated = compute(housing_shape(0.18, smooth=true, kink=true, rotate=1))
  assert_true((volume(moved) - volume(rotated)).abs() < 1.0e-7)
  assert_eq(compute(parent.shape), original)
  assert_eq(Json(g), saved)
}
