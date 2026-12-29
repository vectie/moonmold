///|
test "two odd stationary curves split both sheets into four separately selectable sectors" {
  let a = [0.15, 0.7]
  let b = [0.65, 0.2]
  let fs = [a, b, a, b, a, b]
  let roof = product_roof(fs, 5)
  let flat = product_roof(fs, 0)
  let d = Sheet::Net(roof).divide(Net(flat))
  assert_eq(d.first.length(), 4)
  assert_eq(d.second.length(), 4)
  assert_eq(d.seams.length(), 4)
  assert_true(d.tangencies.is_empty())
  for seam in d.seams {
    let c = seam.edge
    let joint = v(5, 3.4, 3)
    assert_true(near(c.at(0), joint) || near(c.at(1), joint))
    assert_true(c.matches_pcurve(roof, seam.first))
    assert_true(c.matches_pcurve(flat, seam.second))
  }
  let areas = d.second.map(p => p.area_mm2)
  areas.sort()
  for i, x in [10.0, 10, 24, 36] {
    close(areas[i], x)
  }
  for second in [false, true] {
    let pieces = if second { d.second } else { d.first }
    let sides = pieces.filter(p => {
      let u = p.label_uv.x
      let v = p.label_uv.y
      (v - view_value(a, u)) * (v - view_value(b, u)) < 0
    })
    assert_eq(sides.length(), 2)
    assert_eq(d.retain(second, sides.map(p => p.key)).length(), 2)
    let bottom = pieces.filter(p => p.label_uv.y < view_value(a, p.label_uv.x))
    assert_eq(bottom.length(), 2)
    assert_eq(d.retain(second, bottom.map(p => p.key)).length(), 1)
  }
}

///|
test "both section normals and gain signs give two closed material loops through an odd junction" {
  let a = [0.15, 0.7]
  let b = [0.65, 0.2]
  for gain in [5.0, -5] {
    let roof = product_roof([a, b, a, b, a, b], gain)
    let body = spline_pad("roof", roof).body()
    for dir in [1.0, -1] {
      let loops = body.section(v(0, 0, dir), 3 * dir)
      assert_eq(loops.length(), 2)
      close(cut_area(loops), if gain > 0 { 60 } else { 20 })
    }
  }
}

///|
test "the stationary inflections leave only the middle fold" {
  let a = [0.15, 0.7]
  let b = [0.65, 0.2]
  let roof = product_roof([a, b, a, b, a, b], 5)
  let curves = []
  assert_true(spline_folds(roof, v(0, 1, 0), (c, _) => curves.push(c)))
  assert_eq(curves.length(), 1)
  for i in 0..<=20 {
    let p = curves[0].at(i.to_double() / 20)
    close(p.y, 4 * (view_value(a, p.x / 10) + view_value(b, p.x / 10)))
  }
}

///|
test "moving an odd junction through inserted spans or transposing the chart keeps its material" {
  let a = [0.15, 0.7]
  for (t, ratio) in [(0.4, 0.8), (0.58, 1.25), (0.5, 1.0)] {
    let b = [0.15 + t, t - 0.30]
    let s = product_roof([a, b, a, b, a, b], -5, ratio~)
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
      let loops = spline_pad("pad", net).body().section(v(0, 0, 1), 3)
      assert_eq(loops.length(), 2)
      close(cut_area(loops), 40 * (t * t + (1 - t) * (1 - t)))
    }
  }
}

///|
test "two encounters isolate a lens and leave both side regions independently closed" {
  let a = [0.38, 0.42]
  let b = [0.5675, 0.0875, 0.6075]
  let fs = [a, a, a, b]
  let s = product_roof(fs, -5)
  let d = Sheet::Net(s).divide(Net(product_roof(fs, 0)))
  assert_eq(d.seams.length(), 6)
  assert_eq(d.first.length(), 5)
  assert_eq(d.second.length(), 5)
  let loops = spline_pad("pad", s).body().section(v(0, 0, 1), 3)
  assert_eq(loops.length(), 3)
  close(cut_area(loops), 5)
}

///|
test "independent rational arms keep their identities across the junction" {
  let a = Net::Net([[-0.16, 0.84], [-0.76, 0.44]])
  let b = Net::Net([[-0.71, 0.29], [-0.17, 0.68]])
  let f = a.product(b)
  let g = f.product(f).product(f)
  let net = @nurbs.surface(
    @nurbs.bezier(6),
    @nurbs.bezier(6),
    g.0.mapi((i, row) => {
      row.mapi((j, z) => {
        point: v(10 * i.to_double() / 6, 8 * j.to_double() / 6, 3 + 5 * z),
        weight: 1,
      })
    }),
  )
  let field = SectionField::new(net, Plane(v(0, 0, 3), v(0, 0, 1)), common=true)
  guard field.numerator() is Some(gap) &&
    mixed_branches(net, gap) is Some(lines) else {
    fail("Missing rational junction")
  }
  assert_eq(lines.length(), 4)
  for i, line in lines {
    for k in 0..<=20 {
      let p = line.edge.at(k.to_double() / 20)
      let u = p.x / 10
      close(
        p.y / 8,
        if i < 2 {
          (0.16 + 0.6 * u) / (1 + 0.2 * u)
        } else {
          (0.71 - 0.54 * u) / (1 - 0.15 * u)
        },
      )
      close(p.z, 3)
    }
  }
}

///|
test "a double meeting cannot reverse the material side like a transverse intersection" {
  let a = [0.38, 0.42]
  let b = [0.63, 0.15, 0.67]
  let s = product_roof([a, a, a, b], -5)
  let field = SectionField::new(s, Plane(v(0, 0, 3), v(0, 0, 1)), common=true)
  let gap = field.numerator().unwrap()
  let graphs = propose_factors(gap, [3, 1], 2, 1, 1, boundary=true).unwrap()
  assert_true(verified_factors(gap, graphs, 1, false) is Some(_))
  guard orient_factors(s, graphs, false, false, false) is Some([a0, a1, b0, b1]) else {
    fail("Missing split at double contact")
  }
  for line in [a0, a1] {
    assert_true(line.edge.at(0).x < line.edge.at(1).x)
  }
  for line in [b0, b1] {
    assert_true(line.edge.at(0).x > line.edge.at(1).x)
  }
}
