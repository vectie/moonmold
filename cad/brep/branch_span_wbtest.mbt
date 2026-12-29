///|
// On either end the separation is a quadratic in the distance
// to the middle interval. Both roots coincide on the whole interval.
fn merging_roof(
  gain : Double,
  ratio~ : Double = 1,
  extra~ : Int32 = 0,
  third~ : Bool = false,
  left~ : Double = 0.3,
  right~ : Double = 0.65,
) -> @nurbs.Surface raise {
  let stops = [0.0, left, right, 1]
  let rows = []
  let knots = [0.0]
  let n = 3 + extra + (if third { 1 } else { 0 })
  for k in 0..<3 {
    let x = stops[k]
    let y = stops[k + 1]
    let a = [0.36 + 0.1 * x, 0.36 + 0.1 * y]
    let b = [
      a[0] + (if k == 0 { 0.2 } else { 0 }),
      (a[0] + a[1]) / 2,
      a[1] + (if k == 2 { 0.2 } else { 0 }),
    ]
    let factors = [a, b] + Array::make(extra, a)
    if third {
      factors.push([0.87 - 0.04 * x, 0.87 - 0.04 * y])
    }
    let part = product_roof(factors, gain, ratio~)
    for i, row in part.net {
      if i != 0 || k == 0 {
        rows.push(
          row.map(p => {
            ..p,
            point: { ..p.point, x: 10 * x + (y - x) * p.point.x, },
          }),
        )
      }
    }
    knots.append(Array::make(n, x))
  }
  knots.append(Array::make(n + 1, 1.0))
  @nurbs.surface(@nurbs.basis(n, knots), @nurbs.bezier(n - 1), rows)
}

///|
test "two cuts share a contact interval and part again" {
  let roof = merging_roof(-5)
  let flat = merging_roof(0)
  let d = Sheet::Net(roof).divide(Net(flat))
  assert_eq(d.seams.length(), 4)
  assert_eq(d.tangencies.length(), 1)
  assert_eq(d.first.length(), 3)
  assert_eq(d.second.length(), 3)
  let areas = d.second.map(p => p.area_mm2)
  areas.sort()
  close(areas[0], 1.6)
  close(areas[1], 16 * 0.35 / 3)
  let loops = spline_pad("pad", roof).body().section(v(0, 0, 1), 3)
  assert_eq(loops.length(), 2)
  close(cut_area(loops), 16 * 0.65 / 3)
}

///|
fn check_merging(
  left : Double,
  right : Double,
  ratio : Double,
  extra : Int32,
  gain : Double,
  refine~ : Bool = false,
) -> Unit raise {
  fn panel(z : Double) raise {
    let s = merging_roof(z, left~, right~, extra~, ratio~)
    if refine {
      s
      .refine(along_u=true, knot=left / 2)
      .refine(along_u=true, knot=(left + right) / 2)
      .refine(along_u=true, knot=(1 + right) / 2)
      .refine(along_u=false, knot=0.8)
    } else {
      s
    }
  }
  let roof = panel(gain)
  let flat = panel(0)
  let d = Sheet::Net(roof).divide(Net(flat))
  let odd = extra % 2 == 1
  assert_eq(d.seams.length(), if odd { 3 } else { 4 })
  assert_eq(d.tangencies.length(), if odd { 2 } else { 1 })
  assert_eq(d.first.length(), if odd { 2 } else { 3 })
  assert_eq(d.second.length(), if odd { 2 } else { 3 })
  for e in d.seams + d.tangencies {
    assert_true(e.edge.matches_pcurve(roof, e.first))
    assert_true(e.edge.matches_pcurve(flat, e.second))
  }
  let wedges = 16.0 * (left + 1 - right) / 3
  let below = if odd { 80.0 * 0.41 + wedges } else { wedges }
  let body = spline_pad("piecewise", roof).body()
  for sign in [1.0, -1] {
    let loops = body.section(v(0, 0, sign), 3 * sign)
    assert_eq(loops.length(), if gain > 0 || odd { 1 } else { 2 })
    close(cut_area(loops), if gain > 0 { 80 - below } else { below })
  }
}

///|
test "a shared interval stays interior to material on the positive side" {
  check_merging(0.3, 0.65, 1, 0, 5)
}

///|
test "the joined graph keeps its identity after knot insertion and changing weights" {
  check_merging(0.27, 0.73, 0.8, 0, -5, refine=true)
}

///|
test "a triple and simple root merge to one stationary arc" {
  check_merging(0.31, 0.62, 1.25, 2, -5)
}

///|
test "an odd shared interval carries the cut through a pair of tangent arms" {
  check_merging(0.28, 0.71, 1, 1, 5)
}

///|
test "a shared contact does not remove the turning fold" {
  let s = merging_roof(-5)
  let body = spline_pad("merge", s).body()
  let folds = visibility([body], v(0, -1, 0)).filter(e => e.face is Some(_))
  assert_eq(folds.length(), 1)
  assert_true(folds[0].curve is Rational(_, _, _))
  for e in folds {
    assert_false(e.hidden)
  }
  for i in 0..<=20 {
    let u = i.to_double() / 20
    let k = if u < 0.3 {
      (0.3 - u) / 0.3
    } else if u > 0.65 {
      (u - 0.65) / 0.35
    } else {
      0.0
    }
    let p = s.at(u, 0.36 + 0.1 * u + 0.1 * k * k).point
    assert_true(folds.any(e => e.curve.parameter(p) is Some(_)))
  }
}

///|
test "turning the chart preserves material sides and both traces" {
  let roof = merging_roof(-5, ratio=0.8).transpose()
  let flat = merging_roof(0, ratio=0.8).transpose()
  let d = Sheet::Net(flat).divide(Net(roof))
  assert_eq(d.seams.length(), 4)
  assert_eq(d.tangencies.length(), 1)
  assert_eq(d.first.length(), 3)
  for seam in d.seams + d.tangencies {
    assert_true(seam.edge.matches_pcurve(flat, seam.first))
    assert_true(seam.edge.matches_pcurve(roof, seam.second))
  }
}

///|
test "changing an interior control rejects the shared interval" {
  let roof = merging_roof(5)
  let s = SectionField::new(roof, Plane(v(0, 0, 3), v(0, 0, 1)), common=true)
    .numerator()
    .unwrap()
  for dz in [1.0e-6, -1.0e-6] {
    let rows = s.net.map(r => r.copy())
    let p = rows[4][0]
    rows[4][0] = { ..p, point: { ..p.point, z: p.point.z + dz, }, }
    let gap = @nurbs.surface(s.u, s.v, rows)
    assert_true(span_branches(roof, gap, false) is None)
  }
}

///|
test "a refined stationary arc stays connected across the inserted spans" {
  check_merging(0.3, 0.65, 0.8, 2, -5, refine=true)
}

///|
test "the merged fold remains one curve when a foreground plate interrupts visibility" {
  let s = merging_roof(-5, ratio=1.25)
  let body = spline_pad("roof", s).body()
  let panel = block("plate", 5, 1, 2)
    .transform(@solid.translation(v(2, -3, 2)))
    .body()
  let intervals = visibility([body, panel], v(0, -1, 0)).filter(e => {
    e.body == 0 && e.face is Some(_)
  })
  assert_eq(intervals.length(), 3)
  for i, e in intervals {
    assert_true(e.curve is Rational(_, _, _))
    assert_eq(e.hidden, i == 1)
    close(e.curve.at(e.start).x, [0.0, 2, 7][i])
    close(e.curve.at(e.end).x, [2.0, 7, 10][i])
  }
}

///|
test "a perturbed middle weight prevents the polynomial profile shortcut" {
  let roof = merging_roof(-5)
  let s = @nurbs.surface(
    roof.u,
    roof.v,
    roof.net.map(row => {
      row.mapi((j, p) => if j == 1 { { ..p, weight: 1.1, } } else { p })
    }),
  )
  assert_true(quadratic_turn(s, v(0, 1, 0)) is None)
}

///|
test "an interior crossing or unresolved endpoint gap cannot be certified as an ordered pair" {
  let a = RootGraph::{
    a: [1, 1, 1],
    b: [0.4, 0.4, 0.4],
    order: 1,
    positive: true,
  }
  for
    gap in [
      [0.1, -0.2, 0.1],
      [0.1, -0.1, 0.1],
      [0.2, 0, 4.0e-13],
      [0.2, 0, -4.0e-13],
    ] {
    assert_false(ordered_interior(a, { ..a, b: gap.map(x => 0.4 + x), }))
  }
  assert_true(ordered_interior(a, { ..a, b: [0.6, 0.4, 0.4], }))
}

///|
test "independent STEP rounding preserves the interval and both wedges" {
  for
    (left, right, ratio) in [
      (0.3, 0.65, 1.0),
      (0.27, 0.73, 0.8),
      (0.36, 0.59, 1.25),
    ] {
    for gain in [5.0, -5] {
      let s = merging_roof(gain, left~, right~, ratio~)
      let roof = @nurbs.surface(
        s.u,
        s.v,
        s.net.map(row => {
          row.map(p => {
            ..p,
            point: { ..p.point, z: (p.point.z * 1.0e12).round() / 1.0e12, },
          })
        }),
      )
      let flat = merging_roof(0, left~, right~, ratio~)
      let d = Sheet::Net(roof).divide(Net(flat))
      assert_eq(d.seams.length(), 4)
      assert_eq(d.tangencies.length(), 1)
      let arc = d.tangencies[0].edge
      close(arc.at(0).x, 10 * left)
      close(arc.at(1).x, 10 * right)
      let loops = spline_pad("rounded", roof).body().section(v(0, 0, 1), 3)
      let area = 16.0 * (left + 1 - right) / 3
      close(cut_area(loops), if gain > 0 { 80 - area } else { area })
    }
  }
}

///|
test "a third cut continues through both junctions without spurious vertices" {
  let roof = merging_roof(5, third=true)
  let flat = merging_roof(0, third=true)
  let d = Sheet::Net(roof).divide(Net(flat))
  assert_eq(d.seams.length(), 5)
  assert_eq(d.tangencies.length(), 1)
  assert_eq(d.first.length(), 4)
  assert_eq(d.second.length(), 4)
  let third = d.seams.filter(e => e.edge.at(0.5).y > 6)
  assert_eq(third.length(), 1)
  let edge = third[0].edge
  close((edge.at(0).x - edge.at(1).x).abs(), 10)
  assert_true(edge.matches_pcurve(flat, third[0].second))
  let loops = spline_pad("three", roof).body().section(v(0, 0, 1), 3)
  assert_eq(loops.length(), 3)
  close(cut_area(loops), 12 + 16.0 * 0.65 / 3)
}
