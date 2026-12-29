///|
// Five vanishing factors in three directions, with the middle
// root stationary along its full length.
fn meeting_tracks(t : Double) -> Array[Array[Double]] {
  let a = [0.4 - 0.5 * t, 0.45 + 0.5 * (1 - t)]
  let b = [0.4, 0.45]
  let c = [0.4 + 0.5 * t, 0.45 - 0.5 * (1 - t)]
  [a, b, b, b, c]
}

///|
test "three odd roots through one point leave six independent sectors" {
  let fs = meeting_tracks(0.5)
  let roof = product_roof(fs, 5)
  let flat = product_roof(fs, 0)
  let d = Sheet::Net(roof).divide(Net(flat))
  assert_eq(d.seams.length(), 6)
  assert_true(d.tangencies.is_empty())
  assert_eq(d.first.length(), 6)
  assert_eq(d.second.length(), 6)
  let areas = d.second.map(p => p.area_mm2)
  areas.sort()
  for i, x in [5.0, 5, 5, 5, 24, 36] {
    close(areas[i], x)
  }
  for seam in d.seams {
    let c = seam.edge
    let joint = v(5, 3.4, 3)
    assert_true(near(c.at(0), joint) || near(c.at(1), joint))
    assert_true(c.matches_pcurve(roof, seam.first))
    assert_true(c.matches_pcurve(flat, seam.second))
  }
  for second in [false, true] {
    let pieces = if second { d.second } else { d.first }
    let selected = pieces.filter(p => {
      let u = p.label_uv.x
      let v = p.label_uv.y
      fs.fold(init=1.0, (x, f) => x * (v - view_value(f, u))) > 0
    })
    assert_eq(selected.length(), 3)
    assert_eq(d.retain(second, selected.map(p => p.key)).length(), 3)
  }
}

///|
test "two crossings at one station preserve the outgoing material side" {
  for gain in [5.0, -5] {
    for (t, ratio) in [(0.5, 1.0), (0.4, 0.8), (0.58, 1.25)] {
      let s = product_roof(meeting_tracks(t), gain, ratio~)
      let body = spline_pad("fan", s).body()
      for n in [-1.0, 1] {
        let loops = body.section(v(0, 0, n), 3 * n)
        assert_eq(loops.length(), 3)
        close(cut_area(loops), if gain > 0 { 46 } else { 34 })
      }
    }
  }
}

///|
test "a stationary inflection between two turning folds gives four profile arms" {
  let s = product_roof(meeting_tracks(0.5), 5)
  let lines = []
  assert_true(spline_folds(s, v(0, 1, 0), (c, _) => lines.push(c)))
  assert_eq(lines.length(), 4)
  for c in lines {
    close((c.at(1).x - c.at(0).x).abs(), 5)
    for k in 0..<=10 {
      let p = c.at(k.to_double() / 10)
      let u = p.x / 10
      close(
        (p.y / 8 - 0.4 - 0.05 * u).abs(),
        0.5 * (u - 0.5).abs() * 0.6.sqrt(),
      )
    }
  }
}

///|
test "four concurrent cuts reverse orientation after three encounters" {
  let a = [0.1, 0.75]
  let b = [0.3, 0.55]
  let c = [0.5, 0.35]
  let d = [0.7, 0.15]
  let fs = [a, b, c, c, c, d]
  let net = product_roof(fs, -5)
  let split = Sheet::Net(net).divide(Net(product_roof(fs, 0)))
  assert_eq(split.seams.length(), 8)
  assert_eq(split.first.length(), 8)
  assert_eq(split.second.length(), 8)
  for sign in [1.0, -1] {
    let s = product_roof(fs, sign * 5)
    let loops = spline_pad("four", s).body().section(v(0, 0, 1), 3)
    assert_eq(loops.length(), 4)
    close(cut_area(loops), if sign > 0 { 64 } else { 16 })
  }
}

///|
test "a quadratic meeting of two cuts pinches the middle strip into two faces" {
  let a = [0.38, 0.42]
  let b = [0.63, 0.15, 0.67]
  let fs = [a, a, a, b]
  for ratio in [1.0, 0.8, 1.25] {
    let s = product_roof(fs, -5, ratio~)
    let flat = product_roof(fs, 0, ratio~)
    let d = Sheet::Net(s).divide(Net(flat))
    assert_eq(d.seams.length(), 4)
    assert_eq(d.first.length(), 4)
    assert_eq(d.second.length(), 4)
    for dir in [1.0, -1] {
      let loops = spline_pad("strip", s).body().section(v(0, 0, dir), 3 * dir)
      assert_eq(loops.length(), 2)
      close(cut_area(loops), 80.0 / 12)
    }
  }
}

///|
test "the same pair of cuts inside a larger arrangement keeps its own labels" {
  // The first two roots exchange places while the third stays above.
  let a = [0.1, 0.6]
  let b = [0.6, 0.1]
  let c = [0.8, 0.82]
  let fs = [a, b, b, b, c]
  let s = product_roof(fs, 5)
  let d = Sheet::Net(s).divide(Net(product_roof(fs, 0)))
  assert_eq(d.seams.length(), 5)
  assert_eq(d.first.length(), 5)
  assert_eq(d.second.length(), 5)
  let loops = spline_pad("independent", s).body().section(v(0, 0, 1), 3)
  assert_eq(loops.length(), 3)
  close(cut_area(loops), 35.2)
}

///|
test "a lifted or lowered middle pole distinguishes clearance, touch and two crossings" {
  let a = [0.38, 0.42]
  for (delta, edges) in [(0.0001, 2), (0.0, 4), (-0.0001, 6)] {
    let b = [0.63 + delta, 0.15 + delta, 0.67 + delta]
    let s = product_roof([a, a, a, b], -5)
    let field = SectionField::new(s, Plane(v(0, 0, 3), v(0, 0, 1)), common=true)
    let gap = field.numerator().unwrap()
    guard mixed_branches(s, gap) is Some(lines) else { fail("Lost close cuts") }
    assert_eq(lines.length(), edges)
    if edges == 6 {
      let lens = lines.filter(line => {
        let c = line.edge
        (c.at(0).x - 5).abs() < 0.11 && (c.at(1).x - 5).abs() < 0.11
      })
      assert_eq(lens.length(), 2)
      for line in lens {
        close((line.edge.at(0).x - line.edge.at(1).x).abs(), 0.2)
      }
    }
  }
}

///|
test "a quadratic departure cannot excuse an intersection farther along the trim" {
  fn path(ys : Array[Double]) raise {
    @nurbs.curve(
      @nurbs.bezier(3),
      ys.mapi((i, y) => { point: v(i.to_double() / 3, y, 0), weight: 1, }),
    )
  }
  let a = path([0, 0, 0.1, 0.4])
  fn returns(c : @nurbs.Curve) raise {
    @nurbs.curve(c.basis, c.poles.rev())
  }
  assert_true(separated_graph_arms(a, returns(path([0, 0, 0.2, 0.55]))))
  assert_false(separated_graph_arms(a, returns(path([0, 0, 0.2, 0.3]))))
  assert_false(separated_graph_arms(a, returns(a)))
}

///|
test "a pair exchanging inside a refined weighted chart keeps its five seam pieces" {
  let a = [0.1, 0.6]
  let b = [0.6, 0.1]
  let c = [0.8, 0.82]
  let fs = [a, b, b, b, c]
  fn build(gain : Double) raise {
    product_roof(fs, gain, ratio=0.8)
    .refine(along_u=true, knot=0.375)
    .refine(along_u=false, knot=0.42)
  }
  let d = Sheet::Net(build(5)).divide(Net(build(0)))
  assert_eq(d.seams.length(), 5)
  assert_eq(d.first.length(), 5)
  assert_eq(d.second.length(), 5)
}

///|
test "three simple branches meeting in a single singular point close three regions" {
  let f = meeting_tracks(0.5)
  let fs = [f[0], f[1], f[4]]
  let s = product_roof(fs, 5)
  let split = Sheet::Net(s).divide(Net(product_roof(fs, 0)))
  assert_eq(split.seams.length(), 6)
  assert_eq(split.first.length(), 6)
  assert_eq(split.second.length(), 6)
  let loops = spline_pad("triple", s).body().section(v(0, 0, 1), 3)
  assert_eq(loops.length(), 3)
  close(cut_area(loops), 46)
}

///|
test "a barely resolved stationary gap cannot authorize a tangential join" {
  let a = [0.38, 0.40, 0.42]
  let b = [0.63, 0.15, 0.67]
  let s = product_roof([a, a, a, b], -5)
  fn graph(row : Array[Double], order : Int32) {
    RootGraph::{ a: [1, 1, 1], b: row, order, positive: true, }
  }
  for delta in [4.0e-13, -4.0e-13] {
    let gs = [graph(a, 3), graph(b.map(v => v + delta), 1)]
    assert_true(orient_factors(s, gs, false, false, false) is None)
  }
}

///|
test "a curved pair exchanges positions below a third branch" {
  // Two roots exchange places below the third. All share a
  // quadratic centreline, so the first tangent alone is insufficient.
  let a = [0.1, 0.4, 0.6]
  let b = [0.6, 0.4, 0.1]
  let c = [0.8, 0.86, 0.82]
  let fs = [a, b, b, b, c]
  let s = product_roof(fs, 5)
  let d = Sheet::Net(s).divide(Net(product_roof(fs, 0)))
  assert_eq(d.seams.length(), 5)
  assert_eq(d.first.length(), 5)
  assert_eq(d.second.length(), 5)
  let loops = spline_pad("curved", s).body().section(v(0, 0, 1), 3)
  assert_eq(loops.length(), 3)
  close(cut_area(loops), 20 + 80.0 * (1 - (0.8 + 0.86 + 0.82) / 3))
}

///|
test "a three-way crossing with simple arms has two turning folds in each half" {
  let f = meeting_tracks(0.5)
  let s = product_roof([f[0], f[1], f[4]], 5)
  let lines = []
  assert_true(spline_folds(s, v(0, 1, 0), (c, _) => lines.push(c)))
  assert_eq(lines.length(), 4)
  for c in lines {
    close((c.at(1).x - c.at(0).x).abs(), 5)
    let p = c.at(0.5)
    let u = p.x / 10
    close((p.y / 8 - 0.4 - 0.05 * u).abs(), 0.5 * (u - 0.5).abs() / 3.0.sqrt())
  }
}

///|
test "moving a three-way vertex apart creates a selectable triangular region" {
  let a = [0.15, 0.70]
  let b = [0.43, 0.48]
  let c = [0.65, 0.20]
  let fs = [a, b, b, b, c]
  let s = product_roof(fs, 5)
  let d = Sheet::Net(s).divide(Net(product_roof(fs, 0)))
  assert_eq(d.seams.length(), 9)
  assert_eq(d.first.length(), 7)
  assert_eq(d.second.length(), 7)
  let inner = d.second.filter(p => p.key.rim.is_empty())
  assert_eq(inner.length(), 1)
  close(inner[0].area_mm2, 0.144)
  assert_eq(d.retain(true, [inner[0].key]).length(), 1)
}
