///|
// With x=u-h and w=v-1/2-x/8, the cut is
// k x^4 + x²w/8 - (1+x²) w² + skew w³ = 0.
fn tangent_roof(h : Double, k : Double, skew : Double) -> @nurbs.Surface raise {
  let x = Poly([-h, 1])
  let y = Poly([-0.5]).plus(x.scale(-0.125))
  let a = Poly([1.0]).plus(x.square())
  let b = x.square().scale(0.125)
  let rows = [
    x
    .square()
    .square()
    .scale(k)
    .plus(b.times(y))
    .plus(a.times(y.square()).scale(-1))
    .plus(y.square().times(y).scale(skew)),
    b.plus(a.times(y).scale(-2)).plus(y.square().scale(3 * skew)),
    a.scale(-1).plus(y.scale(3 * skew)),
    Poly([skew]),
  ]
  let coeff = []
  for r in rows {
    coeff.append(r.0)
    coeff.append(Array::make(5 - r.0.length(), 0.0))
  }
  let net = Net::from_power(Poly(coeff), 5).transpose()
  @nurbs.surface(
    @nurbs.bezier(4),
    @nurbs.bezier(3),
    net.0.mapi((i, row) => {
      row.mapi((j, z) => {
        point: v(10 * i.to_double() / 4, 8 * j.to_double() / 3, 4 + z),
        weight: 0.75,
      })
    }),
  )
}

///|
test "two tangent lobes stay separate on a tilted, refined chart" {
  for (h, k, skew) in [(0.375, 0.375, 0.25), (0.625, 0.5, -0.375)] {
    let roof = tangent_roof(h, k, skew).refine(along_u=true, knot=h)
    let plane = @nurbs.surface(
      roof.u,
      roof.v,
      roof.net.map(row => {
        row.map(p => { ..p, point: v(p.point.x, p.point.y, 4), })
      }),
    )
    let split = Sheet::Net(plane.transpose()).divide(Net(roof))
    assert_eq(split.seams.length(), 4)
    assert_eq(split.first.length(), 4)
    assert_eq(split.second.length(), 4)
    for seam in split.seams {
      assert_true(seam.edge.matches_pcurve(plane.transpose(), seam.first))
      assert_true(seam.edge.matches_pcurve(roof, seam.second))
      let tip = v(10 * h, 4, 4)
      assert_true(near(seam.edge.at(0), tip) != near(seam.edge.at(1), tip))
    }
    let frame = @solid.ry(23).then(@solid.translation(v(3, -2, 11)))
    let body = spline_pad("contact", roof).transform(frame).body()
    for sign in [1.0, -1] {
      let loops = body.section(
        frame.z.scale(sign),
        sign * (4 + frame.z.dot(frame.origin)),
      )
      assert_eq(loops.length(), 2)
      for ring in loops {
        assert_true(ring.signed_area_mm2 > 0)
        assert_true(
          split.first.any(region => {
            (region.area_mm2 - ring.signed_area_mm2).abs() < 1.0e-6
          }),
        )
        assert_eq(
          ring.edges.filter(e => e.sources.contains("contact/top")).length(),
          2,
        )
      }
    }
  }
}

///|
test "equal curvature has no second order arm ordering" {
  let refused = try {
    ignore(greater_bend(Some(0.125), Some(0.125)))
    false
  } catch {
    _ => true
  }
  assert_true(refused)
}

///|
// A tangent section in plan can have an ordinary cusp in
// projection. Check the analytic x derivative at every sample.
test "a weighted quartic roof carries the entire side silhouette through its cusp" {
  let r = 1.5
  let surface = @nurbs.surface(
    @nurbs.bezier(4),
    @nurbs.bezier(3),
    Array::makei(5, i => {
      let w = [1.0, r, r * r, r * r * r, r * r * r * r][i]
      let square = [1.0, 0, -1.0 / 3, 0, 1][i]
      let fourth = if i % 2 == 0 { 1.0 } else { -1.0 }
      Array::makei(4, j => {
        let y2 = [1.0, -1.0 / 3, -1.0 / 3, 1][j]
        let y3 = if j % 2 == 0 { -1.0 } else { 1.0 }
        let f = 0.25 * fourth - 0.5 * (1 + 0.5 * square) * y2 - 0.125 * y3
        {
          point: v(10 * i.to_double() / 4, 8 * j.to_double() / 3, 2 + f / w),
          weight: w,
        }
      })
    }),
  )
  for sign in [1.0, -1] {
    let curves = []
    assert_true(spline_folds(surface, v(sign, 0, 0), (c, _) => curves.push(c)))
    guard curves is [curve] else { fail("Expected one connected fold") }
    // One arm reaches y=0, the other exits through x=0 before y=8.
    let a = curve.at(0)
    let b = curve.at(1)
    close(a.y.min(b.y), 0)
    close(a.x.min(b.x), 0)
    assert_true(a.y.max(b.y) > 7 && a.y.max(b.y) < 8)
    for i in 0..<=32 {
      let p = curve.at(i.to_double() / 32)
      let u = p.x / (10 * r - (r - 1) * p.x)
      let x = 2.0 * u - 1
      let y = p.y / 4 - 1
      let q = 1.0 + (r - 1) * u
      let f = 0.25 * x * x * x * x -
        0.5 * (1 + 0.5 * x * x) * y * y -
        0.125 * y * y * y
      close((x * x * x - 0.5 * x * y * y) * q - 2 * (r - 1) * f, 0)
      close(p.z, 2 + f / (q * q * q * q))
    }
  }
}
