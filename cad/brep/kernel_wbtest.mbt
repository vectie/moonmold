///|
fn close(actual : Double, expected : Double) -> Unit raise {
  assert_true(
    (actual - expected).abs() < expected.abs().max(1) * 1.0e-8,
    msg=actual.to_string() + " expected " + expected.to_string(),
  )
}

///|
test "shared edges, connected shells and boundary moments" {
  let b = block("stock", 2, 4, 6).body()
  assert_eq(
    (b.vertices.length(), b.edges.length(), b.faces.length(), b.shells.length()),
    (8, 12, 6, 1),
  )
  let m = b.properties()
  close(m.volume_mm3, 48)
  close(m.area_mm2, 88)
  close(m.inertia_mm5[0], 208)
  close(m.inertia_mm5[1], 160)
  close(m.inertia_mm5[2], 80)
  assert_true(near(m.centroid_mm, v(1, 2, 3)))
  let f = @solid.translation(v(1, 2, 3)).then(@solid.ry(45))
  let moved = b.transform(f).properties()
  assert_true(near(moved.centroid_mm, f.point(m.centroid_mm)))
  close(moved.volume_mm3, 48)
  let patches = b.patches()
  ignore(patches.pop())
  assert_true(
    try {
      ignore(stitch(patches))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "cone, cylinder, rounded rectangle" {
  let pi = @math.PI
  for (a, b) in [(3.0, 3.0), (3, 6), (6, 3)] {
    let m = frustum("turned", a, b, 8).body().properties()
    close(m.volume_mm3, pi * 8 * (a * a + a * b + b * b) / 3)
    close(
      m.area_mm2,
      pi * (a * a + b * b + (a + b) * (64.0 + (a - b) * (a - b)).sqrt()),
    )
  }
  let m = rounded("plate", 30, 20, 6, 4).body().properties()
  close(m.volume_mm3, (600 - (4 - pi) * 16) * 6)
}

///|
test "analytic cut, buried void, coincident stock and through cut" {
  let base = block("plate", 120, 60, 5)
  let pi = @math.PI
  for (z, h, depth) in [(-1.0, 7.0, 5.0), (2, 6, 3), (1, 3, 3)] {
    let drill = frustum("hole", 3, 3, h).transform(
      @solid.translation(v(60, 30, z)),
    )
    let (keep, plug) = base.split(drill)
    let body = keep.body()
    body.validate()
    assert_eq(body.solids().length(), 1)
    let m = body.properties()
    close(m.volume_mm3, 36000 - 9 * pi * depth)
    close(
      m.area_mm2,
      16200 +
      6 * pi * depth +
      (if depth == 5 { -18 * pi } else if h == 3 { 18 * pi } else { 0 }),
    )
    close(plug.body().properties().volume_mm3, 9 * pi * depth)
    assert_eq(body.shells.length(), if h == 3 { 2 } else { 1 })
  }
  close(
    base.combine(block("twin", 120, 60, 5), Join).body().properties().volume_mm3,
    36000,
  )
}

///|
test "intersecting bores, clipped circular edge and multiple islands" {
  let base = block("plate", 20, 20, 5)
  fn tool(id : String, x : Double) -> Part raise {
    frustum(id, 4, 4, 5).transform(@solid.translation(v(x, 10, 0)))
  }
  let a = tool("a", 8)
  let b = tool("b", 12)
  let lens = 32.0 * @math.PI / 3 - 8.0 * 3.0.sqrt()
  close(a.combine(b, Common).body().properties().volume_mm3, lens * 5)
  close(
    base.combine(a, Cut).combine(b, Cut).body().properties().volume_mm3,
    (400 - 32 * @math.PI + lens) * 5,
  )
  close(
    base.combine(tool("slot", 0), Cut).body().properties().volume_mm3,
    (400 - 8 * @math.PI) * 5,
  )
  assert_eq(base.combine(tool("outside", 30), Join).body().shells.length(), 2)
}

///|
test "both adjacent faces share display samples across a pocket, holes and arc trims" {
  let p = rounded("plate", 80, 60, 6, 5)
  let cut = frustum("hole", 4, 4, 8)
  let plate = p
    .combine(cut.transform(@solid.translation(v(21, 20, -1))), Cut)
    .combine(cut.transform(@solid.translation(v(60, 20, 2))), Cut)
  let b = plate.body()
  let volume = b.properties().volume_mm3
  for n in [12, 32, 96] {
    let mesh = b.mesh(density=n)
    assert_true((mesh.volume() - volume).abs() < volume * 0.004)
  }
}
