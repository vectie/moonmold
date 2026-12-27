///|
// The first profile lives in Section.nodes. Keep an independent outline
// at every additional height, even while referencing another sketch.
#derive(Eq, FromJson, ToJson)
priv struct LoftStation {
  nodes : Array[Knot]
  sketch : Int32?
  seam : Int32
  z : Double
}

///|
#derive(Eq, FromJson, ToJson)
priv struct GuideBend {
  vertex : Int32
  span : Int32
  dx : Double
  dy : Double
}

///|
fn Section::loft_source(s : Section) -> Bool {
  !s.has_regions() &&
  !s.derived() &&
  s.offset == 0 &&
  !(s.form is (Direct(_) | Rib(_, _))) &&
  s.nodes.all(p => p.rim is Sharp)
}

///|
fn seam_edge(trims : Array[(String, Trim)], vertex : Int32) -> Int32 raise {
  let key = vertex.to_string()
  guard trims.search_by(t => {
      t.0 == "corner" + key || t.0.has_prefix("p" + key + "-")
    })
    is Some(i) else {
    fail("Choose a new seam vertex")
  }
  i
}

///|
// Interpolate every contact first. A bend adds one interpolation
// point on the specified interval without moving any section.
fn loft_guides(
  ts : Array[Double],
  profiles : Array[Array[@nurbs.Curve]],
  base : Array[(String, Trim)],
  bends : Array[GuideBend],
) -> Array[@nurbs.Curve] raise {
  if bends.is_empty() {
    return []
  }
  let rows = @brep.correspond(profiles)
  let controls : Map[(Int32, Int32), GuideBend] = Map([])
  for bend in bends {
    guard bend.span > 0 &&
      bend.span < ts.length() &&
      vec(bend.dx, bend.dy, 0).valid() else {
      fail("Choose a valid guide span and offsets")
    }
    let seam = seam_edge(base, bend.vertex) catch {
      _ => fail("Guide vertex removed. Reset the guide")
    }
    let start = section_curves([base[seam]], vec(1, 1, 0))[0].poles[0].point
    guard rows[0].search_by(c => c.poles[0].point.sub(start).length() < 1.0e-8)
      is Some(k) &&
      !controls.contains((k, bend.span)) else {
      fail("Choose one bend per guide and span")
    }
    controls[(k, bend.span)] = bend
  }
  Array::makei(rows[0].length(), j => {
    let points = rows.map(r => r[j].poles[0].point)
    let guide = @nurbs.spline(ts, points)
    let times = [0.0]
    let path = [points[0]]
    for i in 1..<ts.length() {
      // Give all incident walls the same knot spans. Sampling a
      // straight-through guide at its own midpoint preserves the
      // natural cubic and keeps the shared trim parameterization.
      if bends.any(b => b.span == i) {
        let mid = (ts[i - 1] + ts[i]) / 2
        times.push(mid)
        let p = guide.at(mid).point
        path.push(
          match controls.get((j, i)) {
            Some(b) => p.add(@solid.v(b.dx, b.dy, 0))
            None => p
          },
        )
      }
      times.push(ts[i])
      path.push(points[i])
    }
    @nurbs.spline(times, path)
  })
}

///|
fn Section::guided_solid(
  s : Section,
  rows : Array[LoftStation],
  bends : Array[GuideBend],
  base : Array[(String, Trim)],
  earlier : Map[Int32, SectionValue],
) -> (Json, @brep.Body, Array[@nurbs.Curve]) raise {
  guard s.loft_source() && rows.length() >= 1 && rows.length() <= 63 else {
    fail("Use 2–64 closed profiles without outline offsets or edge finishes")
  }
  let heights = [0.0]
  let profiles = [section_curves(base, vec(1, 1, 0))]
  for i, r in rows {
    guard r.z > heights[i] && r.z <= 10000 else {
      if s.form is PathLoft(_, _, _) {
        fail("Increase the position at each section")
      }
      fail("Increase the height at each section")
    }
    guard r.nodes.all(n => n.rim is Sharp && n.id < s.cursor) else {
      fail("Check loft profile vertices")
    }
    let trims = match r.sketch {
      Some(id) => {
        guard earlier.get(id) is Some(hit) &&
          hit.source.loft_source() &&
          !hit.trims.is_empty() else {
          fail(
            l("Section ", "截面 ") +
            (i + 2).to_string() +
            l(
              " needs an earlier closed sketch. Replace g", " 需要前面的闭合草图，请替换 g",
            ) +
            id.to_string(),
          )
        }
        hit.trims
      }
      None => {
        let edges = []
        ignore(contour(r.nodes, trims=edges))
        edges
      }
    }
    let k = seam_edge(trims, r.seam) catch {
      _ =>
        fail(
          l("Choose a new seam for section ", "请重新选择起点，截面 ") +
          (i + 2).to_string(),
        )
    }
    let ordered = Array::makei(trims.length(), j => {
      trims[(k + j) % trims.length()]
    })
    profiles.push(
      section_curves(
        ordered,
        vec(1, 1, if s.form is PathLoft(_, _, _) { 0.0 } else { r.z }),
      ),
    )
    heights.push(r.z)
  }
  let ts = heights.map(z => z / heights[rows.length()])
  let rails = loft_guides(ts, profiles, base, bends)
  let feature = "g" + s.id.to_string()
  let spec : @brep.Construction = match s.form {
    PathLoft(_, _, route) => {
      guard route.axis.valid() && route.twist.abs() <= 360 else {
        fail("Check the starting direction and limit twist to one turn")
      }
      let path = spline_path(route.points)
      let axis = route.axis.native_vec()
      if rails.is_empty() {
        Spine(ts, profiles, path, axis, route.twist, 0.01)
      } else {
        GuidedSpine(ts, profiles, rails, path, axis, route.twist, 0.01)
      }
    }
    _ => Through(ts, profiles, rails)
  }
  // A guide can fold between stations despite interpolating every
  // point. Run the same wall checks before publishing the cache entry.
  let body = @brep.construct(feature, spec).body()
  // Keep local curves for the sketch handles. World-space walls
  // can no longer be identified from the sketch point after transport.
  let handles = if rails.is_empty() {
    let matched = @brep.correspond(profiles)
    Array::makei(matched[0].length(), j => {
      @nurbs.loft(ts, matched.map(row => row[j])).transpose().iso(0)
    })
  } else {
    rails
  }
  (["Feature", feature, ["Freeform", Json(spec)]], body, handles)
}

///|
fn replace_bend(bends : Array[GuideBend], bend : GuideBend) -> Array[GuideBend] {
  let out = bends.filter(b => b.vertex != bend.vertex || b.span != bend.span)
  if bend.dx != 0 || bend.dy != 0 {
    out.push(bend)
  }
  out
}

///|
fn revise_loft(
  op : ShapeOp,
  rows : Array[LoftStation],
  bends : Array[GuideBend],
  step : Instruction,
) -> ShapeOp raise {
  match (step.op, step.args) {
    ("guide", [id, span, dx, dy]) if id >= 1 &&
      id <= 2147483647 &&
      id.floor() == id &&
      span.floor() == span &&
      span >= 1 &&
      span <= rows.length().to_double() &&
      vec(dx, dy, 0).valid() =>
      op.with_loft(
        rows,
        replace_bend(bends, {
          vertex: id.to_int(),
          span: span.to_int(),
          dx,
          dy,
        }),
      )
    ("station_height", [i, z]) if i >= 2 &&
      i <= rows.length().to_double() + 1 &&
      i.floor() == i &&
      z > 0 &&
      z <= 10000 => {
      let changed = rows.copy()
      let k = i.to_int() - 2
      changed[k] = { ..rows[k], z, }
      op.with_loft(changed, bends)
    }
    _ => fail("Invalid freeform suggestion")
  }
}
