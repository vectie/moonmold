///|
test "recover independent history after a failed drill" {
  let d = paired().design
  let first = d.reference(support(d, 0, "plate/top"))
  let second = d.reference(support(d, 1, "rider/top"))
  let t = d.timeline
    .add(
      "base",
      Direct(
        first,
        Drill({ u: 0, v: 0, diameter: 0, entry: Plain, depth: None, }),
      ),
    )
    .add("puck", Direct(second, Offset(3)))
  let j = Journal::{ schema: BOOK, design: t, undo: [d.timeline], redo: [], }
  let result = j.isolate()
  guard result
    is {
      "stage": "features",
      "branches": [{ "state": "failed", .. }, { "state": "built", .. }],
      "issuable": false,
      "verified_suppressions": [_],
      ..
    } else {
    fail(result.stringify())
  }
  let repaired = j.recover("base", t.steps[0].id)
  let restored = Studio::new(Json(repaired), 800, 600)
  assert_true(
    !restored.design.timeline.steps[0].enabled &&
    restored.design.timeline.steps[1].enabled,
  )
  assert_true(
    try {
      ignore(j.recover("puck", t.steps[1].id))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "automatic dimensioning from a datum keeps the closed outline and supports undo" {
  let s = paired()
  let d = s.design
  let p = empty_profile(XY).draw(Rectangle, [v(0, 0, 0), v(20, 10, 0)])
  let a = p.infer_rules(d, 1, true)
  assert_eq(a.mobile(d).length(), 0)
  assert_true((a.solve(d).cells()[0].area_mm2 - 200).abs() < 1.0e-8)
  let q = empty_profile(XY).outline(d, d.reference(support(d, 0, "plate/top")))
  assert_eq(q.plan.entities.length(), 4)
  s.accept(d.revise([AddSketch(p)]))
  s.open_pad(0)
  let pad = s.pad.unwrap()
  pad.node = Some(1)
  pad.button(s, 34)
  assert_eq(pad.layout.freedom, 0)
  pad.button(s, 2)
  pad.button(s, 36)
  assert_true(!pad.mobile.is_empty())
}

///|
test "two cubics recover oriented curvature continuity under a pole edit" {
  let d = paired().design
  let a = empty_profile(XY).draw(Cubic, [
    v(0, 1, 0),
    v(1, 0, 0),
    v(2, 0, 0),
    v(3, 0, 0),
  ])
  let b = a.draw(Cubic, [v(3, 0, 0), v(4, 0, 0), v(5, 0, 0), v(6, 1, 0)])
  let c = b.add_rule({ kind: Curvature, a: 1, b: 2, axis: 0, value: 0, }, d)
  assert_eq(c.solve(d).freedom, b.solve(d).freedom - 2)
  let e = c.drag(d, 6, v(5, 0.2, 0))
  let u = e.point(4).sub(e.point(3))
  let w = e.point(5).sub(e.point(4))
  assert_true(u.cross(w).length() < 1.0e-6)
  let left = u.unit().cross(e.point(2).sub(e.point(3))).z / u.dot(u)
  let right = w.unit().cross(e.point(6).sub(e.point(5))).z / w.dot(w)
  assert_true((left - right).abs() < 1.0e-6)
}
