///|
// On the half next to the sphere the normalized radius increment
// is (18x²-11x³)/7, x=2t. At the free end it is (12x-5x³)/7,
// x=2(1-t). Integrate both squared profiles independently.
fn corner_volume(w : Double, d : Double, extra~ : Double = 1) -> Double {
  fn strip(length : Double, delta : Double) {
    (length - 1) * (1 + delta * 8 / 7 + delta * delta * 764 / 1715)
  }
  w * 15 * 8 -
  2 * @math.PI * d * d -
  (1 - @math.PI / 6) -
  (1 - @math.PI / 4) * (strip(w, extra) + strip(15, 0.75) + strip(8, 0.5))
}

///|
fn corner_stock(w : Double, d : Double, y~ : Double = 7.5) -> Form {
  Cut(Feature("box", Box(w, 15, 8)), [
    Move(v(9, y, -1), Feature("hole", Cylinder(d, d, 10, 32))),
  ])
}

///|
fn corner_edges() -> Array[@brep.Reference] raise {
  let keys = boundary_for(corner_stock(24, 4)).catalog("part").edges
  [("front", "right"), ("top", "right"), ("front", "top")].map(pair => {
    let (a, b) = pair
    guard keys.filter(key => {
        key.owners.contains(["box/" + a]) && key.owners.contains(["box/" + b])
      })
      is [k] else {
      fail("missing corner")
    }
    k
  })
}

///|
test "a bored parent keeps the same round network on replay, reorder and STEP" {
  let keys = corner_edges()
  let mut prior = None
  for (w, d) in [(24.0, 4.0), (30, 6), (24, 4)] {
    let base = corner_stock(w, d)
    let first = Form::Direct("vertical", keys[0], VaryRadius(1, 1.5, 1), base)
    let pair = Form::Direct("across", keys[1], VaryRadius(1, 1.75, 1), first)
    let all = Form::Direct("along", keys[2], VaryRadius(1, 2, 1), pair)
    let warm = compiled([all], prior)
    let b = check_construction(all)
    assert_eq(Json(b), Json(warm.exact.boundary(0)))
    let v = b.properties().volume_mm3
    let expected = corner_volume(w, d)
    guard (v - expected).abs() < 1.0e-7 else {
      fail(v.to_string() + " expected " + expected.to_string())
    }
    let other = Form::Finish(
      "vertical",
      keys[0],
      RadiusLaw([(0, 1), (0.5, 1.5), (1, 1)]),
      Direct(
        "along",
        keys[2],
        VaryRadius(1, 2, 1),
        Direct("across", keys[1], VaryRadius(1, 1.75, 1), base),
      ),
    )
    let reordered = boundary_for(other)
    for key in b.catalog("part").faces {
      ignore(reordered.locate("part", key))
    }
    assert_true((reordered.properties().volume_mm3 - expected).abs() < 1.0e-7)
    prior = Some(warm)
    if w == 30 {
      ignore(check_construction(pair))
      let conflict = Form::Direct(
        "along",
        keys[2],
        VaryRadius(1, 2, 1),
        corner_stock(w, d, y=4),
      )
      assert_true((Some(boundary_for(conflict)) catch { _ => None }) is None)
    }
  }
}

///|
test "configuration rows isolate a wrong corner and a crowded bore before recovery" {
  let keys = corner_edges()
  let first = Form::Direct(
    "vertical",
    keys[0],
    VaryRadius(1, 1.5, 1),
    corner_stock(24, 4),
  )
  let pair = Form::Direct("across", keys[1], VaryRadius(1, 1.75, 1), first)
  let shape = Form::Direct("along", keys[2], VaryRadius(1, 2, 1), pair)
  let source = step_scene([
    { id: "plate", shape, material: "alloy", rgb: 1, presentation_only: false, },
  ])
  fn change(feature : String, setting : Setting) -> Override {
    { object: "plate", feature, setting, }
  }
  let large = [change("box", Width(30)), change("hole", Diameter(6))]
  let rows : Table[Scene] = {
    schema: "vectie.moonmold.configurations.v1",
    source,
    variants: [
      { id: "base", changes: [], },
      { id: "grow", changes: large, },
      {
        id: "broken",
        changes: [change("along", RadiusProfile([(0, 2), (0.5, 3), (1, 2)]))],
      },
      { id: "crowded", changes: [change("hole", Diameter(12))], },
      {
        id: "repair",
        changes: large +
        [change("along", RadiusProfile([(0, 1), (0.5, 2.5), (1, 1)]))],
      },
      { id: "undo", changes: [], },
    ],
  }
  guard configure(Json(rows).stringify())
    is {
      "rows": [
        { "ok": true, "parts": p, .. },
        {
          "ok": true,
          "parts": [{ "properties": { "volume_mm3": Number(g, ..), .. }, .. }],
          ..
        },
        { "ok": false, "error": String(wrong), .. },
        { "ok": false, "error": String(crowded), .. },
        {
          "ok": true,
          "parts": [
            { "properties": { "volume_mm3": Number(repaired, ..), .. }, .. },
          ],
          "scene": copy,
          ..
        },
        { "ok": true, "parts": restored, .. },
      ],
      ..
    } else {
    fail("unexpected round revisions")
  }
  assert_eq(p, restored)
  assert_true(wrong.contains("along") && wrong.contains("shared corner"))
  assert_true(crowded.contains("hole") && crowded.contains("along"))
  assert_true((g - corner_volume(30, 6)).abs() < 1.0e-7)
  assert_true((repaired - corner_volume(30, 6, extra=1.5)).abs() < 1.0e-7)
  let restored = decode_scene(copy.stringify())
  let body = check_construction(restored.objects[0].shape)
  assert_true((body.properties().volume_mm3 - repaired).abs() < 1.0e-8)
}

///|
test "STEP round corners follow the same angle on both incident faces" {
  let keys = corner_edges()
  let stock = corner_stock(24, 4)
  let one = Form::Direct("vertical", keys[0], VaryRadius(1, 1.5, 1), stock)
  let two = Form::Direct("across", keys[1], VaryRadius(1, 1.75, 1), one)
  let three = Form::Direct("along", keys[2], VaryRadius(1, 2.5, 1), two)
  let body = boundary_for(three)
  let mut strips = 0
  let mut caps = 0
  for edge in body.edges {
    guard edge.curve is Arc(_, _, _, _) else { continue }
    for j in edge.faces {
      match body.faces[j].surface {
        Spline(s) => {
          strips += 1
          for arc in [edge.curve, edge.curve.reverse()] {
            guard iso_pcurve(arc, s) is Some(path) else {
              fail("No angular trim")
            }
            for i in 0..<=512 {
              let t = i.to_double() / 512
              let uv = path.at(t).point
              assert_true(
                s.at(uv.x, uv.y).point.sub(arc.at(t)).length() < 2.0e-9,
              )
            }
          }
        }
        Sphere(frame, r) => {
          caps += 1
          guard wall_pcurve(edge.curve, frame, r, 0, sphere=true) is Some(path) else {
            fail("No spherical trim")
          }
          for i in 0..<=512 {
            let t = i.to_double() / 512
            let uv = path.at(t).point
            let d = r * @math.cos(uv.y)
            let p = frame.point(
              v(d * @math.cos(uv.x), d * @math.sin(uv.x), r * @math.sin(uv.y)),
            )
            assert_true(p.sub(edge.curve.at(t)).length() < 2.0e-9)
          }
        }
        _ => ()
      }
    }
  }
  assert_eq(strips, 6)
  assert_eq(caps, 3)
  let text = exported([three])
  assert_true(text.contains("SPHERICAL_SURFACE") && text.contains("CIRCLE("))
  let read = decode_scene(import_step(text).stringify())
  let volume = boundary_for(read.objects[0].shape).properties().volume_mm3
  assert_true((volume - corner_volume(24, 4, extra=1.5)).abs() < 1.0e-7)
}
