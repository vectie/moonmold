///|
fn bar(name : String, r : Double, angle : Double, y : Double) -> Part raise {
  let f = @solid.translation(v(10, y, 10))
    .then(@solid.ry(angle))
    .then(@solid.translation(v(0, 0, -20)))
  frustum(name, r, r, 40).transform(f)
}

///|
test "transverse quartic has bounded shared traces in both parameter domains" {
  let a = bar("a", 2, 0, 10).body().patches()
  let b = bar("b", 2.5, 90, 10).body().patches()
  let mut count = 0
  for p in a {
    for q in b {
      if p.surface is Cylinder(_, _) && q.surface is Cylinder(_, _) {
        let pair = Pair::new(p.domain(), q.domain())
        for c in pair.sections() {
          count += 1
          for i in 0..<=256 {
            let point = c.at(i.to_double() / 256)
            for d in [pair.a, pair.b] {
              assert_true(d.patch.surface.on(point))
              assert_true(near(d.point(d.uv(point)), point))
            }
          }
        }
      }
    }
  }
  assert_eq(count, 4)
}

///|
test "unequal cross bores, skew axes and volume conservation" {
  let a = bar("axial", 2, 0, 10)
  let base = block("stock", 20, 20, 20)
  for (angle, y) in [(90.0, 10.0), (60, 10), (90, 10.3), (90, 11.0), (65, 11.2)] {
    let b = bar("side", 2.5, angle, y)
    let common = a.combine(b, Common).body()
    common.validate()
    assert_true(
      (common.mesh(density=64).volume() / common.properties().volume_mm3 - 1).abs() <
      0.01,
    )
    let volume = common.properties().volume_mm3
    let join = a.combine(b, Join).body()
    join.validate()
    ignore(join.mesh())
    close(join.properties().volume_mm3, 410 * @math.PI - volume)
    for (x, y) in [(a, b), (b, a)] {
      let rest = x.combine(y, Cut).body()
      rest.validate()
      ignore(rest.mesh())
      close(
        rest.properties().volume_mm3,
        x.body().properties().volume_mm3 - volume,
      )
    }
    if angle == 90 {
      let body = base.combine(a, Cut).combine(b, Cut).body()
      body.validate()
      ignore(body.mesh())
      close(body.properties().volume_mm3, 8000 - 205 * @math.PI + volume)
    }
  }
}

///|
test "cross drill follows independent section integral and names after reorder" {
  let stock = block("base", 20, 20, 20)
  let a = bar("axial", 2, 0, 10)
  let b = bar("side", 2.5, 90, 10)
  let result = stock.combine(a, Cut).combine(b, Cut)
  let body = result.body()
  // Slice the common by y = 2 sin(t). Each slice is a rectangle.
  let mut overlap = 0.0
  for i in 0..<4096 {
    let c = @math.cos((i.to_double() + 0.5) * @math.PI / 8192)
    overlap += 32.0 * c * c * (2.25 + 4 * c * c).sqrt() * @math.PI / 8192
  }
  let volume = 8000.0 - 205 * @math.PI + overlap
  close(body.properties().volume_mm3, volume)
  let other = stock.combine(b, Cut).combine(a, Cut).body()
  close(other.properties().volume_mm3, volume)
  assert_true(body.history(body, "cross").all(e => e.change == Preserved))
  let old = body.catalog("cross")
  let now = other.catalog("cross")
  for i, key in old.edges {
    let c = body.edges[i].curve
    let d = other.edges[now.resolve(key)].curve
    assert_true(near(c.at(0.5), d.at(0.5)))
  }
  let again = stock
    .combine(a, Cut)
    .combine(bar("side", 2.7, 90, 10), Cut)
    .body()
  assert_true(
    body.history(again, "cross").all(e => e.change is (Preserved | Modified)),
  )
  let third = bar("corner", 1, 0, 4).transform(@solid.translation(v(6, 0, 0)))
  let drilled = result.combine(third, Cut).body()
  drilled.validate()
  close(drilled.properties().volume_mm3, volume - 20 * @math.PI)
}

///|
fn ball(id : String, center : Vec, r : Double) -> Part raise {
  let up = v(0, r, 0)
  revolve(
    id,
    [
      ("arc", Arc(v(0, 0, 0), up.scale(-1), v(r, 0, 0), @math.PI)),
      ("axis", Line(up, up.scale(-1))),
    ],
    360,
  ).transform(@solid.translation(center))
}

///|
test "sphere lens, clipped hemisphere and spherical cavity" {
  let a = ball("one", v(0, 0, 0), 4)
  let b = ball("two", v(3, 0, 0), 4)
  let volume = 256.0 * @math.PI / 3
  let lens = @math.PI * 19 * 25 / 12
  for
    (op, expected) in [
      (Common, lens),
      (Cut, volume - lens),
      (Join, 2 * volume - lens),
    ] {
    let body = a.combine(b, op).body()
    body.validate()
    close(body.properties().volume_mm3, expected)
    if op == Common {
      close(body.properties().area_mm2, 40 * @math.PI)
      let (lo, hi) = body.bounds()
      close(lo.x, -1)
      close(hi.x, 4)
    }
    ignore(body.mesh())
  }
  let box = block("stock", 20, 20, 20).transform(
    @solid.translation(v(-10, -10, 0)),
  )
  let half = a.combine(box, Common).body()
  half.validate()
  close(half.properties().volume_mm3, volume / 2)
  ignore(half.mesh())
  let cavity = box.combine(ball("void", v(0, 0, 10), 4), Cut).body()
  cavity.validate()
  close(cavity.properties().volume_mm3, 8000 - volume)
  assert_eq(cavity.solids(), [[0, 1]])
}

///|
test "sphere bored through its poles and tapered plug" {
  let a = ball("one", v(10, 10, 10), 4)
  let drill = bar("axis", 2, 0, 10)
  let cut = a.combine(drill, Cut).body()
  cut.validate()
  close(cut.properties().volume_mm3, 4 * @math.PI * 12.0.sqrt() * 12 / 3)
  ignore(cut.mesh())
  let cone = frustum("plug", 1, 3, 12).transform(
    @solid.translation(v(10, 10, 4)),
  )
  let (rest, plug) = a.split(cone)
  // Remaining section area is π times 16 - z² - (2 + z/6)².
  let peak = 12.0 + 4.0 / 37
  close(
    rest.body().properties().volume_mm3,
    4 * @math.PI * peak * (36.0 * peak / 37).sqrt() / 3,
  )
  close(
    rest.body().properties().volume_mm3 + plug.body().properties().volume_mm3,
    256 * @math.PI / 3,
  )
  ignore(rest.body().mesh())
  ignore(plug.body().mesh())
}

///|
fn donut() -> Part raise {
  let p = v(6, 0, 0)
  let x = v(2, 0, 0)
  let y = v(0, 2, 0)
  revolve(
    "donut",
    [
      ("top", Arc(p, x, y, @math.PI)),
      ("bottom", Arc(p, x.scale(-1), y.scale(-1), @math.PI)),
    ],
    360,
  )
}

///|
test "torus section by axial plane, oblique plane and a transverse drill" {
  let ring = donut()
  for angle in [0.0, 27] {
    let tool = block("tool", 24, 24, 12).transform(
      @solid.ry(angle).then(@solid.translation(v(-12, -12, 0))),
    )
    let cut = ring.combine(tool, Cut).body()
    cut.validate()
    close(cut.properties().volume_mm3, 24 * @math.PI * @math.PI)
    ignore(cut.mesh(density=24))
  }
  let drill = frustum("drill", 0.7, 0.7, 8).transform(
    @solid.translation(v(6, 0, -4)),
  )
  let (rest, plug) = ring.split(drill)
  // Integrate vertical chords over the drill disk in polar coordinates.
  let mut removed = 0.0
  for i in 0..<64 {
    let a = (i.to_double() + 0.5) * @math.PI / 32
    for (u, w) in gl8 {
      let r = 0.7 * u
      let delta = (36.0 + 12 * r * @math.cos(a) + r * r).sqrt() - 6
      removed += 2.0 *
        (4.0 - delta * delta).sqrt() *
        r *
        0.7 *
        w *
        @math.PI /
        32
    }
  }
  close(plug.body().properties().volume_mm3, removed)
  rest.body().validate()
  plug.body().validate()
  close(
    rest.body().properties().volume_mm3 + plug.body().properties().volume_mm3,
    48 * @math.PI * @math.PI,
  )
  ignore(rest.body().mesh(density=24))
}

///|
test "a cubic wall remains a cubic support after a transverse bore" {
  let a = v(0, 0, 0)
  let b = v(12, 0, 0)
  let c = v(12, 10, 0)
  let d = v(0, 10, 0)
  let curve = Curve::Bezier(c, v(8, 14, 0), v(4, 12, 0), d)
  let stock = prism(
    "spline",
    [("x", Line(a, b)), ("y", Line(b, c)), ("c", curve), ("l", Line(d, a))],
    10,
  )
  let drill = frustum("drill", 2, 2, 24).transform(
    @solid.translation(v(6, -5, 5)).then(@solid.rx(-90)),
  )
  let (rest, plug) = stock.split(drill)
  // The cubic has linear x. Its mean y over the centred radius-2
  // disk is 12.25 minus E[(x-6)²]/16, where the second moment is 1.
  close(plug.body().properties().volume_mm3, 48.75 * @math.PI)
  rest.body().validate()
  plug.body().validate()
  close(
    rest.body().properties().volume_mm3 + plug.body().properties().volume_mm3,
    stock.body().properties().volume_mm3,
  )
  ignore(rest.body().mesh(density=32))
  ignore(plug.body().mesh(density=32))
}

///|
test "an edge breakout and a later cut through a fitted intersection" {
  let stock = block("block", 20, 20, 20)
  let tool = bar("edge", 3, 15, 1)
  let (kept, plug) = stock.split(tool)
  kept.body().validate()
  plug.body().validate()
  close(
    kept.body().properties().volume_mm3 + plug.body().properties().volume_mm3,
    8000,
  )
  ignore(kept.body().mesh())
  ignore(plug.body().mesh())
  let drilled = stock
    .combine(bar("axis", 2, 0, 10), Cut)
    .combine(bar("cross", 2.5, 90, 10), Cut)
  let knife = block("knife", 30, 24, 14).transform(
    @solid.translation(v(-2, -2, -2)),
  )
  let (upper, lower) = drilled.split(knife)
  for part in [upper, lower] {
    let body = part.body()
    body.validate()
    ignore(body.mesh())
  }
  close(
    upper.body().properties().volume_mm3 + lower.body().properties().volume_mm3,
    drilled.body().properties().volume_mm3,
  )
}

///|
test "off-axis sphere bore, skew equal diameters and skew conical bodies" {
  let sphere = ball("sphere", v(10, 10, 10), 5)
  let cone = frustum("cone", 2, 3, 15).transform(
    @solid.translation(v(10, 10, 2)),
  )
  let tilt = frustum("tilt", 1, 1.5, 18).transform(
    @solid.translation(v(1, 10, 10)).then(@solid.ry(87)),
  )
  for
    (a, b) in [
      (sphere, bar("wall", 2, 23, 11)),
      (bar("x", 2, 0, 10), bar("y", 2, 73, 11)),
      (cone, tilt),
    ] {
    let (cut, common) = a.split(b)
    cut.body().validate()
    common.body().validate()
    close(
      cut.body().properties().volume_mm3 + common.body().properties().volume_mm3,
      a.body().properties().volume_mm3,
    )
    ignore(common.body().mesh(density=24))
  }
}

///|
test "parameter sweep checks transverse intersections against independent slices" {
  let a = bar("a", 2, 0, 10)
  for r in [1.2, 1.9, 2.01, 2.8] {
    for offset in [0.0, 0.25, 1.15, 2.7] {
      // A section normal to the common perpendicular is a parallelogram.
      // Map both end singularities to stationary endpoints.
      let low = (-2.0).max(offset - r)
      let high = 2.0.min(offset + r)
      let mut integral = 0.0
      for i in 0..<1024 {
        let t = (i.to_double() + 0.5) * @math.PI / 1024
        let y = low + (high - low) * (1 - @math.cos(t)) / 2
        let z = y - offset
        integral += 2.0 *
          (high - low) *
          @math.sin(t) *
          ((4.0 - y * y) * (r * r - z * z)).sqrt() *
          @math.PI /
          1024
      }
      for angle in [43.0, 67, 90] {
        let b = bar("b", r, angle, 10 + offset)
        let common = a.combine(b, Common).body()
        close(
          common.properties().volume_mm3,
          integral / @math.sin(angle * @math.PI / 180),
        )
      }
    }
  }
}

///|
test "disjoint curved solids remain independent and singular contacts are explicit" {
  let sphere = ball("one", v(0, 0, 0), 4)
  let other = ball("two", v(10, 0, 0), 4)
  let pair = sphere.combine(other, Join).body()
  assert_eq(pair.solids().length(), 2)
  close(pair.properties().volume_mm3, 512 * @math.PI / 3)
  for (x, reason) in [(8.0, "Tangent"), (0.0, "Coincident")] {
    let contact = ball("two", v(x, 0, 0), 4)
    assert_true(
      try {
        ignore(sphere.combine(contact, Join))
        false
      } catch {
        err => err.to_string().contains(reason)
      },
    )
  }
}

///|
test "cubic swept wall clips a transverse freeform roof in either order" {
  let b = @nurbs.bezier(2)
  let grid = [0.0, 5, 10].map(x => {
    [0.0, 5, 10].map(y => @nurbs.Pole::{
      point: v(x, y, 4 + x * y / 100),
      weight: 1,
    })
  })
  let stock = spline_pad("roof", @nurbs.surface(b, b, grid))
  let p = v(2, 2, 0)
  let q = v(8, 2, 0)
  let r = v(8, 6, 0)
  let s = v(2, 6, 0)
  let arc = Curve::Bezier(r, v(6, 9, 0), v(4, 7, 0), s)
  let tool = prism(
    "rib",
    [
      ("front", Line(p, q)),
      ("right", Line(q, r)),
      ("back", arc),
      ("left", Line(s, p)),
    ],
    10,
  ).transform(@solid.translation(v(0, 0, -2)))
  let (rest, plug) = stock.split(tool)
  let removed = plug.body().properties().volume_mm3
  close(removed, tool.combine(stock, Common).body().properties().volume_mm3)
  close(removed + rest.body().properties().volume_mm3, 425)
  for part in [rest, plug] {
    let body = part.body()
    body.validate()
    assert_eq(body.mesh().topology().boundary_edges, 0)
    let mut found = false
    for i, e in body.edges {
      if e.faces.any(k => body.faces[k].surface is Extrusion(_, _)) &&
        e.faces.any(k => body.faces[k].surface is Spline(_)) {
        found = true
        for j in 0..<=64 {
          assert_true(body.trim_sample(i, j.to_double() / 64).residual_mm < EPS)
        }
      }
    }
    assert_true(found)
  }
}

///|
fn three_quarters() -> @nurbs.Surface raise {
  // Sweep three rational quarter circles. A projection along the
  // middle normal cannot cover both end quarters.
  let knots = @nurbs.basis(2, [
    0,
    0,
    0,
    1.0 / 3,
    1.0 / 3,
    2.0 / 3,
    2.0 / 3,
    1,
    1,
    1,
  ])
  let arc = [(1.0, 0.0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1)]
  let ends = @nurbs.bezier(1)
  @nurbs.surface(
    knots,
    ends,
    arc.mapi((i, p) => {
      [0.0, 4].map(y => {
        point: v(p.0, y, p.1),
        weight: if i % 2 == 0 {
          1.0
        } else {
          0.5.sqrt()
        },
      })
    }),
  )
}

///|
fn two_bends(
  gap : Double,
  shear : Double,
  transpose : Bool,
  lift~ : Double = 0,
) -> (Domain, Domain) raise {
  let left = three_quarters()
  let right = @nurbs.surface(
    left.u,
    left.v,
    left.net.map(row => {
      row.map(p => {
        let q = p.point
        { ..p, point: v(-gap - q.x - shear * q.y, q.y + 1, q.z + lift), }
      })
    }),
  )
  fn support(s : @nurbs.Surface) -> Domain raise {
    let net = if transpose { s.transpose() } else { s }
    skin(net, spline_wire(net), true, ["bend"]).domain()
  }
  (support(left), support(right))
}

///|
test "two folded projections give both trimmed branches and clear the near miss" {
  // Diagonal separation exceeds the sum of radii although all
  // three projections of the bounding boxes overlap.
  for gap in [1.601, 1.599] {
    let (a, b) = two_bends(gap, 0, false, lift=1.2)
    for pair in [Pair::new(a, b), Pair::new(b, a)] {
      let cuts = pair.sections()
      if gap > 1.6 {
        assert_true(cuts.is_empty())
      } else {
        assert_eq(pair.events.length(), 4)
        assert_eq(cuts.length(), 2)
        let d2 = gap * gap + 1.44
        let t = (1.0 / d2 - 0.25).sqrt()
        for sign in [-1.0, 1] {
          let p = v(-gap / 2 + sign * 1.2 * t, 2.5, 0.6 + sign * gap * t)
          assert_true(cuts.any(c => near(c.at(0.5), p)))
        }
      }
    }
  }
  for gap in [1.2, 2.001] {
    let (a, b) = two_bends(gap, 0, false)
    for pair in [Pair::new(a, b), Pair::new(b, a)] {
      let cuts = pair.sections()
      if gap > 2 {
        assert_true(cuts.is_empty())
      } else {
        assert_eq(cuts.length(), 2)
        for side in [-0.8, 0.8] {
          assert_true(cuts.any(c => near(c.at(0.5), v(-0.6, 2.5, side))))
        }
        for c in cuts {
          let u = c.at(0).y
          let w = c.at(1).y
          assert_true((u.min(w) - 1).abs() < EPS && (u.max(w) - 4).abs() < EPS)
        }
      }
    }
  }
}

///|
test "folded transverse cells clip a crossing at their internal seam" {
  let (a, b) = two_bends(1.2, 0.15, true)
  for pair in [Pair::new(a, b), Pair::new(b, a)] {
    let cuts = pair.sections()
    assert_eq(cuts.length(), 2)
    let mut length = 0.0
    for c in cuts {
      length += (c.at(1).y - c.at(0).y).abs()
      for i in 0..<=16 {
        let p = c.at(i.to_double() / 16)
        let x = -(1.2 + 0.15 * (p.y - 1)) / 2
        assert_true(
          (p.x - x).abs() < EPS && (x * x + p.z * p.z - 1).abs() < EPS,
        )
      }
    }
    assert_true((length - 6).abs() < EPS, msg=length.to_string())
  }
}

///|
test "a folded spline yields both sections in either operand order" {
  let folded = three_quarters()
  let ends = @nurbs.bezier(1)
  let cutter = @nurbs.surface(
    ends,
    ends,
    [-1.0, 5].map(y => [-2.0, 2].map(z => { point: v(-0.6, y, z), weight: 1, })),
  )
  let a = skin(folded, spline_wire(folded), true, ["bend"]).domain()
  let b = skin(cutter, spline_wire(cutter), true, ["cutter"]).domain()
  for pair in [Pair::new(a, b), Pair::new(b, a)] {
    let cuts = pair.sections()
    assert_eq(cuts.length(), 2)
    for side in [-0.8, 0.8] {
      assert_true(cuts.any(c => near(c.at(0.5), v(-0.6, 2, side))))
    }
  }
}
