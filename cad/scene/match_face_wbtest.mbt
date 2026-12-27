///|
// Two 4 by 4 roof patches. The right one rises 4 mm from the seam.
// Its V0 edge runs against U1 on the fixed patch.
fn creased_roof(
  count~ : Int32 = 2,
  rise~ : Double = 4,
  base~ : Double = 5,
) -> Form raise {
  let xs = Array::makei(count + 1, i => (4 * i - 4).to_double())
  let floor = xs.map(x => v(x, 0, 0)) + xs.rev().map(x => v(x, 4, 0))
  let top = floor.map(p => v(p.x, p.y, base + p.x.max(0).min(4) * rise / 4))
  let faces : Array[@brep.InputFace] = []
  fn add(surface : @brep.Surface, ps : Array[Vec]) {
    faces.push({
      entity: faces.length() + 1,
      surface,
      positive: true,
      loops: [ps.mapi((i, p) => Line(p, ps[(i + 1) % ps.length()]))],
    })
  }
  add(Plane(floor[0], v(0, 0, -1)), floor.rev())
  for i, p in floor {
    let j = (i + 1) % floor.length()
    let q = floor[j]
    add(Plane(p, q.sub(p).cross(v(0, 0, 1)).unit()), [p, q, top[j], top[i]])
  }
  let b = @nurbs.bezier(1)
  for i in 0..<count {
    let n = floor.length() - 1 - i
    let ids = if i == 1 { [n, i, i + 1, n - 1] } else { [i, i + 1, n - 1, n] }
    let row = ids.map(i => @nurbs.Pole::{ point: top[i], weight: 1, })
    let net = @nurbs.surface(b, b, [[row[0], row[3]], [row[1], row[2]]])
    add(Spline(net), ids.map(i => top[i]))
  }
  Imported(faces)
}

///|
test "surface match chooses either seam and keeps a distant patch and opposing trim" {
  let stock = creased_roof(count=4)
  let body = boundary_for(stock)
  let faces = body.catalog("part").faces
  let key = faces[12]
  for j in [11, 13] {
    let target = faces[j]
    let result = boundary_for(
      Direct("match", key, MatchFace(target, 2, 1), stock),
    )
    let after = result.seam_report(key, target)
    assert_true(after.residual.angle_deg < 1.0e-8)
    assert_true(result.faces[14].surface == body.faces[14].surface)
    let volume = if j == 11 { 464.0 } else { 496.0 }
    assert_true((result.properties().volume_mm3 - volume).abs() < 1.0e-6)
  }
}

///|
test "surface match inherits the bending of a previously edited reference" {
  let stock = creased_roof()
  let faces = boundary_for(stock).catalog("part").faces
  let first = Form::Direct("bend", faces[8], MatchFace(faces[7], 1, 1), stock)
  let second = Form::Direct("fair", faces[7], MatchFace(faces[8], 2, 1), first)
  let body = boundary_for(second)
  let m = body.seam_report(faces[7], faces[8]).residual
  assert_true(m.curvature_per_mm < 1.0e-8)
  // Right height increase 4t², left increase 4(t² - t³) from the join.
  let expected = 160.0 + 64.0 / 3 + 64.0 / 12
  let read = decode_scene(import_step(exported([second])).stringify())
  for part in [body, boundary_for(read.objects[0].shape)] {
    assert_true((part.properties().volume_mm3 - expected).abs() < 1.0e-6)
  }
}

///|
test "surface match on reversed adjacent faces keeps the closed shell and STEP geometry" {
  let stock = creased_roof()
  let b = boundary_for(stock)
  let faces = b.catalog("part").faces
  let key = faces[8]
  let target = faces[7]
  let before = b.seam_report(key, target)
  assert_true(
    before.reversed && before.follower is V0 && before.reference is U1,
  )
  assert_true((before.residual.angle_deg - 45).abs() < 1.0e-8)
  for order in 0..<=2 {
    let form = Form::Direct("fair", key, MatchFace(target, order, 1), stock)
    let body = boundary_for(form)
    body.validate()
    let after = body.seam_report(key, target).residual
    assert_true(after.gap_mm < 1.0e-8)
    assert_true(
      (after.angle_deg - (if order == 0 { 45.0 } else { 0 })).abs() < 1.0e-8,
    )
    assert_true(
      (after.curvature_per_mm - (if order == 1 { 0.5 } else { 0.0 })).abs() <
      1.0e-8,
    )
    // z = 5 + 4 t^(order+1). Integrate exactly over the right rectangle.
    let expected = 160.0 + 64.0 / (order + 2).to_double()
    let read = decode_scene(import_step(exported([form])).stringify())
    for solid in [body, boundary_for(read.objects[0].shape)] {
      assert_true((solid.properties().volume_mm3 - expected).abs() < 1.0e-6)
      assert_eq(solid.faces.length(), 9)
      assert_eq(solid.edges.length(), b.edges.length())
    }
  }
  for
    bad in [
      @brep.Edit::MatchFace(target, 2, 3),
      MatchFace(target, 3, 1),
      MatchFace(faces[0], 1, 1),
      MatchFace(target, 1, 0),
      MatchFace(key, 1, 1),
    ] {
    let failed = try {
      ignore(boundary_for(Direct("bad", key, bad, stock)))
      false
    } catch {
      _ => true
    }
    assert_true(failed)
  }
}

///|
test "surface match fits a two-ended bridge after resizing both fixed roofs" {
  let stock = creased_roof(count=3)
  let faces = boundary_for(stock).catalog("part").faces
  let a = faces[9]
  let key = faces[10]
  let b = faces[11]
  let both = @brep.Edit::MatchBand(b, 2, 1, a, 2, 1)
  for (base, rise) in [(4.0, 2.5), (8.0, -2.0)] {
    let resized = creased_roof(count=3, base~, rise~)
    let body = boundary_for(Direct("bridge", key, both, resized))
    assert_true(
      (body.properties().volume_mm3 - 48 * (base + rise / 2)).abs() < 1.0e-6,
    )
    for h in [a, b] {
      let m = body.seam_report(key, h).residual
      assert_true(m.angle_deg < 1.0e-7 && m.curvature_per_mm < 1.0e-7)
    }
  }
  let bad = try {
    ignore(boundary_for(Direct("bad", key, MatchBand(a, 1, 1, a, 2, 1), stock)))
    false
  } catch {
    _ => true
  }
  assert_true(bad)
  for k in 1..<=2 {
    let op = @brep.Edit::MatchBand(a, k, 1, b, k, 1)
    let form = Form::Direct("bridge", key, op, stock)
    let body = boundary_for(form)
    body.validate()
    guard body.faces[10].surface is Spline(s) else { fail("No bridge") }
    assert_eq(s.v.degree, 2 * k + 1)
    for h in [a, b] {
      let m = body.seam_report(key, h).residual
      assert_true(m.gap_mm < 1.0e-8 && m.angle_deg < 1.0e-7)
      if k == 2 {
        assert_true(m.curvature_per_mm < 1.0e-7)
      }
    }
    let t = 0.25
    let f = if k == 1 {
      t * t * (3.0 - 2.0 * t)
    } else {
      t * t * t * (10.0 - 15.0 * t + 6.0 * t * t)
    }
    assert_true((s.at(0.4, t).point.z - (5.0 + 4.0 * f)).abs() < 1.0e-8)
    let back = decode_scene(import_step(exported([form])).stringify())
    for solid in [body, boundary_for(back.objects[0].shape)] {
      assert_true((solid.properties().volume_mm3 - 336).abs() < 1.0e-6)
    }
  }
}

///|
test "surface match open sheet blend holds independent orders and scales" {
  guard creased_roof(count=3) is Imported(faces) &&
    faces[9].surface is Spline(a) &&
    faces[11].surface is Spline(b) else {
    fail("Missing boundary")
  }
  for k in 0..<=2 {
    for l in 0..<=2 {
      let first : @nurbs.Join = {
        side: U1,
        reversed: false,
        scale: 0.7,
        order: k,
      }
      let last : @nurbs.Join = {
        side: U0,
        reversed: false,
        scale: 0.9,
        order: l,
      }
      let recipe : @brep.Sheet = Blend(Net(a), first, Net(b), last)
      let bridge = recipe.build()
      assert_eq(bridge.u.degree, k + l + 1)
      for
        (t, order, x, z, scale) in [
          (0.0, k, 0.0, 5.0, 0.7),
          (1.0, l, 4.0, 9.0, 0.9),
        ] {
        let p = bridge.at(t, 0.3)
        assert_true(p.point.sub(v(x, 1.2, z)).length() < 1.0e-7)
        if order >= 1 {
          assert_true(p.du.sub(v(4 * scale, 0, 0)).length() < 1.0e-7)
        }
        if order == 2 {
          assert_true(p.duu.length() < 1.0e-7)
        }
      }
    }
  }
}
