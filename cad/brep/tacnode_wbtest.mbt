///|
// With x=u-h and w=v-1/2-x/8, the cut is
// k x^(2m) + x^m w/8 - (1+x²) w² + skew w³ = 0.
fn tangent_roof(
  h : Double,
  k : Double,
  skew : Double,
  m : Int32,
  other~ : (Double, Int32)? = None,
) -> @nurbs.Surface raise {
  let x = Poly([-h, 1])
  let y = Poly([-0.5]).plus(x.scale(-0.125))
  let a = Poly([1.0]).plus(x.square())
  let mut factor = x.square()
  for _ in 2..<m {
    factor = factor.times(x)
  }
  let degree = if other is Some((u, n)) {
    for _ in 0..<n {
      factor = factor.times(Poly([-u, 1]))
    }
    2 * (m + n)
  } else {
    2 * m
  }
  let b = factor.scale(0.125)
  let rows = [
    factor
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
    coeff.append(Array::make(degree + 1 - r.0.length(), 0.0))
  }
  let net = Net::from_power(Poly(coeff), degree + 1).transpose()
  @nurbs.surface(
    @nurbs.bezier(degree),
    @nurbs.bezier(3),
    net.0.mapi((i, row) => {
      row.mapi((j, z) => {
        point: v(
          10 * i.to_double() / degree.to_double(),
          8 * j.to_double() / 3,
          4 + z,
        ),
        weight: 0.75,
      })
    }),
  )
}

///|
test "two tangent lobes stay separate on a tilted, refined chart" {
  for
    (h, k, skew, m) in [
      (0.375, 0.375, 0.25, 2),
      (0.625, 0.5, -0.375, 2),
      (0.375, 0.625, 0.25, 3),
      (0.625, 1.0, -0.25, 4),
    ] {
    let roof = tangent_roof(h, k, skew, m).refine(along_u=true, knot=h)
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
  let bend = Some(JunctionBend::{
    straight: false,
    curvature: 0.125,
    departure: () => 1,
    arm: None,
  })
  let refused = try {
    ignore(greater_bend(bend, bend))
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

///|
test "a second contact at a knot cannot be discarded with the initial one" {
  fn arm(sign : Double, middle : Double) -> @nurbs.Curve raise {
    let basis = @nurbs.basis(3, [0, 0, 0, 0, 0.5, 0.5, 0.5, 1, 1, 1, 1])
    @nurbs.curve(
      basis,
      [0.0, 0, 0.1, middle, 0.1, 0.125, 0.25].mapi((i, y) => {
        point: v(i.to_double() / 6, 0.5 + sign * y, 0),
        weight: 1,
      }),
    )
  }
  for mid in [0.0, 0.05] {
    let upper = arm(1, mid)
    assert_eq(separate_arms(upper, reversed_uv(arm(-1, mid))), mid > 0)
    assert_false(separate_arms(upper, reversed_uv(upper)))
  }
}

///|
// The same degree-eight roof under a fractional-linear change
// of parameter. The contact moves in UV, but remains at X=0.
test "reweighted fourth-order separation rejects an off-level near miss" {
  for ratio in [0.8, 1.0, 1.25] {
    let mut weight = 1.0
    let gap = @nurbs.surface(
      @nurbs.bezier(8),
      @nurbs.bezier(3),
      Array::makei(9, i => {
        if i > 0 {
          weight *= ratio
        }
        let high = if i % 2 == 0 { 0.25 } else { -0.25 }
        [-0.625, 1.0 / 6 + 0.125, 1.0 / 6 - 0.125, -0.375].map(z => {
          point: v(0, 0, high + z),
          weight,
        })
      }),
    )
    guard gap_polynomial(gap) is Some(g) &&
      g.touch_tip(v(0.5, 0.5, 0), 4) is Some(tip) else {
      fail("Missing ridge")
    }
    close(tip.x, 1 / (1 + ratio))
    close(tip.y, 0.5)
    assert_true(g.recognise(tip, contact=4) is Some(_))
    let moved = { ..g, cols: g.cols.copy(), }
    moved.cols[0] = moved.cols[0].plus(Poly([1.0e-8]))
    assert_true(moved.recognise(tip, contact=4) is None)
  }
}

///|
// The interior lobe has no original rim. The artificial join must
// remain inside its two edges, also when the plane chart is reversed.
test "two contacts on a sloping line enclose an interior region" {
  let roof = tangent_roof(0.25, 8, 0.125, 2, other=Some((0.75, 2)))
  let plane = @nurbs.surface(
    roof.u,
    roof.v,
    roof.net.map(row => {
      row.map(p => { ..p, point: v(p.point.x, p.point.y, 4), })
    }),
  )
  let split = Sheet::Net(plane.transpose()).divide(Net(roof))
  assert_eq(split.seams.length(), 6)
  for seam in split.seams {
    assert_true(seam.edge.matches_pcurve(plane.transpose(), seam.first))
    assert_true(seam.edge.matches_pcurve(roof, seam.second))
  }
  for pieces in [split.first, split.second] {
    assert_eq(pieces.length(), 5)
    let central = pieces.filter(p => p.key.rim.is_empty())
    guard central is [island] else { fail("Expected one central region") }
    assert_eq(island.loops[0].edges.length(), 2)
    assert_true(island.area_mm2 > 0)
  }
}

///|
test "stationary side views recover repeated roots after rational reparameterization" {
  // Homogeneous derivative with two triple zeros and a simple
  // turning point. Elevate to the projected determinant degree.
  for ratio in [0.8, 1.0, 1.25] {
    let row = Poly([-0.25, 1]).times(Poly([-0.75, 1]))
    let field = row.square().times(row).times(Poly([-0.5, 1]))
    let elevated = Poly(field.0 + Array::make(16, 0.0)).controls()
    let mut w = 1.0
    let roots = station_roots(
      elevated.map(x => {
        let z = w * x
        w *= ratio
        z
      }),
    )
    assert_eq(roots.length(), 3)
    for i, x in [0.25, 0.5, 0.75] {
      close(roots[i], x / (ratio + (1 - ratio) * x))
    }
  }
}

///|
// The slopes at the two contacts are different. An interpolated
// stationary curve alone says nothing about a crossing at that height.
test "curved contacts require the gap to vanish across each local jet" {
  let left = Poly([-0.25, 1])
  let right = Poly([-0.75, 1])
  let factor = left.times(right).square()
  for degree in 2..<=5 {
    let mut offset = Poly([0.125])
    for _ in 0..<degree {
      offset = offset.times(Poly([-0.5, 1]))
    }
    let centre = offset.plus(Poly([0.5]))
    let cols = shift_columns(
      [factor.square().scale(-1), Poly([0.0]), Poly([1.0])],
      centre.scale(-1),
    )
    let g = GapPolynomial::{ cols, tolerance: 1.0e-12, }
    guard g.curved_contacts() is Some([a, b]) else {
      fail("Missing two contacts")
    }
    close(a.tip.x, 0.25)
    close(b.tip.x, 0.75)
    close(a.tip.z, centre.diff().value(0.25))
    close(b.tip.z, centre.diff().value(0.75))
    cols[0] = cols[0].plus(Poly([1.0e-8]))
    assert_true(g.curved_contacts() is None)
  }
}

///|
// F = ((1+t)(v-1/2)-t/2)² - c t⁴. The Hermite separator
// v=1/2+t/2 lies strictly inside the arms only for c>1/4.
test "a separator between unequal tangents must stay between the arms" {
  let t = Poly([-0.25, 1]).times(Poly([-0.75, 1]))
  let a = t.plus(Poly([1.0]))
  let b = t.plus(Poly([0.5]))
  for c in [0.125, 0.5] {
    let cols = [
      b.square().plus(t.square().square().scale(-c)),
      a.times(b).scale(-2),
      a.square(),
    ]
    let g = GapPolynomial::{ cols, tolerance: 1.0e-12, }
    guard g.touch_tip(v(0.2, 0.5, 0), 2) is Some(left) &&
      g.touch_tip(v(0.8, 0.5, 0), 2) is Some(right) else {
      fail("Missing contact")
    }
    assert_true(g.curved_contacts() is None)
    assert_eq(g.separator(right, left) is Some([_, _]), c > 0.25)
    cols[0] = cols[0].plus(Poly([1.0e-8]))
    assert_true(g.separator(left, right) is None)
  }
}
