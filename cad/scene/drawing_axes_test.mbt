///|
fn axis_plan(name : String) -> Json raise {
  @json.parse(
    @fs.read_file_to_string("fixtures/kernel/" + name + ".drawings.json"),
  )
}

///|
fn axis_shape(plan : Json) -> Map[String, Json] raise {
  guard plan is { "scene": { "objects": [Object(part)], .. }, .. } else {
    fail("No part")
  }
  part
}

///|
test "two holes use one ordered frame and preserve signed basic dimensions after placement" {
  let plan = axis_plan("position")
  let original = @scene.drawing_review(plan)
  assert_eq(original.pages(), 7)
  guard original.report
    is Some(
      {
        "schema": "vectie.moonmold.drawings.v7",
        "construction_release": false,
        "parts": [
          {
            "controls": [
              _,
              _,
              _,
              {
                "page": 6,
                "face_sources": ["left-bore/barrel/0", "left-bore/barrel/1"],
                "datums": [
                  { "id": "D2", "face_sources": ["~/top"], .. },
                  { "id": "D3", "face_sources": ["~/left"], .. },
                  { "id": "D4", "face_sources": ["~/front"], .. },
                ],
                "nominal_position_mm": { "x": 15, "y": 27, .. },
                ..
              },
              { "page": 7, "nominal_position_mm": { "x": 75, "y": 27, .. }, .. },
            ],
            ..
          },
        ],
        ..
      },
    ) else {
    fail("Position frame report")
  }
  let c = original.controls[3]
  guard c.rule is Position(p) && c.datum is Some(a) else {
    fail("Position control")
  }
  assert_eq(
    original.basic_position("plate", c.face, a, p.tertiary, p.secondary),
    (27.0, -15.0),
  )
  let part = axis_shape(plan)
  let frame : Json = {
    "x": { "x": 0, "y": 1, "z": 0 },
    "y": { "x": 0, "y": 0, "z": 1 },
    "z": { "x": 1, "y": 0, "z": 0 },
    "origin": { "x": 5, "y": -9, "z": 16 },
  }
  part["shape"] = ["Transform", frame, part["shape"]]
  let moved = @scene.drawing_review(plan)
  assert_eq(
    moved.basic_position("plate", c.face, a, p.secondary, p.tertiary),
    (15.0, 27.0),
  )
  assert_true(
    moved.report
    is Some(
      {
        "parts": [
          {
            "controls": [
              _,
              _,
              _,
              {
                "datum_frame": {
                  "origin": { "x": 17, "y": -9, "z": 16, .. },
                  "z": { "x": 1, "y": 0, "z": 0, .. },
                  ..
                },
                ..
              },
              _,
            ],
            ..
          },
        ],
        ..
      },
    ),
  )
  assert_true(moved.pdf().contains("Axis position"))
  assert_true(moved.svg(5).unwrap().contains("DIA 0.08"))
  assert_true(moved.dxf(5).unwrap().contains("TERTIARY"))
}

///|
test "changing one bore blocks the entire revision until its requirement is explicitly revised" {
  let plan = axis_plan("position")
  guard axis_shape(plan).get("shape")
    is Some(["Cut", _, [["Move", Object(delta), _], _]]) &&
    plan
    is {
      "controls": [_, _, _, { "rule": ["Position", Object(basic)], .. }, _],
      ..
    } else {
    fail("Missing location")
  }
  delta["x"] = 15.001
  let stale = @scene.drawing_review(plan)
  assert_eq(stale.control_issues.get(3), Some("position"))
  assert_eq(stale.control_issues.length(), 1)
  assert_eq(stale.pages(), 0)
  assert_true(
    stale.position_preview("plate").unwrap().contains("CROSS   /   MODEL"),
  )
  assert_true(stale.position_preview("absent") is None)
  assert_true(stale.report is None)
  assert_true(
    try {
      ignore(stale.pdf())
      false
    } catch {
      _ => true
    },
  )
  basic["x_mm"] = 15.001
  assert_eq(@scene.drawing_review(plan).pages(), 7)
  basic["secondary"] = basic["tertiary"]
  assert_eq(@scene.drawing_review(plan).control_issues.get(3), Some("frame"))
}

///|
test "axis rules require plan v8, exact references, complete coordinates and nonduplicated datum systems" {
  let source = axis_plan("position")
  guard source is Object(plan) && plan.get("controls") is Some(Array(items)) else {
    fail("Missing controls")
  }
  plan["schema"] = "vectie.moonmold.drawing-plan.v7"
  assert_true(
    try {
      ignore(@scene.drawing_review(source))
      false
    } catch {
      _ => true
    },
  )
  plan["schema"] = "vectie.moonmold.drawing-plan.v8"
  items.push(items[3])
  assert_true(
    try {
      ignore(@scene.drawing_review(source))
      false
    } catch {
      _ => true
    },
  )
  ignore(items.pop())
  guard items[3] is { "rule": ["Position", Object(p)], .. } else {
    fail("No basic dimensions")
  }
  p["extra"] = 1
  assert_true(
    try {
      ignore(@scene.drawing_review(source))
      false
    } catch {
      _ => true
    },
  )
  p.remove("extra")
  p.remove("y_mm")
  assert_true(
    try {
      ignore(@scene.drawing_review(source))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "runout groups seam patches and rejects a different bore axis or a self datum" {
  let source = axis_plan("runout")
  let book = @scene.drawing_review(source)
  assert_eq(book.pages(), 4)
  assert_true(
    book.report
    is Some(
      {
        "parts": [
          {
            "controls": [
              {
                "zone_kind": "radial",
                "datums": [
                  {
                    "id": "D1",
                    "face_sources": ["bore/barrel/0", "bore/barrel/1"],
                    ..
                  },
                ],
                "face_sources": [_, _],
                ..
              },
              { "zone_kind": "axial", "datums": [{ "id": "D1", .. }], .. },
            ],
            ..
          },
        ],
        ..
      },
    ),
  )
  guard source is { "controls": [Object(c), Object(t)], .. } &&
    axis_shape(source).get("shape")
    is Some(["Cut", _, [["Move", Object(delta), _]]]) else {
    fail("Missing sleeve")
  }
  c["rule"] = "TotalRunout"
  t["rule"] = "CircularRunout"
  assert_eq(@scene.drawing_review(source).pages(), 4)
  delta["x"] = 0.0005
  let off = @scene.drawing_review(source)
  assert_eq(off.control_issues.get(0), Some("coaxial"))
  assert_eq(off.control_issues.length(), 1)
  assert_eq(off.pages(), 0)
  c["face"] = t["datum"]
  assert_eq(@scene.drawing_review(source).control_issues.get(0), Some("axis"))
  c["datum"] = t["face"]
  assert_eq(@scene.drawing_review(source).control_issues.get(0), Some("axis"))
}
