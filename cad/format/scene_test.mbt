///|
test "Depth wins independently of object submission order" {
  let front = @solid.box(10, 10, 1).mesh()
  let rear = front.transform(@solid.translation(@solid.v(0, 0, -2)))
  let a = [(front, 0x0011ff), (rear, 0x119955)]
  let eye = @solid.v(0, 0, 1)
  let up = @solid.v(0, 1, 0)
  let image = @format.scene_png(a, 96, 64, eye, up)
  assert_eq(image, @format.scene_png(a.rev(), 96, 64, eye, up))
  assert_true(image != @format.scene_png(a, 96, 64, eye.scale(-1), up))
  assert_eq(image[19].to_int(), 96)
  assert_eq(image[23].to_int(), 64)
  let invalid = Some(@format.scene_png(a, 96, 64, eye, eye)) catch { _ => None }
  assert_true(invalid is None)
}
