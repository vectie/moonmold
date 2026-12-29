///|
test "tensor surface on weighted quarter cylinder" {
  let row = [@solid.v(2, 0, 0), @solid.v(2, 2, 0), @solid.v(0, 2, 0)]
  let surface = @nurbs.surface(
    @nurbs.bezier(2),
    @nurbs.bezier(1),
    row.mapi((i, p) => {
      [0.0, 6.0].map(z => {
        point: { ..p, z, },
        weight: if i == 1 {
          0.5.sqrt()
        } else {
          1
        },
      })
    }),
  )
  let (left, right) = surface.split(0.4)
  for i in 0..<=10 {
    let u = i.to_double() / 10
    let t = 1.0 - u
    let j = surface.at(u, t)
    let (k, h) = j.curvature()
    assert_true(k.abs() < 1.0e-12 && (h + 0.25).abs() < 1.0e-12)
    let (x, y) = surface.project(j.point.add(j.normal().scale(0.1)))
    assert_true((x - u).abs() + (y - t).abs() < 1.0e-8)
    let q = if u < 0.4 {
      left.at(u / 0.4, t)
    } else {
      right.at((u - 0.4) / 0.6, t)
    }
    assert_true(j.point.sub(q.point).length() < 1.0e-12)
    assert_true(j.point.sub(surface.iso(u).at(t).point).length() < 1.0e-12)
  }
}

///|
test "inverting either arm of a folded knot span after transposition" {
  let sheet = @nurbs.surface(
    @nurbs.bezier(2),
    @nurbs.bezier(1),
    [10.0, -10, 10].mapi((i, x) => {
      let h = [0.2, -0.325, 0.15][i]
      [0.0, 1].map(t => {
        point: @solid.v(x, 8 * t, 2 + x * t / 10 + h),
        weight: 1,
      })
    }),
  )
  for u in [0.2, 0.25, 0.75, 0.8] {
    for w in [0.2, 0.5, 0.8] {
      let p = sheet.at(u, w).point
      let (x, y) = sheet.project(p)
      let (v, t) = sheet.transpose().project(p)
      assert_true((u - x).abs() + (y - w).abs() < 1.0e-10)
      assert_true((u - t).abs() + (v - w).abs() < 1.0e-10)
    }
  }
}

///|
test "doubly curved saddle has mixed derivatives and negative Gaussian curvature" {
  let b = @nurbs.bezier(1)
  let s = @nurbs.surface(
    b,
    b,
    [-1.0, 1].map(x => {
      [-1.0, 1].map(y => { point: @solid.v(x, y, x * y), weight: 1, })
    }),
  )
  let j = s.at(0.5, 0.5)
  assert_eq(j.duv.z, 4.0)
  assert_eq(j.curvature(), (-1.0, 0.0))
  let moved = s.placed(@solid.translation(@solid.v(1, 2, 3)))
  let (x, y) = moved.project(@solid.v(1.5, 1.5, 2.75))
  assert_true((x - 0.75).abs() + (y - 0.25).abs() < 1.0e-10)
}

///|
test "uneven chord fit preserves samples and tangent continuity" {
  let points = [
    @solid.v(0, 0, 0),
    @solid.v(1, 2, 0),
    @solid.v(4, 2, 3),
    @solid.v(6, 5, 4),
  ]
  let (c, ts) = @nurbs.interpolate(points)
  for i, t in ts {
    assert_true(c.at(t).point.sub(points[i]).length() < 1.0e-12)
    assert_true(
      c.at(t - 1.0e-9).tangent.sub(c.at(t + 1.0e-9).tangent).length() < 1.0e-5,
    )
  }
  assert_true(
    try {
      ignore(@nurbs.interpolate([points[0], points[0]]))
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(@nurbs.basis(2, [0, 0, 0, 0.5, 0.5, 0.5, 1, 1, 1]))
      false
    } catch {
      _ => true
    },
  )
}
