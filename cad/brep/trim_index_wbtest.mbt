///|
test "periodic candidate search preserves endpoint contacts, padding and wire order" {
  let parts = Array::makei(256, i => {
    let t = i.to_double() / 128
    Side::{ curve: Line(v(t, 0, 0), v(t + 1.0 / 128, 1, 0)), sources: [], }
  })
  let index = TrimIndex::monotone(parts)
  for dx in [-1.0, 0.0, 1.0, 0.5 * EPS, 2 * EPS] {
    for box in index.boxes {
      let hits = []
      index.tree.candidates(box, dx, hits)
      let expected = []
      for j, b in index.boxes {
        if box.x0 + dx - b.x1 <= EPS && b.x0 - box.x1 - dx <= EPS {
          expected.push(j)
        }
      }
      assert_eq(hits, expected)
      assert_true(hits.length() <= 3)
    }
  }
  let left = TrimIndex::monotone([parts[0]])
  let right = TrimIndex::monotone([parts[128]])
  assert_false(left.touches(right, 0))
  let cross = TrimIndex::monotone([
    { curve: Line(v(1, 1, 0), v(1 + 1.0 / 128, 0, 0)), sources: [], },
  ])
  assert_true(left.touches(cross, 1))
  assert_true(cross.touches(left, -1))
}

///|
test "integrate a varying ruling normal at constant, skew and reversing limits" {
  let p = v(1, 0, 0)
  for
    (q, expected) in [
      (p, 1.0),
      (p.scale(1 + 1.0e-13), 1.0 + 5.0e-14),
      (p.scale(3), 2.0),
      (p.scale(-1), 0.5),
      (v(1, 1, 0), (2.0.sqrt() + @math.asinh(1)) / 2),
      (v(0, 0, 0), 0.5),
    ] {
    assert_true((mean_ruling_normal(p, q) - expected).abs() < 1.0e-13)
    assert_true((mean_ruling_normal(q, p) - expected).abs() < 1.0e-13)
  }
}
