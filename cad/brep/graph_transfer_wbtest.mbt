///|
// Add the same saddle to both surfaces, then rotate the pair.
// Its bilinear height is reproduced by every degree on the roof.
fn saddle_roof(gain : Double, speed : Double) -> @nurbs.Surface raise {
  let a = merging_roof(gain, ratio=speed)
  @nurbs.surface(
    a.u,
    a.v,
    a.net.map(row => {
      row.map(p => {
        let t = p.point
        { ..p, point: v(t.x, t.y, t.z - 1 + t.x * t.y / 80), }
      })
    }),
  ).placed(@solid.ry(39))
}

///|
fn check_saddle_arc(a : @nurbs.Surface, b : @nurbs.Surface) -> Unit raise {
  let d = Sheet::Net(a).divide(Net(b))
  assert_eq(d.seams.length(), 4)
  assert_eq(d.tangencies.length(), 1)
  assert_eq(d.first.length(), 3)
  assert_eq(d.second.length(), 3)
  for e in d.seams + d.tangencies {
    assert_true(e.edge.matches_pcurve(a, e.first))
    assert_true(e.edge.matches_pcurve(b, e.second))
  }
  let undo = @solid.ry(-39)
  let arc = d.tangencies[0].edge
  let x = undo.point(arc.at(0)).x
  let y = undo.point(arc.at(1)).x
  close(x.min(y), 3)
  close(x.max(y), 6.5)
  for i in 0..<=50 {
    let p = undo.point(arc.at(i.to_double() / 50))
    close(p.y, 8 * (0.36 + 0.01 * p.x))
    close(p.z, 2 + p.x * p.y / 80)
  }
}

///|
test "shared contact on a saddle with a curved parameter grid" {
  check_saddle_arc(saddle_roof(5, 0.8), warped_saddle(0.7, 0.45))
}

///|
test "reverse the cut and exchange sheets on a mirrored grid" {
  check_saddle_arc(
    warped_saddle(-0.7, -0.45).oriented(V1, true, true),
    saddle_roof(-5, 1.25),
  )
}

///|
test "a shared arc crosses internal knots of a rational grid" {
  let a = saddle_roof(5, 1).refine(along_u=true, knot=0.51)
  let b = crossed_charts(warped_saddle(0, 0), 0.65, rational=true)
  check_saddle_arc(a, b)
}

///|
test "a drift invisible on the triangular sample set invalidates the saddle" {
  let b = warped_saddle(0.7, 0.45, drift=0.0002)
  let a = saddle_roof(5, 0.8)
  guard independent_chart(a, b, a.at(0, 0).point.sub(b.at(0, 0).point))
    is Some(f) else {
    fail("No common footprint")
  }
  guard height_graph(b, f.axis, 2) is Some(g) else { fail("No candidate") }
  assert_false(g.covers(b))
  assert_true(f.graph_chart() is None)
}

///|
test "cubic and quartic height transfer retain rational timing and reject degree loss" {
  let axis = v(0, 0, 1)
  let d = @nurbs.bezier(2)
  let map = @nurbs.surface(
    d,
    d,
    Array::makei(3, i => {
      Array::makei(3, j => {
        let inside = i == 1 && j == 1
        {
          point: if inside {
            v(0.64, 0.42, 0)
          } else {
            v(i.to_double() / 2, j.to_double() / 2, 0)
          },
          weight: if inside {
            1.12
          } else {
            1.0
          },
        }
      })
    }),
  )
  let a = merging_roof(5, ratio=0.8)
  for degree in [3, 4] {
    let s = @nurbs.surface(
      d,
      d,
      Array::makei(3, i => {
        Array::makei(3, j => {
          let z = if i == 2 {
            if degree == 3 {
              j.to_double() / 2
            } else if j == 2 {
              1.0
            } else {
              0.0
            }
          } else {
            0.0
          }
          { point: v(5 * i.to_double(), 4 * j.to_double(), 3 + z), weight: 1, }
        })
      }),
    )
    let target = lift_chart(s, map)
    guard independent_chart(a, target, axis) is Some(f) &&
      f.graph_chart() is Some({ other: Spline(t), .. }) else {
      fail("No polynomial transfer")
    }
    for i in 0..<=16 {
      let p = t.at(i.to_double() / 16, 0.37).point
      let z = p.x * p.x / 100 * p.y / 8
      close(p.z, 3 + (if degree == 3 { z } else { z * p.y / 8 }))
    }
    guard height_graph(target, axis, degree) is Some(g) else {
      fail("Missing graph")
    }
    assert_true(g.transfer(map) is None)
  }
}

///|
test "a later meeting invalidates a parabolic separator even at an internal knot" {
  fn arm(h : Double, z : Double) raise {
    let c = @nurbs.curve(
      @nurbs.bezier(3),
      [0.0, 0, h, z].mapi((i, y) => {
        point: v(i.to_double() / 3, y, 0),
        weight: 1,
      }),
    )
    c.insert(0.5)
  }
  let p = arm(0.1, 0.3)
  let q = arm(0.2, 0.6)
  let r = arm(0.2, 0)
  assert_true(parabolic_separator(p, reversed_uv(q)))
  assert_true(near(p.at(0.5).point, r.at(0.5).point))
  assert_false(separate_arms(p, reversed_uv(r)))
}
