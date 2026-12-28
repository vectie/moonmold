///|
test "follow the moving intersection past the old point without moving the frame" {
  let basis = @nurbs.bezier(1)
  fn net(t : Double, rise : Double) -> @nurbs.Surface raise {
    @nurbs.surface(
      basis,
      basis,
      [0.0, 10].map(x => {
        [0.0, 8].map(y => {
          point: @solid.v(x, y, 8 + rise * (x - t)),
          weight: 1,
        })
      }),
    )
  }
  let b = net(0, 0)
  let right = @brep.spline_pad("flat", b)
  let tracks = @brep.sheet_tracks(net(2, 1), b)
  let saved = tracks.map(t => t.1.pick)
  let choices = tracks.map(t => @brep.RegionChoice::{
    key: t.0,
    use_second: t.1.pick.use_second,
  })
  assert_eq(choices.length(), 2)
  for t in [2.0, 4, 6, 7.5, 0.5, 2] {
    let a = net(t, 1)
    let left = @brep.spline_pad("ramp", a)
    let part = left.follow_trim(right, choices.rev()).body()
    part.validate()
    assert_true(
      (part.properties().volume_mm3 - (640.0 - 4 * t * t)).abs() < 1.0e-8,
    )
    if t == 7.5 {
      assert_true(
        (Some(left.mutual_trim(right, saved)) catch { _ => None }) is None,
      )
    }
  }
  for
    (a, valid) in [
      (net(7.5, 1), true),
      (net(3, -1), false),
      (net(-1, 1), false),
    ] {
    let left = @brep.spline_pad("ramp", a)
    for
      invalid in [
        [choices[0], choices[0]],
        [choices[1]],
        choices + [choices[0]],
      ] {
      assert_true(
        (Some(left.follow_trim(right, invalid)) catch { _ => None }) is None,
      )
    }
    if !valid {
      assert_true(
        (Some(left.follow_trim(right, choices)) catch { _ => None }) is None,
      )
    }
  }
}

///|
test "a central disc follows its surrounding annulus even when the old centre is outside" {
  // The signed gap is 0.01 (r²-1)(r²-4). Two levels of nested
  // loops distinguish the centre from the exterior of the same sign.
  fn pad(x0 : Double, scale : Double) -> @nurbs.Surface raise {
    let q = [9.0, 0, -3, 0, 9]
    let p = [81.0, -81, 81, -81, 81]
    let b = @nurbs.bezier(4)
    @nurbs.surface(
      b,
      b,
      q.mapi((i, u) => {
        q.mapi((j, w) => {
          let z = 8.0 + scale * (p[i] + p[j] + 2 * u * w - 5 * (u + w) + 4)
          {
            point: @solid.v(x0 + 1.5 * i.to_double(), 1.5 * j.to_double(), z),
            weight: 1,
          }
        })
      }),
    )
  }
  let start = @brep.sheet_tracks(pad(0, 0.01), pad(0, 0))
  assert_eq(start.length(), 3)
  let choices = start.map(t => @brep.RegionChoice::{
    key: t.0,
    use_second: t.0.path.length() != 2,
  })
  assert_eq(choices.filter(c => !c.use_second).length(), 1)
  let first = @brep.spline_pad("rings", pad(3, 0.01))
  let second = @brep.spline_pad("datum", pad(3, 0))
  let body = first.follow_trim(second, choices).body()
  body.validate()
  // Integrate the gap on the retained unit disk.
  assert_true(
    (body.properties().volume_mm3 - (288.0 + 0.01 * @math.PI * 11 / 6)).abs() <
    1.0e-7,
  )
}
