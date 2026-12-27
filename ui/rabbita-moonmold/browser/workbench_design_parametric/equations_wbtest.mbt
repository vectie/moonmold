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

///|
test "analytic rows match independent chord perturbations" {
  let pts = [vec(0, 0, 0), vec(8, 1, 0), vec(4, 5, 0), vec(-2, 9, 0)]
  let d = [vec(0, 1, 0), vec(1, 1, 0), vec(1, 0, 0), vec(0, 0, 0)]
  let ids : Map[Int32, Int32] = { 1: 0, 2: 1, 3: 2, 4: 3 }
  let rules : Array[Equation] = [
    Spacing(1, 2, 9),
    Equal(1, 2, 3, 4),
    Horizontal(1, 2),
    Vertical(2, 3),
    NormalChords(1, 2, 2, 3),
    ParallelChords(2, 3, 3, 4),
  ]
  for rule in rules {
    let rows = []
    ignore(rule.residual(ids, pts, [d], Some(rows)))
    fn probe(step : Double) -> Double raise {
      rule.residual(ids, pts.mapi((i, p) => p.plus(d[i].times(step))), [], None)
    }
    let step = 0.00001
    let expected = (probe(step) - probe(-step)) / (2 * step)
    assert_true((expected - rows[0][0]).abs() < 1.0e-8)
  }
}

///|
test "in-place equation edits invalidate solved geometry and failed solves preserve the last snapshot" {
  let sys : System = { free: [U(2)], rules: [Spacing(1, 2, 48)], }
  let section = { ..new_section(1, New), system: Some(sys), }
  let g = geom_fixture([section])
  let session = SectionCompiler::new()
  let (original, _) = compile_geometry(g, None, None, session~)
  sys.rules[0] = Spacing(1, 2, 60)
  let (edited, _) = compile_geometry(g, None, None, session~)
  assert_true(original != edited)
  assert_eq(edited, compile_geometry(g, None, None).0)
  sys.rules.push(Spacing(1, 2, 70))
  assert_true(
    try {
      ignore(compile_geometry(g, None, None, session~))
      false
    } catch {
      _ => true
    },
  )
  ignore(sys.rules.pop())
  assert_eq(edited, compile_geometry(g, None, None, session~).0)
  assert_eq(session.sampled, 0)
}
