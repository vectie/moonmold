///|
test "sheet run rejects overlapping reliefs and closed returns" {
  let b = channel(2)
  let notch = b.reliefs[0]
  let overlap = { ..b, reliefs: [notch, { ..notch, along: 36, }], }
  let roll = {
    ..b,
    legs: [30, 20, 30, 20, 30],
    bends: Array::make(4, b.bends[0]),
    holes: [],
    reliefs: [],
  }
  for invalid in [overlap, roll] {
    assert_true(
      try {
        ignore(boundary_for(FoldedSheet(invalid, false)))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
fn channel(t : Double) -> SheetRun {
  {
    legs: [40, 24, 18],
    width: 20,
    thickness: t,
    bends: [
      { degrees: 90, radius: 4, k: 0.5, },
      { degrees: -90, radius: 3, k: 0.5, },
    ],
    holes: [
      { id: "a", leg: 1, along: 15, across: 10, diameter: 4, },
      { id: "b", leg: 2, along: 12, across: 10, diameter: 6, },
      { id: "c", leg: 3, along: 9, across: 10, diameter: 4, },
    ],
    reliefs: [{ leg: 1, along: 37, width: 2, depth: 4, far: true, }],
  }
}

///|
test "sheet run changes thickness, develops reverse bends and reopens cuts" {
  for t in [1.0, 2] {
    let b = channel(t)
    let length = 82.0 + (7.0 + t) * @math.PI / 2
    let expected = (20.0 * length - 17.0 * @math.PI - 8) * t
    for flat in [false, true] {
      let form = Form::FoldedSheet(b, flat)
      let stock = boundary_for(form)
      let scene = decode_scene(import_step(exported([form])).stringify())
      let copy = boundary_for(scene.objects[0].shape)
      for s in [stock, copy] {
        assert_true(
          (s.properties().volume_mm3 - expected).abs() < 1.0e-6,
          msg=s.properties().volume_mm3.to_string(),
        )
        assert_eq(s.mesh().topology().boundary_edges, 0)
        let center = if flat {
          v(length - 9, 0, 10)
        } else {
          v(40 + 4 + t + 3 + 9, 4 + t + 24 + 3, 10)
        }
        assert_true(
          s.edges.any(e => {
            e.curve is Arc(o, _, _, _) && o.sub(center).length() < 1.0e-6
          }),
          msg=Json(center).stringify(),
        )
      }
    }
  }
}

///|
test "sheet run allows an open return, non-right bends and custom neutral factors" {
  for angle in [45.0, -60, 180, -180] {
    let b = {
      ..channel(2),
      legs: [34, 14],
      bends: [{ degrees: angle, radius: 3, k: 0.4, }],
      holes: [],
      reliefs: [],
    }
    for flat in [false, true] {
      let expected = (
          48.0 + (if flat { 3.8 } else { 4.0 }) * angle.abs() * @math.PI / 180
        ) *
        40
      let body = boundary_for(FoldedSheet(b, flat))
      assert_true((body.properties().volume_mm3 - expected).abs() < 1.0e-6)
    }
  }
}
