///|
fn closed_polygon(points : Array[Vec]) -> Array[@nurbs.Curve] raise {
  points.mapi((i, p) => sheet_line(p, points[(i + 1) % points.length()]))
}

///|
test "wall contact checks rational rails between coincident end vertices" {
  let lower = oval_section(0, 3)
  let upper = oval_section(10, 3)
  // A per-curve rescaling preserves the drawn section, but changes
  // the longitudinal parameterization of both of its seams.
  let top = upper.map(c => {
    @nurbs.curve(c.basis, c.poles.map(p => { ..p, weight: p.weight * 2, }))
  })
  let good = boundary_for(Freeform(Through([0, 1], [lower, top], [])))
  assert_true(
    (good.properties().volume_mm3 - 90 * 3.141592653589793).abs() < 1.0e-6,
  )
  top[0] = upper[0]
  let result = try {
    ignore(boundary_for(Freeform(Through([0, 1], [lower, top], []))))
    "accepted mismatched rails"
  } catch {
    e => e.to_string()
  }
  assert_true(result.contains("Wall rails disagree"), msg=result)
}

///|
// A half turn shrinks to a point at u = 1/3. The endpoints have
// the same orientation and the apparent signed volume is positive.
fn shifted_square(shift : Int32, sweep : Bool) -> Form raise {
  let corners = [v(-1, -1, 0), v(1, -1, 0), v(1, 1, 0), v(-1, 1, 0)]
  let row = closed_polygon(corners)
  let end = closed_polygon(
    corners.mapi((i, _) => {
      corners[(i + shift) % 4].scale(2).add(v(0, 0, if sweep { 0 } else { 10 }))
    }),
  )
  if sweep {
    Freeform(
      Spine(
        [0, 1],
        [row, end],
        sheet_line(v(0, 0, 0), v(0, 0, 10)),
        v(1, 0, 0),
        0,
        0.001,
      ),
    )
  } else {
    Freeform(Through([0, 1], [row, end], []))
  }
}

///|
test "wall contact inside one span rejects the singularity between regular sections" {
  for sweep in [false, true] {
    let good = boundary_for(shifted_square(1, sweep))
    assert_true((good.properties().volume_mm3 - 200.0 / 3).abs() < 1.0e-7)
    let result = try {
      let b = boundary_for(shifted_square(2, sweep))
      "Accepted volume " + b.properties().volume_mm3.to_string()
    } catch {
      e => e.to_string()
    }
    assert_true(result.contains("Wall clearance unresolved"), msg=result)
  }
}

///|
test "wall contact catches a moving notch crossing the opposite side away from its stations" {
  fn notch(d : Double) -> Form raise {
    let sections = [7.0, d, d + 0.1].mapi((i, h) => {
      let z = i.to_double() * 5
      closed_polygon([
        v(0, 0, z),
        v(10, 0, z),
        v(10, 8, z),
        v(6, 8, z),
        v(6, h, z),
        v(4, h, z),
        v(4, 8, z),
        v(0, 8, z),
      ])
    })
    Freeform(Through([0, 0.5, 1], sections, []))
  }
  let positive = boundary_for(notch(1))
  assert_true(positive.properties().volume_mm3 > 640)
  let result = try {
    let b = boundary_for(notch(0.2))
    "Accepted volume " + b.properties().volume_mm3.to_string()
  } catch {
    e => e.to_string()
  }
  assert_true(result.contains("Wall clearance unresolved"), msg=result)
}

///|
test "wall contact checks the cap between stations even when all walls are injective" {
  fn taper(height : Double, flip : Bool) -> Form raise {
    let rows = [0.0, 2, height, 10].mapi((i, z) => {
      let r = 5.0 - i.to_double()
      let h = if flip { 10.0 - z } else { z }
      closed_polygon([v(-r, -r, h), v(r, -r, h), v(r, r, h), v(-r, r, h)])
    })
    Freeform(
      Through([0, 1.0 / 3, 2.0 / 3, 1], if flip { rows.rev() } else { rows }, []),
    )
  }
  for flip in [false, true] {
    let good = boundary_for(taper(0.8, flip))
    assert_true(good.properties().volume_mm3 > 160)
    let result = try {
      let b = boundary_for(taper(0.2, flip))
      "Accepted volume " + b.properties().volume_mm3.to_string()
    } catch {
      e => e.to_string()
    }
    assert_true(result.contains("Cap clearance unresolved"), msg=result)
  }
}
