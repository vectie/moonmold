///|
test "cutting first creates a bounded rolling path with the same material as cutting a finished loop" {
  let stock = rolling_stock(0.08, false)
  let key = boundary_for(stock).rolling_loops("part")[0].0
  let round = Form::Direct("soft", key, Fillet(0.3, []), stock)
  for x in [4.75, 5.25] {
    let tool = Form::Move(v(x, -1, -1), Feature("cut", Box(9, 12, 10)))
    let sharp = Form::Cut(stock, [tool])
    let body = boundary_for(sharp)
    let paths = body.rolling_chains("part")
    guard paths is [(pick, curves)] else { fail("Missing chain") }
    assert_eq(curves.length(), 2)
    assert_true(body.rolling_loops("part").is_empty())
    let revised = Form::Direct("soft", pick, Fillet(0.3, []), sharp)
    let after = boundary_for(revised)
    let before = boundary_for(Cut(round, [tool]))
    let a = after.properties().volume_mm3
    let b = before.properties().volume_mm3
    assert_true((a - b).abs() < 1.0e-8)
    assert_true(a < body.properties().volume_mm3)
    check_ball(after, 0.3, strips_expected=1)
    let opened = replay_round(revised, after)
    for result in [after, opened] {
      let mut ends = 0
      for k, e in result.edges {
        guard e.faces.any(i => {
          result.faces[i].surface is Spline(net) && net.u.degree == 8
        }) else {
          continue
        }
        if e.faces.any(i => result.faces[i].surface is Plane(_, _)) {
          ends += 1
          for j in 0..<=12 {
            let sample = result.trim_sample(k, j.to_double() / 12)
            assert_true(
              (sample.point.x - x).abs() < 1.0e-8 && sample.residual_mm < 1.0e-7,
            )
          }
        }
      }
      assert_eq(ends, 2)
    }
    if x == 4.75 {
      let other = body.edges.search_by(e => e.curve == curves[1]).unwrap()
      let second = body.bind("part", Edge, other)
      let reselected = boundary_for(
        Direct("soft", second, Fillet(0.3, []), sharp),
      )
      assert_true((reselected.properties().volume_mm3 - a).abs() < 1.0e-9)
    }
  }
}

///|
// Evaluate the serialized curves directly. Projecting a point back
// to its closest UV would hide an error in the speed along the edge.
fn check_step_traces(form : Form, count : Int32) -> Unit raise {
  let db = read_exchange(exported([form]))
  let mut found = 0
  for _, rows in db.rows {
    guard rows is [("SURFACE_CURVE", [_, basis, Group(items), _])] &&
      db.curve_record(basis).0 == "B_SPLINE_CURVE_WITH_KNOTS" &&
      db.spline(basis) is Trace(_) else {
      continue
    }
    found += 1
    assert_eq(items.length(), 2)
    let space = db.edge_spline(basis)
    for item in items {
      guard db.args(item, "PCURVE") is [_, face, rep] &&
        db.args(rep, "DEFINITIONAL_REPRESENTATION") is [_, Group([uv]), _] else {
        fail("Missing face trim")
      }
      let lift : (Double) -> @solid.Vec = match db.support(face) {
        Spline(s) => {
          let path = db.edge_spline(uv, space=Parametric(db.chart(face, s)))
          t => {
            let p = path.at(t).point
            s.at(p.x, p.y).point
          }
        }
        Plane(_, _) => {
          guard db.args(face, "PLANE") is [_, frame] else {
            fail("Missing plane")
          }
          let path = db.edge_spline(uv, space=Planar(db.frame(frame)))
          t => path.at(t).point
        }
        Cylinder(f, r) | Cone(f, r, _) => {
          let slope = match db.support(face) {
            Cone(_, _, m) => m
            _ => 0.0
          }
          let path = db.edge_spline(uv, space=Planar(@solid.identity()))
          t => {
            let p = path.at(t).point
            let d = r + slope * p.y
            f.point(v(d * @math.cos(p.x), d * @math.sin(p.x), p.y))
          }
        }
        _ => fail("Unexpected support")
      }
      for (a, b, _) in space.spans(0, 1) {
        for i in 0..<=8 {
          let t = a + (b - a) * i.to_double() / 8
          assert_true(space.at(t).point.sub(lift(t)).length() <= 1.0e-7)
        }
      }
    }
  }
  assert_eq(found, count)
}

///|
test "adaptive STEP intersections keep the same parameter on both faces through a round" {
  let stock = rolling_stock(0.08, false)
  let tool = Form::Move(v(5.25, -1, -1), Feature("cut", Box(9, 12, 10)))
  let sharp = Form::Cut(stock, [tool])
  let pick = boundary_for(sharp).rolling_chains("part")[0].0
  check_step_traces(sharp, 5)
  check_step_traces(Direct("soft", pick, Fillet(0.3, []), sharp), 5)
}
