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
test "graph boolean refuses a diagonal crossing and a mismatched footprint" {
  let a = crossing_pad("x", 4, false, true)
  let b = crossing_pad("y", 4, false, false)
  for form in [Form::Common(a, b), Cut(a, [Box(12, 8, 4)])] {
    let live = compiled([form], None)
    assert_true(live.exact.values[live.exact.roots[0]] is Err(_))
  }
}
