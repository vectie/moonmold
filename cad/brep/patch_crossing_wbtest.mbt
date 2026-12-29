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
  patch_crossings(s, c, p => hits.push(p), touch=(p, _) => {
    turns.push(p)
    hits.push(p)
  })
  assert_eq(turns.length(), 1)
  hits.sort_by((a, b) => a.z.compare(b.z))
  assert_eq(hits.length(), 2)
  assert_true(hits[0].sub(v(0.25, 0.36, 1.0 / 7)).length() < 1.0e-11)
  assert_true(hits[1].sub(v(0.75, 0.36, 0.6)).length() < 1.0e-11)
}

///|
test "separate odd and even contacts after a rational change of parameter on a saddle" {
  let s = @nurbs.surface(
    @nurbs.bezier(1),
    @nurbs.bezier(1),
    [0.0, 1].map(x => [0.0, 1].map(y => { point: v(x, y, x * y), weight: 1, })),
  )
  for m in 3..<=14 {
    // Before the change, y=0.2+0.6x, z=xy+(2x-1)^m.
    // The geometric contact at x=1/2 moves to t=1/3.
    let c = @nurbs.curve(
      @nurbs.bezier(m),
      Array::makei(m + 1, i => {
        let x = i.to_double() / m.to_double()
        let z = x * (0.2 + 0.6 * (i - 1).to_double() / (m - 1).to_double())
        let h = if (m - i) % 2 == 0 { 1.0 } else { -1.0 }
        {
          point: v(x, 0.2 + 0.6 * x, z + h),
          weight: @math.pow(2.0, i.to_double()),
        }
      }),
    )
    let hits = []
    patch_crossings(s, c, _ => fail("unexpected simple root"), touch=(p, order) => {
      guard order is Some(root) else { fail("unexpected double root") }
      assert_eq(root.order, m)
      assert_true(p.sub(v(0.5, 0.5, 1.0 / 3)).length() < 1.0e-11)
      hits.push(p)
    })
    assert_eq(hits.length(), 1)
  }
}

///|
test "odd contact passes through an interface and even contact only splits the inside" {
  let s = @nurbs.surface(
    @nurbs.bezier(1),
    @nurbs.bezier(1),
    [0.0, 1].map(x => [0.0, 1].map(y => { point: v(x, y, 0), weight: 1, })),
  )
  for m in 3..<=14 {
    for sign in [1.0, -1] {
      let wall = @nurbs.surface(
        @nurbs.bezier(m),
        @nurbs.bezier(1),
        Array::makei(m + 1, i => {
          let x = 0.1 + 0.8 * i.to_double() / m.to_double()
          let h = if (m - i) % 2 == 0 { 0.125 } else { -0.125 }
          [0.0, 1].map(r => {
            point: v(x, 0.36 + r * 0.2, sign * r - h),
            weight: 1,
          })
        }),
      )
      let corners = []
      let spans = patch_intervals(s, wall, j => corners.push(j))
      if m % 2 == 0 {
        assert_eq(spans.length(), if sign > 0 { 2 } else { 0 })
        assert_eq(corners.length(), if sign > 0 { 0 } else { 1 })
      } else {
        guard spans is [(a, b)] else { fail("one half of a crossing") }
        let k = if sign > 0 { a } else { b }
        assert_true((k.s - 0.5).abs() < 1.0e-11)
        assert_eq(k.slope.z, 0.0)
      }
    }
  }
}

///|
test "isolating a flat contact cannot hide a separate simple crossing" {
  let s = @nurbs.surface(
    @nurbs.bezier(1),
    @nurbs.bezier(1),
    [0.0, 1].map(x => [0.0, 1].map(y => { point: v(x, y, 0), weight: 1, })),
  )
  // z = (2t - 1)^4 (t - 3/4)
  let heights = bernstein_product([1.0, -1, 1, -1, 1], [-0.75, 0.25])
  let c = @nurbs.curve(
    @nurbs.bezier(5),
    heights.mapi((i, h) => { point: v(i.to_double() / 5, 0.36, h), weight: 1, }),
  )
  let hits = []
  patch_crossings(
    s,
    c,
    p => {
      assert_true((p.z - 0.75).abs() < 1.0e-11)
      hits.push(1)
    },
    touch=(p, order) => {
      guard order is Some(root) else { fail("expected fourth order") }
      assert_true((p.z - 0.5).abs() < 1.0e-11)
      hits.push(root.order)
    },
  )
  hits.sort()
  assert_true(hits == [1, 4])
}

///|
test "contact order belongs to the coupled equations even on a straight edge" {
  // On the X axis, u=t, 2v-1=(2t-1)^p / 2 and z=(2v-1)^q.
  // Neither input has degree p*q. Both parities occur.
  let line = @nurbs.curve(
    @nurbs.bezier(1),
    [0.0, 1].map(t => { point: v(t, 0, 0), weight: 1, }),
  )
  for (p, q) in [(3, 3), (3, 4), (4, 4)] {
    let s = @nurbs.surface(
      @nurbs.bezier(p),
      @nurbs.bezier(q),
      Array::makei(p + 1, i => {
        let y = if (p - i) % 2 == 0 { 0.75 } else { 0.25 }
        Array::makei(q + 1, j => {
          let z = if (q - j) % 2 == 0 { 1.0 } else { -1.0 }
          {
            point: v(
              i.to_double() / p.to_double(),
              j.to_double() / q.to_double() - y,
              z,
            ),
            weight: 1,
          }
        })
      }),
    )
    let hits = []
    patch_crossings(s, line, _ => fail("false simple root"), touch=(
      point,
      contact,
    ) => {
      guard contact is Some(root) else { fail("false double root") }
      assert_true(point.sub(v(0.5, 0.5, 0.5)).length() < 1.0e-11)
      hits.push(root.order)
    })
    assert_true(hits == [p * q])
  }
}

///|
test "a near miss and a pair of crossings do not become a tenth order contact" {
  let s = @nurbs.surface(
    @nurbs.bezier(1),
    @nurbs.bezier(1),
    [0.0, 1].map(x => [0.0, 1].map(y => { point: v(x, y, 0), weight: 1, })),
  )
  // z=(2t-1)^10 +/- (1/8)^10.
  for delta in [1.0 / 1073741824, -1.0 / 1073741824] {
    let c = @nurbs.curve(
      @nurbs.bezier(10),
      Array::makei(11, i => {
        let z = if i % 2 == 0 { 1.0 } else { -1.0 }
        { point: v(i.to_double() / 10, 0.36, z + delta), weight: 1, }
      }),
    )
    let hits = []
    patch_crossings(s, c, p => hits.push(p.z), touch=(_, _) => {
      fail("false high-order contact")
    })
    hits.sort()
    if delta > 0 {
      assert_eq(hits.length(), 0)
    } else {
      guard hits is [a, b] else { fail("missing crossing") }
      assert_true((a - 0.4375).abs().max((b - 0.5625).abs()) < 1.0e-8)
    }
  }
}

///|
test "an end station is a candidate and must still pass the full contact test" {
  let s = @nurbs.surface(
    @nurbs.bezier(1),
    @nurbs.bezier(1),
    [0.0, 1].map(x => [0.0, 1].map(y => { point: v(x, y, 0), weight: 1, })),
  )
  // z = t^6 * (t - 1/2). Keep the endpoint and the separate crossing.
  for reversed in [false, true] {
    let poles = Array::makei(8, i => {
      let z = if i == 7 { 0.5 } else if i == 6 { -0.5 / 7 } else { 0.0 }
      @nurbs.Pole::{
        point: v(0.2 + 0.6 * i.to_double() / 7, 0.4, z),
        weight: 1.0,
      }
    })
    let c = @nurbs.curve(
      @nurbs.bezier(7),
      if reversed {
        poles.rev()
      } else {
        poles
      },
    )
    let p = v(0.2, 0.4, if reversed { 1.0 } else { 0.0 })
    let contacts = []
    let crossings = []
    patch_crossings(s, c, q => crossings.push(q.z), endpoints=[p], touch=(q, o) => {
      guard o is Some(contact) else { fail("expected a high-order contact") }
      assert_true(q.sub(p).length() < 1.0e-12)
      contacts.push(contact.order)
    })
    assert_true(contacts == [6])
    guard crossings is [mid] else { fail("lost the separate root") }
    assert_true((mid - 0.5).abs() < 1.0e-10)
    let gap = v(0, 0, 2.0e-12)
    let displaced = @nurbs.curve(
      c.basis,
      c.poles.map(q => { ..q, point: q.point.add(gap), }),
    )
    assert_true(patch_endpoint(s, displaced, p, 14, 1.0e6) is None)
  }
}
