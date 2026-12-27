///|
fn verify_pair(a : Body, b : Body, gap : Double, volume : Double) -> Unit raise {
  for (x, y) in [(a, b), (b, a)] {
    let r = x.clearance(y)
    let expected = if volume > 0 {
      Interference
    } else if gap > 0 {
      Separated
    } else {
      Touching
    }
    guard r.contact == expected &&
      (r.gap_mm - gap).abs() < 0.000001 &&
      (r.common_mm3 - volume).abs() < 0.00001 &&
      (r.first.sub(r.second).length() - gap).abs() < 0.000001 else {
      fail(
        Json(r).stringify() +
        " expected " +
        gap.to_string() +
        " / " +
        volume.to_string(),
      )
    }
  }
}

///|
test "clearance of fitted shafts resolves actual annular material, offset and axial gap" {
  let block = block("plate", 40, 30, 10)
  let bore = frustum("bore", 5, 5, 14).transform(
    @solid.translation(v(20, 15, -2)),
  )
  let p = block.combine(bore, Cut).body()
  for
    (x, r, z, gap, volume) in [
      (20.0, 4.0, -1.0, 1.0, 0.0),
      (20.75, 4.0, -1.0, 0.25, 0.0),
      (21.0, 4.0, -1.0, 0.0, 0.0),
      (20.0, 5.0, -1.0, 0.0, 0.0),
      (20.0, 6.0, -1.0, 0.0, 110 * @math.PI),
      (20.0, 4.0, 12.0, 5.0.sqrt(), 0.0),
      (20.0, 6.0, 12.0, 2.0, 0.0),
    ] {
    let pin = frustum("pin", r, r, 12)
      .transform(@solid.translation(v(x, 15, z)))
      .body()
    verify_pair(p, pin, gap, volume)
  }
}

///|
test "clearance checks blind floors and material added beyond the stock" {
  let stock = block("stock", 40, 30, 10)
  let drill = frustum("drill", 6, 6, 9).transform(
    @solid.translation(v(12, 12, 4)),
  )
  let blind = stock.combine(drill, Cut)
  let pad = block("pad", 6, 6, 5).transform(@solid.translation(v(28, 12, 9)))
  let plate = blind.combine(pad, Join).body()
  for
    (z, gap, volume) in [
      (4.5, 0.5, 0.0),
      (4.0, 0.0, 0.0),
      (3.0, 0.0, 16 * @math.PI),
    ] {
    let pin = frustum("pin", 4, 4, 10)
      .transform(@solid.translation(v(12, 12, z)))
      .body()
    verify_pair(plate, pin, gap, volume)
  }
  let cap = block("cap", 8, 8, 4)
    .transform(@solid.translation(v(27, 11, 13)))
    .body()
  verify_pair(plate, cap, 0, 36)
}

///|
test "clearance includes enclosed solids and skew polyhedral contact" {
  let a = block("base", 10, 10, 10).body()
  let b = block("probe", 2, 2, 2).body()
  verify_pair(a, b.transform(@solid.translation(v(2, 3, 1))), 0, 8)
  verify_pair(a, b.transform(@solid.translation(v(12, 13, 14))), 29.0.sqrt(), 0)
  let z = v(1, 2, 3).unit()
  let x = perpendicular(z)
  for g in [0.0, 2.0] {
    let corner = v(10, 10, 10).add(z.scale(g))
    let f = axis(corner.sub(x).sub(z.cross(x)), x, z)
    verify_pair(a, b.transform(f), g, 0)
  }
}

///|
test "clearance across spherical surfaces includes tangent and lens cases" {
  let a = ball("one", v(0, 0, 0), 4).body()
  for d in [10.0, 8.0, 3.0, 0.0] {
    let b = ball("two", v(1, 2, 3).unit().scale(d), 4).body()
    let h = (8.0 - d).max(0)
    verify_pair(a, b, (d - 8).max(0), @math.PI * (16 + d) * h * h / 12)
  }
}
