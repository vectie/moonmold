///|
test "network pad edits a shared crossing and keeps an exact rectangular datum" {
  let layer = new_section(1, New)
  let heights = [6.0, 9, 6, 9, 14, 9, 6, 9, 6]
  let grid = ShapeOp::HeightGrid(heights, 0.45, 0.5)
  let next = grid.revise_freeform({ op: "height", args: [2, 2, 18], })
  assert_eq(heights[4], 14)
  for form in [grid, next] {
    let g = geom_fixture([{ ..layer, form, }])
    let (solid, _) = compile_geometry(
      geometry_record(native(Json(g))),
      None,
      None,
    )
    guard solid is ["Transform", _, ["Feature", "g1", ["Freeform", spec]]] else {
      fail("Missing network")
    }
    let construction : @brep.Construction = @json.from_json(spec)
    guard construction is NetworkPad(u, rows, w, guides) else {
      fail("Expected both families")
    }
    let patch = @nurbs.network(u, rows, w, guides)
    assert_true(
      (patch.at(0.45, 0.5).point.z - (if form == grid { 14.0 } else { 18.0 })).abs() <
      1.0e-8,
    )
    let b = @brep.construct("g1", construction).body()
    b.validate()
    assert_true(b.properties().volume_mm3 > 48 * 30 * 6)
  }
  for args in [[0.0, 1, 10], [2.5, 1, 10], [1, 2, 0], [2, 2]] {
    assert_true(
      (Some(grid.revise_freeform({ op: "height", args, })) catch { _ => None })
      is None,
    )
  }
}
