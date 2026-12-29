///|
test "curved natural rims cut off opposite ends of the same branch family" {
  let (roof, saddle) = bowed_pair(0, 0.32, -0.27)
  let a = roof.trim(0.10, 0.79, 0, 1)
  let b = saddle.trim(0.19, 0.93, 0.07, 0.92)
  let d = Sheet::Net(a).divide(Net(b))
  assert_eq(d.seams.length(), 4)
  assert_eq(d.tangencies.length(), 1)
  assert_eq(d.first.length(), 2)
  assert_eq(d.second.length(), 2)
  assert_eq(d.imprints(false).length(), 2)
  assert_eq(d.imprints(true).length(), 2)
  let undo = @solid.ry(-39)
  for s in d.seams + d.tangencies {
    assert_true(s.edge.matches_pcurve(a, s.first))
    assert_true(s.edge.matches_pcurve(b, s.second))
    for i in 0..<=16 {
      let p = undo.point(s.edge.at(i.to_double() / 16))
      let u = p.x / 10
      assert_true(u >= 0.14 && u <= 0.79000001)
      let t = p.y / 8 - 0.32 * u * (1 - u)
      close(p.z, 2 + u * t)
    }
  }
  for s in d.seams {
    let t = 0.5
    let u = s.first.at(t).point
    let w = s.second.at(t).point
    let n = a.at(u.x, u.y).normal().cross(b.at(w.x, w.y).normal())
    assert_true(s.edge.derivative(t).dot(n) > 0)
  }
  for (faces, net) in [(d.first, a), (d.second, b)] {
    close(
      faces.fold(init=0.0, (sum, p) => sum + p.area_mm2),
      Sheet::Net(net).face().area_mm2,
    )
  }
}

///|
test "reverse operands and change grid direction over a partial projected saddle" {
  let (roof, saddle) = bowed_pair(0, 0.32, -0.27)
  let a = roof.trim(0.1, 0.79, 0, 1)
  let b = saddle.trim(0.19, 0.93, 0.07, 0.92).oriented(V1, true, true)
  let d = Sheet::Net(b).divide(Net(a))
  assert_eq(d.seams.length(), 4)
  assert_eq(d.tangencies.length(), 1)
  for s in d.seams {
    let u = s.first.at(0.5).point
    let w = s.second.at(0.5).point
    let n = b.at(u.x, u.y).normal().cross(a.at(w.x, w.y).normal())
    assert_true(s.edge.derivative(0.5).dot(n) > 0)
  }
}

///|
test "a short supporting surface can leave imprints or just a contact" {
  let (roof, saddle) = bowed_pair(0, 0.32, -0.27)
  for
    (lo, hi, seams, n) in [
      (0.18, 0.89, 4, 3),
      (0.18, 0.61, 2, 2),
      (0.45, 0.59, 0, 1),
    ] {
    let b = saddle.trim(lo, hi, 0.1, 0.90)
    let d = Sheet::Net(roof).divide(Net(b))
    assert_eq(d.seams.length(), seams)
    assert_eq(d.tangencies.length(), 1)
    assert_eq(d.first.length(), 1)
    assert_eq(d.second.length(), n)
    assert_eq(d.imprints(false).length(), seams)
    assert_eq(d.imprints(true).length(), 0)
    for e in d.seams + d.tangencies {
      assert_true(e.edge.matches_pcurve(roof, e.first))
      assert_true(e.edge.matches_pcurve(b, e.second))
    }
  }
}

///|
test "a projected branch cannot escape the second natural boundary" {
  let (roof, saddle) = bowed_pair(0, 0.32, -0.27)
  let b = saddle.trim(0.19, 0.81, 0.89, 1)
  guard partial_section(roof, b) is Some(result) else { fail("No extension") }
  assert_true(result.cuts.is_empty() && result.contacts.is_empty())
  assert_true(sheet_intersection(roof, b).curves.is_empty())
}

///|
test "a transverse cut is bounded by two independent curved sides" {
  let (roof, saddle) = bowed_pair(0, 0.32, -0.27)
  let undo = @solid.ry(-39)
  let a = @nurbs.surface(
    roof.u,
    roof.v,
    roof.net.map(row => {
      row.mapi((j, p) => {
        let q = undo.point(p.point)
        let u = q.x / 10
        let z = 2.0 + u * j.to_double() / 2 + u - 0.5
        { ..p, point: @solid.ry(39).point(v(q.x, q.y, z)), }
      })
    }),
  )
  let b = saddle.trim(0.2, 0.9, 0.12, 0.85)
  for (left, right) in [(a, b), (b, a)] {
    let hit = sheet_intersection(left, right)
    assert_eq(hit.curves.length(), 1)
    let c = hit.curves[0]
    for t in [0.0, 1] {
      let p = c.at(t)
      close(undo.point(p).x, 5)
      let uv = pullback(b, p)
      close(uv.1.min(1 - uv.1), 0)
    }
    assert_true(c.at(0).sub(c.at(1)).length() > 5)
  }
}

///|
test "four curved sides survive an oblique change of boundary" {
  let (a, b) = bowed_pair(0.17, -0.21, 0.18)
  let d = Sheet::Net(a).divide(Net(b.trim(0.14, 0.81, 0.1, 0.92)))
  assert_eq(d.seams.length(), 4)
  assert_eq(d.tangencies.length(), 1)
  assert_eq(d.first.length(), 1)
  assert_eq(d.second.length(), 3)
}

///|
// X = 10(2u-1)^2, Y = 8v. The two arms turn back in X but have
// different heights. The nonzero slope at the turn keeps the net regular.
test "a folded tracing sheet crosses a shorter saddle twice" {
  let rise = [0.2, -0.325, 0.15]
  let roof = @nurbs.surface(
    @nurbs.bezier(2),
    @nurbs.bezier(1),
    [1.0, -1, 1].mapi((i, x) => {
      [0.0, 1].map(t => {
        point: v(10 * x, 8 * t, 2 + x * t + rise[i]),
        weight: 1,
      })
    }),
  )
  let saddle = @nurbs.surface(
    @nurbs.bezier(1),
    @nurbs.bezier(1),
    [0.12, 0.58].map(x => {
      [0.2, 0.8].map(t => { point: v(10 * x, 8 * t, 2 + x * t), weight: 1, })
    }),
  )
  assert_false(injective_projection(roof, v(0, 0, 1)))
  for (first, second) in [(roof, saddle), (saddle, roof)] {
    let hit = sheet_intersection(first, second)
    assert_eq(hit.curves.length(), 2)
    for x in [2.5, 3.6] {
      assert_true(hit.curves.any(c => (c.at(0.5).x - x).abs() < EPS))
    }
    for c in hit.curves {
      close(c.at(0).y.min(c.at(1).y), 1.6)
      close(c.at(0).y.max(c.at(1).y), 6.4)
    }
    let d = Sheet::Net(first).divide(Net(second))
    assert_eq(d.seams.length(), 2)
    for e in d.seams {
      assert_true(e.edge.matches_pcurve(first, e.first))
      assert_true(e.edge.matches_pcurve(second, e.second))
    }
    assert_eq(d.first.length(), if first == roof { 1 } else { 3 })
    assert_eq(d.second.length(), if first == roof { 3 } else { 1 })
  }
}

///|
test "a shorter rotated plane keeps only a stationary point inside its rim" {
  let s = @nurbs.surface(
    @nurbs.bezier(2),
    @nurbs.bezier(2),
    [0.0, 0.5, 1].map(x => {
      [0.0, 0.5, 1].map(y => {
        let a = if x == 0.5 { -0.25 } else { 0.25 }
        let b = if y == 0.5 { -0.25 } else { 0.25 }
        { point: v(x, y, a + b), weight: 1, }
      })
    }),
  ).placed(@solid.ry(27))
  for (end, count) in [(0.85, 1), (0.41, 0)] {
    let plane = @nurbs.surface(
      @nurbs.bezier(1),
      @nurbs.bezier(1),
      [0.07, end].map(x => {
        [0.14, 0.81].map(y => { point: v(x, y, 0), weight: 1, })
      }),
    ).placed(@solid.ry(27))
    for (a, b, sign) in [(s, plane, 1.0), (plane, s, -1.0)] {
      let hit = sheet_intersection(a, b)
      assert_true(hit.curves.is_empty())
      assert_eq(hit.touches.length(), count)
      for t in hit.touches {
        assert_true(near(t.point, @solid.ry(27).point(v(0.5, 0.5, 0))))
        close(@solid.ry(-27).point(t.normal).z, sign)
      }
    }
  }
}
