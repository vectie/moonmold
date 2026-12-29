///|
test "a closed revolution keeps its profile through editing, refinement and undo" {
  let d = Desk::open(sample())
  revision(d, "action=newring&major=13&minor=4")
  let first = d.model.source
  let expected = 416.0 * @math.PI * @math.PI
  round_trip_volume(d, expected)
  revision(d, "action=locate&u=9&v=1")
  revision(d, "action=point&px=18&py=0&pz=0&weight=1")
  guard d.surface() is Some(e) && e.grid is Path(c) else {
    fail("Lost generating circle")
  }
  assert_true(e.grid.closed_path())
  assert_eq(c.poles[0].point.x, 18.0)
  let volume = d.model.parts[0].volume
  assert_true(volume > expected)
  round_trip_volume(d, volume)
  revision(d, "action=undo")
  assert_eq(d.model.source, first)
  revision(d, "action=insert&knot=0.12")
  round_trip_volume(d, expected)
  let saved = d.model.source
  assert_true(
    try {
      revision(d, "action=newring&major=4&minor=4")
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.model.source, saved)
}
