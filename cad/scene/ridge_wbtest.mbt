///|
// Two circular roofs, centres (+/-3,4), trimmed over x in [-1,1].
fn ridge_pad(mirror : Bool) -> Form raise {
  let h = 21.0.sqrt()
  let w2 = (33.0 + 3 * h) / 50
  let points = [
    (-1.0, h, 1.0),
    (3.0 / w2 - 3, (h + 3) / (2 * w2), w2.sqrt()),
    (1.0, 3, 1),
  ]
  let rows = points.map(p => {
    [0.0, 8].map(y => @nurbs.Pole::{
      point: v(if mirror { -p.0 } else { p.0 }, y, 4 + p.1),
      weight: p.2,
    })
  })
  Feature(
    if mirror {
      "west"
    } else {
      "east"
    },
    SplinePad(
      @nurbs.surface(
        @nurbs.bezier(2),
        @nurbs.bezier(1),
        if mirror {
          rows.rev()
        } else {
          rows
        },
      ),
    ),
  )
}

///|
test "ridge shell recomputes the shared offset curve for both signs" {
  let a = ridge_pad(false)
  let b = ridge_pad(true)
  for i, stock in [Form::Common(a, b), Common(b, a), Join([a, b]), Join([b, a])] {
    let base = boundary_for(stock)
    let volume = base.properties().volume_mm3
    let expected = if i < 2 { 120.75882184166556 } else { 133.07564142586583 }
    assert_true((volume - expected).abs() < 1.0e-6, msg=volume.to_string())
    let pick = base.catalog("part").faces[base.faces
      .search_by(f => f.sources.contains("east/bottom"))
      .unwrap()]
    let cases = if i < 2 {
      [(0.5, 49.73804348779886), (-0.5, 215.42010877976566)]
    } else {
      [(0.5, 52.90089226471504), (-0.5, 242.8954232899476)]
    }
    for (d, v0) in cases {
      let shape = Form::Finish("skin", pick, Shell(d), stock)
      let body = boundary_for(shape)
      body.validate()
      let observed = body.properties().volume_mm3
      assert_true(
        (observed - (volume - v0).abs()).abs() < 0.002,
        msg=observed.to_string(),
      )
      assert_eq(body.shells.length(), 1)
      assert_eq(body.faces.filter(f => f.loops.length() == 2).length(), 1)
      let ridges = body.edges.filter(e => {
        e.faces.all(k => body.faces[k].surface is Spline(_))
      })
      assert_eq(ridges.length(), 2)
      let radius = 5.0 - d
      let z = 4.0 + (radius * radius - 9).sqrt()
      assert_true(
        ridges.any(e => {
          let p = e.curve.at(0.5)
          p.x.abs() < 1.0e-7 &&
          (p.y - 4).abs() < 1.0e-7 &&
          (p.z - z).abs() < 0.001
        }),
      )
      if i == 0 || i == 2 {
        let after = decode_scene(import_step(exported([shape])).stringify())
        let back = boundary_for(after.objects[0].shape)
        assert_eq(back.faces.filter(f => f.loops.length() == 2).length(), 1)
        assert_eq(
          back.edges
          .filter(e => e.faces.all(k => back.faces[k].surface is Spline(_)))
          .length(),
          2,
        )
        assert_true((back.properties().volume_mm3 - observed).abs() < 1.0e-6)
        let mesh = back.mesh(density=12).topology()
        assert_eq(
          mesh.boundary_edges + mesh.orientation_errors + mesh.nonmanifold_edges,
          0,
        )
      }
    }
  }
}

///|
test "ridge shell traces an interior curved join and reopens its two loops" {
  let dome = dome_pad(true)
  let top = Form::Feature(
    "lid",
    SplinePad(
      @nurbs.surface(
        @nurbs.bezier(1),
        @nurbs.bezier(1),
        [0.0, 10].map(x => {
          [0.0, 8].map(y => { point: v(x, y, 4.5), weight: 1, })
        }),
      ),
    ),
  )
  for stock in [Form::Common(dome, top), Common(top, dome), Join([dome, top])] {
    let b = boundary_for(stock)
    let pick = b.catalog("part").faces[b.faces
      .search_by(f => f.sources.contains("dome/bottom"))
      .unwrap()]
    let shape = Form::Finish("shell", pick, Shell(0.2), stock)
    let wall = boundary_for(shape)
    let props = wall.properties()
    assert_eq(
      wall.faces
      .filter(f => f.surface is Spline(_) && f.loops.length() == 2)
      .length(),
      2,
    )
    wall.validate()
    let after = decode_scene(import_step(exported([shape])).stringify())
    let back = boundary_for(after.objects[0].shape)
    assert_true(
      (back.properties().volume_mm3 - props.volume_mm3).abs() < 1.0e-6,
    )
  }
}

///|
test "ridge shell rejects a collapsed opening and replays the previous selection" {
  let stock = Form::Common(ridge_pad(false), ridge_pad(true))
  let b = boundary_for(stock)
  let pick = b.catalog("part").faces[b.faces
    .search_by(f => f.sources.contains("east/bottom"))
    .unwrap()]
  let valid = Form::Finish("skin", pick, Shell(0.5), stock)
  let initial = compiled([valid], None)
  let bad = compiled([Finish("skin", pick, Shell(1), stock)], Some(initial))
  guard bad.exact.values[bad.exact.roots[0]] is Err(reason) else {
    fail("Accepted collapsed shell")
  }
  assert_true(reason.contains("collapses"), msg=reason)
  let fixed = compiled([valid], Some(bad))
  assert_eq(Json(initial.exact.boundary(0)), Json(fixed.exact.boundary(0)))
  let tight = boundary_for(Finish("skin", pick, Shell(0.99), stock))
  guard tight.faces[0].loops is [_, opening] else { fail("Missing bore") }
  let inner = opening.map(u => tight.vertices[tight.edges[u.edge].start])
  assert_eq(inner.length(), 4)
  assert_true(
    inner.all(p => {
      (p.x.abs() - 0.01).abs() < 1.0e-7 &&
      ((p.y - 4).abs() - 3.01).abs() < 1.0e-7
    }),
  )
}

///|
test "ridge shell keeps one selectable floor under curved matching-grid roofs" {
  for vertical in [true, false] {
    let a = crossing_pad("left", 4, true, vertical)
    let b = crossing_pad("right", -4, true, vertical)
    let stock = Form::Common(a, b)
    let base = boundary_for(stock)
    let pick = base.catalog("part").faces[base.faces
      .search_by(f => f.sources.contains("left/bottom"))
      .unwrap()]
    for d in [0.3, -0.3] {
      let wall = boundary_for(Finish("wall", pick, Shell(d), stock))
      wall.validate()
      assert_eq(wall.shells.length(), 1)
      assert_eq(wall.faces.filter(f => f.loops.length() == 2).length(), 1)
      assert_true(wall.properties().volume_mm3 > 0)
    }
  }
}

///|
// Three independently bounded spline supports meet at one vertex.
// An equilateral triangle with inradius r has area 3 sqrt(3) r^2.
test "ridge shell retrims a three-way junction from imported surfaces" {
  let root = 3.0.sqrt()
  let corners = [v(4, 0, 0), v(-2, 2 * root, 0), v(-2, -2 * root, 0)]
  let faces : Array[@brep.InputFace] = []
  fn add(s : @brep.Surface, points : Array[Vec]) {
    let ring = points.mapi((i, p) => {
      @brep.Curve::Line(p, points[(i + 1) % points.length()])
    })
    faces.push({
      entity: faces.length() + 1,
      surface: s,
      positive: true,
      loops: [ring],
    })
  }
  add(Plane(corners[0], v(0, 0, -1)), corners.rev())
  let basis = @nurbs.bezier(1)
  for i, a in corners {
    let b = corners[(i + 1) % 3]
    let n = b.sub(a).cross(v(0, 0, 1)).unit()
    let c = b.add(v(0, 0, 6))
    let d = a.add(v(0, 0, 6))
    add(Plane(a, n), [a, b, c, d])
    let grid = [-6.0, 6].map(x => {
      [-6.0, 6].map(y => @nurbs.Pole::{
        point: v(x, y, 8 - n.x * x - n.y * y),
        weight: 1,
      })
    })
    add(Spline(@nurbs.surface(basis, basis, grid)), [d, c, v(0, 0, 8)])
  }
  fn volume(d : Double) -> Double {
    let r = 2.0 - d
    3 * root * r * r * (8 - 2.0.sqrt() * d - 2 * r / 3)
  }
  guard faces[2].surface is Spline(net) else { fail("Missing roof") }
  faces[2] = { ..faces[2], surface: Spline(net.transpose()), positive: false, }
  let stock = Form::Imported(faces)
  let base = boundary_for(stock)
  assert_true((base.properties().volume_mm3 - volume(0)).abs() < 1.0e-7)
  let key = base.catalog("part").faces[0]
  for d in [0.25, -0.25] {
    let shape = Form::Finish("skin", key, Shell(d), stock)
    let wall = boundary_for(shape)
    wall.validate()
    let target = (volume(0) - volume(d)).abs()
    assert_true((wall.properties().volume_mm3 - target).abs() < 1.0e-6)
    assert_eq(
      wall.vertices
      .filter(p => p.sub(v(0, 0, 8 - 2.0.sqrt() * d)).length() < 1.0e-7)
      .length(),
      1,
    )
    let after = decode_scene(import_step(exported([shape])).stringify())
    let back = boundary_for(after.objects[0].shape)
    assert_true((back.properties().volume_mm3 - target).abs() < 1.0e-6)
  }
}
