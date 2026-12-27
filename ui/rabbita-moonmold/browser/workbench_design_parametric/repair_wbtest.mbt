///|
test "repair a round and a mate together and replace only the lost pick" {
  let part = fixture_part("i1", Box(100, 60, 5))
  let seed = part.shape()
  let a = @scene.boundary(seed)
  let edge = a.catalog("i1").edges
    .search_by(k => {
      k.owners.contains(["~/top"]) && k.owners.contains(["~/front"])
    })
    .unwrap()
  let choice = a.bind("i1", Edge, edge, hint=@solid.v(22, 0, 5))
  let face = a.catalog("i1").faces
    .search_by(k => k.owners == [["~/top"]])
    .unwrap()
  let point = a.bind("i1", Face, face, hint=@solid.v(22, 20, 5))
  let anchor = test_key(a, point)
  let m = mate("i2", {
    ..fixture_link(Coincident),
    parent: "i1",
    source: anchor,
  })
  let slot = {
    ..new_section(1, Remove),
    nodes: rectangle_nodes(0, 0, 8, 64),
    shift: vec(-4, -2, -1),
  }
  let round = direct_layer(2, test_key(a, choice), Fillet(1, []))
  let g = { ..geom_fixture([slot, round]), create: false, next: 3, }
  let session = SectionCompiler::new()
  let draft = RepairDraft::new(undef(), "i1")
  draft.mates.push(m)
  fn regenerate() -> Json raise {
    draft.first = None
    let (shape, _) = compile_geometry(g, Some(seed), part.tree, session~, review=fn(
      s,
      prefix,
    ) raise {
      draft.layer(g, s, _ => prefix)
    })
    draft.downstream("i1", shape)
    shape
  }
  ignore(regenerate())
  assert_true(draft.first is None)
  g.layers[0] = { ..slot, shift: vec(42, -2, -1), }
  let changed = regenerate()
  assert_true(draft.first is Some(report) && report.recovered)
  assert_eq(changed, compile_geometry(g, Some(seed), part.tree).0)
  let b = @scene.boundary(changed)
  assert_true(
    (b.properties().volume_mm3 - (92 * 60 * 5 - 42 * (1 - @math.PI / 4))).abs() <
    1.0e-5,
  )
  let pin = fixture_part("i2", Box(6, 6, 3))
  let placed = resolve_mates([{ ..part, geometry: Some(g), }, pin], [m])
  assert_true(
    (placed[1].pose.compose(placed[1].mount_point("-Z")).origin.x - 21.0).abs() <
    1.0e-7,
  )
  let good = session.values[2].shape
  g.layers[0] = { ..slot, shift: vec(18, -2, -1), }
  assert_true(
    try {
      ignore(regenerate())
      false
    } catch {
      _ => true
    },
  )
  assert_eq(good, session.values[2].shape)
  let lost = draft.first.unwrap()
  let before = @scene.boundary(lost.shape)
  let j = before.catalog("i1").edges
    .search_by(k => k == choice.plain())
    .unwrap()
  (lost.replace)(before.bind("i1", Edge, j))
  assert_true(
    try {
      ignore(regenerate())
      false
    } catch {
      _ => true
    },
  )
  let follow = draft.first.unwrap()
  assert_true(follow.who.contains("i2"))
  let after = @scene.boundary(follow.shape)
  let k = after.catalog("i1").faces.search_by(k => k == point.plain()).unwrap()
  (follow.replace)(after.bind("i1", Face, k))
  let result = regenerate()
  assert_true(draft.first is None)
  assert_true(g.layers[1].form is Direct(Fillet(1, [])))
  let restored = geometry_record(native(Json(g)))
  assert_eq(result, compile_geometry(restored, Some(seed), part.tree).0)
  assert_eq(scalar(draft.actions(g), "length"), 2.0)
  ignore(
    resolve_mates([{ ..part, geometry: Some(restored), }, pin], draft.mates),
  )
}

///|
test "repair workplane and depth link on the same fragment, including a peer drive" {
  let box : Json = ["Box", 40, 30, 10]
  let b = @scene.boundary(box)
  fn plane(name : String, z : Double) -> Support raise {
    let i = b.catalog("i1").faces.search_by(k => k.owners == [[name]]).unwrap()
    { reference: b.bind("i1", Face, i, hint=@solid.v(8, 12, z)), role: Planar, }
  }
  let top = plane("~/top", 10)
  let bottom = plane("~/bottom", 0)
  let links = { ..Links::new(), end: ToFace(bottom, -2), reverse: true, }
  let g = linked_cut(box, links)
  g.layers[0] = { ..g.layers[0], anchor: top.key(), }
  fn slot(x : Double) -> Json {
    [
      "Cut",
      box,
      [["Move", Json(vec(x, -1, -1)), ["Feature", "gap", ["Box", 6, 32, 12]]]],
    ]
  }
  let session = SectionCompiler::new()
  let good = compile_geometry(g, Some(slot(16)), None, session~).0
  assert_volume(good, 34 * 30 * 10 - 8 * 16)
  assert_true((session.supports[1].pose.origin.x - 8).abs() < 1.0e-6)
  let drive : Drive = {
    target: Depth,
    source: bottom,
    measure: Separation(top),
    ratio: 1,
    extra: 2,
  }
  let section = {
    ..new_section(1, New),
    links: Some({ ..Links::new(), drives: [drive], }),
  }
  let peer = { ..geom_fixture([section]), id: "i2", }
  let draft = RepairDraft::new(undef(), "i1")
  draft.peers.push(peer)
  draft.downstream("i1", slot(16))
  assert_true(draft.first is Some(p) && p.recovered)
  let shape = slot(6)
  for _ in 0..<2 {
    draft.first = None
    assert_true(
      try {
        draft.downstream("i1", shape)
        false
      } catch {
        _ => true
      },
    )
    let pick = draft.first.unwrap()
    let stock = @scene.boundary(shape)
    let j = stock.catalog("i1").faces
      .search_by(k => k == pick.key.plain())
      .unwrap()
    (pick.replace)(stock.bind("i1", Face, j))
  }
  let peers : Map[String, Peer] = Map([])
  peers["i1"] = { shape, pose: identity(), }
  let outcome = compile_geometry(
    peer,
    None,
    None,
    session=SectionCompiler::new(peers~),
  )
  assert_volume(outcome.0, 48 * 30 * 12)
  assert_eq(scalar(draft.actions(g), "length"), 2.0)
}
