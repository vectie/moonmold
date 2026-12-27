///|
using @solid {v}

///|
fn ent(id : Int32, shape : @sketch.Shape) -> @sketch.Entity {
  { id, shape, construction: false, }
}

///|
fn rule(
  kind : @sketch.Kind,
  a : Int32,
  b : Int32,
  value~ : Double = 0,
  axis~ : Int32 = 0,
) -> @sketch.Rule {
  { kind, a, b, axis, value, }
}

///|
test "signed common tangents make a selectable link with two concentric holes" {
  let plan : @sketch.Plan = {
    next: 8,
    entities: [
      ent(1, Circle(1, 15)),
      ent(2, Circle(2, 10)),
      ent(3, Line(3, 4)),
      ent(4, Line(5, 6)),
      ent(5, Circle(1, 5)),
      ent(6, Circle(2, 4)),
      { ..ent(7, Line(1, 2)), construction: true, },
    ],
    free: [Y(3), Y(4), Y(5), Y(6)],
    rules: [
      rule(TangentRight, 3, 1),
      rule(TangentRight, 3, 2),
      rule(TangentLeft, 4, 1),
      rule(TangentLeft, 4, 2),
    ],
  }
  let mut prior = []
  for d in [80.0, 55.0, 115.0] {
    let layout = plan.solve([
      (1, v(0, 0, 0)),
      (2, v(d, 0, 0)),
      (3, v(-20, 15, 0)),
      (4, v(140, 10, 0)),
      (5, v(-20, -15, 0)),
      (6, v(140, -10, 0)),
    ])
    assert_eq(layout.freedom, 0)
    let cells = layout.cells()
    assert_eq(cells.length(), 5)
    let keys = cells
      .filter(c => !c.contains(v(0, 0, 0)) && !c.contains(v(d, 0, 0)))
      .map(c => c.key)
    assert_eq(keys.length(), 3)
    if !prior.is_empty() {
      assert_eq(keys, prior)
    }
    prior = keys
    let part = @brep.material(cells, keys)[0]
    assert_eq(part.loops.length(), 3)
    let a = @math.asin(5.0 / d)
    let area = 25.0 * (d * d - 25).sqrt() +
      225.0 * (@math.PI / 2 + a) +
      100.0 * (@math.PI / 2 - a) -
      41.0 * @math.PI
    assert_true((part.area_mm2 - area).abs() < 1.0e-6)
    let mut stock = @brep.prism("link", part.loops[0], 6)
    for i in 1..<3 {
      stock = stock.combine(
        @brep.prism("hole" + i.to_string(), part.loops[i], 6),
        Cut,
      )
    }
    assert_true(
      (stock.body().properties().volume_mm3 - area * 6).abs() < 1.0e-5,
    )
  }
}

///|
test "sketch constraints report rank, conflict and redundant drivers without overwriting input" {
  let plan : @sketch.Plan = {
    next: 5,
    entities: [
      ent(1, Line(1, 2)),
      ent(2, Line(1, 3)),
      ent(3, Circle(4, 4)),
      ent(4, Circle(1, 3)),
    ],
    free: [X(2), X(3), Y(3), X(4), Y(4), Size(3)],
    rules: [
      rule(Length, 1, 0, value=12),
      rule(Angle, 1, 2, value=60),
      rule(Equal, 1, 2),
      rule(Concentric, 3, 4),
      rule(Radius, 3, 0, value=6),
      rule(Diameter, 3, 0, value=12),
    ],
  }
  let seed = [
    (1, v(0, 0, 0)),
    (2, v(10, 0, 0)),
    (3, v(3, 9, 0)),
    (4, v(1, 1, 0)),
  ]
  let result = plan.solve(seed)
  assert_eq(result.redundant, [6])
  assert_eq(result.freedom, 0)
  assert_true((result.points[2].x - 6).abs() < 1.0e-7)
  let bad = { ..plan, rules: plan.rules + [rule(Distance, 1, 2, value=15)], }
  assert_true(
    try {
      ignore(bad.solve(seed))
      false
    } catch {
      _ => true
    },
  )
  assert_eq(seed[1].1.x, 10.0)
  assert_eq({ ..plan, rules: [], }.solve(seed).freedom, 6)
}

///|
test "point on curve, mirror, midpoint, tangency and signed offsets" {
  let plan : @sketch.Plan = {
    next: 4,
    entities: [ent(1, Line(1, 2)), ent(2, Circle(1, 5)), ent(3, Circle(3, 3))],
    free: [X(3), Y(3), X(4), Y(4), Y(5), X(6), Y(6)],
    rules: [
      rule(External, 2, 3),
      rule(Offset, 3, 1, value=4),
      rule(Symmetry, 3, 4, axis=1),
      rule(On, 5, 2),
      rule(Midpoint, 6, 1),
    ],
  }
  let seed = [
    (1, v(0, 0, 0)),
    (2, v(10, 0, 0)),
    (3, v(8, 3, 0)),
    (4, v(8, -5, 0)),
    (5, v(3, 3, 0)),
    (6, v(6, 0, 0)),
  ]
  let q = plan.solve(seed)
  assert_true(
    (q.points[3].y + 4).abs() < 1.0e-8 &&
    (q.points[4].y - 4).abs() < 1.0e-8 &&
    (q.points[5].x - 5).abs() < 1.0e-7,
  )
}

///|
test "a perpendicular constraint can rotate an initially parallel segment" {
  let p : @sketch.Plan = {
    next: 3,
    entities: [ent(1, Line(1, 2)), ent(2, Line(3, 4))],
    free: [X(4), Y(4)],
    rules: [rule(Perpendicular, 1, 2), rule(Length, 2, 0, value=12)],
  }
  let solved = p.solve([
    (1, v(0, 0, 0)),
    (2, v(5, 0, 0)),
    (3, v(0, 2, 0)),
    (4, v(10, 2, 0)),
  ])
  assert_true(solved.points[3].x.abs() < 1.0e-7)
}

///|
test "oval and circular arc lower as explicit cubic spans and bounded arcs" {
  let p : @sketch.Plan = {
    next: 4,
    entities: [ent(1, Oval(1, 12, 6)), ent(2, Arc(2, 3, 3)), ent(3, Line(2, 3))],
    free: [],
    rules: [],
  }
  let layout = p.solve([(1, v(0, 0, 0)), (2, v(25, 0, 0)), (3, v(31, 0, 0))])
  let cells = layout.cells()
  assert_eq(cells.length(), 2)
  for c in cells {
    let body = @brep.prism("profile", c.loops[0], 5).body()
    assert_true((body.properties().volume_mm3 - c.area_mm2 * 5).abs() < 1.0e-5)
  }
}

///|
test "shared datums align segments, close a corner and locate an internally tangent bore" {
  let p : @sketch.Plan = {
    next: 6,
    entities: [
      ent(1, Line(1, 2)),
      ent(2, Line(3, 4)),
      ent(3, Line(5, 6)),
      ent(4, Circle(1, 9)),
      ent(5, Circle(8, 2)),
    ],
    free: [Y(2), X(3), Y(3), Y(4), Y(6), X(7), Y(7), X(8)],
    rules: [
      rule(Horizontal, 1, 2),
      rule(Vertical, 2, 3),
      rule(Collinear, 1, 2),
      rule(Parallel, 1, 3),
      rule(Coincident, 6, 7),
      rule(Internal, 4, 5),
    ],
  }
  let out = p.solve([
    (1, v(0, 0, 0)),
    (2, v(10, 1, 0)),
    (3, v(11, 1, 0)),
    (4, v(15, 2, 0)),
    (5, v(2, 5, 0)),
    (6, v(9, 6, 0)),
    (7, v(10, 7, 0)),
    (8, v(6, 0, 0)),
  ])
  assert_eq(out.freedom, 0)
  for
    (i, q) in [
      (2, v(10, 0, 0)),
      (3, v(15, 0, 0)),
      (6, v(9, 5, 0)),
      (7, v(7, 0, 0)),
    ] {
    assert_true(out.points[i].sub(q).length() < 1.0e-8)
  }
}
