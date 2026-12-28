///|
// Along v = 1/2 - u + u² the degree-m Bernstein controls of
// (v-h)^m are (-h)^(m-j) (1-h)^j. Elevate in u by multiplication.
fn bent_station(m : Int32, z : Double) -> @nurbs.Surface raise {
  let rows = Array::makei(m + 1, j => {
    let mut row = [1.0]
    for i in 0..<m {
      row = bernstein_product(
        row,
        if i < j {
          [0.5, 1, 0.5]
        } else {
          [-0.5, 0, -0.5]
        },
      )
    }
    row
  })
  @nurbs.surface(
    @nurbs.bezier(2 * m),
    @nurbs.bezier(m),
    Array::makei(2 * m + 1, i => {
      rows.mapi((j, row) => {
        point: v(
          5 * i.to_double() / m.to_double(),
          8 * j.to_double() / m.to_double(),
          3 + z * row[i],
        ),
        weight: 1,
      })
    }),
  )
}

///|
test "odd curved stations cut a pad and even stations do not split it" {
  for m in [2, 3, 4, 5] {
    for sign in [1.0, -1] {
      let net = bent_station(m, sign)
        .refine(along_u=true, knot=0.4)
        .refine(along_u=false, knot=0.375)
      let b = spline_pad("crown", net).body()
      for dir in [1.0, -1] {
        let cut = b.section(v(0, 0, dir), 3 * dir)
        let fraction = if m % 2 == 0 { 1.0 } else { 2.0 / 3 }
        close(
          cut_area(cut),
          80 * (if sign > 0 { fraction } else { 1.0 - fraction }),
        )
        if m % 2 == 1 {
          assert_eq(
            cut[0].edges.filter(e => e.sources.contains("crown/top")).length(),
            1,
          )
        }
      }
    }
  }
}

///|
test "one stationary seam retains both chart images and splits only odd powers" {
  for m in [2, 3, 4, 5] {
    let a = bent_station(m, 1)
    let b = bent_station(m, 0)
    for (s, t) in [(a, b), (b, a.transpose())] {
      let pair = Sheet::Net(s).divide(Net(t))
      let curves = pair.seams + pair.tangencies
      assert_eq(curves.length(), 1)
      assert_true(curves[0].edge.matches_pcurve(s, curves[0].first))
      assert_true(curves[0].edge.matches_pcurve(t, curves[0].second))
      if m % 2 == 0 {
        assert_eq(pair.first.length(), 1)
        assert_eq(pair.second.length(), 1)
        assert_true(pair.seams.is_empty())
      } else {
        let hit = sheet_intersection(s, t)
        assert_eq(hit.curves.length(), 1)
        assert_eq(pair.first.length(), 2)
        assert_eq(pair.second.length(), 2)
        assert_true(pair.tangencies.is_empty())
        let flat = if s == a { pair.second } else { pair.first }
        close(flat[0].area_mm2 + flat[1].area_mm2, 80)
        close(flat[0].area_mm2.min(flat[1].area_mm2), 80.0 / 3)
      }
    }
  }
}

///|
// A genuinely coupled cubic, with all four cubic terms present.
// Apply the shear X=x+y/4 to x³-y² in centred unit coordinates.
test "a sheared cusp follows both curved sheets across the tip" {
  let (a, b) = contact_charts([
    -0.494140625, 1.171875, -1.875, 1, 1.29296875, -0.9375, 0.75, 0, -1.1171875,
    0.1875, 0, 0, 0.015625, 0, 0, 0,
  ])
  for (s, t) in [(a, b), (b.transpose(), a)] {
    let hit = sheet_intersection(s, t)
    assert_eq(hit.curves.length(), 1)
    let pair = Sheet::Net(s).divide(Net(t))
    guard pair.seams is [seam] else { fail("Expected a shared cusp") }
    assert_true(seam.edge.matches_pcurve(s, seam.first))
    assert_true(seam.edge.matches_pcurve(t, seam.second))
    assert_eq(pair.first.length(), 2)
    assert_eq(pair.second.length(), 2)
    for i in 0..<=40 {
      let q = seam.edge.at(i.to_double() / 40)
      let y = q.y - 0.5
      let x = q.x - 0.5 + y / 4
      close(x * x * x, y * y)
      close(q.z, q.x * q.y)
    }
  }
}

///|
// x³ - (1+8x)y² vanishes on the cusp to the right and on two
// disconnected arms to the left. The denominator changes sign
// between components. Only intervals inside the square may survive.
test "a cusp with three separate arcs preserves all six wall crossings" {
  let (a, b) = contact_charts([0.625, -1.25, -1.5, 1, -3, 8, 0, 0, 3, -8, 0, 0])
  for (s, t) in [(a, b), (b, a)] {
    let hit = sheet_intersection(s, t)
    assert_eq(hit.curves.length(), 3)
    let split = Sheet::Net(s).divide(Net(t))
    assert_eq(split.seams.length(), 3)
    assert_eq(split.first.length(), 4)
    assert_eq(split.second.length(), 4)
    for e in split.seams {
      assert_true(e.edge.matches_pcurve(s, e.first))
      assert_true(e.edge.matches_pcurve(t, e.second))
      for i in 0..<=24 {
        let p = e.edge.at(i.to_double() / 24)
        let x = p.x - 0.5
        let y = p.y - 0.5
        close(x * x * x, (1 + 8 * x) * y * y)
        assert_true(x.abs() <= 0.5 + EPS && y.abs() <= 0.5 + EPS)
      }
    }
  }
}

///|
test "a perforation clips a repeated odd graph and the two p-curves replay" {
  let a = Sheet::Net(bent_station(3, 1))
  let b = Sheet::Bound(Net(bent_station(3, 0)), [band_vent("port", 0.5, 0.25)])
  let cut = a.divide(b)
  assert_eq(cut.seams.length(), 2)
  assert_eq(cut.first.length(), 1)
  assert_eq(cut.second.length(), 2)
  for p in cut.second {
    let face = Sheet::Divide(a, b, true, p.key).face()
    close(face.area_mm2, p.area_mm2)
  }
}

///|
test "a changed interior control defeats the repeated-graph identity" {
  let s = bent_station(3, 1)
  let gap = s.net.mapi((i, row) => {
    row.mapi((j, p) => {
      let delta = if i == 2 && j == 1 { 1.0e-6 } else { 0.0 }
      { ..p, point: v(0, 0, p.point.z - 3 + delta), }
    })
  })
  assert_true(repeated_graph(@nurbs.surface(s.u, s.v, gap)) is None)
}
