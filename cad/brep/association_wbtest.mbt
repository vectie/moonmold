///|
test "next boundary and projected wires respect through holes, blind bottoms and opposite walls" {
  let plate = block("plate", 40, 30, 10)
  let bore = frustum("bore", 4, 4, 12).transform(
    @solid.translation(v(20, 15, -1)),
  )
  let drilled = plate.combine(bore, Cut).body()
  let down = v(0, 0, -1)
  let p = v(20, 15, 10)
  assert_true(
    try {
      ignore(drilled.next_boundary(p, down))
      false
    } catch {
      _ => true
    },
  )
  let blind = plate
    .combine(bore.transform(@solid.translation(v(0, 0, 7))), Cut)
    .body()
  let (_, depth) = blind.next_boundary(p, down)
  assert_true((depth - 4).abs() < EPS)
  let (_, width) = drilled.next_boundary(v(20, 15, 5), v(3, 0, 0))
  assert_true((width - 4).abs() < EPS)
  let key = drilled.catalog("part").faces.filter(k => {
      k.owners == [["plate/top"]]
    })[0]
  for quality in [12, 48] {
    ignore(drilled.display(density=quality))
    let loops = drilled.project_face(
      "part",
      key,
      @solid.translation(v(20, 15, 0)),
    )
    assert_eq(loops.length(), 2)
    assert_eq(loops[0].length(), 4)
    assert_true(loops[1].all(e => e.1 is Arc(_, _, _, _)))
    for row in loops {
      for i, e in row {
        assert_true(near(e.1.at(1), row[(i + 1) % row.length()].1.at(0)))
      }
    }
  }
  assert_true(
    try {
      ignore(drilled.project_face("part", key, @solid.ry(90)))
      false
    } catch {
      _ => true
    },
  )
}
