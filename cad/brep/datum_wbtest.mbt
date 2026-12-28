///|
test "a refitted trim keeps a corner opposite its near-collinear samples" {
  let ps = [v(0, 1, 0), v(0, 0, 0)]
  for i in 1..<32 {
    ps.push(
      v(i.to_double() / 32, if i % 2 == 0 { -2.0e-11 } else { -2.0e-10 }, 0),
    )
  }
  ps.push(v(1, 0, 0))
  let n = v(0, 0, 1)
  let tris = triangles(ps, [Array::makei(ps.length(), i => i)], n)
  assert_eq(tris.length(), ps.length() - 2)
  let mut area = 0.0
  for (i, j, k) in tris {
    let d = turn(ps[i], ps[j], ps[k], n)
    assert_true(d > 0)
    area += d
  }
  let mut expected = 1.0
  for p in ps {
    expected -= p.y.min(0) / 16
  }
  assert_true((area - expected).abs() < 1.0e-13)
}

///|
test "a STEP cusp retains the short return edge of its UV fan" {
  let points = [
    v(0.5637061351244438, 0.7645751311065799, 0),
    v(0.5703807337441128, 0.7645751311065789, 0),
    v(0.5703805220733108, 0.7645751311073349, 0),
    v(0.5695105127826408, 0.7645883252200184, 0),
  ]
  let n = v(0, 0, 1)
  let faces = triangles(points, [[0, 1, 2, 3]], n)
  assert_eq(faces.length(), 2)
  for (i, j, k) in faces {
    assert_true(turn(points[i], points[j], points[k], n) > 0)
  }
}

///|
test "display triangle ranges and paths refer to the same trimmed boundary" {
  let b = frustum("shaft", 7, 7, 30).body()
  for density in [12, 72] {
    let d = b.display(density~)
    assert_eq(d.starts[0], 0)
    assert_eq(d.starts.length(), b.faces.length() + 1)
    assert_eq(d.starts[b.faces.length()], d.mesh.triangles.length())
    for i, path in d.paths {
      assert_eq(path[0], b.edges[i].start)
      assert_eq(path[path.length() - 1], b.edges[i].end)
    }
    for i in 0..<b.faces.length() {
      assert_true(d.starts[i + 1] > d.starts[i])
      let (a, c, e) = d.mesh.triangles[d.starts[i]]
      assert_eq(b.face_hint([a, c, e].map(k => d.mesh.vertices[k])), Some(i))
    }
  }
}

///|
test "persistent local supports follow resizing and bore trims independently of display" {
  fn plate(h : Double) -> Body raise {
    block("plate", 40, 30, h)
    .combine(
      frustum("bore", 4, 4, h + 2).transform(@solid.translation(v(10, 12, -1))),
      Cut,
    )
    .body()
  }
  let a = plate(6)
  let b = plate(12)
  let c = a.catalog("p")
  let mut top = false
  let mut hole = false
  for name in c.faces {
    let d = b.datum("p", name)
    let f = d.frame
    assert_true(near(f.x.cross(f.y), f.z))
    if d.role is Planar && f.z.z > 0.99 {
      top = true
      assert_true(near(f.origin, v(20, 15, 12)))
      assert_true((d.area_mm2.unwrap() - (1200 - 16 * @math.PI)).abs() < EPS)
    }
    if d.role is Cylindrical {
      hole = true
      assert_true(near(f.origin, v(10, 12, 6)))
      assert_eq(d.radius_mm, Some(4.0))
      assert_true((d.area_mm2.unwrap() - 48 * @math.PI).abs() < EPS)
    }
  }
  assert_true(top && hole)
  for r in c.edges {
    let d = b.datum("p", r)
    if d.role is ArcAxis {
      assert_true((d.length_mm.unwrap() - 4 * @math.PI).abs() < EPS)
      assert_true(
        d.frame.origin.sub(v(10, 12, d.frame.origin.z)).length() < EPS,
      )
    } else {
      assert_true(d.length_mm.unwrap() > 0)
    }
  }
  for r in c.vertices {
    let d = b.datum("p", r)
    assert_true(b.vertices.contains(d.frame.origin))
  }
  assert_true((Some(b.datum("other", c.faces[0])) catch { _ => None }) is None)
  assert_true(
    (Some(block("base", 40, 30, 12).body().datum("p", c.faces[0])) catch {
      _ => None
    })
    is None,
  )
}
