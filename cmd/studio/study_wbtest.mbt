///|
test "two independent planar drives reach a marker with a sampled velocity" {
  let s = paired()
  ignore(couple(s))
  let d = s.design
  let m = d.timeline.joints()[0]
  let joint = {
    ..m,
    kind: Planar,
    channels: Array::make(3, { input: Drive(0), low: -20, high: 20, }),
    gap: 5,
  }
  let t = { ..d.timeline, mates: Some([joint]), }
  let planar = rebuild(t, Some(d))
  let point = v(90, 12, 0)
  let goal = planar.revise([Position([(0, 0), (0, 1)], [7, -6])]).rig.unwrap().poses["puck"].point(
    point,
  )
  let r = MotionPlan::{
    axes: [(0, 0), (0, 1)],
    point,
    goal,
    part: "puck",
    seconds: 2,
    intervals: 8,
    tolerance: 0.001,
    contacts: [("base", "puck")],
    stop: true,
  }
  let result = r.run(planar)
  guard result
    is { "target_found": true, "stopped": false, "samples": Array(rows), .. } &&
    rows.length() == 9 else {
    fail(result.stringify())
  }
  assert_true(
    rows[3] is { "acceleration_mm_s2": [{ "x": Number(a, ..), .. }], .. } &&
    a.abs() < 1.0e-6,
  )
  let to = d.revise([Position([(0, 0)], [0])]).rig.unwrap().poses["puck"].point(
    point,
  )
  let stop = { ..r, axes: [(0, 0)], goal: to, }
  assert_true(
    stop.run(d) is { "stopped": true, "sweep_contact_s": Number(_, ..), .. },
  )
  s.action(OpenTool(Actuate))
  s.gesture = SlideDrive(50, 0, 0, 5, 0, 20)
  ignore(s.motion(10, 0))
  assert_true(
    s.draft is Some(candidate) && candidate.rig.unwrap().positions[0][0] < 5,
  )
}

///|
test "one associative sheet regenerates its hole table and material across sizes" {
  let s = open_design("fixtures/studio/mounting-rails.mold.json", 800, 600)
  ignore(
    s.propose(read_record("fixtures/studio/rails.configuration.json"), true),
  )
  let pilot = s.design.schedule("rail")
  assert_eq(pilot.holes.length(), 1)
  assert_eq(pilot.material, "brass")
  let d = s.design.revise([Activate("Mounting")])
  let mounting = d.schedule("rail")
  assert_eq(mounting.holes.length(), 4)
  let last = mounting.holes[3]
  assert_true(
    last.x == 88 && last.y == 12 && last.diameter == 8 && last.pitch == Some(24),
  )
  let l = d.timeline.book.unwrap().sheets[0].layout(d, 1, 1, 1)
  let pilot_sheet = s.design.timeline.book.unwrap().sheets[0].layout(
    s.design,
    1,
    1,
    1,
  )
  let pdf = @scene.paper_pdf([l.paper, pilot_sheet.paper])
  assert_true(pdf.contains("4 BORES") && pdf.contains("1 BORE"))
  assert_true(
    l.paper.dxf().contains("4 BORES") &&
    pilot_sheet.paper.dxf().contains("1 BORE"),
  )
  assert_eq(l.conflicts, [])
  assert_true(
    l.paper.svg().contains("4 BORES") && l.paper.svg().contains("steel"),
  )
  assert_true(
    d.drawing_review()
    is { "sheets": [{ "coverage": { "unaccounted": [], .. }, .. }], .. },
  )
}
