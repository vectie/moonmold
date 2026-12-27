///|
// Two 4 by 4 roof patches. The right one rises 4 mm from the seam.
// Its V0 edge runs against U1 on the fixed patch.
fn creased_roof(count~ : Int32 = 2) -> Form raise {
  let xs = Array::makei(count + 1, i => (4 * i - 4).to_double())
  let floor = xs.map(x => v(x, 0, 0)) + xs.rev().map(x => v(x, 4, 0))
  let top = floor.map(p => v(p.x, p.y, 5 + p.x.max(0).min(4)))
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
