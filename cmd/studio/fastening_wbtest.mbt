///|
test "a located pin, nut hand, tolerance and access on both ends" {
  let d = stacked_rails(0)
  assert_true(
    d.hole_stacks(0.01) is { "stacks": [_, _, _, _], "single": [], .. },
  )
  let f : Fastening = @json.from_json(
    read_record("fixtures/studio/stack.fastener.json"),
  )
  let (ok, report) = d.fastening(f)
  if !ok {
    fail(report.stringify())
  }
  assert_true(report is { "worst_turns": 5.75, .. })
  for
    bad in [
      { ..f, nut: { ..f.nut, left: true, }, },
      { ..f, length: 27, },
      { ..f, minimum_turns: 6, },
    ] {
    assert_false(d.fastening(bad).0)
  }
  let shifted = stacked_rails(0.5)
  assert_false(shifted.fastening(f).0)
  assert_true(shifted.hole_stacks(0.01) is { "stacks": [], .. })
  ignore(d.revise([Expect(Fasten(f))]))
}
