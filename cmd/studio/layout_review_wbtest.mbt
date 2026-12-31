///|
test "global fit checks against solved layout geometry, no stale clearance after moving" {
  let f : Fastening = @json.from_json(
    read_record("fixtures/studio/stack.fastener.json"),
  )
  let t = stacked_rails(0).revise([
      Expect(PinFit(rail_pin())),
      Expect(Fasten(f)),
    ]).timeline
  let memo = Map([])
  let a = t.index_layout(None)
  let (ok, report) = a.verify_layout(t, memo)
  if !ok {
    fail(report.stringify())
  }
  let b = t.layout_edit(Shift("module-2.rear", v(0.5, 0, 0)))
  assert_false(b.index_layout(Some(a)).verify_layout(b, memo).0)
  let c = t.layout_edit(Shift("module-2.rear", v(0, 0, -15)))
  let i = c.index_layout(Some(a))
  assert_true(
    i.verify_layout(c, memo).1 is { "checked": 1, "passed": false, .. },
  )
  assert_true(
    i.verify_layout(c, memo).1 is { "reused": 1, "passed": false, .. },
  )
  assert_true(a.verify_layout(t, memo).0)
}
