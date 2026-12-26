///|
fn check_section(s : @solid.Solid, volume : Double) -> Unit raise {
  let m = s.compact_mesh()
  assert_true((s.volume() - volume).abs() < 1.0e-6, msg=s.volume().to_string())
  assert_true((m.volume() - volume).abs() < 1.0e-6)
  let t = m.topology()
  assert_eq(t.boundary_edges + t.orientation_errors + t.nonmanifold_edges, 0)
}

///|
test "full and open revolutions seal the axis and hollow seam" {
  let a = [
    @solid.v(0, 0, 0),
    @solid.v(2, 0, 0),
    @solid.v(2, 4, 0),
    @solid.v(0, 4, 0),
  ]
  check_section(@solid.revolve(a, 360, 4), 32)
  check_section(@solid.revolve(a, 180, 2), 16)
  check_section(
    @solid.revolve(a.map(p => p.add(@solid.v(1, 0, 0))), 360, 4),
    64,
  )
}

///|
test "mitered bent rail and loft caps preserve volume" {
  let p = [
    @solid.v(-1, -1, 0),
    @solid.v(1, -1, 0),
    @solid.v(1, 1, 0),
    @solid.v(-1, 1, 0),
  ]
  let rail = [
    @solid.v(0, 0, 0),
    @solid.v(0, 0, 8),
    @solid.v(10, 0, 8),
    @solid.v(10, 6, 8),
  ]
  check_section(@solid.sweep(p, rail), 96)
  check_section(@solid.blend(p, p.map(v => @solid.v(v.x * 2, v.y * 2, 3))), 28)
  let top = [
    @solid.v(-1, -1, 6),
    @solid.v(1, -1, 6),
    @solid.v(1, 1, 6),
    @solid.v(-2, 1, 6),
  ]
  let mesh = @solid.blend(p, top).compact_mesh()
  assert_eq(mesh.topology().boundary_edges, 0)
  assert_true(mesh.volume() > 24)
  for
    bad in [
      [rail[0], rail[0]],
      [rail[0], rail[1], rail[0]],
      [rail[0], @solid.v(0, 0, 0.5), @solid.v(2, 0, 0.5)],
    ] {
    let rejected = try {
      ignore(@solid.sweep(p, bad))
      false
    } catch {
      _ => true
    }
    assert_true(rejected)
  }
  assert_true(
    try {
      ignore(@solid.revolve(p, 360, 32))
      false
    } catch {
      _ => true
    },
  )
}
