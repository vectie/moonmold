///|
fn close(actual : Double, expected : Double) -> Unit raise {
  assert_true(
    (actual - expected).abs() < expected.abs().max(1) * 1.0e-8,
    msg=actual.to_string() + " expected " + expected.to_string(),
  )
}

///|
test "shared edges, connected shells and boundary moments" {
  let b = block("stock", 2, 4, 6).body()
  assert_eq(
    (b.vertices.length(), b.edges.length(), b.faces.length(), b.shells.length()),
    (8, 12, 6, 1),
  )
  let m = b.properties()
  close(m.volume_mm3, 48)
  close(m.area_mm2, 88)
  close(m.inertia_mm5[0], 208)
  close(m.inertia_mm5[1], 160)
  close(m.inertia_mm5[2], 80)
  assert_true(near(m.centroid_mm, v(1, 2, 3)))
  let f = @solid.translation(v(1, 2, 3)).then(@solid.ry(45))
  let moved = b.transform(f).properties()
  assert_true(near(moved.centroid_mm, f.point(m.centroid_mm)))
  close(moved.volume_mm3, 48)
  let patches = b.patches()
  ignore(patches.pop())
  assert_true(
    try {
      ignore(stitch(patches))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "cone, cylinder, rounded rectangle" {
  let pi = @math.PI
  for (a, b) in [(3.0, 3.0), (3, 6), (6, 3)] {
    let m = frustum("turned", a, b, 8).body().properties()
    close(m.volume_mm3, pi * 8 * (a * a + a * b + b * b) / 3)
    close(
      m.area_mm2,
      pi * (a * a + b * b + (a + b) * (64.0 + (a - b) * (a - b)).sqrt()),
    )
  }
  let m = rounded("plate", 30, 20, 6, 4).body().properties()
  close(m.volume_mm3, (600 - (4 - pi) * 16) * 6)
}

///|
test "analytic cut, buried void, coincident stock and through cut" {
  let base = block("plate", 120, 60, 5)
  let pi = @math.PI
  for (z, h, depth) in [(-1.0, 7.0, 5.0), (2, 6, 3), (1, 3, 3)] {
    let drill = frustum("hole", 3, 3, h).transform(
      @solid.translation(v(60, 30, z)),
    )
    let (keep, plug) = base.split(drill)
    let body = keep.body()
    body.validate()
    assert_eq(body.solids().length(), 1)
    let m = body.properties()
    close(m.volume_mm3, 36000 - 9 * pi * depth)
    close(
      m.area_mm2,
      16200 +
      6 * pi * depth +
      (if depth == 5 { -18 * pi } else if h == 3 { 18 * pi } else { 0 }),
    )
    close(plug.body().properties().volume_mm3, 9 * pi * depth)
    assert_eq(body.shells.length(), if h == 3 { 2 } else { 1 })
  }
  close(
    base.combine(block("twin", 120, 60, 5), Join).body().properties().volume_mm3,
    36000,
  )
}

///|
test "intersecting bores, clipped circular edge and multiple islands" {
  let base = block("plate", 20, 20, 5)
  fn tool(id : String, x : Double) -> Part raise {
    frustum(id, 4, 4, 5).transform(@solid.translation(v(x, 10, 0)))
  }
  let a = tool("a", 8)
  let b = tool("b", 12)
  let lens = 32.0 * @math.PI / 3 - 8.0 * 3.0.sqrt()
  close(a.combine(b, Common).body().properties().volume_mm3, lens * 5)
  close(
    base.combine(a, Cut).combine(b, Cut).body().properties().volume_mm3,
    (400 - 32 * @math.PI + lens) * 5,
  )
  close(
    base.combine(tool("slot", 0), Cut).body().properties().volume_mm3,
    (400 - 8 * @math.PI) * 5,
  )
  assert_eq(base.combine(tool("outside", 30), Join).body().shells.length(), 2)
}

///|
test "both adjacent faces share display samples across a pocket, holes and arc trims" {
  let p = rounded("plate", 80, 60, 6, 5)
  let cut = frustum("hole", 4, 4, 8)
  let plate = p
    .combine(cut.transform(@solid.translation(v(21, 20, -1))), Cut)
    .combine(cut.transform(@solid.translation(v(60, 20, 2))), Cut)
  let b = plate.body()
  let volume = b.properties().volume_mm3
  for n in [12, 32, 96] {
    let mesh = b.mesh(density=n)
    assert_true((mesh.volume() - volume).abs() < volume * 0.004)
  }
}

///|
test "oblique 3D face arrangements conserve volume and preserve named supports" {
  let stock = block("base", 20, 20, 6)
  for angle in [90.0, 75, 60] {
    let f = @solid.translation(v(10, 10, 3))
      .then(@solid.ry(angle))
      .then(@solid.translation(v(-1, -2, -20)))
    let tool = block("slot", 2, 4, 40).transform(f)
    let (keep, removed) = stock.split(tool)
    let x = keep.body()
    let y = removed.body()
    x.validate()
    y.validate()
    let z = stock.combine(tool, Join).body()
    let volume = y.properties().volume_mm3
    if angle == 90 {
      close(volume, 160)
    }
    close(x.properties().volume_mm3, 2400 - volume)
    close(z.properties().volume_mm3, 2720 - volume)
    for body in [x, y, z] {
      close(body.mesh().volume(), body.properties().volume_mm3)
      assert_true(
        body.faces.any(f => f.sources.any(k => k.has_prefix("slot/"))),
      )
    }
  }
}

///|
test "full and partial turns, poles, cone apex and periodic torus" {
  let pi = @math.PI
  let center = v(0, 0, 0)
  let x = v(3, 0, 0)
  let y = v(0, 3, 0)
  let half : Array[(String, Curve)] = [
    ("arc", Arc(center, y.scale(-1), x, pi)),
    ("axis", Line(y, y.scale(-1))),
  ]
  let moved = revolve("ball", half, 360)
    .transform(@solid.ry(37).then(@solid.rx(19)))
    .body()
  let (low, high) = moved.bounds()
  assert_true(near(low, v(-3, -3, -3)) && near(high, v(3, 3, 3)))
  let o = v(8, 0, 0)
  let donut : Array[(String, Curve)] = [
    ("upper", Arc(o, x, y, pi)),
    ("lower", Arc(o, x.scale(-1), y.scale(-1), pi)),
  ]
  let sleeve = [v(1, 0, 0), v(3, 0, 0), v(3, 4, 0), v(1, 4, 0)]
  let bore = sleeve.mapi((i, p) => {
    (i.to_string(), Curve::Line(p, sleeve[(i + 1) % 4]))
  })
  for deg in [360.0, 225, 90] {
    let b = revolve("tube", bore, deg).body()
    b.validate()
    close(b.properties().volume_mm3, 32 * @math.PI * deg / 360)
    ignore(b.mesh())
    if deg == 360 {
      assert_eq(b.faces.length(), 6)
    }
  }
  let cone : Array[(String, Curve)] = [
    ("base", Line(center, x)),
    ("slope", Line(x, y)),
    ("axis", Line(y, center)),
  ]
  for
    (profile, vol, area) in [
      (half, 36.0 * pi, 36.0 * pi),
      (donut, 144.0 * pi * pi, 96.0 * pi * pi),
      (cone, 9.0 * pi, pi * (9.0 + 3.0 * 18.0.sqrt())),
    ] {
    for deg in [360.0, 225, 90] {
      let b = revolve("turn", profile, deg).body()
      let rotated = b.transform(@solid.rx(62))
      assert_true(b.history(rotated, "part").all(e => e.change != Ambiguous))
      assert_true(b.history(b, "part").all(e => e.change == Preserved))
      b.validate()
      let props = b.properties()
      close(props.volume_mm3, vol * deg / 360)
      if deg == 360 {
        close(props.area_mm2, area)
      }
      assert_true(
        (b.mesh(density=96).volume() / props.volume_mm3 - 1).abs() < 0.005,
      )
    }
  }
}

///|
test "side drills and oblique ellipse trims on convex stocks" {
  let stock = block("base", 40, 40, 8)
  for angle in [90.0, 40, 20] {
    let f = @solid.translation(v(20, 20, 4))
      .then(@solid.ry(angle))
      .then(@solid.translation(v(0, 0, -30)))
    let tool = frustum("drill", 2, 2, 60).transform(f)
    let volume = 4.0 *
      @math.PI *
      (if angle == 90 { 40 } else { 8 / @math.cos(angle * @math.PI / 180) })
    for
      (op, v0) in [
        (Cut, 12800.0 - volume),
        (Common, volume),
        (Join, 12800.0 - volume + 240 * @math.PI),
      ] {
      let body = stock.combine(tool, op).body()
      body.validate()
      close(body.properties().volume_mm3, v0)
      assert_true((body.mesh(density=96).volume() / v0 - 1).abs() < 0.002)
    }
  }
}

///|
test "intersecting cylinder pairs and two through bores share elliptic arcs" {
  let stock = block("base", 20, 20, 20)
  fn tool(id : String, angle : Double) -> Part raise {
    let f = @solid.translation(v(10, 10, 10))
      .then(@solid.ry(angle))
      .then(@solid.translation(v(0, 0, -20)))
    frustum(id, 2, 2, 40).transform(f)
  }
  let a = tool("a", 0)
  for deg in [90.0, 60] {
    let b = tool("b", deg)
    let common = 128.0 / (3.0 * @math.sin(deg * @math.PI / 180))
    for (op, volume) in [(Common, common), (Join, 320.0 * @math.PI - common)] {
      let body = a.combine(b, op).body()
      body.validate()
      close(body.properties().volume_mm3, volume)
      assert_true((body.mesh(density=96).volume() / volume - 1).abs() < 0.004)
    }
    // The two remnants of A minus B touch at both poles. Welding those
    // points would violate the one-fan-per-vertex invariant.
    assert_true(
      try {
        ignore(a.combine(b, Cut))
        false
      } catch {
        err => err.to_string().contains("Nonmanifold vertex")
      },
    )
    if deg == 90 {
      let body = stock.combine(a, Cut).combine(b, Cut).body()
      body.validate()
      let reversed = stock.combine(b, Cut).combine(a, Cut).body()
      let refs = body.catalog("cross")
      let other = reversed.catalog("cross")
      for kind in [Face, Edge, Vertex] {
        for i, k in refs.entries(kind) {
          let j = other.resolve(k)
          if kind == Vertex {
            assert_true(near(body.vertices[i], reversed.vertices[j]))
          }
          if kind == Edge {
            assert_true(
              near(body.edges[i].curve.at(0.5), reversed.edges[j].curve.at(0.5)),
            )
          }
        }
      }
      assert_true(body.history(body, "cross").all(e => e.change == Preserved))
      close(body.properties().volume_mm3, 8000 - 160 * @math.PI + common)
      ignore(body.mesh())
    }
  }
}

///|
test "side sketch across a shelled case is an analytic port" {
  let shell = block("case", 140, 60, 30).combine(
    block("inside", 136, 56, 30).transform(@solid.translation(v(2, 2, 2))),
    Cut,
  )
  let f : Frame = {
    origin: v(-0.001, 30, 15),
    x: v(0, 1, 0),
    y: v(0, 0, 1),
    z: v(1, 0, 0),
  }
  let slot = prism(
    "port",
    [
      ("base", Line(v(-3, -2, 0), v(3, -2, 0))),
      ("right", Arc(v(3, 0, 0), v(0, -2, 0), v(2, 0, 0), @math.PI)),
      ("top", Line(v(3, 2, 0), v(-3, 2, 0))),
      ("left", Arc(v(-3, 0, 0), v(0, 2, 0), v(-2, 0, 0), @math.PI)),
    ],
    2.001,
  ).transform(f)
  let result = shell.combine(slot, Cut).body()
  result.validate()
  close(result.properties().volume_mm3, 38752 - 2 * (24 + 4 * @math.PI))
  ignore(result.mesh())
}
