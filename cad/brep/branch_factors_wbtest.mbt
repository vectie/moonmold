///|
// An editable 10 by 8 mm roof. Each Bernstein row [-h,1-h]
// represents v-h(u). The plane at z=3 meets every factor.
fn product_roof(
  factors : Array[Array[Double]],
  gain : Double,
  ratio~ : Double = 1,
) -> @nurbs.Surface raise {
  let mut gap = Net::Net([[1.0]])
  for h in factors {
    gap = gap.product(Net(h.map(t => [-t, 1 - t])))
  }
  let n = gap.0.length() - 1
  let m = factors.length()
  @nurbs.surface(
    @nurbs.bezier(n),
    @nurbs.bezier(m),
    gap.0.mapi((i, row) => {
      row.mapi((j, z) => {
        point: v(
          10.0 * i.to_double() / n.to_double(),
          8.0 * j.to_double() / m.to_double(),
          3 + gain * z,
        ),
        weight: @math.pow(ratio, j.to_double()),
      })
    }),
  )
}

///|
test "two distinct stationary seams have different roles on both sheets" {
  let a = [0.1, 0.32, 0.18]
  let b = [0.72, 0.51, 0.69]
  let factors = [a, b, a, b, b]
  let roof = product_roof(factors, 5)
  let flat = product_roof(factors, 0)
  let d = Sheet::Net(roof).divide(Net(flat))
  assert_eq(d.seams.length(), 1)
  assert_eq(d.tangencies.length(), 1)
  assert_eq(d.first.length(), 2)
  assert_eq(d.second.length(), 2)
  for s in d.seams + d.tangencies {
    assert_true(s.edge.matches_pcurve(roof, s.first))
    assert_true(s.edge.matches_pcurve(flat, s.second))
  }
  close(d.second[0].area_mm2.min(d.second[1].area_mm2), 28.8)
}

///|
test "mixed odd and even orders orient the material section" {
  let a = [0.1, 0.32, 0.18]
  let b = [0.72, 0.51, 0.69]
  for sign in [1.0, -1] {
    let roof = product_roof([a, b, a, b, b], 5 * sign)
    let body = spline_pad("roof", roof).body()
    for dir in [1.0, -1] {
      let loops = body.section(v(0, 0, dir), 3 * dir)
      close(cut_area(loops), if sign > 0 { 28.8 } else { 51.2 })
    }
  }
}

///|
test "a repeated inflection between two folds does not add a third outline" {
  let a = [0.1, 0.32, 0.18]
  let b = [0.72, 0.51, 0.69]
  let roof = product_roof([a, b, a, b, b], 5)
  let lines = []
  assert_true(spline_folds(roof, v(0, 1, 0), (c, _) => lines.push(c)))
  assert_eq(lines.length(), 2)
  for i in 0..<=20 {
    let u = i.to_double() / 20
    let y = view_value(a, u)
    let w = view_value(b, u)
    for t in [y, (2 * w + 3 * y) / 5] {
      let p = roof.at(u, t).point
      assert_true(lines.any(c => c.parameter(p) is Some(_)))
    }
  }
}

///|
test "both eyes classify two folds even after a projective change of speed" {
  let a = [0.1, 0.32, 0.18]
  let b = [0.72, 0.51, 0.69]
  for ratio in [1.0, 0.8, 1.25] {
    let s = product_roof([a, b, a, b, b], 5, ratio~)
    let body = spline_pad("roof", s).body()
    for eye in [-1.0, 1] {
      let view = visibility([body], v(0, eye, 0))
      let folds = view.filter(r => r.face is Some(_))
      assert_eq(folds.length(), 2)
      assert_eq(
        folds.filter(r => !r.hidden).length(),
        if eye < 0 {
          1
        } else {
          0
        },
      )
      for f in folds {
        let p = f.curve.at(0.5)
        let u = p.x / 10
        let y = view_value(a, u)
        let w = view_value(b, u)
        let t = p.y / 8
        assert_true(
          (t - y).abs() < EPS || (t - (2 * w + 3 * y) / 5).abs() < EPS,
        )
        assert_eq(f.hidden, eye > 0 || (t - y).abs() > EPS)
      }
    }
  }
}

///|
test "inserted rows and reversed charts retain both mixed section areas" {
  let a = [0.1, 0.32, 0.18]
  let b = [0.72, 0.51, 0.69]
  for ratio in [1.0, 0.8, 1.25] {
    let s = product_roof([a, b, a, b, b], 5, ratio~)
      .refine(along_u=true, knot=0.375)
      .refine(along_u=false, knot=0.42)
    let flipped = @nurbs.surface(
      s.v,
      s.u,
      s.transpose().net.map(row => {
        row.map(p => { ..p, point: v(p.point.y, p.point.x, p.point.z), })
      }),
    )
    for net in [s, flipped] {
      let body = spline_pad("pad", net).body()
      close(cut_area(body.section(v(0, 0, 1), 3)), 28.8)
    }
  }
}

///|
test "a pair of odd crossings encloses one band through an even contact" {
  let a = [0.1, 0.28]
  let b = [0.47, 0.42]
  let c = [0.61, 0.83]
  let factors = [a, b, c, b, c, c]
  let s = product_roof(factors, -5)
  let flat = product_roof(factors, 0)
  let d = Sheet::Net(s).divide(Net(flat))
  assert_eq(d.first.length(), 3)
  assert_eq(d.second.length(), 3)
  assert_eq(d.seams.length(), 2)
  assert_eq(d.tangencies.length(), 1)
  let body = spline_pad("band", s).body()
  close(cut_area(body.section(v(0, 0, 1), 3)), 42.4)
}

///|
test "independent rational factors survive homogeneous lifting" {
  let a = Net::Net([[-0.1, 0.9], [-0.28, 1.02]])
  let b = Net::Net([[-0.75, 0.25], [-0.5, 0.25]])
  let f = a.product(a).product(b).product(b).product(b)
  let net = @nurbs.surface(
    @nurbs.bezier(5),
    @nurbs.bezier(5),
    f.0.mapi((i, row) => {
      row.mapi((j, z) => {
        point: v(2.0 * i.to_double(), 1.6 * j.to_double(), 3 + z),
        weight: 1,
      })
    }),
  )
  let field = SectionField::new(net, Plane(v(0, 0, 3), v(0, 0, 1)), common=true)
  guard field.numerator() is Some(gap) &&
    mixed_branches(net, gap) is Some([touch, cut]) else {
    fail("Missing factors")
  }
  assert_true(!touch.crossing && cut.crossing)
  for i in 0..<=40 {
    let t = i.to_double() / 40
    let p = touch.edge.at(t)
    let q = cut.edge.at(t)
    close(p.y / 8, (0.1 + 0.018 * p.x) / (1 + 0.03 * p.x))
    close(q.y / 8, (0.75 - 0.025 * q.x) / (1 - 0.025 * q.x))
    close(p.z, 3)
    close(q.z, 3)
  }
}

///|
test "a hidden interior edit cannot pass the factor proof at unchanged probe stations" {
  let a = [0.1, 0.32, 0.18]
  let b = [0.72, 0.51, 0.69]
  let roof = product_roof([a, b, a, b, b], 5)
  let field = SectionField::new(
    roof,
    Plane(v(0, 0, 3), v(0, 0, 1)),
    common=true,
  )
  guard field.numerator() is Some(gap) else { fail("Missing gap") }
  let graphs = propose_factors(gap, [2, 3], 2, 1, 1).unwrap()
  assert_true(verified_factors(gap, graphs, 1, false) is Some(_))
  let changed = gap
    .refine(along_u=true, knot=0.84)
    .refine(along_u=true, knot=0.91)
  let p = changed.net[changed.net.length() - 2][1]
  changed.net[changed.net.length() - 2][1] = {
    ..p,
    point: p.point.add(v(0, 0, 0.00001)),
  }
  for u in [0.0, 0.25, 0.5, 0.75, 1] {
    close(gap.at(u, 0.5).point.z, changed.at(u, 0.5).point.z)
  }
  assert_true(verified_factors(changed, graphs, 1, false) is None)
}

///|
test "a mixed cut lifts onto both curved supports in either operand order" {
  let a = [0.1, 0.32, 0.18]
  let b = [0.72, 0.51, 0.69]
  fn twisted(gain : Double) -> @nurbs.Surface raise {
    let roof = product_roof([a, b, a, b, b], gain, ratio=0.8)
    @nurbs.surface(
      roof.u,
      roof.v,
      roof.net.map(row => {
        row.map(p => {
          let q = p.point
          { ..p, point: v(q.x, q.y, q.z + 0.015 * q.x * q.y), }
        })
      }),
    )
  }
  let roof = twisted(5)
  let floor = twisted(0)
  for (s, t) in [(roof, floor), (floor, roof)] {
    let d = Sheet::Net(s).divide(Net(t))
    assert_eq(d.first.length(), 2)
    assert_eq(d.second.length(), 2)
    assert_eq(d.seams.length(), 1)
    assert_eq(d.tangencies.length(), 1)
    for (path, h) in [(d.seams[0], b), (d.tangencies[0], a)] {
      assert_true(path.edge.matches_pcurve(s, path.first))
      assert_true(path.edge.matches_pcurve(t, path.second))
      for i in 0..<=20 {
        let q = path.edge.at(i.to_double() / 20)
        close(q.y, 8 * view_value(h, q.x / 10))
        close(q.z, 3 + 0.015 * q.x * q.y)
      }
    }
  }
}

///|
test "two touching branches do not split the sheet" {
  let a = [0.16, 0.23]
  let b = [0.78, 0.61]
  let fs = [a, b, a, b]
  let s = product_roof(fs, 5)
  let t = product_roof(fs, 0)
  let d = Sheet::Net(s).divide(Net(t))
  assert_eq(d.seams.length(), 0)
  assert_eq(d.tangencies.length(), 2)
  assert_eq(d.first.length(), 1)
  assert_eq(d.second.length(), 1)
  close(d.second[0].area_mm2, 80)
}

///|
test "an opening clips only the tangent curve and keeps the crossing whole" {
  let a = [0.1, 0.32, 0.18]
  let b = [0.72, 0.51, 0.69]
  let fs = [a, a, b, b, b]
  let s = product_roof(fs, 5)
  let t = product_roof(fs, 0)
  let sheet = Sheet::Bound(Net(s), [band_vent("slot", 0.5, view_value(a, 0.5))])
  let d = sheet.divide(Net(t))
  assert_eq(d.seams.length(), 1)
  assert_eq(d.tangencies.length(), 2)
  assert_eq(d.first.length(), 2)
  assert_eq(d.second.length(), 2)
  let ends = []
  for line in d.tangencies {
    for t in [0.0, 1.0] {
      let p = line.edge.at(t)
      ends.push(p.x)
      close(p.y, 8 * view_value(a, p.x / 10))
    }
  }
  ends.sort()
  for i, x in [0.0, 4.7, 5.3, 10] {
    close(ends[i], x)
  }
  close(d.second[0].area_mm2 + d.second[1].area_mm2, 80)
}

///|
test "a missing transverse zero invalidates the complete product" {
  let a = [0.1, 0.32, 0.18]
  let b = [0.72, 0.51, 0.69]
  let s = product_roof([a, a, b, b, b], 5)
  let field = SectionField::new(s, Plane(v(0, 0, 3), v(0, 0, 1)), common=true)
  guard field.numerator() is Some(gap) else { fail("Missing gap") }
  let graphs = propose_factors(gap, [2, 3], 2, 1, 1).unwrap()
  // Multiplying all coefficients by u-0.37 preserves the identities
  // between columns. A zero of F0 must rule out the two-graph model.
  let f = Net::Net(gap.net.map(row => row.map(p => p.point.z)))
  let product = f.product(Net([[-0.37], [0.63]]))
  let other = @nurbs.surface(
    @nurbs.bezier(gap.u.degree + 1),
    gap.v,
    product.0.map(row => row.map(z => { point: v(0, 0, z), weight: 1, })),
  )
  assert_true(verified_factors(other, graphs, 1, false) is None)
}
