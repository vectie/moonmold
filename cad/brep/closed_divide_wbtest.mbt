///|
fn closed_blank() -> Sheet raise {
  let profile = @nurbs.curve(
    @nurbs.basis(2, [0, 0, 0, 0.25, 0.25, 0.5, 0.5, 0.75, 0.75, 1, 1, 1]),
    [
      (17, 0),
      (17, 4),
      (13, 4),
      (9, 4),
      (9, 0),
      (9, -4),
      (13, -4),
      (17, -4),
      (17, 0),
    ].mapi((i, p) => {
      point: v(p.0.to_double(), 0, p.1.to_double()),
      weight: if i % 2 == 0 {
        1
      } else {
        0.5.sqrt()
      },
    }),
  )
  Turn(profile, v(0, 0, 0), v(0, 0, 1), 360)
}

///|
fn ring_plane(origin : Vec, x : Vec, y : Vec) -> Sheet raise {
  let b = @nurbs.bezier(1)
  Net(
    @nurbs.surface(
      b,
      b,
      [-1.0, 1].map(u => {
        [-1.0, 1].map(t => {
          point: origin.add(x.scale(u)).add(y.scale(t)),
          weight: 1,
        })
      }),
    ),
  )
}

///|
test "one primitive winding imprints, two split, irrespective of cover direction" {
  let s = closed_blank()
  let (f, _) = division_tiles(s.build(), [], band_plane(0, 0).build())
  let full = 208.0 * @math.PI * @math.PI
  for (p, q) in [(1.0, 0.0), (0, 1), (1, 1), (2, 1), (3, -2)] {
    fn rim(h : Double) -> @nurbs.Curve raise {
      let a = v(-q, p, 0).scale(h / (p * p + q * q))
      sheet_link(a, a.add(v(p, q, 0))).curve
    }
    let (one, left) = f.divide_at([rim(0.125)])
    assert_eq(one.length(), 1)
    assert_eq(left.imprints, [0])
    let (pieces, _) = f.divide_at([rim(-0.125), reversed_uv(rim(0.125))])
    assert_eq(pieces.length(), 2)
    assert_true((pieces[0].area_mm2 + pieces[1].area_mm2 - full).abs() < 1.0e-6)
  }
}

///|
test "equatorial and axial cuts preserve area but cannot exchange selections" {
  let s = closed_blank()
  let across = ring_plane(v(0, 0, 0), v(20, 0, 0), v(0, 20, 0))
  let axial = ring_plane(v(0, 0, 0), v(20, 0, 0), v(0, 0, 6))
  let a = s.divide(across)
  let b = s.divide(axial)
  let half = 104.0 * @math.PI * @math.PI
  for cut in [a, b] {
    assert_eq(cut.first.length(), 2)
    assert_eq(cut.second.length(), 3)
    for piece in cut.first {
      assert_true((piece.area_mm2 - half).abs() < 1.0e-6)
      assert_eq(piece.loops[0].name, "/band")
    }
    let all = cut.retain(false, cut.first.map(p => p.key))
    assert_eq(all.length(), 1)
    assert_true((all[0].area_mm2 - 2 * half).abs() < 1.0e-6)
  }
  assert_false(a.first.any(p => b.first.any(q => p.key == q.key)))
  let one = s.divide(ring_plane(v(13, 0, 0), v(6, 0, 0), v(0, 0, 6)))
  assert_eq(one.first.length(), 1)
  assert_true(one.imprints(false).length() > 0)
  assert_eq(one.second.length(), 2)
  let pierced = Sheet::Bound(s, [band_vent("slot", 0, 0)])
  let opened = pierced.divide(across)
  let original = area_of_band(pierced)
  assert_eq(opened.first.length(), 2)
  for piece in opened.first {
    assert_true((piece.area_mm2 * 2 - original).abs() < 1.0e-6)
  }
}

///|
test "paired supports retain the smaller zone after a change in separation" {
  let s = closed_blank()
  let t = Sheet::Shift(s, v(0, 0, 4))
  let pair = s.divide(t)
  let third = 208.0 * @math.PI * @math.PI / 3
  for pieces in [pair.first, pair.second] {
    assert_eq(pieces.length(), 2)
    assert_true(pieces.any(p => (p.area_mm2 - third).abs() < 1.0e-6))
    assert_true(pieces.any(p => (p.area_mm2 - 2 * third).abs() < 1.0e-6))
  }
  guard pair.first.filter(p => p.area_mm2 < 1000) is [small] else {
    fail("Missing zone")
  }
  let edited = Sheet::Divide(s, Shift(s, v(0, 0, 2)), false, small.key)
  let area = 104.0 * @math.PI * (@math.PI - 2 * @math.asin(0.25))
  assert_true((area_of_band(edited) - area).abs() < 1.0e-5)
  let replay : Sheet = @json.from_json(@json.parse(Json(edited).stringify()))
  let body = construct("zone", SheetSkin(replay, 0.5, 0.005)).body()
  body.validate()
  assert_true(body.properties().volume_mm3 > 0)
}

///|
test "a tilted trace near a knot and a disk crossing the chart seam conserve area" {
  let s = closed_blank()
  for
    plane in [
      ring_plane(v(0, 0, 1), v(20, 0, 2), v(0, 20, 0)),
      ring_plane(v(15, 0, 0), v(0, 20, 0), v(0, 0, 6)),
    ] {
    let d = s.divide(plane)
    assert_eq(d.first.length(), 2)
    for piece in d.first {
      if piece.loops[0].name == "" {
        let exterior = Sheet::Divide(s, plane, false, piece.key)
        let (support, loops) = exterior.sheet_input()
        for tile in closed_tiles(support, loops) {
          let net = tile.support(support)
          for basis in [net.u, net.v] {
            let knots = basis.breaks()
            for i in 1..<knots.length() {
              assert_true(knots[i] - knots[i - 1] > 1.0e-12)
            }
          }
        }
      }
    }
    assert_true(
      (d.first[0].area_mm2 + d.first[1].area_mm2 - 208.0 * @math.PI * @math.PI).abs() <
      1.0e-6,
    )
  }
}

///|
test "a supporting plane meets a whole knot ring without destroying the sheet" {
  let s = closed_blank()
  let tool = ring_plane(v(0, 0, 4), v(20, 0, 0), v(0, 20, 0))
  for d in [s.divide(tool), tool.divide(Swap(s))] {
    assert_true(d.seams.is_empty())
    assert_eq(d.tangencies.length(), 1)
    assert_eq(d.first.length(), 1)
    assert_eq(d.second.length(), 1)
  }
}

///|
test "exchange retains cubic timing on an isoparametric edge in both directions" {
  let s = ring_plane(v(0, 0, 0), v(20, 0, 0), v(0, 20, 0)).build()
  let path = @nurbs.curve(
    @nurbs.bezier(3),
    [0.0, 0.1, 0.6, 1].map(x => { point: v(x, 0.4, 0), weight: 1, }),
  )
  let net = lift_trim(s, path)
  for edge in [Curve::Rational(net, 0, 1), Rational(net, 1, 0)] {
    guard edge.exchange_pcurve(s, timed=true) is Some(uv) else {
      fail("Missing timed parameter curve")
    }
    for i in 0..<=20 {
      let t = i.to_double() / 20
      let p = uv.at(t).point
      assert_true(edge.at(t).sub(s.at(p.x, p.y).point).length() < 1.0e-8)
    }
  }
}
