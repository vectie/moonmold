///|
// x = 8(2t-1)^2, y = x²/8. Both directions of the same
// parabola occur on a single polynomial span.
test "both passes of a returning trim share a middle interval" {
  let x = [1.0, -1, 1]
  let y = bernstein_product(x, x)
  let xs = bernstein_product(x, [1.0, 1, 1])
  let net = @nurbs.curve(
    @nurbs.bezier(4),
    xs.mapi((i, a) => { point: v(8 * a, 8 * y[i], a * 4), weight: 1, }),
  )
  let a = Curve::Rational(net, 0, 1)
  for b in [Curve::Rational(net, 0.625, 0.875), Rational(net, 0.875, 0.625)] {
    let left = []
    let right = []
    for u in a.trim_spans() {
      for w in b.trim_spans() {
        u.common(w, left, right)
      }
    }
    assert_eq(trim_union(right), [(0.0, 1.0)])
    let spans = trim_union(left)
    assert_eq(spans.length(), 2)
    for i, (lo, hi) in [(0.125, 0.375), (0.625, 0.875)] {
      close(spans[i].0, lo)
      close(spans[i].1, hi)
    }
  }
}

///|
// s increases strictly even with two controls in reverse order.
// X = 10 s³ has a vertical tangent at the start.
fn steep_chart(row : Array[Double], tilt~ : Double = 0) -> @nurbs.Curve raise {
  let x = bernstein_product(row, bernstein_product(row, row))
  let y = bernstein_product(row, Array::make(2 * row.length() - 1, 1.0))
  @nurbs.curve(
    @nurbs.bezier(x.length() - 1),
    x.mapi((i, a) => {
      point: v(10 * (a + tilt * (y[i] - a)), 2 * y[i] + 2, 0),
      weight: 1,
    }),
  )
}

///|
test "a steep shared profile with reversed controls keeps just its limits" {
  let a = Curve::Rational(steep_chart([0.0, 0.97, 0.03, 1]), 0, 1)
  let b = Curve::Rational(steep_chart([0.0, 0.2, 1]), 1, 0)
  for (c, d) in [(a, b), (b.reverse(), a.reverse())] {
    let xs = profile_crossings(c, d)
    assert_eq(xs.length(), 2)
    close(xs[0], 0)
    close(xs[1], 10)
  }
}

///|
test "a screen clips the front of two steep profiles over its own width" {
  let front = profile_pad(steep_chart([0.0, 0.97, 0.03, 1], tilt=0.0001))
  let back = profile_pad(steep_chart([0.0, 0.2, 1], tilt=0.0001)).transform(
    @solid.translation(v(0, 12, 0)),
  )
  let screen = block("screen", 2, 1, 6)
    .transform(@solid.translation(v(3, -2, 0)))
    .body()
  for sign in [-1.0, 1] {
    let lines = visibility([front, back, screen], v(0, sign, 0)).filter(s => {
      s.face is Some(_)
    })
    let first = lines.filter(s => s.body == 0)
    let second = lines.filter(s => s.body == 1)
    if sign < 0 {
      assert_eq(first.map(s => s.hidden), [false, true, false])
      close(first[1].curve.at(first[1].start).x, 3)
      close(first[1].curve.at(first[1].end).x, 5)
      assert_eq(second.map(s => s.hidden), [true])
    } else {
      assert_eq(first.map(s => s.hidden), [true])
      assert_eq(second.map(s => s.hidden), [false])
    }
  }
}

///|
test "a true reversal cannot become a spline pad" {
  let folded = steep_chart([0.0, 1.2, -0.2, 1], tilt=0.0001)
  assert_true((Some(profile_pad(folded)) catch { _ => None }) is None)
}

///|
test "a self-crossing trim shares only the selected tail of its loop" {
  let basis = @nurbs.bezier(3)
  // The two visits at 1/4 and 3/4 share only the node. Match
  // the tail from the second visit without swallowing the loop.
  let ps = bernstein_controls(
    Array::makei(4, i => {
      let t = i.to_double() / 3
      let x = 16.0 * (t - 0.25) * (t - 0.75)
      v(x, x * (t - 0.5), x * 0.4)
    }),
  )
  let a = @nurbs.curve(basis, ps.map(point => { point, weight: 1, }))
  let full = Curve::Rational(a, 0, 1)
  for (p, q) in [(0.25, 0.0), (0.75, 1.0)] {
    let part = Curve::Rational(a.elevate(), q, p)
    let left = []
    let right = []
    for u in full.trim_spans() {
      for w in part.trim_spans() {
        u.common(w, left, right)
      }
    }
    guard trim_union(left) is [(x, y)] else { fail("Expected one tail") }
    close(x, p.min(q))
    close(y, p.max(q))
    assert_eq(trim_union(right), [(0.0, 1.0)])
  }
}
