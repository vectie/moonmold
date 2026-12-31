///|
fn stacked_rails(x : Double) -> Design raise {
  let s = open_design("fixtures/studio/mounting-rails.mold.json", 800, 600)
  ignore(s.propose(read_record("fixtures/studio/rails.margin.json"), true))
  rebuild(
    s.design.timeline.layout_edit(Shift("module-2.rear", v(x, -40, 18))),
    None,
  )
}

///|
fn rail_pin() -> Passage {
  {
    holes: [("rail", "bore"), ("module-2.rear", "bore")],
    diameter: 7.6,
    radial: 0.1,
    allowance: 0.05,
  }
}

///|
test "pin clearance survives save and rechecks an occurrence moved in a module" {
  let pin = rail_pin()
  let d = stacked_rails(0).revise([Expect(PinFit(pin))])
  let reloaded = rebuild(@json.from_json(Json(d.timeline)), None)
  let r = reloaded.passage(pin)
  assert_true(
    (r.residual_mm - 0.05).abs() < 1.0e-7 && (r.grip_mm - 24).abs() < 1.0e-7,
  )
  let shifted = d.timeline.layout_edit(Shift("module-2.rear", v(0.5, 0, 0)))
  assert_true(
    try {
      ignore(rebuild(shifted, Some(d)))
      false
    } catch {
      err => err.to_string().contains("Pin fit")
    },
  )
}

///|
test "drive a second beam from measured geometry and reject a return edge" {
  let t = Timeline::read(blank())
    .add("master", Formed(Beam(64, 3, 4, 0, 0, 0)))
    .add("follower", Formed(Beam(9, 3, 4, 0, 0, 0)))
  let source = Destination::FeatureField("master", t.steps[0].id, "Beam", 0)
  let target = Destination::FeatureField("follower", t.steps[1].id, "Beam", 0)
  let d = rebuild(t, None).revise([
    Connect(
      [
        { name: "Stock", unit: Millimetres, source: Fixed(71), },
        { name: "Derived", unit: Millimetres, source: Extent("master", 0, 1), },
      ],
      [{ target: source, name: "Stock", }, { target, name: "Derived", }],
    ),
    Set("Stock", 82),
  ])
  assert_eq(d.body("follower").bounds().1.x, 82.0)
  ignore(d.timeline.dependency_report())
  assert_true(
    try {
      ignore(d.revise([Connect([], [{ target: source, name: "Derived", }])]))
      false
    } catch {
      err => err.to_string().contains("depends")
    },
  )
}
