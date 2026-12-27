///|
fn boundary_for(shape : Form) -> Boundary raise {
  let p = Program::new()
  let root = p.lower(shape, "plate", 0)
  p.boundaries([root])[0]
}

///|
test "analytic through bore shares each edge twice and ignores tessellation density" {
  let shape = drill(4, 50)
  let body = boundary_for(shape)
  assert_eq(body.frame.origin.x, 50.0)
  assert_true((body.volume() - (7200.0 - 24.0 * @math.PI)).abs() < 1.0e-8)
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
  assert_true(body.drawing("plate").contains("Ø4   X 10   Y 10"))
  let ring = boundary_for(Cut(Cylinder(12, 12, 6, 32), [Cylinder(4, 4, 6, 32)]))
  assert_true((ring.volume() - 192.0 * @math.PI).abs() < 1.0e-8)
}

///|
test "one rectangular section yields a solid while non-analytic requests stay explicit" {
  let pts = [
    @solid.v(1, 2, 0),
    @solid.v(61, 2, 0),
    @solid.v(61, 32, 0),
    @solid.v(1, 32, 0),
  ]
  let top = pts.map(p => p.add(@solid.v(0, 0, 8)))
  let body = boundary_for(Loft(pts, top))
  assert_eq(body.volume(), 14400.0)
  assert_eq(body.frame.origin.y, 2.0)
  let stock : Form = Box(12, 12, 3)
  let tool : Form = Move(@solid.v(5, 5, 0), Cylinder(3, 3, 3, 32))
  for
    shape in [
      Cut(stock, [tool, tool]),
      Cut(stock, [Cylinder(3, 3, 5, 64)]),
      Cut(stock, [Move(@solid.v(6, 6, 1), Cylinder(4, 4, 4, 32))]),
      Cylinder(5, 6, 3, 32),
      Loft(pts, top.rev()),
      Join([stock, stock]),
    ] {
    assert_true(
      try {
        ignore(boundary_for(shape))
        false
      } catch {
        err => err.to_string().contains("plate")
      },
    )
  }
}
