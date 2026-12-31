///|
test "find a slider pose, expose the contact limit and carry a rigid companion" {
  let s = paired()
  ignore(couple(s))
  let d = s.design
  let t = d.timeline
  let twin : Instance = {
    slot: "twin",
    group: 0,
    source: Shared("puck"),
    pose: @solid.translation(v(0, 50, 0)),
  }
  let with_copy = rebuild({ ..t, instances: Some([twin]), }, Some(d))
  let group = rebuild(with_copy.rigid("puck", ["twin"]), Some(with_copy))
  let next = rebuild(group.timeline.drive(0, 0, Drive(2.5)), Some(group))
  let vector = next.body("twin").bounds().0.sub(group.body("twin").bounds().0)
  assert_true((vector.z + 2.5).abs() < 1.0e-7)
  let marker = v(90, 12, 0)
  let target = next.rig.unwrap().poses["puck"].point(marker)
  let req : Reach = {
    joint: 0,
    channel: 0,
    part: "puck",
    marker,
    target,
    tolerance: 0.0001,
    contacts: [("base", "puck")],
  }
  let report = req.study(group)
  assert_true(
    report
    is { "reached": true, "input": Number(n, ..), "limits": Array(xs), .. } &&
    (n - 2.5).abs() < 0.0001 &&
    xs.any(q => q is { "first_observed": Number(at, ..), .. } && at.abs() < 0.01),
  )
  let miss = { ..req, target: v(900, 900, 900), contacts: [], }
  assert_true(miss.study(group) is { "reached": false, .. })
}
