///|
// Build two curved surfaces whose difference is a prescribed power
// polynomial in unit coordinates, with rows of four x coefficients.
fn contact_charts(
  coeff : Array[Double],
) -> (@nurbs.Surface, @nurbs.Surface) raise {
  let controls = Net::from_power(Poly(coeff), 4).0
  let a = @nurbs.bezier(3)
  let b = @nurbs.bezier(controls.length() - 1)
  fn build(sign : Double) -> @nurbs.Surface raise {
    @nurbs.surface(
      a,
      b,
      Array::makei(4, i => {
        controls.mapi((j, row) => {
          let u = i.to_double() / 3
          let w = j.to_double() / b.degree.to_double()
          { point: v(u, w, u * w + sign * row[i]), weight: 1, }
        })
      }),
    )
  }
  (build(0.5), build(-0.5))
}

///|
test "contact points do not hide another branch or create an edge" {
  for (u, t) in [(0.21, 0.42), (0.25, 0.5)] {
    for h in [0.001, 0, -0.001] {
      let l = 0.78
      let d = u * u + t * t - h
      // (x-l)((x-u)²+(y-t)²-h)
      let (p, q) = contact_charts([
        -l * d,
        d + 2 * u * l,
        -2 * u - l,
        1,
        2 * l * t,
        -2 * t,
        0,
        0,
        -l,
        1,
        0,
        0,
      ])
      let hits = sheet_intersection(p, q)
      assert_eq(hits.touches.length(), if h == 0 { 1 } else { 0 })
      if h == 0 {
        assert_true(near(hits.touches[0].point, v(u, t, u * t)))
      }
      assert_eq(hits.curves.length(), if h > 0 { 3 } else { 1 })
      assert_true(
        hits.curves.any(c => {
          let a = c.at(0)
          let b = c.at(1)
          (a.x - l).abs() < EPS &&
          (b.x - l).abs() < EPS &&
          (a.y - b.y).abs() > 0.9999
        }),
      )
    }
  }
}

///|
test "a saddle keeps four incident branches in either order" {
  for (x, y) in [(0.5, 0.5), (0.31, 0.42)] {
    let (p, q) = contact_charts([
      x * x - y * y,
      -2 * x,
      1,
      0,
      2 * y,
      0,
      0,
      0,
      -1,
      0,
      0,
      0,
    ])
    for (a, b) in [(p, q), (q, p)] {
      let hit = sheet_intersection(a, b)
      assert_eq(hit.curves.length(), 4)
      assert_true(hit.touches.is_empty())
      for c in hit.curves {
        let centre = v(x, y, x * y)
        assert_true(near(c.at(0), centre) || near(c.at(1), centre))
        for i in 0..<=20 {
          let r = c.at(i.to_double() / 20)
          assert_true(
            (r.z - r.x * r.y).abs() < EPS &&
            ((r.x - x).abs() - (r.y - y).abs()).abs() < EPS,
          )
        }
      }
    }
  }
}

///|
test "contact classification refuses a singular line, coincidence and boundary tangency" {
  for
    terms in [
      [0.25, -1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      [0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      [0.25, 0, 1, 0, -1, 0, 0, 0, 1, 0, 0, 0],
    ] {
    let (p, q) = contact_charts(terms)
    let refused = try {
      ignore(sheet_intersection(p, q))
      false
    } catch {
      _ => true
    }
    assert_true(refused)
  }
}

///|
test "contact at a network knot survives one-sided control heights" {
  let ts = [0.0, 0.5, 1]
  fn grid(sign : Double, shift : Double) -> @nurbs.Surface raise {
    fn p(u : Double, w : Double) -> Vec {
      let x = u * 2 - 1
      let y = w * 2 - 1
      v(
        48 * u,
        30 * w,
        10 + sign * (x * x + y * y) + (if x == 0 && y == 0 { shift } else { 0 }),
      )
    }
    @nurbs.network(
      ts,
      ts.map(w => @nurbs.spline(ts, ts.map(u => p(u, w)))),
      ts,
      ts.map(u => @nurbs.spline(ts, ts.map(w => p(u, w)))),
    )
  }
  let a = grid(-1, 0)
  for h in [0.0, -0.5, 0.5] {
    let b = grid(1, h)
    for (l, r) in [(a, b), (b, a)] {
      let report = sheet_intersection(l, r)
      assert_eq(report.touches.length(), if h == 0 { 1 } else { 0 })
      assert_eq(report.curves.length(), if h < 0 { 2 } else { 0 })
      if h == 0 {
        assert_true(near(report.touches[0].point, v(24, 15, 10)))
      }
    }
  }
}
