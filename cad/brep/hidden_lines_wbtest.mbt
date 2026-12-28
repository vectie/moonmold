///|
fn sightline(
  y : Double,
  obstacle : Body,
) -> Array[(Double, Double, Bool)] raise {
  let rail = block("rail", 20, 1, 1)
    .transform(@solid.translation(v(-10, y, -2)))
    .body()
  let edge = rail.edges
    .search_by(e => near(e.curve.at(0.5), v(0, y, -1)))
    .unwrap()
  let spans = visibility([rail, obstacle], v(0, 0, 1)).filter(s => {
    s.body == 0 && s.edge == Some(edge)
  })
  let result = spans.map(s => {
    let x = s.curve.at(s.start).x
    let y = s.curve.at(s.end).x
    (x.min(y), x.max(y), s.hidden)
  })
  result.sort_by((a, b) => a.0.compare(b.0))
  result
}

///|
test "a narrow circular opening splits a rear edge at the analytic chord" {
  let panel = block("panel", 12, 10, 2).transform(
    @solid.translation(v(-6, -5, 0)),
  )
  let bore = frustum("bore", 2, 2, 4).transform(
    @solid.translation(v(0.173, 0, -1)),
  )
  let drilled = panel.combine(bore, Cut).body()
  for y in [0.0, 1.131, 1.99999] {
    let rows = sightline(y, drilled)
    assert_eq(rows.map(r => r.2), [false, true, false, true, false])
    let half = (4.0 - y * y).sqrt()
    assert_true((rows[2].0 - 0.173 + half).abs() < 1.0e-8)
    assert_true((rows[2].1 - 0.173 - half).abs() < 1.0e-8)
    close(rows[1].0, -6)
    close(rows[3].1, 6)
  }
  let tangent = sightline(2, drilled)
  assert_eq(tangent.map(r => r.2), [false, true, false])
}

///|
test "a sphere hides only its interior chord and a tangent leaves no hidden span" {
  let body = ball("ball", v(0, 0, 4), 3).body()
  let spans = sightline(2, body)
  assert_eq(spans.map(s => s.2), [false, true, false])
  close(spans[1].0, -5.0.sqrt())
  close(spans[1].1, 5.0.sqrt())
  assert_eq(sightline(3, body).map(s => s.2), [false])
}

///|
test "a tilted cylinder casts its full projected width including both tangent generators" {
  let body = frustum("bar", 2, 2, 8)
    .transform(@solid.translation(v(0, -4, 5)).then(@solid.rx(-90)))
    .body()
  let rows = sightline(0.371, body)
  assert_eq(rows.map(s => s.2), [false, true, false])
  close(rows[1].0, -2)
  close(rows[1].1, 2)
  let view = visibility([body], v(1, 0, 3))
  let contours = view.filter(s => s.face is Some(_) && !s.hidden)
  assert_eq(contours.length(), 2)
  for s in contours {
    let n = body.faces[s.face.unwrap()].surface.normal(s.curve.at(0.5))
    close(n.dot(v(1, 0, 3)), 0)
  }
}

///|
test "two projected ellipses intersect at the conic roots" {
  let a = Curve::Arc(v(0, 0, 0), v(3, 0, 0), v(0, 2, 0), @math.PI)
  let b = Curve::Arc(v(0, 0, 0), v(2, 0, 0), v(0, 3, 0), @math.PI)
  let left = []
  let right = []
  for x in image_spans(a) {
    for y in image_spans(b) {
      x.split_pair(y, left, right)
    }
  }
  for sign in [-1.0, 1] {
    let p = v(sign * 6 / 13.0.sqrt(), 6 / 13.0.sqrt(), 0)
    assert_true(left.any(t => near(a.at(t), p)))
    assert_true(right.any(t => near(b.at(t), p)))
  }
}

///|
test "a moving depth order splits an edge inside a projected face" {
  // The rail crosses the front plane of the wide block at x=0,
  // far from any projected trim or apparent contour.
  let rail = block("slope", 8, 1, 1)
    .transform(@solid.ry(30).then(@solid.translation(v(-4, 0, -1))))
    .body()
  let stock = block("screen", 16, 4, 6)
    .transform(@solid.translation(v(-8, -1, -6)))
    .body()
  let i = rail.edges.search_by(e => near(e.curve.at(0.5), v(0, 0, 0))).unwrap()
  let spans = visibility([rail, stock], v(0, 0, 1)).filter(s => {
    s.body == 0 && s.edge == Some(i)
  })
  assert_eq(spans.length(), 2)
  close(spans[0].end, 0.5)
  for part in spans {
    let q = part.curve.at((part.start + part.end) / 2)
    assert_eq(part.hidden, q.z < 0)
  }
}

///|
test "an off-centre freeform silhouette is certified over the entire transverse span" {
  let net = @nurbs.surface(
    @nurbs.bezier(2),
    @nurbs.bezier(1),
    [0.0, 3, -4].mapi((i, z) => {
      [0.0, 1].map(y => {
        ({ point: v(i.to_double(), y, z * (1 + y)), weight: 1.0, } : @nurbs.Pole)
      })
    }),
  )
  let curves = []
  assert_true(tensor_contours(net, v(1, 0, 0), curves))
  assert_eq(curves.length(), 1)
  for y in [0.0, 0.4, 1] {
    let p = curves[0].at(y)
    close(p.x, 0.6)
    close(p.z, 0.9 * (1 + y))
  }
}
