///|
fn line(a : @solid.Vec, b : @solid.Vec) -> @nurbs.Curve raise {
  @nurbs.curve(@nurbs.bezier(1), [
    { point: a, weight: 1, },
    { point: b, weight: 1, },
  ])
}

///|
test "loft interpolates complete dissimilar rational curves with C2 interior" {
  let a = line(@solid.v(0, 0, 0), @solid.v(0, 1, 0))
  let b = @nurbs.curve(@nurbs.bezier(2), [
    { point: @solid.v(1, 0, 1), weight: 1, },
    { point: @solid.v(1, 0.4, 2), weight: 0.8, },
    { point: @solid.v(1, 1, 1), weight: 1, },
  ])
  let c = line(@solid.v(4, 0, 0), @solid.v(4, 1, 0)).insert(0.6)
  let ts = [0.0, 0.3, 1]
  let curves = [a, b, c]
  let s = @nurbs.loft(ts, curves)
  for i, t in ts {
    for v in [0.0, 0.11, 0.6, 0.8, 1] {
      assert_true(
        s.at(t, v).point.sub(curves[i].at(v).point).length() < 1.0e-10,
      )
    }
  }
  assert_true(
    s.at(0.3 - 1.0e-9, 0.4).duu.sub(s.at(0.3, 0.4).duu).length() < 1.0e-5,
  )
}

///|
test "Gordon surface keeps all guide and section shapes between crossings" {
  let ts = [0.0, 0.5, 1]
  fn arch(x : Double, along : Bool) -> @nurbs.Curve raise {
    @nurbs.spline(
      [0, 0.25, 0.5, 1],
      [0.0, 0.25, 0.5, 1].map(t => {
        let (u, y) = if along { (t, x) } else { (x, t) }
        @solid.v(u, y, u * y + (if t == 0.25 { 0.17 + x } else { 0.0 }))
      }),
    )
  }
  let a = ts.map(t => arch(t, false))
  let b = ts.map(t => arch(t, true))
  let s = @nurbs.network(ts, a, ts, b)
  for i, t in ts {
    for x in [0.0, 0.13, 0.28, 0.69, 1] {
      assert_true(s.at(t, x).point.sub(a[i].at(x).point).length() < 1.0e-9)
      assert_true(s.at(x, t).point.sub(b[i].at(x).point).length() < 1.0e-9)
    }
  }
  for order in 0..<=2 {
    let next = s.match_seam(s, order)
    for t in [0.0, 0.24, 0.7, 1] {
      let p = s.at(1, t)
      let q = next.at(0, t)
      assert_true(p.point.sub(q.point).length() < 1.0e-10)
      if order >= 1 {
        assert_true(p.du.sub(q.du).length() < 1.0e-9)
      }
      if order == 2 {
        assert_true(p.duu.sub(q.duu).length() < 1.0e-8)
      }
      assert_true(next.at(1, t).point.sub(p.point).length() < 1.0e-10)
    }
  }
  assert_true(
    (Some(@nurbs.network(ts, a, ts, b.rev())) catch { _ => None }) is None,
  )
}
