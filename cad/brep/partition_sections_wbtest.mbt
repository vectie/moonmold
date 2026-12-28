///|
// All four sides are straight. The interior changes in all three
// coordinates, and a weight change cannot be seen on the boundary.
fn hidden_parent(
  weight : Double,
  displacement : Double,
) -> @nurbs.Surface raise {
  let basis = @nurbs.bezier(3)
  let h = [0.0, 1, -1, 0]
  @nurbs.surface(
    basis,
    basis,
    h.mapi((i, x) => {
      h.mapi((j, y) => {
        let d = x * y
        let p = v(
          3 * i.to_double() + 0.13 * d,
          4 * j.to_double() - 0.08 * d,
          d * displacement,
        )
        { point: p, weight: 1 + weight * d, }
      })
    }),
  )
}

///|
// Exact restrictions to a pair of curvilinear strips and then two
// different cross cuts. Each tile is stored in its own local square.
fn hidden_tiles(
  s : @nurbs.Surface,
  p : Double,
  h : Double,
  across : Double,
) -> Array[SheetTile] raise {
  let tiles = []
  let left = [0.0, 0, 0]
  let right = [1.0, 1, 1]
  let split = [p, p + h / 2, p]
  for rows in [[left, split], [split, right]] {
    let map = @nurbs.surface(
      @nurbs.bezier(1),
      @nurbs.bezier(2),
      rows.map(row => {
        row.mapi((j, x) => { point: v(x, j.to_double() / 2, 0), weight: 1.0, })
      }),
    )
    let (lo, hi) = lift_chart(s, map).split(across)
    for child in [lo, hi] {
      let owner = tiles.length()
      let support = if owner % 2 == 0 {
        child.oriented(V0, true, true)
      } else {
        child.oriented(U1, true, true)
      }
      tiles.push({ owner, support, })
    }
  }
  tiles.rev()
}

///|
test "recover a non-ruled parent from restricted sections, including rational interiors" {
  let s = hidden_parent(0, 0.45)
  let rim = [
    s.transpose().iso(0),
    s.iso(1),
    reversed_uv(s.transpose().iso(1)),
    reversed_uv(s.iso(0)),
  ]
  for weight in [0.0, 0.12] {
    let net = hidden_parent(weight, 0.45)
    let a = hidden_tiles(net, 0.35, 0.29, 0.31)
    let b = hidden_tiles(net, 0.51, -0.53, 0.67)
    assert_true(partition_support(a, b, rim, rim))
    assert_true(partition_support(b, a, rim, rim))
  }
}

///|
test "an equal perimeter cannot hide an interior or weight change" {
  let s = hidden_parent(0, 0.45)
  let rim = [
    s.transpose().iso(0),
    s.iso(1),
    reversed_uv(s.transpose().iso(1)),
    reversed_uv(s.iso(0)),
  ]
  let a = hidden_tiles(s, 0.35, 0.29, 0.31)
  for t in [hidden_parent(0, 0.43), hidden_parent(0.08, 0.45)] {
    let b = hidden_tiles(t, 0.51, -0.53, 0.67)
    assert_false(partition_support(a, b, rim, rim))
  }
}

///|
// The end normals and the midpoint have no common open hemisphere.
// Points v and 1-v project to the same XY location. With the alternative
// height profile they also coincide in space at v=1/4 and v=3/4.
fn returning_panel(crossing : Bool) -> @nurbs.Surface raise {
  let y = [0.0, 9, 9, 0]
  let z = if crossing {
    [3.0, -13.0 / 3, 13.0 / 3, -3]
  } else {
    [3.0, 4, -4, -3]
  }
  let h = [0.0, 1, 1, 0]
  let b = @nurbs.bezier(3)
  @nurbs.surface(
    b,
    b,
    h.mapi((i, a) => {
      h.mapi((j, c) => {
        point: v(3 * i.to_double(), y[j], z[j] + 0.35 * a * c),
        weight: 1,
      })
    }),
  )
}

///|
test "a returning sheet distinguishes the two branches but refuses self contact" {
  for crossing in [false, true] {
    let s = returning_panel(crossing)
    let lo = s.at(0.4, 0.25).point
    let hi = s.at(0.4, 0.75).point
    assert_eq(near(lo, hi), crossing)
    assert_false(injective_projection(s, s.at(0.5, 0.5).normal()))
    assert_eq(partition_regular(s, s.at(0.5, 0.5).normal()), !crossing)
    let rim = [
      s.transpose().iso(0),
      s.iso(1),
      reversed_uv(s.transpose().iso(1)),
      reversed_uv(s.iso(0)),
    ]
    let a = hidden_tiles(s, 0.35, 0.29, 0.31)
    let b = hidden_tiles(s, 0.51, -0.53, 0.67)
    assert_eq(partition_support(a, b, rim, rim), !crossing)
    assert_eq(partition_support(b, a, rim, rim), !crossing)
  }
}

///|
// The projection onto Y has unit speed. X=p+h*t(1-t) and
// Z=1/(1+t(1-t))+dz. The two curves belong to no common plane.
test "quartic rational dividers retain a narrow lens but ignore a projected crossing" {
  fn seam(p : Double, h : Double, dz : Double) -> Divider raise {
    let w = [1.0, 1.5, 1]
    let weights = bernstein_product(w, [1, 1, 1])
    let xs = bernstein_product([p, p + h / 2, p], w)
    let ys = bernstein_product([0, 0.5, 1], w)
    let path = @nurbs.curve(
      @nurbs.bezier(4),
      weights.mapi((i, weight) => {
        point: v(xs[i] / weight, ys[i] / weight, 1 / weight + dz),
        weight,
      }),
    )
    {
      curve: Rational(path, 0, 1),
      forward: 0,
      backward: 1,
      cuts: [],
      shared: [],
    }
  }
  for
    (p, dz, n) in [
      (0.5899, 0.0, 2),
      (0.59, 0, 1),
      (0.5901, 0, 0),
      (0.5899, 0.01, 0),
    ] {
    let a = seam(0.42, 0.48, 0)
    let b = seam(p, -0.2, dz)
    assert_true(aligned_divider_events(a, b))
    assert_eq(a.cuts.length(), n)
    assert_eq(b.cuts.length(), n)
    for i, t in a.cuts {
      assert_true(near(a.curve.at(t), b.curve.at(b.cuts[i])))
      assert_true(((t - 0.5).abs() - ((0.59 - p) / 0.68).sqrt()).abs() < EPS)
    }
  }
}

///|
// In a degree-four pair, the first two deviations from the chord
// contain almost no Z separation. A rounding error in Y should not
// dominate the third deviation or create a second event at tangency.
test "station selection is independent of nearly collinear leading poles" {
  fn seam(first : Bool) -> Divider raise {
    let u = [0.0, 0.25, 1.0 / 3, 0.25, 0.0]
    let z = [0.0, 0, 1.0e-8, 0.2, 0.0]
    let path = @nurbs.curve(
      @nurbs.bezier(4),
      u.mapi((i, x) => {
        let y = i.to_double() / 4 + (if i == 2 { 1.0e-12 } else { 0 })
        let p = v(if first { x } else { 0.125 + x / 2 }, y, z[i])
        { point: p, weight: 1.0, }
      }),
    )
    {
      curve: Rational(path, 0, 1),
      forward: 0,
      backward: 1,
      cuts: [],
      shared: [],
    }
  }
  for first in [true, false] {
    let a = seam(first)
    let b = seam(!first)
    assert_true(aligned_divider_events(a, b))
    assert_eq(a.cuts.length(), 1)
    assert_eq(b.cuts.length(), 1)
    assert_true((a.cuts[0] - 0.5).abs() < EPS)
    assert_true(near(a.curve.at(a.cuts[0]), b.curve.at(b.cuts[0])))
  }
}
