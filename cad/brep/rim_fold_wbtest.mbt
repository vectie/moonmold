///|
fn crest_surface() -> @nurbs.Surface raise {
  @nurbs.surface(
    @nurbs.bezier(2),
    @nurbs.bezier(2),
    [0.0, 5, 10].map(x => {
      [0.0, 4, 8].map(y => {
        let z = 2.0 +
          (if x == 5 { 0.5 } else { 0.0 }) +
          (if y == 4 { 2.0 } else { 0.0 })
        { point: v(x, y, z), weight: 1, }
      })
    }),
  )
}

///|
fn rim_fold_at(h : Double) -> Body raise {
  let s = crest_surface()
  let ps = [
    v(0, 0, 0),
    v(1, 0, 0),
    v(1, 1, 0),
    v(0.7, 1, 0),
    v(0.7, h, 0),
    v(0.3, h, 0),
    v(0.3, 1, 0),
    v(0, 1, 0),
  ]
  let edges = ps.mapi((i, p) => {
    @nurbs.curve(@nurbs.bezier(1), [
      { point: p, weight: 1, },
      { point: ps[(i + 1) % ps.length()], weight: 1, },
    ])
  })
  let face = Sheet::Bound(Net(s), [{ name: "notch", outer: true, edges, }])
  construct("notched", SheetSkin(face, -0.1, 0.001)).body()
}

///|
test "a rim owns the middle of a coincident fold exactly once" {
  for h in [0.5, 0.51, 0.49] {
    let part = rim_fold_at(h)
    let screen = block("screen", 1, 1, 5)
      .transform(@solid.translation(v(4, -2, 0)))
      .body()
    for sign in [-1.0, 1] {
      let spans = visibility([part, screen], v(0, sign, 0))
      let stops = []
      for s in spans {
        if s.body != 0 {
          continue
        }
        let a = s.curve.at(s.start)
        let b = s.curve.at(s.end)
        let p = s.curve.at((s.start + s.end) / 2)
        if (p.y - 4).abs() < EPS &&
          (p.z - (3 + p.x * (10 - p.x) / 100)).abs() < EPS &&
          (a.x - b.x).abs() > 0.0001 {
          stops.push((a.x.min(b.x), a.x.max(b.x), s.hidden, s.edge is Some(_)))
        }
      }
      stops.sort_by((a, b) => a.0.compare(b.0))
      let expected = if h < 0.5 {
        [(0.0, 3.0, false, false), (7.0, 10.0, false, false)]
      } else if h > 0.5 {
        if sign < 0 {
          [(0.0, 4.0, false, false), (4, 5, true, false), (5, 10, false, false)]
        } else {
          [(0.0, 10.0, false, false)]
        }
      } else if sign < 0 {
        [
          (0.0, 3.0, false, false),
          (3, 4, false, true),
          (4, 5, true, true),
          (5, 7, false, true),
          (7, 10, false, false),
        ]
      } else {
        [(0.0, 3.0, false, false), (3, 7, false, true), (7, 10, false, false)]
      }
      assert_eq(stops.length(), expected.length())
      for i, (x, y, hidden, edge) in expected {
        close(stops[i].0, x)
        close(stops[i].1, y)
        assert_eq(stops[i].2, hidden)
        assert_eq(stops[i].3, edge)
      }
    }
  }
}

///|
test "a suppressed seam along a crest leaves a single silhouette" {
  let s = crest_surface()
  let patches = spline_pad("roof", s).body().patches()
  let top = patches.remove(1)
  let points = [s.at(0, 0.5).point, s.at(1, 0.5).point]
  for patch in patches {
    let rim = []
    for c in patch.loops[0] {
      rim.append(split_curve_at(c, points))
    }
    patch.loops[0] = rim
  }
  for lo in [0.0, 0.5] {
    patches.push({ ..top, loops: [spline_wire(s.trim(0, 1, lo, lo + 0.5))], })
  }
  let roof = stitch(patches)
  for eye in [v(0, -1, 0), v(0, 1, 0)] {
    let spans = visibility([roof], eye)
    let crests = spans.filter(p => p.curve.at((p.start + p.end) / 2).z > 3.2)
    guard crests is [ridge] else { fail("Expected exactly one full crest") }
    assert_true(ridge.face is Some(_), msg="expected a fold")
    assert_false(ridge.hidden, msg="crest hidden")
    close(
      (ridge.curve.at(ridge.end).x - ridge.curve.at(ridge.start).x).abs(),
      10,
    )
  }
}
