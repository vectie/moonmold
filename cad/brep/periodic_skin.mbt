///|
fn Side::chart_uv(side : Side) -> @nurbs.Curve raise {
  match side.curve {
    Rational(c, 0, 1) => c
    Line(a, b) =>
      @nurbs.curve(@nurbs.bezier(1), [
        { point: a, weight: 1, },
        { point: b, weight: 1, },
      ])
    _ => fail("Expected chart edge")
  }
}

///|
fn Side::chart_curve(side : Side, s : @nurbs.Surface) -> @nurbs.Curve raise {
  match side.curve {
    Line(a, b) if a.x == b.x => {
      let c = subcurve_uv(s.iso(a.x), a.y.min(b.y), a.y.max(b.y))
      if b.y > a.y {
        c
      } else {
        reversed_uv(c)
      }
    }
    Line(a, b) if a.y == b.y => {
      let c = subcurve_uv(s.transpose().iso(a.y), a.x.min(b.x), a.x.max(b.x))
      if b.x > a.x {
        c
      } else {
        reversed_uv(c)
      }
    }
    _ => lift_trim(s, side.chart_uv())
  }
}

///|
fn chart_patch(
  surface : @nurbs.Surface,
  wires : Array[Array[Side]],
  positive : Bool,
  sources : Array[String],
) -> Patch raise {
  let loops = wires.map(w => {
    let cs = w.map(e => {
      let c = e.chart_curve(surface)
      let edge = spline_edge(c)
      // A trace gives every span the same duration. Its opposite use
      // can remain rational after knot insertion rounds a weight.
      // Keep the original stations on both sides of a chart cut.
      if e.sources.is_empty() && edge is Trace(_) {
        Rational(c, 0, 1)
      } else {
        edge
      }
    })
    if positive {
      cs
    } else {
      cs.rev().map(c => c.reverse())
    }
  })
  { surface: Spline(surface), loops, positive, sources, }
}

///|
fn PeriodicLayout::thicken(
  layout : PeriodicLayout,
  id : String,
  d : Double,
  tol : Double,
) -> Part raise {
  let s = layout.surface
  let other = s.normal_offset(d, tol)
  guard periodic_axis(other) == 1 else {
    fail("Offset breaks the periodic seam")
  }
  check_gap([s], other, d, tol)
  let (a, b) = if d > 0 { s.aligned(other) } else { other.aligned(s) }
  let patches = []
  for band in layout.bands {
    let low = band.support(a)
    let high = band.support(b)
    for wires in band.faces {
      add_chart_skin(patches, id, low, high, d, wires)
    }
  }
  let body = stitch(patches)
  ignore(body.properties())
  { form: Boundary(body), }
}

///|
fn add_chart_skin(
  patches : Array[Patch],
  id : String,
  low : @nurbs.Surface,
  high : @nurbs.Surface,
  d : Double,
  wires : Array[Array[Side]],
) -> Unit raise {
  patches.push(
    chart_patch(low, wires, false, [
      id + (if d > 0 { "/source" } else { "/offset" }),
    ]),
  )
  patches.push(
    chart_patch(high, wires, true, [
      id + (if d > 0 { "/offset" } else { "/source" }),
    ]),
  )
  for wire in wires {
    for e in wire {
      if e.sources is [name] {
        let wall = @nurbs.ruled(e.chart_curve(low), e.chart_curve(high)).transpose()
        patches.push(skin(wall, spline_wire(wall), true, [id + "/" + name]))
      }
    }
  }
}

///|
/// A regular chart with an edge label for each paired UV and space
/// curve. Empty labels are internal seams. For axis 1, U = start +
/// u/2 and V = v. For axis 2, V = start + u/2 and U = 1-v. Reduce
/// the periodic coordinate modulo one. Axis 0 uses the original UV.
/// Axis 3 maps local (u,v) through window = (u0,v0,du,dv).
/// Both resulting coordinates wrap modulo one on the source.
pub struct SheetChart {
  axis : Int32
  start : Double
  window : (Double, Double, Double, Double)?
  sources : Array[Array[String]]
  uv : Array[Array[@nurbs.Curve]]
  wires : Array[Array[Curve]]
  support : @nurbs.Surface
  area_mm2 : Double
}

///|
pub impl ToJson for SheetChart with fn to_json(c) {
  let result : Json = {
    "axis": c.axis,
    "start": c.start,
    "sources": c.sources,
    "uv": c.uv,
    "wires": c.wires,
    "support": c.support,
    "area_mm2": c.area_mm2,
  }
  if c.window is Some(bounds) && result is Object(fields) {
    fields["window"] = Json(bounds)
  }
  result
}

///|
/// Inspect individual regular patches, including on closed sheets.
///
/// ```mbt check
/// test {
///   let inspect : (@brep.Sheet) -> Array[@brep.SheetChart] raise = @brep.Sheet::charts
///   ignore(inspect)
/// }
/// ```
pub fn Sheet::charts(recipe : Sheet) -> Array[SheetChart] raise {
  let (s, loops) = recipe.sheet_input()
  if closed_layout(s, loops) is Some(tiles) {
    return tiles.map(tile => {
      let support = tile.support(s)
      let window = Some((tile.u, tile.v, tile.width, tile.height))
      let active = match tile.region {
        Clipped(wires) =>
          return regular_chart(support, wires, 3, tile.u, window)
        Intact(loops) => loops
      }
      let face = open_sheet_face(support, active)
      let sources = face.loops.map(w => {
        w.edges.mapi((i, _) => {
          if w.name.is_empty() {
            ""
          } else {
            "loop/" + w.name + "/" + i.to_string()
          }
        })
      })
      {
        axis: 3,
        start: tile.u,
        window,
        sources,
        support: face.support,
        uv: face.loops.map(w => w.edges),
        wires: face.wires,
        area_mm2: face.area_mm2,
      }
    })
  }
  guard periodic_layout(s, loops) is Some(layout) else {
    let face = open_sheet_face(s, verify_sheet_loops(loops))
    let sources = face.loops.map(w => {
      w.edges.mapi((i, _) => {
        let key = if w.name.is_empty() {
          "rim/"
        } else {
          "loop/" + w.name + "/"
        }
        key + i.to_string()
      })
    })
    return [
      {
        axis: 0,
        start: 0,
        window: None,
        support: s,
        sources,
        uv: face.loops.map(w => w.edges),
        wires: face.wires,
        area_mm2: face.area_mm2,
      },
    ]
  }
  layout.charts()
}

///|
fn PeriodicLayout::charts(layout : PeriodicLayout) -> Array[SheetChart] raise {
  let result = []
  for band in layout.bands {
    let support = band.support(layout.surface)
    for face in band.faces {
      result.push(regular_chart(support, face, layout.axis, band.start, None))
    }
  }
  result
}

///|
fn regular_chart(
  support : @nurbs.Surface,
  face : Array[Array[Side]],
  axis : Int32,
  start : Double,
  window : (Double, Double, Double, Double)?,
) -> SheetChart raise {
  let uv = face.map(w => w.map(e => e.chart_uv()))
  let area_mm2 = if axis == 3 || uv.any(w => w.any(c => c.basis.degree > 1)) {
    uv_wire_area(support, uv)
  } else {
    let patch = chart_patch(support, face, true, [])
    let acc : Integral = {
      origin: support.net[0][0].point,
      moments: Array::make(10, 0.0),
    }
    acc.spline(support, patch)
  }
  let wires = face.map(w => {
    w.map(e => Curve::Rational(e.chart_curve(support), 0, 1))
  })
  let sources = face.map(w => w.map(e => e.sources.get(0).unwrap_or("")))
  { axis, start, window, support, sources, uv, wires, area_mm2, }
}
