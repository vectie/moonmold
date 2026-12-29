///|
test "open both ends, revise the path and thickness, then restore the edited stock" {
  let d = Desk::open(sample())
  revision(
    d, "action=newsweep&profile=ellipse&count=2&width=10&depth=10&height=24&top=100&shift=0&twist=0",
  )
  let pi = 3.141592653589793
  round_trip_volume(d, 600 * pi)
  assert_true(d.page(None).contains("Open both ends"))
  revision(d, "action=sleeve&wall=1&tolerance=0.001")
  round_trip_volume(d, 216 * pi)
  let stock = d.model.source
  let revision_id = d.version
  for change in ["wall=5&tolerance=0.01", "wall=1&tolerance=1"] {
    assert_true(
      try {
        revision(d, "action=sleeve&" + change)
        false
      } catch {
        _ => true
      },
    )
    assert_true(revision_id == d.version && stock == d.model.source)
  }
  revision(d, "action=sleeve&wall=-1&tolerance=0.001")
  round_trip_volume(d, 264 * pi)
  revision(d, "action=branch&branch=1")
  revision(d, "action=select&index=2")
  revision(d, "action=point&px=5&py=5&pz=30&weight=1")
  round_trip_volume(d, 330 * pi)
  revision(d, "action=solid")
  round_trip_volume(d, 750 * pi)
  revision(d, "action=undo")
  round_trip_volume(d, 330 * pi)
}

///|
test "restore an existing hollow grip and reapply its end references" {
  let d = Desk::open(
    read_source(@fs.read_file_to_string("fixtures/kernel/sleeve.scene.json")),
  )
  let v = d.model.parts[0].volume
  let before = d.model.source
  revision(d, "action=solid")
  assert_true(d.model.parts[0].volume > v)
  revision(d, "action=sleeve&wall=1.5&tolerance=0.01")
  assert_eq(d.model.source, before)
  round_trip_volume(d, v)
}
