///|
// Two independently parameterized graphs of Y=2+3X+0.4X³ where X=x/10.
// In the second profile the gap has three known roots in its own parameter.
fn skew_profile(skew : Double, gap : Double) -> @nurbs.Curve raise {
  let x = [0.0, (1.0 + skew) / 2, 1.0]
  let cube = bernstein_product(bernstein_product(x, x), x)
  let coord = bernstein_product(x, Array::make(5, 1.0))
  let diff = bernstein_product([-0.08, 0.14, -0.14, 0.08], Array::make(4, 1.0))
  @nurbs.curve(
    @nurbs.bezier(6),
    coord.mapi((i, z) => {
      point: v(10 * z, 2 + 3 * z + 0.4 * cube[i] + gap * diff[i], 0),
      weight: 1,
    }),
  )
}

///|
fn profile_crossings(a : Curve, b : Curve) -> Array[Double] raise {
  let left = []
  let right = []
  for u in image_spans(a) {
    for w in image_spans(b) {
      u.split_pair(w, left, right)
    }
  }
  let xs : Array[Double] = []
  for i, t in left {
    let p = a.at(t)
    assert_true(near(p, b.at(right[i])))
    if !xs.any(x => (x - p.x).abs() < EPS) {
      xs.push(p.x)
    }
  }
  xs.sort()
  xs
}

///|
test "independent nonlinear profiles retain three shallow crossings through unequal knots" {
  let a = skew_profile(0.54, 0)
  for gap in [0.001, -0.00001] {
    let b = skew_profile(-0.31, gap)
    for (u, w) in [(a, b), (a.insert(0.6), b.elevate().insert(0.33))] {
      for
        (c, d) in [
          (Curve::Rational(u, 0, 1), Curve::Rational(w, 1, 0)),
          (Rational(w, 0.89, 0.1), Rational(u, 0.96, 0.02)),
        ] {
        let xs = profile_crossings(c, d)
        assert_eq(xs.length(), 3)
        for i, t in [0.2, 0.5, 0.8] {
          let expected = 10.0 * t * (1.0 - 0.31 * (1.0 - t))
          assert_true((xs[i] - expected).abs() < EPS, msg=xs[i].to_string())
        }
      }
    }
  }
}

///|
fn profile_pad(c : @nurbs.Curve) -> Body raise {
  let s = @nurbs.surface(
    c.basis,
    @nurbs.bezier(2),
    c.poles.map(p => {
      [0.0, 4, 8].map(y => {
        point: v(p.point.x, y, p.point.y + (if y == 4 { 0.5 } else { -0.5 })),
        weight: p.weight,
      })
    }),
  )
  spline_pad("profile", s).body()
}

///|
test "front and rear high degree folds exchange visibility at all three profile crossings" {
  let front = profile_pad(skew_profile(0.54, 0).insert(0.6))
  for gap in [0.001, -0.00001] {
    let back = profile_pad(skew_profile(-0.31, gap).elevate().insert(0.33)).transform(
      @solid.translation(v(0, 12, 0)),
    )
    let lines = visibility([front, back], v(0, -1, 0)).filter(s => {
      s.face is Some(_)
    })
    let near = lines.filter(s => s.body == 0)
    assert_eq(near.map(s => s.hidden), [false])
    let far = lines.filter(s => s.body == 1)
    assert_eq(far.map(s => s.hidden), [gap > 0, gap < 0, gap > 0, gap < 0])
    for i, t in [0.2, 0.5, 0.8] {
      let expected = 10.0 * t * (1.0 - 0.31 * (1.0 - t))
      let hit = far[i].curve.at(far[i].end)
      assert_true((hit.x - expected).abs() < EPS, msg=hit.x.to_string())
    }
  }
}

///|
test "a partially overlapping elevated rim keeps both overlap ends after projective retiming" {
  let c = skew_profile(0.54, 0)
  let d = @nurbs.curve(
    c.basis,
    c.poles.mapi((i, p) => {
      ..p,
      weight: p.weight * @math.pow(1.4, i.to_double()),
    }),
  ).elevate()
  let a = Curve::Rational(c, 0.12, 0.93)
  let b = Curve::Rational(d, 0.75, 0.03)
  let xs = profile_crossings(a, b)
  assert_eq(xs.length(), 2)
  assert_true((xs[0] - a.at(0).x).abs() < EPS)
  assert_true((xs[1] - b.at(0).x).abs() < EPS)
}

///|
test "nonlinear parameterizations of the same cubic locus have one common interval" {
  let a = Curve::Rational(skew_profile(0.54, 0), 0.15, 0.95)
  let b = Curve::Rational(skew_profile(-0.31, 0), 0.91, 0.08)
  let xs = profile_crossings(a, b)
  assert_eq(xs.length(), 2)
  assert_true((xs[0] - a.at(0).x).abs() < EPS)
  assert_true((xs[1] - b.at(0).x).abs() < EPS)
}

///|
test "a flat crossing survives independent refinement of two profiles" {
  let c = skew_profile(0.54, 0)
  let k = 0.375
  let ds = bernstein_product(bernstein_product([-k, 1 - k], [-k, 1 - k]), [
    -k,
    1 - k,
  ])
  let shift = bernstein_product(ds, [1, 1, 1, 1])
  let d = @nurbs.curve(
      c.basis,
      c.poles.mapi((i, p) => { ..p, point: p.point.add(v(0, shift[i], 0)), }),
    )
    .elevate()
    .insert(0.8)
  let a = Curve::Rational(c.insert(0.1), 0, 1)
  let b = Curve::Rational(d, 1, 0)
  let xs = profile_crossings(a, b)
  assert_eq(xs.length(), 1)
  assert_true((xs[0] - c.at(k).point.x).abs() < EPS, msg=xs[0].to_string())
}

///|
test "a high order outline intersects the oblique ellipse at its interior parameter" {
  // At angle atan(4/3) the ellipse reaches (5,3). The rising
  // polynomial passes through it at t=1/2 and meets no other
  // point of this arc to the right or the left.
  let arc = Curve::Arc(v(3.48, 2, 0), v(2, 0.6, 0), v(0.4, 0.8, 0), 1.3)
  let c = @nurbs.curve(@nurbs.bezier(2), [
    { point: v(4, 2, 0), weight: 1, },
    { point: v(5, 2.75, 0), weight: 1, },
    { point: v(6, 4.5, 0), weight: 1, },
  ])
  let row = c.elevate().elevate().elevate().elevate().elevate()
  let curve = Curve::Rational(row, 1, 0)
  let hits = profile_crossings(curve, arc)
  assert_eq(hits.length(), 1)
  assert_true((hits[0] - 5).abs() < EPS)
  let wall = Curve::Line(v(6, 1, 0), v(6, 5, 0))
  let left = []
  let right = []
  for a in image_spans(curve.reverse()) {
    for b in image_spans(wall) {
      a.split_pair(b, left, right)
    }
  }
  assert_true(!left.is_empty() && left.all(t => t == 1))
}

///|
test "different high degree shapes keep a narrow gap and do not borrow an interior knot" {
  let a = skew_profile(0.54, 0)
  let b = skew_profile(-0.31, 0).elevate().insert(0.46)
  let d = @nurbs.curve(
    b.basis,
    b.poles.map(p => { ..p, point: p.point.add(v(0, 0.000001, 0)), }),
  )
  let paths = profile_crossings(Rational(a, 0, 1), Rational(d, 1, 0))
  assert_true(paths.is_empty())
}

///|
test "a high degree image keeps a turning point near the far rim under weight changes" {
  // Y = (X - 0.91)^2 in three equivalent parameterizations.
  let n = 32
  let r = 0.91
  for scale in [0.92, 1, 1.15] {
    let c = @nurbs.curve(
      @nurbs.bezier(n),
      Array::makei(n + 1, i => {
        let x = i.to_double() / n.to_double()
        let y = x * (i - 1).to_double() / (n - 1).to_double() -
          2.0 * r * x +
          r * r
        { point: v(x, y, 0), weight: @math.pow(scale, i.to_double()), }
      }),
    )
    for path in [Curve::Rational(c, 0, 1), Rational(c, 1, 0)] {
      let spans = image_spans(path)
      assert_eq(spans.length(), 2)
      let p = path.at(spans[0].end)
      assert_true(
        (p.x - r).abs() < 1.0e-9 && p.y.abs() < 1.0e-10,
        msg=p.x.to_string(),
      )
    }
  }
}

///|
test "two coupled image coordinates preserve crossings when the dominant axis changes" {
  let a = skew_profile(0.54, 0)
  let b = skew_profile(-0.31, 0.001)
  // Mix X and Y, then swap the axes. Neither screen coordinate
  // is a shared graph parameter.
  for swap in [true, false] {
    fn profile(c : @nurbs.Curve) -> Curve raise {
      let row = c.poles.map(p => {
        let x = p.point.x + 0.5 * p.point.y
        let y = p.point.y + 0.25 * p.point.x
        @nurbs.Pole::{ ..p, point: if swap { v(y, x, 0) } else { v(x, y, 0) }, }
      })
      Rational(@nurbs.curve(c.basis, row), 0, 1)
    }
    let u = profile(a)
    let w = profile(b)
    let xs = profile_crossings(u, w.reverse())
    assert_eq(xs.length(), 3)
    for i, t in [0.2, 0.5, 0.8] {
      assert_true((w.at(t).x - xs[i]).abs() < EPS)
    }
  }
}

///|
// Both screen coordinates are rational functions of a common
// nonlinear variable. The charts have no common projective clock.
fn perspective_profile(skew : Double, gap : Double) -> @nurbs.Curve raise {
  let c = skew_profile(skew, 0)
  // t(1-t)(t-1/2) vanishes at both ends and the middle.
  let dz = bernstein_product([0.0, -1.0 / 6, 1.0 / 6, 0], [1, 1, 1, 1])
  @nurbs.curve(
    c.basis,
    c.poles.mapi((i, p) => {
      let x = p.point.x
      let y = p.point.y + gap * dz[i]
      let w = 1.0 + 0.07 * x
      { point: v((x + 0.5 * y) / w, (y + 0.25 * x) / w, 0), weight: w, }
    }),
  )
}

///|
test "two independent rational charts of a shared outline keep only the overlap ends" {
  let a = Curve::Rational(perspective_profile(0.54, 0), 0.15, 0.95)
  let b = Curve::Rational(perspective_profile(-0.31, 0).elevate(), 0.91, 0.08)
  for pair in [(a, b), (b, a), (a.reverse(), b.reverse())] {
    let xs = profile_crossings(pair.0, pair.1)
    assert_eq(xs.length(), 2)
    assert_true((xs[0] - a.at(0).x).abs() < EPS)
    assert_true((xs[1] - b.at(0).x).abs() < EPS)
  }
}

///|
test "an interior lobe survives when rational profiles meet again at both ends" {
  let a = Curve::Rational(perspective_profile(0.54, 0), 0, 1)
  let b = Curve::Rational(perspective_profile(-0.31, 0.0001), 1, 0)
  let xs = profile_crossings(a, b)
  assert_eq(xs.length(), 3)
  assert_true((xs[1] - b.at(0.5).x).abs() < EPS)
}

///|
test "a roof behind an independently parameterized matching crown is entirely hidden" {
  let a = profile_pad(perspective_profile(0.54, 0))
  let b = profile_pad(perspective_profile(-0.31, 0).elevate()).transform(
    @solid.translation(v(0, 12, 0)),
  )
  for sign in [-1.0, 1] {
    let lines = visibility([a, b], v(0, sign, 0)).filter(s => s.face is Some(_))
    for i in 0..<2 {
      let contour = lines.filter(s => s.body == i)
      assert_eq(contour.map(s => s.hidden), [
        if i == 0 {
          sign > 0
        } else {
          sign < 0
        },
      ])
    }
  }
}

///|
test "agreement at both ends and all quarter stations does not certify coincidence" {
  let a = Curve::Rational(skew_profile(0.54, 0), 0, 1)
  let c = skew_profile(0, 0)
  let mut delta = [1.0, 1]
  for t in [0.0, 0.25, 0.5, 0.75, 1] {
    delta = bernstein_product(delta, [-t, 1 - t])
  }
  let b = @nurbs.curve(
    c.basis,
    c.poles.mapi((i, p) => {
      ..p,
      point: p.point.add(v(0, 0.003 * delta[i], 0)),
    }),
  )
  let xs = profile_crossings(a, Rational(b, 0, 1))
  assert_eq(xs.length(), 5)
  for i, x in xs {
    assert_true((x - i.to_double() * 2.5).abs() < EPS)
  }
}

///|
test "two almost vertical ends keep their real crossing and common tip" {
  // x = 10(1-(1-t)^n). The cubic and quartic share an upright
  // tangent at x = 10. The second crossing has 1-t = 1/16 on
  // the cubic and 1-t = 1/8 on the quartic.
  fn edge(n : Int32, height : Double) -> Curve raise {
    let c = @nurbs.curve(
      @nurbs.bezier(n),
      Array::makei(n + 1, i => {
        let u = (n - i).to_double() / n.to_double()
        {
          point: v(if i == 0 { 0 } else { 10 }, 2.0 - height * u, 0),
          weight: 1,
        }
      }),
    )
    Rational(c.elevate(), 0, 1)
  }
  let a = edge(3, 2)
  let b = edge(4, 1)
  let xs = profile_crossings(a, b.reverse())
  assert_eq(xs.length(), 2)
  assert_true((xs[0] - 10.0 * (1.0 - 1.0 / 4096)).abs() < EPS)
  assert_true((xs[1] - 10).abs() < EPS)
}
