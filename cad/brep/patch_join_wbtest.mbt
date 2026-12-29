///|
// In the local radial frame, x = 9.5 + (z-4)^2/8.
// The window has no intersection with any exterior rim.
fn window_tool(a : Double, b : Double, left : Double) -> Sheet raise {
  let radial = [11.5, 7.5, 11.5]
  Net(
    @nurbs.surface(
      @nurbs.bezier(2),
      @nurbs.bezier(1),
      radial.mapi((i, x) => {
        [left, 4.0].map(y => {
          point: v(a * x - b * y, b * x + a * y, 4 * i.to_double()),
          weight: 1,
        })
      }),
    ),
  )
}

///|
fn check_patch_edges(d : SheetDivision, n : Int32) -> Unit raise {
  assert_eq(d.seams.length(), n)
  for e in d.seams {
    for i in 0..<=128 {
      let t = i.to_double() / 128
      let p = e.edge.at(t)
      for (second, uv) in [(false, e.first), (true, e.second)] {
        let q = uv.at(t).point
        let s = d.support(second)
        let x = if (if second { d.right } else { d.left }).original.axis == 0 {
          q.x
        } else {
          q.x - q.x.floor()
        }
        assert_true(s.at(x, q.y).point.sub(p).length() < EPS)
      }
    }
  }
}

///|
test "a closed window reverses in both tool coordinates and survives a seam crossing" {
  let (tube, _) = wrapped_cut(0)
  for (a, b) in [(0.8, 0.6), (0.96, 0.28), (1.0, 0.0)] {
    let tool = window_tool(a, b, -4)
    let d = tube.divide(tool)
    check_patch_edges(d, 2)
    for (parts, area) in [(d.first, 19.931858), (d.second, 20.280990)] {
      assert_eq(parts.length(), 2)
      assert_true(parts.any(p => p.loops.length() == 2))
      assert_true(parts.any(p => (p.area_mm2 - area).abs() < 2.0e-6))
    }
    if a == 0.8 {
      let piece = Sheet::Divide(tube, tool, false, d.first[0].key)
      let body = construct("window", SheetSkin(piece, 0.25, 0.001)).body()
      body.validate()
    }
  }
}

///|
test "a returning cut ends twice on the same tool rim and imprints only the sleeve" {
  let (tube, _) = wrapped_cut(0)
  let tool = window_tool(0.8, 0.6, 0.7)
  let d = tool.divide(tube)
  check_patch_edges(d, 1)
  assert_eq(d.imprints(true), [0])
  assert_eq(d.imprints(false), [])
  assert_eq(d.first.length(), 2)
  assert_true(d.first.any(p => (p.area_mm2 - 7.253592).abs() < 2.0e-6))
  let path = d.seams[0].first
  assert_true(
    path.at(0).point.y.abs() < 1.0e-10 && path.at(1).point.y.abs() < 1.0e-10,
  )
  assert_true(path.at(0.5).point.y > 0.5)
}

///|
fn transverse_pipe(y : Double, z : Double) -> Sheet raise {
  let rail = @nurbs.spline([0, 1], [v(-14, y, 4 + z), v(14, y, 4 + z)])
  Turn(rail, v(0, 0, 4), v(1, 0, 0), 360)
}

///|
test "two periodic surfaces close on different turns of the two covers" {
  let (tube, _) = wrapped_cut(0)
  for (y, z) in [(1.2, 1.6), (2.0, 0.0), (3.0, 0.0)] {
    let pipe = transverse_pipe(y, z)
    let d = tube.divide(pipe)
    check_patch_edges(d, 4)
    assert_eq(d.first.length(), 3)
    assert_eq(d.second.length(), 3)
    let hole = if y == 3 { 28.603688 } else { 12.630165 }
    let middle = if y == 3 { 368.360032 } else { 248.794967 }
    assert_eq(
      d.first.filter(p => (p.area_mm2 - hole).abs() < 2.0e-6).length(),
      2,
    )
    assert_true(d.first.any(p => p.loops.length() == 3))
    assert_true(d.second.any(p => (p.area_mm2 - middle).abs() < 2.0e-6))
    if y == 1.2 {
      let reverse = pipe.divide(tube)
      check_patch_edges(reverse, 4)
      assert_true(reverse.first.any(p => (p.area_mm2 - middle).abs() < 2.0e-6))
    }
  }
}

///|
test "inserting knots where a closed window turns preserves both pieces" {
  let (tube, _) = wrapped_cut(0)
  guard window_tool(0.8, 0.6, -4) is Net(tool) else { fail("Expected net") }
  let first = tool.refine(along_u=true, knot=0.25)
  let both = first.refine(along_u=true, knot=0.75)
  let side = tool.refine(along_u=false, knot=0.5 + 9.75.sqrt() / 8)
  for net in [first, both, side] {
    let d = tube.divide(Net(net))
    check_patch_edges(d, 2)
    for (parts, area) in [(d.first, 19.931858), (d.second, 20.280990)] {
      assert_eq(parts.length(), 2)
      assert_true(parts.any(p => (p.area_mm2 - area).abs() < 2.0e-6))
    }
  }
}

///|
test "a turning station on a second pipe's seam is a single event" {
  let (tube, _) = wrapped_cut(0)
  let sleeve = tube
    .build()
    .refine(along_u=false, knot=0.25)
    .refine(along_u=false, knot=0.75)
  for (y, z) in [(2.0, 0.0), (1.2, 1.6)] {
    let pipe = transverse_pipe(y, z)
    let d = Sheet::Net(sleeve).divide(pipe)
    check_patch_edges(d, 4)
    assert_eq(d.first.length(), 3)
    assert_eq(d.second.length(), 3)
    assert_eq(
      d.first.filter(p => (p.area_mm2 - 12.630165).abs() < 2.0e-6).length(),
      2,
    )
    assert_true(d.second.any(p => (p.area_mm2 - 248.794967).abs() < 2.0e-6))
  }
}

///|
test "a width knot at fourth order contact preserves both window selections" {
  let (tube, _) = wrapped_cut(0)
  let cutter = @nurbs.surface(
    @nurbs.bezier(4),
    @nurbs.bezier(1),
    [17.5, 1.5, 17.5, 1.5, 17.5].mapi((i, x) => {
      [-4.0, 4].map(y => {
        point: v(0.8 * x - 0.6 * y, 0.6 * x + 0.8 * y, 2 * i.to_double()),
        weight: 1,
      })
    }),
  )
  let before = tube.divide(Net(cutter))
  let k = 9.75.sqrt() / 8
  let first = cutter.refine(along_u=false, knot=0.5 + k)
  let both = first.refine(along_u=false, knot=0.5 - k)
  for tool in [first, both] {
    let d = tube.divide(Net(tool))
    check_patch_edges(d, 2)
    for
      (pieces, old, area) in [
        (d.first, before.first, 22.190919),
        (d.second, before.second, 22.792587),
      ] {
      assert_eq(pieces.length(), 2)
      assert_true(pieces.any(p => (p.area_mm2 - area).abs() < 2.0e-6))
      assert_true(pieces.map(p => p.key) == old.map(p => p.key))
    }
  }
}

///|
test "tenth order window keeps both keys under speed changes and a radial move" {
  let (tube, _) = wrapped_cut(0)
  let r = 9.75.sqrt()
  let mut keys = None
  for (speed, shift) in [(1.0, 0.0), (2.0, 0.0), (0.5, 0.0), (1.0, 0.2)] {
    let net = @nurbs.surface(
      @nurbs.bezier(10),
      @nurbs.basis(1, [0, 0, 0.5 + r / 8, 1, 1]),
      Array::makei(11, i => {
        let x = if i % 2 == 0 { 521.5 } else { -502.5 }
        [-4.0, r, 4].map(y => {
          point: v(0.8 * x - 0.6 * y, 0.6 * x + 0.8 * y, 8 * i.to_double() / 10),
          weight: @math.pow(speed, i.to_double()),
        })
      }),
    )
    let tool = if shift == 0 {
      Sheet::Net(net)
    } else {
      Shift(Net(net), v(0.16, 0.12, 0))
    }
    let d = tube.divide(tool)
    check_patch_edges(d, 2)
    let pair = (d.first.map(p => p.key), d.second.map(p => p.key))
    if keys is Some(old) {
      assert_true(pair == old)
    }
    keys = Some(pair)
    let (a, b) = if shift == 0 {
      (23.965434, 25.229910)
    } else {
      (17.611149, 18.003682)
    }
    assert_true((d.first[0].area_mm2 - a).abs() < 2.0e-6)
    assert_true((d.second[0].area_mm2 - b).abs() < 2.0e-6)
  }
}

///|
// Splitting the alternating Bernstein polynomial at 1/2 leaves
// only its two outer controls off the x = 9.5 generator. The width
// knot and the repeated height knot now meet on the window.
test "a flat turn at four incident cells preserves the same two regions" {
  let (tube, _) = wrapped_cut(0)
  let r = 9.75.sqrt()
  for (m, area, cut) in [(12, 24.189009, 25.614232), (14, 24.352449, 25.916318)] {
    let amplitude = @math.pow(2, (m - 1).to_double())
    fn tool(split : Bool, width : Bool) -> Sheet raise {
      let u = if split {
        @nurbs.basis(
          m,
          Array::make(m + 1, 0.0) +
          Array::make(m, 0.5) +
          Array::make(m + 1, 1.0),
        )
      } else {
        @nurbs.bezier(m)
      }
      let w = if width {
        @nurbs.basis(1, [0, 0, 0.5 + r / 8, 1, 1])
      } else {
        @nurbs.bezier(1)
      }
      let ys = if width { [-4.0, r, 4] } else { [-4.0, 4] }
      let n = if split { 2 * m } else { m }
      Net(
        @nurbs.surface(
          u,
          w,
          Array::makei(n + 1, i => {
            let x = if split && i > 0 && i < n {
              9.5
            } else if i % 2 == 0 {
              9.5 + amplitude
            } else {
              9.5 - amplitude
            }
            ys.map(y => {
              point: v(
                0.8 * x - 0.6 * y,
                0.6 * x + 0.8 * y,
                8 * i.to_double() / n.to_double(),
              ),
              weight: 1,
            })
          }),
        ),
      )
    }
    let base = tube.divide(tool(false, false))
    for split in [false, true] {
      let d = tube.divide(tool(split, true))
      check_patch_edges(d, 2)
      for
        (regions, old, expected) in [
          (d.first, base.first, area),
          (d.second, base.second, cut),
        ] {
        assert_eq(regions.length(), 2)
        assert_true(regions.map(p => p.key) == old.map(p => p.key))
        assert_true((regions[0].area_mm2 - expected).abs() < 2.0e-6)
        for i, region in regions {
          assert_true((region.area_mm2 - old[i].area_mm2).abs() < 2.0e-6)
        }
      }
    }
  }
}
