///|
// Map a unit square to four curved quadrilaterals. The centre changes
// both coordinates. The joins are genuine knots in the map, including
// knots that end at different stations on the opposite rims.
fn crossed_charts(
  s : @nurbs.Surface,
  bend : Double,
  rational~ : Bool = false,
) -> @nurbs.Surface raise {
  let basis = @nurbs.bezier(2)
  let d = 2 * (s.u.degree + s.v.degree)
  fn knots(t : Double) -> @nurbs.Basis raise {
    @nurbs.basis(
      d,
      Array::make(d + 1, 0.0) + Array::make(d, t) + Array::make(d + 1, 1.0),
    )
  }
  let rows = Array::makei(2 * d + 1, _ => Array::make(2 * d + 1, s.net[0][0]))
  for a in 0..<=1 {
    for b in 0..<=1 {
      let net = Array::makei(3, i => {
        Array::makei(3, j => {
          let x = (2 * a + i).to_double() / 4
          let y = (2 * b + j).to_double() / 4
          let h = bend * x * (1 - x)
          let k = bend * y * (1 - y)
          let f = if i == 1 && j == 1 { 0.02 * bend } else { 0.0 }
          let u = x + h * (0.12 + y * (1 - y)) - f
          let v1 = y - k * (0.15 + x * (1 - x)) + f
          @nurbs.Pole::{
            point: v(u, v1, 0),
            weight: if rational {
              1 + h * k
            } else {
              1
            },
          }
        })
      })
      let patch = lift_chart(s, @nurbs.surface(basis, basis, net))
      for i, row in patch.net {
        for j, p in row {
          rows[a * d + i][b * d + j] = p
        }
      }
    }
  }
  @nurbs.surface(knots(0.36), knots(0.59), rows)
}

///|
test "a knot maps to a curved path across the other chart in either direction" {
  let s = warped_saddle(0, 0)
  let t = crossed_charts(s, 0.65)
  assert_true(equivalent_patch(t, s))
  assert_true(equivalent_patch(s, t))
  let other = crossed_charts(s, -0.52, rational=true)
  assert_true(equivalent_patch(other, t))
  assert_true(equivalent_patch(t, other))
  let another = warped_saddle(-0.37, 0.28)
  assert_true(equivalent_patch(another, t))
  assert_true(equivalent_patch(other, another))
}

///|
test "a rational crown keeps an independently retimed interior grid and rejects one changed cell" {
  let d = @nurbs.bezier(2)
  let s = @nurbs.surface(
    d,
    d,
    Array::makei(3, i => {
      Array::makei(3, j => {
        let x = i.to_double()
        let y = j.to_double()
        {
          point: v(
            4 * x,
            3 * y,
            1 + 0.4 * x * (2 - x) + 0.3 * y * (2 - y) + x * y * 0.2,
          ),
          weight: 1 + x * y * 0.08,
        }
      })
    }),
  )
  let t = crossed_charts(s, 0.78, rational=true)
  assert_true(equivalent_patch(s, t))
  let cut = chart_knot(chart_knot(s, 0.23).transpose(), 0.67).transpose()
  assert_true(equivalent_patch(t, cut))
  let rows = t.net.map(row => row.copy())
  let p = rows[12][12]
  rows[12][12] = { ..p, point: p.point.add(v(0, 0, 0.0002)), }
  let changed = @nurbs.surface(t.u, t.v, rows)
  assert_false(equivalent_patch(s, changed))
  assert_false(equivalent_patch(changed, cut))
}

///|
// Moving a full-multiplicity knot changes the speed on either side,
// while the original control points and the physical boundary stay put.
fn retime_grid(
  s : @nurbs.Surface,
  from : Double,
  to : Double,
) -> @nurbs.Surface raise {
  let l = s.trim(0, from, 0, 1)
  let r = s.trim(from, 1, 0, 1)
  let d = s.u.degree
  let u = @nurbs.basis(
    d,
    Array::make(d + 1, 0.0) + Array::make(d, to) + Array::make(d + 1, 1.0),
  )
  @nurbs.surface(u, s.v, l.net + r.net[1:].to_owned())
}

///|
test "crossed seams survive unrelated parameter speeds on a curved rational reference" {
  let d = @nurbs.bezier(2)
  let s = @nurbs.surface(
    d,
    d,
    Array::makei(3, i => {
      Array::makei(3, j => {
        let x = i.to_double()
        let y = j.to_double()
        {
          point: v(3 * x, 5 * y, 2 + x * (2 - x) * y * (2 - y)),
          weight: 1 + (x + y) * 0.08,
        }
      })
    }),
  )
  let reference = retime_grid(
    retime_grid(s, 0.35, 0.68).transpose(),
    0.61,
    0.27,
  ).transpose()
  let changed = crossed_charts(s, 0.74, rational=true)
  assert_true(equivalent_patch(reference, changed))
  assert_true(equivalent_patch(changed, reference))
}

///|
test "a cell with reversed orientation cannot fill a region twice" {
  let d = @nurbs.basis(1, [0, 0, 0.2, 0.6, 1, 1])
  let s = warped_saddle(0, 0)
  let folded = @nurbs.surface(
    d,
    s.v,
    [0.0, 0.65, 0.51, 1].map(u => s.iso(u).poles),
  )
  assert_false(equivalent_patch(s, folded))
  assert_false(equivalent_patch(folded, s))
}
