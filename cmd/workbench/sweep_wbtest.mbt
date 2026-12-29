///|
test "edit local sweep sections and a remote rail without changing the spatial path" {
  let d = Desk::open(sample())
  revision(
    d, "action=newsweep&profile=rectangle&count=3&width=4&depth=2&height=24&top=100&shift=0&twist=0",
  )
  round_trip_volume(d, 192)
  revision(d, "action=locate&u=1&v=2")
  revision(d, "action=guide&gx=3&gy=-1")
  revision(d, "action=station&station=0.25")
  guard d.surface() is Some(e) &&
    e.grid is Sections(s) &&
    s.sweep is Some(route) else {
    fail("Missing sweep")
  }
  assert_true(route.guided && s.ts == [0.0, 0.25, 0.5, 1])
  assert_true(e.grid.point(1, 1).sub(@solid.v(3, -1, 0)).length() < 1.0e-8)
  assert_true(d.points()[5].sub(@solid.v(5, 0, 6)).length() < 1.0e-8)
  revision(d, "action=undo")
  revision(d, "action=undo")
  round_trip_volume(d, 192)
  revision(d, "action=branch&branch=1")
  revision(d, "action=select&index=2")
  revision(d, "action=point&px=2&py=1&pz=36&weight=1")
  round_trip_volume(d, 288)
  revision(d, "action=insert&knot=0.375")
  revision(d, "action=elevate")
  round_trip_volume(d, 288)
  assert_eq(d.points().length(), 7)
}

///|
test "create a curved changing sweep and twist the carried profile" {
  let d = Desk::open(sample())
  revision(
    d, "action=newsweep&profile=ellipse&count=3&width=6&depth=4&height=30&top=70&shift=8&twist=0",
  )
  let before = d.model.source
  revision(d, "action=route&twist=30&tolerance=0.01&xx=1&xy=0&xz=0")
  guard d.surface() is Some(e) && e.grid is Sections(s) && s.sweep is Some(p) else {
    fail("Missing route")
  }
  let end = p.path.at(1)
  let u = d.points()[8].sub(end.point)
  assert_true(u.dot(end.tangent.unit()).abs() < 1.0e-7)
  assert_true((u.y - 1.05).abs() < 1.0e-7)
  round_trip_volume(d, d.model.parts[0].volume)
  revision(d, "action=undo")
  assert_eq(d.model.source, before)
}

///|
test "constrained path stays dimensional through section edits, table and STEP" {
  let d = Desk::open(sample())
  revision(
    d, "action=newsweep&driver=sketch&profile=rectangle&count=3&width=4&depth=2&height=24&top=100&shift=0&twist=0",
  )
  revision(d, "action=station&station=0.375")
  revision(d, "action=route&xx=0&xy=1&xz=0&twist=0&tolerance=0.005")
  revision(d, "action=branch&branch=1")
  revision(d, "action=dimension&rule=2&d=30")
  round_trip_volume(d, 240)
  let before = d.model.source
  guard d.surface() is Some(e) && e.grid is Sketch(plan, path) else {
    fail("Lost sketch")
  }
  assert_eq(path.freedom, 0)
  assert_true(
    plan.points[2].1.z == 24 && (path.points[2].1.z - 30).abs() < 1.0e-6,
  )
  revision(d, "action=language")
  let page = d.page(None)
  assert_true(
    page.contains("路径约束") &&
    page.contains("求解点位置") &&
    page.contains("ΔZ"),
  )
  assert_false(page.contains("<script"))
  let version = d.version
  assert_true(
    try {
      revision(d, "action=relation&kind=z&a=1&b=3&d=36")
      false
    } catch {
      _ => true
    },
  )
  assert_true(version == d.version && d.model.source == before)
  revision(d, "action=unrule&rule=2")
  guard d.surface() is Some(f) && f.grid is Sketch(_, free) else {
    fail("Missing path")
  }
  assert_eq(free.freedom, 1)
  round_trip_volume(d, 240)
  revision(d, "action=relation&kind=length&a=1&b=3&d=36")
  round_trip_volume(d, 288)
  revision(d, "action=table")
  revision(d, "action=sizes&structure=add&parameter=0")
  revision(d, "action=sizes&n0=15")
  guard d.sizes is Some(s) && s.selected() is Some(row) else {
    fail("No twist variant")
  }
  assert_true(row.stringify().contains("SpatialSweep"))
  let restored = Desk::open(row)
  assert_true(restored.model.parts[0].surfaces[1].grid is Sketch(_, _))
  revision(d, "action=close")
  round_trip_volume(d, 288)
}

///|
test "a rational quarter bend preserves its pole weight and swept volume" {
  let d = Desk::open(sample())
  revision(
    d, "action=newsweep&profile=rectangle&count=3&width=4&depth=2&height=20&top=100&shift=20&twist=0",
  )
  revision(d, "action=branch&branch=1")
  revision(d, "action=point&px=2&py=1&pz=20&weight=0.7071067811865476")
  revision(d, "action=branch&branch=0")
  revision(d, "action=route&xx=1&xy=0&xz=0&twist=0&tolerance=0.001")
  let v = d.model.parts[0].volume
  // Area times the length of the 20 mm radius centroid path.
  assert_true((v - 80 * 3.141592653589793).abs() < 1.0e-7, msg=v.to_string())
  round_trip_volume(d, v)
  revision(d, "action=station&station=0.375")
  round_trip_volume(d, v)
}

///|
test "a placed sketch with interpolated points keeps its original point order and constraints" {
  let d = Desk::open(
    scene_of([part("other", "resin", 0x528092, ["Box", 2, 2, 2])]),
  )
  revision(
    d, "action=sweep&driver=interpolate&pathcount=5&profile=rectangle&count=2&width=4&depth=2&height=32&top=100&shift=0&twist=0",
  )
  round_trip_volume(d, 256)
  revision(d, "action=branch&branch=1")
  assert_true(d.points()[2].sub(@solid.v(28, 1, 16)).length() < 1.0e-7)
  revision(d, "action=point&px=2&py=2&pz=16&fz=on")
  guard d.surface() is Some(e) && e.grid is Sketch(plan, path) else {
    fail("Lost interpolation")
  }
  assert_true(plan.rail is Interpolate([1, 2, 3, 4, 5]))
  assert_true(
    path.curve.at(0.5).point.sub(@solid.v(2, 2, 16)).length() < 1.0e-7,
  )
  round_trip_volume(d, d.model.parts[1].volume)
  revision(d, "action=branch&branch=0")
  revision(d, "action=station&station=0.5")
  let reloaded = Desk::open(d.model.source)
  assert_true(
    reloaded.model.parts[1].surfaces[1].grid is Sketch(saved, _) &&
    Json(saved) == Json(plan),
  )
}

///|
test "unguided sweep edits keep the unguided constructor and a local XY section" {
  let d = Desk::open(sample())
  revision(
    d, "action=newsweep&profile=rectangle&count=2&width=4&depth=2&height=24&top=100&shift=0&twist=0",
  )
  guard d.surface() is Some(e) && e.grid is Sections(s) && s.sweep is Some(p) else {
    fail("No path")
  }
  let plain = @brep.Construction::Spine(
    s.ts,
    s.rows,
    p.path,
    p.x,
    p.twist,
    p.tolerance,
  )
  let plain_d = Desk::open(
    scene_of(
      [part("rib", "resin", 0x528092, ["Freeform", Json(plain)])],
      analytic=true,
    ),
  )
  revision(plain_d, "action=station&station=0.25")
  revision(plain_d, "action=contour&cx=0&cy=1&sx=100&sy=100&angle=0")
  assert_true(plain_d.model.parts[0].shape is ["Freeform", ["Spine", ..]])
  assert_false(plain_d.page(None).contains("Bend guide"))
  round_trip_volume(plain_d, 192)
}
