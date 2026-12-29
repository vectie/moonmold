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
  let front = ViewCell::new(s, v(1, 0, 0))
  let back = ViewCell::new(s, v(-1, 0, 0))
  let mut width = 0.0
  for c in curves {
    let p = c.at(0.5)
    width += (c.at(0).y - c.at(1).y).abs()
    assert_true((p.x - 0.25).abs() < EPS || (p.x - 0.5).abs() < EPS)
    for (view, dir) in [(front, 1.0), (back, -1)] {
      assert_eq(
        d.spline_blocks(view, p, true, _ => true),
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

///|
test "the rear rim changes visibility at a displaced stationary inflection" {
  fn factors(a : Double) {
    let b = 1.0 - a
    [-a * a * a, a * a * b, -a * b * b, b * b * b]
  }
  let base = contact_roof(3, 3)
  let u = 0.1
  let v0 = 0.6
  let net = base.net.mapi((i, row) => {
    row.mapi((j, p) => {
      let z = 2.0 + 4.0 * factors(u)[i] * factors(v0)[j] / p.weight
      @nurbs.Pole::{ ..p, point: v(p.point.x, p.point.y, z), }
    })
  })
  let s = @nurbs.surface(base.u, base.v, net)
  let body = spline_pad("cross", s).body()
  for (rear, sign) in [(0.0, 1.0), (8, -1)] {
    let back = visibility([body], v(0, sign, 0)).filter(span => {
      let a = span.curve.at(0)
      let b = span.curve.at(1)
      a.y == rear && b.y == rear && a.z > 0 && b.z > 0 && (a.x - b.x).abs() > 9
    })
    assert_eq(back.length(), 2)
    for span in back {
      let a = span.curve.at(span.start).x
      let b = span.curve.at(span.end).x
      let target = s.at(u, v0).point.x
      let stop = if a.min(b) < 1.0e-10 { a.max(b) } else { a.min(b) }
      assert_true((stop - target).abs() < 1.0e-7, msg=stop.to_string())
      assert_eq(span.hidden, ((a + b) / 2 - target) * sign > 0)
    }
  }
}

///|
test "a sightline near a curved opening refines the same stations independently of probe order" {
  let linear = @nurbs.bezier(1)
  let s = @nurbs.surface(
    linear,
    linear,
    [0.0, 1].map(x => {
      [0.0, 1].map(y => { point: v(10 * x, 10 * y, 2 * x * y), weight: 1, })
    }),
  )
  fn arc(a : Double, b : Double, height : Double) -> Curve raise {
    let uv = @nurbs.curve(
      @nurbs.bezier(2),
      [v(a, 0.5, 0), v(0.5, height, 0), v(b, 0.5, 0)].map(point => {
        point,
        weight: 1,
      }),
    )
    Rational(lift_trim(s, uv), 0, 1)
  }
  let outer = natural_perimeter().edges.map(e => {
    Curve::Rational(lift_trim(s, e), 0, 1)
  })
  let patch = Patch::{
    surface: Spline(s),
    positive: true,
    sources: [],
    loops: [outer, [arc(0.25, 0.75, 1), arc(0.75, 0.25, 0)]],
  }
  let plain = patch.domain()
  let indexed = patch.domain(cache_trims=true)
  guard indexed.trim_uv is Some(cache) && plain.trim_uv is None else {
    fail("Expected a view-local index")
  }
  fn size() {
    cache.fold(init=0, (count, w) => {
      w.fold(init=count, (n, m) => n + m.length())
    })
  }
  assert_eq(size(), 0)
  assert_true(indexed.contains(s.at(0.1, 0.1).point))
  let initial = size()
  // At x = .38 the top is .75 - 4(x-.5)^2 and the bottom is its reflection.
  let cases = [
    (0.6924002, true),
    (0.6923998, false),
    (0.3075998, true),
    (0.3076002, false),
    (0.5, false),
  ]
  for (y, material) in cases {
    let p = s.at(0.38, y).point
    assert_eq(plain.contains(p), material)
    assert_eq(indexed.contains(p), material)
  }
  let refined = size()
  assert_true(refined > initial)
  let other = patch.domain(cache_trims=true)
  for (y, material) in cases.rev() {
    let p = s.at(0.38, y).point
    assert_eq(indexed.contains(p), material)
    assert_eq(other.contains(p), material)
  }
  assert_eq(size(), refined)
  assert_false(indexed.contains(s.at(0.1, 0.1).point.add(v(0, 0, 0.01))))
}

///|
test "projected control hulls include boundary rays on translated weighted charts" {
  let b = @nurbs.bezier(2)
  let origin = v(100000, -400000, 700000)
  let net = @nurbs.surface(
    b,
    b,
    [0.0, 1, 2].map(x => {
      [0.0, 1, 2].map(y => {
        point: origin.add(v(x, y, x * y)),
        weight: 1 + x + y,
      })
    }),
  )
  for eye in [v(0, 0, 1), v(0, 0, -1), v(1, 2, -3).unit()] {
    let view = ViewCell::new(net, eye)
    for i in 0..<=12 {
      for j in 0..<=12 {
        let p = net.at(i.to_double() / 12, j.to_double() / 12).point
        assert_false(view.misses(p.sub(eye.scale(10))))
      }
    }
    assert_true(view.misses(origin.add(eye.scale(10))))
    assert_true(view.misses(origin.add(perpendicular(eye).scale(10))))
    let cells = view.split(0)
    assert_eq(cells.length(), 4)
    for cell in cells {
      ignore(cell.one_hit())
    }
    for cell in view.split(0) {
      assert_true(cell.single is Some(_))
    }
  }
}

///|
test "reject only distant rational spans when finding a sightline through a knot" {
  let net = @nurbs.curve(
    @nurbs.basis(2, [0, 0, 0, 0.25, 0.25, 0.5, 0.5, 0.75, 0.75, 1, 1, 1]),
    Array::makei(9, i => {
      point: v(i.to_double(), if i % 2 == 0 { 0 } else { 1 }, 0),
      weight: if i % 2 == 0 {
        1
      } else {
        0.5
      },
    }),
  )
  let x = v(1, 0, 0)
  let y = v(0, 1, 0)
  for edge in [Curve::Rational(net, 0, 1), Rational(net, 0.85, 0.17)] {
    for k in [0.0, 0.123, 0.5, 0.75, 1] {
      let p = edge.at(k)
      let hits = edge.ray_stations(p, x, y)
      assert_true(hits.any(t => near(edge.at(t), p)))
      let all = edge.pierce(Plane(p, x)) + edge.pierce(Plane(p, y))
      assert_eq(
        hits.filter(t => near(edge.at(t), p)),
        all.filter(t => near(edge.at(t), p)),
      )
    }
    assert_true(edge.ray_stations(v(4, 2, 0), x, y).is_empty())
  }
}

///|
test "image interval bounds match unrestricted curve subdivision across reversals" {
  let basis = @nurbs.bezier(4)
  fn path(ys : Array[Double]) -> Curve raise {
    let poles = ys.mapi((i, y) => @nurbs.Pole::{
      point: v(i.to_double(), y, 0),
      weight: if i % 2 == 0 {
        1
      } else {
        0.8
      },
    })
    Rational(@nurbs.curve(basis, poles), 0, 1)
  }
  let a = path([0, 3, 5, 3, 0])
  let b = path([2.5, 1, 0, 1, 2.5])
  for u in [a, a.reverse()] {
    for w in [b, b.reverse()] {
      let left = []
      let right = []
      for x in image_spans(u) {
        for y in image_spans(w) {
          crossings(x.c, y.c, p => left.push(p))
          crossings(x.c, y.c, p => right.push(p), monotone=true)
        }
      }
      assert_true(left.any(p => p.x < 2) && left.any(p => p.x > 2))
      assert_true(left == right)
    }
  }
}

///|
test "a viewing ray must reach the retained body on all axes at once" {
  let box : Limits = { low: v(6, 2, 2), high: v(9, 5, 4), }
  let p = v(1.416682903588833, 3.239883603396633, 2.942155775409259)
  assert_false(box.meets_ray(p, v(0, -1, 0)))
  assert_false(box.meets_ray(p, v(-1, 0, 0)))
  assert_true(box.meets_ray(p, v(1, 0, 0)))
  // The two slabs are in front but their intervals do not overlap.
  assert_false(box.meets_ray(v(0, 0, 3), v(1, 1, 0).unit()))
  assert_true(box.meets_ray(v(0, 0, 3), v(2, 1, 0).unit()))
  assert_true(box.meets_ray(v(9 + EPS / 2, 6, 3), v(0, -1, 0)))
  assert_true(box.meets_ray(v(7, 3, 3), v(0, 0, -1)))
}

///|
// The two solids retain disjoint regions of one saddle. Their
// supporting nets coincide, although the actual faces cannot meet.
test "separated wedges on one spline keep their visible edges in an assembly" {
  let a = Sheet::Net(saddle_roof(5, 0.8))
  let b = Sheet::Net(warped_saddle(0.7, 0.45))
  let parts = a.divide(b).second.filter(piece => piece.area_mm2 < 5)
  assert_eq(parts.length(), 2)
  let bodies = parts.mapi((i, piece) => {
    let part = construct(
      "wedge" + i.to_string(),
      SheetSkin(Divide(a, b, true, piece.key), 0.25, 0.001),
    )
    part.transform(@solid.ry(-39)).body()
  })
  for eye in [v(0, 0, 1), v(0, -1, 0), v(0, 1, 0)] {
    let together = visibility(bodies, eye)
    for i, body in bodies {
      let alone = visibility([body], eye)
      let spans = together.filter(e => e.body == i)
      assert_true(alone.any(e => !e.hidden))
      assert_eq(spans.length(), alone.length())
      for j, e in spans {
        assert_eq(e.edge, alone[j].edge)
        assert_eq(e.hidden, alone[j].hidden)
        close(e.start, alone[j].start)
        close(e.end, alone[j].end)
      }
    }
  }
}

///|
test "a fitted arm reversed at a nonbinary knot keeps its Bezier interval" {
  let knot = 0.06250000000000017
  let row = Array::makei(5, i => {
    let x = i.to_double() / 4
    @nurbs.Pole::{ point: v(x, x * x, 0), weight: 1, }
  })
  let arm = @nurbs.curve(@nurbs.bezier(4), row).insert(knot)
  let parts = image_spans(Rational(arm, 1, 0), profile=false)
  assert_eq(parts.length(), 2)
  assert_true(parts.all(p => p.c.image_controls() is Some(_)))
}
