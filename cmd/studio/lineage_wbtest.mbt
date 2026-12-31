///|
test "split topology preserves a side witness, diagnoses loss and accepts explicit journal repair" {
  let original = paired().design
  let body = original.body("base")
  let top = support(original, 0, "plate/top").index
  let old = body.bind("base", Face, top)
  let left = body.bind("base", Face, top, hint=v(10, 10, 12))
  let cut = original.timeline.add("base", Direct(old, Divide(v(1, 0, 0), 0)))
  let changed = rebuild(cut, None)
  assert_true(
    changed.describe_reference(left) is { "status": "descendant", .. },
  )
  assert_true(
    changed.describe_reference(old)
    is { "status": "needs-pick", "related": Array(options), .. } &&
    options.length() == 2,
  )
  assert_true(changed.evolution(original).stringify().contains("Split"))
  assert_true(original.evolution(changed).stringify().contains("Merged"))
  let stale = cut.add(
    "base",
    Direct(old, Drill({ diameter: 4, u: 0, v: 0, depth: None, entry: Plain, })),
  )
  assert_true(stale.trace_references().stringify().contains("needs-pick"))
  let i = changed.body("base").locate("base", left)
  let fixed = stale.repair_pick(1, 0, i)
  let fast = rebuild(fixed, Some(changed))
  let clean = Studio::new(vise_journal(fixed), 900, 600).design
  assert_eq(fast.source, clean.source)
  assert_eq(fast.revision.unwrap().step, clean.revision.unwrap().step)
  assert_true(fast.parts[0].volume < changed.parts[0].volume)
}
