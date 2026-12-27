///|
test "simultaneous equal sides and diagonal propagate to dependent offsets" {
  let sys : System = {
    free: [U(2), V(3)],
    rules: [Equal(1, 2, 2, 3), Spacing(1, 3, 50), Horizontal(1, 2)],
  }
  let s = { ..new_section(1, New), system: Some(sys), }
  let a = s.solve_profile()
  assert_eq(a.freedom, 0)
  assert_eq(a.redundant, [3])
  assert_true((a.points[1].x - 1250.0.sqrt()).abs() < 1.0e-8)
  assert_true((a.points[3].y - a.points[1].x).abs() < 1.0e-8)
  let g = geometry_record(native(Json(geom_fixture([s]))))
  assert_true(g.layers[0].system == s.system)
  sys.rules.push(Spacing(1, 3, 40))
  assert_true(
    try {
      ignore(s.solve_profile())
      false
    } catch {
      _ => true
    },
  )
  assert_eq(s.nodes[1].u, 48.0)
  assert_eq(g.layers[0].solve_profile().freedom, 0)
}

///|
test "rank, chord directions, and unknown points" {
  let sys : System = {
    free: [V(2), U(2)],
    rules: [
      NormalChords(1, 2, 2, 3),
      ParallelChords(1, 2, 3, 4),
      Vertical(2, 3),
    ],
  }
  let s = { ..new_section(1, New), system: Some(sys), }
  s.nodes[1] = { ..s.nodes[1], v: 6, }
  let a = s.solve_profile()
  assert_eq(a.freedom, 1)
  assert_eq(a.redundant, [2, 3])
  assert_true(a.points[1].y.abs() < 1.0e-8)
  sys.free.push(U(99))
  assert_true(
    try {
      ignore(s.solve_profile())
      false
    } catch {
      _ => true
    },
  )
}
