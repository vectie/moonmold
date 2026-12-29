///|
test "one STEP face closes in both parameters and survives exchange" {
  let text = @fs.read_file_to_string("fixtures/kernel/occt-double.step")
  let form = decode_scene(import_step(text).stringify()).objects[0].shape
  guard form is Imported([f]) && f.surface is Spline(s) else {
    fail("Expected one surface")
  }
  let reversed = Form::Imported([
    { ..f, surface: Spline(s.transpose()), positive: !f.positive, },
  ])
  let again = decode_scene(import_step(exported([form])).stringify())
  for shape in [form, reversed, again.objects[0].shape] {
    let b = boundary_for(shape)
    assert_eq(b.vertices.length(), 4)
    assert_eq(b.edges.length(), 8)
    assert_eq(b.faces.length(), 4)
    let p = b.properties()
    assert_true((p.volume_mm3 - 416 * @math.PI * @math.PI).abs() < 1.0e-7)
    assert_true((p.area_mm2 - 208 * @math.PI * @math.PI).abs() < 1.0e-7)
    assert_true(p.centroid_mm.sub(@solid.v(23, -12, 8)).length() < 1.0e-8)
  }
  for
    (id, values) in [
      (41, ["40.1", "-12.", "8."]),
      (77, ["40.1", "-12.", "8."]),
      (98, ["1.", "0.1"]),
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
      msg=id.to_string(),
    )
  }
}

///|
test "a port over both seams stays one wire in the original parameter space" {
  let input = decode_scene(
    @fs.read_file_to_string("fixtures/kernel/double-port.scene.json"),
  )
  guard input.objects[0].shape is Freeform(SheetSkin(sheet, d, tol)) &&
    sheet is Bound(turn, [port]) else {
    fail("Expected named port")
  }
  let wide = {
    ..port,
    edges: port.edges.map(edge => {
      @nurbs.curve(
        edge.basis,
        edge.poles.map(p => {
          ..p,
          point: @solid.v(1 + (p.point.x - 1) * 6, p.point.y, 0),
        }),
      )
    }),
  }
  for spec in [sheet, Swap(sheet), Bound(turn, [wide])] {
    let s = if spec is Swap(_) {
      turn.build().transpose()
    } else {
      turn.build()
    }
    let charts = spec.charts()
    assert_eq(charts.length(), 4)
    assert_eq(charts.filter(t => t.wires.length() == 2).length(), 1)
    for chart in charts {
      guard chart.axis == 3 && chart.window is Some((x, y, w, h)) else {
        fail("Missing UV placement")
      }
      for u in [0.0, 0.13, 0.49, 0.8, 1.0] {
        for v in [0.0, 0.38, 0.54, 0.91, 1.0] {
          let a = x + w * u
          let b = y + h * v
          let p = s.at(a - a.floor(), b - b.floor()).point
          assert_true(chart.support.at(u, v).point.sub(p).length() < 1.0e-9)
        }
      }
    }
  }
  let duplicate = {
    ..port,
    name: "alias",
    edges: port.edges.map(edge => {
      @nurbs.curve(
        edge.basis,
        edge.poles.map(p => { ..p, point: p.point.add(@solid.v(-1, 1, 0)), }),
      )
    }),
  }
  assert_true(
    try {
      @brep.Sheet::Bound(turn, [port, duplicate]).check_trims()
      false
    } catch {
      _ => true
    },
  )
  let open = boundary_for(input.objects[0].shape)
  assert_eq(open.faces.length(), 12)
  assert_eq(open.shells.length(), 1)
  let closed = boundary_for(Freeform(SheetSkin(Restore(sheet, "port"), d, tol)))
  assert_eq(closed.faces.length(), 8)
  assert_eq(closed.shells.length(), 2)
  assert_true(open.properties().volume_mm3 < closed.properties().volume_mm3)
}
