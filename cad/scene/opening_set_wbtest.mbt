///|
test "multiple openings miter a sharp rectangular loft and support outward stock" {
  fn row(z : Double) -> Array[@nurbs.Curve] raise {
    let pts = [v(0, 0, z), v(20, 0, z), v(20, 16, z), v(0, 16, z)]
    pts.mapi((i, p) => {
      @nurbs.curve(@nurbs.bezier(1), [
        { point: p, weight: 1, },
        { point: pts[(i + 1) % 4], weight: 1, },
      ])
    })
  }
  let base = Form::Feature(
    "shell",
    Freeform(Through([0, 1], [row(0), row(10)], [])),
  )
  let body = boundary_for(base)
  let keys = body.catalog("part").faces
  let ends = keys
    .mapi((i, k) => (i, k))
    .filter(item => body.faces[item.0].surface is Plane(_, _))
  assert_eq(ends.length(), 2)
  for d in [1.0, -1] {
    let f = Form::Finish(
      "wall",
      ends[0].1,
      ThroughShell(ends[1].1, d, 0.001),
      base,
    )
    let volume = boundary_for(f).properties().volume_mm3
    let expected = ((20.0 - 2 * d) * (16.0 - 2 * d) * 10 - 3200).abs()
    assert_true((volume - expected).abs() < 1.0e-7)
  }
  let crown = roof(1, 1)
  let b = boundary_for(crown)
  let open = b.catalog("part").faces[b.faces
    .search_by(f => f.sources.contains("crown/bottom"))
    .unwrap()]
  let out = boundary_for(Finish("skin", open, Shell(-0.25), crown))
  out.validate()
  assert_true((out.bounds().0.x + 0.25).abs() < 1.0e-6)
}

///|
test "multiple openings cut an adjacent rim on a curved roof" {
  let stock = roof(9, 1)
  let b = boundary_for(stock)
  let keys = b.catalog("part").faces
  let base = b.faces.search_by(f => f.sources.contains("crown/bottom")).unwrap()
  let side = b.faces
    .search_by(f => f.surface is Plane(_, n) && n.z.abs() < 0.1)
    .unwrap()
  let first = Form::Finish("skin", keys[base], Shell(0.5), stock)
  let pair = Form::Finish(
    "skin",
    keys[side],
    ThroughShell(keys[base], 0.5, 0.001),
    stock,
  )
  let volume = boundary_for(pair).properties().volume_mm3
  assert_true(
    volume > 0 && volume < boundary_for(first).properties().volume_mm3,
  )
  let roundtrip = decode_scene(import_step(exported([pair])).stringify())
  assert_true(
    (boundary_for(roundtrip.objects[0].shape).properties().volume_mm3 - volume).abs() <
    1.0e-6,
  )
}

///|
test "multiple openings split common edges and preserve volume on either side" {
  let base = Form::Feature("stock", Box(20, 16, 10))
  let b = boundary_for(base)
  let keys = b.catalog("part").faces
  for mask in 1..<63 {
    let ends = []
    let mut span = v(0, 0, 0)
    for i, key in keys {
      if (mask & (1 << i)) != 0 {
        ends.push(key)
      } else {
        guard b.faces[i].surface is Plane(_, n) else { fail("Expected plane") }
        span = span.add(v(n.x.abs(), n.y.abs(), n.z.abs()))
      }
    }
    for d in [1.0, -1] {
      let expected = ((20.0 - d * span.x) *
      (16.0 - d * span.y) *
      (10.0 - d * span.z) -
      3200).abs()
      let shape = Form::Finish(
        "wall",
        ends[0],
        Openings(ends[1:].to_owned(), d),
        base,
      )
      let wall = boundary_for(shape) catch {
        e => fail(mask.to_string() + " " + d.to_string() + " " + e.to_string())
      }
      let volume = wall.properties().volume_mm3
      assert_true((volume - expected).abs() < 1.0e-7)
      let mesh = wall.mesh().topology()
      assert_eq(
        mesh.orientation_errors + mesh.nonmanifold_edges + mesh.boundary_edges,
        0,
      )
      if mask == 3 || mask == 19 || mask == 7 {
        let copy = decode_scene(import_step(exported([shape])).stringify())
        let mut total = 0.0
        for item in copy.objects {
          total += boundary_for(item.shape).properties().volume_mm3
        }
        assert_true((volume - total).abs() < 1.0e-7)
      }
    }
  }
}
