///|
fn sheet_example(t : Double) -> Bracket {
  {
    first: 40,
    second: 24,
    width: 20,
    thickness: t,
    radius: 4,
    k: 0.5,
    holes: [
      { id: "a", leg: 1, along: 15, across: 10, diameter: 4, },
      { id: "b", leg: 2, along: 12, across: 10, diameter: 6, },
    ],
  }
}

///|
test "workshop bracket thickness edits preserve holes and development after STEP" {
  let mut previous = None
  for t in [1.0, 2, 3] {
    let b = sheet_example(t)
    let shapes : Array[Form] = [BentSheet(b, false), BentSheet(b, true)]
    let warm = compiled(shapes, previous)
    let cold = compiled(shapes, None)
    let volume = (20.0 * (64 + (4 + t / 2) * @math.PI / 2) - 13 * @math.PI) * t
    for i, f in shapes {
      let body = warm.exact.boundary(i)
      assert_eq(Json(body), Json(cold.exact.boundary(i)))
      assert_true((body.properties().volume_mm3 - volume).abs() < 1.0e-7)
      let mesh = body.mesh(density=24)
      assert_eq(mesh.topology().boundary_edges, 0)
      let step = exported([f])
      let after = decode_scene(import_step(step).stringify())
      let restored = boundary_for(after.objects[0].shape)
      assert_true((restored.properties().volume_mm3 - volume).abs() < 1.0e-7)
      let position = if i == 0 {
        v(40 + 4 + t, 4 + t + 12, 10)
      } else {
        v(40 + b.allowance() + 12, 0, 10)
      }
      assert_true(
        restored.edges.any(e => {
          e.curve is Arc(o, x, _, _) &&
          o.sub(position).length() < 1.0e-7 &&
          (x.length() - 3).abs() < 1.0e-8
        }),
      )
    }
    previous = Some(warm)
  }
}

///|
test "workshop cut groups, flat pattern and projected dimension track edits and reopen" {
  fn bar(h : Double) -> Form {
    Feature(
      "rail",
      FrameMember({
        start: v(0, 0, 0),
        end: v(0, 0, h),
        up: v(0, 1, 0),
        width: 12,
        depth: 8,
        wall: 1,
      }),
    )
  }
  let initial = boundary_for(bar(40))
  let refs = initial.catalog("part")
  let key = initial.edges
    .search_by(e => (e.curve.at(1).z - e.curve.at(0).z).abs() > 39)
    .unwrap()
  let dim = Dimension::Length("rail-length", refs.edges[key])
  for h in [40.0, 65] {
    let forms : Array[Form] = [
      Dimensioned([dim], bar(h)),
      Move(v(30, 0, 0), bar(h)),
      bar(30),
      BentSheet(sheet_example(2), false),
    ]
    let components = forms.mapi((i, shape) => Component::{
      id: "item" + i.to_string(),
      material: "steel",
      rgb: 22,
      presentation_only: false,
      shape,
    })
    let scene : Scene = {
      schema: "vectie.moonmold.native-scene.v3",
      units: "mm",
      coordinate_frame: "z-up-right-handed",
      objects: components,
      views: [
        {
          name: "render",
          width: 640,
          height: 480,
          eye: v(1, 1, 1),
          up: v(0, 0, 1),
          hide: [],
        },
      ],
    }
    let (parts, bodies) = exchange_geometry(
      decode_scene(Json(scene).stringify()),
    )
    let d = workshop(parts, bodies)
    guard d.report
      is Some(
        {
          "cut_list": [
            { "quantity": 2, "length_mm": length, .. },
            { "quantity": 1, .. },
          ],
          "construction_release": false,
          ..
        },
      ) else {
      fail("Invalid cut list")
    }
    assert_eq(length, Json(h))
    assert_true(
      drawing(bodies[0], "item0", annotations=d.labels[0]).contains(
        "rail-length   " + dimension_text(h) + " mm",
      ),
    )
    assert_true((bodies[0].properties().volume_mm3 - 36 * h).abs() < 1.0e-7)
    let flat = decode_scene(import_step(d.patterns[0].1).stringify())
    let board = boundary_for(flat.objects[0].shape)
    assert_true(
      (board.bounds().1.x - sheet_example(2).developed()).abs() < 1.0e-7,
    )
  }
  assert_true(
    try {
      ignore(boundary_for(Dimensioned([dim], Box(10, 10, 10))))
      false
    } catch {
      _ => true
    },
  )
  let sheet = sheet_example(1)
  sheet.holes[0] = { ..sheet.holes[0], along: 39, }
  assert_true(
    try {
      ignore(boundary_for(BentSheet(sheet, true)))
      false
    } catch {
      _ => true
    },
  )
}
