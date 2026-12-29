///|
test "independent spatial sweep grids use one orientation at common parameters" {
  let path = @nurbs.spline([0, 0.33, 0.66, 1], [
    v(0, 0, 0),
    v(4, 1, 16),
    v(6, 6, 32),
    v(2, 10, 48),
  ])
  let ts = [0.0, 0.4, 1]
  let inner = [0.0, 0.21, 0.4, 0.78, 1]
  let shell = @brep.Construction::Spine(
    ts,
    ts.map(_ => oval_section(0, 3)),
    path,
    v(1, 0, 0),
    36,
    0.01,
  )
  let bore = @brep.Construction::Through(
    inner,
    inner.map(_ => oval_section(0, 1)),
    [],
  )
  let rings = shell.section_rings([bore])
  let common = @brep.Construction::Through(
    ts,
    ts.map(_ => oval_section(0, 1)),
    [],
  )
  let old = Form::Passages(Freeform(shell), [("bore", Freeform(common))])
  let independent = Form::IndependentPassages(Freeform(shell), [
    ("bore", Freeform(common)),
  ])
  let first = compiled([old], None)
  let next = compiled([independent], Some(first))
  assert_true(next.exact.executed > 0)
  assert_eq(Json(next.exact.boundary(0)), Json(boundary_for(independent)))
  assert_true(Json(independent.configured([])) == Json(independent))
  let fewer = @brep.Construction::Through(
    ts,
    ts.map(_ => oval_section(0, 0.7)),
    [],
  )
  assert_true(rings[0] == shell.section_rings([fewer])[0])
  assert_true(rings[0][0].u.breaks() != rings[1][0].u.breaks())
  for t in ts {
    let jet = path.at(t)
    for i in 0..<4 {
      let d = rings[0][i].at(t, 0).point.sub(jet.point)
      let q = rings[1][i].at(t, 0).point.sub(jet.point)
      assert_true(d.sub(q.scale(3)).length() < 1.0e-10)
      assert_true(q.dot(jet.tangent.unit()).abs() < 1.0e-10)
    }
  }
  let source = Form::IndependentPassages(Freeform(shell), [
    ("bore", Freeform(bore)),
  ])
  let body = check_construction(Feature("tube", source))
  assert_eq(body.faces.length(), 10)
  // The outer contour has no driver at this location. The bore does.
  let error = try {
    ignore(boundary_for(Feature("tube", Stations([0.21], source))))
    "accepted duplicate"
  } catch {
    e => e.to_string()
  }
  assert_true(error.contains("Choose a new station"), msg=error)
}

///|
test "a private bore guide can cross a wall in another span with clear end sections" {
  let shell = @brep.Construction::Spine(
    [0, 1],
    [oval_section(0, 3), oval_section(0, 3)],
    sheet_line(v(0, 0, 0), v(0, 0, 24)),
    v(1, 0, 0),
    0,
    0.01,
  )
  let row = closed_polygon([v(-1, -1, 0), v(1, -1, 0), v(1, 1, 0), v(-1, 1, 0)])
  fn shape(offset : Double) -> Form raise {
    let guides = row.map(c => {
      let p = c.at(0).point
      @nurbs.spline([0, 0.69, 1], [p, p.add(v(offset, 0, 0)), p])
    })
    Feature(
      "tube",
      IndependentPassages(Freeform(shell), [
        ("duct", Freeform(Through([0, 1], [row, row], guides))),
      ]),
    )
  }
  let good = boundary_for(shape(0.7))
  assert_true(
    (good.properties().volume_mm3 - 24 * (9 * @math.PI - 4)).abs() < 1.0e-6,
  )
  let error = try {
    ignore(boundary_for(shape(2.4)))
    "accepted a crossing"
  } catch {
    e => e.to_string()
  }
  assert_true(error.contains("Wall clearance unresolved between"), msg=error)
}
