///|
fn spiral_rim(
  start : Double,
  turns : Double,
  width : Double,
) -> SheetLoop raise {
  let p = [
    v(start, 0.1, 0),
    v(start + width, 0.1, 0),
    v(start + width + turns, 0.9, 0),
    v(start + turns, 0.9, 0),
  ]
  {
    name: "spiral",
    outer: true,
    edges: p.mapi((i, x) => sheet_link(x, p[(i + 1) % 4]).curve),
  }
}

///|
test "a two-turn bounded sector keeps only its physical strip across successive cuts" {
  let (tube, _) = wrapped_cut(0)
  let strip = Sheet::Bound(tube, [spiral_rim(-0.125, 2, 0.25)])
  let area = 32.0 * @math.PI
  assert_true((area_of_band(strip) - area).abs() < 1.0e-5)
  let slice = band_plane(4, 0)
  let split = strip.divide(slice)
  assert_eq(split.first.length(), 2)
  for p in split.first {
    assert_true((p.area_mm2 - area / 2).abs() < 1.0e-5)
    let half = Sheet::Divide(strip, slice, false, p.key)
    assert_true((area_of_band(half) - area / 2).abs() < 1.0e-5)
    let again = half.divide(
      band_plane(if p.label_uv.y > 0.5 { 5.6 } else { 2.4 }, 0),
    )
    assert_eq(again.first.length(), 2)
    for part in again.first {
      assert_true((part.area_mm2 - area / 4).abs() < 1.0e-5)
    }
  }
}

///|
test "spiral sectors cross one or more turns on either axis without duplicating material" {
  let (tube, _) = wrapped_cut(0)
  for
    (u, turns, breadth) in [
      (-0.5, 0.75, 0.25),
      (1.67, 2.0, 0.25),
      (-2.875, -3.0, 0.5),
      (0.0, 4.0, 0.25),
    ] {
    let sector = Sheet::Bound(tube, [spiral_rim(u, turns, breadth)])
    let expected = 128.0 * @math.PI * breadth
    for s in [sector, Swap(sector)] {
      assert_true(
        (area_of_band(s) - expected).abs() < 1.0e-5,
        msg="\{u} \{turns}",
      )
      assert_true(s.charts().length() >= 2)
    }
  }
}

///|
test "a named vent enters on the second turn and restores after a recut" {
  let (tube, _) = wrapped_cut(0)
  let strip = Sheet::Bound(tube, [spiral_rim(-0.125, 2, 0.25)])
  let vent = SheetLoop::{
    name: "port",
    outer: false,
    edges: natural_perimeter().edges.map(c => {
      @nurbs.curve(
        c.basis,
        c.poles.map(p => {
          ..p,
          point: v(-4.53 + 0.06 * p.point.x, 0.68 + 0.04 * p.point.y, 0),
        }),
      )
    }),
  }
  let both = 32.0 * @math.PI
  let loss = 160.0 * @math.PI - area_of_band(Bound(tube, [vent]))
  let narrow = Sheet::Bound(tube, [spiral_rim(0.375, 0, 0.25), vent])
  assert_true((area_of_band(narrow) - both + loss).abs() < 1.0e-5)
  let cut = Sheet::Bound(strip, [vent])
  assert_true((area_of_band(cut) - both + loss).abs() < 1.0e-5)
  let b = band_plane(4, 0)
  let split = cut.divide(b)
  guard split.first.filter(p => p.loops.length() == 2) is [piece] else {
    fail("Lost vent")
  }
  assert_true(piece.label_uv.y > 0.5)
  let kept = Sheet::Divide(cut, b, false, piece.key)
  assert_true((area_of_band(kept) - both / 2 + loss).abs() < 1.0e-5)
  assert_true((area_of_band(Restore(kept, "port")) - both / 2).abs() < 1.0e-5)
  let full = Sheet::Keep(cut, b, false, split.first.map(p => p.key))
  let body = construct("coil", SheetSkin(full, 0.25, 0.001)).body()
  body.validate()
  let topo = body.mesh(density=24).topology()
  assert_eq(
    topo.boundary_edges + topo.nonmanifold_edges + topo.orientation_errors,
    0,
  )
  assert_true(
    (body.properties().volume_mm3 - (both - loss) * 0.253125).abs() < 0.05,
  )
}

///|
test "a long helical opening is subtracted once, even inside a winding band" {
  let (tube, _) = wrapped_cut(0)
  let hole = { ..spiral_rim(0.13, 2, 0.25), outer: false, }
  let rim = Sheet::Band(
    tube,
    [sheet_link(v(0, 0.03, 0), v(1, 0.03, 0)).curve],
    [sheet_link(v(0, 0.97, 0), v(1, 0.97, 0)).curve],
  )
  for base in [tube, rim] {
    let opened = Sheet::Bound(base, [hole])
    let expected = area_of_band(base) - 32.0 * @math.PI
    assert_true((area_of_band(opened) - expected).abs() < 1.0e-5)
    assert_true((area_of_band(Swap(opened)) - expected).abs() < 1.0e-5)
  }
}

///|
test "reject overlap, contact and holes falling between successive coils" {
  let (s, _) = wrapped_cut(0)
  let r = spiral_rim(-0.125, 2, 0.25)
  for
    sheet in [
      Sheet::Bound(s, [spiral_rim(0, 2, 1.0)]),
      Bound(s, [spiral_rim(0, 3, 1.1)]),
      Bound(s, [r, band_vent("invalid", 0.5, 0.5)]),
      Bound(s, [r, band_vent("edge", 0, 0.5)]),
      Bound(s, [
        { ..r, outer: false, },
        { ..spiral_rim(5.875, 2, 0.25), name: "twin", outer: false, },
      ]),
    ] {
    assert_true(
      try {
        sheet.check_trims()
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "an axial plane selects repeated visits independently and joins neighbours" {
  let (tube, wall) = wrapped_cut(0)
  let coil = Sheet::Bound(tube, [spiral_rim(0.125, 2, 0.25)])
  let d = coil.divide(wall)
  assert_eq(d.first.length(), 5)
  let middle = d.first.filter(p => p.label_uv.y > 0.2 && p.label_uv.y < 0.8)
  assert_eq(middle.length(), 3)
  let joined = Sheet::Keep(coil, wall, false, middle.map(p => p.key))
  assert_true((area_of_band(joined) - 24.0 * @math.PI).abs() < 1.0e-5)
  let body = construct("coil", SheetSkin(joined, 0.25, 0.001)).body()
  body.validate()
  for face in body.faces {
    guard face.surface is Spline(net) else { fail("Expected a spline") }
    let ks = net.u.breaks()
    for i in 1..<ks.length() {
      assert_true(ks[i] - ks[i - 1] > 1.0e-12, msg="Collapsed span on export")
    }
  }
}

///|
// The two rational rails are translates by a quarter period. Their
// actual angles always differ by pi/2, even during a reversal.
test "weighted reversing turns retain a constant angular width" {
  let (tube, _) = wrapped_cut(0)
  for start in [-2.37, 0.0, 0.88] {
    fn rail(d : Double) -> @nurbs.Curve raise {
      @nurbs.curve(@nurbs.bezier(2), [
        { point: v(start + d, 0.1, 0), weight: 1, },
        { point: v(start + d + 3.0, 0.55, 0), weight: 0.78, },
        { point: v(start + d + 1.75, 0.9, 0), weight: 1, },
      ])
    }
    let left = rail(0)
    let right = rail(0.25)
    let rim = SheetLoop::{
      name: "rail",
      outer: true,
      edges: [
        sheet_link(left.at(0).point, right.at(0).point).curve,
        right,
        sheet_link(right.at(1).point, left.at(1).point).curve,
        reversed_uv(left),
      ],
    }
    for sheet in [Sheet::Bound(tube, [rim]), Swap(Bound(tube, [rim]))] {
      let area = area_of_band(sheet)
      assert_true(
        (area - 32.0 * @math.PI).abs() < 1.0e-5,
        msg="\{start} \{area}",
      )
      let split = sheet.divide(band_plane(4, 0))
      assert_eq(split.first.length(), 2)
      for piece in split.first {
        assert_true((piece.area_mm2 - 16.0 * @math.PI).abs() < 1.0e-5)
      }
    }
  }
}

///|
test "two helical sections of a full sleeve retain both complementary sectors" {
  let (tube, plane) = wrapped_cut(0)
  let (domain, _) = division_tiles(tube.build(), [], plane.build())
  for phase in [0.125, 0.88, -0.6] {
    let cuts = [phase, phase + 0.25].map(u => {
      sheet_link(v(u, 0, 0), v(u + 2, 1, 0)).curve
    })
    let (cells, _) = domain.divide_at(cuts)
    assert_eq(cells.length(), 2)
    for scale in [40.0, 120.0] {
      assert_true(
        cells.any(c => (c.area_mm2 - scale * @math.PI).abs() < 1.0e-5),
      )
    }
  }
}

///|
test "spiral split follows each quarter turn across knots" {
  let (tube, _) = wrapped_cut(0)
  for u in [0.0, 0.25, 0.5, 0.75] {
    for turns in [2.0, -3.0, 1.0, 4.0] {
      let strip = Sheet::Bound(tube, [spiral_rim(u, turns, 0.25)])
      let split = strip.divide(band_plane(4, 0))
      assert_eq(split.first.length(), 2)
      for p in split.first {
        assert_true((p.area_mm2 - 16 * @math.PI).abs() < 1.0e-5)
      }
    }
  }
}
