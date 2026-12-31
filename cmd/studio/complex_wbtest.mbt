///|
test "independent OCCT baselines check translated instances and a periodic torus" {
  for
    (file, reference) in [
      ("occt-periodic-pair", "occt-pair"),
      ("occt-double", "occt-torus"),
    ] {
    let model = open_design("fixtures/kernel/" + file + ".step", 800, 600).design
    let r : Benchmark = @json.from_json(
      read_record("fixtures/studio/" + reference + ".reference.json"),
    )
    let (ok, result) = r.verify(model)
    if !ok {
      fail(result.stringify())
    }
    let bodies = r.bodies.copy()
    bodies[0] = {
      ..bodies[0],
      centroid_mm: bodies[0].centroid_mm.add(v(0, 0, 1)),
    }
    assert_false(Benchmark::{ ..r, bodies, }.verify(model).0)
  }
}

///|
test "pick the exterior loop of a drilled face, resize holes and replay the blend" {
  let d = rails_at(24)
  let top = d.reference(support(d, 0, "bar/top"))
  for round in [false, true] {
    let op = RevisionEdit::Model("rail", Perimeter(top, 1, round))
    let a = d.revise([op])
    assert_true(a.parts[0].volume < d.parts[0].volume)
    let b = a.revise([Set("Diameter", 10)])
    let loss = a.parts[0].volume - b.parts[0].volume
    assert_true((loss - 4 * 6 * 9 * @math.PI).abs() < 1.0e-5)
    assert_eq(b.source, rebuild(@json.from_json(Json(b.timeline)), None).source)
    assert_true(
      try {
        ignore(d.revise([Model("rail", Perimeter(top, 30, round))]))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "drill the floor of a thin shell, then change wall thickness and measure material" {
  let d = paired().design
  let top = d.reference(support(d, 0, "plate/top"))
  let bottom = d.reference(support(d, 0, "plate/bottom"))
  let a = d.revise([Model("base", Direct(top, Hollow(2, None)))])
  let key = a.timeline.steps[0].id
  let b = a.revise([
    Connect([{ name: "Wall", unit: Millimetres, source: Fixed(2), }], [
      { name: "Wall", target: FeatureField("base", key, "Hollow", 0), },
    ]),
  ])
  let cut = RevisionEdit::Model(
    "base",
    Direct(
      bottom,
      Drill({ u: 0, v: 0, diameter: 4, depth: None, entry: Plain, }),
    ),
  )
  let drilled = b.revise([cut])
  for thickness in [1.5, 2.0, 3.0] {
    let resized = b.revise([Set("Wall", thickness)])
    let after = drilled.revise([Set("Wall", thickness)])
    let loss = resized.parts[0].volume - after.parts[0].volume
    assert_true((loss - 4 * @math.PI * thickness).abs() < 1.0e-6)
  }
}
