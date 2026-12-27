///|
fn boundary_for(shape : Form) -> @brep.Body raise {
  let p = Program::new()
  let root = p.lower(shape, "plate", 0)
  p.boundaries([root])[0]
}

///|
test "analytic through bore shares each edge twice and ignores tessellation density" {
  let shape = drill(4, 50)
  let body = boundary_for(shape)
  assert_eq(body.bounds().0.x, 50.0)
  assert_true(
    (body.properties().volume_mm3 - (7200.0 - 24.0 * @math.PI)).abs() < 1.0e-8,
  )
  let part : Component = {
    shape,
    id: "plate",
    material: "steel",
    rgb: 1,
    presentation_only: false,
  }
  let step = encode_step([part], [body])
  let coarse = boundary_for(
    Move(
      @solid.v(50, 0, 0),
      Cut(Box(40, 30, 6), [Move(@solid.v(10, 10, -1), Cylinder(4, 4, 8, 3))]),
    ),
  )
  assert_eq(encode_step([part], [coarse]), step)
  let mut edges = 0
  for row in step.split("\n") {
    if row.split_once("=EDGE_CURVE") is Some((id, _)) {
      edges += 1
      for sense in [".T.", ".F."] {
        let needle = "ORIENTED_EDGE('',*,*," + id.to_owned() + "," + sense + ")"
        assert_eq(step.split(needle).count(), 2)
      }
    }
  }
  assert_eq(edges, 18)
  assert_true(step.contains("CYLINDRICAL_SURFACE"))
  assert_true(drawing(body, "plate").contains("Ø4   X 60   Y 10"))
  let ring = boundary_for(Cut(Cylinder(12, 12, 6, 32), [Cylinder(4, 4, 6, 32)]))
  assert_true((ring.properties().volume_mm3 - 192.0 * @math.PI).abs() < 1.0e-8)
}

///|
test "rectangular profile, blind bores, coincident tools and invalid loft trim" {
  let pts = [
    @solid.v(1, 2, 0),
    @solid.v(61, 2, 0),
    @solid.v(61, 32, 0),
    @solid.v(1, 32, 0),
  ]
  let top = pts.map(p => p.add(@solid.v(0, 0, 8)))
  let body = boundary_for(Loft(pts, top))
  assert_true((body.properties().volume_mm3 - 14400).abs() < 1.0e-7)
  assert_eq(body.bounds().0.y, 2.0)
  let stock : Form = Box(12, 12, 3)
  let tool : Form = Move(@solid.v(5, 5, 0), Cylinder(3, 3, 3, 32))
  for
    shape in [
      Cut(stock, [tool, tool]),
      Cut(stock, [Cylinder(3, 3, 5, 64)]),
      Cut(stock, [Move(@solid.v(6, 6, 1), Cylinder(4, 4, 4, 32))]),
      Cylinder(5, 6, 3, 32),
      Join([stock, stock]),
    ] {
    let b = boundary_for(shape)
    b.validate()
  }
  assert_true(
    try {
      ignore(boundary_for(Loft(pts, top.rev())))
      false
    } catch {
      err => err.to_string().contains("plate")
    },
  )
}

///|
test "centered rounded stock and four driven holes share the sketch datum" {
  let stock : Form = Move(@solid.v(50, 30, 0), Rounded(100, 60, 5, 4, 32))
  let holes = []
  for x in [5.0, 95] {
    for y in [5.0, 55] {
      holes.push(Form::Move(@solid.v(x, y, -1), Cylinder(3.2, 3.2, 7, 32)))
    }
  }
  let b = boundary_for(Cut(stock, holes))
  let (low, high) = b.bounds()
  assert_true(
    low.length() < 1.0e-7 && high.sub(@solid.v(100, 60, 5)).length() < 1.0e-7,
  )
  let m = b.properties()
  assert_true(m.centroid_mm.sub(@solid.v(50, 30, 2.5)).length() < 1.0e-7)
  assert_true(
    (m.volume_mm3 - (6000 - 16 * (4 - @math.PI) - 4 * @math.PI * 1.6 * 1.6) * 5).abs() <
    1.0e-7,
  )
}

///|
test "a polygon review reports the same failing operation as rejected exchange" {
  let corners = [
    @solid.v(0, 0, 0),
    @solid.v(2, 0, 0),
    @solid.v(2, 3, 0),
    @solid.v(0, 3, 0),
  ]
  // A miter can be locally valid and still re-enter a previous span.
  let rail = Form::Sweep(corners, [
    @solid.v(0, 0, 0),
    @solid.v(0, 0, 25),
    @solid.v(12, 0, 25),
    @solid.v(12, 0, 8),
    @solid.v(-12, 0, 8),
  ])
  for
    (form, site) in [
      (rail, "plate"),
      (Move(@solid.v(1, 2, 3), rail), "plate/move"),
    ] {
    let p = Program::new()
    let k = p.lower(form, "plate", 0)
    let review = p.run([k], None).surface(0, "plate")
    guard review.engineering is Err(why) else {
      fail("A self-intersecting sweep cannot be exchanged")
    }
    assert_eq(why, site + ": Edited boundaries intersect")
    let error = try {
      ignore(p.boundaries([k]))
      ""
    } catch {
      err => detail(err)
    }
    assert_eq(error, why)
  }
}

///|
test "a single diameter edit keeps fitted edges in review, exchange and cold replay" {
  fn cross(d : Double, n : Int32) -> Form {
    Cut(Feature("stock", Box(20, 20, 20)), [
      Move(@solid.v(10, 10, -10), Feature("axial", Cylinder(4, 4, 40, n))),
      Transform(
        @solid.translation(@solid.v(-10, 10, 10)).then(@solid.ry(90)),
        Feature("side", Cylinder(d, d, 40, n)),
      ),
    ])
  }
  let base = compiled([cross(4, 12)], None)
  let edited = compiled([cross(5, 12)], Some(base))
  let fine = compiled([cross(5, 128)], Some(edited))
  assert_true(edited.exact.reused > 0)
  assert_eq(fine.exact.executed, 0)
  let low = edited.surface(0, "cross")
  let high = fine.surface(0, "cross")
  guard low.engineering is Ok((body, _)) && high.engineering is Ok((dense, _)) else {
    fail("Edited drill lost its boundary")
  }
  assert_eq(low.volume, high.volume)
  assert_true((low.volume - 7413.26121047).abs() < 1.0e-6)
  assert_true(low.mesh.triangles.length() < high.mesh.triangles.length())
  let part : Component = {
    id: "cross",
    material: "steel",
    rgb: 1,
    presentation_only: false,
    shape: cross(5, 128),
  }
  let step = encode_step([part], [body])
  assert_true(step.contains("B_SPLINE_CURVE_WITH_KNOTS"))
  assert_eq(step, encode_step([part], [dense]))
  let cold = boundary_for(cross(5, 128))
  assert_eq(step, encode_step([part], [cold]))
  assert_true(body.history(cold, "cross").all(e => e.change == Preserved))
  let old = base.exact.boundary(0)
  assert_true(old.history(body, "cross").any(e => e.change == Modified))
}

///|
test "fitted traces cannot enter an authored profile" {
  let fake : Array[(String, @brep.Curve)] = [
    ("line", Line(@solid.v(0, 0, 0), @solid.v(0, 1, 0))),
    ("trace", Trace([])),
  ]
  for shape in [Form::Revolved(fake, 360, 32), Extrude(fake, 5)] {
    assert_true(
      try {
        ignore(boundary_for(shape))
        false
      } catch {
        _ => true
      },
    )
  }
}
