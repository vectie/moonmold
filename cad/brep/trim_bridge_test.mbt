///|
fn trim_join(
  edge : Int32,
  k : Int32,
  reverse~ : Bool = false,
) -> @brep.TrimJoin {
  {
    loop_name: "edge",
    edge,
    from_t: if reverse {
      1
    } else {
      0
    },
    to_t: if reverse {
      0
    } else {
      1
    },
    order: k,
    scale: 1,
  }
}

///|
// Two disjoint parent patches with independently trimmed edges.
// With zero crown both are in the plane z=3x/4.
fn trimmed_parent(
  right : Bool,
  crown~ : Double = 0,
  bow~ : Double = 0.7,
  weight~ : Double = 1,
  rational~ : Double = 1,
  refine~ : Bool = false,
) -> @brep.Sheet raise {
  let b = @nurbs.bezier(2)
  let grid = Array::makei(3, i => {
    Array::makei(3, j => {
      let u = i.to_double() / 2
      let v = j.to_double() / 2
      let x : Double = if right { 9 + 4 * u } else { 4 * u }
      let z = 0.75 * x +
        crown *
        (
          (if i == 2 { 1.0 } else { 0.0 }) +
          u * v +
          0.5 * (if j == 2 { 1.0 } else { 0.0 })
        )
      @nurbs.Pole::{
        point: @solid.v(x, 8 * v, z),
        weight: [1.0, rational, rational * rational][i],
      }
    })
  })
  let s = if refine {
    let rows = grid.map(ps => @nurbs.curve(b, ps).insert(0.37))
    @nurbs.surface(b, rows[0].basis, rows.map(c => c.poles))
  } else {
    @nurbs.surface(b, b, grid)
  }
  let rim = if right {
    polygon_uv("edge", true, [(0.25, 0), (1, 0), (1, 1), (0.25, 1)])
  } else {
    let w = polygon_uv("edge", true, [(0, 0), (0.5, 0), (0.5, 1), (0, 1)])
    let ps = w.edges[1].poles
    w.edges[1] = @nurbs.curve(b, [
      ps[0],
      { point: @solid.v(bow, 0.5, 0), weight, },
      ps[1],
    ])
    w
  }
  Bound(Net(s), [rim])
}

///|
test "a moved quadratic trim rebuilds a thick transition and leaves the far edge fixed" {
  let end = trimmed_parent(true)
  let k = trim_join(1, 2)
  let h = trim_join(3, 2, reverse=true)
  for bow in [0.7, 0.95, 0.38] {
    let recipe = @brep.Sheet::BlendTrims(trimmed_parent(false, bow~), k, end, h)
    let face = recipe.face()
    let left : Double = 2 + 4 * (bow - 0.5) / 3
    let area = (10.0 - left) * 8 * 1.25
    sheet_close(face.area_mm2, area)
    let s = face.support
    sheet_close(s.at(0, 0.5).point.x, 1 + 2 * bow)
    sheet_close(s.at(1, 0.5).point.x, 10)
    let body = @brep.construct("join", SheetSkin(recipe, -1.75, 0.001)).body()
    sheet_close(body.properties().volume_mm3, area * 1.75)
  }
}

///|
test "a rational trim crossing a knot preserves all six second-order conditions including twist" {
  let a = trimmed_parent(
    false,
    crown=0.8,
    weight=0.75,
    rational=1.2,
    refine=true,
  )
  let b = trimmed_parent(true, crown=-0.4)
  let start = { ..trim_join(1, 2), from_t: 0.1, to_t: 0.9, scale: 0.65, }
  let end = {
    ..trim_join(3, 2, reverse=true),
    from_t: 0.9,
    to_t: 0.1,
    scale: 0.85,
  }
  let recipe = @brep.Sheet::BlendTrims(a, start, b, end)
  let bridge = recipe.build()
  let parent = a.face()
  let edge = parent.loops[0].edges[1]
  assert_true(bridge.v.breaks().length() > 2)
  for i in 0..<=32 {
    let t = i.to_double() / 32
    let p = edge.at(0.1 + t * 0.8)
    let f = parent.support.at(p.point.x, p.point.y)
    let g = bridge.at(0, t)
    let dx = 0.8 * p.tangent.x
    let dy = 0.8 * p.tangent.y
    sheet_close(f.point.sub(g.point).length(), 0)
    sheet_close(f.du.scale(0.65).sub(g.du).length(), 0)
    sheet_close(f.duu.scale(0.65 * 0.65).sub(g.duu).length(), 0)
    sheet_close(f.du.scale(dx).add(f.dv.scale(dy)).sub(g.dv).length(), 0)
    sheet_close(
      f.duu.scale(dx).add(f.duv.scale(dy)).scale(0.65).sub(g.duv).length(),
      0,
    )
    let d2 = f.duu
      .scale(dx * dx)
      .add(f.duv.scale(2 * dx * dy))
      .add(f.dvv.scale(dy * dy))
      .add(f.du.scale(0.64 * p.acceleration.x))
      .add(f.dv.scale(0.64 * p.acceleration.y))
    sheet_close(d2.sub(g.dvv).length(), 0)
  }
  for c in recipe.trim_joins() {
    sheet_close(c.gap_mm, 0)
    sheet_close(c.angle_deg, 0)
    sheet_close(c.curvature_per_mm, 0)
  }
}

///|
test "both trim join orders are independent and the retained sides set the tangent signs" {
  let a = trimmed_parent(false, crown=0.6)
  let b = trimmed_parent(true, crown=-0.3)
  for k in 0..<=2 {
    for h in 0..<=2 {
      let s = @brep.Sheet::BlendTrims(
        a,
        trim_join(1, k),
        b,
        trim_join(3, h, reverse=true),
      )
      let ends = s.trim_joins()
      assert_eq(s.build().u.degree, k + h + 1)
      for i, order in [k, h] {
        let c = ends[i]
        sheet_close(c.gap_mm, 0)
        assert_eq(c.angle_deg < 1.0e-7, order > 0)
        assert_eq(c.curvature_per_mm < 1.0e-7, order == 2)
      }
    }
  }
}

///|
test "repair a missing cut, degenerate interval, folded pairing or oversized scale" {
  let a = trimmed_parent(false)
  let b = trimmed_parent(true)
  let k = trim_join(1, 2)
  let h = trim_join(3, 2, reverse=true)
  for
    bad in [
      @brep.Sheet::BlendTrims(Restore(a, "edge"), k, b, h),
      BlendTrims(a, { ..k, to_t: 0, }, b, h),
      BlendTrims(a, k, b, trim_join(3, 2)),
      BlendTrims(a, { ..k, scale: 12, }, b, h),
      BlendTrims(a, { ..k, edge: 4, }, b, h),
    ] {
    assert_true((Some(bad.build()) catch { _ => None }) is None)
  }
}

///|
test "an edge along an internal crease uses derivatives from the retained side" {
  let a = @nurbs.surface(
    @nurbs.basis(1, [0, 0, 0.5, 1, 1]),
    @nurbs.bezier(1),
    [(0.0, 0.0), (2.0, 1.0), (4.0, 4.0)].map(p => {
      [0.0, 8.0].map(y => { point: @solid.v(p.0, y, p.1), weight: 1, })
    }),
  )
  let w = polygon_uv("edge", true, [(0, 0), (0.5, 0), (0.5, 1), (0, 1)])
  let s = @brep.Sheet::BlendTrims(
    Bound(Net(a), [w]),
    trim_join(1, 2),
    trimmed_parent(true),
    trim_join(3, 2, reverse=true),
  )
  sheet_close(s.build().at(0, 0.37).du.z, 2)
  sheet_close(s.trim_joins()[0].angle_deg, 0)
}

///|
test "trim and rim pairings follow translated parents and inactive references cannot be rebound" {
  let plane = @brep.Sheet::Extrude(
    @nurbs.curve(@nurbs.bezier(1), [
      { point: @solid.v(0, 0, 0), weight: 1, },
      { point: @solid.v(0, 8, 0), weight: 1, },
    ]),
    @solid.v(4, 0, 0),
  )
  let h = { ..trim_join(3, 2, reverse=true), loop_name: "", }
  for dz in [2.0, 0.0, -1.0] {
    let s = @brep.Sheet::BlendTrims(
      trimmed_parent(false),
      trim_join(1, 2),
      Shift(plane, @solid.v(10, 0, dz)),
      h,
    )
    sheet_close(s.build().at(1, 0.63).point.z, dz)
    sheet_close(s.trim_joins()[1].curvature_per_mm, 0)
  }
}

///|
test "two reversed non-isoparametric cuts crossing a common support knot" {
  let s = @brep.Sheet::BlendTrims(
    trimmed_parent(false, refine=true),
    trim_join(1, 2),
    trimmed_parent(true, refine=true),
    trim_join(3, 2, reverse=true),
  )
  assert_eq(s.build().v.breaks().length(), 3)
  for c in s.trim_joins() {
    sheet_close(c.curvature_per_mm, 0)
  }
}
