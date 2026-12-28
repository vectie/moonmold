///|
// In centred coordinates x=u-h, the opening is
// gain*x^m - (1+x²)(v-1/2-slope*x)². Tilt the centreline so the
// linear and constant terms in v change along the opening.
fn radical_roof(
  h : Double,
  gain : Double,
  slope : Double,
  m : Int32,
) -> @nurbs.Surface raise {
  let x = Poly([-h, 1])
  let center = Poly([0.5]).plus(x.scale(slope))
  let a = x.square().plus(Poly([1.0]))
  let b = center.times(a).scale(2)
  let mut p = Poly([gain])
  for _ in 0..<m {
    p = p.times(x)
  }
  let c = p.plus(a.times(center.square()).scale(-1))
  let n = m.max(4)
  fn pad(q : Poly) {
    Array::makei(n + 1, i => q.0.get(i).unwrap_or(0.0))
  }
  let rows = Net::from_power(Poly(pad(c) + pad(b) + pad(a.scale(-1))), n + 1).transpose()
  @nurbs.surface(
    @nurbs.bezier(n),
    @nurbs.bezier(2),
    rows.0.mapi((i, row) => {
      row.mapi((j, z) => {
        point: v(10 * i.to_double() / n.to_double(), 4 * j.to_double(), 4 + z),
        weight: 0.75,
      })
    }),
  )
}

///|
fn radical_area(length : Double, k : Double, m : Int32) -> Double {
  // Integrate the physical width in x=t² with composite Simpson.
  let dt = length.sqrt() / 2048
  let mut area = 0.0
  for i in 0..<=2048 {
    let t = dt * i.to_double()
    let w = if i == 0 || i == 2048 {
      1.0
    } else if i % 2 == 1 {
      4.0
    } else {
      2.0
    }
    area += w *
      320 *
      t *
      @math.pow(t, m.to_double()) *
      (k.abs() / (1 + t * t * t * t)).sqrt()
  }
  area * dt / 3
}

///|
test "nonrational opening keeps its tip through a knot and through a rotated solid" {
  for (h, k, m) in [(0.5, 0.25, 3), (0.625, -0.35, 3), (0.375, 0.5, 5)] {
    let roof = radical_roof(h, k, 0.125, m)
    let s = roof.refine(along_u=true, knot=h).refine(along_u=false, knot=0.375)
    let f = @solid.rx(27)
      .then(@solid.ry(-14))
      .then(@solid.translation(v(10, 7, 23)))
    let body = spline_pad("cap", s).transform(f).body()
    for sign in [1.0, -1] {
      let loops = body.section(f.z.scale(sign), sign * (4 + f.z.dot(f.origin)))
      assert_eq(loops.length(), 1)
      close(cut_area(loops), radical_area(if k > 0 { 1 - h } else { h }, k, m))
      let rims = loops[0].edges.filter(e => e.sources.contains("cap/top"))
      assert_eq(rims.length(), 1)
      let t = f.inverse().point(rims[0].curve.at(0.5))
      close(t.x, h * 10)
      close(t.y, 4)
    }
  }
}

///|
test "nonrational seam cuts both sheets and verifies every returned chart" {
  let roof = radical_roof(0.375, 0.5, 0.125, 3)
  let plane = @nurbs.surface(
    roof.u,
    roof.v,
    roof.net.map(row => {
      row.map(p => { ..p, point: v(p.point.x, p.point.y, 4), })
    }),
  )
  for (a, b) in [(roof, plane), (plane.transpose(), roof)] {
    let split = Sheet::Net(a).divide(Net(b))
    guard split.seams is [seam] else { fail("Expected one branch") }
    assert_eq(split.first.length(), 2)
    assert_eq(split.second.length(), 2)
    assert_true(seam.edge.matches_pcurve(a, seam.first))
    assert_true(seam.edge.matches_pcurve(b, seam.second))
    let flat = if a == roof { split.second } else { split.first }
    close(flat[0].area_mm2 + flat[1].area_mm2, 80)
    close(flat[0].area_mm2.min(flat[1].area_mm2), radical_area(0.625, 0.5, 3))
    for i in 0..<=80 {
      let q = seam.edge.at(i.to_double() / 80)
      let x = q.x / 10 - 0.375
      let y = q.y / 8 - 0.5 - 0.125 * x
      close(q.z, 4)
      close(y * y * (1 + x * x), 0.5 * x * x * x)
    }
  }
}

///|
test "high-order recognition rejects a changed tip and an extra discriminant root" {
  let roof = radical_roof(0.5, 0.25, 0.125, 3)
  let gap = @nurbs.surface(
    roof.u,
    roof.v,
    roof.net.map(row => row.map(p => { ..p, point: v(0, 0, p.point.z - 4), })),
  )
  guard quadratic_gap(gap) is Some(g) else { fail("Missing gap") }
  assert_true(g.cusp() is Some(_))
  assert_true(
    QuadraticGap::{ ..g, c: g.c.plus(Poly([1.0e-6])), }.cusp() is None,
  )
  let x = Poly([-0.25, 1])
  let p = x.square().times(x).times(Poly([-0.75, 1]))
  let other = QuadraticGap::{
    a: Poly([1]),
    b: Poly([-0.5]),
    c: p.plus(Poly([0.25])),
    min_weight: 1,
    positive: true,
  }
  assert_true(other.cusp() is None)
}

///|
test "both arms can leave through transverse walls before the end of the chart" {
  let x = 0.375
  let k = 0.25 * (1 + x * x) / (x * x * x)
  let roof = radical_roof(0.5, k, 0, 3)
  let body = spline_pad("cap", roof).body()
  let loops = body.section(v(0, 0, 1), 4)
  assert_eq(loops.length(), 1)
  close(cut_area(loops), radical_area(x, k, 3) + 80 * (0.5 - x))
}

///|
test "stationary arms that cross a second time invalidate the trim" {
  let tip = v(0.2, 0.2, 0)
  let tangent = v(0.3, 0.25, 0)
  fn edge(points : Array[Vec]) -> @nurbs.Curve raise {
    @nurbs.curve(
      @nurbs.bezier(points.length() - 1),
      points.map(p => { point: p, weight: 1.0, }),
    )
  }
  let end = v(0.8, 0.48, 0)
  let a = edge([tip, tip, tangent, v(0.5, 0.37, 0), end])
  for (height, crosses) in [(0.46, false), (0.52, true)] {
    // For height 0.52 the signed separation is proportional
    // to t³ (4(1-t) - t), changing sign at t=0.8.
    let other = v(0.8, height, 0)
    let b = edge([other, v(0.5, 0.33, 0), tangent, tip, tip])
    let loop_ = SheetLoop::{
      name: "return",
      outer: true,
      edges: [a, edge([end, other]), b],
    }
    assert_eq((Some(loop_.check()) catch { _ => None }) is None, crosses)
  }
}
