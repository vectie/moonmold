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
    let volume = common.properties().volume_mm3
    let join = a.combine(b, Join).body()
    join.validate()
    close(join.properties().volume_mm3, 410 * @math.PI - volume)
    for (x, y) in [(a, b), (b, a)] {
      let rest = x.combine(y, Cut).body()
      rest.validate()
      close(
        rest.properties().volume_mm3,
        x.body().properties().volume_mm3 - volume,
      )
    }
    if angle == 90 {
      let body = base.combine(a, Cut).combine(b, Cut).body()
      body.validate()
      close(body.properties().volume_mm3, 8000 - 205 * @math.PI + volume)
    }
  }
}
