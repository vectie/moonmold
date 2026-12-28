///|
test "rational restrictions agree on unequal knot intervals in both directions" {
  let basis = @nurbs.basis(3, [0, 0, 0, 0, 0.19, 0.65, 0.65, 1, 1, 1, 1])
  let curve = @nurbs.curve(
    basis,
    Array::makei(7, i => {
      let x = i.to_double()
      { point: @solid.v(x, x * x, x / 4), weight: 1 + x / 9, }
    }),
  )
  for (a, b) in [(0.07, 0.91), (1.0, 0.19), (0.65, 0.1)] {
    let pieces = curve.spans(a, b)
    assert_true(pieces.length() >= 2)
    for (u, w, poles) in pieces {
      let q = @nurbs.curve(@nurbs.bezier(3), poles)
      for t in [0.0, 0.1, 0.51, 0.85, 1] {
        let expected = curve.at(a + (b - a) * (u + (w - u) * t))
        assert_true(expected.point.sub(q.at(t).point).length() < 1.0e-10)
        assert_true(
          expected.tangent
          .scale((b - a) * (w - u))
          .sub(q.at(t).tangent)
          .length() <
          1.0e-9,
        )
      }
    }
  }
}

///|
test "saturated spans reuse exactly the local controls except on a clipped end" {
  let knots = [0.0, 0, 0, 0.2, 0.2, 0.7, 0.7, 1, 1, 1]
  let poles = Array::makei(7, i => {
    let x = i.to_double()
    @nurbs.Pole::{
      point: @solid.v(x / 7, x * x / 11, x / 3),
      weight: 1 + x / 7,
    }
  })
  let c = @nurbs.curve(@nurbs.basis(2, knots), poles)
  let spans = c.spans(0, 1)
  assert_eq(spans.length(), 3)
  let back = c.spans(1, 0)
  for i, part in spans {
    assert_true(part.2 == poles[2 * i:2 * i + 3].to_owned())
    assert_true(back[2 - i].2 == part.2.rev())
  }
  let cut = c.spans(0.1, 0.9)
  assert_true(cut[1].2 == spans[1].2)
  assert_true(cut[0].2[0].point.sub(c.at(0.1).point).length() < 1.0e-12)
  assert_true(cut[2].2[2].point.sub(c.at(0.9).point).length() < 1.0e-12)
}
