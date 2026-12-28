///|
fn wrapped_cut(y : Double) -> (Sheet, Sheet) raise {
  let profile = @nurbs.spline([0, 1], [v(10, 0, 0), v(10, 0, 8)])
  let sleeve = Sheet::Turn(profile, v(0, 0, 0), v(0, 0, 1), 360)
  let b = @nurbs.bezier(1)
  let wall = Sheet::Net(
    @nurbs.surface(
      b,
      b,
      [-15.0, 15].map(x => [0.0, 8].map(z => { point: v(x, y, z), weight: 1, })),
    ),
  )
  (sleeve, wall)
}

///|
test "two axial sections retain the intended sector through a change of seam" {
  let (a, b) = wrapped_cut(2)
  let split = a.divide(b)
  assert_eq(split.first.length(), 2)
  assert_eq(split.second.length(), 3)
  let all = Sheet::Keep(a, b, false, split.first.map(p => p.key))
  assert_eq(all.charts().length(), 2)
  for c in split.first {
    let kept = Sheet::Divide(a, b, false, c.key)
    assert_true((kept.face().area_mm2 - c.area_mm2).abs() < EPS)
    for y in [-2.0, 0, 1.5, 50.0.sqrt()] {
      let (_, wall) = wrapped_cut(y)
      let revised = Sheet::Divide(a, wall, false, c.key)
      let expected = 80.0 *
        (
          @math.PI +
          (if c.area_mm2 < 250 { -2.0 } else { 2.0 }) * @math.asin(y / 10)
        )
      let area = revised.face().area_mm2
      assert_true((area - expected).abs() < EPS)
    }
    let body = construct("sector", SheetSkin(kept, 1, 0.001)).body()
    assert_eq(kept.face().loops[0].edges.length(), 4)
    body.validate()
    assert_true((body.properties().volume_mm3 - c.area_mm2 * 1.05).abs() < 0.05)
  }
}

///|
test "a sloping cut crosses the original seam in both directions" {
  let (a, _) = wrapped_cut(0)
  let b = @nurbs.bezier(1)
  let cutter = Sheet::Net(
    @nurbs.surface(
      b,
      b,
      [-15.0, 15].map(x => {
        [0.0, 8].map(z => { point: v(x, z / 2 - 2, z), weight: 1, })
      }),
    ),
  )
  for sheet in [a, Swap(a)] {
    let split = cutter.divide(sheet)
    assert_eq(split.second.length(), 2)
    for p in split.second {
      assert_true((p.area_mm2 - 80.0 * @math.PI).abs() < 1.0e-5)
    }
  }
}

///|
test "a ring cut separates the periodic height and punctures the planar sheet" {
  let (tube, _) = wrapped_cut(0)
  let b = @nurbs.bezier(1)
  for slope in [0.0, 0.12] {
    let lid = Sheet::Net(
      @nurbs.surface(
        b,
        b,
        [-15.0, 15].map(x => {
          [-15.0, 15].map(y => { point: v(x, y, 3 + slope * x), weight: 1, })
        }),
      ),
    )
    let split = tube.divide(lid)
    assert_eq(split.axis(false), 1)
    let barrel = split.support(false)
    for piece in split.seams {
      for i in 0..<=24 {
        let t = i.to_double() / 24
        let uv = wrap_point(piece.first.at(t).point)
        let q = piece.second.at(t).point
        assert_true(near(barrel.at(uv.x, uv.y).point, piece.edge.at(t)))
        assert_true(
          near(split.support(true).at(q.x, q.y).point, piece.edge.at(t)),
        )
      }
    }
    assert_eq(split.first.length(), 2)
    assert_eq(split.second.length(), 2)
    for c in split.first {
      let recipe = Sheet::Divide(tube, lid, false, c.key)
      let height = if c.area_mm2 < 250 { 3.0 } else { 5.0 }
      let area = height * 20 * @math.PI
      assert_true((c.area_mm2 - area).abs() < 0.00001)
      assert_eq(recipe.charts().length(), 2)
      assert_eq(recipe.open_faces().length(), 2)
      let body = construct("ring", SheetSkin(recipe, 1, 0.001)).body()
      body.validate()
      assert_true((body.properties().volume_mm3 - area * 1.05).abs() < 0.05)
    }
  }
}

///|
test "a seam crossing hole stays with the sector carrying its physical rim" {
  let (s, wall) = wrapped_cut(4)
  let slot = SheetLoop::{
    name: "vent",
    outer: false,
    edges: natural_perimeter().edges.map(c => {
      @nurbs.curve(
        c.basis,
        c.poles.map(p => {
          ..p,
          point: v(0.98 + p.point.x * 0.04, 0.3 + p.point.y * 0.35, 0),
        }),
      )
    }),
  }
  let tube = Sheet::Bound(s, [slot])
  let split = tube.divide(wall)
  guard split.first.filter(p => p.loops.length() == 2) is [part] else {
    fail("Lost vent")
  }
  let picked = Sheet::Divide(tube, wall, false, part.key)
  assert_eq(picked.face().loops[1].name, "vent")
  let restored = Sheet::Restore(picked, "vent").face()
  assert_true(
    (restored.area_mm2 - 80.0 * (@math.PI + 2.0 * @math.asin(0.4))).abs() < EPS,
  )
}
