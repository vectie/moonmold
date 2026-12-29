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
  let source = @brep.Construction::Through([0, 1], [a, b], [])
  let refined = source.insert_section(0.375)
  guard refined is Through([0, 0.375, 1], rows, []) else {
    fail("Missing intermediate contour")
  }
  assert_true(rows.all(row => row.length() == 6))
  let after = @brep.construct("transition", refined).body()
  after.validate()
  assert_true(
    (after.properties().volume_mm3 - body.properties().volume_mm3).abs() <
    1.0e-8,
  )
  let duplicate = Some(refined.insert_section(0.375)) catch { _ => None }
  assert_true(duplicate is None)
  let result = Some(@brep.construct("bad", Through([0, 1], [a, b], [a[0]]))) catch {
    _ => None
  }
  assert_true(result is None)
}

///|
test "a changing section follows a rational arc at the authored parameter after knot insertion" {
  let path = @nurbs.curve(@nurbs.bezier(2), [
    { point: @solid.v(0, 0, 0), weight: 1, },
    { point: @solid.v(0, 0, 20), weight: 0.5.sqrt(), },
    { point: @solid.v(20, 0, 20), weight: 1, },
  ]).insert(0.36)
  let rows = [1.0, 2].map(r => {
    let points = [
      @solid.v(-r, -r, 0),
      @solid.v(r, -r, 0),
      @solid.v(r, r, 0),
      @solid.v(-r, r, 0),
    ]
    points.mapi((i, p) => {
      @nurbs.curve(@nurbs.bezier(1), [
        { point: p, weight: 1, },
        { point: points[(i + 1) % 4], weight: 1, },
      ])
    })
  })
  let input = @brep.Construction::Spine(
    [0, 1],
    rows,
    path,
    @solid.v(1, 0, 0),
    0,
    0.02,
  )
  for c in [input, input.insert_section(0.25)] {
    let wall = c.section_walls()[0]
    for i in 0..<=32 {
      let t = i.to_double() / 32
      let origin = path.at(t).point
      let radial = origin.sub(@solid.v(20, 0, 0)).scale(1.0 / 20)
      for v in [0.0, 0.325, 1.0] {
        let p = origin
          .add(radial.scale((1 + t) * (1 - 2 * v)))
          .add(@solid.v(0, -1 - t, 0))
        assert_true(wall.at(t, v).point.sub(p).length() < 1.0e-9)
      }
    }
  }
}
