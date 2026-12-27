///|
test "spatial sweep edits a constrained rational quarter bend and reopens it" {
  let sections = [oval_section(0, 1), oval_section(0, 1)]
  let plan : @sketch.Spatial = {
    points: [
      (1, @solid.v(10, 0, 0)),
      (2, @solid.v(10, 0, 10)),
      (3, @solid.v(0, 0, 10)),
    ],
    free: [(1, X), (2, X), (2, Z), (3, Z)],
    rules: [
      Offset(3, 1, X, 10),
      Offset(1, 3, Z, 10),
      Offset(1, 2, X, 0),
      Offset(3, 2, Z, 0),
    ],
    rail: Rational([1, 2, 3], 2, [0, 0, 0, 1, 1, 1], [1, 0.5.sqrt(), 1]),
  }
  let original = Form::Feature(
    "elbow",
    SpatialSweep(plan, [0, 1], sections, @solid.v(1, 0, 0), 0, 0.001),
  )
  let mut prev = None
  for r in [10.0, 15, 10] {
    let form = original.configured(
      [1, 2].map(i => {
        object: "a",
        feature: "elbow",
        setting: PathConstraint(i, r),
      }),
    )
    guard form is Feature(_, SpatialSweep(p, _, _, _, _, _)) else {
      fail("Missing editable path")
    }
    let path = p.solve()
    for t in [0.1, 0.25, 0.5, 0.75, 0.96] {
      assert_true((path.curve.at(t).point.length() - r).abs() < 1.0e-9)
    }
    let body = check_construction(form)
    let target = @math.PI * @math.PI * r * 0.5
    let vol = body.properties().volume_mm3
    assert_true((vol - target).abs() < 0.01, msg=vol.to_string())
    let g = compiled([form, Box(1, 1, 1)], prev)
    assert_eq(Json(g.exact.boundary(0)), Json(body))
    if prev is Some(_) {
      assert_true(g.exact.reused > 0)
    }
    prev = Some(g)
  }
}
