///|
/// A construction history for an open sheet. U follows the motion
/// or section sequence. V follows the original generating curve.
/// Trim coordinates refer to the immediately preceding sheet.
#derive(Eq, Hash, ToJson, FromJson)
pub(all) enum Sheet {
  Net(@nurbs.Surface)
  Rule(@nurbs.Curve, @nurbs.Curve)
  Extrude(@nurbs.Curve, Vec)
  Turn(@nurbs.Curve, Vec, Vec, Double)
  Fill(@nurbs.Curve, @nurbs.Curve, @nurbs.Curve, @nurbs.Curve)
  Loft(Array[Double], Array[@nurbs.Curve])
  Network(
    Array[Double],
    Array[@nurbs.Curve],
    Array[Double],
    Array[@nurbs.Curve],
  )
  Trim(Sheet, Double, Double, Double, Double)
  Bound(Sheet, Array[SheetLoop])
  Band(Sheet, Array[@nurbs.Curve], Array[@nurbs.Curve])
  Divide(Sheet, Sheet, Bool, SheetPieceKey)
  Keep(Sheet, Sheet, Bool, Array[SheetPieceKey])
  Shared(Sheet, Sheet, Int32)
  Restore(Sheet, String)
  Untrim(Sheet)
  Extend(Sheet, Double)
  Match(Sheet, Sheet, Int32)
  Blend(Sheet, @nurbs.Join, Sheet, @nurbs.Join)
  BlendTrims(Sheet, TrimJoin, Sheet, TrimJoin)
  MatchBoundary(Sheet, @nurbs.Side, Sheet, @nurbs.Side, Bool, Int32, Double)
  Offset(Sheet, Double, Double)
  Shift(Sheet, Vec)
  Swap(Sheet)
}

///|
// Rational quadratic circular spans transport every homogeneous pole.
// Limit each sweep to a quadrant so the new weights stay positive.
fn turned_sheet(
  c : @nurbs.Curve,
  o : Vec,
  axis : Vec,
  degrees : Double,
) -> @nurbs.Surface raise {
  c.validate()
  guard axis.length() > EPS && degrees.abs() > 0 && degrees.abs() <= 360 else {
    fail("Use a nonzero axis and a signed turn of at most 360 degrees")
  }
  let n = axis.unit()
  let count = (degrees.abs() / 90).ceil().to_int()
  let da = degrees * @math.PI / (360 * count.to_double())
  let rows = Array::makei(2 * count + 1, i => {
    let w = if i % 2 == 0 { 1.0 } else { @math.cos(da) }
    let angle = da * i.to_double()
    let a = @math.cos(angle) / w
    let b = @math.sin(angle) / w
    c.poles.map(p => {
      let centre = o.add(n.scale(p.point.sub(o).dot(n)))
      let x = p.point.sub(centre)
      @nurbs.Pole::{
        point: centre.add(x.scale(a)).add(n.cross(x).scale(b)),
        weight: w * p.weight,
      }
    })
  })
  let knots = [0.0, 0, 0]
  for i in 1..<=count {
    let t = i.to_double() / count.to_double()
    knots.append([t, t])
  }
  knots.push(1)
  @nurbs.surface(@nurbs.basis(2, knots), c.basis, rows)
}

///|
/// Evaluate an open sheet without adding caps or material. Untrim
/// removes only the last explicit rectangular crop, using its source.
///
/// ```mbt check
/// test {
///   let f : (@brep.Sheet) -> @nurbs.Surface raise = @brep.Sheet::build
///   ignore(f)
/// }
/// ```
pub fn Sheet::build(recipe : Sheet) -> @nurbs.Surface raise {
  match recipe {
    Net(s) => {
      s.validate()
      s
    }
    Rule(a, b) => @nurbs.ruled(a, b)
    Extrude(c, d) => {
      guard d.length() > EPS else { fail("Provide a sheet direction") }
      @nurbs.ruled(c, c.placed(@solid.translation(d)))
    }
    Turn(c, o, n, d) => turned_sheet(c, o, n, d)
    Fill(b, t, l, r) => @nurbs.fill(b, t, l, r)
    Loft(ts, cs) => @nurbs.loft(ts, cs)
    Network(u, a, w, b) => @nurbs.network(u, a, w, b)
    Trim(base, a, b, x, y) => base.build().trim(a, b, x, y)
    Bound(_, _)
    | Band(_, _, _)
    | Restore(_, _)
    | Divide(_, _, _, _)
    | Keep(_, _, _, _)
    | Shared(_, _, _) => {
      let (base, loops) = recipe.sheet_input()
      guard loops.is_empty() else {
        fail("Use Sheet::face to retain the trim loops")
      }
      base
    }
    Untrim(Trim(base, _, _, _, _)) => base.build()
    Untrim(_) => fail("Select a trimmed sheet with its original support")
    Extend(base, d) => base.build().extended(d)
    Match(base, prev, k) => base.build().match_seam(prev.build(), k)
    Blend(a, start, b, finish) => a.build().bridge(start, b.build(), finish)
    BlendTrims(a, start, b, finish) => trim_bridge(a, start, b, finish).0
    MatchBoundary(base, edge, prev, other, flip, k, ratio) =>
      base.build().match_boundary(edge, prev.build(), other, flip, k, ratio)
    Offset(base, d, tol) => base.build().normal_offset(d, tol)
    Shift(base, delta) => base.build().placed(@solid.translation(delta))
    Swap(base) => base.build().transpose()
  }
}

///|
fn sew_sheets(id : String, faces : Array[(String, Sheet, Bool)]) -> Part raise {
  let names = []
  let patches = []
  for item in faces {
    let (key, recipe, positive) = item
    guard !key.is_empty() && !names.contains(key) else {
      fail("Give each sewn sheet a distinct face name")
    }
    names.push(key)
    let (s, loops) = recipe.sheet_input()
    let sources = [id + "/" + key]
    if closed_layout(s, loops) is Some(tiles) {
      for tile in tiles {
        let support = tile.support(s)
        patches.push(
          match tile.region {
            Intact(wires) => sheet_patch(support, wires, positive, sources)
            Clipped(wires) => chart_patch(support, wires, positive, sources)
          },
        )
      }
    } else if periodic_layout(s, loops) is Some(layout) {
      for chart in layout.bands {
        let tile = chart.support(layout.surface)
        for wires in chart.faces {
          patches.push(chart_patch(tile, wires, positive, sources))
        }
      }
    } else {
      patches.push(sheet_patch(s, verify_sheet_loops(loops), positive, sources))
    }
  }
  let body = stitch(patches)
  guard body.shells.length() == 1 else {
    fail("Expected a single closed shell")
  }
  ignore(body.properties())
  { form: Boundary(body), }
}
