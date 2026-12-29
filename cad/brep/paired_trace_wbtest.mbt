///|
// Both supports fold over the same plane. Equality of x gives
// u=s or u=1-s. The first pair intersects at s=0.22+0.12t and
// s=0.444+0.024t. The second also encloses an interior disk in UV.
fn turning_pair(circle : Bool) -> (@nurbs.Surface, @nurbs.Surface) raise {
  fn sheet(tool : Bool) -> @nurbs.Surface raise {
    let net : Array[Array[@nurbs.Pole]] = [1.0, -1.0, 1.0].mapi((i, h) => {
      let u = i.to_double() / 2
      [0.0, 0.5, 1.0].mapi((j, t) => {
        let gap = if !tool {
          0.0
        } else if circle {
          let x = u - 0.245
          let y = t - 0.49
          2.0 *
          (
            x * x +
            y * y -
            0.105 * 0.105 -
            (if i == 1 { 0.25 } else { 0 }) -
            (if j == 1 { 0.25 } else { 0 })
          )
        } else {
          2.0 * (u - 0.22 - 0.12 * t)
        }
        { point: v(10 * h, 8 * t, 3 + 4 * u + 0.8 * h * t + gap), weight: 1.0, }
      })
    })
    @nurbs.surface(@nurbs.bezier(2), @nurbs.bezier(2), net)
  }
  (sheet(false), sheet(true))
}

///|
test "two turning supports keep both curved branches in their original charts" {
  let (a, b) = turning_pair(false)
  assert_true(section_chart(a, b) is None)
  assert_true(partial_section(a, b) is None)
  for (p, q) in [(a, b), (b, a)] {
    let result = sheet_intersection(p, q)
    assert_eq(result.curves.length(), 2)
    let d = Sheet::Net(p).divide(Net(q))
    assert_eq(d.seams.length(), 2)
    assert_eq(d.first.length(), 3)
    assert_eq(d.second.length(), 3)
    for edge in d.seams {
      assert_true(edge.edge.matches_pcurve(p, edge.first))
      assert_true(edge.edge.matches_pcurve(q, edge.second))
      let left = edge.edge.at(0.5).x > 0.5
      for i in 0..<=32 {
        let t = i.to_double() / 32
        let pt = edge.edge.at(t)
        let k = pt.y / 8
        let u = if left { 0.22 + 0.12 * k } else { 0.556 - 0.024 * k }
        close(pt.x, 10 * (2 * u - 1) * (2 * u - 1))
        close(pt.z, 3 + 4 * u + 0.08 * pt.x * k)
        let r = edge.first.at(t).point
        let s = edge.second.at(t).point
        let tangent = p.at(r.x, r.y).normal().cross(q.at(s.x, s.y).normal())
        assert_true(edge.edge.derivative(t).dot(tangent) > 0)
      }
    }
  }
}

///|
test "interior oval on two turning supports survives next to an open cut" {
  let (a, b) = turning_pair(true)
  let hit = joint_sections(a, b)
  assert_eq(hit.length(), 3)
  let mut on_circle = 0
  for seam in hit {
    let q = seam.second.at(0.5).point
    if q.x < 0.37 {
      on_circle += 1
      for i in 0..<=48 {
        let t = i.to_double() / 48
        let r = seam.second.at(t).point
        let p = seam.first.at(t).point
        close(p.x, r.x)
        close(p.y, r.y)
        close(
          (p.x - 0.245) * (p.x - 0.245) + (p.y - 0.49) * (p.y - 0.49),
          0.105 * 0.105,
        )
      }
    }
  }
  assert_eq(on_circle, 2)
  let d = Sheet::Net(a).divide(Net(b))
  assert_eq(d.seams.length(), 3)
  for (faces, s) in [(d.first, a), (d.second, b)] {
    assert_eq(faces.length(), 3)
    assert_eq(faces.filter(f => f.loops.length() == 2).length(), 1)
    close(
      faces.fold(init=0.0, (sum, f) => sum + f.area_mm2),
      Sheet::Net(s).face().area_mm2,
    )
  }
}

///|
test "each chart clips its own branch around a different opening" {
  let (a, b) = turning_pair(false)
  let first = Sheet::Bound(Net(a), [band_vent("outer-arm", 0.28, 0.5)])
  let second = Sheet::Bound(Net(b), [band_vent("inner-arm", 0.456, 0.5)])
  let d = first.divide(second)
  assert_eq(d.seams.length(), 4)
  for side in [false, true] {
    assert_eq(d.imprints(side).length(), 2)
  }
  assert_eq(d.first.length(), 2)
  assert_eq(d.second.length(), 2)
  for seam in d.seams {
    assert_true(seam.edge.matches_pcurve(a, seam.first))
    assert_true(seam.edge.matches_pcurve(b, seam.second))
    let h = seam.edge.at(0).y.min(seam.edge.at(1).y)
    let k = seam.edge.at(0).y.max(seam.edge.at(1).y)
    if h < 1 {
      close(h, 0)
      close(k, 3.6)
    } else {
      close(h, 4.4)
      close(k, 8)
    }
  }
}

///|
test "weighted independent clocks and different knot grids preserve both cuts" {
  let (a, b) = turning_pair(false)
  fn reweight(
    s : @nurbs.Surface,
    x : Double,
    y : Double,
  ) -> @nurbs.Surface raise {
    @nurbs.surface(
      s.u,
      s.v,
      s.net.mapi((i, row) => {
        row.mapi((j, p) => {
          ..p,
          weight: [1.0, x, x * x][i] * [1.0, y, y * y][j],
        })
      }),
    ).placed(@solid.ry(37))
  }
  let s = reweight(a, 1.3, 0.7).refine(along_u=true, knot=0.23)
  let t = reweight(b, 0.8, 1.4)
    .refine(along_u=false, knot=0.61)
    .oriented(V1, true, true)
  let d = Sheet::Net(s).divide(Net(t))
  assert_eq(d.seams.length(), 2)
  assert_eq(d.first.length(), 3)
  assert_eq(d.second.length(), 3)
  for e in d.seams {
    let l = @solid.ry(-37).point(e.edge.at(0.5)).x > 0.5
    for i in 0..<=32 {
      let u = i.to_double() / 32
      let pt = @solid.ry(-37).point(e.edge.at(u))
      let k = pt.y / 8
      let x = if l { 0.22 + 0.12 * k } else { 0.556 - 0.024 * k }
      close(pt.x, 10 * (2 * x - 1) * (2 * x - 1))
    }
  }
}

///|
test "an isoparametric cut can pass along a subdivision plane" {
  let (a, b) = turning_pair(false)
  let t = @nurbs.surface(
    b.u,
    b.v,
    b.net.map(row => {
      row.mapi((j, p) => {
        ..p,
        point: p.point.add(v(0, 0, 0.12 * j.to_double() - 0.06)),
      })
    }),
  )
  let hits = joint_sections(a, t)
  assert_eq(hits.length(), 2)
}

///|
test "skew weighted supports intersect without a shared parameter or rim" {
  let (a, b) = turning_pair(false)
  let right = @nurbs.surface(
    b.u,
    b.v,
    b.net.mapi((i, row) => {
      row.mapi((j, p) => {
        let delta = if i == 1 && j == 1 { 0.03 } else { 0.0 }
        { point: p.point.add(v(0.02, 0.15, delta)), weight: 1.0 + delta, }
      })
    }),
  ).placed(@solid.rz(0.15))
  for (x, y) in [(a, right), (right, a)] {
    let seams = joint_sections(x, y)
    assert_eq(seams.length(), 2)
    for seam in seams {
      assert_true(seam.edge.matches_pcurve(x, seam.first))
      assert_true(seam.edge.matches_pcurve(y, seam.second))
      for i in 0..<=64 {
        let t = i.to_double() / 64
        let p = seam.first.at(t).point
        let q = seam.second.at(t).point
        assert_true(
          x.at(p.x, p.y).point.sub(y.at(q.x, q.y).point).length() < EPS,
        )
      }
    }
    let d = Sheet::Net(x).divide(Net(y))
    assert_eq(d.imprints(false).length(), 2)
    assert_eq(d.imprints(true).length(), 2)
    assert_eq(d.first.length(), 1)
    assert_eq(d.second.length(), 1)
  }
}

///|
// A turn of 270 degrees cannot be covered by one parallel projection.
// The end rings have radius 4, the middle ring has radius 4.3.
// The second net retimes V by a positive fractional linear map.
fn open_barrel(dx : Double, right : Bool) -> @nurbs.Surface raise {
  let w = 0.5.sqrt()
  let net : Array[Array[@nurbs.Pole]] = [
    (0.0, -1.0),
    (1.0, -1.0),
    (1.0, 0.0),
    (1.0, 1.0),
    (0.0, 1.0),
    (-1.0, 1.0),
    (-1.0, 0.0),
  ].mapi((i, p) => {
    [0.0, 0.5, 1.0].mapi((j, t) => {
      let radius = if j == 1 { 4.6 } else { 4.0 }
      let x = if right { dx - p.0 * radius } else { p.0 * radius }
      let weight = (if i % 2 == 0 { 1.0 } else { w }) *
        (if right { [1.0, 1.2, 1.44][j] } else { 1.0 })
      { point: v(x, p.1 * radius, 8 * t), weight, }
    })
  })
  let a = 1.0 / 3
  let b = 2.0 / 3
  @nurbs.surface(
    @nurbs.basis(2, [0, 0, 0, a, a, b, b, 1, 1, 1]),
    @nurbs.bezier(2),
    net,
  )
}

///|
test "closed lens crosses an internal angular knot on both open barrels" {
  for d in [8.599999, 8.59999, 8.5999, 8.599, 8.35] {
    let a = open_barrel(d, false)
    let b = open_barrel(d, true)
    let hit = sheet_intersection(a, b)
    assert_eq(hit.curves.length(), 2)
    for edge in hit.curves {
      for i in 0..<=48 {
        let p = edge.at(i.to_double() / 48)
        let t = p.z / 8
        close(p.x, d / 2)
        close((p.x * p.x + p.y * p.y).sqrt(), 4 + 1.2 * t * (1 - t))
      }
    }
    let cut = Sheet::Net(a).divide(Net(b))
    assert_eq(cut.first.length(), 2)
    assert_eq(cut.second.length(), 2)
  }
}
