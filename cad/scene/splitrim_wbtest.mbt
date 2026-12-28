///|
fn twin_stock(drop : Double) -> Form raise {
  let u = @nurbs.bezier(4)
  let t = @nurbs.bezier(2)
  fn side(upper : Bool) -> Form raise {
    let grid = [9.0, -15, 59.0 / 3, -15, 9].mapi((i, x2) => {
      [4.0, -4, 4].mapi((j, y2) => {
        let z = 4.0 + 0.01 * (i.to_double() - 2) * (j.to_double() - 1) * 2
        let gap = 0.2 - 0.1 * (x2 + y2)
        let point = v(
          i.to_double(),
          2 * j.to_double(),
          if upper {
            z + gap - (if i == 2 && j == 1 { drop } else { 0.0 })
          } else {
            z
          },
        )
        @nurbs.Pole::{ point, weight: 1, }
      })
    })
    Feature(
      if upper {
        "saddle"
      } else {
        "plate"
      },
      SplinePad(@nurbs.surface(u, t, grid)),
    )
  }
  Common(side(true), side(false))
}

///|
// The original gap is 0.2 - 0.1*((x*x - 1)^2 + y*y), measured
// from the middle of the pad. Dropping one pole changes the sign
// at the neck but retains a positive pocket on either side.
test "a split produces two same-owner choices on opposite sides of the saddle" {
  let full = twin_stock(0)
  let whole = boundary_for(full)
  guard whole.rolling_loops("part") is [(saved, _)] else {
    fail("Expected one loop")
  }
  let original = Form::Direct("fillet", saved, Fillet(0.08, []), full)
  let warm = compiled([original], None)
  let old = warm.exact.boundary(0)
  assert_true((old.properties().volume_mm3 - 61.8664700017).abs() < 1.0e-8)
  let divided = twin_stock(14.0 / 15)
  let stock = boundary_for(divided)
  let paths = stock.rolling_loops("part")
  assert_eq(paths.length(), 2)
  assert_true(
    try {
      ignore(stock.rolling_station(saved))
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(boundary_for(Direct("fillet", saved, Fillet(0.08, []), divided)))
      false
    } catch {
      _ => true
    },
  )
  let sides = []
  for (key, curves) in paths {
    assert_eq(Json(key.plain()), Json(saved.plain()))
    let left = curves[0].at(0).x < 2
    sides.push(left)
    let revised = Form::Direct("fillet", key, Fillet(0.08, []), divided)
    let result = compiled([revised], Some(warm)).exact.boundary(0)
    assert_true((result.properties().volume_mm3 - 61.425697308).abs() < 1.0e-8)
    let bands = result.faces.filter(f => {
      f.sources.any(s => s.has_prefix("fillet/round/"))
    })
    assert_eq(bands.length(), 2)
    for f in bands {
      guard f.surface is Spline(net) else { fail("Lost fitted band") }
      for i in 0..<=16 {
        assert_true((net.at(i.to_double() / 16, 0.5).point.x < 2) == left)
      }
    }
    guard result.rolling_loops("part") is [(_, other)] else {
      fail("Lost the sharp sibling")
    }
    assert_true((other[0].at(0).x < 2) != left)
    check_ball(result, 0.08, feature="fillet")
    let opened = replay_round(revised, result)
    // STEP loses feature labels. The supports span the entire width.
    // Only the two rational strips have control hulls on one side.
    let mut strips = 0
    for face in opened.faces {
      guard face.surface is Spline(net) else { continue }
      let xs = net.net.flatten().map(p => p.point.x)
      if xs.all(x => x < 2) || xs.all(x => x > 2) {
        assert_eq(xs[0] < 2, left)
        strips += 1
      }
    }
    assert_eq(strips, 2)
  }
  assert_true(sides[0] != sides[1])
}
