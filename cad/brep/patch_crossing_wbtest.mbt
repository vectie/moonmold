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
