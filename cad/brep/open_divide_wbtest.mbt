///|
// Two independently parameterized sheets. The first is horizontal
// with x running in U. The second has a vertical V and reversed Y.
fn crossed_sheets(a : Double, b : Double, x : Double) -> (Sheet, Sheet) raise {
  let line = @nurbs.bezier(1)
  let quad = @nurbs.bezier(2)
  let top = @nurbs.surface(
    line,
    quad,
    [-1.0, 1].map(u => {
      [-1.0, 0, 1].map(y => {
        point: v(u, y, if y == 0 { 2 * a } else { 0 }),
        weight: 1,
      })
    }),
  )
  let wall = @nurbs.surface(
    quad,
    line,
    [1.0, 0, -1].map(y => {
      [-1.0, 1].map(t => {
        point: v(x + (if y == 0 { 2 * b } else { 0 }), y, t),
        weight: 1,
      })
    }),
  )
  (Net(top), Net(wall))
}

///|
test "shared section divides two nonparallel independent charts" {
  let (a, b) = crossed_sheets(0, 0, 0.3)
  let split = a.divide(b)
  assert_eq(split.seams.length(), 1)
  for cells in [split.first, split.second] {
    assert_eq(cells.length(), 2)
    assert_true((cells[0].area_mm2 + cells[1].area_mm2 - 4).abs() < 1.0e-8)
  }
  assert_true(split.first.any(p => (p.area_mm2 - 2.6).abs() < 1.0e-8))
  assert_true(split.second.all(p => (p.area_mm2 - 2).abs() < 1.0e-8))
}

///|
test "a common curved seam divides both sheets including an independent axis reversal" {
  let (a, b) = crossed_sheets(0.2, 0.32, 0.1)
  let split = a.divide(b)
  assert_eq(split.first.length(), 2)
  assert_eq(split.second.length(), 2)
  for seam in split.seams {
    for i in 0..<=20 {
      let p = seam.edge.at(i.to_double() / 20)
      assert_true((p.z - 0.2 * (1 - p.y * p.y)).abs() < EPS)
      assert_true((p.x - 0.1 - 0.32 * (1 - p.y * p.y)).abs() < EPS)
    }
    assert_true(seam.edge.matches_pcurve(a.build(), seam.first))
    assert_true(seam.edge.matches_pcurve(b.build(), seam.second))
  }
}

///|
test "a closed inner section creates a patch and a punctured sheet on both supports" {
  let q = @nurbs.bezier(2)
  fn dish(a : Double) -> Sheet raise {
    let ps = [-1.0, 0, 1]
    fn sq(x : Double) {
      if x == 0 {
        -1.0
      } else {
        1.0
      }
    }
    Net(
      @nurbs.surface(
        q,
        q,
        ps.map(x => {
          ps.map(y => { point: v(x, y, a * (sq(x) + sq(y) - 0.36)), weight: 1, })
        }),
      ),
    )
  }
  let split = dish(0).divide(dish(1))
  for cells in [split.first, split.second] {
    assert_eq(cells.length(), 2)
    assert_true(cells.any(p => p.loops.length() == 2))
  }
  assert_true(
    split.first.any(p => (p.area_mm2 - 0.36 * @math.PI).abs() < 2.0e-6),
  )
}

///|
test "a section ending in one sheet interior is not a mutual partition" {
  let (a, b) = crossed_sheets(0, 0, 0)
  assert_true(
    try {
      ignore(a.divide(Trim(b, 0.2, 0.8, 0, 1)))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "boundary references follow two moving sheets and reject a vanished split" {
  let (a, b) = crossed_sheets(0, 0, -0.6)
  let original = a.divide(b)
  guard original.first.filter(c => c.area_mm2 < 1) is [left] else {
    fail("Expected left piece")
  }
  for shift in [0.4, 0.1, -0.6] {
    let (l, r) = crossed_sheets(0, 0, shift)
    let x = Sheet::Divide(l, r, false, left.key)
    let replay : Sheet = @json.from_json(@json.parse(Json(x).stringify()))
    assert_true((replay.face().area_mm2 - 2 * (1 + shift)).abs() < 1.0e-7)
    let y = Sheet::Divide(
      Shift(l, v(0, 0, 0.24)),
      r,
      true,
      original.second[0].key,
    )
    assert_true(((y.face().area_mm2 - 2).abs() - 0.48).abs() < 1.0e-7)
  }
  let lost = Sheet::Divide(a, Shift(b, v(2, 0, 0)), false, left.key)
  assert_true(
    try {
      ignore(lost.face())
      false
    } catch {
      _ => true
    },
  )
}

///|
test "the active outer rim and an independent hole remain on their original side" {
  let (a, b) = crossed_sheets(0, 0, 0)
  let vent = SheetLoop::{
    name: "section-0",
    outer: false,
    edges: natural_perimeter().edges.map(c => {
      @nurbs.curve(
        c.basis,
        c.poles.map(p => { ..p, point: p.point.scale(0.1).add(v(0.1, 0.1, 0)), }),
      )
    }),
  }
  let left = Sheet::Bound(a, [vent])
  let division = left.divide(b)
  guard division.first.filter(c => c.loops.length() == 2) is [piece] else {
    fail("Lost vent")
  }
  assert_eq(piece.loops[1].name, "section-0")
  assert_true(piece.loops[0].name != piece.loops[1].name)
  let selected = Sheet::Divide(left, b, false, piece.key)
  assert_true((selected.face().area_mm2 - 1.96).abs() < EPS)
  assert_true(
    (Sheet::Restore(selected, "section-0").face().area_mm2 - 2).abs() < EPS,
  )
}

///|
test "independent rational speeds preserve both chart images" {
  let (a, b) = crossed_sheets(0, 0, 0)
  let s = b.build()
  let rational = Sheet::Net(
    @nurbs.surface(
      s.u,
      s.v,
      s.net.mapi((i, row) => row.map(p => { ..p, weight: 1.0 + i.to_double(), })),
    ),
  )
  let x = a.divide(rational)
  for edge in x.seams {
    assert_true(edge.edge.matches_pcurve(a.build(), edge.first))
    assert_true(edge.edge.matches_pcurve(rational.build(), edge.second))
  }
  assert_true(x.second.all(piece => (piece.area_mm2 - 2).abs() < EPS))
}

///|
test "two moving branches delimit distinct outer strips and a middle region" {
  let (base, _) = crossed_sheets(0, 0, 0)
  let u = @nurbs.bezier(2)
  let t = @nurbs.bezier(1)
  fn arch(shift : Double) -> Sheet raise {
    Net(
      @nurbs.surface(
        u,
        t,
        [-1.0, 0, 1].map(x => {
          [-1.0, 1].map(y => {
            let sq = if x == 0 { -1.0 } else { 1.0 }
            {
              point: v(x, y, sq - 2 * shift * x + shift * shift - 0.16),
              weight: 1,
            }
          })
        }),
      ),
    )
  }
  let split = base.divide(arch(0))
  assert_eq(split.first.length(), 3)
  assert_eq(split.second.length(), 3)
  guard split.first.filter(p => p.label_uv.x < 0.3) is [left] else {
    fail("Missing left strip")
  }
  for shift in [-0.24, 0.18, 0.0] {
    let revised = Sheet::Divide(base, arch(shift), false, left.key)
    assert_true((revised.face().area_mm2 - 2 * (0.6 + shift)).abs() < EPS)
  }
  let reversed = arch(0).divide(base)
  assert_eq(reversed.second.length(), 3)
  assert_true(reversed.second.any(piece => (piece.area_mm2 - 1.6).abs() < EPS))
}

///|
test "a transverse four-way saddle retains each sector separately" {
  let (flat, _) = crossed_sheets(0, 0, 0)
  let b = @nurbs.bezier(1)
  let saddle = Sheet::Net(
    @nurbs.surface(
      b,
      b,
      [-1.0, 1].map(x => {
        [-1.0, 1].map(y => { point: v(x, y, x * y), weight: 1, })
      }),
    ),
  )
  let division = flat.divide(saddle)
  assert_eq(division.first.length(), 4)
  assert_eq(division.second.length(), 4)
  assert_true(division.first.all(p => (p.area_mm2 - 1).abs() < EPS))
  assert_true(
    division.seams.all(e => {
      near(e.edge.at(0), v(0, 0, 0)) || near(e.edge.at(1), v(0, 0, 0))
    }),
  )
}
