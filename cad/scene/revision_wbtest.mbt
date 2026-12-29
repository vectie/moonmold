///|
test "revisions reuse the exact root but refresh occurrence placement, roles and names" {
  fn build(rows : Array[Component], old : Revision?) -> Revision raise {
    let text = Json(step_scene(rows)).stringify()
    let result = revision(text, old)
    assert_true(result.step == step_text(text))
    result
  }
  let a = link_item("part", guided_block())
  let b = link_item("plate", Feature("base", Box(4, 2, 12)))
  let initial = build([a, b], None)
  guard a.shape is Feature(key, shape) else { fail("Missing loft") }
  let sample = { ..a, shape: Feature(key, Stations([0.21, 0.7], shape)), }
  let next = build([sample, b], Some(initial))
  assert_eq(next.exact.executed, 0)
  assert_true(next.part(0).2 && next.part(1).2 && next.step == initial.step)
  let rename = { ..sample, id: "updated", rgb: 123, }
  let drawing = { ..b, presentation_only: true, }
  let change = build([rename, drawing], Some(next))
  assert_true(change.part(0).2 && change.part(1).2)
  assert_true(
    change.step != next.step && change.step == build([rename], None).step,
  )
  let reorder = build([b, a], Some(change))
  assert_eq(reorder.exact.executed, 0)
  assert_false(reorder.part(0).2 || reorder.part(1).2)
  assert_true((reorder.part(0).1 - 96).abs() < 1.0e-8)
  let moved = build(
    [b, { ..a, shape: Move(v(0, 0, 2), a.shape), }],
    Some(reorder),
  )
  assert_true(moved.part(0).2 && !moved.part(1).2)
  assert_eq(moved.exact.executed, 1)
  let bent = build([b, link_item("part", guided_block(bow=0.3))], Some(moved))
  assert_true(bent.part(0).2 && !bent.part(1).2 && bent.step != reorder.step)
}

///|
test "reference parameters must belong to one construction and stay clear of its inputs" {
  guard guided_block() is Feature(_, loft) else { fail("Expected a loft") }
  for
    invalid in [
      Stations([], loft),
      Stations([0.5], loft),
      Stations([0.4, 0.4], loft),
      Stations([0.7, 0.1], loft),
      Stations([1], loft),
      Stations([-0.1], loft),
      Stations([0.2], Box(1, 2, 3)),
      Stations([0.1], Stations([0.2], loft)),
    ] {
    assert_true(
      try {
        ignore(boundary_for(invalid))
        false
      } catch {
        _ => true
      },
    )
  }
  let plate = link_item("plate", Feature("base", Box(4, 2, 12)))
  let linked = link_item("part", Feature("loft", Stations([0.2], loft)))
  let scene = linked_block([plate, linked], block_links())
  assert_true(scene.objects[1].shape is Feature(_, Stations([0.2], _)))
  let body = scene.compile(None).exact.boundary(1)
  assert_true(body.vertices.any(p => p.sub(v(4, 2, 12)).length() < 1.0e-7))
}
