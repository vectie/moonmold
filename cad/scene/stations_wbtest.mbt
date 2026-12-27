///|
test "exact station edits retain producers and agree with cold and STEP" {
  let profile = [
    @solid.v(0, 0, 0),
    @solid.v(4, 0, 0),
    @solid.v(4, 1, 0),
    @solid.v(1, 1, 0),
    @solid.v(1, 3, 0),
    @solid.v(0, 3, 0),
  ]
  let rail = [@solid.v(0, 0, 0), @solid.v(0, 0, 10), @solid.v(0, 12, 18)]
  let sweep = @solid.sweep(profile, rail)
  let mut previous = None
  for k in 1..<=8 {
    let h = k.to_double()
    let top = profile.map(p => @solid.v(p.x * 2, p.y * 2, h))
    let twist = top.copy()
    twist[2] = @solid.v(7, 2, h)
    let forms : Array[Form] = [
      Feature("draft", Loft(profile, top)),
      Feature("path", Sweep(profile, rail)),
      Feature("blend", Blend(profile, twist)),
      Feature("turn", Revolve(profile, 180, k + 2)),
    ]
    let warm = compiled(forms, previous)
    let cold = compiled(forms, None)
    if k > 1 {
      assert_true(warm.exact.reused >= 4)
    }
    let expected : Array[Double] = [
      14 * h,
      sweep.volume(),
      @solid.blend(profile, twist).volume(),
      9 * @math.PI,
    ]
    let file = exported(forms)
    assert_true(file.contains("polygon sections"))
    let imported = decode_scene(import_step(file).stringify())
    for i, part in imported.objects {
      let a = warm.exact.boundary(i)
      let b = cold.exact.boundary(i)
      let c = boundary_for(part.shape)
      assert_eq(Json(a), Json(b))
      a.validate()
      c.validate()
      assert_true(a.edges.all(e => e.faces.length() == 2))
      assert_true(a.faces.all(f => f.sources.all(s => !s.has_prefix("~/"))))
      let metrics = a.properties()
      assert_true((metrics.volume_mm3 - expected[i]).abs() < 1.0e-7)
      assert_true(
        (metrics.volume_mm3 - c.properties().volume_mm3).abs() < 1.0e-7,
      )
      assert_true((metrics.area_mm2 - c.properties().area_mm2).abs() < 1.0e-7)
      let view = warm.surface(i, part.id)
      assert_true(
        view.engineering is Ok(_) && view.topology.boundary_edges == 0,
      )
    }
    assert_eq(warm.retained, 0)
    previous = Some(warm)
  }
}

///|
test "exact compiler checks invalid stations and density before cache lookup" {
  let p = [@solid.v(0, 0, 0), @solid.v(2, 0, 0), @solid.v(0, 2, 0)]
  let valid = compiled([Revolve(p, 360, 16)], None)
  for
    bad in [
      Form::Revolve(p, 360, 1),
      Revolve(p, 270, 0),
      Sweep(p, [p[0], p[1], p[0]]),
      Loft(p, p),
    ] {
    assert_true(
      try {
        ignore(compiled([bad], Some(valid)).exact.boundary(0))
        false
      } catch {
        _ => true
      },
    )
  }
  valid.exact.boundary(0).validate()
}
