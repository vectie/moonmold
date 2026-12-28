///|
// X and Y advance at different speeds on each sheet. The added height
// on the second sheet has support on just three knot spans per axis.
fn hidden_pair(
  depth : Double,
  second~ : Bool = false,
) -> (@nurbs.Surface, @nurbs.Surface) raise {
  fn knots(c : Double) -> @nurbs.Basis raise {
    @nurbs.basis(2, [0, 0, 0, c - 0.03, c - 0.01, c + 0.01, c + 0.03, 1, 1, 1])
  }
  fn coordinates(b : @nurbs.Basis, speed : Double) -> Array[Double] {
    Array::makei(b.knots.length() - 3, i => {
      let u = b.knots[i + 1]
      let t = b.knots[i + 2]
      (1 - speed) * (u + t) / 2 + speed * u * t
    })
  }
  fn sheet(
    a : @nurbs.Basis,
    b : @nurbs.Basis,
    h : Double,
    k : Double,
  ) -> @nurbs.Surface raise {
    @nurbs.surface(
      a,
      b,
      coordinates(a, k).mapi((i, x) => {
        coordinates(b, -k).mapi((j, y) => {
          let z = 2.0 +
            x * y +
            (if h == 0 {
              0.0
            } else if (i == 3 || (second && i == 7)) && j == 3 {
              0.1 - h
            } else {
              0.1
            })
          { point: v(10 * x, 10 * y, z), weight: 1, }
        })
      }),
    )
  }
  let basis = @nurbs.bezier(2)
  let u = if second {
    @nurbs.basis(2, [
      0, 0, 0, 0.28, 0.30, 0.32, 0.34, 0.68, 0.70, 0.72, 0.74, 1, 1, 1,
    ])
  } else {
    knots(0.31)
  }
  (sheet(basis, basis, 0, 0.15), sheet(u, knots(0.41), depth, -0.08))
}

///|
test "independent charts retain a closed section between all subdivision probes" {
  let (a, b) = hidden_pair(0.2)
  for (p, q) in [(a, b), (b, a)] {
    let field = SectionField::new(p, Spline(q))
    let cuts = field.traces()
    assert_eq(cuts.length(), 2)
    for c in cuts {
      for i in 0..<=128 {
        let r = c.at(i.to_double() / 128)
        assert_true((r.z - 2 - r.x * r.y / 100).abs() < EPS)
        assert_true(transverse(b, v(0, 0, 1), r).0.abs() < EPS)
      }
    }
  }
}

///|
// In the central spans the active basis functions are 3/4-s² and
// 3/4-t². Integrate in t exactly, then substitute s = radius*sin(theta).
// Odd terms of the XY Jacobian vanish by symmetry.
fn pocket_integral(h : Double) -> (Double, Double) {
  let k = 0.1 / h
  let radius = (0.75 - k / 0.75).sqrt()
  let step = @math.PI / 192
  let mut area = 0.0
  let mut volume = 0.0
  for i in 0..<96 {
    let angle = (i.to_double() + 0.5) * step
    let s = radius * @math.sin(angle)
    let b = 0.75 - s * s
    let t = (0.75 - k / b).sqrt()
    let da = 4.0 *
      t *
      radius *
      @math.cos(angle) *
      step *
      0.04 *
      (1.08 - 0.16 * 0.31) *
      (0.92 + 0.16 * 0.41)
    area += da
    volume += da * 2 / 3 * h * b * t * t
  }
  (area, volume)
}

///|
test "independent chart pocket partitions both sheets and the cut follows its rim" {
  for h in [0.19, 0.2, 0.24] {
    let (a, b) = hidden_pair(h)
    let regions = sheet_regions(a, b)
    assert_eq(regions.length(), 2)
    let base = spline_pad("base", a)
    let top = spline_pad("top", b)
    let pocket = base.combine(top, Cut).body()
    pocket.validate()
    let (area, volume) = pocket_integral(h)
    let inner = regions[0].projected_area_mm2.min(regions[1].projected_area_mm2)
    assert_true((inner - area).abs() < 2.0e-9)
    assert_true((volume - pocket.properties().volume_mm3).abs() < 2.0e-11)
  }
}

///|
test "independent charts expose the loop through sheet inspection" {
  let (a, b) = hidden_pair(0.2)
  let sections = sheet_intersection(a, b)
  assert_eq(sections.curves.length(), 2)
  let (x, y) = hidden_pair(0.17)
  assert_eq(sheet_intersection(x, y).curves.length(), 0)
  let (p, q) = hidden_pair(8.0 / 45)
  let refused = try {
    ignore(sheet_intersection(p, q))
    false
  } catch {
    _ => true
  }
  assert_true(refused)
}

///|
test "independent regular section survives a tilted rational chart and swapped axes" {
  let (a, b) = hidden_pair(0.2)
  let frame = @solid.ry(67)
  fn tilt(s : @nurbs.Surface, k : Double) -> @nurbs.Surface raise {
    @nurbs.surface(
      s.u,
      s.v,
      s.net.mapi((i, row) => {
        row.mapi((j, p) => {
          point: frame.point(p.point),
          weight: (1 + k * i.to_double()) * (1 + k * j.to_double()),
        })
      }),
    )
  }
  let p = tilt(a, 0.23)
  let q = tilt(b, 0).transpose()
  for (x, y) in [(p, q), (q, p)] {
    let sections = sheet_intersection(x, y)
    assert_eq(sections.curves.length(), 2)
    for curve in sections.curves {
      for i in 0..<=64 {
        let r = @solid.ry(-67).point(curve.at(i.to_double() / 64))
        assert_true((r.z - 2 - r.x * r.y / 100).abs() < EPS)
        assert_true(transverse(b, v(0, 0, 1), r).0.abs() < EPS)
      }
    }
  }
}

///|
test "a straight independent section on the subdivision line has a single owner" {
  let (a, _) = hidden_pair(0.2)
  let net = a.net.mapi((i, row) => {
    row.mapi((j, p) => {
      let x = if i == 1 { 5.3 } else { p.point.x }
      let y = if j == 1 { 4.6 } else { p.point.y }
      @nurbs.Pole::{
        point: v(x, y, 2.0 + x * y / 100 + (x - 4.625) / 10),
        weight: 1.0,
      }
    })
  })
  let b = @nurbs.surface(a.u, a.v, net)
  for (p, q) in [(a, b), (b, a)] {
    let hit = sheet_intersection(p, q)
    assert_eq(hit.curves.length(), 1)
    let line = hit.curves[0]
    assert_true((line.at(0).x - 4.625).abs() < EPS)
    assert_true((line.at(1).x - 4.625).abs() < EPS)
    assert_true((line.at(0).y - line.at(1).y).abs() > 9.99999)
  }
}

///|
test "two pockets survive together and the overlap window selects only one" {
  let (a, b) = hidden_pair(0.2, second=true)
  let (left, right) = a.split(0.5)
  for (x, y) in [(a, b), (b, a)] {
    assert_eq(sheet_intersection(x, y).curves.length(), 4)
    assert_eq(sheet_regions(x, y).length(), 3)
  }
  for (p, q, on_left) in [(left, b, true), (b, right, false)] {
    let hit = sheet_intersection(p, q)
    assert_eq(hit.curves.length(), 2)
    assert_eq(hit.boundary_points.length(), 0)
    for c in hit.curves {
      assert_true((c.at(0.5).x < 5) == on_left)
    }
  }
}
