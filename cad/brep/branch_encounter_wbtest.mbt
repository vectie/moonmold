///|
test "a moving crossing passes through a contact and changes order" {
  for root in [0.37, 0.5, 0.76] {
    let a = [0.15, 0.7]
    let b = [root + 0.15, root - 0.3]
    let fs = [a, b, a, b, b]
    let roof = product_roof(fs, 5)
    let flat = product_roof(fs, 0)
    let d = Sheet::Net(roof).divide(Net(flat))
    assert_eq(d.seams.length(), 1)
    assert_eq(d.tangencies.length(), 1)
    assert_eq(d.first.length(), 2)
    assert_eq(d.second.length(), 2)
    for (edge, h) in [(d.seams[0], b), (d.tangencies[0], a)] {
      assert_true(edge.edge.matches_pcurve(roof, edge.first))
      assert_true(edge.edge.matches_pcurve(flat, edge.second))
      for i in 0..<=20 {
        let p = edge.edge.at(i.to_double() / 20)
        close(p.y, 8 * view_value(h, p.x / 10))
      }
    }
    let body = spline_pad("pad", roof).body()
    close(cut_area(body.section(v(0, 0, 1), 3)), 80 * (1.075 - root))
  }
}

///|
test "two turning folds meet at the stationary inflection" {
  let a = [0.15, 0.7]
  let b = [0.65, 0.2]
  let s = product_roof([a, b, a, b, b], 5)
  let lines = []
  assert_true(spline_folds(s, v(0, 1, 0), (c, _) => lines.push(c)))
  assert_eq(lines.length(), 4)
  for i in 0..<=20 {
    let u = i.to_double() / 20
    for
      v0 in [
        view_value(a, u),
        (3 * view_value(a, u) + 2 * view_value(b, u)) / 5,
      ] {
      let p = s.at(u, v0).point
      assert_true(lines.any(c => c.parameter(p) is Some(_)))
    }
  }
}

///|
test "visible side changes between two colliding folds" {
  let a = [0.15, 0.7]
  let b = [0.65, 0.2]
  let s = product_roof([a, b, a, b, b], 5)
  let body = spline_pad("pad", s).body()
  let folds = visibility([body], v(0, -1, 0)).filter(e => e.face is Some(_))
  for f in folds {
    let mid = f.curve.at((f.start + f.end) / 2)
    let u = mid.x / 10
    let h = view_value(a, u)
    let k = view_value(b, u)
    let c = (3.0 * h + 2.0 * k) / 5
    let x0 = f.curve.at(f.start).x
    let x1 = f.curve.at(f.end).x
    close((x1 - x0).abs(), 5)
    assert_eq(f.hidden, (mid.y / 8 - h.min(c)).abs() > EPS)
  }
  assert_eq(folds.length(), 4)
}

///|
test "a foreground screen still trims the separated outlines after a speed change" {
  let a = [0.15, 0.7]
  let b = [0.65, 0.2]
  let panel = block("panel", 2, 1, 2)
    .transform(@solid.translation(v(1, -3, 2)))
    .body()
  for ratio in [1.0, 0.8, 1.25] {
    let roof = product_roof([a, a, b, b, b], 5, ratio~)
    let pad = spline_pad("roof", roof).body()
    let spans = visibility([pad, panel], v(0, -1, 0))
    let visible = spans
      .filter(e => e.body == 0 && e.face is Some(_) && !e.hidden)
      .map(e => {
        let x = e.curve.at(e.start).x
        let y = e.curve.at(e.end).x
        (x.min(y), x.max(y))
      })
    visible.sort_by((a, b) => a.0.compare(b.0))
    assert_eq(visible.length(), 3)
    for i, (x, y) in [(0.0, 1.0), (3, 5), (5, 10)] {
      close(visible[i].0, x)
      close(visible[i].1, y)
    }
  }
}

///|
test "intersecting odd branches require a region split before orientation" {
  let a = [0.15, 0.7]
  let b = [0.65, 0.2]
  let fs = [a, b, a, b, a, b]
  let net = product_roof(fs, 5)
  let field = SectionField::new(net, Plane(v(0, 0, 3), v(0, 0, 1)), common=true)
  guard field.numerator() is Some(gap) else { fail("Missing gap") }
  guard mixed_branches(net, gap) is Some(lines) else {
    fail("Missing junction")
  }
  assert_eq(lines.length(), 4)
  for line in lines {
    let p = line.edge.at(0)
    let q = line.edge.at(1)
    let m = line.edge.at(0.5)
    let upper = m.y > 3.4
    assert_eq(q.x > p.x, upper)
  }
}

///|
// A second STEP writer rounds heights to twelve decimal places.
// The middle rows lose the sampled multiple zero before the
// complete field deviates by 10⁻¹² mm.
test "rounded stationary graphs retain the exact cut and the two turning folds" {
  let a = [0.1, 0.32, 0.18]
  let b = [0.72, 0.51, 0.69]
  for ratio in [1.0, 0.8, 1.25] {
    let s = product_roof([a, a, b, b, b], 5, ratio~)
    let rounded = @nurbs.surface(
      s.u,
      s.v,
      s.net.map(row => {
        row.map(p => {
          let q = p.point
          { ..p, point: v(q.x, q.y, (q.z * 1.0e12).round() / 1.0e12), }
        })
      }),
    )
    let body = spline_pad("roof", rounded).body()
    close(cut_area(body.section(v(0, 0, 1), 3)), 28.8)
    let lines = []
    assert_true(spline_folds(rounded, v(0, 1, 0), (c, _) => lines.push(c)))
    assert_eq(lines.length(), 2)
  }
}

///|
test "end slopes cannot conceal a change to an interior coefficient" {
  let a = [0.1, 0.32, 0.18]
  let b = [0.72, 0.51, 0.69]
  let s = product_roof([a, a, b, b, b], 5, ratio=0.8)
  let gap = @nurbs.surface(
    s.u,
    s.v,
    s.net.map(row => row.map(p => { ..p, point: v(0, 0, p.point.z - 3), })),
  )
  let graphs = propose_factors(gap, [2, 3], 2, 1, 0.8, boundary=true).unwrap()
  assert_true(verified_factors(gap, graphs, 0.8, false) is Some(_))
  let p = gap.net[5][2]
  gap.net[5][2] = { ..p, point: p.point.add(v(0, 0, 4.0e-12)), }
  assert_true(verified_factors(gap, graphs, 0.8, false) is None)
}
