///|
test "short slider interference between all thirteen legacy poses" {
  let a = @brep.block("a", 0.2, 2, 2).body()
  let b = @brep.block("b", 0.2, 2, 2)
    .body()
    .transform(@solid.translation(@solid.v(5, 0, 0)))
  let x = @solid.v(1, 0, 0)
  for i in 0..<=12 {
    assert_true(
      a.transform(@solid.translation(x.scale(10 * i.to_double()))).clearance(b).contact ==
      Separated,
    )
  }
  let check = @motion.sweep_pair(a, Slide(x, 1), b, Slide(x, 0), 0, 120)
  guard check.contact is Some(first) else {
    fail("Missed inter-pose collision")
  }
  assert_true((first.at - 4.8).abs() < 0.001)
  assert_true(check.unresolved.all(r => r.0 >= 4.798 && r.1 <= first.at))
  let coupled = @motion.sweep_pair(a, Slide(x, 1), b, Slide(x, -1), 0, 10)
  assert_true((coupled.contact.unwrap().at - 2.4).abs() < 0.001)
  let safe = @motion.sweep_pair(a, Slide(x, 1), b, Slide(x, 0), 0, 3)
  assert_true(safe.contact is None && safe.unresolved.is_empty())
  assert_true((safe.lower_mm - 1.8).abs() < 1.0e-6)
  let missing = @motion.inspect_range(0, 1, 2, _ => None)
  assert_eq(missing.unresolved.length(), 1)
}

///|
test "rotary sweep catches a narrow crossing and preserves an exhausted interval" {
  let a = @brep.block("a", 0.2, 0.2, 1)
    .body()
    .transform(@solid.translation(@solid.v(5, 0, 0)))
  let b = a.transform(@solid.rz(15))
  let d = @motion.Drive::Spin(@solid.identity(), 1)
  let hit = @motion.sweep_pair(a, d, b, Slide(@solid.v(0, 0, 0), 0), 0, 360)
  assert_true(hit.contact is Some(w) && w.at > 12 && w.at < 15)
  let unresolved = @motion.inspect_range(
    0,
    360,
    d.speed(a),
    t => {
      Some({
        first: "a",
        second: "b",
        clearance: a.transform(d.pose(t)).clearance(b) catch {
          _ => return None
        },
      })
    },
    limit=2,
  )
  assert_true(!unresolved.unresolved.is_empty())
}

///|
test "closed four bar trace and static load by virtual work" {
  let mechanism : @motion.FourBar = {
    ground: 8,
    crank: 3,
    coupler: 8,
    rocker: 4,
    positive: true,
  }
  let p = @solid.v(4, 1, 0)
  let load = @solid.v(0, -10, 0)
  for deg in [20.0, 55, 90, 135] {
    let pose = mechanism.solve(deg, p, load)
    let a = mechanism.solve(deg - 0.001, p, load)
    let b = mechanism.solve(deg + 0.001, p, load)
    let velocity = b.marker.sub(a.marker).scale(180.0 / (0.002 * @math.PI))
    assert_true((pose.follower.sub(pose.joint).length() - 8).abs() < 1.0e-10)
    assert_true(
      (pose.follower.sub(@solid.v(8, 0, 0)).length() - 4).abs() < 1.0e-10,
    )
    assert_true((pose.holding_nmm + load.dot(velocity)).abs() < 1.0e-6)
  }
  let impossible = { ..mechanism, ground: 40, }
  assert_true(impossible.trace([0, 90], p, load).all(x => x is None))
}
