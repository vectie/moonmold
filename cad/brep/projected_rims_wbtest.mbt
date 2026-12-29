///|
// X = U + h V(1-V), Y = V + k U(1-U). Opposite edges bow in the
// same direction. On the roof U is affine between consecutive knots.
fn bowed_pair(
  h : Double,
  k : Double,
  speed : Double,
) -> (@nurbs.Surface, @nurbs.Surface) raise {
  let s = merging_roof(5, ratio=0.8)
  let frame = @solid.ry(39)
  fn pole(
    u : Double,
    t : Double,
    fu : Double,
    ft : Double,
    d : Double,
    w : Double,
  ) {
    let x = u + h * ft
    let y = t + k * fu
    let z = if h == 0 { u * t } else { 0.2 * x + 0.3 * y }
    @nurbs.Pole::{ point: frame.point(v(10 * x, 8 * y, 2 + z + d)), weight: w, }
  }
  let roof = @nurbs.surface(
    s.u,
    s.v,
    s.net.mapi((i, row) => {
      let a = s.u.knots[i + 1]
      let b = s.u.knots[i + 2]
      let c = s.u.knots[i + 3]
      row.mapi((j, p) => {
        let u = p.point.x / 10
        pole(
          u,
          p.point.y / 8,
          u - (a * b + b * c + c * a) / 3,
          if j == 1 {
            0.5
          } else {
            0
          },
          p.point.z - 3,
          p.weight,
        )
      })
    }),
  )
  let d = @nurbs.bezier(2)
  let base = @nurbs.surface(
    d,
    d,
    Array::makei(3, i => {
      Array::makei(3, j => {
        pole(
          i.to_double() / 2,
          j.to_double() / 2,
          if i == 1 {
            0.5
          } else {
            0
          },
          if j == 1 {
            0.5
          } else {
            0
          },
          0,
          1,
        )
      })
    }),
  )
  let map = @nurbs.surface(
    d,
    d,
    Array::makei(3, i => {
      Array::makei(3, j => {
        let x = i.to_double() / 2 + (if i == 1 { speed / 2 } else { 0 })
        let y = j.to_double() / 2 + (if j == 1 { speed / 3 } else { 0 })
        let f = if i == 1 && j == 1 { 0.04 } else { 0.0 }
        { point: v(x + f, y - f, 0), weight: 1, }
      })
    }),
  )
  (roof, lift_chart(base, map))
}

///|
test "a shared arc crosses bowed rims at independent nonlinear speeds" {
  let (a, b) = bowed_pair(0, 0.32, -0.27)
  let b = b.refine(along_u=true, knot=0.43)
  guard section_chart(a, b) is Some(field) && !field.common else {
    fail("Missing curved footprint")
  }
  guard verified_height(b, field.axis) is Some(g) else { fail("No cubic") }
  assert_eq(g.degree, 3)
  guard field.division_branches() is Some(_) else { fail("No cubic branches") }
  let d = Sheet::Net(a).divide(Net(b))
  assert_eq(d.first.length(), 3)
  assert_eq(d.second.length(), 3)
  assert_eq(d.seams.length(), 4)
  assert_eq(d.tangencies.length(), 1)
  for e in d.seams + d.tangencies {
    assert_true(e.edge.matches_pcurve(a, e.first))
    assert_true(e.edge.matches_pcurve(b, e.second))
  }
  let frame = @solid.ry(-39)
  for i in 0..<=32 {
    let p = frame.point(d.tangencies[0].edge.at(i.to_double() / 32))
    let u = p.x / 10
    let t = 0.36 + 0.1 * u
    close(p.y, 8 * (t + 0.32 * u * (1 - u)))
    close(p.z, 2 + u * t)
  }
}

///|
test "four curved rims with transposition and swapped operands" {
  let (a, b) = bowed_pair(0.17, -0.21, 0.18)
  let x = b.oriented(V1, true, true)
  guard section_chart(x, a) is Some(field) && !field.common else {
    fail("Missing four rims")
  }
  guard verified_height(x, field.axis) is Some(g) else { fail("No plane") }
  guard g.transfer(a) is Some(_) else { fail("No plane transfer") }
  guard field.division_branches() is Some(_) else { fail("No plane branches") }
  let d = Sheet::Net(x).divide(Net(a))
  assert_eq(d.first.length(), 3)
  assert_eq(d.second.length(), 3)
  assert_eq(d.seams.length(), 4)
  assert_eq(d.tangencies.length(), 1)
}

///|
test "an edge passing through the ends and midpoint can miss the projected rim" {
  let (a, b) = bowed_pair(0.17, -0.21, 0.18)
  let n = b.u.degree
  let changed = @nurbs.surface(
    b.u,
    b.v,
    b.net.mapi((i, row) => {
      row.mapi((j, p) => {
        let drift = if j != 0 {
          0.0
        } else if i == 1 {
          0.00001
        } else if i == n - 1 {
          -0.00001
        } else {
          0.0
        }
        { ..p, point: p.point.add(v(0, drift / p.weight, 0)), }
      })
    }),
  )
  for u in [0.0, 0.5, 1] {
    assert_true(near(changed.at(u, 0).point, b.at(u, 0).point))
  }
  assert_true(
    changed.at(0.25, 0).point.sub(b.at(0.25, 0).point).length() > 1.0e-6,
  )
  let axis = a.at(0, 0).point.sub(b.at(0, 0).point).unit()
  assert_true(injective_projection(changed, axis))
  assert_true(independent_chart(a, changed, axis) is None)
  assert_true(independent_chart(changed, a, axis) is None)
}

///|
test "independent curved profiles agree under a perspective change and distinct knot partitions" {
  let (a, b) = bowed_pair(0.17, -0.21, 0.18)
  let first = perspective_sheet(a, 0.12, 0.05).refine(along_u=false, knot=0.64)
  let second = perspective_sheet(b, 0.12, 0.05).refine(along_u=true, knot=0.4)
  let axis = first.at(0, 0).point.sub(second.at(0, 0).point)
  assert_true(independent_chart(first, second, axis) is Some(_))
  assert_true(independent_chart(second, first, axis) is Some(_))
}

///|
test "a projective change on a bowed grid preserves one affine direction" {
  let (a, b) = bowed_pair(0, 0.32, -0.27)
  let first = perspective_sheet(a, 0.12, 0.05)
  let second = perspective_sheet(b, 0.12, 0.05)
  let d = Sheet::Net(first).divide(Net(second))
  assert_eq(d.first.length(), 3)
  assert_eq(d.second.length(), 3)
  assert_eq(d.seams.length(), 4)
  assert_eq(d.tangencies.length(), 1)
  for e in d.seams + d.tangencies {
    assert_true(e.edge.matches_pcurve(first, e.first))
    assert_true(e.edge.matches_pcurve(second, e.second))
  }
}

///|
test "a transverse section reaches both independently timed curved rims" {
  let (a, b) = bowed_pair(0, 0.32, -0.27)
  let undo = @solid.ry(-39)
  let first = @nurbs.surface(
    a.u,
    a.v,
    a.net.map(row => {
      row.mapi((j, p) => {
        let u = undo.point(p.point).x / 10
        let t = j.to_double() / 2
        let z = 2.0 + u * t + u - 0.5
        { ..p, point: @solid.ry(39).point(v(u * 10, p.point.y, z)), }
      })
    }),
  )
  let lines = sheet_intersection(first, b)
  assert_eq(lines.curves.length(), 1)
  let c = lines.curves[0]
  close(c.at(0).y.min(c.at(1).y), 0.64)
  close(c.at(0).y.max(c.at(1).y), 8.64)
  for i in 0..<=20 {
    let p = undo.point(c.at(i.to_double() / 20))
    close(p.x, 5)
    close(p.z, 2 + (p.y - 0.64) / 16)
  }
}

///|
test "clipping leaves a quadratic and a fitted cubic on the same side of the tangent" {
  fn arm(values : Array[Double]) raise {
    let n = values.length() - 1
    @nurbs.curve(
      @nurbs.bezier(n),
      values.mapi((i, y) => {
        point: v(i.to_double() / n.to_double(), y, 0),
        weight: 1,
      }),
    )
  }
  let q = arm([0.0, 0, 0.1])
  let p = arm([0.0, 0, 0.1, 0.3]).insert(0.4)
  assert_true(separate_arms(p, reversed_uv(q)))
  assert_true(separate_arms(q, reversed_uv(p)))
  // y = 0.3x² - 0.4x³ meets y = 0.1x² again at x = 0.5.
  let crossing = arm([0.0, 0, 0.1, -0.1]).insert(0.5)
  assert_true(near(q.at(0.5).point, crossing.at(0.5).point))
  assert_false(separate_arms(crossing, reversed_uv(q)))
}
