///|
test "product tree keeps local rotations and edits a single shared definition" {
  let o = @solid.identity()
  let turn : @solid.Frame = {
    ..o,
    x: o.y,
    y: o.x.scale(-1),
    origin: @solid.v(20, 0, 0),
  }
  let pin : Product = {
    id: "pin",
    parts: [
      {
        id: "body",
        material: "steel",
        rgb: 12,
        shape: Box(4, 2, 6),
        presentation_only: false,
      },
    ],
    slots: [],
  }
  let pair : Product = {
    id: "pair",
    parts: [],
    slots: [
      { id: "a", child: "pin", pose: o, },
      { id: "b", child: "pin", pose: @solid.translation(@solid.v(10, 0, 0)), },
    ],
  }
  let root : Product = {
    id: "assembly",
    parts: [],
    slots: [
      { id: "left", child: "pair", pose: o, },
      { id: "right", child: "pair", pose: turn, },
    ],
  }
  let tree : ProductTree = {
    schema: "vectie.moonmold.product-tree.v1",
    units: "mm",
    root: "assembly",
    definitions: [root, pair, pin],
  }
  let scene = tree.expand()
  let text = encode_step(scene.objects, [], tree~)
  let graph = StepGraph::new()
  let parts = read_exchange(text).components(graph~)
  assert_eq(parts.length(), 4)
  let restored = graph.tree()
  assert_eq(restored.definitions.length(), 3)
  assert_eq(restored.root, tree.root)
  let after = restored.expand()
  assert_eq(scene.objects.map(o => o.id), after.objects.map(o => o.id))
  let (_, stock) = exchange_geometry(after)
  for i, b in stock {
    let c = b.properties().volume_mm3
    assert_true((c - 48).abs() < 1.0e-7)
    let bounds = b.bounds()
    let original = boundary_for(scene.objects[i].shape).bounds()
    assert_true(bounds.0.sub(original.0).length() < 1.0e-7)
    assert_true(bounds.1.sub(original.1).length() < 1.0e-7)
  }
  assert_true(
    (stock[3].bounds().0.y - stock[2].bounds().0.y - 10).abs() < 1.0e-7,
  )
  for p in restored.definitions {
    if p.id == "pin" {
      p.parts[0] = { ..p.parts[0], shape: Box(4, 2, 8), }
    }
  }
  let (_, changed) = exchange_geometry(restored.expand())
  for b in changed {
    assert_true((b.properties().volume_mm3 - 64).abs() < 1.0e-7)
  }
  let bad = { ..tree, root: "pair", }
  assert_true(
    try {
      ignore(bad.expand())
      false
    } catch {
      _ => true
    },
  )
  pair.slots[0] = { ..pair.slots[0], child: "assembly", }
  assert_true(
    try {
      ignore(tree.expand())
      false
    } catch {
      _ => true
    },
  )
}
