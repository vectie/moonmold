///|
test "certify a nonlinear speed change across unrelated knot partitions" {
  fn p(x : Double, y : Double) -> @nurbs.Pole {
    { point: v(x, y, 0), weight: 1, }
  }
  // A(t)=(t,t²), B(s)=A((s+s²)/2). Only the middle pole
  // of B departs from the exact quartic, inside model tolerance.
  let a = @nurbs.curve(@nurbs.bezier(2), [p(0, 0), p(0.5, 0), p(1, 1)]).insert(
    0.31,
  )
  fn fit(d : Double) -> @nurbs.Curve raise {
    @nurbs.curve(@nurbs.bezier(4), [
      p(0, 0),
      p(0.125, 0),
      p(1.0 / 3, 1.0 / 24 + d),
      p(0.625, 0.25),
      p(1, 1),
    ])
    .insert(0.27)
    .insert(0.79)
  }
  let close = fit(EPS * 1.25)
  assert_false(equivalent_path(a, close))
  assert_true(sheet_boundaries_agree([a], [close]))
  assert_true(sheet_boundaries_agree([close], [a]))
  let changed = fit(EPS * 4)
  assert_false(sheet_boundaries_agree([a], [changed]))
  assert_false(sheet_boundaries_agree([changed], [a]))
}

///|
test "the two chord departures share one distance budget" {
  fn bow(y : Double) -> @nurbs.Curve raise {
    @nurbs.curve(
      @nurbs.bezier(3),
      [v(0, 0, 0), v(1, y, 0), v(2, y, 0), v(3, 0, 0)].map(point => {
        point,
        weight: 1.0,
      }),
    )
  }
  let a = bow(0.9 * EPS)
  let b = bow(-0.9 * EPS)
  assert_true(straight_portion(a) && straight_portion(b))
  assert_false(sheet_boundaries_agree([a], [b]))
  assert_true(sheet_boundaries_agree([a], [bow(-0.2 * EPS)]))
}

///|
test "bounded patch differences reject lobes hidden from the rim and midlines" {
  let cubic = @nurbs.bezier(3)
  // h(t) = 3t(1-t)(1-2t), max |h| = 1/sqrt(12). Thus the signed
  // displacement k h(u) h(v) has zero mean and maximum |k|/12.
  fn saddle(k : Double) -> @nurbs.Surface raise {
    let h = [0.0, 1, -1, 0]
    @nurbs.surface(
      cubic,
      cubic,
      h.mapi((i, u) => {
        h.mapi((j, w) => {
          point: v(i.to_double(), j.to_double(), k * u * w),
          weight: 1,
        })
      }),
    )
  }
  fn divide(s : @nurbs.Surface, t : Double) -> @nurbs.Surface raise {
    let rows = s.net.map(row => @nurbs.curve(s.v, row).insert(t))
    @nurbs.surface(s.u, rows[0].basis, rows.map(r => r.poles))
  }
  let flat = saddle(0)
  let close = saddle(10 * EPS)
  let changed = saddle(16 * EPS)
  assert_false(bounded_net(flat, close))
  assert_true(equivalent_patch(flat, close))
  assert_false(equivalent_patch(flat, changed))
  let left = divide(flat, 0.23)
  let right = divide(close.transpose(), 0.71).transpose()
  assert_true(equivalent_patch(left, right))
  assert_false(equivalent_patch(left, divide(changed, 0.47)))
}

///|
test "a rational interior weight cannot move a patch invisibly" {
  let basis = @nurbs.bezier(2)
  fn panel(w : Double) -> @nurbs.Surface raise {
    @nurbs.surface(
      basis,
      basis,
      Array::makei(3, i => {
        Array::makei(3, j => {
          let middle = i == 1 && j == 1
          {
            point: v(i.to_double(), j.to_double(), if middle { 1.0 } else { 0 }),
            weight: if middle {
              w
            } else {
              1
            },
          }
        })
      }),
    )
  }
  let a = panel(1.2)
  let b = panel(1.2 + 1.0e-8)
  let c = panel(1.2 + 2.0e-6)
  assert_false(same_support(Spline(a), Spline(b)))
  assert_true(equivalent_patch(a, b))
  assert_true(equivalent_patch(b, a))
  assert_false(equivalent_patch(a, c))
}
