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
