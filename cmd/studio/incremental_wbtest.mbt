///|
test "an upstream feature edit invalidates its attached sketch and keeps a separate extrusion" {
  let s = bracket_stock()
  let t = s.design.timeline
  let part = t.steps[0].part
  let body = s.design.parts[0].body
  guard body.faces.search_by(f => f.sources.any(tag => tag.has_suffix("/top")))
    is Some(face) else {
    fail("top")
  }
  let attached = s.design.reference({ part: 0, kind: Face, index: face, })
  let q = empty_profile(Attached(attached)).draw(Rectangle, [
    v(-4, -3, 0),
    v(4, 3, 0),
  ])
  let feature = Feature::{
    sketch: 1,
    region: q.solve(s.design).cells()[0].key,
    tool: OneSide,
    amount: 5,
    second: 0,
    mode: Create,
    stop: None,
  }
  let timeline = t
    .sketch(1, q)
    .make("", feature)
    .make("", { ..feature, sketch: 0, region: first_feature(s).region, })
  let before = rebuild(timeline, Some(s.design))
  let changed = timeline.change(0, Redefine(t.steps[0].op.replace(0, 18)))
  let after = rebuild(changed, Some(before))
  let fresh = rebuild(changed, None)
  assert_eq(after.source, fresh.source)
  assert_eq(after.revision.unwrap().step, fresh.revision.unwrap().step)
  assert_true(!after.lowered[(part, t.steps[0].id)].reused)
  let dependent = timeline.steps[1]
  let independent = timeline.steps[2]
  assert_true(!after.lowered[(dependent.part, dependent.id)].reused)
  assert_true(after.lowered[(independent.part, independent.id)].reused)
  assert_true(after.revision.unwrap().part(2).2)
  assert_true(!after.revision.unwrap().part(1).2)
  let renamed = rebuild(changed.change(0, Rename("Plate")), Some(after))
  assert_eq(renamed.lowered.values().filter(v => v.reused).count(), 3)
}

///|
test "change report traces indirect relations and distinguishes recipe and root reuse" {
  let d = Studio::new(plate(), 800, 600).design
  let t = d.timeline
  let table = t
    .table()
    .assign({ name: "D", unit: Millimetres, source: Fixed(8), })
    .assign({ name: "Size", unit: Millimetres, source: Sum("D", "D"), })
    .bind(t.sites()[3].target, Some("Size"))
  let before = rebuild({ ..t, parameters: Some(table), }, Some(d))
  let edited = table.assign({ name: "D", unit: Millimetres, source: Fixed(6), })
  let after = rebuild({ ..t, parameters: Some(edited), }, Some(before))
  assert_eq(edited.downstream("D"), ["D", "Size"])
  let changes = after.changes(before)
  assert_true(
    changes
    is {
      "parameters": [
        { "name": "D", .. },
        { "name": "Size", "inputs": ["D", "D"], "after": 12, .. },
      ],
      "features": [{ "reused": true, .. }, { "reused": false, .. }],
      "parts": [{ "retained": false, .. }],
      ..
    },
  )
}
