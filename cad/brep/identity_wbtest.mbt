///|
test "stable local face, edge and vertex names survive resizing and cold replay" {
  let a = block("stock", 40, 20, 4).body()
  let b = block("stock", 50, 20, 4).body()
  let catalog = a.catalog("part")
  let next = b.catalog("part")
  for kind in [Face, Edge, Vertex] {
    for i, key in catalog.entries(kind) {
      assert_eq(next.resolve(key), i)
      assert_true(
        try {
          ignore(b.catalog("other").resolve(key))
          false
        } catch {
          _ => true
        },
      )
    }
  }
  assert_true(a.history(b, "part").any(e => e.change == Modified))
  assert_true(a.history(a, "part").all(e => e.change == Preserved))
}

///|
test "a split support has no arbitrary first match" {
  let a = block("stock", 40, 20, 4)
  let slot = block("slot", 8, 24, 6).transform(
    @solid.translation(v(16, -2, -1)),
  )
  let b = a.combine(slot, Cut).body()
  let top = a.body().catalog("part").faces.filter(f => {
      f.owners == [["stock/top"]]
    })[0]
  let key : Reference = @json.from_json(Json(top))
  let c = b.catalog("part")
  assert_eq(c.matches(key).length(), 2)
  assert_true(
    try {
      ignore(c.resolve(key))
      false
    } catch {
      _ => true
    },
  )
  let events = a.body().history(b, "part")
  assert_true(
    events.any(e => {
      e.reference == key && e.change == Split && e.after.length() == 2
    }),
  )
  assert_true(events.any(e => e.change == Generated))
  assert_true(b.history(a.body(), "part").any(e => e.change == Merged))
  assert_true(b.history(a.body(), "part").any(e => e.change == Deleted))
}

///|
test "distinct disconnected caps never borrow an unrelated producer" {
  let a = block("stock", 10, 10, 4)
  let b = block("pair", 10, 10, 4).transform(@solid.translation(v(22, 0, 0)))
  let key = a.body().catalog("part").faces.filter(f => {
      f.owners == [["stock/top"]]
    })[0]
  let c = b.combine(a, Join).body()
  let i = c.catalog("part").resolve(key)
  assert_eq(c.faces[i].sources, ["stock/top"])
  let adjacent = block("pair", 10, 10, 4).transform(
    @solid.translation(v(10, 0, 0)),
  )
  let merged = a.combine(adjacent, Join).body()
  assert_true(
    try {
      ignore(merged.catalog("part").resolve(key))
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    c
    .history(merged, "part")
    .any(e => e.change == Merged && e.before.length() == 2),
  )
}

///|
test "a blind pocket preserves the entire exterior and both cylinder seams have a name" {
  let block = block("base", 40, 30, 8)
  let bore = frustum("drill", 3, 3, 10).transform(
    @solid.translation(v(10, 10, 4)),
  )
  let stock = block.body()
  let result = block.combine(bore, Cut).body()
  result.validate()
  assert_eq(result.faces.length(), 9)
  let old = stock.catalog("case")
  let now = result.catalog("case")
  for kind in [Face, Edge, Vertex] {
    for key in old.entries(kind) {
      ignore(now.resolve(key))
    }
    for key in now.entries(kind) {
      ignore(now.resolve(key))
    }
  }
  let f = @solid.translation(v(5, 6, 7)).then(@solid.ry(137))
  let turned = result.transform(f).catalog("case")
  let wider = frustum("drill", 4, 4, 10).transform(
    @solid.translation(v(10, 10, 3)),
  )
  let next = block.combine(wider, Cut).body().catalog("case")
  for kind in [Edge, Vertex] {
    let keys = now.entries(kind)
    for i, key in keys {
      assert_eq(turned.resolve(key), i)
      ignore(next.resolve(key))
    }
  }
  assert_eq(now.edges.filter(k => !k.seams.is_empty()).length(), 2)
  assert_true(result.history(result, "case").all(e => e.change == Preserved))
}
