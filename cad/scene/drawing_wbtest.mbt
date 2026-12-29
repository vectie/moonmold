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
    let (pages, report) = drawing_review(Json(plan)).deliver()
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
    let missing = Some(drawing_review(Json(stale)).deliver()) catch {
      _ => None
    }
    assert_true(missing is None)
  }
}

///|
test "oblique sections follow the box and preserve the true length of a hexagon" {
  let body = boundary_for(Move(v(2, -3, 5), Box(10, 10, 10)))
  let mesh = body.display().mesh
  let (lo, hi) = body.bounds()
  for
    (direction, expected) in [
      (v(1, 1, 1), 6.0 * 50.0.sqrt()),
      (v(-2, -2, -2), 6.0 * 50.0.sqrt()),
      (v(1, 1, 0), 20.0 + 20.0 * 2.0.sqrt()),
      (v(0, 0, 1), 40),
      (v(0, 0, -1), 40),
      (v(1, 0, 0), 40),
    ] {
    let cut = drawing_section(lo, hi, 0.5, Some(section_normal(direction)))
    let mid = v(7, 2, 10)
    assert_true((cut.offset - mid.dot(cut.normal)).abs() < 1.0e-10)
    let lines = cut_view(mesh, cut)
    let mut length = 0.0
    for (a, b) in lines {
      length += a.sub(b).length()
      let p = cut.right
        .scale(a.x)
        .add(cut.up.scale(a.y))
        .add(cut.normal.scale(cut.offset))
      let q = p.sub(mid)
      assert_true((q.x.abs().max(q.y.abs()).max(q.z.abs()) - 5).abs() < 1.0e-9)
    }
    assert_true((length - expected).abs() < 1.0e-8)
  }
}

///|
test "section directions require v3 and an exact nonzero vector" {
  let scene = @json.parse(
    @fs.read_file_to_string("fixtures/kernel/weighted-pad.scene.json"),
  )
  let fields : Map[String, Json] = {
    "schema": "vectie.moonmold.drawing-plan.v3",
    "number": "MM-ANGLE",
    "revision": "A",
    "section_fraction": 0.5,
    "scene": scene,
    "details": [],
  }
  fn rejected() -> Bool {
    try {
      ignore(drawing_review(Json::object(fields)))
      false
    } catch {
      _ => true
    }
  }
  assert_true(rejected())
  fields["section_normal"] = Json(v(0, 0, 0))
  assert_true(rejected())
  fields["section_normal"] = { "x": 1, "y": 1, "z": 1, "w": 0 }
  assert_true(rejected())
  fields["section_normal"] = Json(v(1, 1, 1))
  let review = drawing_review(Json::object(fields))
  assert_true(
    review.report
    is Some(
      {
        "schema": "vectie.moonmold.drawings.v2",
        "parts": [{ "section": { "intersects": true, .. }, .. }],
        ..
      },
    ),
  )
  assert_true(review.svg(1).unwrap().contains("CUT LOCATION"))
  assert_true(review.pdf().contains("N [0.577, 0.577, 0.577]"))
  fields["schema"] = "vectie.moonmold.drawing-plan.v1"
  assert_true(rejected())
}

///|
test "one fixed plane preserves separation, misses, and linked signed allowances" {
  let raw = @json.parse(
    @fs.read_file_to_string("fixtures/kernel/limits.drawings.json"),
  )
  let review = drawing_review(raw)
  assert_eq(review.pages(), 11)
  assert_true(
    review.report
    is Some(
      {
        "assembly_section": {
          "offset_mm": 15,
          "cut": ["bracket", "left", "right"],
          "missed": [],
          ..
        },
        "parts": [
          {
            "tolerances": [
              { "minimum_mm": 6, "maximum_mm": 6.025, "page": 5, .. },
            ],
            ..
          },
          ..,
        ],
        ..
      },
    ),
  )
  let overview = review.sheets[1]
  // The 87 mm outer span occupies 232 mm. Two hollow rails have
  // 12 x 8 mm shells and a 10 x 6 mm void, kept in assembly coordinates.
  let scale = 232.0 / 87.0
  for center in [-15.0, 60.0] {
    let x = 142.0 + (22.5 - center) * scale
    let y = 145.0 + 11.0 * scale
    let mut hatched = false
    for l in overview.lines {
      if l.ink is Hatch {
        let m = l.a.add(l.b).scale(0.5)
        let dx = (m.x - x).abs() / scale
        let dy = (m.y - y).abs() / scale
        if dx < 6 && dy < 4 {
          assert_true(dx >= 5 - 1.0e-8 || dy >= 3 - 1.0e-8)
          hatched = true
        }
      }
    }
    assert_true(hatched)
  }
  assert_true(review.pdf().contains("6.025"))
  assert_true(review.dxf(7).unwrap().contains("59.8"))
  assert_true(review.svg(8).unwrap().contains("60 T1"))
  guard raw is Object(values) else { fail("Missing plan") }
  values["section_offset_mm"] = 35
  let high = drawing_review(raw)
  assert_true(
    high.report
    is Some(
      {
        "assembly_section": {
          "missed": ["bracket"],
          "cut": ["left", "right"],
          ..
        },
        ..
      },
    ),
  )
  values["section_offset_mm"] = -10000
  let missed = drawing_review(raw)
  assert_true(missed.svg(1).unwrap().contains("NO MATERIAL AT CUT"))
  assert_true(missed.svg(2).unwrap().contains("OUTSIDE THIS PART"))
  for sheet in missed.sheets {
    assert_true(
      sheet.lines.all(l => {
        l.a.y >= 0 && l.a.y <= 297 && l.b.y >= 0 && l.b.y <= 297
      }),
    )
  }
}

///|
test "a dimension limit must identify one live reading and a usable interval" {
  let raw = @json.parse(
    @fs.read_file_to_string("fixtures/kernel/limits.drawings.json"),
  )
  guard raw is Object(fields) &&
    fields.get("tolerances") is Some([Object(t), ..]) else {
    fail("Bad plan")
  }
  fn rejected() -> Bool {
    try {
      ignore(drawing_review(raw).deliver())
      false
    } catch {
      _ => true
    }
  }
  fields["section_fraction"] = 0.5
  assert_true(rejected())
  fields.remove("section_offset_mm")
  assert_true(drawing_review(raw).pages() == 10)
  fields["tolerances"] = [Json::object(t), Json::object(t)]
  assert_true(rejected())
  fields["tolerances"] = [Json::object(t)]
  t["dimension"] = "Distance:mount-b"
  assert_eq(drawing_review(raw).missing_limits, ["bracket"])
  assert_true(rejected())
  t["dimension"] = "Diameter:mount-b"
  t["lower_mm"] = 0.026
  assert_true(rejected())
  t["lower_mm"] = -7
  assert_true(rejected())
  t["lower_mm"] = -0.00001
  assert_true(drawing_review(raw).pdf().contains("5.99999"))
  t["extra"] = 0
  assert_true(rejected())
}

///|
test "boundary visibility records the actual aperture and does not consume a display" {
  let raw = @json.parse(
    @fs.read_file_to_string("fixtures/kernel/boundary.drawings.json"),
  )
  let proof = drawing_review(raw)
  guard proof.report
    is Some(
      {
        "orthographic_page": 3,
        "visibility": { "sampled_views": 0, "views": Array(views), .. },
        ..
      },
    ) &&
    views[1] is { "view": "assembly-plan", "intervals": Array(intervals), .. } else {
    fail("Missing assembly projection")
  }
  assert_eq(views.length(), 10)
  let mut found = false
  for row in intervals {
    if row
      is {
        "object": "rail",
        "hidden": false,
        "from_mm": { "x": Number(x, ..), "y": Number(y, ..), .. },
        "to_mm": { "x": Number(w, ..), .. },
        ..
      } &&
      (y - 6.131).abs() < 1.0e-8 &&
      x.min(w) > 0 &&
      x.max(w) < 12 {
      let half = (4.0 - 1.131 * 1.131).sqrt()
      assert_true((x.max(w) - 6.173 - half).abs() < 1.0e-9)
      assert_true((x.min(w) - 6.173 + half).abs() < 1.0e-9)
      found = true
    }
  }
  assert_true(found)
  let job : DrawingProjection = { mode: "boundary", views: [], sampled: 0, }
  ignore(job.lines("assembly-plan", proof.objects, proof.bodies, [], top_view))
  assert_eq(job.views[0], views[1])
  assert_true(proof.svg(2).unwrap().contains("TRIMMED BOUNDARIES"))
  assert_true(proof.pdf().contains("Orthographic views"))
  assert_true(proof.dxf(2).unwrap().contains("DASHED"))
}

///|
test "raising the weighted crown adds oblique folds while keeping the exact front curve" {
  let raw = @json.parse(
    @fs.read_file_to_string("fixtures/kernel/oblique.drawings.json"),
  )
  guard raw is Object(plan) else { fail("Missing drawing") }
  plan["schema"] = "vectie.moonmold.drawing-plan.v5"
  plan["tolerances"] = []
  plan["visibility"] = "auto"
  let proof = drawing_review(raw)
  guard proof.report
    is Some({ "visibility": { "views": Array(views), .. }, .. }) else {
    fail("No report")
  }
  guard views[0] is { "method": "boundary", "intervals": Array(initial), .. } else {
    fail("Shallow crown needs no interior contour")
  }
  assert_false(initial.any(s => s is { "face": _, .. }))
  guard views[2]
    is { "view": "front", "method": "boundary", "intervals": Array(spans), .. } else {
    fail("Missing front view")
  }
  assert_true(
    spans.any(s => s is { "hidden": false, "contour": ["Rational", ..], .. }),
  )
  let folded = drawing_review(
    @json.parse(@fs.read_file_to_string("fixtures/kernel/fold.drawings.json")),
  )
  guard folded.report
    is Some(
      {
        "visibility": {
          "sampled_views": 0,
          "views": [{ "method": "boundary", "intervals": Array(rows), .. }, ..],
          ..
        },
        ..
      },
    ) else {
    fail("Missing folded view")
  }
  for hidden in [false, true] {
    assert_true(
      rows.any(row => {
        row is { "contour": ["Trace", _], "hidden": value, .. } &&
        value == Json(hidden)
      }),
    )
  }
  // Independently invert x=(6u+4u²)/W. A forward ray blocks the
  // point if it passes under the roof before leaving the XY rectangle.
  fn roof(x : Double, y : Double) -> Double {
    let k = 6.0 + 0.8 * x
    let u = 2.0 * x / (k + (k * k + 4 * x * (4 - 0.8 * x)).sqrt())
    let v0 = y / 8
    let w = 1.0 - 0.8 * u * (1 - u)
    2 + 36 * u * (1 - u) * v0 * (1 - v0) / w
  }
  for row in rows {
    if row
      is {
        "contour": c,
        "hidden": hidden,
        "start": Number(a, ..),
        "end": Number(b, ..),
        ..
      } {
      let curve : @brep.Curve = @json.from_json(c)
      let p = curve.at((a + b) / 2)
      assert_true((p.z - roof(p.x, p.y)).abs() < 1.0e-8)
      let h = 0.00001
      let slope = (roof(p.x + h, p.y - h) - roof(p.x - h, p.y + h)) / (2 * h)
      assert_true((slope - 1).abs() < 1.0e-7)
      let mut tallest = 0.0
      for i in 1..<=2048 {
        let t = p.y.min(10 - p.x) * i.to_double() / 2048
        tallest = tallest.max(roof(p.x + t, p.y - t) - p.z - t)
      }
      assert_eq(hidden, Json(tallest > 1.0e-8))
    }
  }
  // At x=0 the eye is tangent where 6v(1-v)=1.
  for sign in [-1.0, 1] {
    let expected = 4.0 * (1 + sign / 3.0.sqrt())
    assert_true(
      rows.any(row => {
        row
        is {
          "face": _,
          "from_mm": { "x": Number(x, ..), "y": Number(y, ..), .. },
          ..
        } &&
        x.abs() < 1.0e-8 &&
        (y - expected).abs() < 1.0e-8
      }),
    )
  }
}

///|
test "unresolved visibility falls back for the entire view and strict mode refuses" {
  let proof = drawing_review(
    @json.parse(@fs.read_file_to_string("fixtures/kernel/fold.drawings.json")),
  )
  let meshes = proof.bodies.map(body => body.display())
  let job : DrawingProjection = { mode: "auto", views: [], sampled: 0, }
  let strict : DrawingProjection = { mode: "boundary", views: [], sampled: 0, }
  fn degenerate(q : Vec) {
    v(q.x, q.y, 0)
  }
  ignore(job.lines("bad", proof.objects, proof.bodies, meshes, degenerate))
  assert_eq(job.sampled, 1)
  assert_true(
    job.views[0]
    is { "method": "display", "reason": "Invalid view direction", .. },
  )
  let refused = try {
    ignore(strict.lines("bad", proof.objects, proof.bodies, meshes, degenerate))
    false
  } catch {
    _ => true
  }
  assert_true(refused && strict.views.is_empty())
}

///|
test "hidden curves keep the dash phase across short chords" {
  let sheet : Sheet = { lines: [], labels: [], }
  let frame : Viewport = { x: 0, y: 0, u: 0, w: 0, scale: 1, }
  let lines = Array::makei(64, i => {
    let t = i.to_double() / 10
    ViewLine::{ a: v(t, 0, 0), b: v(t + 0.1, 0, 0), hidden: true, }
  })
  frame.paint(sheet, lines, dashed=true)
  let mut length = 0.0
  for line in sheet.lines {
    length += line.a.sub(line.b).length()
  }
  assert_true((length - 4).abs() < 1.0e-9)
}

///|
test "a non-isoparametric silhouette stops on both sides of an opening" {
  let sheet = drawing_review(
    @json.parse(@fs.read_file_to_string("fixtures/kernel/port.drawings.json")),
  )
  guard sheet.report
    is Some(
      {
        "visibility": {
          "sampled_views": 0,
          "views": [
            { "intervals": Array(rows), .. },
            _,
            { "intervals": Array(front), .. },
            _,
          ],
          ..
        },
        ..
      },
    ) else {
    fail("Missing trimmed boundary views")
  }
  for (view, cy, r) in [(rows, 6.844444444444445, 0.5), (front, 4.0, 1.0)] {
    let stops = []
    for row in view {
      if row
        is {
          "contour": c,
          "hidden": hidden,
          "start": Number(a, ..),
          "end": Number(b, ..),
          ..
        } &&
        c is (["Trace", ..] | ["Rational", ..]) {
        let curve : @brep.Curve = @json.from_json(c)
        for i in 0..<=32 {
          let p = curve.at(a + (b - a) * i.to_double() / 32)
          let dx = p.x - 5
          let dy = p.y - cy
          let gap = (dx * dx + dy * dy).sqrt() - r
          assert_true(gap > -1.0e-7)
          if gap.abs() < 1.0e-7 {
            assert_true(i == 0 || i == 32)
            assert_eq(hidden, Json(false))
            stops.push(dx)
          }
        }
      }
    }
    assert_eq(stops.length(), 2)
    assert_true(stops[0] * stops[1] < 0)
  }
}

///|
test "the adjacent bowl cannot hide the maximum of the intersected dome" {
  let scene : Scene = @json.from_json(
    @json.parse(
      @fs.read_file_to_string("fixtures/kernel/recut-bore.scene.json"),
    ),
  )
  let body = boundary_for(scene.objects[0].shape)
  // The common volume is everywhere below the dome. For fixed X
  // the dome reaches its maximum at y=4+3(x-5)/16. Its retained
  // front silhouette cannot be hidden, even next to the bowl rim.
  let mut left = false
  let mut right = false
  for span in @brep.visibility([body], v(0, -1, 0)) {
    if span.face is Some(_) && span.curve is Trace(_) {
      let p = span.curve.at((span.start + span.end) / 2)
      let x = p.x - 5
      if (p.y - 4 - 3 * x / 16).abs() < 1.0e-7 {
        assert_true((p.z - 6 + 0.03859375 * x * x).abs() < 1.0e-7)
        assert_false(span.hidden)
        left = left || x < 0
        right = right || x > 0
      }
    }
  }
  assert_true(left && right)
}

///|
test "a strict shared plane preserves analytic area, holes and empty parts" {
  guard @json.parse(
      @fs.read_file_to_string("fixtures/kernel/boundary.drawings.json"),
    )
    is Object(plan) else {
    fail("Missing drawing")
  }
  fn rejected() {
    try {
      ignore(drawing_review(Json::object(plan)))
      false
    } catch {
      _ => true
    }
  }
  plan["section_method"] = "boundary"
  assert_true(rejected())
  plan["schema"] = "vectie.moonmold.drawing-plan.v6"
  plan["section_normal"] = Json(v(0, 0, 1))
  plan["section_offset_mm"] = 1
  let checked = drawing_review(Json::object(plan))
  guard checked.report
    is Some(
      {
        "schema": "vectie.moonmold.drawings.v5",
        "sections": { "sampled_parts": 0, .. },
        "assembly_section": { "cut": ["panel"], "missed": ["rail"], .. },
        "parts": [
          {
            "section": {
              "method": "boundary",
              "area_mm2": Number(area, ..),
              "loops": [_, _],
              ..
            },
            ..
          },
          {
            "section": {
              "method": "boundary",
              "area_mm2": 0,
              "loops": [],
              "intersects": false,
              ..
            },
            ..
          },
        ],
        ..
      },
    ) else {
    fail("Unexpected cut or missing section evidence")
  }
  assert_true((area - (120.0 - 4 * @math.PI)).abs() < 1.0e-8)
  assert_true(checked.pdf().contains("Boundary sections"))
  plan["section_offset_mm"] = 0
  guard drawing_review(Json::object(plan)).report
    is Some(
      {
        "sections": { "sampled_parts": 0, .. },
        "parts": [
          {
            "section": {
              "method": "boundary",
              "area_mm2": Number(bottom, ..),
              "loops": [_, _],
              ..
            },
            ..
          },
          _,
        ],
        ..
      },
    ) else {
    fail("Missing bottom face")
  }
  assert_true((bottom - area).abs() < 1.0e-8)
  guard @json.parse(
      @fs.read_file_to_string("fixtures/kernel/spur-cut.drawings.json"),
    )
    is { "scene": scene, .. } else {
    fail("Missing touching branches")
  }
  plan["scene"] = scene
  for (height, count) in [(2.0, 2), (2.1, 3)] {
    plan["section_offset_mm"] = Json(height)
    guard drawing_review(Json::object(plan)).report
      is Some(
        {
          "sections": { "sampled_parts": 0, .. },
          "parts": [
            {
              "section": { "method": "boundary", "loops": Array(rings), .. },
              ..
            },
            _,
          ],
          ..
        },
      ) else {
      fail("Lost returning section")
    }
    assert_eq(rings.length(), count)
  }
  // At the transverse minimum there are two isolated quartic contacts.
  plan["section_offset_mm"] = Json(2.0 - 1.0 / (54 * 0.6 * 0.6))
  guard drawing_review(Json::object(plan)).report
    is Some(
      {
        "sections": { "sampled_parts": 0, .. },
        "parts": [
          {
            "section": {
              "loops": [_],
              "contacts": [_, _],
              "area_mm2": Number(area, ..),
              ..
            },
            ..
          },
          _,
        ],
        ..
      },
    ) else {
    fail("Missing quartic minima")
  }
  assert_true((area - 52.0569988).abs() < 2.0e-7)
  // A near miss inside the guard interval still requires explicit fallback.
  plan["section_offset_mm"] = Json(1.948559670782093)
  assert_true(rejected())
  plan["section_method"] = "auto"
  assert_true(
    drawing_review(Json::object(plan)).report
    is Some(
      {
        "sections": { "sampled_parts": 1, .. },
        "parts": [
          { "section": { "method": "display", "reason": String(_), .. }, .. },
          _,
        ],
        ..
      },
    ),
  )
  plan["section_method"] = "guess"
  assert_true(rejected())
  plan.remove("section_method")
  assert_true(rejected())
}

///|
test "paper chords track curved spans even on a short knot interval" {
  let arc = @nurbs.curve(@nurbs.bezier(2), [
    { point: v(1, 0, 0), weight: 1, },
    { point: v(1, 1, 0), weight: 0.5.sqrt(), },
    { point: v(0, 1, 0), weight: 1, },
  ])
  let knots = [0.0, 0, 0, 0.0001, 0.0001, 1, 1, 1]
  let poles = arc.poles.copy()
  poles.push({ point: v(-0.5, 1, 0), weight: 1, })
  poles.push({ point: v(-1, 1, 0), weight: 1, })
  let net = @nurbs.curve(@nurbs.basis(2, knots), poles)
  for (a, b) in [(0.0, 1.0), (1.0, 0.0)] {
    let points = section_chords(net, a, b)
    assert_true(points.contains(v(0, 1, 0)))
    assert_true(points.length() > 32 && points.length() < 512)
    let mut p = net.at(a).point
    for q in points {
      if p.x >= 0 && q.x >= 0 {
        let mid = p.add(q).scale(0.5)
        assert_true((mid.length() - 1).abs() < 0.0001)
      }
      p = q
    }
    if p.sub(net.at(b).point).length() > 1.0e-12 {
      fail("Wrong end")
    }
  }
}
