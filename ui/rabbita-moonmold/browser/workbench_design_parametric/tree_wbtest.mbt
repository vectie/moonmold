///|
fn plate() -> Tree {
  let s : Sketch = {
    face: "+Z",
    profile: Circle(3.2),
    anchor_u: "min",
    anchor_v: "min",
    u: 5,
    v: 5,
    pattern: Four,
  }
  {
    base: Box(100, 60, 5),
    steps: [
      { id: 1, enabled: true, operation: Round(4), },
      { id: 2, enabled: true, operation: Through(s), },
    ],
    next_id: 3,
    rules: [],
  }
}

///|
test "four constrained holes move with stock and rounded stock keeps the box corner origin" {
  let t = decode(Json(plate()))
  for w in [100.0, 120.0] {
    let j = build({ ..t, base: Box(w, 60, 5), })
    guard j is [String("Cut"), [String("Move"), centre, _], Array(cuts)] else {
      fail("missing cuts")
    }
    assert_eq(centre, xyz(w / 2, 30, 0))
    assert_eq(cuts.length(), 4)
    for i, pos in [(5.0, 5.0), (w - 5, 5.0), (5.0, 55.0), (w - 5, 55.0)] {
      guard cuts[i]
        is [
          String("Move"),
          origin,
          [String("Feature"), String(key), [String("Cylinder"), _, _, _, _]],
        ] else {
        fail("hole")
      }
      assert_eq(key, "f2." + i.to_string())
      let coords : Map[String, Double] = @json.from_json(origin)
      assert_eq(coords["x"], pos.0)
      assert_eq(coords["y"], pos.1)
      assert_true((coords["z"] + 0.001).abs() < 1.0e-10)
    }
  }
}

///|
test "suppression preserves identity and invalid upstream edits fail" {
  let t = plate()
  t.steps[1] = { ..t.steps[1], enabled: false, }
  assert_true(build(t) is [String("Move"), _, _])
  t.steps[1] = { ..t.steps[1], enabled: true, }
  for base in [Box(10, 60, 5), Box(8, 60, 5), Box(2, 60, 5)] {
    try build({ ..t, base, }) catch {
      _ => ()
    } noraise {
      _ => fail("Invalid layout")
    }
  }
  t.steps[1] = { ..t.steps[1], id: 1, }
  try decode(Json(t)) catch {
    _ => ()
  } noraise {
    _ => fail("Duplicate feature")
  }
}

///|
test "plane and pattern positions, pad and pocket, shell and bevel" {
  let t = plate()
  guard t.steps[1].operation is Through(s) else { fail("setup") }
  for face in ["+X", "-X", "+Y", "-Y", "+Z", "-Z"] {
    let p = plane(Box(40, 40, 40), face)
    let row = { ..s, face, pattern: Linear(3, 10, 0), }
    let copies = placements(p, row)
    assert_eq(copies[2].u, 25.0)
    for op in [Pocket(row, 2), Extrude(row, 2), Through(row)] {
      ignore(
        build({
          base: Box(40, 40, 40),
          steps: [{ id: 1, enabled: true, operation: op, }],
          next_id: 2,
          rules: [],
        }),
      )
    }
  }
  let b : Stock = Cylinder(60, 60, 8, 32)
  let pts = placements(plane(b, "+Z"), {
    ..s,
    anchor_v: "mid",
    v: 0,
    pattern: Circular(6),
  })
  assert_eq(pts.length(), 6)
  assert_true((pts[3].u - 55).abs() < 0.0001)
  let op : Operation = Chamfer(3)
  t.steps[0] = { ..t.steps[0], operation: op, }
  t.steps[1] = { ..t.steps[1], operation: Shell(2), }
  assert_true(
    build(t)
    is [String("Cut"), [String("Move"), _, [String("Extrude"), _, _]], _],
  )
}
