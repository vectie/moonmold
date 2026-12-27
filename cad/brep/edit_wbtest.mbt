///|
fn pick_named(p : Part, name : String) -> Reference raise {
  let found = p.body().catalog("i1").faces.filter(k => k.owners == [[name]])
  guard found is [key] else {
    fail(
      name + " missing from " + Json(p.body().catalog("i1").faces).stringify(),
    )
  }
  key
}

///|
fn edit_volume(p : Part, n : Double) -> Unit raise {
  let b = p.body()
  b.validate()
  let topo = b.mesh().topology()
  assert_eq(topo.boundary_edges, 0)
  assert_eq(topo.nonmanifold_edges, 0)
  assert_eq(topo.orientation_errors, 0)
  let volume = b.properties().volume_mm3
  guard (volume - n).abs() < 0.00001 else {
    fail(volume.to_string() + " expected " + n.to_string())
  }
}

///|
test "direct plane offset, tilt, replace, draft and slice use actual trims" {
  let base = block("stock", 40, 30, 10)
  let top = pick_named(base, "stock/top")
  let bottom = pick_named(base, "stock/bottom")
  let up = base.edit("g1", top, Offset(5))
  edit_volume(up, 18000)
  edit_volume(up.edit("g2", top, Replace(bottom, 8)), 9600)
  let x = v(1, 0, 0)
  edit_volume(base.edit("tilt", top, Rotate(x, 15)), 12000)
  edit_volume(
    base.edit("draft", top, Draft(x, 15, -15)),
    1200 * (10 + 15 * @math.tan(@math.PI / 12)),
  )
  for (above, h) in [(true, 3.0), (false, 7.0)] {
    edit_volume(base.edit("clip", top, Slice(-3, above)), 1200 * h)
  }
  assert_true(
    try {
      ignore(base.edit("bad", top, Offset(-11)))
      false
    } catch {
      _ => true
    },
  )
  edit_volume(base, 12000)
}

///|
test "direct moving and resizing a bore updates both seams and ellipse trims" {
  let base = block("stock", 40, 30, 10)
  let drill = frustum("bore", 4, 4, 12).transform(
    @solid.translation(v(20, 15, -1)),
  )
  let p = base.combine(drill, Cut)
  let key = pick_named(p, "bore/barrel/0")
  let q = p.edit("slide", key, Move(v(5, 3, 0)))
  edit_volume(q, 12000 - 160 * @math.PI)
  let centre = q.body().datum("i1", key).frame.origin
  assert_eq(centre, v(25, 18, 5))
  let enlarged = q.edit("size", key, Diameter(12))
  edit_volume(enlarged, 12000 - 360 * @math.PI)
  edit_volume(enlarged.edit("offset", key, Offset(2)), 12000 - 160 * @math.PI)
  edit_volume(
    q.edit("rotate", key, Rotate(v(1, 0, 0), 15)),
    12000 - 160 * @math.PI / @math.cos(@math.PI / 12),
  )
  edit_volume(q.edit("heal", key, Heal), 12000)
  edit_volume(
    q.edit("push", pick_named(q, "stock/top"), Offset(3)),
    15600 - 208 * @math.PI,
  )
  for
    op in [Edit::Move(v(15, 0, 0)), Move(v(30, 0, 0)), Diameter(40), Offset(4)] {
    assert_true(
      try {
        ignore(q.edit("bad", key, op))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "direct deleting a boss heals the host and preserves an independent bore" {
  let p = block("stock", 40, 30, 10)
  let pad = block("pad", 8, 6, 5).transform(@solid.translation(v(3, 5, 9)))
  let drill = frustum("bore", 4, 4, 12).transform(
    @solid.translation(v(30, 15, -1)),
  )
  let q = p.combine(pad, Join).combine(drill, Cut)
  let a = pick_named(q, "pad/top")
  let shifted = q.edit("slide", a, Move(v(3, 2, 0)))
  edit_volume(shifted, 12192 - 160 * @math.PI)
  let r = shifted.edit("erase", a, Heal)
  edit_volume(r, 12000 - 160 * @math.PI)
  assert_true(
    shifted
    .body()
    .history(r.body(), "i1")
    .any(t => t.change == Deleted && t.reference == a),
  )
  assert_true(
    try {
      ignore(r.edit("stale", a, Offset(1)))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "direct split and merge retain ancestry and reject a stale parent" {
  let p = block("stock", 40, 30, 10)
  let top = pick_named(p, "stock/top")
  let q = p.edit("g1", top, Divide(v(1, 0, 0), 3))
  edit_volume(q, 12000)
  let a = pick_named(q, "stock/top#g1.0")
  let b = pick_named(q, "stock/top#g1.1")
  assert_true(
    p
    .body()
    .history(q.body(), "i1")
    .any(e => e.reference == top && e.change == Split),
  )
  assert_true(
    try {
      ignore(q.edit("bad", top, Offset(2)))
      false
    } catch {
      _ => true
    },
  )
  let r = q.edit("join", a, Merge(b))
  edit_volume(r, 12000)
  assert_eq(r.body().faces.length(), 6)
}

///|
test "direct pushing a blind floor through the plate opens the exit, split pushes add a seam" {
  let base = block("plate", 40, 30, 10)
  let tool = block("pocket", 8, 6, 8).transform(@solid.translation(v(4, 6, 5)))
  let p = base.combine(tool, Cut)
  let floor = pick_named(p, "pocket/bottom")
  let deeper = p.edit("first", floor, Offset(-3))
  edit_volume(deeper.edit("second", floor, Offset(-3)), 12000 - 48 * 10)
  for (h, depth) in [(-4.5, 9.5), (-5.0, 10.0), (-6.0, 10.0)] {
    let next = p.edit("push", floor, Offset(h))
    edit_volume(next, 12000 - 48 * depth)
    if depth == 10 {
      assert_true(next.body().catalog("i1").faces.all(k => k != floor))
      let back = pick_named(next, "plate/bottom")
      assert_true(
        (next.body().datum("i1", back).area_mm2.unwrap() - 1152).abs() < 1.0e-6,
      )
    }
  }
  let split = base.edit(
    "split",
    pick_named(base, "plate/top"),
    Divide(v(1, 0, 0), 3),
  )
  let left = pick_named(split, "plate/top#split.0")
  edit_volume(split.edit("rise", left, Offset(4)), 12000 + 23 * 30 * 4)
  edit_volume(split.edit("drop", left, Offset(-4)), 12000 - 23 * 30 * 4)
}

///|
test "direct inclined floor must not cut across the back or another opening" {
  let base = block("plate", 40, 30, 10)
  let tool = block("pocket", 8, 12, 12).transform(
    @solid.translation(v(4, 6, 1)),
  )
  let p = base.combine(tool, Cut)
  let floor = pick_named(p, "pocket/bottom")
  edit_volume(p.edit("tilt", floor, Rotate(v(1, 0, 0), 5)), 12000 - 96 * 9)
  assert_true(
    try {
      ignore(p.edit("bad", floor, Rotate(v(1, 0, 0), 25)))
      false
    } catch {
      _ => true
    },
  )
}
