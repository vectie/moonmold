///|
// The separation in the physical chart is (u-t)^n. On the
// negative side of the field the section consists of two wedges.
fn contact_tracks(n : Int32, t : Double) -> Array[Array[Double]] {
  let a = [0.38, 0.42]
  let mut gap = [1.0]
  for _ in 0..<n {
    gap = bernstein_product(gap, [-t, 1 - t])
  }
  let b = gap.mapi((i, d) => d + view_value(a, i.to_double() / n.to_double()))
  [a, a, a, b]
}

///|
test "odd high-order contact exchanges sides without a transverse tangent" {
  let fs = contact_tracks(3, 0.5)
  let s = product_roof(fs, -5)
  let d = Sheet::Net(s).divide(Net(product_roof(fs, 0)))
  assert_eq(d.seams.length(), 4)
  assert_eq(d.first.length(), 4)
  assert_eq(d.second.length(), 4)
  let loops = spline_pad("cubic", s).body().section(v(0, 0, 1), 3)
  assert_eq(loops.length(), 2)
  close(cut_area(loops), 2.5)
}

///|
test "even high-order contact returns without exchanging sides" {
  let fs = contact_tracks(4, 0.5)
  let s = product_roof(fs, -5)
  let loops = spline_pad("quartic", s).body().section(v(0, 0, 1), 3)
  assert_eq(loops.length(), 2)
  close(cut_area(loops), 1)
}

///|
fn check_contact(
  n : Int32,
  t : Double,
  ratio : Double,
  gain : Double,
) -> Unit raise {
  let fs = contact_tracks(n, t)
  let roof = product_roof(fs, gain, ratio~)
  let flat = product_roof(fs, 0, ratio~)
  let d = Sheet::Net(roof).divide(Net(flat))
  assert_eq(d.first.length(), 4)
  assert_eq(d.second.length(), 4)
  assert_eq(d.seams.length(), 4)
  for edge in d.seams {
    assert_true(edge.edge.matches_pcurve(roof, edge.first))
    assert_true(edge.edge.matches_pcurve(flat, edge.second))
  }
  let a = (n + 1).to_double()
  let lo = 80.0 * @math.pow(t, a) / a
  let hi = 80.0 * @math.pow(1 - t, a) / a
  let ws = d.second.filter(p => p.area_mm2 < 10)
  assert_eq(ws.length(), 2)
  close(ws[0].area_mm2.min(ws[1].area_mm2), lo.min(hi))
  close(ws[0].area_mm2.max(ws[1].area_mm2), lo.max(hi))
  let body = spline_pad("return", roof).body()
  for z in [1.0, -1] {
    let loops = body.section(v(0, 0, z), 3 * z)
    assert_eq(loops.length(), 2)
    close(cut_area(loops), if gain > 0 { 80 - lo - hi } else { lo + hi })
  }
}

///|
test "moving cubic contact in a weighted chart" {
  check_contact(3, 0.57, 0.8, 5)
  check_contact(3, 0.57, 0.8, -5)
  check_contact(3, 0.46, 1.25, 5)
}

///|
test "moving quartic contact in a weighted chart" {
  check_contact(4, 0.5, 1, -5)
  check_contact(4, 0.57, 0.8, -5)
  check_contact(4, 0.46, 1.25, 5)
}

///|
test "fifth degree crossing leaves two separately selectable wedges" {
  check_contact(5, 0.5, 1, -5)
}

///|
test "sixth degree contact leaves two separately selectable wedges" {
  check_contact(6, 0.5, 1, -5)
}

///|
test "nearby stationary values are not merged into high order contacts" {
  for n in 3..<=10 {
    let fs = contact_tracks(n, 0.5)
    let a = RootGraph::{ a: [1, 1], b: fs[0], order: 3, positive: true, }
    for shift in [4.0e-13, -4.0e-13] {
      let b = RootGraph::{
        a: Array::make(n + 1, 1),
        b: fs[3].map(x => x + shift),
        order: 1,
        positive: true,
      }
      let (g, h) = if n % 2 == 0 { (a, b) } else { (b, a) }
      assert_true(factor_meetings(g, h, false) is None)
    }
  }
}

///|
test "rational factors exchange two of three positions with independent speeds" {
  // At u = 1/2 both lower roots reach 0.4. Neither is polynomial.
  let terms = [
    ([1.0, 1.5], [0.1, 0.9]),
    ([1.0, 0.75], [0.625, 0.075]),
    ([1.0, 1.25], [0.82, 1.0]),
  ]
  let mut field = Net::Net([[1.0]])
  for (a, b) in terms {
    field = field.product(Net(a.mapi((i, x) => [-b[i], x - b[i]])))
  }
  fn panel(gain : Double) raise {
    @nurbs.surface(
      @nurbs.bezier(3),
      @nurbs.bezier(3),
      field.0.mapi((i, row) => {
        row.mapi((j, d) => {
          point: v(
            10.0 * i.to_double() / 3,
            8.0 * j.to_double() / 3,
            3 + gain * d,
          ),
          weight: 1,
        })
      }),
    )
  }
  let s = panel(5)
  let d = Sheet::Net(s).divide(Net(panel(0)))
  assert_eq(d.seams.length(), 5)
  assert_eq(d.first.length(), 5)
  assert_eq(d.second.length(), 5)
  for edge in d.seams {
    for k in 0..<=16 {
      let p = edge.edge.at(k.to_double() / 16)
      let u = p.x / 10
      assert_true(
        terms.any(term => {
          (p.y - 8 * view_value(term.1, u) / view_value(term.0, u)).abs() <
          1.0e-8
        }),
      )
    }
  }
  let loops = spline_pad("rational", s).body().section(v(0, 0, 1), 3)
  assert_eq(loops.length(), 3)
}

///|
test "a common curved tangent orders two arms on the same side" {
  let a = [0.38, 0.46, 0.42]
  let b = [
    0.38 - 0.125,
    0.38 + 0.16 / 3 + 0.125,
    0.42 + 0.08 / 3 - 0.125,
    0.42 + 0.125,
  ]
  let fs = [a, a, a, b]
  let s = product_roof(fs, -5)
  let d = Sheet::Net(s).divide(Net(product_roof(fs, 0)))
  assert_eq(d.seams.length(), 4)
  let loops = spline_pad("curved", s).body().section(v(0, 0, 1), 3)
  assert_eq(loops.length(), 2)
  close(cut_area(loops), 2.5)
}

///|
test "inserted knot spans preserve high order contact" {
  let fs = contact_tracks(3, 0.5)
  fn panel(gain : Double) raise {
    product_roof(fs, gain, ratio=0.8)
    .refine(along_u=true, knot=0.375)
    .refine(along_u=false, knot=0.73)
  }
  let s = panel(-5)
  let d = Sheet::Net(s).divide(Net(panel(0)))
  assert_eq(d.seams.length(), 4)
  let loops = spline_pad("refined", s).body().section(v(0, 0, 1), 3)
  close(cut_area(loops), 2.5)
}

///|
test "a flat quartic silhouette stays visible from either side" {
  let roof = product_roof(contact_tracks(4, 0.5), -5)
  let body = spline_pad("fold", roof).body()
  for sign in [-1.0, 1] {
    let eye = v(0, sign, 0)
    let folds = visibility([body], eye).filter(e => e.face is Some(_))
    assert_eq(folds.length(), 1)
    assert_false(folds[0].hidden)
  }
}

///|
test "an independent solid still masks the flat portion of a single fold" {
  let roof = product_roof(contact_tracks(4, 0.57), -5, ratio=0.8)
  let body = spline_pad("fold", roof).body()
  let panel = block("front", 2, 1, 2)
    .transform(@solid.translation(v(4, -3, 2)))
    .body()
  let eye = v(0, -1, 0)
  let alone = visibility([body], eye).filter(e => e.face is Some(_))
  assert_eq(alone.length(), 1)
  assert_false(alone[0].hidden)
  let parts = visibility([body, panel], eye).filter(e => {
    e.body == 0 && e.face is Some(_)
  })
  assert_eq(parts.length(), 3)
  for i, part in parts {
    assert_eq(part.hidden, i == 1)
    close(part.curve.at(part.start).x, [0.0, 4, 6][i])
    close(part.curve.at(part.end).x, [4.0, 6, 10][i])
  }
}

///|
test "rounding the poles to twelve places preserves the contact and both trims" {
  for n in [3, 4] {
    for (t, ratio) in [(0.5, 1.0), (0.57, 0.8), (0.46, 1.25)] {
      let original = product_roof(contact_tracks(n, t), 5, ratio~)
      let roof = @nurbs.surface(
        original.u,
        original.v,
        original.net.map(row => {
          row.map(p => {
            ..p,
            point: { ..p.point, z: (p.point.z * 1.0e12).round() / 1.0e12, },
          })
        }),
      )
      let gap = @nurbs.surface(
        roof.u,
        roof.v,
        roof.net.map(row => {
          row.map(p => { ..p, point: v(0, 0, p.point.z - 3), })
        }),
      )
      guard mixed_branches(roof, gap) is Some(lines) else {
        fail("Lost rounded contact")
      }
      assert_eq(lines.length(), 4)
      for line in lines {
        let c = line.edge
        let x = 10.0 * t
        assert_true((c.at(0).x - x).abs().min((c.at(1).x - x).abs()) < 1.0e-8)
      }
      let folds = []
      assert_true(spline_folds(roof, v(0, 1, 0), (c, _) => folds.push(c)))
      assert_eq(folds.length(), 1)
      let body = spline_pad("rounded", roof).body()
      let loops = body.section(v(0, 0, 1), 3)
      assert_eq(loops.length(), 2)
      let exponent = (n + 1).to_double()
      let area = 80.0 *
        (@math.pow(t, exponent) + @math.pow(1 - t, exponent)) /
        exponent
      close(cut_area(loops), 80 - area)
      for i in 0..<=16 {
        let p = folds[0].at(i.to_double() / 16)
        let u = p.x / 10
        let d = u - t
        let power = if n == 3 { d * d * d } else { d * d * d * d }
        close(p.y, 8 * (0.38 + 0.04 * u + 0.75 * power))
      }
    }
  }
}

///|
test "the end gap fit cannot turn a small resolved miss into a pure contact" {
  for n in [3, 4, 7, 8, 9, 10] {
    let fs = contact_tracks(n, 0.5)
    let a = RootGraph::{ a: [1, 1], b: fs[0], order: 3, positive: true, }
    // With only the multiplied height net, moving both fitted roots
    // can cancel the first-order shift in their sum. The remaining
    // coefficient signal scales with (1/2)^n. Hold that signal fixed
    // above quartic order. The explicit graph test keeps the same
    // absolute 4e-13 separation through order ten.
    let shift = 4.0e-13 * @math.pow(2, (n - 4).max(0).to_double())
    for dz in [shift, -shift] {
      let b = fs[3].map(x => x + dz)
      let ends = RootGraph::{
        a: [1, 1],
        b: [b[0], b[n]],
        order: 1,
        positive: true,
      }
      let s = product_roof([fs[0], fs[0], fs[0], b], 5)
      let gap = SectionField::new(s, Plane(v(0, 0, 3), v(0, 0, 1)), common=true)
        .numerator()
        .unwrap()
      assert_true(contact_power(gap, a, ends, 1, 1) is None)
    }
  }
}
