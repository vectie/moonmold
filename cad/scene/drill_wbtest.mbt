///|
test "drill on a named face preserves blind depth and follows the next wall" {
  let base = Form::Feature("case", Box(40, 32, 10))
  let b = boundary_for(base)
  let top = b.catalog("part").faces[b.faces
    .search_by(f => f.sources.contains("case/top"))
    .unwrap()]
  let plain = @brep.Hole::{
    u: 2,
    v: -3,
    diameter: 4,
    depth: None,
    entry: Plain,
  }
  let mut previous = None
  for h in [10.0, 16] {
    let stock = Form::Feature("case", Box(40, 32, h))
    let holes = [
      plain,
      { ..plain, depth: Some(6), },
      { ..plain, entry: Counterbore(8, 2), },
      { ..plain, entry: Countersink(8, 90), },
    ]
    let shapes = holes.map(spec => {
      Form::Direct("drill", top, Drill(spec), stock)
    })
    let run = compiled(shapes, previous)
    let reopened = decode_scene(import_step(exported(shapes)).stringify())
    for i, area in [4.0 * h, 24, 4.0 * h + 24, 4.0 * h + 32.0 / 3] {
      let body = run.exact.boundary(i)
      body.validate()
      let expected = 1280.0 * h - @math.PI * area
      assert_true((body.properties().volume_mm3 - expected).abs() < 1.0e-7)
      let copy = boundary_for(reopened.objects[i].shape)
      assert_true((copy.properties().volume_mm3 - expected).abs() < 1.0e-7)
      assert_eq(body.mesh().topology().boundary_edges, 0)
    }
    previous = Some(run)
  }
  for
    bad in [
      { ..plain, depth: Some(11), },
      { ..plain, entry: Counterbore(2, 1), },
      { ..plain, entry: Countersink(9, 180), },
      { ..plain, u: 19, },
    ] {
    assert_true(
      try {
        ignore(boundary_for(Direct("bad", top, Drill(bad), base)))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "round thread has signed lead, blended runout and a reversible volume" {
  let stock = Form::Feature("case", Box(20, 16, 6))
  let b = boundary_for(stock)
  let key = b.catalog("part").faces[b.faces
    .search_by(f => f.sources.contains("case/top"))
    .unwrap()]
  let axis = b.datum("part", key).frame
  for left in [false, true] {
    let spec = @brep.Hole::{
      u: 0,
      v: 0,
      diameter: 4,
      depth: None,
      entry: RoundThread(2, 0.4, left),
    }
    let form = Form::Direct("tap", key, Drill(spec), stock)
    let part = boundary_for(form)
    let removed = 1920.0 - part.properties().volume_mm3
    let expected = @math.PI * (24 + 3.2 + 0.06 * (2 + 4.0 * 13 / 35))
    assert_true((removed - expected).abs() < 0.001)
    let i = part.faces
      .search_by(f => f.sources.contains("tap/thread/0"))
      .unwrap()
    guard part.faces[i].surface is Spline(s) else {
      fail("Missing thread flank")
    }
    for (t, r) in [(0.0, 2.0), (2.0, 2.4), (3, 2), (4, 2.4), (6, 2)] {
      let p = axis.inverse().point(s.at(0, t / 6).point)
      assert_true((p.x - r).abs() < 1.0e-8 && (p.z + t).abs() < 1.0e-8)
    }
    let quarter = axis.inverse().point(s.at(1, 2.5 / 6).point)
    assert_true(
      (quarter.y.abs() - (if left { 2.0 } else { 2.4 })).abs() < 1.0e-7,
    )
    let mesh = part.mesh(density=12).topology()
    assert_eq(
      mesh.boundary_edges + mesh.orientation_errors + mesh.nonmanifold_edges,
      0,
    )
    if !left {
      let restored = decode_scene(import_step(exported([form])).stringify())
      let q = boundary_for(restored.objects[0].shape).properties().volume_mm3
      assert_true((q - 1920 + removed).abs() < 1.0e-6)
    }
  }
}
