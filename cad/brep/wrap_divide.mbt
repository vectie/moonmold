///|
// The logical chart is a cover. Only bounded tiles are passed to the
// surface intersector. An artificial tile rim never becomes a wall.
priv struct SheetDomain {
  axis : Int32
  support : @nurbs.Surface
  loops : Array[SheetLoop]
  area_mm2 : Double
}

///|
fn align_turn(p : Vec, q : Vec, both~ : Bool = false) -> Vec {
  v(
    p.x + (q.x - p.x).round(),
    if both {
      p.y + (q.y - p.y).round()
    } else {
      p.y
    },
    p.z,
  )
}

///|
fn wrap_point(p : Vec, both~ : Bool = false) -> Vec {
  v(p.x - p.x.floor(), if both { p.y - p.y.floor() } else { p.y }, p.z)
}

///|
fn remap_u(
  c : @nurbs.Curve,
  origin : Double,
  scale : Double,
) -> @nurbs.Curve raise {
  @nurbs.curve(
    c.basis,
    c.poles.map(p => {
      ..p,
      point: v(origin + scale * p.point.x, p.point.y, p.point.z),
    }),
  )
}

///|
fn SheetUse::translate_u(e : SheetUse, dx : Double) -> SheetUse raise {
  e.translate_uv(v(dx, 0, 0))
}

///|
fn SheetUse::translate_uv(e : SheetUse, delta : Vec) -> SheetUse raise {
  if delta.x == 0 && delta.y == 0 {
    e
  } else {
    {
      ..e,
      curve: @nurbs.curve(
        e.curve.basis,
        e.curve.poles.map(p => { ..p, point: p.point.add(delta), }),
      ),
    }
  }
}

///|
fn SheetDomain::lift_uv(
  f : SheetDomain,
  c : @nurbs.Curve,
  start : Vec,
) -> @nurbs.Curve raise {
  if f.axis == 0 {
    c
  } else if f.axis == 3 {
    @nurbs.curve(
      c.basis,
      c.poles.map(p => { ..p, point: start.add(p.point.scale(0.5)), }),
    )
  } else {
    remap_u(c, start.x, 0.5)
  }
}

///|
fn division_tiles(
  s : @nurbs.Surface,
  input : Array[SheetLoop],
  tool : @nurbs.Surface,
) -> (SheetDomain, Array[(SheetFace, Vec)]) raise {
  if double_period(s) {
    let loops = input.map(w => w.check(planar=true).0)
    let mut area = 0.0
    let tiles = clip_closed_sheet(s, loops, tool~).map(tile => {
      let chart = tile.clipped_chart(s)
      area += chart.area_mm2
      (chart.as_face(), v(tile.u, tile.v, 0))
    })
    return ({ axis: 3, support: s, loops, area_mm2: area, }, tiles)
  }
  guard periodic_layout(s, input, cutter=tool) is Some(layout) else {
    let f = open_sheet_face(s, verify_sheet_loops(input))
    return (
      { axis: 0, support: s, loops: f.loops, area_mm2: f.area_mm2, },
      [(f, v(0, 0, 0))],
    )
  }
  // Avoid placing the chart cuts on the source meridian itself.
  // Trimmed layouts already place them between trim events.
  let cover = if input.is_empty() {
    let mut start = 0.125
    if spline_plane(tool) is Some(Plane(p, n)) {
      for candidate in [0.125, 0.0, 0.25, 0.0625] {
        if [candidate, candidate + 0.5].all(u => {
            layout.surface.iso(u).poles.any(q => {
              q.point.sub(p).dot(n).abs() > EPS
            })
          }) {
          start = candidate
          break
        }
      }
    }
    { ..layout, bands: [cut_band(start, []), cut_band(start + 0.5, [])], }
  } else {
    layout
  }
  let mut area = 0.0
  let tiles = cover
    .charts()
    .map(chart => {
      area += chart.area_mm2
      (chart.as_face(), v(chart.start, 0, 0))
    })
  let loops = if input.any(w => w.outer) { [] } else { [natural_perimeter()] }
  for w in input {
    let planar = if layout.axis == 1 {
      w
    } else {
      {
        ..w,
        edges: w.edges.map(c => {
          @nurbs.curve(
            c.basis,
            c.poles.map(p => { ..p, point: v(p.point.y, 1 - p.point.x, 0), }),
          )
        }),
      }
    }
    loops.push(planar.check(wrap=true).0)
  }
  (
    { axis: layout.axis, support: layout.surface, loops, area_mm2: area, },
    tiles,
  )
}

///|
fn SheetDomain::localize(
  f : SheetDomain,
  loops : Array[SheetLoop],
) -> (@nurbs.Surface, Array[SheetLoop]) raise {
  if f.axis == 0 ||
    f.axis == 3 ||
    loops[0].name == "" ||
    loops[0].name == "/band" {
    return (f.support, loops)
  }
  let mut lo = loops[0].edges[0].at(0).point.x
  let mut hi = lo
  for c in loops[0].edges {
    let path = Curve::Rational(c, 0, 1)
    for t in path.extrema(v(1, 0, 0)) {
      let u = path.at(t).x
      lo = lo.min(u)
      hi = hi.max(u)
    }
  }
  // A measured extremum can land a few ulps across a knot, even at
  // the seam in a later turn. Use the same exact endpoints for both
  // the support and the UV remap. Otherwise a near-zero end span
  // amplifies derivative roundoff during surface integration.
  fn station(u : Double) -> Double {
    for k in f.support.u.knots {
      let x = k + (u - k).round()
      if (x - u).abs() < 2.0e-15 {
        return x
      }
    }
    u
  }
  lo = station(lo)
  hi = station(hi)
  let width = hi - lo
  guard width > EPS else { fail("Expected a bounded sheet sector") }
  if width >= 1 - EPS {
    return (f.support, loops)
  }
  let support = periodic_window(f.support, lo, width)
  let active = loops.map(w => {
    ..w,
    edges: w.edges.map(c => remap_u(c, -lo / width, 1 / width)),
  })
  (support, verify_sheet_loops(active))
}

///|
fn SheetDomain::measure(
  f : SheetDomain,
  loops : Array[SheetLoop],
) -> (Array[SheetLoop], Double, Vec?) raise {
  if f.axis == 3 {
    let mut area = 0.0
    let mut best = 0.0
    let mut hint = None
    for tile in clip_closed_sheet(f.support, loops.filter(w => w.name != "")) {
      let chart = tile.clipped_chart(f.support)
      area += chart.area_mm2
      if chart.area_mm2 > best {
        let patch = footprint_patch(
          chart.uv.map(w => w.map(c => Rational(c, 0, 1))),
        )
        if patch.domain().sample(None) is Some(p) {
          hint = Some(v(tile.u + p.x / 2, tile.v + p.y / 2, 0))
          best = chart.area_mm2
        }
      }
    }
    guard hint is Some(_) else { fail("Empty closed sheet region") }
    return (loops, area, hint)
  }
  let checked = if f.axis == 0 { verify_sheet_loops(loops) } else { loops }
  let (support, active) = f.localize(checked)
  if f.axis != 0 && covered_sheet(support, active) != 0 && loops[0].name != "" {
    guard periodic_layout(support, active) is Some(layout) else {
      fail("Expected a periodic band")
    }
    let mut area = 0.0
    let mut best = 0.0
    let mut hint = None
    for chart in layout.charts() {
      area += chart.area_mm2
      // Pick inside a clipped tile so that both copies of a seam
      // opening exclude the label, even at the end of a turn.
      if chart.area_mm2 > best {
        let patch = footprint_patch(
          chart.uv.map(w => w.map(c => Rational(c, 0, 1))),
        )
        if patch.domain().sample(None) is Some(p) {
          hint = Some(v(chart.start + p.x / 2, p.y, 0))
          best = chart.area_mm2
        }
      }
    }
    guard hint is Some(_) else { fail("No interior sample on periodic band") }
    return (checked, area, hint)
  }
  (checked, open_sheet_face(support, active).area_mm2, None)
}

///|
fn SheetChart::as_face(chart : SheetChart) -> SheetFace {
  let loops = chart.uv.mapi((k, edges) => SheetLoop::{
    name: "chart-" + k.to_string(),
    outer: k == 0,
    edges,
  })
  {
    support: chart.support,
    loops,
    wires: chart.wires,
    area_mm2: chart.area_mm2,
  }
}

///|
fn regular_faces(
  s : @nurbs.Surface,
  input : Array[SheetLoop],
) -> Array[SheetFace] raise {
  if closed_layout(s, input) is Some(tiles) {
    tiles.map(tile => {
      let support = tile.support(s)
      match tile.region {
        Intact(wires) => open_sheet_face(support, wires)
        Clipped(wires) =>
          regular_chart(
            support,
            wires,
            3,
            tile.u,
            Some((tile.u, tile.v, tile.width, tile.height)),
          ).as_face()
      }
    })
  } else if periodic_layout(s, input) is Some(layout) {
    layout.charts().map(chart => chart.as_face())
  } else {
    [open_sheet_face(s, verify_sheet_loops(input))]
  }
}

///|
/// Inspect every regular face of a sheet, including periodic results.
pub fn Sheet::open_faces(recipe : Sheet) -> Array[SheetFace] raise {
  let (s, input) = recipe.sheet_input()
  regular_faces(s, input)
}
