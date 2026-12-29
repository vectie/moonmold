///|
test "cut a sleeve from two rails, edit, undo and thicken the saved selection" {
  let d = Desk::open(sample())
  revision(d, "action=twist-pair")
  guard d.study is Some(s) else { fail("Missing twisted cut") }
  let fixture = read_source(
    @fs.read_file_to_string("fixtures/kernel/twisted-rule.sheet-pair.json"),
  )
  assert_true(Json(s.source) == fixture)
  assert_eq(s.division.seams.length(), 2)
  assert_eq(s.division.second.length(), 3)
  assert_eq(s.division.first.length(), 2)
  revision(d, "action=keep&sheet=a&index=0")
  let selected = s.source
  assert_true((s.first.area_mm2 - 80.0 * @math.PI).abs() < 1.0e-5)
  revision(d, "action=twist&sheet=b&radius=8&height=8&extra=4&turns=2")
  assert_true((s.first.area_mm2 - 64.0 * @math.PI).abs() < 1.0e-5)
  let before = d.version
  assert_true(
    try {
      revision(d, "action=twist&sheet=b&radius=8&height=8&extra=4&turns=0")
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.version, before)
  revision(d, "action=undo")
  assert_eq(Json(s.source), Json(selected))
  revision(d, "action=redo")
  assert_true(
    twist_dimensions(s.source)
    is Some(
      { base: 8, top: 8, height: 8, extra: 4, turns: 2, bulge: 0, bow: 0, },
    ),
  )
  revision(d, "action=adjust&sheet=b&net=1&u=2&v=1&dx=0&dy=0&dz=0.02")
  assert_true(twist_dimensions(s.source) is None)
  guard s.source.second is Rule(_, b) else { fail("Lost rail") }
  assert_true(b.poles[1].weight < 1)
  let copy = Desk::open(read_source(Json(selected).stringify()))
  revision(copy, "action=language")
  let page = copy.page(None)
  assert_true(
    page.contains("扭转切割") && page.contains("移动导轨 2 控制点"),
  )
  revision(copy, "action=solid&sheet=a&distance=0.25&tol=0.001")
  let volume = copy.model.parts[0].volume
  assert_true((volume - 80.0 * @math.PI * 0.253125).abs() < 0.05)
  round_trip_volume(copy, volume)
}

///|
test "skew elliptic sleeve, reverse winding, swap charts, unequal rail weights and rim clipping" {
  let pair = twisted_pair(10, 8, 4, -2)
  fn skew(sheet : @brep.Sheet, tool : Bool) -> @brep.Sheet raise {
    let s = sheet.build()
    let net = s.net.mapi((i, row) => {
      row.map(p => {
        let q = p.point
        @nurbs.Pole::{
          point: @solid.v(q.x + 0.25 * q.z, 0.7 * q.y, q.z),
          weight: if tool && i == 0 {
            1.25 * p.weight
          } else {
            p.weight
          },
        }
      })
    })
    Swap(Net(@nurbs.surface(s.u, s.v, net)))
  }
  let a = skew(pair.first, false)
  let b = skew(pair.second, true)
  let d = b.divide(a)
  assert_eq(d.seams.length(), 2)
  assert_eq(d.first.length(), 3)
  assert_eq(d.second.length(), 2)
  for seam in d.seams {
    assert_true(
      (seam.second.at(1).point.x - seam.second.at(0).point.x).abs() > 1.999,
    )
    for i in 0..<=37 {
      let t = i.to_double() / 37
      let p = seam.first.at(t).point
      let q = seam.second.at(t).point
      let r = seam.edge.at(t)
      assert_true(d.support(false).at(p.x, p.y).point.sub(r).length() < 1.0e-7)
      assert_true(
        d.support(true).at(q.x - q.x.floor(), q.y).point.sub(r).length() <
        1.0e-7,
      )
    }
  }
  let clipped = pair.first.divide(Shift(pair.second, @solid.v(0, 0, 1)))
  assert_eq(clipped.seams.length(), 2)
  assert_eq(clipped.imprints(false).length(), 2)
  assert_eq(clipped.first.length(), 1)
  assert_true((clipped.first[0].area_mm2 - 160.0 * @math.PI).abs() < 1.0e-5)
}

///|
test "clip a multi-turn cut at both sides of an opening in a later turn" {
  let d = Desk::open(sample())
  revision(d, "action=twist-pair")
  guard d.study is Some(s) else { fail("Missing twisted cut") }
  revision(
    d, "action=opening&sheet=a&u=0.25&v=0.5&width=0.06&height=0.06&label=port",
  )
  let cut = s.division
  assert_eq(cut.seams.length(), 3)
  assert_eq(cut.first.length(), 2)
  assert_eq(cut.second.length(), 2)
  assert_eq(cut.imprints(true).length(), 2)
  let area = cut.first[0].area_mm2 + cut.first[1].area_mm2
  // The window spans 12% of the rational quarter circle on each side.
  let y = 0.12 * 0.5.sqrt()
  let angle = 4.0 * @math.atan(y / (0.88 + y))
  let hole = 10.0 * angle * 0.48
  assert_true((area + hole - 160.0 * @math.PI).abs() < 1.0e-5)
  revision(d, "action=restore-hole&sheet=a&hole=0")
  assert_eq(s.division.seams.length(), 2)
  assert_eq(s.division.second.length(), 3)
}

///|
test "edit either rim, retain a helical region and recover the dimensions" {
  let d = Desk::open(sample())
  revision(d, "action=twist-pair")
  revision(d, "action=twist&sheet=b&radius=10&top=6&height=8&extra=4&turns=2")
  guard d.study is Some(s) else { fail("No tapered cut") }
  let fixture = read_source(
    @fs.read_file_to_string("fixtures/kernel/tapered-cut.sheet-pair.json"),
  )
  assert_true(Json(s.source) == fixture)
  revision(d, "action=keep&sheet=a&index=0")
  let selected = s.source
  let area = 8.0 * @math.PI * 80.0.sqrt()
  assert_true((s.first.area_mm2 - area).abs() < 1.0e-6)
  revision(d, "action=twist&sheet=b&radius=6&top=10&height=8&extra=4&turns=-2")
  assert_true((s.first.area_mm2 - area).abs() < 1.0e-6)
  assert_true(
    twist_dimensions(s.source)
    is Some(
      { base: 6, top: 10, height: 8, extra: 4, turns: -2, bulge: 0, bow: 0, },
    ),
  )
  revision(d, "action=undo")
  assert_eq(Json(s.source), Json(selected))
  revision(d, "action=redo")
  let copy = Desk::open(read_source(Json(s.source).stringify()))
  assert_true(copy.page(None).contains("Top radius"))
  revision(copy, "action=language")
  assert_true(copy.page(None).contains("上沿半径"))
}

///|
test "changed weights on the upper rim preserve the frustum but move both trims in UV" {
  let pair = twisted_pair(10, 8, 4, 1, top=6)
  guard pair.first is Turn(c, origin, axis, angle) else {
    fail("Missing profile")
  }
  let p = c.poles
  let profile = @nurbs.curve(c.basis, [p[0], { ..p[1], weight: 1.6, }])
  let sheet = @brep.Sheet::Turn(profile, origin, axis, angle)
  let d = sheet.divide(pair.second)
  assert_eq(d.first.length(), 2)
  assert_eq(d.second.length(), 3)
  assert_eq(d.seams.length(), 2)
  for region in d.first {
    assert_true((region.area_mm2 - 8.0 * @math.PI * 80.0.sqrt()).abs() < 1.0e-5)
  }
  for seam in d.seams {
    assert_true((seam.first.at(0.5).point.y - 1 / 2.6).abs() < 1.0e-7)
    for i in 0..<=39 {
      let t = i.to_double() / 39
      let p = seam.first.at(t).point
      let q = seam.second.at(t).point
      let r = seam.edge.at(t)
      assert_true(
        d.support(false).at(p.x - p.x.floor(), p.y).point.sub(r).length() <
        1.0e-7,
      )
      assert_true(d.support(true).at(q.x, q.y).point.sub(r).length() < 1.0e-7)
    }
  }
}

///|
// r = 12 - 2x², z = 4 + 4x. One winding strip covers half of every
// parallel. Integrate 8π(12 - 2x²)sqrt(1 + x²) from zero to one.
fn barrel_strip() -> Double {
  2.0 * @math.PI * (21 * 2.0.sqrt() + 25 * @math.asinh(1))
}

///|
test "reshape the middle of a sleeve, retain the strip and reject axis collapse" {
  let d = Desk::open(sample())
  revision(d, "action=twist-pair")
  revision(
    d, "action=twist&sheet=b&radius=10&top=10&height=8&extra=2&turns=2&bulge=2&bow=0",
  )
  guard d.study is Some(s) else { fail("Missing barrel") }
  let fixture = read_source(
    @fs.read_file_to_string("fixtures/kernel/barrel.sheet-pair.json"),
  )
  assert_eq(Json(s.source), fixture)
  revision(d, "action=keep&sheet=a&index=0")
  assert_true((s.first.area_mm2 - barrel_strip()).abs() < 1.0e-6)
  let original = s.source
  let before = d.version
  assert_true(
    try {
      revision(
        d, "action=twist&sheet=b&radius=10&top=10&height=8&extra=2&turns=2&bulge=-10&bow=0",
      )
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.version, before)
  assert_eq(Json(s.source), Json(original))
  revision(
    d, "action=twist&sheet=b&radius=10&top=10&height=8&extra=4&turns=-2&bulge=-2&bow=0",
  )
  assert_true((s.first.area_mm2 - 251.89705523148).abs() < 1.0e-6)
  revision(d, "action=undo")
  assert_eq(Json(s.source), Json(original))
  let clipped = original.first.divide(Shift(original.second, @solid.v(0, 0, 1)))
  assert_eq(clipped.seams.length(), 2)
  assert_eq(clipped.imprints(false).length(), 2)
  assert_eq(clipped.first.length(), 1)
  assert_true((clipped.first[0].area_mm2 - 2 * barrel_strip()).abs() < 1.0e-6)
}

///|
test "curved cutter and curved sleeve retain both parameterizations after a swap" {
  let pair = twisted_pair(10, 8, 2, 1, bulge=2, bow=0.5)
  guard twist_dimensions(pair) is Some({ bulge: 2, bow: 0.5, .. }) else {
    fail("Lost cutter dimensions")
  }
  let d = pair.second.divide(pair.first)
  assert_eq(d.seams.length(), 2)
  assert_eq(d.first.length(), 3)
  assert_eq(d.second.length(), 2)
  assert_true(
    (d.second[0].area_mm2 + d.second[1].area_mm2 - 2 * barrel_strip()).abs() <
    1.0e-6,
  )
  assert_true((d.second[0].area_mm2 - d.second[1].area_mm2).abs() > 1)
  for seam in d.seams {
    for i in 0..<=64 {
      let t = i.to_double() / 64
      let p = seam.first.at(t).point
      let q = seam.second.at(t).point
      let r = seam.edge.at(t)
      assert_true(d.support(false).at(p.x, p.y).point.sub(r).length() < 1.0e-7)
      assert_true(
        d.support(true).at(q.x - q.x.floor(), q.y).point.sub(r).length() <
        1.0e-7,
      )
    }
  }
}
