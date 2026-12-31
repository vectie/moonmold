///|
fn rails_at(n : Double) -> Design raise {
  let j : Journal = @json.from_json(
    @json.parse(
      @fs.read_file_to_string("fixtures/studio/mounting-rails.mold.json"),
    ),
  )
  let t = j.design
  let p = t
    .table()
    .assign({ name: "Pitch", unit: Millimetres, source: Fixed(n), })
  rebuild({ ..t, parameters: Some(p), }, None)
}

///|
test "individual rail bores distinguish a side breakout from a missing cut" {
  let d = rails_at(24)
  let strict : Array[Requirement] = [
    CompleteBores("rail", ["bore", "row"], 4),
    VolumeChange("rail", "row", -905, -904),
  ]
  ignore(rebuild({ ..d.timeline, requirements: Some(strict), }, Some(d)))
  for (n, state) in [(24.0, "complete"), (29.0, "breakout"), (32.0, "missing")] {
    let r = rails_at(n)
    let effects = r.effects()
    assert_eq(effects.length(), 8)
    for k in [3, 7] {
      assert_eq(effects[k].copy_key, "row-copy-3")
      assert_eq(effects[k].status, state)
    }
    assert_eq(r.intent_report() is { "status": "review", .. }, n != 24)
    if n != 24 {
      assert_true(
        try {
          ignore(
            rebuild({ ..r.timeline, requirements: Some(strict), }, Some(r)),
          )
          false
        } catch {
          err => err.to_string().contains(state)
        },
      )
    }
  }
  assert_true(
    try {
      ignore(rails_at(28))
      false
    } catch {
      err => err.to_string().contains("Tangent")
    },
  )
}

///|
test "array selection follows a resized grid" {
  let t = rails_at(24).timeline
  guard t.steps[1].op is Repeat(r) else { fail("Missing pattern") }
  fn sized(n : Int32) -> Design raise {
    rebuild(
      t.change(1, Redefine(Repeat({ ..r, columns: n, rows: 2, spacing: 9, }))),
      None,
    )
  }
  let a = sized(2)
  let b = sized(3)
  let tag = r.copy_key("row", 0) + "-row-2/"
  let index = a.parts[0].body.faces
    .search_by(f => f.sources.any(s => s.has_prefix(tag)))
    .unwrap()
  let key = a.reference({ part: 0, kind: Face, index, })
  let (body, j) = b.resolve(key)
  assert_true(body.faces[j].sources.any(s => s.has_prefix(tag)))
}

///|
test "wall offsets and analytic rounds are measured on evaluated faces" {
  let d = paired().design
  let top = d.reference(support(d, 0, "plate/top"))
  let shell = d.timeline.add("base", Direct(top, Hollow(2, None)))
  let hollow = rebuild(
    { ..shell, requirements: Some([PlanarWall("base", shell.steps[0].id, 2)]), },
    Some(d),
  )
  let e = hollow.parts[0].body
  assert_true(
    try {
      check_planar_wall(e, shell.steps[0].id, 1)
      false
    } catch {
      _ => true
    },
  )
  let edge = d.parts[0].body.bind("base", Edge, 0)
  let round = d.timeline.add("base", Direct(edge, Fillet(2, [])))
  let result = rebuild(
    {
      ..round,
      requirements: Some([RoundRadius("base", round.steps[0].id, 2)]),
    },
    Some(d),
  )
  assert_true(
    try {
      check_round_radius(result.parts[0].body, round.steps[0].id, 3)
      false
    } catch {
      _ => true
    },
  )
}

///|
test "multiple shell openings keep occurrence references until solid lowering" {
  let d = paired().design
  let top = d.reference(support(d, 0, "plate/top"))
  let bottom = d.reference(support(d, 0, "plate/bottom"))
  let t = d.timeline.add("base", Finish(top, Openings([bottom], 2)))
  let shell = rebuild(t, Some(d))
  assert_true((shell.parts[0].volume - (80 * 48 - 76 * 44) * 12).abs() < 1.0e-6)
  assert_true(shell.timeline.supports(0) == [top, bottom])
}
