///|
fn crossing_pad(
  key : String,
  rise : Double,
  curved : Bool,
  vertical : Bool,
) -> Form raise {
  let b = @nurbs.bezier(2)
  let net = [0.0, 0.5, 1].map(u => {
    [0.0, 0.5, 1].map(t => {
      let (along, across) = if vertical { (u, t) } else { (t, u) }
      let z = 4.0 +
        rise * (along - 0.5) +
        (if across == 0.5 && curved { 1.0 } else { 0.0 })
      @nurbs.Pole::{ point: @solid.v(u * 10, t * 8, z), weight: 1, }
    })
  })
  Feature(key, SplinePad(@nurbs.surface(b, b, net)))
}

///|
test "graph Boolean curved seam, planar section, volume complements and replay" {
  for vertical in [true, false] {
    for curved in [true, false] {
      let mut prior = None
      for rise in [4.0, 2.0] {
        let a = crossing_pad("left", rise, curved, vertical)
        let b = if curved {
          crossing_pad("right", -rise, true, vertical)
        } else {
          Box(10, 8, 4)
        }
        let forms : Array[Form] = [Cut(a, [b]), Common(a, b), Join([a, b])]
        let cold = compiled(forms, None)
        let live = compiled(forms, prior)
        let va = boundary_for(a).properties().volume_mm3
        let vb = boundary_for(b).properties().volume_mm3
        let cut = 80.0 * rise / (if curved { 4.0 } else { 8.0 })
        for i, form in forms {
          let expected = [cut, va - cut, vb + cut][i]
          let body = live.exact.boundary(i)
          assert_eq(Json(body), Json(cold.exact.boundary(i)))
          body.validate()
          let props = body.properties()
          assert_true((props.volume_mm3 - expected).abs() < 1.0e-7)
          let mesh = body.mesh(density=16)
          assert_eq(mesh.topology().orientation_errors, 0)
          let step = exported([form])
          let back = decode_scene(import_step(step).stringify())
          let after = boundary_for(back.objects[0].shape).properties()
          assert_true((after.area_mm2 - props.area_mm2).abs() < 1.0e-7)
          assert_true((after.volume_mm3 - expected).abs() < 1.0e-7)
          if curved {
            assert_true(
              body.edges.any(e => {
                e.curve is Bezier(_, _, _, _) &&
                e.faces.all(j => body.faces[j].surface is Spline(_))
              }),
            )
          }
        }
        prior = Some(live)
      }
    }
  }
}

///|
test "graph diagonal shared by both charts and partial walls" {
  let a = crossing_pad("x", 4, false, true)
  let b = crossing_pad("y", 4, false, false)
  for i, form in [Form::Common(a, b), Cut(a, [b]), Join([a, b])] {
    let body = boundary_for(form)
    body.validate()
    let expected = [320.0 - 160.0 / 3, 160.0 / 3, 320.0 + 160.0 / 3][i]
    assert_true((body.properties().volume_mm3 - expected).abs() < 1.0e-7)
    assert_eq(body.mesh(density=12).topology().orientation_errors, 0)
    let back = decode_scene(import_step(exported([form])).stringify())
    assert_true(
      (boundary_for(back.objects[0].shape).properties().volume_mm3 - expected).abs() <
      1.0e-7,
    )
  }
  // The tool overhangs the ramp by 2 mm. The surviving wedge above
  // z=4 is 5 mm wide and rises linearly from 0 to 2 mm.
  let wedge = boundary_for(Cut(a, [Box(12, 8, 4)]))
  wedge.validate()
  assert_true((wedge.properties().volume_mm3 - 40).abs() < 1.0e-7)
}

///|
fn dome_pad(both : Bool) -> Form raise {
  let b = @nurbs.bezier(2)
  let net = [0.0, 0.5, 1].map(x => {
    [0.0, 0.5, 1].map(y => {
      let dx = if x == 0.5 { -1.0 } else { 1.0 }
      let dy = if !both { 0.0 } else if y == 0.5 { -1.0 } else { 1.0 }
      @nurbs.Pole::{ point: @solid.v(x * 10, y * 8, 5 - dx - dy), weight: 1, }
    })
  })
  Feature("dome", SplinePad(@nurbs.surface(b, b, net)))
}

///|
test "graph internal loop trims a hole, integrates and survives STEP and replay" {
  let a = dome_pad(true)
  let mut previous = None
  for height in [4.4, 4.6] {
    let b = Form::Box(10, 8, height)
    let forms = [Form::Cut(a, [b]), Common(a, b), Join([a, b])]
    let live = compiled(forms, previous)
    let cold = compiled(forms, None)
    let cut = 10.0 * 3.141592653589793 * (5 - height) * (5 - height)
    for i, form in forms {
      let body = live.exact.boundary(i)
      assert_eq(Json(body), Json(cold.exact.boundary(i)))
      let expected = [cut, 80.0 * (5.0 - 2.0 / 3) - cut, 80.0 * height + cut][i]
      let (low, high) = body.bounds()
      assert_true((high.z - (if i == 1 { height } else { 5.0 })).abs() < 1.0e-7)
      if i == 0 {
        assert_true((low.z - height).abs() < 1.0e-7)
      }
      let props = body.properties()
      assert_true(
        (props.volume_mm3 - expected).abs() < 1.0e-6,
        msg=props.volume_mm3.to_string(),
      )
      assert_true(body.edges.any(e => e.curve is Trace(_)))
      if i != 0 {
        assert_true(body.faces.any(f => f.loops.length() == 2))
      }
      assert_eq(body.mesh(density=12).topology().boundary_edges, 0)
      let back = decode_scene(import_step(exported([form])).stringify())
      let after = boundary_for(back.objects[0].shape).properties()
      assert_true((after.volume_mm3 - expected).abs() < 1.0e-6)
      assert_true((after.area_mm2 - props.area_mm2).abs() < 1.0e-6)
    }
    previous = Some(live)
  }
}

///|
test "graph two disjoint branches split walls and floor" {
  let a = dome_pad(false)
  let b = Form::Box(10, 8, 4.75)
  for i, form in [Form::Cut(a, [b]), Common(a, b), Join([a, b])] {
    let body = boundary_for(form)
    body.validate()
    let expected = [20.0 / 3, 80.0 * (5 - 1.0 / 3) - 20.0 / 3, 380.0 + 20.0 / 3][i]
    assert_true((body.properties().volume_mm3 - expected).abs() < 1.0e-7)
    assert_eq(body.mesh(density=12).topology().boundary_edges, 0)
  }
}

///|
test "graph placed pocket and cylindrical bore on a curved roof" {
  let a = dome_pad(true)
  let volume = boundary_for(a).properties().volume_mm3
  for
    tool in [
      Form::Move(@solid.v(2, 2, 1), Box(5, 4, 6)),
      Move(@solid.v(5, 4, -1), Cylinder(3, 3, 8, 32)),
      Move(@solid.v(3.23, 2.61, -1), Cylinder(0.12, 0.12, 8, 32)),
    ] {
    let cut = boundary_for(Cut(a, [tool]))
    let common = boundary_for(Common(a, tool))
    let removed = common.properties().volume_mm3
    assert_true(removed > 0.01)
    assert_true((cut.properties().volume_mm3 + removed - volume).abs() < 1.0e-6)
    for body in [cut, common] {
      assert_eq(body.mesh(density=16).topology().boundary_edges, 0)
    }
  }
}

///|
test "graph different bases on two freeform roofs retain both p-curves" {
  let a = dome_pad(true)
  let l = @nurbs.bezier(1)
  let other = @nurbs.surface(
    l,
    l,
    [0.0, 10].map(x => {
      [0.0, 8].map(y => {
        point: @solid.v(x, y, 3.35 + x * y * 0.012),
        weight: 1,
      })
    }),
  )
  let b = Form::Feature("tilted", SplinePad(other))
  let cut = boundary_for(Cut(a, [b]))
  let common = boundary_for(Common(a, b))
  let join = boundary_for(Join([a, b]))
  let delta = cut.properties().volume_mm3
  assert_true(
    (common.properties().volume_mm3 +
    delta -
    boundary_for(a).properties().volume_mm3).abs() <
    1.0e-6,
  )
  assert_true(
    (join.properties().volume_mm3 -
    delta -
    boundary_for(b).properties().volume_mm3).abs() <
    1.0e-6,
  )
  for body in [cut, common, join] {
    assert_true(
      body.edges.any(e => {
        e.curve is Trace(_) &&
        e.faces.all(i => body.faces[i].surface is Spline(_))
      }),
    )
    assert_eq(body.mesh(density=16).topology().orientation_errors, 0)
  }
}

///|
test "graph oblique cut and subsequent trim of a freeform edge" {
  let roof = dome_pad(true)
  let slab = Form::Transform(
    @solid.translation(@solid.v(-2, -2, 5.2)).then(@solid.ry(7)),
    Box(14, 12, 5),
  )
  let cut = Form::Cut(roof, [slab])
  let common = Form::Common(roof, slab)
  let stock = boundary_for(roof).properties().volume_mm3
  let kept = boundary_for(cut)
  let removed = boundary_for(common)
  assert_true(
    (stock - kept.properties().volume_mm3 - removed.properties().volume_mm3).abs() <
    1.0e-6,
  )
  let clip = Form::Move(@solid.v(5.1, -1, -1), Box(7, 10, 9))
  let first = boundary_for(Cut(cut, [clip]))
  let second = boundary_for(Common(cut, clip))
  assert_true(
    (first.properties().volume_mm3 +
    second.properties().volume_mm3 -
    kept.properties().volume_mm3).abs() <
    1.0e-6,
  )
  for body in [first, second] {
    assert_eq(body.mesh(density=16).topology().orientation_errors, 0)
    assert_true(trim_report(body, "section") is Some(_))
  }
}

///|
test "graph tangent point cannot stand in for a regular trim" {
  let pad = dome_pad(true)
  let slab = Form::Box(10, 8, 5)
  for shape in [Form::Common(pad, slab), Common(slab, pad), Join([pad, slab])] {
    let body = boundary_for(shape)
    body.validate()
    assert_eq(body.faces.length(), 6)
    assert_true(!body.edges.any(e => e.curve is Trace(_)))
    let expected = if shape is Common(_, _) {
      80.0 * (5.0 - 2.0 / 3)
    } else {
      400.0
    }
    assert_true((body.properties().volume_mm3 - expected).abs() < 1.0e-8)
  }
  let result = compiled([Cut(slab, [pad]), Cut(pad, [slab])], None)
  for root in result.exact.roots {
    assert_true(result.exact.values[root] is Err(_))
  }
}

///|
test "graph independent tilted spline supports clip at both chart limits" {
  let a = dome_pad(true)
  let b = Form::Transform(
    @solid.translation(@solid.v(2.3, 1.1, 1.25)).then(@solid.ry(8)),
    crossing_pad("ramp", 2, true, true),
  )
  let cut = boundary_for(Cut(a, [b]))
  let common = boundary_for(Common(a, b))
  assert_true(
    (cut.properties().volume_mm3 +
    common.properties().volume_mm3 -
    boundary_for(a).properties().volume_mm3).abs() <
    1.0e-6,
  )
  assert_true(
    common.edges.any(e => {
      e.curve is Trace(_) &&
      e.faces.all(j => common.faces[j].surface is Spline(_))
    }),
  )
  assert_eq(common.mesh(density=16).topology().orientation_errors, 0)
}
