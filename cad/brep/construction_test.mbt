///|
test "construction retains each profile corner when section counts differ" {
  fn polygon(n : Int32, z : Double) -> Array[@nurbs.Curve] raise {
    let pts = Array::makei(n, i => {
      let t = 2.0 * @math.PI * i.to_double() / n.to_double()
      @solid.v(@math.cos(t), @math.sin(t), z)
    })
    pts.mapi((i, p) => {
      @nurbs.curve(@nurbs.bezier(1), [
        { point: p, weight: 1, },
        { point: pts[(i + 1) % n], weight: 1, },
      ])
    })
  }
  let a = polygon(3, 0)
  let b = polygon(4, 3)
  let body = @brep.construct("transition", Through([0, 1], [a, b], [])).body()
  body.validate()
  assert_eq(body.faces.length(), 8)
  assert_eq(body.mesh(density=12).topology().boundary_edges, 0)
  let result = Some(@brep.construct("bad", Through([0, 1], [a, b], [a[0]]))) catch {
    _ => None
  }
  assert_true(result is None)
}
