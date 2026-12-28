///|
test "inspect a four-way junction before using a network pad" {
  let b = @nurbs.bezier(1)
  fn surface(k : Double) -> @nurbs.Surface raise {
    @nurbs.surface(
      b,
      b,
      [0.0, 48].map(x => {
        [0.0, 30].map(y => {
          point: @solid.v(x, y, 10 + k * (x - 24) * (y - 15)),
          weight: 1,
        })
      }),
    )
  }
  let hit = @brep.sheet_intersection(surface(0.01), surface(-0.01))
  guard hit.junctions() is [centre] else { fail("Missing junction") }
  assert_true(centre.sub(@solid.v(24, 15, 10)).length() < 1.0e-9)
  assert_eq(hit.curves.length(), 4)
  assert_true(hit.touches.is_empty())
}

///|
test "client can reuse a fitted boundary after a rigid placement" {
  let stock = @brep.frustum("tube", 2.5, 2.5, 24)
  let drill = @brep.frustum("lateral", 2, 2, 24).transform(
    @solid.translation(@solid.v(-12, 0.75, 12)).then(@solid.ry(90)),
  )
  let result = stock.combine(drill, Cut)
  let frame = @solid.translation(@solid.v(7, -3, 2)).then(@solid.rx(19))
  let body = result.body()
  let placed = result.transform(frame).body()
  placed.validate()
  assert_true(body.edges.any(e => e.curve is Trace(_)))
  let m = body.properties()
  let n = placed.properties()
  assert_true((m.volume_mm3 - n.volume_mm3).abs() < 1.0e-6)
  assert_true(frame.point(m.centroid_mm).sub(n.centroid_mm).length() < 1.0e-7)
  let tool = @brep.block("clip", 12, 12, 10).transform(
    frame.then(@solid.translation(@solid.v(-6, -6, -3))),
  )
  let final_part = result.transform(frame).combine(tool, Cut).body()
  final_part.validate()
  assert_true(
    (n.volume_mm3 - final_part.properties().volume_mm3 - 43.75 * @math.PI).abs() <
    1.0e-6,
  )
}

///|
test "a client can recover two chart coordinates along a shared spline trim" {
  let b = @nurbs.bezier(1)
  fn ramp(along_x : Bool) -> @nurbs.Surface raise {
    @nurbs.surface(
      b,
      b,
      [0.0, 1].map(x => {
        [0.0, 1].map(y => {
          let z = 1.0 + (if along_x { x } else { y })
          { point: @solid.v(x, y, z), weight: 1, }
        })
      }),
    )
  }
  let a = @brep.spline_pad("a", ramp(true))
  let c = @brep.spline_pad("b", ramp(false))
  let body = a.combine(c, Common).body()
  let mut count = 0
  for i, e in body.edges {
    if e.faces.all(j => body.faces[j].surface is Spline(_)) {
      let sample = body.trim_sample(i, 0.37)
      assert_true(sample.residual_mm < 1.0e-10)
      assert_eq(sample.uv.length(), 2)
      for p in sample.uv {
        assert_true((p.x - p.y).abs() < 1.0e-10)
      }
      count += 1
    }
  }
  assert_eq(count, 1)
}
