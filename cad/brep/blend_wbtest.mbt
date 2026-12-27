///|
fn edge_named(p : Part, a : String, b : String) -> Reference raise {
  let all = p.body().catalog("instance").edges
  guard all.filter(k => k.owners.contains([a]) && k.owners.contains([b]))
    is [edge] else {
    fail("Missing edge " + a + " / " + b)
  }
  edge
}

///|
test "edge treatments rebuild from names and resize with the part" {
  let p = block("box", 24, 15, 8)
  let k = edge_named(p, "box/front", "box/right")
  for w in [24.0, 32.0] {
    let stock = block("box", w, 15, 8)
    edit_volume(stock.edit("cut", k, Chamfer(2, [])), w * 15 * 8 - 16)
    edit_volume(
      stock.edit("round", k, Fillet(2, [])),
      w * 15 * 8 - (4 - @math.PI) * 8,
    )
  }
}

///|
test "edge chains meet at mitres and spherical corners" {
  let p = block("box", 24, 15, 8)
  let k = edge_named(p, "box/front", "box/right")
  let j = edge_named(p, "box/top", "box/right")
  let i = edge_named(p, "box/front", "box/top")
  for
    more in [
      [j],
      [j, i],
      p.body().catalog("instance").edges.filter(e => e != k),
    ] {
    for op in [Edit::Chamfer(2, more), Fillet(2, more)] {
      let q = p.edit("finish", k, op)
      let volume = q.body().properties().volume_mm3
      assert_true(volume > 0 && volume < 24 * 15 * 8)
      edit_volume(q, volume)
      if more.length() == 11 && op is Fillet(_, _) {
        let core = 20 * 11 * 4
        let side = 4 * (20 * 11 + 20 * 4 + 11 * 4)
        let expected = (core + side).to_double() +
          4 * @math.PI * (20 + 11 + 4) +
          32 * @math.PI / 3
        edit_volume(q, expected)
      }
    }
  }
}

///|
test "edge round rims include complete seams on shafts and holes" {
  let shaft = frustum("shaft", 8, 8, 10)
  let edge = edge_named(shaft, "shaft/top", "shaft/barrel/0")
  let opposite = edge_named(shaft, "shaft/top", "shaft/barrel/1")
  let cut = shaft.edit("finish", edge, Chamfer(1, []))
  edit_volume(cut, @math.PI * (640 - 8 + 1.0 / 3))
  let rounded = shaft.edit("finish", edge, Fillet(1, []))
  let removed = 2.0 * @math.PI * (7 * (1 - @math.PI / 4) + 0.5 - 1.0 / 3)
  edit_volume(rounded, 640 * @math.PI - removed)
  edit_volume(
    shaft.edit("finish", opposite, Fillet(1, [])),
    640 * @math.PI - removed,
  )
  let plate = block("stock", 30, 30, 6).combine(
    shaft.transform(@solid.translation(v(15, 15, -2))),
    Cut,
  )
  let hole = edge_named(plate, "stock/top", "shaft/barrel/0")
  edit_volume(
    plate.edit("finish", hole, Chamfer(1, [])),
    5400 - @math.PI * (384 + 8 + 1.0 / 3),
  )
  edit_volume(
    plate.edit("finish", hole, Fillet(1, [])),
    5400 -
    384 * @math.PI -
    2 * @math.PI * (9 * (1 - @math.PI / 4) - 0.5 + 1.0 / 3),
  )
}

///|
test "edge blends recover after direct edits to supporting faces and new corner neighbours" {
  let p = block("base", 24, 15, 8)
  let k = edge_named(p, "base/front", "base/right")
  let j = edge_named(p, "base/top", "base/right")
  let i = edge_named(p, "base/front", "base/top")
  let all = p
    .edit("a", k, Fillet(2, []))
    .edit("b", j, Fillet(2, []))
    .edit("c", i, Fillet(2, []))
  let right = pick_named(all, "base/right")
  let wide = all.edit("wide", right, Offset(6))
  let expected = block("base", 30, 15, 8).edit("three", k, Fillet(2, [j, i]))
  edit_volume(wide, expected.body().properties().volume_mm3)
  for name in ["a/edge/0", "b/edge/0", "c/edge/0"] {
    ignore(pick_named(wide, name))
  }
  assert_true(
    try {
      ignore(all.edit("bad", right, Offset(-23)))
      false
    } catch {
      _ => true
    },
  )
  let drum = frustum("stock", 5, 5, 10)
  let rim = edge_named(drum, "stock/top", "stock/barrel/0")
  let rolled = drum.edit("deburr", rim, Fillet(1, []))
  let larger = rolled.edit(
    "size",
    pick_named(rolled, "stock/barrel/0"),
    Diameter(14),
  )
  edit_volume(
    larger,
    frustum("stock", 7, 7, 10)
    .edit("deburr", rim, Fillet(1, []))
    .body()
    .properties().volume_mm3,
  )
}

///|
test "edge fillets add material at a reentrant corner and follow tilted end caps" {
  let base = block("box", 20, 15, 8)
  let tool = block("notch", 12, 8, 12).transform(
    @solid.translation(v(10, 10, -2)),
  )
  let cut = base.combine(tool, Cut)
  let edge = edge_named(cut, "notch/left", "notch/front")
  edit_volume(cut.edit("root", edge, Fillet(2, [])), 2000 + (4 - @math.PI) * 8)
  edit_volume(cut.edit("flat", edge, Chamfer(2, [])), 2016)
  let top = pick_named(base, "box/top")
  let tilt = base.edit("angle", top, Rotate(v(1, 0, 0), 10))
  let k = edge_named(tilt, "box/front", "box/right")
  let treated = tilt.edit("finish", k, Fillet(1, []))
  let result = treated.body()
  result.validate()
  assert_eq(result.mesh().topology().boundary_edges, 0)
  assert_true(result.properties().volume_mm3 < 2400)
}
