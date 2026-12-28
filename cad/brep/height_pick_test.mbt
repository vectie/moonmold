///|
test "a height suggestion keeps XY and never chooses a hole or an edge" {
  let basis = @nurbs.bezier(1)
  fn pad(h : Double) -> @brep.Part raise {
    @brep.spline_pad(
      "lid",
      @nurbs.surface(
        basis,
        basis,
        [0.0, 10].map(x => {
          [0.0, 8].map(y => {
            point: @solid.v(x, y, h + 0.01 * x * y),
            weight: 1,
          })
        }),
      ),
    )
  }
  let original = pad(5).body()
  let index = original.faces.search_by(f => f.surface is Spline(_)).unwrap()
  fn key(x : Double) -> @brep.Reference raise {
    original.bind("left", Face, index, hint=@solid.v(x, 4, 5 + 0.04 * x))
  }
  let tool = @brep.frustum("bore", 1, 1, 12).transform(
    @solid.translation(@solid.v(5, 4, -1)),
  )
  let revised = pad(6).combine(tool, Cut).body()
  let kept = key(2)
  guard revised.face_at_xy("left", kept) is Some((i, p)) else {
    fail("Lost face")
  }
  assert_true(p.sub(@solid.v(2, 4, 6.08)).length() < 1.0e-9)
  let confirmed = revised.bind("left", Face, i, hint=p)
  assert_eq(revised.locate("left", confirmed), i)
  assert_true(revised.face_at_xy("right", kept) is None)
  assert_true(revised.face_at_xy("left", key(5)) is None)
  assert_true(revised.face_at_xy("left", key(6)) is None)
  assert_true(revised.face_at_xy("left", kept.plain()) is None)
}
