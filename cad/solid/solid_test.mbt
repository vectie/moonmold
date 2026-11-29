///|
test "Boolean volumes include coplanar, disjoint, nested and empty solids" {
  let a = @solid.box(10, 10, 10)
  let b = a.transform(@solid.translation(@solid.v(5, 0, 0)))
  assert_true((a.volume() - 1000).abs() < 0.000001)
  assert_true((a.union(b).volume() - 1500).abs() < 0.000001)
  assert_true((a.subtract(b).volume() - 500).abs() < 0.000001)
  assert_true((a.intersect(b).volume() - 500).abs() < 0.000001)
  assert_true(a.subtract(a).volume().abs() < 0.000001)
  assert_true((a.union(a).volume() - 1000).abs() < 0.000001)
  let inner = @solid.box(2, 2, 2).transform(
    @solid.translation(@solid.v(2, 2, 2)),
  )
  assert_true((a.subtract(inner).volume() - 992).abs() < 0.000001)
  assert_true((a.subtract(@solid.empty()).volume() - 1000).abs() < 0.000001)
  let touch = a.transform(@solid.translation(@solid.v(10, 0, 0)))
  assert_true((a.union(touch).volume() - 2000).abs() < 0.000001)
  assert_true(a.intersect(touch).volume().abs() < 0.000001)
  let far = a.transform(@solid.translation(@solid.v(30, 0, 0)))
  assert_true((a.union(far).volume() - 2000).abs() < 0.000001)
  assert_true(a.intersect(far).volume().abs() < 0.000001)
}

///|
test "Rigid transforms and reflection preserve volume and orientation" {
  let a = @solid.box(3, 4, 5)
  let f = @solid.translation(@solid.v(1000, 320, 1280))
    .then(@solid.rx(67))
    .then(@solid.ry(23))
  let p = @solid.v(11, 22, 33)
  assert_true(f.inverse().point(f.point(p)).sub(p).length() < 0.0000001)
  assert_true((a.transform(f).volume() - 60).abs() < 0.000001)
  assert_true((a.transform(@solid.mirror_y()).volume() - 60).abs() < 0.000001)
}

///|
test "Polygon cylinders, tapered bores, hulls and capsules" {
  let c = @solid.cylinder(20, 10, segments=80)
  // Inscribed regular 80-gon area times height.
  assert_true((c.volume() - 3138.363829113798).abs() < 0.000001)
  assert_true(
    (@solid.frustum(20, 10, 9, segments=80).volume() - c.volume() * 0.525).abs() <
    0.000001,
  )
  let h = @solid.convex_hull_prism(
    [
      @solid.v(0, 0, 0),
      @solid.v(10, 0, 0),
      @solid.v(10, 10, 0),
      @solid.v(0, 10, 0),
      @solid.v(2, 2, 0),
    ],
    2,
  )
  assert_true((h.volume() - 200).abs() < 0.000001)
  let cap = @solid.capsule(
    @solid.v(0, 0, 0),
    @solid.v(10, 0, 0),
    20,
    10,
    segments=80,
  )
  assert_true((cap.volume() - c.volume() - 2000).abs() < 0.000001)
}

///|
test "Many-solid boundary clipping handles coplanar overlap and simplification" {
  let a = @solid.box(10, 10, 10)
  let b = a.transform(@solid.translation(@solid.v(5, 0, 0)))
  let c = a.transform(@solid.translation(@solid.v(0, 5, 0)))
  let merged = @solid.union_all([a, b, c]).simplify()
  assert_true((merged.volume() - 2000).abs() < 0.000001)
  let topology = merged.mesh().topology()
  assert_eq(topology.boundary_edges, 0)
  assert_eq(topology.nonmanifold_edges, 0)
  assert_eq(topology.orientation_errors, 0)
  let bored = a
    .subtract(
      @solid.cylinder(4, 12, segments=80).transform(
        @solid.translation(@solid.v(5, 5, -1)),
      ),
    )
    .simplify()
  let topology = bored.mesh().topology()
  assert_eq(topology.boundary_edges, 0)
  assert_eq(topology.nonmanifold_edges, 0)
}

///|
test "Numerical sealing repairs microscopic loops and preserves real openings" {
  let full = @solid.box(0.0001, 0.0001, 0.0001).mesh()
  let open = { ..full, triangles: full.triangles[1:].to_owned(), }
  assert_true(open.topology().boundary_edges > 0)
  let (repaired, count, span) = open.seal_numerical_gaps()
  assert_eq(count, 1)
  assert_true(span <= 0.001)
  assert_eq(repaired.topology().boundary_edges, 0)
  let full = @solid.box(10, 10, 10).mesh()
  let open = { ..full, triangles: full.triangles[1:].to_owned(), }
  let (repaired, count, _) = open.seal_numerical_gaps()
  assert_eq(count, 0)
  assert_true(repaired.topology().boundary_edges > 0)
}
