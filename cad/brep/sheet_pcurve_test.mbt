///|
// The cubic crosses the u knot. The middle weight of each row
// varies independently and both ends have their own weight scale.
test "recover a weighted cubic across knot cells including a reverse use" {
  let u = @nurbs.basis(2, [0, 0, 0, 0.43, 1, 1, 1])
  let rows = Array::makei(4, i => {
    Array::makei(3, j => {
      let x = i.to_double()
      let y = j.to_double()
      @nurbs.Pole::{
        point: @solid.v(x * 4, y * 5, x * y * 0.27),
        weight: 1.0 + x * y / 20,
      }
    })
  })
  let s = @nurbs.surface(u, @nurbs.bezier(2), rows)
  let outer = polygon_uv("outline", true, [
    (0.1, 0.3),
    (0.9, 0.3),
    (0.9, 0.9),
    (0.1, 0.9),
  ])
  let uv = @nurbs.curve(@nurbs.bezier(3), [
    { point: @solid.v(0.1, 0.3, 0), weight: 0.8, },
    { point: @solid.v(0.28, 0.08, 0), weight: 0.61, },
    { point: @solid.v(0.66, 0.18, 0), weight: 1.34, },
    { point: @solid.v(0.9, 0.3, 0), weight: 1.1, },
  ])
  outer.edges[0] = uv
  let face = @brep.Sheet::Bound(Net(s), [outer]).face()
  let edge = face.wires[0][0]
  for backwards in [false, true] {
    let c = if backwards { edge.reverse() } else { edge }
    guard c.sheet_pcurve(s) is Some(path) else { fail("missing cubic") }
    assert_eq(path.basis.degree, 3)
    assert_eq(path.basis.breaks().length(), 3)
    for i in 0..<=19 {
      let t = i.to_double() / 19
      let expected = uv.at(if backwards { 1 - t } else { t }).point
      assert_true(path.at(t).point.sub(expected).length() < 1.0e-9)
    }
    let poles = path.poles.copy()
    poles[2] = { ..poles[2], weight: poles[2].weight * 1.001, }
    assert_false(c.matches_pcurve(s, @nurbs.curve(path.basis, poles)))
  }
}

///|
test "rounding near a chart rim still requires agreement along the entire lifted edge" {
  let s = @nurbs.surface(
    @nurbs.bezier(1),
    @nurbs.bezier(1),
    [0.0, 1].map(u => {
      [0.0, 1].map(t => { point: @solid.v(u, t, 0), weight: 1, })
    }),
  )
  let line = @brep.Curve::Line(@solid.v(1, 0, 0), @solid.v(1, 1, 0))
  fn path(dx : Double) -> @nurbs.Curve raise {
    @nurbs.curve(
      @nurbs.bezier(3),
      [0.0, dx, dx, 0].mapi((i, d) => {
        point: @solid.v(1 + d, i.to_double() / 3, 0),
        weight: 1,
      }),
    )
  }
  assert_true(line.matches_pcurve(s, path(4.0e-12)))
  assert_false(line.matches_pcurve(s, path(4.0e-11)))
  assert_false(line.matches_pcurve(s, path(-0.00001)))
}
