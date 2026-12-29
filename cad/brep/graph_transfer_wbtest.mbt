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
  assert_true(verified_height(b, f.axis) is None)
  assert_true(f.division_branches() is None)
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
      verified_height(target, f.axis) is Some(graph) &&
      graph.transfer(a) is Some((_, t)) else {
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

///|
// A projective change of space preserves the straight projected
// rims and branch incidence, but turns UV into a rational height.
fn perspective_sheet(
  s : @nurbs.Surface,
  h : Double,
  k : Double,
) -> @nurbs.Surface raise {
  let undo = @solid.ry(-39)
  @nurbs.surface(
    s.u,
    s.v,
    s.net.map(row => {
      row.map(p => {
        let t = undo.point(p.point)
        let d = 1.0 + h * t.x / 10 + k * t.y / 8
        { point: p.point.scale(1 / d), weight: p.weight * d, }
      })
    }),
  )
}

///|
test "a rational saddle transfers through coupled grids and restores the spatial tips" {
  for (h, k, reverse) in [(0.2, 0.1, false), (-0.12, 0.15, true)] {
    let roof = perspective_sheet(saddle_roof(5, 0.8), h, k)
    let saddle = perspective_sheet(warped_saddle(0.7, 0.45), h, k)
    let (a, b) = if reverse {
      (saddle.oriented(V1, true, true), roof)
    } else {
      (roof, saddle)
    }
    guard section_chart(a, b) is Some(field) else {
      fail("No independent chart")
    }
    guard field.division_branches() is Some((_, lines)) else {
      fail("No branch decomposition")
    }
    assert_eq(lines.length(), 5)
    let cut = Sheet::Net(a).divide(Net(b))
    assert_eq(cut.first.length(), 3)
    assert_eq(cut.second.length(), 3)
    assert_eq(cut.seams.length(), 4)
    assert_eq(cut.tangencies.length(), 1)
    for e in cut.seams + cut.tangencies {
      assert_true(e.edge.matches_pcurve(a, e.first))
      assert_true(e.edge.matches_pcurve(b, e.second))
    }
    let undo = @solid.ry(-39)
    fn original(t : Double) {
      let p = undo.point(cut.tangencies[0].edge.at(t))
      p.scale(1 / (1 - h * p.x / 10 - k * p.y / 8))
    }
    close(original(0).x.min(original(1).x), 3)
    close(original(0).x.max(original(1).x), 6.5)
    for i in 0..<=50 {
      let p = original(i.to_double() / 50)
      close(p.y, 8 * (0.36 + 0.01 * p.x))
      close(p.z, 2 + p.x * p.y / 80)
    }
  }
}

///|
// z=2+(V-0.3-0.1U)²/(1+0.2U^k+0.1V^k). The two horizontal
// coordinates are linear in space, with independent fractional timing.
fn rational_valley(k : Int32) -> @nurbs.Surface raise {
  let n = k + 1
  let b = @nurbs.bezier(n)
  let d = n.to_double()
  fn power_k(i : Int32) {
    if i == n {
      1.0
    } else if i == k {
      1.0 / d
    } else {
      0.0
    }
  }
  fn square(i : Int32) {
    (i * (i - 1)).to_double() / (d * (d - 1))
  }
  @nurbs.surface(
    b,
    b,
    Array::makei(n + 1, i => {
      Array::makei(n + 1, j => {
        let u = i.to_double() / d
        let t = j.to_double() / d
        let w = 1.0 + 0.2 * power_k(i) + 0.1 * power_k(j)
        let x = u * (1 + 0.1 * power_k(j)) + (if i == n { 0.2 } else { 0 })
        let y = t * (1 + 0.2 * power_k(i)) + (if j == n { 0.1 } else { 0 })
        let z = square(j) -
          0.6 * t -
          0.2 * u * t +
          0.09 +
          0.06 * u +
          0.01 * square(i)
        {
          point: v(10 * x / w, 8 * y / w, 2 + z / w),
          weight: w *
          @math.pow(0.82, i.to_double()) *
          @math.pow(1.14, j.to_double()),
        }
      })
    }),
  )
}

///|
test "compose a rational gap across cells without increasing the authored surface degree" {
  let flat = @nurbs.surface(
    @nurbs.bezier(1),
    @nurbs.bezier(1),
    [0.0, 10].map(x => [0.0, 8].map(y => { point: v(x, y, 2), weight: 1, })),
  )
  let a = flat.refine(along_u=true, knot=0.4).refine(along_u=false, knot=0.36)
  for k in [2, 3] {
    let b = rational_valley(k)
    guard verified_height(b, v(0, 0, 1)) is Some(g) else {
      fail("No rational height")
    }
    assert_eq(g.degree, k + 1)
    assert_true(g.transfer(a) is None)
    guard g.gap(a, false) is Some(gap) else { fail("No composition") }
    assert_eq(gap.u.breaks(), a.u.breaks())
    assert_eq(gap.v.breaks(), a.v.breaks())
    for i in 0..<=24 {
      let u = i.to_double() / 24
      for t in [0.03, 0.3 + 0.1 * u, 0.36, 0.91] {
        let f = t - 0.3 - 0.1 * u
        close(
          gap.at(u, t).point.z,
          -f *
          f /
          (
            1 +
            0.2 * @math.pow(u, k.to_double()) +
            0.1 * @math.pow(t, k.to_double())
          ),
        )
      }
    }
    assert_true(repeated_graph(gap) is Some(_))
    let hit = Sheet::Net(a).divide(Net(b))
    assert_eq(hit.tangencies.length(), 1)
    assert_eq(hit.seams.length(), 0)
    assert_eq(hit.first.length(), 1)
    assert_eq(hit.second.length(), 1)
    let edge = hit.tangencies[0]
    close(edge.edge.at(0).x.min(edge.edge.at(1).x), 0)
    close(edge.edge.at(0).x.max(edge.edge.at(1).x), 10)
    assert_true(edge.edge.matches_pcurve(a, edge.first))
    assert_true(edge.edge.matches_pcurve(b, edge.second))
    for i in 0..<=32 {
      let p = edge.edge.at(i.to_double() / 32)
      close(p.y, 2.4 + 0.08 * p.x)
      close(p.z, 2)
    }
  }
}

///|
test "a zero numerator cannot hide a denominator sign change between stations" {
  let flat = merging_roof(0)
  guard height_graph(flat, v(0, 0, 1), 3) is Some(g) else { fail("No plane") }
  let c = 0.51 * 0.51 - 0.000001
  let pole = { ..g, denominator: [1.0, 0, -1.02 / c, 0, 0, 1 / c], }
  assert_false(pole.covers(flat))
  assert_true(pole.gap(flat, false) is None)
}
