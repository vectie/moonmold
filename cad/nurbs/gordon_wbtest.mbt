///|
test "successive interior sections reuse the rational denominator of the original Gordon family" {
  fn arc(y : Double, w : Double) -> Curve raise {
    curve(bezier(2), [
      { point: v(0, y, 0), weight: 1, },
      { point: v(1, y, 1), weight: w, },
      { point: v(2, y, 0), weight: 1, },
    ])
  }
  let guides = [0.0, 2].map(x => spline([0, 1], [v(x, 0, 0), v(x, 1, 0)]))
  for w in [0.7, 1.25] {
    let ts = [0.0, 1]
    let rows = [arc(0, 0.7), arc(1, w)]
    let mut s = section_network(ts, rows, [0, 1], guides, reuse=true)
    let degree = s.v.degree
    assert_eq(degree, if w == 0.7 { 6 } else { 9 })
    for t in [0.4, 0.85, 0.68, 0.23, 0.18, 0.29, 0.34, 0.51, 0.77, 0.91] {
      let sampled = s.iso(t)
      let revised = curve(
        sampled.basis,
        sampled.poles.map(p => {
          point: v(p.point.x, p.point.y, p.point.z * 0.98),
          weight: p.weight * 1.7,
        }),
      )
      let i = ts.filter(u => u < t).length()
      ts.insert(i, t)
      rows.insert(i, revised)
      s = section_network(ts, rows, [0, 1], guides, reuse=true)
      assert_eq(s.v.degree, degree)
      for j, u in ts {
        for k in 0..<=16 {
          let v0 = k.to_double() / 16
          assert_true(
            s.at(u, v0).point.sub(rows[j].at(v0).point).length() < 1.0e-10,
          )
        }
      }
    }
  }
}

///|
test "a deliberately changed rational denominator still gets its own factor" {
  let a = curve(bezier(2), [
    { point: v(0, 0, 0), weight: 1, },
    { point: v(1, 0, 3), weight: 0.7, },
    { point: v(2, 0, 0), weight: 1, },
  ])
  let row = gordon_basis([a], [0, 1])[0]
  let poles = row.poles.copy()
  poles[3] = { ..poles[3], weight: poles[3].weight * 1.1, }
  let edited = curve(row.basis, poles)
  let result = gordon_basis([edited, a], [0, 1], reuse=true)
  assert_true(result[0].basis.degree > row.basis.degree)
  for k in 0..<=20 {
    let t = k.to_double() / 20
    assert_true(
      result[0].at(t).point.sub(edited.at(t).point).length() < 1.0e-10,
    )
    assert_true(result[1].at(t).point.sub(a.at(t).point).length() < 1.0e-10)
  }
}
