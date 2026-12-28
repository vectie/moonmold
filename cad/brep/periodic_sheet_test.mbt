///|
fn sleeve(degrees : Double) -> @brep.Sheet raise {
  let c = @nurbs.spline([0, 1], [@solid.v(10, 0, 0), @solid.v(10, 0, 8)])
  Turn(c, @solid.v(0, 0, 0), @solid.v(0, 0, 1), degrees)
}

///|
fn check_wrap(
  recipe : @brep.Sheet,
  d : Double,
  radial : Double,
) -> (Double, Double) raise {
  let charts = recipe.charts()
  let mut area = 0.0
  for chart in charts {
    area += chart.area_mm2
    for i, wire in chart.wires {
      for j, c in wire {
        for t in [0.0, 0.23, 0.54, 0.8, 1] {
          let uv = chart.uv[i][j].at(t).point
          sheet_close(
            c.at(t).sub(chart.support.at(uv.x, uv.y).point).length(),
            0,
          )
        }
      }
    }
  }
  let body = @brep.construct("sleeve", SheetSkin(recipe, d, 0.001)).body()
  body.validate()
  let volume = body.properties().volume_mm3
  assert_true(
    (volume - area * d.abs() * (1 + radial / 20)).abs() < 0.05,
    msg=Json([area, volume]).stringify(),
  )
  for level in [16, 32] {
    let mesh = body.mesh(density=level).topology()
    assert_eq(
      mesh.boundary_edges + mesh.nonmanifold_edges + mesh.orientation_errors,
      0,
    )
  }
  (area, volume)
}

///|
test "periodic sheet has two end rims and no radial seam walls" {
  let s = sleeve(360)
  let (a, _) = check_wrap(s, 1, 1)
  sheet_close(a, 160 * @math.PI)
}

///|
test "a rational opening crosses either seam and retains its area after a whole turn" {
  let s = sleeve(360)
  let open = @brep.Sheet::Bound(s, [round_uv(-0.025, 0.54, 0.08)])
  let (a, v) = check_wrap(open, 1, 1)
  let (b, w) = check_wrap(Bound(s, [round_uv(0.975, 0.54, 0.08)]), 1, 1)
  assert_true(a < 495 && a > 489)
  sheet_close(a, b)
  sheet_close(v, w)
  let (full, _) = check_wrap(Restore(open, "round"), -1.5, -1.5)
  sheet_close(full, 160 * @math.PI)
}

///|
test "moving a cut exactly through an extremum preserves the cap and its other hole" {
  let s = sleeve(-360)
  let rim = polygon_uv("slot", false, [
    (0.4, 0.3),
    (0.61, 0.26),
    (0.63, 0.73),
    (0.43, 0.66),
  ])
  let slot = @brep.Sheet::Bound(s, [rim, round_uv(1.08, 0.5, 0.08)])
  let (a, _) = check_wrap(slot, 1, -1)
  let (b, _) = check_wrap(Swap(slot), -1, -1)
  sheet_close(a, b)
  let (c, _) = check_wrap(Restore(slot, "round"), 1, -1)
  assert_true(c > a)
}

///|
test "periodic validation compares translated neighbours before splitting" {
  let a = round_uv(-0.04, 0.53, 0.09)
  let b = { ..a, name: "other", edges: round_uv(0.99, 0.56, 0.08).edges, }
  let s = sleeve(360)
  let conflict = @brep.Sheet::Bound(s, [a, b])
  assert_true((Some(conflict.check_trims()) catch { _ => None }) is None)
  @brep.Sheet::Restore(conflict, "other").check_trims()
  let partial = @brep.Sheet::Bound(sleeve(359), [a])
  assert_true((Some(partial.check_trims()) catch { _ => None }) is None)
}
