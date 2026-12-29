///|
// Reparameterize both surface knot axes and their 2D control points,
// keeping all lengths, edge geometry and vertex records unchanged.
fn rescale_step_chart(db : Exchange) -> Array[Field] raise {
  let interior = []
  fn alter(value : Field, h : Double, scale : Double) -> Field raise {
    Atom(step_real(h + scale * value.real()))
  }
  for _, records in db.rows {
    for (key, args) in records {
      if key == "B_SPLINE_SURFACE_WITH_KNOTS" &&
        args is [.., Group(us), Group(vs), _] {
        for i, k in us {
          us[i] = alter(k, -2, 4)
        }
        for i, k in vs {
          vs[i] = alter(k, 7, 2)
        }
      }
      if key == "PCURVE" &&
        args is [_, _, rep] &&
        db.args(rep, "DEFINITIONAL_REPRESENTATION") is [_, Group([uv]), _] {
        for (kind, fields) in db.rows[uv.id()] {
          if kind == "B_SPLINE_CURVE" && fields is [_, Group(ps), ..] {
            for i, p in ps {
              guard db.args(p, "CARTESIAN_POINT") is [_, Group(xy)] &&
                xy.length() == 2 else {
                fail("expected UV pole")
              }
              xy[0] = alter(xy[0], -2, 4)
              xy[1] = alter(xy[1], 7, 2)
              // Corrupt the curved aperture. A change in U on a
              // horizontal trace can leave its entire image intact.
              if i == 1 &&
                ps.length() > 2 &&
                interior.is_empty() &&
                db.rows[uv.id()].any(row => {
                  row is ("RATIONAL_B_SPLINE_CURVE", [Group(weights)]) &&
                  weights.any(w => w.real() != 1)
                }) {
                interior.append([p])
              }
            }
          }
        }
      }
    }
  }
  guard interior is [p] && db.args(p, "CARTESIAN_POINT") is [_, Group(xy)] else {
    fail("expected rational p-curve")
  }
  xy
}

///|
test "curved STEP faces retain verified trims in nonunit charts and reject interior damage" {
  let sheet = @brep.Sheet::Turn(
    sheet_line(v(10, 0, 0), v(10, 0, 8)),
    v(0, 0, 0),
    v(0, 0, 1),
    180,
  )
  let panel = Form::Freeform(
    SheetSkin(Bound(sheet, named_apertures()), -1.5, 0.001),
  )
  let original = boundary_for(panel)
  let step = exported([panel])
  let db = read_exchange(step)
  let count = db.rows.values().filter(rows => rows is [("PCURVE", _)]).count()
  assert_eq(count, 2 * original.edges.length())
  let pole = rescale_step_chart(db)
  let seeds = []
  guard db.components(seeds~) is [item] && seeds is [cache] else {
    fail("expected panel")
  }
  let loaded = decode_scene(Json(step_scene([item])).stringify()).objects[0]
  let program = Program::new()
  let root = program.lower(Move(v(1, 2, 3), loaded.shape), "support", 0)
  let warm = program.evaluate([root], Some(cache))
  assert_eq(warm.reused, 1)
  assert_eq(warm.executed, 1)
  assert_eq(
    warm.boundary(0).bounds(),
    program.evaluate([root], None).boundary(0).bounds(),
  )
  let copy = boundary_for(item.shape)
  assert_true(
    (copy.properties().volume_mm3 - original.properties().volume_mm3).abs() <
    1.0e-7,
  )
  assert_eq(
    original.sheet_correspondence(copy).length(),
    original.faces.length(),
  )
  pole[0] = Atom(step_real(pole[0].real() + 0.001))
  assert_true((Some(db.components()) catch { _ => None }) is None)
}

///|
test "check fitted STEP cubics by geometry in both directions" {
  let b = @nurbs.bezier(1)
  fn pole(x : Double, y : Double) -> @nurbs.Pole {
    { point: v(x, y, 0), weight: 1, }
  }
  let s = @nurbs.surface(b, b, [
    [pole(0, 0), pole(0, 4)],
    [pole(10, 0), pole(10, 4)],
  ])
  let edge = @brep.Curve::Line(v(0, 0, 0), v(10, 0, 0))
  let basis = @nurbs.basis(3, [0, 0, 0, 0, 0.5, 1, 1, 1, 1])
  fn path(y : Double) -> @nurbs.Curve raise {
    @nurbs.curve(basis, [
      pole(0, 0),
      pole(0.15, 0),
      pole(0.46, y),
      pole(0.8, 0),
      pole(1, 0),
    ])
  }
  assert_true(fitted_pcurve(s, path(1.0e-8), edge))
  assert_false(fitted_pcurve(s, path(0.0001), edge))
  assert_false(fitted_pcurve(s, path(-0.0001), edge))
  assert_false(fitted_pcurve(s, path(0), edge.reverse()))
  assert_true(edge.matches_pcurve(s, path(0)))
  // A short excursion on the spatial curve falls between the UV samples.
  let gap = @nurbs.basis(1, [0, 0, 0.311, 0.312, 0.313, 1, 1])
  let net = @nurbs.curve(gap, [
    pole(0, 0),
    pole(3.11, 0),
    pole(3.12, 0.01),
    pole(3.13, 0),
    pole(10, 0),
  ])
  assert_false(fitted_pcurve(s, path(0), Rational(net, 0, 1)))
}

///|
test "straight STEP edges follow the wall parameter even with a shifted centre pole" {
  let wall = @nurbs.surface(
    @nurbs.bezier(2),
    @nurbs.bezier(1),
    [0.0, 12, 30].map(z => {
      [0.0, 4].map(x => { point: @solid.v(x, 0, z), weight: 1, })
    }),
  )
  for surface in [wall, wall.transpose()] {
    for reversed in [true, false] {
      let line = @brep.Curve::Line(@solid.v(0, 0, 0), @solid.v(0, 0, 30))
      let edge = if reversed { line.reverse() } else { line }
      guard iso_pcurve(edge, surface) is Some(path) else { fail("Missing UV") }
      for i in 0..<=100 {
        let t = i.to_double() / 100
        let uv = path.at(t).point
        assert_true(
          surface.at(uv.x, uv.y).point.sub(edge.at(t)).length() < 2.0e-9,
        )
      }
    }
  }
}

///|
test "a weighted generator keeps the line parameter on both sides of a STEP wall" {
  let b = @nurbs.bezier(1)
  let wall = @nurbs.surface(
    b,
    b,
    [0.0, 1.0].map(x => {
      [
        { point: @solid.v(x, 0, 0), weight: 3.3363840884405747, },
        { point: @solid.v(x, 0, 0.25), weight: 1, },
      ]
    }),
  )
  for surface in [wall, wall.transpose()] {
    for (a, z) in [(0.0, 1.0), (0.18, 0.93)] {
      let line = @brep.Curve::Line(wall.at(1, a).point, wall.at(1, z).point)
      for edge in [line, line.reverse()] {
        guard iso_pcurve(edge, surface) is Some(path) else {
          fail("Missing wall curve")
        }
        assert_eq(path.basis.degree, 1)
        for i in 0..<=64 {
          let t = i.to_double() / 64
          let p = path.at(t).point
          assert_true(
            surface.at(p.x, p.y).point.sub(edge.at(t)).length() < 1.0e-11,
          )
        }
      }
    }
  }
}
