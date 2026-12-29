///|
fn pierced_sheet(file : String) -> @brep.Sheet raise {
  let scene = decode_scene(
    @fs.read_file_to_string("fixtures/kernel/" + file + ".scene.json"),
  )
  guard scene.objects[0].shape is Freeform(SheetSkin(sheet, _, _)) else {
    fail("Expected a skin")
  }
  sheet
}

///|
fn closed_area(sheet : @brep.Sheet) -> Double raise {
  sheet.charts().fold(init=0.0, (sum, c) => sum + c.area_mm2)
}

///|
fn bad_closed_trim(sheet : @brep.Sheet) -> Bool {
  try {
    sheet.check_trims()
    false
  } catch {
    _ => true
  }
}

///|
test "a diagonal cut and its complement conserve the whole surface across both periods" {
  let spec = pierced_sheet("spiral-port")
  guard spec is Bound(turn, [slot]) else { fail("Missing winding cut") }
  let base = turn.build()
  let area = closed_area(spec)
  let island = @brep.Sheet::Bound(turn, [{ ..slot, outer: true, }])
  let full = 208.0 * @math.PI * @math.PI
  assert_true((area + closed_area(island) - full).abs() < 1.0e-8)
  assert_true((closed_area(Swap(spec)) - area).abs() < 1.0e-8)
  assert_true((closed_area(Restore(spec, "slot")) - full).abs() < 1.0e-8)
  let charts = spec.charts()
  assert_true(charts.length() > 4)
  assert_eq(spec.open_faces().length(), charts.length())
  for chart in charts {
    guard chart.axis == 3 && chart.window is Some((x, y, w, h)) else {
      fail("Missing closed chart")
    }
    for i, wire in chart.uv {
      for j, c in wire {
        for t in [0.0, 0.13, 0.5, 0.81, 1] {
          let p = c.at(t).point
          let a = x + w * p.x
          let b = y + h * p.y
          let q = base.at(a - a.floor(), b - b.floor()).point
          assert_true(q.sub(chart.wires[i][j].at(t)).length() < 1.0e-8)
        }
      }
    }
  }
  // Translate all poles of a slot by the same pair of turns.
  let duplicate = {
    ..slot,
    name: "same",
    edges: slot.edges.map(c => {
      @nurbs.curve(
        c.basis,
        c.poles.map(p => { ..p, point: p.point.add(@solid.v(3, -2, 0)), }),
      )
    }),
  }
  assert_true((closed_area(Bound(turn, [duplicate])) - area).abs() < 1.0e-8)
  assert_true(bad_closed_trim(Bound(turn, [slot, duplicate])))
  // The same endpoints lifted onto a 1:1 diagonal hit a distinct
  // copy of the same wire before reaching their second turn.
  let crossed = {
    ..slot,
    edges: slot.edges.map(c => {
      @nurbs.curve(
        c.basis,
        c.poles.map(p => {
          let q = p.point
          { ..p, point: @solid.v(q.x, q.y + (q.x + 0.12) * 0.4 / 1.5, 0), }
        }),
      )
    }),
  }
  assert_true(bad_closed_trim(Bound(turn, [crossed])))
}

///|
test "a primitive winding pair has two physical rims and no connector walls" {
  let sheet = pierced_sheet("diagonal-belt")
  guard sheet is Bound(Band(turn, _, _), [hole]) else { fail("Missing band") }
  fn belt(p : Double, q : Double, l : Double, h : Double) -> @brep.Sheet raise {
    fn rim(k : Double) -> @nurbs.Curve raise {
      let a = @solid.v(-q, p, 0).scale(k / (p * p + q * q))
      @nurbs.curve(@nurbs.bezier(1), [
        { point: a, weight: 1, },
        { point: a.add(@solid.v(p, q, 0)), weight: 1, },
      ])
    }
    Band(turn, [rim(l)], [rim(h)])
  }
  let full = 208.0 * @math.PI * @math.PI
  for (p, q) in [(0.0, 1.0), (1, 1), (2, 1), (3, -2)] {
    let a = belt(p, q, -0.125, 0.125)
    let b = belt(p, q, 0.125, 0.875)
    assert_true((closed_area(a) + closed_area(b) - full).abs() < 1.0e-8)
    assert_true((closed_area(a) - full / 4).abs() < 1.0e-8)
  }
  let strip = belt(1, 0, -0.125, 0.125)
  assert_true(
    (closed_area(strip) - 8 * @math.PI * (13 * @math.PI / 2 + 4 * 2.0.sqrt())).abs() <
    1.0e-8,
  )
  let lost = full - closed_area(Bound(turn, [hole]))
  assert_true((closed_area(sheet) + lost - full / 4).abs() < 1.0e-8)
  assert_true((closed_area(Swap(sheet)) + lost - full / 4).abs() < 1.0e-8)
  assert_true(bad_closed_trim(belt(2, 2, -0.125, 0.125)))
  // One chart starts a few ulps below 3/16, a knot introduced by
  // the offset. A second writer must not collapse that interval.
  let wide = belt(2, 1, 0.125, 0.875)
  let solid = boundary_for(Freeform(SheetSkin(wide, 0.5, 0.005)))
  assert_eq(solid.faces.length(), 32)
  for face in solid.faces {
    guard face.surface is Spline(s) else { fail("Missing support") }
    for axis in [s.u, s.v] {
      let breaks = axis.breaks()
      for i in 1..<breaks.length() {
        assert_true(breaks[i] - breaks[i - 1] > 1.0e-12)
      }
    }
  }
  assert_true(bad_closed_trim(belt(1, 1, -0.125, 1)))
  assert_true(bad_closed_trim(Bound(belt(1, 1, 0.15, 0.45), [hole])))
  assert_true(bad_closed_trim(Bound(belt(1, 1, -0.09, 0.15), [hole])))
}

///|
test "staggered weighted windows keep every physical edge and commute with restoration" {
  guard pierced_sheet("spiral-port") is Bound(turn, _) else {
    fail("Missing turn")
  }
  fn window(name : String, x : Double, y : Double) -> @brep.SheetLoop raise {
    let points = [
      @solid.v(x, y, 0),
      @solid.v(x, y + 0.08, 0),
      @solid.v(x + 0.64, y + 0.08, 0),
      @solid.v(x + 0.64, y, 0),
    ]
    let edges = points.mapi((i, p) => {
      let a = @nurbs.Pole::{ point: p, weight: 1, }
      let b = @nurbs.Pole::{ point: points[(i + 1) % 4], weight: 1, }
      if i == 1 {
        @nurbs.curve(@nurbs.bezier(2), [
          a,
          { point: @solid.v(x + 0.32, y + 0.14, 0), weight: 0.65, },
          b,
        ])
      } else {
        @nurbs.curve(@nurbs.bezier(1), [a, b])
      }
    })
    { name, outer: false, edges, }
  }
  let a = window("north", 0.08, 0.17)
  let b = window("south", 0.58, 0.62)
  let both = @brep.Sheet::Bound(turn, [a, b])
  let total = closed_area(both)
  let north = closed_area(Bound(turn, [a]))
  let south = closed_area(Bound(turn, [b]))
  assert_true(
    (north + south - total - 208 * @math.PI * @math.PI).abs() < 1.0e-8,
  )
  assert_true((closed_area(Bound(turn, [b, a])) - total).abs() < 1.0e-8)
  assert_true((closed_area(Restore(both, "north")) - south).abs() < 1.0e-8)
  let hits : Map[String, Int32] = Map([])
  for c in both.charts() {
    for i, w in c.sources {
      for j, key in w {
        if key.is_empty() {
          continue
        }
        if key.has_suffix("/1") {
          assert_eq(c.uv[i][j].basis.degree, 2)
        }
        hits[key] = hits.get(key).unwrap_or(0) + 1
      }
    }
  }
  assert_eq(hits.length(), 8)
  assert_true(hits["loop/north/1"] > 1 && hits["loop/south/1"] > 1)
}
