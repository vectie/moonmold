///|
fn band_plane(height : Double, slope : Double) -> Sheet raise {
  let b = @nurbs.bezier(1)
  Net(
    @nurbs.surface(
      b,
      b,
      [-15.0, 15].map(x => {
        [-15.0, 15].map(y => { point: v(x, y, height + x * slope), weight: 1, })
      }),
    ),
  )
}

///|
fn band_vent(name : String, center : Double, depth : Double) -> SheetLoop raise {
  {
    name,
    outer: false,
    edges: natural_perimeter().edges.map(c => {
      @nurbs.curve(
        c.basis,
        c.poles.map(p => {
          ..p,
          point: v(
            center + 0.06 * (p.point.x - 0.5),
            depth + 0.1 * (p.point.y - 0.5),
            0,
          ),
        }),
      )
    }),
  }
}

///|
fn area_of_band(s : Sheet) -> Double raise {
  let mut total = 0.0
  for face in s.open_faces() {
    total += face.area_mm2
  }
  total
}

///|
test "two tilted sections retain perforations across the seam and thicken one continuous band" {
  let (tube, _) = wrapped_cut(0)
  let hole = band_vent("window", 0, 0.5)
  let end = band_vent("bottom", 0.52, 0.09)
  let blank = Sheet::Bound(tube, [hole, end])
  let window = 160.0 * @math.PI - area_of_band(Bound(tube, [hole]))
  let bottom = 160.0 * @math.PI - area_of_band(Bound(tube, [end]))
  let first = band_plane(6, 0.05)
  let (s, holes) = blank.sheet_input()
  let (_, tiles) = division_tiles(s, holes, first.build())
  for (tile, _) in tiles {
    assert_true(
      tile.ruling_section(first.face(), false) is Some(_),
      msg="first sweep should be complete",
    )
  }
  let cut = blank.divide(first)
  guard cut.first.filter(p => p.loops.length() == 3) is [large] else {
    fail("Expected two openings")
  }
  let lower = Sheet::Divide(blank, first, false, large.key)
  assert_true(
    (area_of_band(lower) - 120.0 * @math.PI + window + bottom).abs() < 1.0e-5,
  )
  let second = band_plane(2, -0.05)
  let (base, trims) = lower.sheet_input()
  let (_, active) = division_tiles(base, trims, second.build())
  for (tile, _) in active {
    assert_true(
      tile.ruling_section(second.face(), false) is Some(_),
      msg="second sweep should be complete",
    )
  }
  let next = lower.divide(second)
  assert_eq(next.first.length(), 2)
  guard next.first.filter(p => p.loops.any(w => w.name == "window")) is [middle] else {
    fail("Lost window")
  }
  let result = Sheet::Divide(lower, second, false, middle.key)
  assert_eq(middle.loops.length(), 2)
  let expected = 80.0 * @math.PI - window
  assert_true((area_of_band(result) - expected).abs() < 1.0e-5)
  assert_true(
    (area_of_band(Restore(result, "window")) - 80.0 * @math.PI).abs() < 1.0e-5,
  )
  let replay : Sheet = @json.from_json(@json.parse(Json(result).stringify()))
  let solid = construct("perforated", SheetSkin(replay, 1, 0.001)).body()
  solid.validate()
  assert_true((solid.properties().volume_mm3 - expected * 1.05).abs() < 0.05)
  let topology = solid.mesh(density=24).topology()
  assert_eq(
    topology.boundary_edges +
    topology.nonmanifold_edges +
    topology.orientation_errors,
    0,
  )
}

///|
test "a folded winding rim through U zero keeps its walk and pairs on a different meridian" {
  let (s, plane) = wrapped_cut(2)
  let (domain, _) = division_tiles(s.build(), [], plane.build())
  let points = [
    v(0.5, 0.5, 0),
    v(0.8, 0.3, 0),
    v(1.1, 0.3, 0),
    v(0.9, 0.7, 0),
    v(1.2, 0.7, 0),
    v(1.5, 0.5, 0),
  ]
  let curves = []
  for i in 1..<points.length() {
    curves.push(sheet_link(points[i - 1], points[i]).curve)
  }
  let (cells, chart) = domain.divide_at(curves)
  assert_eq(cells.length(), 2)
  for cell in cells {
    assert_true((cell.area_mm2 - 80.0 * @math.PI).abs() < 1.0e-5)
    let band = cell.loops[0]
    assert_true(band.cut_start() > 0.1 && band.cut_start() < 0.9)
    assert_eq(band.edges.filter(c => band.connector(c)).length(), 2)
    let (support, active) = chart.original.localize(cell.loops)
    let body = normal_skin("fold", support, 0.25, 0.001, loops=active).body()
    body.validate()
    assert_true(
      (body.properties().volume_mm3 - cell.area_mm2 * 0.25 * 1.0125).abs() <
      0.05,
    )
  }
}

///|
test "a hole outside a selected band or touching its cut cannot silently disappear" {
  let (tube, _) = wrapped_cut(0)
  let plane = band_plane(4, 0)
  let split = tube.divide(plane)
  let low = split.first.filter(p => p.label_uv.y < 0.5)[0]
  let band = Sheet::Divide(tube, plane, false, low.key)
  for y in [0.72, 0.54, 0.45] {
    let bad = Sheet::Bound(band, [band_vent("lost", 1.0, y)])
    assert_true(
      try {
        bad.check_trims()
        false
      } catch {
        _ => true
      },
    )
  }
  let clean = Sheet::Bound(band, [band_vent("restored", 1.0, 0.22)])
  let shifted = Sheet::Bound(band, [band_vent("restored", 0.0, 0.22)])
  assert_true((area_of_band(clean) - area_of_band(shifted)).abs() < 1.0e-6)
  assert_true((area_of_band(Swap(clean)) - area_of_band(clean)).abs() < 1.0e-6)
}
