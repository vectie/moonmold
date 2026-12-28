///|
test "drawing clips an interior hidden span while preserving visible endpoints" {
  let a = v(2, -1, 2)
  let b = v(8, -1, 2)
  let c = v(5, 2, 2)
  let tree = occlusion_tree([
    { a, b, c, normal: v(0, 0, 18), low: a, high: v(8, 2, 2), },
  ])
  let lines = []
  tree.project(v(0, 0, 0), v(10, 0, 0), lines)
  guard lines is [left, mid, right] else { fail("Expected three spans") }
  assert_true(!left.hidden && mid.hidden && !right.hidden)
  assert_true((mid.a.x - 3).abs() < 1.0e-8 && (mid.b.x - 7).abs() < 1.0e-8)
  let above = []
  tree.project(v(0, 0, 3), v(10, 0, 3), above)
  assert_true(above is [{ hidden: false, .. }])
}

///|
test "drawing dimensions, hidden bores and tables regenerate on a diameter edit" {
  for d in [4.0, 6] {
    let stock = Form::Cut(Feature("base", Box(40, 30, 6)), [
      Move(v(10, 10, -1), Feature("bore", Cylinder(d, d, 8, 32))),
    ])
    let body = boundary_for(stock)
    let key = body.catalog("part").faces[body.faces
      .search_by(f => f.surface is Cylinder(_, _))
      .unwrap()]
    let item : Component = {
      id: "mount",
      shape: Dimensioned([Diameter("bore", key)], stock),
      material: "alloy",
      rgb: 1,
      presentation_only: false,
    }
    let plan : DrawingPlan = {
      schema: "vectie.moonmold.drawing-plan.v1",
      number: "MM-37",
      revision: "A",
      scene: step_scene([
        item,
        { ..item, id: "second", shape: Move(v(0, 40, 0), stock), },
      ]),
      section_fraction: 0.5,
      details: [{ object: "mount", reference: key, }],
    }
    let (pages, report) = plan.compile()
    assert_true(report is { "bom": [{ "quantity": 2, .. }], .. })
    assert_eq(pages.length(), 4)
    let view = pages[1]
    // At 2:1 the plan ends at x=142, y=110. Even a detail anchored
    // on either edge must clear the dimension line and its caption.
    let half = 34.0 / 3
    assert_true(
      view.lines.any(l => {
        l.ink is Measure &&
        l.a.y == l.b.y &&
        l.a.y > 110 + half &&
        l.b.x - l.a.x == 80
      }),
    )
    assert_true(
      view.lines.any(l => {
        l.ink is Measure &&
        l.a.x == l.b.x &&
        l.a.x > 142 + half &&
        l.a.y - l.b.y == 60
      }),
    )
    assert_true(
      view.labels.any(t => {
        t.text == "40" && t.y > 110 + half + t.size && t.y < 132
      }),
    )
    assert_true(view.lines.any(l => l.ink is Hidden))
    assert_true(view.lines.any(l => l.ink is Hatch))
    assert_true(pages[2].labels.any(t => t.text == "bore"))
    assert_true(pages[2].labels.any(t => t.text == d.to_string()))
    let pdf = drawing_pdf(pages)
    assert_true(pdf.contains("/Count 4") && pdf.contains("xref"))
    assert_true(
      view.svg().contains("stroke-dasharray") && view.dxf().contains("DASHED"),
    )
    let stale = {
      ..plan,
      scene: step_scene([{ ..item, shape: Box(40, 30, 6), }]),
    }
    let missing = Some(stale.compile()) catch { _ => None }
    assert_true(missing is None)
  }
}
