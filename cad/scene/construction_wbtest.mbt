///|
fn oval_section(z : Double, r : Double) -> Array[@nurbs.Curve] raise {
  let pts = [
    @solid.v(r, 0, z),
    @solid.v(0, r, z),
    @solid.v(-r, 0, z),
    @solid.v(0, -r, z),
  ]
  pts.mapi((i, p) => {
    let q = pts[(i + 1) % 4]
    @nurbs.curve(@nurbs.bezier(2), [
      { point: p, weight: 1, },
      { point: @solid.v(p.x + q.x, p.y + q.y, z), weight: 0.5.sqrt(), },
      { point: q, weight: 1, },
    ])
  })
}

///|
fn check_construction(form : Form) -> @brep.Body raise {
  let b = boundary_for(form)
  b.validate()
  let mesh = b.mesh(density=16)
  assert_eq(mesh.topology().orientation_errors, 0)
  let scene = decode_scene(import_step(exported([form])).stringify())
  let restored = boundary_for(scene.objects[0].shape)
  let x = b.properties()
  let y = restored.properties()
  assert_true((x.volume_mm3 - y.volume_mm3).abs() < 1.0e-6)
  assert_true((x.area_mm2 - y.area_mm2).abs() < 1.0e-6)
  assert_true(!form.polygon_sections())
  b
}

///|
test "constructed interpolating loft edits rational stations, preserves STEP and cached producers" {
  let mut prior = None
  for r in [2.0, 3.0] {
    let sections = [oval_section(0, 2), oval_section(5, r), oval_section(10, 2)]
    let form = Form::Feature(
      "grip",
      Freeform(Through([0, 0.5, 1], sections, [])),
    )
    let body = check_construction(form)
    if r == 2 {
      assert_true((body.properties().volume_mm3 - 40 * @math.PI).abs() < 1.0e-7)
    }
    for f in body.faces {
      if f.surface is Spline(s) {
        assert_true(
          (s.at(0.5, 0.4).point.sub(@solid.v(0, 0, 5)).length() - r).abs() <
          1.0e-9,
        )
      }
    }
    let live = compiled([form, Box(1, 1, 1)], prior)
    let cold = compiled([form, Box(1, 1, 1)], None)
    assert_eq(Json(live.exact.boundary(0)), Json(cold.exact.boundary(0)))
    if prior is Some(_) {
      assert_true(live.exact.reused > 0)
    }
    prior = Some(live)
  }
}

///|
test "constructed sweep with local scale, twist and nonplanar spline path" {
  let path = @nurbs.spline([0, 0.5, 1], [
    @solid.v(0, 0, 0),
    @solid.v(2, 0, 10),
    @solid.v(4, 4, 20),
  ])
  let form = Form::Freeform(
    Spine(
      [0, 1],
      [oval_section(0, 1), oval_section(0, 1.4)],
      path,
      @solid.v(1, 0, 0),
      30,
      0.01,
    ),
  )
  let b = check_construction(form)
  assert_true(b.properties().volume_mm3 > 85)
  assert_true(b.edges.any(e => e.curve is Trace(_)))
}

///|
test "constructed Gordon network on a datum and loft through spatial guides" {
  let ts = [0.0, 0.5, 1]
  fn station(t : Double, swap : Bool) -> @nurbs.Curve raise {
    @nurbs.spline(
      [0, 0.5, 1],
      [0.0, 0.5, 1].map(u => {
        let (x, y) = if swap { (u, t) } else { (t, u) }
        @solid.v(10 * x, 10 * y, 3 + x * y)
      }),
    )
  }
  let pad = Form::Freeform(
    NetworkPad(
      ts,
      ts.map(t => station(t, false)),
      ts,
      ts.map(t => station(t, true)),
    ),
  )
  assert_true(
    (check_construction(pad).properties().volume_mm3 - 325).abs() < 1.0e-7,
  )
  let box = [
    @solid.v(0, 0, 0),
    @solid.v(2, 0, 0),
    @solid.v(2, 3, 0),
    @solid.v(0, 3, 0),
  ]
  let rows = [0.0, 10].map(h => {
    box.mapi((i, p) => {
      @nurbs.curve(
        @nurbs.bezier(1),
        [p, box[(i + 1) % 4]].map(q => {
          point: q.add(@solid.v(0, 0, h)),
          weight: 1,
        }),
      )
    })
  })
  let guides = box.map(p => {
    @nurbs.spline(ts, [p, p.add(@solid.v(3, 1, 5)), p.add(@solid.v(0, 0, 10))])
  })
  let grip = Form::Freeform(Through([0, 1], rows, guides))
  let b = check_construction(grip)
  assert_true((b.properties().volume_mm3 - 60).abs() < 1.0e-7)
  assert_true((b.bounds().1.x - 5).abs() < 1.0e-7)
}
