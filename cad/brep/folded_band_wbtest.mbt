///|
// Each reverse run covers 65% of a turn. Offsetting the second
// rim by half a turn leaves no meridian outside both runs.
fn pleated_rim(shift : Double, rise : Double) -> Array[@nurbs.Curve] raise {
  let points = [
    (0.0, 0.10),
    (0.8, 0.10),
    (0.8, 0.20),
    (0.15, 0.20),
    (0.15, 0.30),
    (1.0, 0.30),
    (1.0, 0.10),
  ].map(p => v(p.0 + shift, p.1 + rise, 0))
  Array::makei(points.length() - 1, i => {
    sheet_link(points[i], points[i + 1]).curve
  })
}

///|
test "pair winding rims when every meridian crosses a reverse run" {
  let (s, plane) = wrapped_cut(0)
  let (domain, _) = division_tiles(s.build(), [], plane.build())
  let bottom = pleated_rim(0, 0)
  let top = pleated_rim(0.5, 0.55)
  let (cells, _) = domain.divide_at(bottom + top)
  assert_eq(cells.length(), 3)
  let middle = cells.filter(c => (c.area_mm2 - 88 * @math.PI).abs() < 1.0e-5)
  assert_eq(middle.length(), 1)
  let rim = middle[0].loops[0]
  assert_eq(rim.edges.filter(e => rim.connector(e)).length(), 2)
}

///|
test "a band with overlapping lifts retains a slot on the returning wall" {
  let (s, _) = wrapped_cut(0)
  let base = Sheet::Band(s, pleated_rim(0, 0), pleated_rim(0.5, 0.55))
  let expected = 88.0 * @math.PI
  assert_true((area_of_band(base) - expected).abs() < 1.0e-6)
  let vent = band_vent("slot", 0.6, 0.15)
  fn narrow(w : SheetLoop) -> SheetLoop raise {
    {
      ..w,
      edges: w.edges.map(c => {
        @nurbs.curve(
          c.basis,
          c.poles.map(p => {
            ..p,
            point: v(p.point.x, 0.15 + (p.point.y - 0.15) * 0.6, 0),
          }),
        )
      }),
    }
  }
  let hole = narrow(vent)
  let loss = 160.0 * @math.PI - area_of_band(Bound(s, [hole]))
  let open = Sheet::Bound(base, [hole])
  assert_true((area_of_band(open) - expected + loss).abs() < 1.0e-5)
  assert_true((area_of_band(Swap(open)) - expected + loss).abs() < 1.0e-5)
  assert_true((area_of_band(Restore(open, "slot")) - expected).abs() < 1.0e-5)
  let replay : Sheet = @json.from_json(@json.parse(Json(open).stringify()))
  let body = construct("belt", SheetSkin(replay, 0.25, 0.001)).body()
  body.validate()
  let topo = body.mesh(density=24).topology()
  assert_eq(
    topo.boundary_edges + topo.nonmanifold_edges + topo.orientation_errors,
    0,
  )
  assert_true(
    (body.properties().volume_mm3 - (expected - loss) * 0.25 * 1.0125).abs() <
    0.05,
  )
}

///|
test "moving a folded band past a support knot preserves the section" {
  let (s, _) = wrapped_cut(0)
  for t in [-0.65, -0.15, 0.35, 0.35000001, 0.350001] {
    let band = Sheet::Band(s, pleated_rim(t, 0), pleated_rim(t + 2.5, 0.55))
    let split = band.divide(band_plane(4, 0))
    assert_eq(split.first.length(), 2)
    let both = split.first[0].area_mm2 + split.first[1].area_mm2
    assert_true((both - 88 * @math.PI).abs() < 1.0e-5)
  }
}

///|
test "an axial cut on the folded band survives a second section" {
  let (s, _) = wrapped_cut(0)
  let band = Sheet::Band(s, pleated_rim(0, 0), pleated_rim(0.5, 0.55))
  let cut = band_plane(4, 0)
  let split = band.divide(cut)
  assert_eq(split.first.length(), 2)
  let both = split.first[0].area_mm2 + split.first[1].area_mm2
  assert_true((both - 88 * @math.PI).abs() < 1.0e-5)
  let high = split.first.filter(c => c.label_uv.y > 0.5)[0]
  let kept = Sheet::Divide(band, cut, false, high.key)
  let next = kept.divide(band_plane(4.5, 0))
  assert_eq(next.first.length(), 2)
  assert_true(next.first.any(c => (c.area_mm2 - 10 * @math.PI).abs() < 1.0e-5))
}

///|
// Half a revolution carries each control net onto its mate. The
// rotation preserves the integrated area even on weighted returns.
test "rational returning rims retain the half-turn area across independent lifts and V seams" {
  let (s, _) = wrapped_cut(0)
  fn rim(at : Double, d : Double, swap : Bool) -> Array[@nurbs.Curve] raise {
    pleated_rim(at, d).mapi((i, c) => {
      let a = c.at(0).point
      let b = c.at(1).point
      let p = a
        .add(b)
        .scale(0.5)
        .add(if i % 2 == 0 { v(0, 0.025, 0) } else { v(0.014, 0, 0) })
      @nurbs.curve(
        @nurbs.bezier(2),
        [a, p, b].mapi((j, q) => {
          point: if swap {
            v(q.y, q.x, 0)
          } else {
            q
          },
          weight: if j == 1 {
            0.77
          } else {
            1.0
          },
        }),
      )
    })
  }
  for t in [-1.87, 0.0, 0.27, 0.41, 0.75, 3.387] {
    for swap in [true, false] {
      let band = Sheet::Band(
        if swap {
          Swap(s)
        } else {
          s
        },
        rim(t, 0, swap),
        rim(t + 3.5, 0.55, swap),
      )
      let area = area_of_band(band) catch {
        err => fail("\{t} V=\{swap} \{err}")
      }
      assert_true(
        (area - 88 * @math.PI).abs() < 1.0e-5,
        msg="area \{area} at \{t} V=\{swap}",
      )
    }
  }
}

///|
test "a periodic band rejects displaced closure, return crossings and an opening in the missing wedge" {
  let (s, plane) = wrapped_cut(0)
  let a = pleated_rim(0, 0)
  let b = pleated_rim(0.5, 0.55)
  let valid = Sheet::Band(s, a, b)
  let broken = a.copy()
  broken[2] = sheet_link(v(0.73, 0.2, 0), v(0.15, 0.2, 0)).curve
  for
    bad in [
      Sheet::Band(s, broken, b),
      Band(s, a[:4].to_owned(), b),
      Band(s, a, pleated_rim(0.5, 0.13)),
      Band(plane, a, b),
      Bound(valid, [band_vent("outside", 0.6, 0.25)]),
      Bound(valid, [band_vent("contact", 0.6, 0.35)]),
    ] {
    assert_true(
      try {
        ignore(area_of_band(bad))
        false
      } catch {
        _ => true
      },
    )
  }
}
