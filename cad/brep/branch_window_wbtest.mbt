///|
// Move a shorter planar cutter through the contact. The material
// of the untrimmed roof can flow around each free end of the cut.
test "cutting before, through and exactly up to a shared arc" {
  for ratio in [1.0, 0.8, 1.25] {
    let roof = merging_roof(5, ratio~)
    let plane = merging_roof(0, ratio~)
    for
      (lo, hi, regions, pieces, arms, touches) in [
        (0.05, 0.89, 1, 3, 4, 1),
        (0.2, 0.8, 1, 3, 4, 1),
        (0.18, 0.46, 1, 2, 2, 1),
        (0.35, 0.89, 1, 2, 2, 1),
        (0.34, 0.6, 1, 1, 0, 1),
        (0.0, 0.8, 2, 3, 4, 1),
        (0.0, 0.65, 2, 2, 2, 1),
        (0.3, 0.65, 1, 1, 0, 1),
        (0.3, 0.9, 1, 2, 2, 1),
        (0.15, 0.3, 1, 3, 2, 0),
        (0.65, 0.99, 1, 3, 2, 0),
      ] {
      let t = Sheet::Trim(Net(plane), lo, hi, 0, 1)
      let support = t.face().support
      let d = Sheet::Net(roof).divide(t)
      assert_eq(d.first.length(), regions)
      assert_eq(d.second.length(), pieces)
      assert_eq(d.seams.length(), arms)
      assert_eq(d.tangencies.length(), touches)
      close(d.second.fold(init=0.0, (a, f) => a + f.area_mm2), 80 * (hi - lo))
      for e in d.seams + d.tangencies {
        assert_true(e.edge.matches_pcurve(roof, e.first))
        assert_true(e.edge.matches_pcurve(support, e.second))
      }
      if d.tangencies is [arc] {
        close(arc.edge.at(0).x, 10 * lo.max(0.3))
        close(arc.edge.at(1).x, 10 * hi.min(0.65))
      }
    }
  }
}

///|
test "a piecewise change of parameter transfers every seam to both original supports" {
  let s = merging_roof(5)
  let p = merging_roof(0)
  let basis = @nurbs.basis(
    3,
    p.u.knots.map(t => {
      if t == 0.3 {
        0.18
      } else if t == 0.65 {
        0.86
      } else {
        t
      }
    }),
  )
  let b = @nurbs.surface(basis, p.v, p.net)
  let d = Sheet::Net(s).divide(Net(b))
  assert_eq(d.seams.length(), 4)
  guard d.tangencies is [arc] else { fail("Missing shared arc") }
  close(arc.first.at(0).point.x, 0.3)
  close(arc.first.at(1).point.x, 0.65)
  close(arc.second.at(0).point.x, 0.18)
  close(arc.second.at(1).point.x, 0.86)
  for e in d.seams + d.tangencies {
    assert_true(e.edge.matches_pcurve(s, e.first))
    assert_true(e.edge.matches_pcurve(b, e.second))
  }
}

///|
test "a simple internal knot cannot be moved without changing the projection" {
  let s = merging_roof(5).refine(along_u=true, knot=0.45)
  let p = merging_roof(0).refine(along_u=true, knot=0.45)
  let basis = @nurbs.basis(
    3,
    p.u.knots.map(t => if t == 0.45 { 0.55 } else { t }),
  )
  let b = @nurbs.surface(basis, p.v, p.net)
  assert_true(shared_chart(s, b, v(0, 0, 1)) is None)
}
