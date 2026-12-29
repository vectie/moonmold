///|
test "drawing controls use model faces, revision-local datums and total zone widths" {
  let shape = Form::Cut(Feature("stock", Box(40, 30, 6)), [
    Move(v(10, 10, -1), Feature("bore", Cylinder(4, 4, 8, 32))),
  ])
  let b = boundary_for(shape)
  fn face(p : (@brep.Surface) -> Bool) -> @brep.Reference {
    b.catalog("part").faces[b.faces.search_by(f => p(f.surface)).unwrap()]
  }
  let cylinder = face(f => f is Cylinder(_, _))
  let ends = b.faces
    .mapi((i, f) => (i, f))
    .filter(pair => pair.1.surface is Plane(_, z) && z.z.abs() > 0.99)
  let base = b.catalog("part").faces[ends[0].0]
  let top = b.catalog("part").faces[ends[1].0]
  let side = face(f => f is Plane(_, z) && z.x.abs() > 0.99)
  let stock : Component = {
    id: "mount",
    shape,
    material: "alloy",
    rgb: 1,
    presentation_only: false,
  }
  fn plan(controls : Array[SurfaceControl], part : Component) -> Json {
    {
      "schema": "vectie.moonmold.drawing-plan.v7",
      "number": "MM-FORM",
      "revision": "A",
      "scene": Json(step_scene([part])),
      "section_normal": Json(v(0, 1, 0)),
      "section_fraction": 0.5,
      "section_method": "mesh",
      "visibility": "mesh",
      "details": [],
      "tolerances": [
        {
          "object": "mount",
          "dimension": "X",
          "lower_mm": -0.1,
          "upper_mm": 0.2,
        },
      ],
      "controls": Json(controls),
    }
  }
  let profile : SurfaceControl = {
    object: "mount",
    face: cylinder,
    rule: Profile,
    zone_mm: 0.025,
    datum: None,
  }
  let parallel : SurfaceControl = {
    ..profile,
    rule: Parallelism,
    face: top,
    datum: Some(base),
  }
  let controls = [
    profile,
    { ..profile, rule: Cylindricity, },
    { ..profile, face: base, rule: Flatness, },
    parallel,
    { ..parallel, face: side, rule: Perpendicularity, },
    { ..parallel, face: base, datum: Some(top), },
  ]
  let raw = plan(controls, stock)
  let review = drawing_review(raw)
  assert_eq(review.pages(), 9)
  assert_true(
    review.report
    is Some(
      {
        "schema": "vectie.moonmold.drawings.v6",
        "construction_release": false,
        "parts": [
          {
            "controls": [
              { "ref": "G1", "page": 4, .. },
              _,
              _,
              { "datum_id": "D1", "nominal_angle_deg": 0, .. },
              { "datum_id": "D1", "nominal_angle_deg": 90, .. },
              { "datum_id": "D2", .. },
            ],
            "tolerances": [{ "page": 3, .. }],
            ..
          },
        ],
        ..
      },
    ),
  )
  let restored = drawing_review(@json.parse(raw.stringify()))
  assert_eq(restored.report, review.report)
  for i in 3..<9 {
    assert_true(review.svg(i).unwrap().contains("CONTROLLED FACE"))
    assert_true(review.dxf(i).unwrap().contains("CONTROLLED FACE"))
    assert_eq(restored.svg(i), review.svg(i))
  }
  assert_true(review.pdf().contains("Surface control"))
  assert_true(review.svg(3).unwrap().contains("0.0125 mm"))
  let moved = drawing_review(
    plan(controls, { ..stock, shape: Move(v(4, 0, 10), shape), }),
  )
  assert_eq(moved.pages(), 9)
  for
    (bad, reason) in [
      ({ ..parallel, datum: Some(top), }, "datum"),
      ({ ..parallel, datum: Some(cylinder), }, "datum"),
      ({ ..parallel, face: side, }, "angle"),
      ({ ..profile, rule: Flatness, }, "plane"),
      ({ ..profile, face: top, rule: Cylindricity, }, "cylinder"),
    ] {
    let invalid = drawing_review(plan([bad], stock))
    assert_eq(invalid.control_issues.get(0), Some(reason))
    assert_eq(invalid.pages(), 0)
    assert_true(
      try {
        ignore(invalid.pdf())
        false
      } catch {
        _ => true
      },
    )
  }
  for
    malformed in [
      [profile, profile],
      [{ ..profile, zone_mm: 0, }],
      [{ ..profile, datum: Some(base), }],
      [{ ..parallel, rule: Angularity(90), }],
      [{ ..parallel, datum: None, }],
      [{ ..profile, face: b.catalog("part").edges[0], }],
    ] {
    assert_true(
      try {
        ignore(drawing_review(plan(malformed, stock)))
        false
      } catch {
        _ => true
      },
    )
  }
  let removed = drawing_review(plan(controls, { ..stock, id: "other", }))
  assert_eq(removed.unresolved, ["mount"])
  assert_eq(removed.control_issues.length(), 6)
}

///|
test "a controlled planar spline wall follows a slope only while the specified basic angle holds" {
  fn loft(shift : Double) -> @brep.Body raise {
    fn profile(y : Double, z : Double) -> Array[@nurbs.Curve] raise {
      let corners = [v(0, y, z), v(18, y, z), v(18, y + 8, z), v(0, y + 8, z)]
      corners.mapi((i, p) => sheet_line(p, corners[(i + 1) % 4]))
    }
    boundary_for(
      Feature(
        "ramp",
        Freeform(Through([0, 1], [profile(0, 0), profile(shift, 10)], [])),
      ),
    )
  }
  let original = loft(10)
  let names = original.catalog("part").faces
  let face = names[names.search_by(r => r.owners == [["ramp/wall/0"]]).unwrap()]
  let datum = names[names.search_by(r => r.owners == [["ramp/start"]]).unwrap()]
  let spec : SurfaceControl = {
    object: "part",
    face,
    datum: Some(datum),
    rule: Angularity(45),
    zone_mm: 0.03,
  }
  let issues = Map([])
  let good = resolve_controls([spec], ["part"], [original], issues)
  assert_true(
    issues.is_empty() && (good["part"][0].angle.unwrap() - 45).abs() < 1.0e-10,
  )
  let revised = loft(5)
  ignore(resolve_controls([spec], ["part"], [revised], issues))
  assert_eq(issues.get(0), Some("angle"))
  issues.clear()
  let fixed = { ..spec, rule: Angularity(@math.atan2(10, 5) * 180 / @math.PI), }
  ignore(resolve_controls([fixed], ["part"], [revised], issues))
  assert_true(issues.is_empty())
}
