///|
fn bar(name : String, r : Double, angle : Double, y : Double) -> Part raise {
  let f = @solid.translation(v(10, y, 10))
    .then(@solid.ry(angle))
    .then(@solid.translation(v(0, 0, -20)))
  frustum(name, r, r, 40).transform(f)
}

///|
test "transverse quartic has bounded shared traces in both parameter domains" {
  let a = bar("a", 2, 0, 10).body().patches()
  let b = bar("b", 2.5, 90, 10).body().patches()
  let mut count = 0
  for p in a {
    for q in b {
      if p.surface is Cylinder(_, _) && q.surface is Cylinder(_, _) {
        let pair = Pair::new(p.domain(), q.domain())
        for c in pair.sections() {
          count += 1
          for i in 0..<=256 {
            let point = c.at(i.to_double() / 256)
            for d in [pair.a, pair.b] {
              assert_true(d.patch.surface.on(point))
              assert_true(near(d.point(d.uv(point)), point))
            }
          }
        }
      }
    }
  }
  assert_eq(count, 4)
}

///|
test "unequal cross bores, skew axes and volume conservation" {
  let a = bar("axial", 2, 0, 10)
  let base = block("stock", 20, 20, 20)
  for (angle, y) in [(90.0, 10.0), (60, 10), (90, 10.3), (90, 11.0), (65, 11.2)] {
    let b = bar("side", 2.5, angle, y)
    let common = a.combine(b, Common).body()
    common.validate()
    assert_true(
      (common.mesh(density=64).volume() / common.properties().volume_mm3 - 1).abs() <
      0.01,
    )
    let volume = common.properties().volume_mm3
    let join = a.combine(b, Join).body()
    join.validate()
    ignore(join.mesh())
    close(join.properties().volume_mm3, 410 * @math.PI - volume)
    for (x, y) in [(a, b), (b, a)] {
      let rest = x.combine(y, Cut).body()
      rest.validate()
      ignore(rest.mesh())
      close(
        rest.properties().volume_mm3,
        x.body().properties().volume_mm3 - volume,
      )
    }
    if angle == 90 {
      let body = base.combine(a, Cut).combine(b, Cut).body()
      body.validate()
      ignore(body.mesh())
      close(body.properties().volume_mm3, 8000 - 205 * @math.PI + volume)
    }
  }
}

///|
test "cross drill follows independent section integral and names after reorder" {
  let stock = block("base", 20, 20, 20)
  let a = bar("axial", 2, 0, 10)
  let b = bar("side", 2.5, 90, 10)
  let result = stock.combine(a, Cut).combine(b, Cut)
  let body = result.body()
  // Slice the common by y = 2 sin(t). Each slice is a rectangle.
  let mut overlap = 0.0
  for i in 0..<4096 {
    let c = @math.cos((i.to_double() + 0.5) * @math.PI / 8192)
    overlap += 32.0 * c * c * (2.25 + 4 * c * c).sqrt() * @math.PI / 8192
  }
  let volume = 8000.0 - 205 * @math.PI + overlap
  close(body.properties().volume_mm3, volume)
  let other = stock.combine(b, Cut).combine(a, Cut).body()
  close(other.properties().volume_mm3, volume)
  assert_true(body.history(body, "cross").all(e => e.change == Preserved))
  let old = body.catalog("cross")
  let now = other.catalog("cross")
  for i, key in old.edges {
    let c = body.edges[i].curve
    let d = other.edges[now.resolve(key)].curve
    assert_true(near(c.at(0.5), d.at(0.5)))
  }
  let again = stock
    .combine(a, Cut)
    .combine(bar("side", 2.7, 90, 10), Cut)
    .body()
  assert_true(
    body.history(again, "cross").all(e => e.change is (Preserved | Modified)),
  )
  let third = bar("corner", 1, 0, 4).transform(@solid.translation(v(6, 0, 0)))
  let drilled = result.combine(third, Cut).body()
  drilled.validate()
  close(drilled.properties().volume_mm3, volume - 20 * @math.PI)
}

///|
fn ball(id : String, center : Vec, r : Double) -> Part raise {
  let up = v(0, r, 0)
  revolve(
    id,
    [
      ("arc", Arc(v(0, 0, 0), up.scale(-1), v(r, 0, 0), @math.PI)),
      ("axis", Line(up, up.scale(-1))),
    ],
    360,
  ).transform(@solid.translation(center))
}

///|
test "sphere lens, clipped hemisphere and spherical cavity" {
  let a = ball("one", v(0, 0, 0), 4)
  let b = ball("two", v(3, 0, 0), 4)
  let volume = 256.0 * @math.PI / 3
  let lens = @math.PI * 19 * 25 / 12
  for
    (op, expected) in [
      (Common, lens),
      (Cut, volume - lens),
      (Join, 2 * volume - lens),
    ] {
    let body = a.combine(b, op).body()
    body.validate()
    close(body.properties().volume_mm3, expected)
    if op == Common {
      close(body.properties().area_mm2, 40 * @math.PI)
      let (lo, hi) = body.bounds()
      close(lo.x, -1)
      close(hi.x, 4)
    }
    ignore(body.mesh())
  }
  let box = block("stock", 20, 20, 20).transform(
    @solid.translation(v(-10, -10, 0)),
  )
  let half = a.combine(box, Common).body()
  half.validate()
  close(half.properties().volume_mm3, volume / 2)
  ignore(half.mesh())
  let cavity = box.combine(ball("void", v(0, 0, 10), 4), Cut).body()
  cavity.validate()
  close(cavity.properties().volume_mm3, 8000 - volume)
  assert_eq(cavity.solids(), [[0, 1]])
}

///|
test "sphere bored through its poles and tapered plug" {
  let a = ball("one", v(10, 10, 10), 4)
  let drill = bar("axis", 2, 0, 10)
  let cut = a.combine(drill, Cut).body()
  cut.validate()
  close(cut.properties().volume_mm3, 4 * @math.PI * 12.0.sqrt() * 12 / 3)
  ignore(cut.mesh())
  let cone = frustum("plug", 1, 3, 12).transform(
    @solid.translation(v(10, 10, 4)),
  )
  let (rest, plug) = a.split(cone)
  close(
    rest.body().properties().volume_mm3 + plug.body().properties().volume_mm3,
    256 * @math.PI / 3,
  )
  ignore(rest.body().mesh())
  ignore(plug.body().mesh())
}
