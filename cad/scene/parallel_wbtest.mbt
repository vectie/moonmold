///|
test "normal thickness is measured orthogonal to inclined and doubly curved sheets" {
  let b = @nurbs.bezier(1)
  let ramp = @nurbs.surface(
    b,
    b,
    [0.0, 10].map(x => {
      [0.0, 8].map(y => { point: @solid.v(x, y, 2 + x * 0.75), weight: 1, })
    }),
  )
  guard roof(4, 1) is Feature(_, SplinePad(s)) else { fail("Missing crown") }
  assert_true(
    (boundary_for(Thicken(ramp, 2)).properties().volume_mm3 - 160).abs() <
    1.0e-8,
  )
  for (net, d) in [(ramp, 2.0), (ramp, -2), (s, 0.5), (s, -0.5)] {
    let form = Form::Feature("cover", Freeform(NormalSkin(net, d, 0.001)))
    let body = boundary_for(form)
    body.validate()
    let props = body.properties()
    if net == ramp {
      assert_true((props.volume_mm3 - 200).abs() < 1.0e-8)
    }
    guard body.faces[if d > 0 { 1 } else { 0 }].surface is Spline(q) else {
      fail("Missing offset")
    }
    for i in 0..<=17 {
      for j in 0..<=15 {
        let u = i.to_double() / 17
        let t = j.to_double() / 15
        let f = net.at(u, t)
        assert_true(
          q.at(u, t).point.sub(f.point).sub(f.normal().scale(d)).length() <
          0.001,
        )
      }
    }
    let mesh = body.mesh(density=12).topology()
    assert_eq(
      mesh.boundary_edges + mesh.orientation_errors + mesh.nonmanifold_edges,
      0,
    )
    let restored = decode_scene(import_step(exported([form])).stringify())
    let vol = boundary_for(restored.objects[0].shape).properties().volume_mm3
    assert_true((vol - props.volume_mm3).abs() < 1.0e-7)
  }
}

///|
test "parallel shell retrims a clipped crown and preserves planar opening" {
  let crown = roof(9, 1)
  for
    stock in [
      Common(crown, Feature("clip", Box(10, 8, 3))),
      crown,
      Feature("crown", Box(10, 8, 3)),
    ] {
    let b = boundary_for(stock)
    let pick = b.catalog("part").faces[b.faces
      .search_by(f => f.sources.contains("crown/bottom"))
      .unwrap()]
    let d = if stock is Feature(_, Box(_, _, _)) { -0.5 } else { 0.5 }
    let shape = Form::Finish("skin", pick, Shell(d), stock)
    let wall = boundary_for(shape)
    wall.validate()
    let volume = wall.properties().volume_mm3
    assert_true(volume > 0 && volume < b.properties().volume_mm3)
    if d < 0 {
      assert_true((volume - (11 * 9 * 3.5 - 240)).abs() < 1.0e-7)
    }
    let mesh = wall.mesh(density=14).topology()
    assert_eq(
      mesh.boundary_edges + mesh.orientation_errors + mesh.nonmanifold_edges,
      0,
    )
    let back = decode_scene(import_step(exported([shape])).stringify())
    let after = boundary_for(back.objects[0].shape)
    assert_true((after.properties().volume_mm3 - volume).abs() < 1.0e-6)
  }
}

///|
test "parallel sleeve reuses two named ends and preserves the bore on edit" {
  let mut old = None
  for r in [3.0, 4] {
    let stock = Form::Feature(
      "grip",
      Freeform(
        Through(
          [0, 0.5, 1],
          [oval_section(0, r), oval_section(5, r), oval_section(10, r)],
          [],
        ),
      ),
    )
    let b = boundary_for(stock)
    let names = b.catalog("part")
    fn cap(id : String) -> @brep.Reference {
      names.faces[b.faces
      .search_by(f => f.sources.contains("grip/" + id))
      .unwrap()]
    }
    let wall = Form::Finish(
      "wall",
      cap("start"),
      ThroughShell(cap("end"), 0.5, 0.0001),
      stock,
    )
    let live = compiled([wall], old)
    let result = check_construction(wall)
    assert_true(
      (result.properties().volume_mm3 - 10 * @math.PI * (r - 0.25)).abs() < 0.01,
    )
    assert_eq(Json(live.exact.boundary(0)), Json(result))
    old = Some(live)
  }
}
