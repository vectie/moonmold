///|
test "two open barrels have one common normal at the limiting spacing" {
  let a = open_barrel(8.6, false)
  let b = open_barrel(8.6, true)
  for (x, y, d) in [(a, b, -1.0), (b, a, 1.0)] {
    let hit = sheet_intersection(x, y)
    assert_eq(hit.curves.length(), 0)
    assert_eq(hit.touches.length(), 1)
    assert_true(near(hit.touches[0].point, v(4.3, 0, 4)))
    assert_true(near(hit.touches[0].normal, v(d, 0, 0)))
    let cut = Sheet::Net(x).divide(Net(y))
    assert_eq(cut.first.length(), 1)
    assert_eq(cut.second.length(), 1)
    assert_eq(cut.seams.length(), 0)
    assert_eq(cut.touches.length(), 1)
    assert_true(near(cut.touches[0].normal, v(d, 0, 0)))
  }
}

///|
test "off-knot tangency survives independent orientation, skew tangent grids and refinement" {
  let place = @solid.translation(v(7, -11, 2))
    .then(@solid.ry(39))
    .then(@solid.rz(21))
  let pivot = @solid.translation(v(4.3, 0, 4))
  fn about(frame : @solid.Frame) {
    pivot.then(frame).then(pivot.inverse())
  }
  let a = open_barrel(8.6, false)
    .placed(@solid.rz(18))
    .refine(along_u=false, knot=0.35)
    .placed(place)
  let rotate = @solid.translation(v(8.6, 0, 0))
  let b = open_barrel(8.6, true)
    .placed(rotate.then(@solid.rz(-26)).then(rotate.inverse()))
    .placed(about(@solid.rx(32)))
    .refine(along_u=true, knot=0.43)
    .transpose()
    .placed(place)
  for (x, y, d) in [(a, b, -1.0), (b, a, 1.0)] {
    let hit = sheet_intersection(x, y)
    assert_eq(hit.curves.length(), 0)
    assert_eq(hit.touches.length(), 1)
    assert_true(near(hit.touches[0].point, place.point(v(4.3, 0, 4))))
    assert_true(near(hit.touches[0].normal, place.direction(v(d, 0, 0))))
  }
}

///|
test "a contact and a cut survive in separate arms of one patch pair" {
  let (a, b) = turning_pair(true)
  let tool = b.placed(@solid.translation(v(0, 0, 2.0 * 0.105 * 0.105)))
  let hit = sheet_intersection(a, tool)
  assert_eq(hit.curves.length(), 1)
  assert_eq(hit.touches.length(), 1)
  let f = a.at(0.245, 0.49)
  assert_true(near(hit.touches[0].point, f.point))
  assert_true(near(hit.touches[0].normal, f.normal()))
  let cut = Sheet::Net(a).divide(Net(tool))
  assert_eq(cut.first.length(), 2)
  assert_eq(cut.second.length(), 2)
  assert_eq(cut.touches.length(), 1)
  let vent = band_vent("contact", 0.245, 0.49)
  for (x, y) in [(a, tool), (tool, a)] {
    let masked = Sheet::Bound(Net(x), [vent]).divide(Net(y))
    assert_eq(masked.seams.length(), 1)
    assert_eq(masked.touches.length(), 0)
  }
}

///|
test "open barrel approach distinguishes clearance and a closed cut from contact" {
  let a = open_barrel(8.6, false)
  for dx in [8.600001, 8.599999] {
    let hit = sheet_intersection(a, open_barrel(dx, true))
    assert_eq(hit.curves.length(), if dx > 8.6 { 0 } else { 2 })
    assert_eq(hit.touches.length(), 0)
  }
}

///|
test "two contacts on one pair survive independent trims in different parameter clocks" {
  fn bulges(right : Bool) -> @nurbs.Surface raise {
    let a = open_barrel(8.6, right)
    let net : Array[Array[@nurbs.Pole]] = a.net.map(row => {
      Array::makei(5, j => {
        let p = row[if j < 3 { j } else { j - 2 }]
        {
          point: v(p.point.x, p.point.y, 2 * j.to_double()),
          weight: p.weight * (if right && j >= 3 { 1.44 } else { 1 }),
        }
      })
    })
    @nurbs.surface(a.u, @nurbs.basis(2, [0, 0, 0, 0.5, 0.5, 1, 1, 1]), net)
  }
  let a = bulges(false)
  let b = bulges(true)
  let hit = sheet_intersection(a, b)
  assert_eq(hit.touches.length(), 2)
  assert_true(hit.curves.is_empty())
  for z in [2.0, 6.0] {
    assert_true(
      hit.touches.any(t => {
        near(t.point, v(4.3, 0, z)) && near(t.normal, v(-1, 0, 0))
      }),
    )
  }
  let x = Sheet::Bound(Net(a), [band_vent("low", 1.0 / 3, 0.25)])
  let y = Sheet::Bound(Net(b), [band_vent("high", 1.0 / 3, 0.5 + 0.5 / 2.2)])
  let first = x.divide(Net(b))
  let second = Sheet::Net(a).divide(y)
  assert_eq(first.touches.length(), 1)
  assert_eq(second.touches.length(), 1)
  close(first.touches[0].point.z, 6)
  close(second.touches[0].point.z, 2)
}

///|
test "nested turning walls use relative curvature even with agreeing outward normals" {
  let a = open_barrel(8.6, false)
  let inner = @nurbs.surface(
    a.u,
    a.v,
    a.net.map(row => {
      row.mapi((j, p) => {
        let ratio = if j == 1 { 3.5 / 4.6 } else { 2.5 / 4.0 }
        {
          ..p,
          point: v(1.3 + ratio * p.point.x, ratio * p.point.y, p.point.z),
        }
      })
    }),
  )
  let hit = sheet_intersection(a, inner)
  assert_eq(hit.curves.length(), 0)
  assert_eq(hit.touches.length(), 1)
  assert_true(near(hit.touches[0].point, v(4.3, 0, 4)))
  assert_true(near(hit.touches[0].normal, v(1, 0, 0)))
}

///|
test "a saddle or line of contact never proves an isolated touch" {
  let (a, _) = turning_pair(false)
  let plane = @nurbs.surface(
    a.u,
    a.v,
    a.net.mapi((i, row) => {
      row.mapi((j, p) => {
        ..p,
        point: v(i.to_double() - 1, j.to_double() - 1, 0),
      })
    }),
  )
  for k in [0.0, -1, 1] {
    let b = @nurbs.surface(
      plane.u,
      plane.v,
      plane.net.mapi((i, row) => {
        row.mapi((j, p) => {
          let x = if i == 1 { -1.0 } else { 1.0 }
          let y = if j == 1 { -1.0 } else { 1.0 }
          { ..p, point: v(p.point.x, p.point.y, x + k * y), }
        })
      }),
    )
    let side = contact_side(plane, b, v(0, 0, 1), v(1, 0, 0))
    assert_eq(side is Some(_), k > 0)
  }
}
