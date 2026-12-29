///|
fn rational_cylinder() -> Form raise {
  let scene = decode_scene(
    import_step(exported([Cylinder(10, 10, 6, 32)])).stringify(),
  )
  guard scene.objects[0].shape is Imported(faces) else {
    fail("Missing local cylinder")
  }
  fn convert(edge : @brep.Curve) -> @brep.Curve raise {
    guard edge is Arc(o, x, y, t) else { return edge }
    assert_true((t - @math.PI).abs() < 1.0e-9)
    let k = if x.cross(y).z > 0 { 0.25 } else { 0.75 }
    let b = @nurbs.basis(2, [0, 0, 0, k, k, 1, 1, 1])
    let pts = [o.add(x), o.add(x).add(y), o.add(y), o.sub(x).add(y), o.sub(x)]
    let curve = @nurbs.curve(
      b,
      pts.mapi((i, p) => {
        point: p,
        weight: if i % 2 == 0 {
          1.0
        } else {
          0.5.sqrt()
        },
      }),
    )
    Rational(curve, 0, 1)
  }
  Imported(faces.map(f => { ..f, loops: f.loops.map(w => w.map(convert)), }))
}

///|
test "rational STEP edges keep weighted spans, orientation and measured cylinder" {
  let form = rational_cylinder()
  let text = exported([form])
  assert_true(text.contains("PCURVE("))
  let damaged = read_exchange(text)
  let ids = []
  for id, rows in damaged.rows {
    if rows is [("CARTESIAN_POINT", [_, Group([_, _])])] {
      ids.push(id)
    }
  }
  assert_true(!ids.is_empty())
  for id in ids {
    damaged.rows[id] = [
      ("CARTESIAN_POINT", [Text(""), Group([Atom("999."), Atom("0.")])]),
    ]
  }
  assert_true(
    try {
      ignore(damaged.components())
      false
    } catch {
      _ => true
    },
  )
  assert_true(text.contains("RATIONAL_B_SPLINE_CURVE"))
  let scene = decode_scene(import_step(text).stringify())
  let again = decode_scene(
    import_step(exported([scene.objects[0].shape])).stringify(),
  )
  for shape in [form, scene.objects[0].shape, again.objects[0].shape] {
    let b = boundary_for(shape)
    let props = b.properties()
    assert_true(
      (props.volume_mm3 - 150 * @math.PI).abs() < 1.0e-6,
      msg=props.volume_mm3.to_string(),
    )
    assert_true((props.area_mm2 - 110 * @math.PI).abs() < 1.0e-6)
    assert_eq(b.edges.filter(e => e.curve is Rational(_, _, _)).length(), 4)
    for e in b.edges {
      if e.curve is Rational(net, _, _) {
        assert_eq(net.basis.degree, 2)
        assert_eq(net.poles.length(), 5)
        for t in [0.11, 0.25, 0.39, 0.81] {
          let v = e.curve.at(t)
          assert_true((v.x * v.x + v.y * v.y - 25).abs() < 1.0e-9)
          assert_true(v.sub(e.curve.reverse().at(1 - t)).length() < 1.0e-9)
        }
      }
    }
    assert_eq(b.mesh().topology().orientation_errors, 0)
  }
  assert_true(
    try {
      ignore(
        import_step(
          text.replace_all(
            old="RATIONAL_B_SPLINE_CURVE((1.",
            new="RATIONAL_B_SPLINE_CURVE((-1.",
          ),
        ),
      )
      false
    } catch {
      _ => true
    },
  )
}

///|
test "externally authored periodic STEP wall sews with its caps and reopens" {
  let text = @fs.read_file_to_string("fixtures/kernel/occt-periodic.step")
  let form = decode_scene(import_step(text).stringify()).objects[0].shape
  guard form is Imported(faces) && faces[0].surface is Spline(s) else {
    fail("Missing periodic wall")
  }
  let reversed = faces.copy()
  reversed[0] = {
    ..faces[0],
    surface: Spline(s.transpose()),
    positive: !faces[0].positive,
  }
  let reopened = decode_scene(import_step(exported([form])).stringify())
  for shape in [form, Imported(reversed), reopened.objects[0].shape] {
    let b = boundary_for(shape)
    assert_eq(b.faces.length(), 4)
    assert_eq(b.edges.length(), 6)
    let p = b.properties()
    assert_true((p.volume_mm3 - 931 * @math.PI).abs() < 1.0e-7)
    assert_true((p.area_mm2 - 364 * @math.PI).abs() < 1.0e-7)
    assert_true(p.centroid_mm.sub(@solid.v(23, -17.7, 15.6)).length() < 1.0e-8)
    let axis = @solid.v(0, -0.6, 0.8)
    for offset in [23.1 - 0.01, 23.1, 23.1 + 0.01] {
      guard b.section(axis, offset) is [ring] else {
        fail("Missing circular cut")
      }
      assert_true((ring.signed_area_mm2 - 49 * @math.PI).abs() < 1.0e-8)
      assert_true(
        ring.edges.length() == 2 &&
        ring.edges.all(e => e.curve is Rational(_, _, _)),
      )
    }
  }
}

///|
test "a closed STEP declaration cannot hide a broken seam or wrong UV path" {
  let text = @fs.read_file_to_string("fixtures/kernel/occt-periodic.step")
  for
    (id, values) in [
      (47, ["30.1", "-12.", "8."]),
      (32, ["30.1", "-23.4", "23.2"]),
      (87, ["6.1", "9.5"]),
      (94, ["0.1", "9.5"]),
    ] {
    let db = read_exchange(text)
    db.rows[id] = [
      ("CARTESIAN_POINT", [Text(""), Group(values.map(x => Atom(x)))]),
    ]
    assert_true(
      try {
        ignore(db.components())
        false
      } catch {
        _ => true
      },
    )
  }
}
