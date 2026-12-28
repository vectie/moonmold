///|
fn cut_area(loops : Array[SectionLoop]) -> Double {
  loops.fold(init=0.0, (sum, w) => sum + w.signed_area_mm2)
}

///|
test "a circular bore removes area and splits a hatch at its actual wall" {
  let block = block("base", 12, 10, 4)
  let tool = frustum("hole", 2, 2, 6).transform(@solid.translation(v(6, 5, -1)))
  let body = block.combine(tool, Cut).body()
  for sign in [1.0, -1] {
    let loops = body.section(v(0, 0, sign), sign * 2)
    assert_eq(loops.length(), 2)
    close(cut_area(loops), 120 - 4 * @math.PI)
    assert_true(loops.any(w => w.signed_area_mm2 < 0))
    for y in [5.0, 6.999999, 7.1] {
      let hits = []
      for w in loops {
        for p in w.crossings(v(0, 1, 0), y) {
          close(p.y, y)
          hits.push(p.x)
        }
      }
      hits.sort()
      assert_eq(hits.length(), if y < 7 { 4 } else { 2 })
      if y < 7 {
        let x = (4.0 - (y - 5) * (y - 5)).sqrt()
        close(hits[1], 6 - x)
        close(hits[2], 6 + x)
      }
    }
  }
  close(cut_area(body.section(v(0, 1, 0), 5)), 32)
  assert_true(body.section(v(0, 0, 1), 5).is_empty())
}

///|
test "inclined cylinder and sphere use their analytic section areas" {
  let tube = frustum("tube", 2, 2, 10).body()
  let ellipse = tube.section(v(3, 0, 4), 4)
  close(cut_area(ellipse), 5 * @math.PI)
  let round = ball("sphere", v(2, 3, 4), 4).body()
  for n in [v(1, 0, 0), v(1, -2, 3).unit(), v(0, 0, 1)] {
    close(cut_area(round.section(n, v(2, 3, 4).dot(n) + 1)), 15 * @math.PI)
  }
}

///|
test "weighted freeform cuts retain closed interior curves and clipped ribs" {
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
  let roof = spline_pad("crown", s)
  let ring = roof.body().section(v(0, 0, 1), 3)
  assert_eq(ring.length(), 1)
  let tool = frustum("bore", 1, 1, 9).transform(@solid.translation(v(5, 4, -1)))
  let cut = roof.combine(tool, Cut).body()
  let loops = cut.section(v(0, 0, 1), 3)
  assert_eq(loops.length(), 2)
  close(cut_area(ring) - cut_area(loops), @math.PI)
  let mid = cut.section(v(1, 0, 0), 5)
  assert_eq(mid.length(), 2)
  // At x=5, z=2+11.25 v(1-v), v=y/8. Exclude y in [3,5].
  close(cut_area(mid), 31 - 4 - 11.25 * (0.5 - 1.0 / 96))
}

///|
test "closed sections keep a blind floor and remove the foot of a boss" {
  let stock = block("stock", 40, 30, 10)
  let drill = frustum("drill", 6, 6, 9).transform(
    @solid.translation(v(12, 12, 4)),
  )
  let pad = block("pad", 6, 6, 5).transform(@solid.translation(v(28, 12, 9)))
  let plate = stock.combine(drill, Cut).combine(pad, Join)
  let open = 1200.0 - 36 * @math.PI
  for
    f in [
      @solid.rx(0),
      @solid.rx(31)
      .then(@solid.ry(-17))
      .then(@solid.translation(v(100, -27, 42))),
    ] {
    let b = plate.transform(f).body()
    for
      (h, expected, count) in [
        (-0.00001, 0.0, 0),
        (0, 1200, 1),
        (3.99999, 1200, 1),
        (4, 1200, 1),
        (4.00001, open, 2),
        (10, open, 2),
        (10.00001, 36, 1),
        (14, 36, 1),
        (14.00001, 0, 0),
      ] {
      for sign in [1.0, -1] {
        let loops = b.section(f.z.scale(sign), sign * (f.origin.dot(f.z) + h))
        assert_eq(loops.length(), count)
        close(cut_area(loops), expected)
      }
    }
  }
}

///|
test "a crease contributes only when it bounds material in the cut" {
  let plate = block("stock", 10, 10, 3).body()
  assert_true(plate.section(v(1, 1, 0), 0).is_empty())
  close(cut_area(plate.section(v(1, -1, 0), 0)), 30 * 2.0.sqrt())
  assert_true(
    ball("round", v(0, 0, 0), 3).body().section(v(1, 0, 0), 3).is_empty(),
  )
  assert_true(frustum("tube", 2, 2, 3).body().section(v(0, 1, 0), 2).is_empty())
}

///|
test "a weighted planar roof retains its four edges in either direction" {
  let net = @nurbs.surface(
    @nurbs.bezier(2),
    @nurbs.bezier(2),
    [0.0, 5, 10].map(x => {
      [0.0, 4, 8].map(y => {
        point: v(x, y, 2 + 0.5 * x),
        weight: if x == 5 {
          0.6
        } else {
          1
        },
      })
    }),
  )
  let b = spline_pad("roof", net).body()
  let n = v(-1, 0, 2).unit()
  for sign in [1.0, -1] {
    let loops = b.section(n.scale(sign), sign * 2 * n.z)
    assert_eq(loops.length(), 1)
    assert_eq(loops[0].edges.length(), 4)
    close(cut_area(loops), 80 / n.z)
  }
}

///|
test "a section through a saddle joins material sectors at the crossing" {
  for (a, b) in [(0.5, 0.5), (0.3, 0.55)] {
    let net = @nurbs.surface(
      @nurbs.bezier(1),
      @nurbs.bezier(1),
      [0.0, 1].map(u => {
        [0.0, 1].map(t => {
          point: v(10 * u, 8 * t, 2 - 4 * (u - a) * (t - b)),
          weight: 1,
        })
      }),
    )
    let roof = spline_pad("saddle", net)
    for f in [@solid.rx(0), @solid.rx(27).then(@solid.ry(18))] {
      let body = roof.transform(f).body()
      for sign in [1.0, -1] {
        let loops = body.section(f.z.scale(sign), 2 * sign)
        assert_eq(loops.length(), 2)
        let areas = loops.map(w => w.signed_area_mm2)
        areas.sort()
        let x = 80.0 * a * (1 - b)
        let y = 80.0 * b * (1 - a)
        close(areas[0], x.min(y))
        close(areas[1], x.max(y))
        let centre = f.point(v(10 * a, 8 * b, 2))
        for w in loops {
          assert_eq(
            w.edges.filter(e => near(e.curve.at(0), centre)).length(),
            1,
          )
          assert_eq(w.edges.length(), 4)
        }
      }
    }
  }
}

///|
test "a tangent bore wall leaves a full rectangular section" {
  let tool = frustum("hole", 2, 2, 6).transform(@solid.translation(v(6, 5, -1)))
  let panel = block("base", 12, 10, 4).combine(tool, Cut).body()
  for y in [3.0, 7] {
    close(cut_area(panel.section(v(0, 1, 0), y)), 48)
  }
}
