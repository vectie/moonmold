///|
// A tilted aperture crosses U=0.4 and V=0.6. Neither the four
// outer walls nor the four walls of the opening own a face split.
test "clip both sets of knot lines against the material and preserve the opening" {
  let b = @nurbs.basis(1, [0, 0, 0.4, 1, 1])
  let c = @nurbs.basis(1, [0, 0, 0.6, 1, 1])
  let sheet = @nurbs.surface(
    b,
    c,
    [0.0, 4, 10].map(x => {
      [0.0, 6, 10].map(y => { point: v(x, y, 0), weight: 1.0, })
    }),
  )
  let corners = [(0.18, 0.4), (0.65, 0.3), (0.75, 0.7), (0.28, 0.8)]
  let hole = SheetLoop::{
    name: "slot",
    outer: false,
    edges: corners.mapi((i, p) => {
      let q = corners[(i + 1) % 4]
      @nurbs.curve(@nurbs.bezier(1), [
        { point: v(p.0, p.1, 0), weight: 1, },
        { point: v(q.0, q.1, 0), weight: 1, },
      ])
    }),
  }
  let points = [(0.18, 0.0), (0.0, 0.18), (-0.18, 0.0), (0.0, -0.18)]
  fn round_hole(x : Double, y : Double) -> SheetLoop raise {
    {
      name: "bore",
      outer: false,
      edges: points.mapi((i, p) => {
        let q = points[(i + 1) % 4]
        @nurbs.curve(@nurbs.bezier(2), [
          { point: v(x + p.0, y + p.1, 0), weight: 1.0, },
          { point: v(x + p.0 + q.0, y + p.1 + q.1, 0), weight: 0.5.sqrt(), },
          { point: v(x + q.0, y + q.1, 0), weight: 1.0, },
        ])
      }),
    }
  }
  let round_volume = (100.0 - 1.8 * 1.8 * @math.PI) * 1.5
  for
    (slot, volume, x, y) in [
      (hole, 120.3, 4.0, 6.0),
      (round_hole(0.5, 0.5), round_volume, 5.0, 5.0),
      (round_hole(0.75, 0.3), round_volume, 7.5, 3.0),
    ] {
    guard normal_skin("test", sheet, 1.5, 0.001, loops=[slot]).form
      is Boundary(body) else {
      fail("missing plate")
    }
    let before = body.faces.length()
    let divided = subdivide_knots(body, [0, 1])
    assert_eq(divided.active.length(), 8)
    assert_eq(body.faces.length(), before)
    assert_eq(divided.body.faces.length(), before + 6)
    assert_true((divided.body.properties().volume_mm3 - volume).abs() < 1.0e-7)
    let forward = body.sheet_correspondence(divided.body)
    let reverse = divided.body.sheet_correspondence(body)
    assert_eq(forward.length(), divided.owners.length())
    assert_eq(reverse.length(), divided.owners.length())
    for i, j in divided.owners {
      assert_true(forward.contains((j, i)) && reverse.contains((i, j)))
    }
    for i in divided.active {
      let f = divided.body.faces[i]
      let d = divided.body.patch(f).domain()
      assert_false(
        d.contains(v(x, y, if divided.owners[i] == 0 { 0 } else { 1.5 })),
      )
      assert_eq(f.sources, body.faces[divided.owners[i]].sources)
    }
  }
}

///|
// An independently projected trim vertex can land on either side
// of the same repeated knot, in either traversal direction.
test "a recovered edge ends on its existing knot without a sliver" {
  let c = @nurbs.curve(@nurbs.basis(2, [0, 0, 0, 0.4, 0.4, 1, 1, 1]), [
    { point: v(0, 0, 0), weight: 1.0, },
    { point: v(1, 1, 0), weight: 1.25, },
    { point: v(2, 1, 0), weight: 1.0, },
    { point: v(3, 1, 0), weight: 1.25, },
    { point: v(4, 0, 0), weight: 1.0, },
  ])
  for (first, last) in [(0.0, 0.4 + 4.0e-14), (0.4 - 4.0e-14, 1.0)] {
    for (lo, hi) in [(first, last), (last, first)] {
      let edge = Curve::Rational(c, lo, hi)
      let part = recovery_spans(edge)[0]
      assert_eq(part.poles.length(), 3)
      for t in [0.0, 0.5, 1.0] {
        assert_true(near(part.at(t).point, edge.at(t)))
      }
    }
  }
  let distinct = recovery_spans(Rational(c, 0, 0.4001))[0]
  assert_eq(distinct.poles.length(), 5)
}
