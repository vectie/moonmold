///|
test "simultaneous independent assignments solve once and roll back together" {
  let s = open_design("fixtures/studio/mounting-rails.mold.json", 800, 600)
  let strict = read_record("fixtures/studio/rails.require.json")
  let a = Studio::new(s.propose(strict, true), 800, 600)
  a.accept(a.design.revise([Set("Pitch", 27.99)]))
  let before = a.journal()
  let x : Json = ["Set", "Diameter", 10]
  let y : Json = ["Set", "Pitch", 24]
  fn plan(rows : Array[Json]) -> Json {
    { "schema": "vectie.moonmold.revision.v1", "edits": Json(rows) }
  }
  assert_eq(a.propose(plan([x, y]), false), a.propose(plan([y, x]), false))
  assert_true(
    try {
      ignore(a.propose(plan([x]), true))
      false
    } catch {
      _ => true
    },
  )
  assert_true(a.journal() == before)
  ignore(a.propose(plan([x, y]), true))
  a.restore(false)
  assert_true(
    (a.design.timeline.table().values()["Pitch"] - 27.99).abs() < 1.0e-7,
  )
  let fresh = open_design("fixtures/studio/mounting-rails.mold.json", 800, 600)
  let size = Studio::new(
    fresh.propose(read_record("fixtures/studio/rails.configuration.json"), true),
    800,
    600,
  )
  let alt = size.design.revise([ConfigureInputs("Pilot", [("Pitch", 24)])])
  assert_eq(alt.effects().length(), 8)
}

///|
test "end material differs from the space between holes" {
  let d = rails_at(27.99)
  let a = v(16, 12, -1)
  let b = v(16, 12, 12)
  assert_true(d.envelope(a, b, 3) is { "state": "separated", .. })
  assert_true(d.envelope(a, b, 5) is { "state": "contact", .. })
  for id in ["rail", "module-2.rear"] {
    let m = d.rims(id)[3]
    assert_true(
      (m.edge_mm.unwrap() - 0.03).abs() < 1.0e-7 && m.witness is Some(_),
    )
    assert_true((m.web_mm.unwrap() - 19.99).abs() < 1.0e-7)
  }
  assert_true(
    try {
      ignore(d.revise([Require([EndMargin("rail", 4)])]))
      false
    } catch {
      err => err.to_string().contains("end margin")
    },
  )
  assert_true(
    try {
      ignore(d.revise([Require([BoreSpacing("rail", 20)])]))
      false
    } catch {
      _ => true
    },
  )
  guard d.survey_walls(v(0, 0, 1))
    is { "parts": [{ "minimum_analytic_radius_mm": [4], .. }, _], .. } else {
    fail("Missing radius")
  }
}

///|
test "a pitch sweep brackets both web and end constraints" {
  let s = open_design("fixtures/studio/mounting-rails.mold.json", 800, 600)
  ignore(s.propose(read_record("fixtures/studio/rails.margin.json"), true))
  let report = s.design.domain("Pitch", 11, 30, 5)
  guard report
    is {
      "intervals": [{ "low": Number(x, ..), "high": Number(y, ..), .. }],
      ..
    } else {
    fail(report.stringify())
  }
  assert_true((x - 14).abs() < 1.0e-6 && (y - 80.0 / 3).abs() < 1.0e-6)
}
