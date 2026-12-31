///|
test "structural configurations change source, material and quantity without leaking across sizes" {
  let d = rails_at(24)
  let t = d.timeline
  let p = t.copies()[0]
  fn row(on : Bool) -> Variant raise {
    let size = t.table().capture(if on { "full" } else { "short" })
    {
      ..size,
      settings: Some([
        Feature("rail", "row", on),
        Component(p.name(), if on { Shared("rail") } else { Fastener(6, 20) }),
        Material("rail", if on { "steel" } else { "brass" }),
        Placement(
          p.name(),
          if on {
            p.pose
          } else {
            @solid.translation(v(0, 60, 0))
          },
        ),
      ]),
    }
  }
  let sizes = [row(true), row(false)]
  let s = open_design("fixtures/studio/mounting-rails.mold.json", 800, 600)
  let edits : Array[RevisionEdit] = [Configure(sizes), Activate("short")]
  let request : Json = {
    "schema": "vectie.moonmold.revision.v1",
    "edits": Json(edits),
  }
  let old = s.journal()
  let plan = s.propose(request, false)
  assert_eq(old, s.journal())
  assert_true(
    plan
    is {
      "downstream": {
        "bom_before": [{ "quantity": 2, .. }],
        "bom_after": [_, _],
        "lost_members": Array(lost),
        ..
      },
      ..
    } &&
    lost.length() == 7,
  )
  let changed = Studio::new(s.propose(request, true), 800, 600).design
  assert_true(changed.bom().stringify().contains("brass"))
  let full = rebuild(changed.timeline.select_size("full"), Some(changed))
  assert_eq(full.source, d.source)
  assert_eq(full.effects().length(), 8)
  s.restore(false)
  assert_eq(s.design.source, d.source)
}

///|
test "a removed pattern occurrence cannot rebind to the next sibling" {
  let a = rails_at(24)
  let k = a.reference({
    part: 0,
    kind: Face,
    index: a.effects()[3].faces[0] - 1,
  })
  let b = rails_at(26)
  ignore(b.resolve(k))
  let c = rails_at(32)
  assert_true(
    try {
      ignore(c.resolve(k))
      false
    } catch {
      _ => true
    },
  )
}
