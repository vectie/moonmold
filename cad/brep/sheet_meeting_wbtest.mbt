///|
test "isolated tangent point survives beside a real section and disappears under a hole" {
  // H=(x-0.8)((x-0.3)²+(y-0.6)²)
  let (left, right) = contact_charts([
    -0.36, 0.93, -1.4, 1, 0.96, -1.2, 0, 0, -0.8, 1, 0, 0,
  ])
  let a = Sheet::Net(left)
  let b = Sheet::Net(right)
  let split = a.divide(b)
  guard split.touches is [t] else { fail("Missing isolated point") }
  assert_true(near(t.point, v(0.3, 0.6, 0.18)))
  assert_eq(split.first.length(), 2)
  assert_eq(split.second.length(), 2)
  let cut = Sheet::Bound(a, [band_vent("vent", 0.3, 0.6)]).divide(b)
  assert_true(cut.touches.is_empty())
  assert_eq(cut.first.length(), 2)
}

///|
test "pure point contact keeps both complete surfaces and verifies normal orientation" {
  let (p, q) = contact_charts([0.5, -1, 1, 0, -1, 0, 0, 0, 1, 0, 0, 0])
  let d = Sheet::Net(p).divide(Net(q))
  assert_true(d.seams.is_empty())
  assert_eq(d.first.length(), 1)
  assert_eq(d.second.length(), 1)
  guard d.touches is [t] && Sheet::Net(q).divide(Net(p)).touches is [other] else {
    fail("Missing stationary point")
  }
  assert_true(near(t.point, v(0.5, 0.5, 0.25)))
  assert_true(t.normal.dot(other.normal) < -0.9999999)
}

///|
test "even and simple roots on the same pair preserve a cut and a tangent in independent charts" {
  // H=(x-0.75)(x-0.25)²
  let (p, q) = contact_charts([
    -0.046875, 0.4375, -1.25, 1, 0, 0, 0, 0, 0, 0, 0, 0,
  ])
  for (a, b) in [(p, q), (q.transpose(), p), (p, q.oriented(U1, true, true))] {
    let pair = Sheet::Net(a).divide(Net(b))
    guard pair.tangencies is [tangent] && pair.seams is [cut] else {
      fail("Expected one contact and one cut")
    }
    assert_true((tangent.edge.at(0.5).x - 0.25).abs() < EPS)
    assert_true((cut.edge.at(0.5).x - 0.75).abs() < EPS)
    assert_true(tangent.edge.matches_pcurve(a, tangent.first))
    assert_true(tangent.edge.matches_pcurve(b, tangent.second))
    assert_eq(pair.first.length(), 2)
    assert_eq(pair.second.length(), 2)
  }
}

///|
test "a curved tangent interval is clipped by the active hole with no division" {
  let (p, q) = contact_charts([0.25, -1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0])
  let sheet = Sheet::Bound(Net(p), [band_vent("window", 0.5, 0.5)])
  let other = Sheet::Net(q)
  let pair = sheet.divide(other)
  assert_eq(pair.tangencies.length(), 2)
  assert_true(pair.seams.is_empty())
  assert_true(pair.tangencies.all(e => (e.edge.at(0.5).y - 0.5).abs() > 0.05))
  let keep = Sheet::Divide(sheet, other, false, pair.first[0].key)
  assert_eq(Json(keep.face().loops), Json(sheet.face().loops))
  let gap = Sheet::Shift(other, v(0, 0, -0.001))
  assert_true(
    try {
      ignore(sheet.divide(gap))
      false
    } catch {
      _ => true
    },
  )
  let crossing = Sheet::Net(p).divide(Shift(other, v(0, 0, 0.01)))
  assert_true(crossing.tangencies.is_empty())
  assert_eq(crossing.first.length(), 3)
}

///|
test "shared surfaces report actual area including a reversed chart, an active opening and unequal windows" {
  let (a, _) = crossed_sheets(0, 0, 0)
  let full = a.divide(Swap(a))
  guard full.overlaps is [same] else { fail("Missing common area") }
  assert_true((same.area_mm2 - 4).abs() < EPS)
  let hole = Sheet::Bound(a, [band_vent("window", 0.5, 0.5)])
  let marked = hole.divide(a)
  guard marked.overlaps is [patch] else { fail("Missing holed contact") }
  assert_eq(patch.loops.length(), 2)
  assert_true((patch.area_mm2 - 3.976).abs() < EPS)
  let partial = a.divide(Shift(a, v(0.4, 0.7, 0)))
  guard partial.overlaps is [part] else { fail("Missing local contact") }
  assert_true((part.area_mm2 - 1.6 * 1.3).abs() < EPS)
  assert_eq(part.loops[0].length(), 4)
  assert_true(partial.seams.is_empty())
}

///|
test "a coincident knot span ends where the sheets diverge" {
  let u = @nurbs.basis(2, [0, 0, 0, 0.5, 0.5, 1, 1, 1])
  fn net(d : Double) -> Sheet raise {
    Net(
      @nurbs.surface(
        u,
        @nurbs.bezier(1),
        Array::makei(5, i => {
          [0.0, 1].map(y => {
            point: v(i.to_double() / 4, y, if i == 4 { d } else { 0 }),
            weight: 1,
          })
        }),
      ),
    )
  }
  let hit = net(0).divide(net(0.5))
  guard hit.overlaps is [p] else { fail("Missing coincident strip") }
  assert_true((p.area_mm2 - 0.5).abs() < EPS)
  assert_eq(hit.first.length(), 1)
  assert_eq(hit.second.length(), 1)
}

///|
// H = (v - (u² - u + 1/2))². Both surfaces bend in both directions.
test "a curved non-isoparametric line of contact follows an exact double root" {
  let gap = Net::from_power(
      Poly([0.25, -1, 2, -2, 1, -1, 2, -2, 0, 0, 1, 0, 0, 0, 0]),
      5,
    ).0
  fn chart(d : Double) -> @nurbs.Surface raise {
    @nurbs.surface(
      @nurbs.bezier(4),
      @nurbs.bezier(2),
      Array::makei(5, i => {
        gap.mapi((j, row) => {
          let u = i.to_double() / 4
          let t = j.to_double() / 2
          { point: v(u, t, u * t + d * row[i]), weight: 1, }
        })
      }),
    )
  }
  let a = chart(0.5)
  let b = chart(-0.5)
  for (s, t) in [(a, b), (b.transpose(), a), (a, b.oriented(V1, true, true))] {
    let pair = Sheet::Net(s).divide(Net(t))
    guard pair.tangencies is [line] else { fail("Missing parabolic contact") }
    assert_true(pair.seams.is_empty())
    assert_true(line.edge.matches_pcurve(s, line.first))
    assert_true(line.edge.matches_pcurve(t, line.second))
    for k in 0..<=30 {
      let p = line.edge.at(k.to_double() / 30)
      assert_true((p.y - p.x * p.x + p.x - 0.5).abs() < EPS)
      assert_true((p.z - p.x * p.y).abs() < EPS)
    }
  }
}

///|
test "two openings are combined in the coincident window before measuring the shared patch" {
  let (a, _) = crossed_sheets(0, 0, 0)
  let first = Sheet::Bound(a, [band_vent("a", 0.4, 0.4)])
  for
    (dx, shift, removed) in [
      (0.2, 0.6, 0.048),
      (0.2, 0.3, 0.024),
      (0.2, 0.33, 0.036),
      (0.8, 0.35, 0.036),
    ] {
    let second = Sheet::Bound(Shift(a, v(dx, 0, 0)), [
      band_vent("b", shift, 0.4),
    ])
    for (left, right) in [(first, second), (second, first)] {
      let hit = left.divide(right)
      guard hit.overlaps is [patch] else { fail("Expected a common window") }
      assert_true((patch.area_mm2 - ((2 - dx) * 2 - removed)).abs() < EPS)
      assert_true(hit.seams.is_empty())
    }
  }
}
