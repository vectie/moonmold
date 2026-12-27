///|
// The gap is h - 0.08*((x-5)^2+(y-4)^2). The two supports use
// distinct fractional parameter speeds and have different footprints.
fn window_pair(
  t : Double,
  h : Double,
) -> (@nurbs.Surface, @nurbs.Surface) raise {
  let basis = @nurbs.bezier(2)
  fn build(left : Bool) -> @nurbs.Surface raise {
    let (x0, x1, y0, y1) = if left {
      (0.0, 10.0, 0.0, 8.0)
    } else {
      (t, t + 8, 1.0, 9.0)
    }
    fn square(a : Double, b : Double) -> Array[Double] {
      [a * a, a * b, b * b]
    }
    let rows = square(x0 - 5, x1 - 5).mapi((i, x2) => {
      square(y0 - 4, y1 - 4).mapi((j, y2) => {
        let x = x0 + (x1 - x0) * i.to_double() / 2
        let y = y0 + (y1 - y0) * j.to_double() / 2
        let z = 6.0 +
          0.015 * (x - 5) * (y - 4) +
          (if left { -0.04 * (x2 + y2) } else { 0.04 * (x2 + y2) - h })
        let weight = if left {
          [1.0, 1.5, 2.25][i] * [1.0, 0.75, 0.5625][j]
        } else {
          [1.0, 0.875, 0.765625][i] * [1.0, 1.25, 1.5625][j]
        }
        @nurbs.Pole::{ point: v(x, y, z), weight, }
      })
    })
    @nurbs.surface(basis, basis, rows)
  }
  (build(true), build(false))
}

///|
test "overlap distinguishes interior, trim and exterior contacts at both parameter speeds" {
  for
    (t, h, points, rim, edges) in [
      (3.0, 0.08, 0, 0, 2),
      (4, 0.08, 0, 0, 2),
      (5, 0.08, 0, 0, 1),
      (6, 0.08, 0, 1, 0),
      (6.25, 0.08, 0, 0, 0),
      (4.5, 0, 1, 0, 0),
      (5, 0, 1, 0, 0),
      (5.5, 0, 0, 0, 0),
    ] {
    let (a, b) = window_pair(t, h)
    for (x, y) in [(a, b), (b, a)] {
      let report = @brep.sheet_intersection(x, y)
      assert_eq(report.touches.length(), points)
      assert_eq(report.boundary_points.length(), rim)
      assert_eq(report.curves.length(), edges)
      for event in report.touches {
        assert_true(event.point.sub(v(5, 4, 6)).length() < 1.0e-9)
      }
      for p in report.boundary_points {
        assert_true(p.sub(v(6, 4, 5.96)).length() < 1.0e-9)
      }
      for c in report.curves {
        for i in 0..<=32 {
          let p = c.at(i.to_double() / 32)
          let dx = p.x - 5
          let dy = p.y - 4
          assert_true(
            p.x >= t - 1.0e-7 && ((dx * dx + dy * dy).sqrt() - 1).abs() < 1.0e-7,
          )
        }
      }
    }
  }
}

///|
test "overlap clip, rim grazing, material balance and recovery under revision" {
  let mut previous = None
  let mut original = None
  for t in [5.5, 4, 6, 5.5] {
    let (a, b) = window_pair(t, 0.08)
    let first = Form::Feature("dome", SplinePad(a))
    let second = Form::Feature("bowl", SplinePad(b))
    let forms = [
      Form::Common(first, second),
      Join([first, second]),
      Cut(first, [second]),
      Cut(second, [first]),
    ]
    let live = compiled(forms, previous)
    previous = Some(live)
    let w = 10.0 - t
    let m = t / 2
    let d = t - 5
    // Integrate 4*0.08*(1-x^2)^(3/2)/3 from d to 1.
    let loss = 0.08 *
      (3.0 * @math.acos(d) - d * (5.0 - 2.0 * d * d) * (1.0 - d * d).sqrt()) /
      6
    let common = 7.0 *
      w *
      (6.0 + 0.015 * m * 0.5 - 0.04 * (w * w / 12 + m * m + 49.0 / 12 + 0.25)) -
      loss
    let va = boundary_for(first).properties().volume_mm3
    let vb = boundary_for(second).properties().volume_mm3
    for i, expected in [common, va + vb - common, va - common, vb - common] {
      if t == 4 && i >= 2 {
        guard live.exact.values[live.exact.roots[i]] is Err(reason) else {
          fail("Point-connected cut")
        }
        assert_true(reason.contains("Nonmanifold vertex"))
        continue
      }
      let body = live.exact.boundary(i)
      body.validate()
      assert_true((body.properties().volume_mm3 - expected).abs() < 1.0e-7)
      for face in body.faces {
        if face.surface is Spline(net) {
          assert_true(net == a || net == b)
        }
      }
      let top = body.mesh(density=16).topology()
      assert_eq(
        top.orientation_errors + top.nonmanifold_edges + top.boundary_edges,
        0,
      )
    }
    let bytes = exported([forms[0]])
    if t == 5.5 {
      if original is Some(saved) {
        assert_eq(bytes, saved)
      }
      original = Some(bytes)
    }
    let opened = decode_scene(import_step(bytes).stringify())
    let body = boundary_for(opened.objects[0].shape)
    assert_true((body.properties().volume_mm3 - common).abs() < 1.0e-7)
  }
}

///|
test "overlap with a nested plane retains the through opening and original datum" {
  let (s, _) = window_pair(3, 0)
  let stock = Form::Feature("stock", SplinePad(s))
  for (x, y) in [(2.0, 2.0), (0.0, 0.0), (3.0, 0.0)] {
    let tool = Form::Move(v(x, y, 0), Box(3, 3, 9))
    let cut = boundary_for(Cut(stock, [tool]))
    let common = boundary_for(Common(stock, tool))
    let sum = cut.properties().volume_mm3 + common.properties().volume_mm3
    assert_true(
      (sum - boundary_for(stock).properties().volume_mm3).abs() < 1.0e-7,
    )
    assert_true(cut.faces.any(f => f.loops.length() == 2) == (x == 2))
  }
}

///|
test "overlap STEP retains both the detached lens and remaining stock" {
  let (a, b) = window_pair(3, 0.08)
  let shape = Form::Cut(SplinePad(a), [SplinePad(b)])
  let stock = boundary_for(shape)
  assert_eq(stock.shells.length(), 2)
  let read = decode_scene(import_step(exported([shape])).stringify())
  let parts = read.objects.map(obj => {
    boundary_for(obj.shape).properties().volume_mm3
  })
  guard parts is [x, y] else { fail("Missing separate material island") }
  assert_true((x.min(y) - 0.04 * @math.PI).abs() < 1.0e-7)
  assert_true((x + y - stock.properties().volume_mm3).abs() < 1.0e-7)
}

///|
test "overlap short arc near an exterior rim preserves the narrow wall at display density" {
  for t in [5.9999, 5.99999] {
    let (a, b) = window_pair(t, 0.08)
    let polynomial = @nurbs.surface(
      b.u,
      b.v,
      b.net.map(row => row.map(p => { ..p, weight: 1, })),
    )
    let first = Form::Feature("dome", SplinePad(a))
    let second = Form::Feature("bowl", SplinePad(polynomial))
    for shape in [Form::Common(first, second), Cut(first, [second])] {
      let body = boundary_for(shape)
      for density in [16, 48, 96] {
        let mesh = body.mesh(density~)
        let top = mesh.topology()
        assert_eq(
          top.orientation_errors + top.nonmanifold_edges + top.boundary_edges,
          0,
        )
      }
    }
  }
}

///|
test "overlap retains the picked part of an intersection when the rim moves" {
  fn common(t : Double) -> @brep.Body raise {
    let (a, b) = window_pair(t, 0.08)
    boundary_for(
      Common(Feature("dome", SplinePad(a)), Feature("bowl", SplinePad(b))),
    )
  }
  let first = common(3)
  let id = "overlap"
  let picks = []
  for i, key in first.catalog(id).edges {
    if key.owners == [["bowl/top"], ["dome/top"]] {
      for t in [0.25, 0.5, 0.75] {
        let point = first.edges[i].curve.at(t)
        let pick = first.bind(id, Edge, i, hint=point)
        let saved : @brep.Reference = @json.from_json(Json(pick))
        assert_eq(first.locate(id, saved), i)
        // Earlier saves recorded the datum at the trace midpoint.
        let old = Json(saved)
        guard old is { "witness": Object(w), .. } else {
          fail("Missing witness")
        }
        w["direction"] = Json(first.datum(id, saved).frame.z)
        let legacy : @brep.Reference = @json.from_json(old)
        assert_eq(first.locate(id, legacy), i)
        picks.push(saved)
      }
    }
  }
  assert_eq(picks.length(), 6)
  for t in [3.5, 4.5, 5, 5.5, 6, 6.25, 3] {
    let next = common(t)
    for pick in picks {
      let p = pick.witness.unwrap().point
      if p.x > t {
        let i = next.locate(id, pick)
        assert_true(next.edges[i].curve is Trace(_))
      } else {
        assert_true(
          try {
            ignore(next.locate(id, pick))
            false
          } catch {
            _ => true
          },
        )
      }
    }
  }
}
