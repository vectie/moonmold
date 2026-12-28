///|
// In x=u-h, w=v-1/2-x/8 the gap contains both x²w and w⁴.
// Neither parameter of the resulting surface is quadratic.
fn coupled_roof(h : Double, k : Double, skew : Double) -> @nurbs.Surface raise {
  let x = Poly([-h, 1])
  let y = Poly([-0.5]).plus(x.scale(-0.125))
  let a = Poly([1.0]).plus(x.square())
  let b = x.square().scale(0.125)
  let rows = [
    x
    .square()
    .times(x)
    .scale(k)
    .plus(b.times(y))
    .plus(a.times(y.square()).scale(-1))
    .plus(y.square().times(y).scale(skew))
    .plus(y.square().square().scale(-0.25)),
    b
    .plus(a.times(y).scale(-2))
    .plus(y.square().scale(3 * skew))
    .plus(y.square().times(y).scale(-1)),
    a.scale(-1).plus(y.scale(3 * skew)).plus(y.square().scale(-1.5)),
    Poly([skew]).plus(y.scale(-1)),
    Poly([-0.25]),
  ]
  let coeff = []
  for r in rows {
    coeff.append(r.0)
    coeff.append(Array::make(5 - r.0.length(), 0.0))
  }
  let net = Net::from_power(Poly(coeff), 5).transpose()
  @nurbs.surface(
    @nurbs.bezier(4),
    @nurbs.bezier(4),
    net.0.mapi((i, row) => {
      row.mapi((j, z) => {
        point: v(10 * i.to_double() / 4, 2 * j.to_double(), 4 + z),
        weight: 0.75,
      })
    }),
  )
}

///|
fn coupled_value(x : Double, w : Double, k : Double, skew : Double) -> Double {
  k * x * x * x +
  0.125 * x * x * w -
  w * w * (1 + x * x - skew * w + 0.25 * w * w)
}

///|
test "shifted and tilted biquartic cusps retain the full section on both normal directions" {
  for (h, k, skew) in [(0.375, 0.375, 0.25), (0.625, -0.5, -0.375)] {
    let net = coupled_roof(h, k, skew)
      .refine(along_u=true, knot=h)
      .refine(along_u=false, knot=0.625)
    let gap = @nurbs.surface(
      net.u,
      net.v,
      net.net.map(row => row.map(p => { ..p, point: v(0, 0, p.point.z - 4), })),
    )
    guard coupled_cusp(gap) is Some(c) else { fail("Missed biquartic cusp") }
    close(c.tip.x, h)
    close(c.tip.y, 0.5)
    close(c.tip.z, 0.125)
    let frame = @solid.ry(23).then(@solid.translation(v(3, -2, 11)))
    let body = spline_pad("coupled", net).transform(frame).body()
    for sign in [1.0, -1] {
      let loops = body.section(
        frame.z.scale(sign),
        sign * (4 + frame.z.dot(frame.origin)),
      )
      guard loops is [loop_] &&
        loop_.edges.filter(e => e.sources.contains("coupled/top")) is [edge] else {
        fail("Expected one edge through the tip")
      }
      for i in 0..<=64 {
        let p = frame.inverse().point(edge.curve.at(i.to_double() / 64))
        let x = p.x / 10 - h
        let w = p.y / 8 - 0.5 - 0.125 * x
        close(coupled_value(x, w, k, skew), 0)
        close(p.z, 4)
        if i == 32 {
          close(x, 0)
        }
      }
    }
  }
}

///|
test "both arms hit separate walls and keep the same selected flat region after exchanging axes" {
  let roof = coupled_roof(0.5, 4.25, 0.25)
  let plane = @nurbs.surface(
    roof.u,
    roof.v,
    roof.net.map(row => {
      row.map(p => { ..p, point: v(p.point.x, p.point.y, 4), })
    }),
  )
  let split = Sheet::Net(plane.transpose()).divide(Net(roof))
  guard split.seams is [seam] else { fail("Lost seam") }
  assert_eq(split.first.length(), 2)
  assert_eq(split.second.length(), 2)
  assert_true(seam.edge.matches_pcurve(plane.transpose(), seam.first))
  assert_true(seam.edge.matches_pcurve(roof, seam.second))
  close((seam.edge.at(0).y - seam.edge.at(1).y).abs(), 8)
  let body = spline_pad("coupled", roof).body()
  let loops = body.section(v(0, 0, 1), 4)
  close(cut_area(loops), split.first[0].area_mm2.min(split.first[1].area_mm2))
}

///|
test "a third branch and a local edit beyond an inserted knot are not a single cusp" {
  for skew in [0.25, 4.0] {
    let net = coupled_roof(0.5, 0.25, skew).refine(along_u=true, knot=0.75)
    let rows = net.net.map(row => {
      row.map(p => { ..p, point: v(0, 0, p.point.z - 4), })
    })
    let gap = @nurbs.surface(net.u, net.v, rows)
    assert_eq(coupled_cusp(gap) is Some(_), skew < 1)
    let i = rows.length() - 1
    let pole = rows[i][1]
    rows[i][1] = { ..pole, point: pole.point.add(v(0, 0, 1.0e-6)), }
    assert_true(coupled_cusp(@nurbs.surface(net.u, net.v, rows)) is None)
  }
}
