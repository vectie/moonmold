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
  let rail = Form::Sweep(corners, [@solid.v(0, 0, 0), @solid.v(0, 0, 5)])
  for
    (form, site) in [
      (rail, "plate"),
      (Move(@solid.v(1, 2, 3), rail), "plate/move"),
    ] {
    let p = Program::new()
    let k = p.lower(form, "plate", 0)
    let review = p.run([k], None).surface(0, "plate")
    guard review.engineering is Err(why) else {
      fail("A sampled sweep cannot be exchanged as analytic")
    }
    assert_eq(why, site + ": No analytic support for this operation")
    let error = try {
      ignore(p.boundaries([k]))
      ""
    } catch {
      err => detail(err)
    }
    assert_eq(error, why)
  }
}
