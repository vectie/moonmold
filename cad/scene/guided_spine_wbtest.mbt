///|
// Three different local sections, with a fourth interpolation point
// only on the far corner. Neither the path nor wall zero has this knot.
fn guided_spine(path : @nurbs.Curve, delta : Double) -> Form raise {
  let ts = [0.0, 0.5, 1]
  let rows = [4.0, 3, 4].map(w => {
    closed_polygon([v(0, 0, 0), v(w, 0, 0), v(w, 3, 0), v(0, 3, 0)])
  })
  let guides = Array::makei(4, j => {
    let pts = rows.map(row => row[j].poles[0].point)
    if j == 2 {
      pts.insert(1, v(3.3125 + delta, 3, 0))
      @nurbs.spline([0, 0.25, 0.5, 1], pts)
    } else {
      @nurbs.spline(ts, pts)
    }
  })
  Feature(
    "grip",
    Freeform(GuidedSpine(ts, rows, guides, path, v(1, 0, 0), 0, 0.005)),
  )
}

///|
test "guided spine integrates the changing profile and retains the remote guide break" {
  let path = sheet_line(v(2, -5, 3), v(2, -5, 27))
  for (d, target) in [(0.0, 243.0), (0.25, 244.56521739130434)] {
    let body = check_construction(guided_spine(path, d))
    let volume = body.properties().volume_mm3
    assert_true((volume - target).abs() < 1.0e-7, msg=volume.to_string())
    for f in body.faces {
      if f.surface is Spline(s) {
        assert_true(s.u.breaks().contains(0.25))
        if f.sources.contains("grip/wall/2") {
          assert_true(
            s.at(0.25, 0).point.sub(v(5.3125 + d, -2, 9)).length() < 1.0e-8,
          )
        }
      }
    }
  }
}

///|
test "guided spine moves sections with the tangent, edits twist and reuses other producers" {
  let path = @nurbs.spline([0, 0.25, 0.5, 0.75, 1], [
    v(3, -2, 0),
    v(4, 0, 8),
    v(6, 2, 16),
    v(9, 2, 24),
    v(10, -1, 32),
  ])
  let original = guided_spine(path, 0.25)
  let mut prior = None
  let mut end_axis : Vec? = None
  for a in [0.0, 25.0] {
    let form = original.configured([
      { object: "a", feature: "grip", setting: Twist(a), },
    ])
    let body = check_construction(form)
    let live = compiled([form, Box(1, 1, 1)], prior)
    assert_eq(Json(live.exact.boundary(0)), Json(body))
    if prior is Some(_) {
      assert_true(live.exact.reused > 0)
    }
    prior = Some(live)
    for (t, w) in [(0.0, 4.0), (0.25, 3.5625), (0.5, 3), (1, 4)] {
      let points = []
      for i in 0..<4 {
        guard body.faces.search_by(f => {
            f.sources.contains("grip/wall/" + i.to_string())
          })
          is Some(k) &&
          body.faces[k].surface is Spline(s) else {
          fail("Missing transported wall")
        }
        let p = s.at(t, 0).point
        let jet = path.at(t)
        assert_true(p.sub(jet.point).dot(jet.tangent.unit()).abs() < 1.0e-7)
        points.push(p)
      }
      assert_true(points[0].sub(path.at(t).point).length() < 1.0e-7)
      assert_true((points[2].sub(points[3]).length() - w).abs() < 1.0e-7)
      if t == 1 {
        let u = points[1].sub(points[0]).unit()
        if end_axis is Some(start) {
          let turn = @math.atan2(
            path.at(1).tangent.unit().dot(start.cross(u)),
            start.dot(u),
          )
          assert_true((turn * 180 / @math.PI - a).abs() < 0.01)
        }
        end_axis = Some(u)
      }
    }
  }
}

///|
test "guided spine rejects an off-plane guide and a missed crossing" {
  guard guided_spine(sheet_line(v(0, 0, 0), v(0, 0, 24)), 0.25)
    is Feature(_, Freeform(GuidedSpine(ts, rows, rails, path, x, twist, tol))) else {
    fail("No sweep")
  }
  for
    (t, reason) in [
      (0.25, "planar local sections"),
      (0.5, "Guide misses section"),
    ] {
    let broken = rails.copy()
    broken[2] = @nurbs.spline(
      [0, 0.25, 0.5, 1],
      [0.0, 0.25, 0.5, 1].map(u => {
        let p = rails[2].at(u).point
        if u == t {
          p.add(v(0, 0, 0.1))
        } else {
          p
        }
      }),
    )
    let error = try {
      ignore(
        boundary_for(
          Freeform(GuidedSpine(ts, rows, broken, path, x, twist, tol)),
        ),
      )
      "accepted"
    } catch {
      e => e.to_string()
    }
    assert_true(error.contains(reason), msg=error)
  }
}
