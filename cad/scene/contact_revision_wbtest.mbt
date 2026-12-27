///|
// The gap is h - 0.08 (X² + 0.6 XY + 1.25 Y²) divided by a positive
// weight function. Both surfaces also carry a common twist.
fn tilted_pair(
  h : Double,
  rational : Bool,
  raise_order : Bool,
) -> (@nurbs.Surface, @nurbs.Surface) raise {
  let cx = 4.75
  let cy = 3.25
  let b = @nurbs.bezier(2)
  let dx = [cx * cx, cx * (cx - 10), (10 - cx) * (10 - cx)]
  let dy = [cy * cy, cy * (cy - 8), (8 - cy) * (8 - cy)]
  fn build(left : Bool) -> @nurbs.Surface raise {
    let rows = dx.mapi((i, x2) => {
      let x = i.to_double() * 5
      let poles = dy.mapi((j, y2) => {
        let y = j.to_double() * 4
        let xy = (x - cx) * (y - cy)
        let d = x2 + 0.6 * xy + 1.25 * y2
        let w = if rational {
          [1.0, 0.95, 1.2][i] * [1.0, 1.3, 1.1][j]
        } else {
          1.0
        }
        let z = 7.0 +
          (0.018 * xy + (if left { -0.045 * d } else { 0.035 * d - h })) / w
        @nurbs.Pole::{
          point: v(x, y, z),
          weight: w * (if rational && !left { 2.0 } else { 1.0 }),
        }
      })
      let c = @nurbs.curve(b, poles)
      if raise_order && !left {
        c.elevate().insert(0.6)
      } else {
        c
      }
    })
    @nurbs.surface(b, rows[0].basis, rows.map(c => c.poles))
  }
  (build(true), build(false))
}

///|
test "contact revision rotates and reverses two weighted charts of different degrees" {
  let frame = @solid.rx(21)
    .then(@solid.ry(-37))
    .then(@solid.translation(v(1, 2, -3)))
  for h in [-0.001, 0, 0.001] {
    let (a, b) = tilted_pair(h, true, true)
    let left = a.placed(frame)
    let right = b.oriented(V1, true, true).placed(frame)
    for (l, r, sign) in [(left, right, -1.0), (right, left, 1.0)] {
      let report = @brep.sheet_intersection(l, r)
      if h == 0 {
        guard report.touches is [touch] else { fail("Missing point contact") }
        let f = left.at(0.475, 0.40625)
        assert_true(touch.point.sub(f.point).length() < 1.0e-9)
        assert_true(sign * touch.normal.dot(f.normal()) > 0.999999999)
      } else {
        assert_true(report.touches.is_empty())
      }
      if h > 0 {
        assert_eq(report.curves.length(), 2)
        for c in report.curves {
          for i in 0..<=40 {
            let p = c.at(i.to_double() / 40)
            for chart in [l, r] {
              let (u, t) = chart.project(p)
              assert_true(chart.at(u, t).point.sub(p).length() < 1.0e-7)
            }
          }
        }
      } else {
        assert_true(report.curves.is_empty())
      }
    }
  }
}

///|
test "contact revision shrinks and restores an elliptical trim over two curved supports" {
  let mut prior = None
  let mut step = None
  for h in [0.02, 0.00002, 0.0000002, 0, -0.02, 0.02] {
    let (a, b) = tilted_pair(h, false, true)
    let first = Form::Feature("saddle", SplinePad(a))
    let second = Form::Feature("hump", SplinePad(b))
    let original = boundary_for(first).properties().volume_mm3
    let other = boundary_for(second).properties().volume_mm3
    let forms = [
      Form::Common(first, second),
      Common(second, first),
      Join([first, second]),
    ]
    let live = compiled(forms, prior)
    prior = Some(live)
    let removed = if h > 0 {
      @math.PI * h * h / (0.16 * 1.16.sqrt())
    } else {
      0.0
    }
    for i, form in forms {
      let body = live.exact.boundary(i)
      body.validate()
      let expected = if i == 2 { other + removed } else { original - removed }
      assert_true((body.properties().volume_mm3 - expected).abs() < 1.0e-7)
      let cuts = body.edges.filter(e => {
        e.curve is Trace(_) &&
        e.faces.all(j => body.faces[j].surface is Spline(_))
      })
      if h > 0 {
        assert_eq(cuts.length(), 2)
        for edge in cuts {
          for j in 0..<=128 {
            let p = edge.curve.at(j.to_double() / 128)
            let x = p.x - 4.75
            let y = p.y - 3.25
            assert_true(
              ((x * x + 0.6 * x * y + 1.25 * y * y).sqrt() - (h / 0.08).sqrt()).abs() <
              1.3e-7,
            )
          }
        }
      } else {
        assert_true(cuts.is_empty())
      }
      if i == 0 {
        let bytes = exported([form])
        if h == 0.02 {
          if step is Some(saved) {
            assert_eq(bytes, saved)
          }
          step = Some(bytes)
        }
        let back = decode_scene(import_step(bytes).stringify())
        let read = boundary_for(back.objects[0].shape)
        assert_true((read.properties().volume_mm3 - expected).abs() < 1.0e-7)
      }
    }
  }
}

///|
// Multiplying row i weights by k^i applies the fractional parameter
// change ku/(1-u+ku). Each edited roof has exactly the same locus.
test "contact revision survives unequal rational speeds and restoration" {
  let frame = @solid.rx(31).then(@solid.ry(-18))
  for h in [0.02, 0.0000002, 0, -0.002] {
    let (a, b) = tilted_pair(h, false, false)
    let net = a.net.mapi((i, row) => {
      row.mapi((j, p) => {
        ..p,
        weight: [1.0, 1.5, 2.25][i] * [1.0, 0.75, 0.5625][j],
      })
    })
    let moving = @nurbs.surface(a.u, a.v, net)
    let refnet = b.transpose().placed(frame)
    let scaled = moving.placed(frame)
    let first = Form::Feature("slow", SplinePad(moving))
    let second = Form::Feature("fast", SplinePad(b))
    let orig = boundary_for(first).properties().volume_mm3
    for
      (x, y, l, r) in [
        (scaled, refnet, first, second),
        (refnet, scaled, second, first),
      ] {
      let contact = @brep.sheet_intersection(x, y)
      if h == 0 {
        guard contact.touches is [event] else {
          fail("Missing nonuniform contact")
        }
        assert_true(
          event.point.sub(frame.point(v(4.75, 3.25, 7))).length() < 1.0e-8,
        )
      } else {
        assert_true(contact.touches.is_empty())
      }
      assert_eq(contact.curves.length(), if h > 0 { 2 } else { 0 })
      let body = boundary_for(Common(l, r))
      body.validate()
      let removed = if h > 0 {
        @math.PI * h * h / (0.16 * 1.16.sqrt())
      } else {
        0.0
      }
      assert_true(
        (body.properties().volume_mm3 - orig + removed).abs() < 1.0e-7,
      )
      assert_eq(body.faces.length(), if h > 0 { 7 } else { 6 })
    }
  }
}

///|
test "contact revision at repeated knots cannot pinch a cut or conceal a crossing" {
  fn refine(s : @nurbs.Surface, t : Double) -> @nurbs.Surface raise {
    let rows = s.net.map(row => @nurbs.curve(s.v, row).insert(t).insert(t))
    @nurbs.surface(s.u, rows[0].basis, rows.map(c => c.poles)).transpose()
  }
  for h in [0.0, 0.00000002] {
    let (a, b) = tilted_pair(h, false, false)
    let p = refine(refine(a, 0.40625), 0.475)
    let q = refine(refine(b, 0.40625), 0.475)
    let first = Form::Feature("hill", SplinePad(p))
    let second = Form::Feature("basin", SplinePad(q))
    let report = @brep.sheet_intersection(p, q)
    let common = boundary_for(Common(first, second))
    if h == 0 {
      assert_eq(report.touches.length(), 1)
      assert_true(report.curves.is_empty())
      assert_eq(common.faces.length(), 6)
      let attempt = compiled([Cut(second, [first])], None)
      guard attempt.exact.values[attempt.exact.roots[0]] is Err(reason) else {
        fail("Accepted a zero thickness cut")
      }
      assert_true(reason.contains("pinch"))
    } else {
      assert_eq(report.curves.length(), 2)
      assert_eq(common.faces.length(), 7)
    }
  }
}
