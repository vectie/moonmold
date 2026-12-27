///|
fn folded_stock(right : Bool) -> Form raise {
  let knots = @nurbs.basis(2, [
    0,
    0,
    0,
    1.0 / 3,
    1.0 / 3,
    2.0 / 3,
    2.0 / 3,
    1,
    1,
    1,
  ])
  let arc = [(1.0, 0.0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1)]
  let rows = [0.0, 4].map(y => {
    let points = (if right { arc } else { arc.rev() }).mapi((i, p) => @nurbs.Pole::{
      point: v(if right { -p.0 } else { p.0 }, y, p.1),
      weight: if i % 2 == 0 {
        1.0
      } else {
        0.5.sqrt()
      },
    })
    let path = @nurbs.curve(knots, points)
    [path, sheet_line(points[6].point, points[0].point)]
  })
  Feature(
    if right {
      "west"
    } else {
      "east"
    },
    Freeform(Through([0, 1], rows, [])),
  )
}

///|
test "folded solids keep both branches through a loft placement change" {
  let left = folded_stock(false)
  let tool = folded_stock(true)
  let mut previous = None
  for gap in [1.2, 1.6] {
    let right = Form::Move(v(-gap, 1, 0), tool)
    let forms = [
      Form::Common(left, right),
      Cut(left, [right]),
      Join([left, right]),
    ]
    let live = compiled(forms, previous)
    if previous is Some(_) {
      assert_true(live.exact.reused >= 2)
      let cold = compiled(forms, None)
      for i in 0..<forms.length() {
        assert_eq(Json(live.exact.boundary(i)), Json(cold.exact.boundary(i)))
      }
    }
    previous = Some(live)
    // A unit circle with a quarter segment removed. Neither chord
    // clips the lens during the three millimetres of axial overlap.
    let stock = 3.0 * @math.PI + 2
    let h = (1.0 - gap * gap / 4).sqrt()
    let lens = 3.0 * (2.0 * @math.acos(gap / 2) - gap * h)
    for i, expected in [lens, stock - lens, 2.0 * stock - lens] {
      let part = live.exact.boundary(i)
      part.validate()
      assert_eq(part.shells.length(), 1)
      assert_true((part.properties().volume_mm3 - expected).abs() < 1.0e-6)
      let topology = part.mesh(density=24).topology()
      assert_eq(
        topology.boundary_edges +
        topology.nonmanifold_edges +
        topology.orientation_errors,
        0,
      )
      let branches = []
      for edge in part.edges {
        let faces = edge.faces.map(k => part.faces[k].sources)
        if faces.any(f => f.contains("east/wall/0")) &&
          faces.any(f => f.contains("west/wall/0")) {
          branches.push(edge.curve.at(0.5))
        }
      }
      assert_eq(branches.length(), 2)
      for z in [-h, h] {
        assert_true(
          branches.any(p => p.sub(v(-gap / 2, 2.5, z)).length() < 1.0e-6),
        )
      }
    }
  }
}
