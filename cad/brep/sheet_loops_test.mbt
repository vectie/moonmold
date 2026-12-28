///|
fn sheet_ramp() -> @brep.Sheet raise {
  let edge = @nurbs.spline([0, 1], [@solid.v(0, 0, 0), @solid.v(0, 8, 0)])
  Extrude(edge, @solid.v(10, 0, 7.5))
}

///|
fn polygon_uv(
  name : String,
  outer : Bool,
  points : Array[(Double, Double)],
) -> @brep.SheetLoop raise {
  let poles = points.map(p => @nurbs.Pole::{
    point: @solid.v(p.0, p.1, 0),
    weight: 1,
  })
  {
    name,
    outer,
    edges: poles.mapi((i, p) => {
      @nurbs.curve(@nurbs.bezier(1), [p, poles[(i + 1) % poles.length()]])
    }),
  }
}

///|
fn round_uv(x : Double, y : Double, r : Double) -> @brep.SheetLoop raise {
  let a = [(r, 0.0), (0.0, r), (-r, 0.0), (0.0, -r)]
  let edges = a.mapi((i, p) => {
    let q = a[(i + 1) % 4]
    @nurbs.curve(@nurbs.bezier(2), [
      { point: @solid.v(x + p.0, y + p.1, 0), weight: 1, },
      { point: @solid.v(x + p.0 + q.0, y + p.1 + q.1, 0), weight: 0.5.sqrt(), },
      { point: @solid.v(x + q.0, y + q.1, 0), weight: 1, },
    ])
  })
  { name: "round", outer: false, edges, }
}

///|
fn sheet_close(a : Double, b : Double) -> Unit raise {
  assert_true(
    (a - b).abs() < 1.0e-7,
    msg=a.to_string() + " vs " + b.to_string(),
  )
}

///|
test "restore an individual trim while preserving a sloped rim, hole and signed wall" {
  let base = sheet_ramp()
  let rim = polygon_uv("rim", true, [
    (0.05, 0.1),
    (0.15, 0.9),
    (0.95, 0.9),
    (0.85, 0.1),
  ])
  let slot = polygon_uv("slot", false, [
    (0.55, 0.4),
    (0.75, 0.4),
    (0.75, 0.6),
    (0.55, 0.6),
  ])
  let hole = round_uv(0.3, 0.5, 0.1)
  let all = @brep.Sheet::Bound(base, [slot, rim, hole])
  let open = all.face()
  assert_eq(open.loops.map(w => w.name), ["rim", "slot", "round"])
  assert_true((Some(all.build()) catch { _ => None }) is None)
  let restored = @brep.Sheet::Restore(all, "slot")
  let without_rim = @brep.Sheet::Restore(all, "rim")
  let plain = @brep.Sheet::Restore(Restore(restored, "round"), "rim")
  assert_true(plain.build() == base.build())
  let pi = @math.PI
  for
    (recipe, area, d) in [
      (all, 60.0 - pi, 1.25),
      (restored, 64.0 - pi, -1.5),
      (without_rim, 96.0 - pi, 1.0),
      (plain, 100, 2),
    ] {
    sheet_close(recipe.face().area_mm2, area)
    let body = @brep.construct("plate", SheetSkin(recipe, d, 0.001)).body()
    body.validate()
    sheet_close(body.properties().volume_mm3, area * d.abs())
    let topology = body.mesh(density=24).topology()
    assert_eq(
      topology.boundary_edges +
      topology.nonmanifold_edges +
      topology.orientation_errors,
      0,
    )
    assert_eq(
      body.faces.any(f => f.sources.contains("plate/loop/slot/0")),
      recipe == all || recipe == without_rim,
    )
  }
}

///|
test "an oblique rational trim follows an exact multi-span circular sheet" {
  let c = @nurbs.spline([0, 1], [@solid.v(4, 0, 0), @solid.v(4, 0, 6)])
  let base = @brep.Sheet::Turn(c, @solid.v(0, 0, 0), @solid.v(0, 0, 1), 180)
  let hole = round_uv(0.45, 0.46, 0.21)
  let sheet = @brep.Sheet::Bound(base, [hole])
  let face = sheet.face()
  assert_true(face.area_mm2 > 62 && face.area_mm2 < 68)
  for i, edge in face.wires[1] {
    for j in 0..<=20 {
      let t = j.to_double() / 20
      let p = face.loops[1].edges[i].at(t).point
      sheet_close(edge.at(t).sub(face.support.at(p.x, p.y).point).length(), 0)
    }
  }
  let full = @brep.Sheet::Restore(sheet, "round")
  sheet_close(full.face().area_mm2, 24 * @math.PI)
}

///|
test "invalid trims refuse to manufacture a sheet from ambiguous intent" {
  let s = sheet_ramp()
  let a = round_uv(0.4, 0.5, 0.2)
  let b = polygon_uv("cross", false, [(0.1, 0.5), (0.4, 0.1), (0.5, 0.6)])
  let c = polygon_uv("bow", false, [
    (0.3, 0.1),
    (0.8, 0.8),
    (0.3, 0.8),
    (0.8, 0.1),
  ])
  let nested = polygon_uv("in", false, [(0.4, 0.5), (0.45, 0.56), (0.5, 0.5)])
  let open = @brep.SheetLoop::{ ..b, edges: b.edges[:2].to_owned(), }
  let tests : Array[@brep.Sheet] = [
    Bound(s, [a, b]),
    Bound(s, [c]),
    Bound(s, [a, nested]),
    Bound(s, [open]),
    Bound(s, [a, a]),
    Restore(Bound(s, [a]), "old"),
    Bound(s, [round_uv(0.1, 0.5, 0.2)]),
  ]
  for sheet in tests {
    assert_true((Some(sheet.face()) catch { _ => None }) is None)
  }
}

///|
test "swap and parallel offset transport named UV boundaries with their support" {
  let hole = round_uv(0.31, 0.65, 0.15)
  let a = @brep.Sheet::Bound(sheet_ramp(), [hole])
  let b = @brep.Sheet::Swap(Offset(a, 1, 0.001))
  b.check_trims()
  let x = a.face()
  let y = b.face()
  sheet_close(x.area_mm2, y.area_mm2)
  sheet_close(x.area_mm2, 100 - 2.25 * @math.PI)
  sheet_close(@brep.Sheet::Restore(b, "round").face().area_mm2, 100)
  for i, edge in y.wires[1] {
    let p = x.wires[1][3 - i]
    for t in [0.0, 0.3, 0.7, 1] {
      sheet_close(edge.at(t).sub(p.at(1 - t)).length(), 1)
    }
  }
}
