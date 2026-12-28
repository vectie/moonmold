///|
fn rolling_stock(h : Double, swap : Bool) -> Form raise {
  let (a, b) = window_pair(3, h)
  let first = Form::Feature("dome", SplinePad(a))
  let second = Form::Feature("bowl", SplinePad(b))
  if swap {
    Common(second, first)
  } else {
    Common(first, second)
  }
}

///|
// Reconstruct the ball twice, independently of the fitted control rows.
// Evaluate off the fitter's stations as well as at the ends.
fn check_ball(
  body : @brep.Body,
  r : Double,
  feature~ : String = "soft",
  strips_expected~ : Int32 = 2,
) -> Unit raise {
  let nets = []
  let strips = []
  for f in body.faces {
    if f.surface is Spline(s) {
      if f.sources.any(name => name.has_prefix(feature + "/round/")) {
        assert_false(f.positive)
        strips.push(s)
      } else if f.loops.any(loop_ => {
          loop_.any(u => {
            body.edges[u.edge].faces.any(j => {
              body.faces[j].sources.any(name => {
                name.has_prefix(feature + "/round/")
              })
            })
          })
        }) {
        nets.push(s)
      }
    }
  }
  assert_eq(strips.length(), strips_expected)
  assert_eq(nets.length(), 2)
  for strip in strips {
    for k in 0..<=23 {
      let t = k.to_double() / 23
      let centers = [0.0, 1].map(w => {
        let f = strip.at(t, w)
        let mut count = 0
        let mut center = f.point
        for net in nets {
          let (u, z) = net.project(f.point)
          let g = net.at(u, z)
          if g.point.sub(f.point).length() < 1.0e-8 {
            count += 1
            let n = g.normal()
            assert_true(f.normal().add(n).length() < 1.0e-6)
            center = g.point.sub(n.scale(r))
          }
        }
        assert_eq(count, 1)
        center
      })
      assert_true(centers[0].sub(centers[1]).length() < 1.0e-8)
      for w in [0.0, 0.25, 0.5, 0.75, 1] {
        let frame = strip.at(t, w)
        let delta = frame.point.sub(centers[0])
        assert_true((delta.length() - r.abs()).abs() < 1.0e-8)
        assert_true(frame.normal().scale(-r).sub(delta).length() < 1.0e-7)
      }
    }
  }
}

///|
fn replay_round(form : Form, result : @brep.Body) -> @brep.Body raise {
  result.validate()
  let topo = result.mesh(density=24).topology()
  assert_eq(
    topo.boundary_edges + topo.nonmanifold_edges + topo.orientation_errors,
    0,
  )
  let opened = decode_scene(import_step(exported([form])).stringify())
  let restored = boundary_for(opened.objects[0].shape)
  restored.validate()
  assert_eq(restored.faces.length(), result.faces.length())
  assert_true(
    (result.properties().volume_mm3 - restored.properties().volume_mm3).abs() <
    1.0e-8,
  )
  restored
}

///|
test "both sharp intervals produce the same rolling band with tangent contact on both supports" {
  let f = rolling_stock(0.08, false)
  let b = boundary_for(f)
  let picks = []
  for k, e in b.edges {
    if e.faces.all(j => b.faces[j].surface is Spline(_)) {
      picks.push(b.bind("part", Edge, k))
    }
  }
  assert_eq(picks.length(), 2)
  let form = Form::Direct("soft", picks[0], Fillet(0.01, []), f)
  let result = boundary_for(form)
  assert_eq(
    Json(result),
    Json(boundary_for(Direct("soft", picks[1], Fillet(0.01, []), f))),
  )
  let removed = b.properties().volume_mm3 - result.properties().volume_mm3
  assert_true(removed > 1.0e-7 && removed < 1.1e-7)
  check_ball(result, 0.01)
  ignore(replay_round(form, result))
}

///|
test "negative offset follows a concave intersection and adds material" {
  guard rolling_stock(0.08, false) is Common(a, b) else {
    fail("Missing stock")
  }
  let stock = Form::Join([a, b])
  let base = boundary_for(stock)
  guard base.rolling_loops("part") is [(key, _)] else {
    fail("Expected a concave rim")
  }
  let result = boundary_for(Direct("soft", key, Fillet(0.1, []), stock))
  check_ball(result, -0.1)
  assert_true(result.properties().volume_mm3 > base.properties().volume_mm3)
}

///|
test "a moving cut across the round keeps both trimmed bands and their shared sections" {
  let stock = rolling_stock(0.08, false)
  let b = boundary_for(stock)
  let p = b.rolling_loops("part")[0].0
  let f = Form::Direct("soft", p, Fillet(0.01, []), stock)
  let mut last = 0.0
  let mut prev = None
  for x in [4.75, 5.25] {
    let tool = Form::Move(v(x, -1, -1), Feature("cut", Box(9, 12, 10)))
    let cut = Form::Cut(f, [tool])
    let warm = compiled([cut], prev)
    prev = Some(warm)
    let result = warm.exact.boundary(0)
    let volume = result.properties().volume_mm3
    assert_true(volume > last)
    last = volume
    assert_eq(
      result.faces
      .filter(face => face.sources.any(label => label.has_prefix("soft/round/")))
      .length(),
      2,
    )
    ignore(replay_round(cut, result))
  }
}

///|
test "track both directed intervals across gap edits and reversing the operands" {
  let b = boundary_for(rolling_stock(0.08, false))
  let picks = []
  for i, e in b.edges {
    if e.faces.all(j => b.faces[j].surface is Spline(_)) {
      for t in [0.25, 0.5, 0.75] {
        let r : @brep.Reference = @json.from_json(
          Json(b.bind("part", Edge, i, hint=e.curve.at(t))),
        )
        picks.push(r)
      }
    }
  }
  assert_eq(picks.length(), 6)
  for h in [0.079, 0.08, 0.081] {
    for swap in [false, true] {
      let f = rolling_stock(h, swap)
      let body = boundary_for(f)
      for pick in picks {
        if h != 0.08 {
          assert_true(
            try {
              ignore(body.locate("part", pick))
              false
            } catch {
              _ => true
            },
          )
        }
        let (k, pt) = body.rolling_station(pick)
        let x = pt.x - 5
        let y = pt.y - 4
        assert_true(((x * x + y * y).sqrt() - (h / 0.08).sqrt()).abs() < 1.0e-7)
        assert_true(body.bind("part", Edge, k, hint=pt).witness is Some(_))
      }
      let rounded = boundary_for(Direct("soft", picks[1], Fillet(0.01, []), f))
      assert_eq(rounded.faces.length(), 9)
      check_ball(rounded, 0.01)
    }
  }
}

///|
test "a lost producer or interrupted path cannot inherit a rolling selection" {
  let stock = rolling_stock(0.08, false)
  let key = boundary_for(stock).rolling_loops("part")[0].0
  let (a, b) = window_pair(5, 0.081)
  let (c, d) = window_pair(3, 0.081)
  for
    form in [
      Form::Common(Feature("dome", SplinePad(a)), Feature("bowl", SplinePad(b))),
      Common(Feature("other", SplinePad(c)), Feature("bowl", SplinePad(d))),
    ] {
    let revised = boundary_for(form)
    assert_true(
      try {
        ignore(revised.rolling_station(key))
        false
      } catch {
        _ => true
      },
    )
    assert_true(
      try {
        ignore(boundary_for(Direct("soft", key, Fillet(0.01, []), form)))
        false
      } catch {
        _ => true
      },
    )
  }
}
