///|
// Projective parameter changes in both directions. Changing weights
// leaves the square in space unchanged but moves a hole at fixed UV.
fn retimed_plane(dx : Double, sx : Double, sy : Double) -> Sheet raise {
  let d = @nurbs.bezier(1)
  Net(
    @nurbs.surface(
      d,
      d,
      [0.0, 1].map(u => {
        [0.0, 1].map(t => {
          point: v(dx + 10 * u, 8 * t, 2),
          weight: (if u == 0 { 1.0 } else { sx }) *
          (if t == 0 { 1.0 } else { sy }),
        })
      }),
    ),
  )
}

///|
fn verify_overlap_images(
  a : Sheet,
  b : Sheet,
  area : Double,
  holes : Int32,
) -> Unit raise {
  let hit = a.divide(b)
  guard hit.overlaps is [patch] else { fail("Missing coincident region") }
  assert_eq(hit.seams.length(), 0)
  assert_eq(hit.first.length(), 1)
  assert_eq(hit.second.length(), 1)
  assert_true(
    (patch.area_mm2 - area).abs() < 1.0e-6,
    msg="Unexpected area " +
      patch.area_mm2.to_string() +
      " expected " +
      area.to_string(),
  )
  assert_eq(patch.loops.length(), holes + 1)
  let left = a.face().support
  let right = b.face().support
  for wire in patch.loops {
    for segment in wire {
      assert_true(segment.edge.matches_pcurve(left, segment.first))
      assert_true(segment.edge.matches_pcurve(right, segment.second))
    }
  }
}

///|
test "projective speed changes preserve spatial holes instead of copying UV coordinates" {
  let a = retimed_plane(0, 1, 1)
  let b = retimed_plane(0, 2, 0.5)
  let hole = band_vent("port", 0.5, 0.5)
  let x = Sheet::Bound(a, [hole])
  let y = Sheet::Bound(b, [hole])
  fn at(t : Double, s : Double) {
    s * t / (1 - t + s * t)
  }
  let loss = 80.0 *
    (at(0.53, 2) - at(0.47, 2)) *
    (at(0.55, 0.5) - at(0.45, 0.5))
  let area = 80.0 - 0.48 - loss
  for (first, second) in [(x, y), (y, x), (x, Swap(y)), (Swap(y), x)] {
    verify_overlap_images(first, second, area, 2)
  }
  let shifted = Sheet::Bound(retimed_plane(2, 2, 0.5), [hole])
  for (first, second) in [(x, shifted), (shifted, x)] {
    verify_overlap_images(first, second, area - 16, 2)
  }
}

///|
test "coupled coordinates carry independent holes through real curved space in both orders" {
  let base = warped_saddle(0, 0)
  let curved = warped_saddle(0.7, 0.45)
  let a = Sheet::Net(base)
  let b = Sheet::Net(curved)
  let total = a.face().area_mm2
  verify_overlap_images(a, b, total, 0)
  let x = Sheet::Bound(a, [band_vent("port", 0.25, 0.28)])
  let y = Sheet::Bound(b, [band_vent("slot", 0.67, 0.61)])
  let area = x.face().area_mm2 + y.face().area_mm2 - total
  verify_overlap_images(x, y, area, 2)
  verify_overlap_images(y, x, area, 2)
}

///|
test "coincidence needs a full area proof with a stricter error than STEP association" {
  let s = warped_saddle(0, 0)
  let t = warped_saddle(0.7, 0.45)
  let bump = warped_saddle(0.7, 0.45, drift=2.0e-7)
  assert_true(near(t.at(0.5, 0.5).point, bump.at(0.5, 0.5).point))
  assert_true(recharted_patch(s, t))
  assert_false(recharted_patch(s, bump))
  assert_false(recharted_patch(bump, s))
  let reversed = chart_knot(t, 0.27)
  assert_true(recharted_patch(chart_knot(s, 0.7), reversed))
}

///|
test "a narrow strip crossing an opening does not silently choose one island" {
  let a = retimed_plane(0, 1, 1)
  let b = Sheet::Bound(a, [band_vent("window", 0.5, 0.5)])
  let narrow = Sheet::Trim(a, 0.49, 0.51, 0, 1)
  let split = narrow.divide(b)
  assert_eq(split.overlaps.length(), 2)
  assert_true(split.shared_holes() is None)
  assert_true(
    try {
      ignore(Sheet::Shared(narrow, b, 0).face())
      false
    } catch {
      _ => true
    },
  )
  let wide = Sheet::Trim(a, 0.4, 0.6, 0, 1)
  let linked = Sheet::Shared(wide, b, 1)
  assert_true((linked.face().area_mm2 - 15.52).abs() < 1.0e-7)
  let edited = Sheet::Shared(Trim(a, 0.4, 0.7, 0, 1), b, 1)
  assert_true((edited.face().area_mm2 - 23.52).abs() < 1.0e-7)
}
