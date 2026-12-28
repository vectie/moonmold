///|
// z = mean ± (h - 0.0032((x-2.5)(x-7.5))² - 0.08(y-4)²)/2
fn double_lobe(
  h : Double,
  speed : Double,
  shift~ : Double = 0,
) -> (@nurbs.Surface, @nurbs.Surface) raise {
  fn net(sign : Double, k : Double) -> @nurbs.Surface raise {
    // Square the quadratic in Bernstein form so the two lobes
    // can move inside the same frame without moving either wall.
    let a = (2.5 + shift) * (7.5 + shift)
    let b = a - 5 * (10 + 2 * shift)
    let c = (2.5 - shift) * (7.5 - shift)
    let x2 = [a * a, a * b, (a * c + 2 * b * b) / 3, b * c, c * c].map(x => {
      0.0032 * x
    })
    let rows = x2.mapi((i, r) => {
      [1.28, -1.28, 1.28].mapi((j, t) => {
        let x = 2.5 * i.to_double()
        let y = 4.0 * j.to_double()
        let z = 7.0 + 0.012 * (x - 5) * (y - 4) + sign * (h - r - t) / 2
        @nurbs.Pole::{ point: v(x, y, z), weight: @math.pow(k, i.to_double()), }
      })
    })
    @nurbs.surface(@nurbs.bezier(4), @nurbs.bezier(2), rows)
  }
  (net(1, speed), net(-1, 1))
}

///|
fn selected_pair(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  picks : Array[@brep.RegionPick],
) -> Form {
  MutualTrim(
    Feature("hill", SplinePad(a)),
    Feature("bowl", SplinePad(b)),
    picks,
  )
}

///|
test "keep the left opening through reparameterization and a saddle, stop at a merge and restore" {
  let (l, r) = double_lobe(0.12, 1)
  let start = @brep.sheet_regions(l, r)
  assert_eq(start.length(), 3)
  let picks = start.map(c => {
    ..c.pick,
    use_second: c.pick.first_above && c.pick.x < 5,
  })
  assert_eq(picks.filter(p => p.use_second).length(), 1)
  let original = exported([selected_pair(l, r, picks)])
  let mut previous = None
  for
    (h, speed) in [
      (0.12, 1.0),
      (0.125, 1.0),
      (0.125, 1.5),
      (0.2, 1.0),
      (0.12, 1.0),
    ] {
    let (a, b) = double_lobe(h, speed)
    let form = selected_pair(a, b, picks)
    let copy : Form = @json.from_json(Json(form))
    let live = compiled([copy], previous)
    previous = Some(live)
    let mut loss = 0.0
    let mut area = 0.0
    let mut moment = 0.0
    for i in 0..<200000 {
      let x = (i.to_double() + 0.5) / 20000
      let t = (x - 2.5) * (x - 7.5)
      let gap = (h - 0.0032 * t * t).max(0)
      let width = 2.0 * (gap / 0.08).sqrt() / 20000
      loss += width * gap * 2 / 3
      if x < 5 {
        area += width
        moment += width * x
      }
    }
    let base = 560.0 + 40 * h - 371.0 / 15
    if h == 0.2 {
      guard live.exact.values[live.exact.roots[0]] is Err(reason) else {
        fail("Merged regions")
      }
      assert_true(reason.contains("Sheet regions changed"), msg=reason)
      let fresh = @brep.sheet_regions(a, b)
      assert_eq(fresh.length(), 2)
      recut_volume(
        boundary_for(selected_pair(a, b, fresh.map(c => c.pick))),
        base - loss,
      )
      continue
    }
    let cells = @brep.sheet_regions(a, b, picks=picks.rev())
    guard cells.filter(c => c.pick.use_second) is [chosen] else {
      fail("Wrong opening")
    }
    assert_true((chosen.projected_area_mm2 - area).abs() < 1.0e-5)
    assert_true((chosen.projected_centroid.x - moment / area).abs() < 1.0e-5)
    let body = live.exact.boundary(0)
    recut_volume(body, base - loss / 2)
    if h == 0.125 && speed == 1.5 {
      // Reweighting the U poles changes the wall parameter speed,
      // while the physical height and all mass moments stay fixed.
      let (plain, _) = double_lobe(h, 1)
      let p = boundary_for(SplinePad(plain)).properties()
      let q = boundary_for(SplinePad(a)).properties()
      assert_true((p.centroid_mm.z - q.centroid_mm.z).abs() < 1.0e-9)
      for i, moment in p.inertia_mm5 {
        assert_true((moment - q.inertia_mm5[i]).abs() < 1.0e-6)
      }
      // With the outside on the second sheet, the separating
      // isocurve cuts both traces away from their original ends.
      let upper = cells.map(c => { ..c.pick, use_second: !c.pick.first_above, })
      let full = selected_pair(a, b, upper)
      let expected = 1120.0 - base + loss
      recut_volume(boundary_for(full), expected)
      let reread = decode_scene(import_step(exported([full])).stringify())
      recut_volume(boundary_for(reread.objects[0].shape), expected)
    }
    let caps = body.faces.filter(f => f.surface is Spline(_))
    assert_eq(caps.length(), 2)
    assert_eq(caps.filter(f => f.loops.length() == 2).length(), 1)
    let step = exported([form])
    if h == 0.12 {
      assert_eq(step, original)
    }
    let read = decode_scene(import_step(step).stringify())
    recut_volume(boundary_for(read.objects[0].shape), base - loss / 2)
  }
}

///|
test "mesh an inflected exterior around a small rational opening after STEP" {
  let (a, b) = double_lobe(0.03, 0.875)
  let picks : Array[@brep.RegionPick] = [
    { x: 1, y: 1, first_above: false, use_second: true, },
    { x: 2.5, y: 4, first_above: true, use_second: false, },
    { x: 7.5, y: 4, first_above: true, use_second: true, },
  ]
  let shape = selected_pair(a, b, picks)
  let step = exported([shape])
  let scene = decode_scene(import_step(step).stringify())
  let body = boundary_for(scene.objects[0].shape)
  let mesh = body.mesh().topology()
  assert_eq(
    mesh.boundary_edges + mesh.nonmanifold_edges + mesh.orientation_errors,
    0,
  )
  assert_true((body.properties().volume_mm3 - 583.55128922551).abs() < 1.0e-7)
}

///|
test "overlapping rational sheets retain matching left and right trim intervals" {
  for t in [3.0, 4.0, 4.5, 5.0, 5.5, 6.0, 6.25] {
    let (a, b) = window_pair(t, 0.08)
    let cells = @brep.sheet_regions(a, b)
    let picks = cells.map(c => c.pick)
    let common = boundary_for(
      Common(Feature("hill", SplinePad(a)), Feature("bowl", SplinePad(b))),
    )
    recut_volume(
      boundary_for(selected_pair(a, b, picks)),
      common.properties().volume_mm3,
    )
    let sum = cells.fold(init=0.0, (s, c) => s + c.projected_area_mm2)
    assert_true((sum - 7 * (10 - t)).abs() < 1.0e-7)
  }
}
