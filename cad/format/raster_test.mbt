///|
test "occlusion and clipping keep pixel and triangle owner together" {
  let r = @format.Raster::new(32, 24, 0)
  for k in [1, 3, 2] {
    let z = k.to_double()
    r.triangle(
      @solid.v(-1, 0, z),
      @solid.v(28, 0, z),
      @solid.v(0, 15, z),
      k,
      owner=k,
    )
  }
  assert_eq(r.owners[35], 3)
  assert_eq(r.colors[35], 3)
  assert_eq(r.owners[31], -1)
  assert_eq(r.png()[0], b'\x89')
}
