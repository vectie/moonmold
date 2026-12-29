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

///|
test "an inclined ring opens and closes the view of a rail on its minor axis" {
  for angle in [30.0, 60, 80, 120] {
    let placement = @solid.translation(v(0, 0, 10)).then(@solid.ry(angle))
    let rows = sightline(0, donut().transform(placement).body())
    let half = 6.0 * placement.z.z.abs()
    if half > 2 {
      assert_eq(rows.map(r => r.2), [false, true, false, true, false])
      close(rows[2].0, 2 - half)
      close(rows[2].1, half - 2)
    } else {
      assert_eq(rows.map(r => r.2), [false, true, false])
    }
    close(rows[0].1, -half - 2)
    close(rows.last().unwrap().0, half + 2)
  }
}

///|
test "ring contours stay tangent across a cusp and only the inner branch can be hidden" {
  let body = donut().body()
  for angle in [20.0, 60, 80, 89.9, 120] {
    let eye = @solid.ry(angle).z
    let spans = visibility([body], eye)
    assert_true(!spans.is_empty())
    let mut outer = 0.0
    let mut inner = 0.0
    for s in spans {
      let surface = body.faces[s.face.unwrap()].surface
      let a = s.curve.at(s.start)
      let b = s.curve.at(s.end)
      let width = unwrap(@math.atan2(b.y, b.x) - @math.atan2(a.y, a.x)).abs()
      for u in [0.07, 0.5, 0.93] {
        let p = s.curve.at(s.start + (s.end - s.start) * u)
        let radius = (p.x * p.x + p.y * p.y).sqrt()
        let gap = radius - 6
        assert_true(((gap * gap + p.z * p.z).sqrt() - 2).abs() < EPS / 4)
        assert_true(surface.normal(p).dot(eye).abs() < EPS)
        if u == 0.5 {
          if gap > 0 {
            assert_false(s.hidden)
            outer += width
          } else {
            inner += width
          }
        }
      }
    }
    close(inner, 2 * @math.PI)
    close(outer, 2 * @math.PI)
    assert_eq(spans.any(s => s.hidden), angle != 20)
  }
}

///|
test "the hidden sweep ends at both the inner cusp and the double tangent" {
  let spans = visibility([donut().body()], @solid.ry(60).z)
  let mut sweep = 0.0
  for s in spans {
    if s.hidden {
      let a = s.curve.at(s.start)
      let b = s.curve.at(s.end)
      sweep += unwrap(@math.atan2(b.y, b.x) - @math.atan2(a.y, a.x)).abs()
    }
  }
  // The projected centre ellipse has radii 6 and 3. Its inward
  // offset cusps at curvature radius 2 and crosses the major axis
  // again when the minor coordinate of the offset is zero.
  let cusp = @math.asin(((@math.pow(18.0 * 2, 2.0 / 3) - 9) / 27).sqrt())
  let crossing = @math.asin((7.0 / 27).sqrt())
  close(sweep, 2 * (cusp + crossing))
}

///|
test "a sliced ring clips the two tangent branches at the cut plane" {
  let tool = block("tool", 24, 24, 12).transform(
    @solid.translation(v(-12, -12, 0.7)),
  )
  let body = donut().combine(tool, Cut).body()
  let spans = visibility([body], v(0.8, 0, 0.6))
  let mut hits = 0
  let mut sweep = 0.0
  for s in spans {
    if s.face is Some(_) {
      let a = s.curve.at(s.start)
      let b = s.curve.at(s.end)
      for p in [a, b] {
        if (p.z - 0.7).abs() < EPS {
          hits += 1
        }
      }
      assert_true(s.curve.at((s.start + s.end) / 2).z <= 0.7 + EPS)
      sweep += unwrap(@math.atan2(b.y, b.x) - @math.atan2(a.y, a.x)).abs()
    }
  }
  assert_eq(hits, 4)
  let limit = 0.7 * 0.6 / (0.8 * (4.0 - 0.7 * 0.7).sqrt())
  close(sweep, 4 * (@math.PI - @math.acos(limit)))
}

///|
test "a weighted parabolic fold follows the surface across knots" {
  // S=(x,y,2+(x-y²)²) with independent rational changes of speed.
  // The apparent contour for a view along X is x=y², z=2.
  let s = @nurbs.surface(
    @nurbs.bezier(2),
    @nurbs.bezier(4),
    Array::makei(3, i => {
      Array::makei(5, j => {
        let x = i.to_double() / 2
        let y = j.to_double() / 4
        let z = 2.0 +
          (if i == 2 { 1 } else { 0 }) -
          2 * x * (j * (j - 1)).to_double() / 12 +
          (if j == 4 { 1 } else { 0 })
        {
          point: v(x, y, z),
          weight: @math.pow(2, i.to_double()) * @math.pow(0.7, j.to_double()),
        }
      })
    }),
  )
  for
    net in [
      s,
      s.refine(along_u=true, knot=0.32).refine(along_u=false, knot=0.51),
    ] {
    let curves = []
    assert_true(spline_folds(net, v(1, 0, 0), (c, _) => curves.push(c)))
    let mut width = 0.0
    for c in curves {
      width += (c.at(1).y - c.at(0).y).abs()
      for i in 0..<=23 {
        let p = c.at(i.to_double() / 23)
        close(p.x, p.y * p.y)
        close(p.z, 2)
      }
    }
    close(width, 1)
  }
}

///|
test "a tangent ray can meet the same folded face again" {
  // z=2+(x-1/4)²(x-5/8). The first fold at x=1/4 is hidden
  // behind x=5/8 and the second at x=1/2 is visible from +X.
  let s = @nurbs.surface(
    @nurbs.bezier(3),
    @nurbs.bezier(1),
    [-0.0390625, 0.0859375, -0.1640625, 0.2109375].mapi((i, h) => {
      [0.0, 1].map(y => { point: v(i.to_double() / 3, y, 2 + h), weight: 1, })
    }),
  )
  let patch : Patch = {
    surface: Spline(s),
    positive: true,
    loops: [spline_wire(s)],
    sources: ["wave"],
  }
  let d = patch.domain()
  let curves = []
  assert_true(spline_folds(s, v(1, 0, 0), (c, _) => curves.push(c)))
  let mut width = 0.0
  for c in curves {
    let p = c.at(0.5)
    width += (c.at(0).y - c.at(1).y).abs()
    assert_true((p.x - 0.25).abs() < EPS || (p.x - 0.5).abs() < EPS)
    for dir in [1.0, -1] {
      assert_eq(
        d.spline_blocks(s, p, v(dir, 0, 0), true, _ => true),
        (dir > 0) == (p.x < 0.375),
      )
    }
  }
  close(width, 2)
}

///|
test "a trimmed fold keeps the chord outside a bore, including a grazing cut" {
  let s = @nurbs.surface(
    @nurbs.bezier(2),
    @nurbs.bezier(2),
    [0.0, 5, 10].map(x => {
      [0.0, 4, 8].map(y => {
        point: v(x, y, if x == 5 && y == 4 { 17 } else { 2 }),
        weight: if x == 5 {
          0.6
        } else {
          1
        },
      })
    }),
  )
  let roof = spline_pad("roof", s)
  for offset in [0.0, 0.75, 0.99999, 1, 1.1] {
    let tool = frustum("tool", 1, 1, 10).transform(
      @solid.translation(v(5, 4 + offset, -1)),
    )
    let body = roof.combine(tool, Cut).body()
    let curves = []
    for f in body.faces {
      if f.surface is Spline(_) {
        assert_true(
          body
          .patch(f)
          .domain()
          .contours(v(0, -1, 0), curves, (c, _) => curves.push(c)),
        )
      }
    }
    assert_eq(curves.length(), if offset < 1 { 2 } else { 1 })
    let xs = []
    for c in curves {
      for t in [0.0, 1] {
        let p = c.at(t)
        close(p.y, 4)
        xs.push(p.x)
      }
    }
    xs.sort()
    close(xs[0], 0)
    close(xs.last().unwrap(), 10)
    if offset < 1 {
      let half = (1.0 - offset * offset).sqrt()
      assert_true((xs[1] - 5 + half).abs() < EPS)
      assert_true((xs[2] - 5 - half).abs() < EPS)
    }
  }
}

///|
test "two trimmed ends keep the original station on every surviving cubic" {
  let c = Curve::Trace(
    Array::makei(16, i => v(i.to_double(), (i * i).to_double(), 3)),
  )
  for (a, b) in [(0.18, 0.73), (0.2, 0.8), (0.83, 0.91)] {
    let stations = []
    let piece = c.trim_recorded(a, b, Some(stations))
    for i in 0..<=77 {
      let t = i.to_double() / 77
      assert_true(near(piece.at(t), c.at(trace_station(stations, t))))
    }
  }
}

///|
test "nearby rational silhouettes change depth order at the analytic stations" {
  fn roof(z : Double) -> Body raise {
    let net = @nurbs.surface(
      @nurbs.bezier(2),
      @nurbs.bezier(2),
      [0.0, 5, 10].map(x => {
        [0.0, 4, 8].map(y => {
          point: v(x, y, if x == 5 && y == 4 { z } else { 2 }),
          weight: if x == 5 {
            0.6
          } else {
            1
          },
        })
      }),
    )
    spline_pad("roof", net).body()
  }
  let front = roof(17)
  // With s=u(1-u), the difference of the two front profiles
  // is gap*(1-7.2s)/(1-0.8s). The roots are 1/6 and 5/6,
  // at X=1.25 and 8.75 mm, independent of the separation.
  for gap in [0.01, 0.0001, 0.00001, 0.000001] {
    let back = roof(17 - 32 * gap / 3).transform(
      @solid.translation(v(0, 12, gap)),
    )
    for i in [0, 1] {
      let bodies = if i == 0 { [front, back] } else { [back, front] }
      let spans = visibility(bodies, v(0, -1, 0)).filter(s => s.face is Some(_))
      let near = spans.filter(s => s.body == i)
      assert_eq(near.length(), 1)
      assert_false(near[0].hidden)
      let far = spans.filter(s => s.body != i)
      assert_eq(far.map(s => s.hidden), [false, true, false])
      let mid = far[1]
      let x = mid.curve.at(mid.start).x
      let y = mid.curve.at(mid.end).x
      close(x.min(y), 1.25)
      close(x.max(y), 8.75)
    }
  }
}

///|
test "a degree-elevated outline keeps the tangency to a reversed degree-six trim" {
  // The second parabola adds (t - 1/2)^2 / 4 to t^2.
  fn profile(d : Double) -> @nurbs.Curve raise {
    @nurbs.curve(@nurbs.bezier(2), [
      { point: v(0, d, 0), weight: 1, },
      { point: v(0.5, -d, 0), weight: 1, },
      { point: v(1, 1 + d, 0), weight: 1, },
    ])
  }
  let a = Curve::Rational(profile(0).elevate(), 0, 1)
  let b = Curve::Rational(
    profile(0.0625).elevate().elevate().elevate().elevate(),
    1,
    0,
  )
  let left = []
  let right = []
  for u in image_spans(a) {
    for w in image_spans(b) {
      u.split_pair(w, left, right)
    }
  }
  for ts in [left, right] {
    assert_true(!ts.is_empty())
    assert_true(ts.all(t => (t - 0.5).abs() < 1.0e-7))
  }
}

///|
test "three crossings of close rational cubics survive reversed and retimed trims" {
  // The two X maps agree after t -> 2t/(1+t). The numerator
  // of their Y difference is gap*(t-0.2)*(t-0.5)*(t-0.8).
  fn profile(gap : Double, retime : Bool) -> Curve raise {
    let w = [1.0, 0.75, 0.75, 1]
    let delta = [-0.08, 0.14, -0.14, 0.08]
    let poles = [0.0, 2, 1, 0].mapi((i, y) => @nurbs.Pole::{
      point: v(3 * i.to_double(), y + gap * delta[i] / w[i], 0),
      weight: w[i] * (if retime { [1.0, 2, 4, 8][i] } else { 1 }),
    })
    let path = @nurbs.curve(@nurbs.bezier(3), poles)
    if retime {
      Rational(path, 1, 0)
    } else {
      Rational(path, 0, 1)
    }
  }
  let base = profile(0, false)
  for gap in [1.0, 0.001, 0.0001] {
    let shifted = profile(gap, true)
    for flip in [false, true] {
      let first = []
      let second = []
      for a in image_spans(if flip { shifted } else { base }) {
        for b in image_spans(if flip { base } else { shifted }) {
          a.split_pair(b, first, second)
        }
      }
      let ts = if flip { second } else { first }
      ts.sort()
      assert_eq(ts.length(), 3)
      for i, t in [0.2, 0.5, 0.8] {
        assert_true((ts[i] - t).abs() < 1.0e-7)
      }
    }
  }
}

///|
test "a stationary inflection adds no outline, including across internal knots" {
  let s = contact_roof(3, 3)
  let eye = v(0, -1, 0)
  for
    net in [s, s.refine(along_u=true, knot=0.2).refine(along_u=false, knot=0.7)] {
    let curves = []
    assert_true(spline_folds(net, eye, (c, _) => curves.push(c)))
    assert_true(curves.is_empty())
  }
  let body = spline_pad("cross", s).body()
  for sign in [1.0, -1] {
    let y = if sign > 0 { 8.0 } else { 0.0 }
    let back = visibility([body], eye.scale(sign)).filter(span => {
      let a = span.curve.at(0)
      let b = span.curve.at(1)
      a.y == y && b.y == y && a.z > 0 && b.z > 0 && (a.x - b.x).abs() > 9
    })
    assert_eq(back.length(), 2)
    for span in back {
      let a = span.curve.at(span.start).x
      let b = span.curve.at(span.end).x
      close((a - b).abs(), 5)
      assert_eq(span.hidden, (a + b - 10) * sign < 0)
    }
  }
}
