///|
test "repair a divided face and a Boolean split without guessing across a gap" {
  let p = block("stock", 40, 20, 4)
  let a = p.body()
  let key = pick_named(p, "stock/top")
  let id = key.occurrence
  let i = a.locate(id, key)
  assert_false(Json(key).stringify().contains("witness"))
  let left = a.bind(id, Face, i, hint=v(6, 5, 4))
  let right = a.bind(id, Face, i, hint=v(36, 5, 4))
  let centre = a.bind(id, Face, i)
  let edge = { ..edge_named(p, "stock/front", "stock/top"), occurrence: id, }
  let e = a.bind(id, Edge, a.locate(id, edge), hint=v(5, 0, 4))
  let slot = block("slot", 8, 24, 6).transform(
    @solid.translation(v(16, -2, -1)),
  )
  let split = p.combine(slot, Cut)
  let divided = p.edit("divide", key, Divide(v(1, 0, 0), 0))
  for b in [split.body(), divided.body()] {
    assert_true(b.binding(id, left).1)
    assert_true(b.datum(id, left).frame.origin.x < 16)
    assert_true(b.datum(id, right).frame.origin.x > 24)
    assert_true(b.datum(id, e).frame.origin.x < 16)
    for lost in [key, centre] {
      assert_true(
        try {
          ignore(b.locate(id, lost))
          false
        } catch {
          _ => true
        },
      )
    }
    let chosen = b.bind(id, Face, b.locate(id, right))
    let restored : Reference = @json.from_json(Json(chosen))
    assert_eq(b.locate(id, restored), b.locate(id, right))
    assert_true(
      try {
        ignore(b.locate("other", restored))
        false
      } catch {
        _ => true
      },
    )
  }
  let round = split.edit("round", e, Fillet(1, []))
  edit_volume(round, 32 * 20 * 4 - 16 * (1 - @math.PI / 4))
  let again = split
    .combine(
      block("slot2", 3, 24, 6).transform(@solid.translation(v(8, -2, -1))),
      Cut,
    )
    .body()
  assert_true(again.binding(id, left).1)
  assert_true((again.datum(id, left).area_mm2.unwrap() - 160).abs() < EPS)
  let loops = again.project_face(id, left, @solid.identity())
  assert_true(
    loops is [wire] &&
    wire.length() == 4 &&
    wire.all(item => item.0.witness is Some(_)),
  )
  let removed = p
    .combine(
      block("slot", 25, 24, 6).transform(@solid.translation(v(-1, -2, -1))),
      Cut,
    )
    .body()
  let b = split.body()
  let selected = b.bind(id, Face, b.locate(id, left))
  assert_true(
    try {
      ignore(removed.locate(id, selected))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "repair mixed radii independently of order after a support edit" {
  let p = block("base", 24, 15, 8)
  let a = edge_named(p, "base/front", "base/top")
  let b = edge_named(p, "base/right", "base/top")
  let first = p.edit("wide", a, Fillet(3, [])).edit("small", b, Fillet(1, []))
  let second = p.edit("small", b, Fillet(1, [])).edit("wide", a, Fillet(3, []))
  let mut overlap = 0.0
  for i in 0..<100000 {
    let z = (i.to_double() + 0.5) / 100000
    overlap += (3 - (z * (6 - z)).sqrt()) * (1 - (z * (2 - z)).sqrt()) / 100000
  }
  let expected : Double = 24 * 15 * 8 -
    (24 * 9 + 15) * (1 - @math.PI / 4) +
    overlap
  edit_volume(first, expected)
  edit_volume(second, expected)
  let right = pick_named(first, "base/right")
  edit_volume(
    first.edit("move", right, Offset(3)),
    expected + 3 * (15 * 8 - 9 * (1 - @math.PI / 4)),
  )
}

///|
test "repair bore entering round" {
  let p = block("stock", 40, 24, 8)
  let key = edge_named(p, "stock/front", "stock/top")
  let tool = frustum("hole", 2, 2, 12).transform(
    @solid.translation(v(21, 4, -2)),
  )
  let first = p.edit("edge", key, Fillet(3, [])).combine(tool, Cut)
  edit_volume(first, first.body().properties().volume_mm3)
  let bored = p.combine(tool, Cut)
  let repaired = bored.edit("edge", key, Fillet(3, []))
  let expected = first.body().properties().volume_mm3
  edit_volume(repaired, expected)
  let hole = pick_named(repaired, "hole/barrel/0")
  let clear = repaired.edit("move", hole, Move(v(0, 3, 0)))
  edit_volume(clear, 40 * 24 * 8 - 32 * @math.PI - 40 * 9 * (1 - @math.PI / 4))
  edit_volume(clear.edit("back", hole, Move(v(0, -3, 0))), expected)
  let blind = p.combine(tool.transform(@solid.translation(v(0, 0, 5))), Cut)
  assert_true(
    try {
      ignore(blind.edit("edge", key, Fillet(3, [])))
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(repaired.edit("too_far", hole, Move(v(0, -3, 0))))
      false
    } catch {
      _ => true
    },
  )
  edit_volume(repaired, expected)
}

///|
test "repair oriented seams and round walls after an interrupted shaft" {
  let p = frustum("shaft", 6, 6, 20)
  let b = p.body()
  let names = b.catalog("shaft")
  let slot = block("slot", 18, 18, 4).transform(
    @solid.translation(v(-9, -9, 8)),
  )
  let cut = p.combine(slot, Cut).body()
  let mut count = 0
  for i, key in names.edges {
    if key.seams.is_empty() {
      continue
    }
    let a = b.bind("shaft", Edge, i, hint=b.edges[i].curve.at(0.2))
    let h = cut.datum("shaft", a).frame.origin.z
    assert_true((h - 4).abs() < EPS || (h - 16).abs() < EPS)
    assert_true(cut.binding("shaft", a).1)
    let k = cut.catalog("shaft").edges[cut.locate("shaft", a)]
    assert_eq(k.seams[0], key.seams[0])
    let mid = b.bind("shaft", Edge, i)
    assert_true(
      try {
        ignore(cut.locate("shaft", mid))
        false
      } catch {
        _ => true
      },
    )
    count += 1
  }
  assert_eq(count, 2)
  let wall = b.faces.search_by(f => f.surface is Cylinder(_, _)).unwrap()
  let q = b.bind("shaft", Face, wall, hint=v(0, 6, 3))
  assert_true(cut.binding("shaft", q).1)
}

///|
test "repair rejects independent merged authors, changed roles and ambiguous picks" {
  let p = block("stock", 10, 10, 4)
  let b = p.body()
  let key = pick_named(p, "stock/top")
  let bound = b.bind("i1", Face, b.locate("i1", key))
  let other = block("other", 10, 10, 4).transform(
    @solid.translation(v(10, 0, 0)),
  )
  let merged = p.combine(other, Join).body()
  assert_true(
    try {
      ignore(merged.locate("i1", bound))
      false
    } catch {
      _ => true
    },
  )
  let w = bound.witness.unwrap()
  let wrong = { ..bound, witness: Some({ ..w, role: Cylindrical, }), }
  assert_true(
    try {
      ignore(b.locate("i1", wrong))
      false
    } catch {
      _ => true
    },
  )
  let split = p.edit("split", bound, Divide(v(1, 0, 0), 0)).body()
  assert_true(
    try {
      ignore(split.locate("i1", bound))
      false
    } catch {
      _ => true
    },
  )
  let left = b.bind("i1", Face, b.locate("i1", key), hint=v(2, 5, 4))
  let partial = split.bind("i1", Face, split.locate("i1", left))
  assert_true(b.binding("i1", partial).1)
}
