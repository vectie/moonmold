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
