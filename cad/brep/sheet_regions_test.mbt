///|
test "choose a different support in each quadrant, including cuts ending on the frame" {
  let b = @nurbs.bezier(1)
  fn net(k : Double) -> @nurbs.Surface raise {
    @nurbs.surface(
      b,
      b,
      [0.0, 10].map(x => {
        [0.0, 8].map(y => {
          point: @solid.v(x, y, 6 + k * (x - 5) * (y - 4)),
          weight: 1,
        })
      }),
    )
  }
  let a = net(0.04)
  let d = net(-0.04)
  let cells = @brep.sheet_regions(a, d)
  assert_eq(cells.length(), 4)
  let left = @brep.spline_pad("hill", a)
  let right = @brep.spline_pad("valley", d)
  let saved = cells.map(c => c.pick)
  for
    bad in [
      saved[:3].to_owned(),
      saved + [saved[0]],
      [saved[0], saved[0], saved[2], saved[3]],
      [{ ..saved[0], x: 5, y: 4, }, saved[1], saved[2], saved[3]],
      [
        { ..saved[0], first_above: !saved[0].first_above, },
        saved[1],
        saved[2],
        saved[3],
      ],
    ] {
    assert_true(
      (Some(left.mutual_trim(right, bad)) catch { _ => None }) is None,
    )
  }
  for i in 0..<16 {
    let mut volume = 480.0
    let picks = cells.mapi((j, c) => {
      assert_true((c.projected_area_mm2 - 20).abs() < 1.0e-9)
      let use_second = (i & (1 << j)) != 0
      volume += if use_second == c.pick.first_above { -4.0 } else { 4.0 }
      { ..c.pick, use_second, }
    })
    let body = left.mutual_trim(right, picks.rev()).body()
    assert_eq(Json(body), Json(left.mutual_trim(right, picks).body()))
    body.validate()
    assert_true((body.properties().volume_mm3 - volume).abs() < 1.0e-8)
  }
}
