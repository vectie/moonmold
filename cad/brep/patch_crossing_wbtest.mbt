///|
test "a quadratic crossing the same patch twice needs both roots" {
  let s = @nurbs.surface(
    @nurbs.bezier(1),
    @nurbs.bezier(1),
    [0.0, 1.0].map(u => [0.0, 1.0].map(t => { point: v(u, t, 0), weight: 1, })),
  )
  fn parabola(b : Double) -> @nurbs.Curve raise {
    @nurbs.curve(
      @nurbs.bezier(2),
      [b, b - 0.5, b].mapi((i, z) => {
        point: v(i.to_double() / 2, 0.36, z),
        weight: 1,
      }),
    )
  }
  let hits = []
  patch_crossings(s, parabola(0.1875), p => hits.push(p))
  hits.sort_by((a, b) => a.z.compare(b.z))
  assert_eq(hits.length(), 2)
  for i, t in [0.25, 0.75] {
    assert_true(hits[i].sub(v(t, 0.36, t)).length() < 1.0e-10)
  }
  // At the double root a transverse branch must not be invented.
  assert_true(
    try {
      patch_crossings(s, parabola(0.25), _ => ())
      false
    } catch {
      _ => true
    },
  )
}

///|
test "a rational boundary can touch and pierce the same patch" {
  let s = @nurbs.surface(
    @nurbs.bezier(1),
    @nurbs.bezier(1),
    [0.0, 1.0].map(u => [0.0, 1.0].map(t => { point: v(u, t, 0), weight: 1, })),
  )
  // x = 2t/(1+t), z = (x-1/4)^2(x-3/4).
  let heights = [-3.0 / 64, 19.0 / 192, -11.0 / 64, 9.0 / 64]
  let c = @nurbs.curve(
    @nurbs.bezier(3),
    heights.mapi((i, h) => {
      point: v(i.to_double() / 3, 0.36, h),
      weight: [1.0, 2, 4, 8][i],
    }),
  )
  let hits = []
  let turns = []
  patch_crossings(s, c, p => hits.push(p), touch=p => {
    turns.push(p)
    hits.push(p)
  })
  assert_eq(turns.length(), 1)
  hits.sort_by((a, b) => a.z.compare(b.z))
  assert_eq(hits.length(), 2)
  assert_true(hits[0].sub(v(0.25, 0.36, 1.0 / 7)).length() < 1.0e-11)
  assert_true(hits[1].sub(v(0.75, 0.36, 0.6)).length() < 1.0e-11)
}
