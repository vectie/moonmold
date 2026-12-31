///|
test "pick the lightest passing design, replay as one revision and explain no feasible option" {
  let brief : Brief = @json.from_json(
    read_record("fixtures/studio/stack.search.json"),
  )
  let s = open_design("fixtures/studio/mounting-rails.mold.json", 800, 600)
  let d = rebuild(
    s.design.timeline.layout_edit(Shift("module-2.rear", v(0, -40, 18))),
    None,
  )
  let (ranked, bad) = brief.rank(d)
  if ranked.length() != 2 {
    fail(Json((ranked, bad)).stringify())
  }
  assert_eq(bad.length(), 4)
  assert_eq(ranked[0].index, 4)
  assert_true(
    (ranked[0].score - 2 * (104 * 24 * 6 - 600 * @math.PI)).abs() < 1.0e-6,
  )
  let session = Studio::new(s.journal(), 800, 600)
  session.accept(d)
  let replay = Studio::new(session.propose(ranked[0].revision, true), 800, 600)
  assert_eq(replay.design.timeline.requirements.unwrap().length(), 4)
  replay.restore(false)
  assert_eq(replay.design.source, d.source)
  assert_true(brief.rank(s.design).0.is_empty())
  let m = Objective::MinimumMass([("rail", 7.85), ("module-2.rear", 7.85)])
  assert_true((m.score(d) - brief.objective.score(d) * 0.00785).abs() < 1.0e-7)
  assert_eq(Objective::TargetSpan("rail", 0, 104).score(d), 0)
}

///|
test "a vise search checks the requested stroke and rejects unreachable travel" {
  let d = open_design("fixtures/studio/vise.mold.json", 800, 600).design
  let motion : MotionPlan = @json.from_json(
    read_record("fixtures/studio/vise.motion.json"),
  )
  let b = Brief::{
    schema: "vectie.moonmold.search.v1",
    inputs: [("Margin", [10])],
    requirements: [],
    objective: MinimumVolume,
    motion: Some(motion),
  }
  let (rows, bad) = b.rank(d)
  if rows.is_empty() {
    fail(Json(bad).stringify())
  }
  assert_true(
    Brief::{ ..b, motion: Some({ ..motion, goal: v(800, 0, 0), }), }.rank(d).0.is_empty(),
  )
}
