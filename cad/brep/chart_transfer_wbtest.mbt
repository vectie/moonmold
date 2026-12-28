///|
// P=(10U,8V,2+UV), U=u+hF, V=v-kF with F=u(1-u)v(1-v).
// The rim is fixed, the two families of parameter lines are not.
fn warped_saddle(
  h : Double,
  k : Double,
  drift~ : Double = 0,
) -> @nurbs.Surface raise {
  let frame = @solid.ry(39)
  if h == 0 && k == 0 {
    return @nurbs.surface(
      @nurbs.bezier(1),
      @nurbs.bezier(1),
      [0.0, 1].map(u => {
        [0.0, 1].map(t => {
          point: frame.point(v(u * 10, t * 8, 2.0 + u * t)),
          weight: 1,
        })
      }),
    )
  }
  let d = @nurbs.bezier(4)
  let f = [0.0, 0.25, 1.0 / 3, 0.25, 0]
  let g = [0.0, 0, 1.0 / 6, 0.25, 0]
  let wave = [0.0, 0.25, 0, -0.25, 0]
  @nurbs.surface(
    d,
    d,
    Array::makei(5, i => {
      Array::makei(5, j => {
        let x = i.to_double() / 4
        let y = j.to_double() / 4
        let xy = x * y +
          h * f[i] * g[j] -
          k * g[i] * f[j] -
          (if i == 2 && j == 2 { h * k / 36 } else { 0.0 })
        let p = v(
          (x + h * f[i] * f[j]) * 10,
          (y - k * f[i] * f[j]) * 8,
          2.0 + xy + drift * wave[i] * wave[j],
        )
        { point: frame.point(p), weight: 1, }
      })
    }),
  )
}

///|
test "coupled chart change on a tilted saddle is checked across the whole patch" {
  let a = warped_saddle(0, 0)
  let b = warped_saddle(0.7, 0.45)
  for (p, q) in [(a, b), (b, a)] {
    assert_true(equivalent_patch(p, q))
  }
  let changed = warped_saddle(0.7, 0.45, drift=0.04)
  assert_true(near(b.at(0.5, 0.5).point, changed.at(0.5, 0.5).point))
  assert_false(equivalent_patch(a, changed))
  assert_false(equivalent_patch(changed, a))
}

///|
fn chart_knot(s : @nurbs.Surface, t : Double) -> @nurbs.Surface raise {
  let rows = s.net.map(row => @nurbs.curve(s.v, row).insert(t))
  @nurbs.surface(s.u, rows[0].basis, rows.map(r => r.poles))
}

///|
test "rational curved sheet and a rational chart retain the whole area across inserted knots" {
  let d = @nurbs.bezier(2)
  let a = @nurbs.surface(
    d,
    d,
    Array::makei(3, i => {
      Array::makei(3, j => {
        let x = i.to_double()
        let y = j.to_double()
        {
          point: v(4 * x, 3 * y, x * y * 0.3 - y * y * 0.15),
          weight: 1 + 0.09 * x * y,
        }
      })
    }),
  )
  for degree in [2, 3] {
    let m = @nurbs.bezier(degree)
    let map = @nurbs.surface(
      m,
      m,
      Array::makei(degree + 1, i => {
        Array::makei(degree + 1, j => {
          let r = if i == 1 && j == 1 { 1.0 } else { 0.0 }
          {
            point: v(
              i.to_double() / degree.to_double() + r * 0.08,
              j.to_double() / degree.to_double() - r * 0.07,
              0,
            ),
            weight: 1 + r * 0.35,
          }
        })
      }),
    )
    let b = lift_chart(a, map)
    for i in 0..<=10 {
      for j in 0..<=10 {
        let u = i.to_double() / 10
        let t = j.to_double() / 10
        let p = map.at(u, t).point
        assert_true(near(a.at(p.x, p.y).point, b.at(u, t).point))
      }
    }
    let inserted = chart_knot(chart_knot(b, 0.32).transpose(), 0.74).transpose()
    assert_true(equivalent_patch(a, inserted))
    assert_true(equivalent_patch(inserted, a))
    if degree == 2 {
      // This perturbation vanishes on every row and column of both
      // projection grids. Only a bound between them can detect it.
      let mut wave = [0.0, 1]
      for t in [1.0, 1.0 / 3, 0.5, 2.0 / 3, 0.19, 0.71] {
        wave = bernstein_product(wave, [-t, 1 - t])
      }
      wave = bernstein_product(wave, [1.0, 1])
      let changed = @nurbs.surface(
        b.u,
        b.v,
        b.net.mapi((i, row) => {
          row.mapi((j, p) => {
            ..p,
            point: p.point.add(v(0, 0, 100 * wave[i] * wave[j] / p.weight)),
          })
        }),
      )
      assert_false(near(b.at(0.1, 0.1).point, changed.at(0.1, 0.1).point))
      for t in [0.19, 0.71] {
        assert_true(near(b.at(t, 1 - t).point, changed.at(t, 1 - t).point))
      }
      assert_false(fitted_patch(b, changed))
      assert_false(equivalent_patch(a, changed))
      assert_false(equivalent_patch(changed, a))
    }
    let reference = chart_knot(chart_knot(a, 0.71).transpose(), 0.23).transpose()
    assert_true(equivalent_patch(reference, inserted))
  }
}

///|
test "a retimed crease preserves both panels and rejects a fold on one side" {
  fn ridge(s : @nurbs.Surface, knot : Double) -> @nurbs.Surface raise {
    let d = s.u.degree
    let basis = @nurbs.basis(
      d,
      Array::make(d + 1, 0.0) + Array::make(d, knot) + Array::make(d + 1, 1.0),
    )
    let back = s.net.rev()
    let axis = @solid.ry(39).point(v(1, 0, 0))
    let rest = back[1:]
      .to_owned()
      .map(row => {
        row.map(p => {
          ..p,
          point: p.point.add(axis.scale(2 * (10 - p.point.dot(axis)))),
        })
      })
    @nurbs.surface(basis, s.v, s.net + rest)
  }
  let a = ridge(warped_saddle(0, 0), 0.38)
  let b = ridge(warped_saddle(0.7, 0.45), 0.62)
  assert_true(equivalent_patch(a, b))
  assert_true(equivalent_patch(b, a))
  assert_false(equivalent_patch(a, ridge(warped_saddle(6, 0.45), 0.62)))
}

///|
test "either of two small cuts follows a change of support speed and cutter depth" {
  let (a, b) = hidden_pair(0.2, second=true)
  let tracks = sheet_tracks(a, b)
  let retimed = @nurbs.surface(
    a.u,
    a.v,
    a.net.mapi((i, row) => {
      row.mapi((j, p) => {
        let x = if i == 1 { 5.3 } else { p.point.x }
        let y = if j == 1 { 4.6 } else { p.point.y }
        {
          point: v(x, y, 2.0 + x * y / 100),
          weight: (1 + 0.07 * i.to_double()) * (1 + 0.04 * j.to_double()),
        }
      })
    }),
  )
  let stock = spline_pad("stock", retimed)
  let (_, remaining) = hidden_pair(0.24)
  let (_, deep) = hidden_pair(0.24, second=true)
  let cutter = spline_pad("tool", deep)
  for left in [true, false] {
    let choices = tracks.map(pair => {
      let (key, cell) = pair
      RegionChoice::{
        key,
        use_second: !key.path.is_empty() &&
        (cell.projected_centroid.x < 5) == left,
      }
    })
    let replay : Array[RegionChoice] = @json.from_json(Json(choices.rev()))
    let result = stock.follow_trim(cutter, replay).body()
    result.validate()
    let ratio = if left {
      1.0
    } else {
      (1.08 - 0.16 * 0.71) / (1.08 - 0.16 * 0.31)
    }
    let removed = pocket_integral(0.24).1 * ratio
    assert_true(
      (225.0 - result.properties().volume_mm3 - removed).abs() < 2.0e-10,
    )
    assert_true(
      (Some(stock.follow_trim(spline_pad("tool", remaining), replay)) catch {
        _ => None
      })
      is None,
    )
    replay[1] = replay[0]
    assert_true(
      (Some(stock.follow_trim(cutter, replay)) catch { _ => None }) is None,
    )
  }
}

///|
test "STEP fallback times each bounded cubic on the directed space edge" {
  let d = @nurbs.bezier(2)
  let s = @nurbs.surface(
    d,
    d,
    Array::makei(3, i => {
      Array::makei(3, j => {
        let shift = if i == 1 && j == 1 { v(1.5, -0.8, 0) } else { v(0, 0, 0) }
        {
          point: v(5 * i.to_double(), 4 * j.to_double(), 0).add(shift),
          weight: 1,
        }
      })
    }),
  )
  let arc = @nurbs.curve(d, [
    { point: v(4.2, 4, 0), weight: 1, },
    { point: v(4.2, 3.12, 0), weight: 0.5.sqrt(), },
    { point: v(3.1, 3.12, 0), weight: 1, },
  ]).insert(0.29)
  let edge = Curve::Rational(arc, 0.1, 0.96)
  for c in [edge, edge.reverse(), Line(v(2, 1, 0), v(8, 5, 0))] {
    assert_true(c.sheet_pcurve(s) is None)
    guard c.exchange_pcurve(s) is Some(path) else {
      fail("missing bounded p-curve")
    }
    assert_eq(path.basis.degree, 3)
    for i in 0..<=256 {
      let t = i.to_double() / 256
      let p = path.at(t).point
      assert_true(near(c.at(t), s.at(p.x, p.y).point))
    }
    let poles = path.poles.copy()
    let k = poles.length() / 2
    poles[k] = { ..poles[k], point: poles[k].point.add(v(0, 0.0001, 0)), }
    assert_false(c.matches_pcurve(s, @nurbs.curve(path.basis, poles)))
  }
  assert_true(Curve::Line(v(2, 1, 0), v(8, 5, 0.01)).exchange_pcurve(s) is None)
}
