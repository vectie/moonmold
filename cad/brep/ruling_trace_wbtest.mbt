///|
test "ruling fit preserves stationary parameters at both ends of an asymmetric quadrant" {
  let profile = @nurbs.curve(
    @nurbs.bezier(3),
    [v(8, 0, 0), v(8, 5, 0), v(5, 9, 0), v(0, 9, 0)].map(point => {
      point,
      weight: 1,
    }),
  )
  let w = 2.0 * 0.5.sqrt()
  let q = w / (1.0 + w)
  let k = (1.0 + w) / 3
  fn rail(r : Double, scale : Double) -> @nurbs.Curve raise {
    @nurbs.curve(
      @nurbs.bezier(3),
      [
        (1.0, 0.0, 0.0, 1.0),
        (1.0, q, 1.0 - q, k),
        (q, 1.0, q, k),
        (0.0, 1.0, 1.0, 1.0),
      ].map(t => {
        point: v(t.0 * r + 0.25 * t.2, t.1 * r, t.2),
        weight: scale * t.3,
      }),
    )
  }
  let cell = RulingCell::{
    profile,
    top: @nurbs.curve(
      profile.basis,
      profile.poles.map(p => { ..p, point: p.point.add(v(2, 0, 8)), }),
    ),
    delta: Some(v(2, 0, 8)),
    a: rail(-14, 1.2),
    b: rail(14, 1),
  }
  let out = []
  cell.trace(0, 0.2, 0, 0.125, out)
  let start = out[0].blade
  let end = out[out.length() - 1].blade
  assert_eq(start[0].point.y, start[1].point.y)
  assert_eq(end[2].point.y, end[3].point.y)
  // This quadrant has one real internal extremum near its last knot.
  let mut count = 0
  for block in out {
    let c = Curve::Rational(@nurbs.curve(@nurbs.bezier(3), block.blade), 0, 1)
    for t in c.extrema(v(0, 1, 0)) {
      if t > 0 && t < 1 {
        count += 1
        assert_true((c.at(t).x - 0.11765).abs() < 1.0e-5)
      }
    }
  }
  assert_eq(count, 1)
}
