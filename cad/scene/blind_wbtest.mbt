///|
test "opposed blind rational holes keep the web and reject buried contact" {
  fn tube(r : Double) -> Form raise {
    Freeform(
      Through(
        [0, 0.5, 1],
        [oval_section(0, r), oval_section(5, r), oval_section(10, r)],
        [],
      ),
    )
  }
  let outside = tube(4)
  let first = Form::Blind({ from_start: true, station: 0.5, }, tube(2))
  let last = Form::Blind({ from_start: false, station: 0.75, }, tube(1))
  let base = Form::Feature(
    "body",
    IndependentPassages(outside, [("front", first), ("rear", last)]),
  )
  let body = check_construction(base)
  assert_eq(body.faces.length(), 16)
  assert_true((body.properties().volume_mm3 - 137.5 * @math.PI).abs() < 1.0e-6)
  fn rear_at(t : Double) -> Form raise {
    base.configured([
      { feature: "body:rear", object: "part", setting: Floor(t), },
    ])
  }
  let shifted = check_construction(rear_at(0.6))
  assert_true((shifted.properties().volume_mm3 - 136 * @math.PI).abs() < 1.0e-6)
  for
    invalid in [
      rear_at(0.5),
      rear_at(0.4),
      rear_at(1),
      rear_at(1.2),
      first,
      Passages(outside, [("front", first)]),
    ] {
    assert_true(
      try {
        ignore(boundary_for(invalid))
        false
      } catch {
        _ => true
      },
    )
  }
}
