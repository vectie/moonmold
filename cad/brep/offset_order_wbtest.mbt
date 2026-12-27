///|
test "mixed seams require a determinate nesting of unions and intersections" {
  let edges : Map[(Int32, Int32), Bool] = Map([])
  edges[(0, 1)] = true
  edges[(1, 2)] = false
  assert_true(
    try {
      ignore(mixed_order(3, edges))
      false
    } catch {
      _ => true
    },
  )
  // A path of three union edges on four vertices has no pair
  // that can be reduced first. The remaining edges are intersections.
  edges[(0, 2)] = true
  edges[(2, 3)] = true
  edges[(0, 3)] = false
  edges[(1, 3)] = false
  assert_true(
    try {
      ignore(mixed_order(4, edges))
      false
    } catch {
      _ => true
    },
  )
  // Two unions followed by a single intersection.
  edges[(0, 2)] = false
  guard mixed_order(4, edges)
    is Mixed(Join(false, Join(true, _, _), Join(true, _, _)), _) else {
    fail("Wrong seam order")
  }
}
