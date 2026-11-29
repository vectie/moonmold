///|
test "Recipes reject invalid dimensions, transforms and excessive depth" {
  assert_true(!@recipe.Shape::Box(-1, 2, 3).valid())
  assert_true(!@recipe.Shape::Cylinder(10, 10, 2, 2000).valid())
  let mut s = @recipe.Shape::Box(1, 2, 3)
  for _ in 0..<70 {
    s = Join([s])
  }
  assert_true(!s.valid())
}
