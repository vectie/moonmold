///|
test "Drafted concave extrusion has expected volume and closed triangulation" {
  let ring = [
    @solid.v(0, 0, 0),
    @solid.v(4, 0, 0),
    @solid.v(4, 2, 0),
    @solid.v(2, 2, 0),
    @solid.v(2, 4, 0),
    @solid.v(0, 4, 0),
  ]
  let body = @solid.loft(ring, ring.map(p => @solid.v(p.x / 2, p.y / 2, 3)))
  let mesh = body.compact_mesh()
  assert_true((body.volume() - 21).abs() < 1.0e-8)
  assert_true((mesh.volume() - 21).abs() < 1.0e-8)
  assert_eq(mesh.topology().boundary_edges, 0)
  assert_eq(mesh.topology().nonmanifold_edges, 0)
  assert_eq(mesh.topology().orientation_errors, 0)
  let bytes = mesh.stl()
  assert_eq(bytes.length(), 84 + 50 * mesh.triangles.length())
  assert_eq(bytes[80].to_int(), mesh.triangles.length())
}

///|
test "Lofts reject mismatched and self-crossing profiles" {
  let ring = [
    @solid.v(0, 0, 0),
    @solid.v(4, 0, 0),
    @solid.v(4, 2, 0),
    @solid.v(0, 2, 0),
  ]
  let top = ring.map(p => @solid.v(p.x, p.y, 3))
  let invalid = [
    top.rev(),
    [top[0], top[3], top[2]],
    [top[0], top[2], top[1], top[3]],
    [top[0], top[1], top[2], @solid.v(-1, 2, 3)],
  ]
  for other in invalid {
    let result = Some(@solid.loft(ring, other)) catch { _ => None }
    assert_true(result is None)
  }
}

///|
test "Compact triangles retain a watertight tessellation across cuts" {
  let body = @solid.box(100, 40, 6).subtract(
    @solid.cylinder(15, 10, segments=40).transform(
      @solid.translation(@solid.v(20, 20, -1)),
    ),
  )
  let mesh = body.compact_mesh()
  assert_true(mesh.triangles.length() < body.mesh().triangles.length())
  assert_true((mesh.volume() - body.volume()).abs() < 1.0e-6)
  assert_true(mesh.defects().is_empty())
}
