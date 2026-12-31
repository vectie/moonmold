///|
#derive(Eq, FromJson, ToJson)
priv enum RouteKind {
  Sweep
  Loft
  GridCut
  PolarCut
  PathCut
}

///|
#derive(FromJson, ToJson)
priv struct Route {
  kind : RouteKind
  start : Int32
  regions : Array[String]
  path : Int32
  count : Int32
  span : Double
  angle : Double
  offset : Int32
  direction : Int32
}

///|
fn section_curve(c : @brep.Curve) -> @nurbs.Curve raise {
  match c {
    Line(a, b) =>
      @nurbs.curve(@nurbs.bezier(1), [a, b].map(point => { point, weight: 1, }))
    Bezier(a, b, d, e) =>
      @nurbs.curve(
        @nurbs.bezier(3),
        [a, b, d, e].map(point => { point, weight: 1, }),
      )
    Arc(_, x, y, angle) =>
      @sketch.circular_edge(
        c.at(0),
        c.at(1),
        angle * 180 / @math.PI * (if x.cross(y).z > 0 { 1 } else { -1 }),
      )
    Rational(curve, 0.0, 1.0) => curve
    _ => fail("Use complete line, arc or spline sections")
  }
}

///|
fn Timeline::path_curve(t : Timeline, k : Int32) -> @nurbs.Curve raise {
  guard t.sketches().get(k) is Some(p) && p.rail is Some(rail) else {
    fail("Choose a 3D path sketch")
  }
  rail.solve().curve
}

///|
fn Route::lower(
  r : Route,
  t : Timeline,
  body : Json,
  id : String,
) -> Json raise {
  guard r.start >= 0 &&
    r.regions.length() == (if r.kind is (Sweep | Loft) { r.count } else { 1 }) &&
    r.count > 0 &&
    r.count <= 128 &&
    r.span.is_finite() &&
    r.angle.is_finite() else {
    fail("Check sections, count and extent")
  }
  let contours = r.regions.mapi((i, key) => {
    guard t.sketches().get(r.start + i) is Some(q) &&
      q.blocks is None &&
      q.links.is_empty() &&
      !(q.plane is (Attached(_) | Work(_))) else {
      fail("Use independent local sections")
    }
    let cells = q.plan.solve(q.points).cells()
    guard cells.search_by(c => c.key == key) is Some(j) &&
      cells[j].loops is [outline] else {
      fail("Reselect a simple closed region")
    }
    outline
  })
  if r.kind is (Loft | Sweep) {
    let loft = r.kind == Loft
    guard !loft || (contours.length() >= 2 && r.span > 0) else {
      fail("Select two or more sections with positive spacing")
    }
    let n = contours.length().max(2)
    let ts = Array::makei(n, i => i.to_double() / (n - 1).to_double())
    let rows = ts.mapi((i, u) => {
      let ring = contours[i.min(contours.length() - 1)]
      let f = if loft {
        @solid.translation(v(0, 0, u * r.span)).then(@solid.rz(u * r.angle))
      } else {
        @solid.identity()
      }
      guard r.offset >= 0 && r.offset < ring.length() else {
        fail("Check the seam index")
      }
      Array::makei(ring.length(), j => {
        section_curve(ring[(j + i * r.offset) % ring.length()].1).placed(f)
      })
    })
    let shape : @brep.Construction = if loft {
      let rails = if r.path >= 0 {
        let matched = @brep.correspond(rows)
        Array::makei(matched[0].length(), i => t.path_curve(r.path + i))
      } else {
        []
      }
      Through(ts, rows, rails)
    } else {
      let axis = [v(1, 0, 0), v(0, 1, 0), v(0, 0, 1)]
      guard axis.get(r.direction) is Some(x) else {
        fail("Choose the section X direction")
      }
      Spine(ts, rows, t.path_curve(r.path), x, r.angle, r.span)
    }
    return ["Feature", Json(id), ["Freeform", Json(shape)]]
  }
  guard r.span > 0 else { fail("Use positive cut depth") }
  let poses : Array[@solid.Frame] = []
  match r.kind {
    GridCut => {
      guard r.offset > 0 && r.offset <= 128 / r.count && r.angle > 0 else {
        fail("Check grid dimensions and pitch")
      }
      for y in 0..<r.offset {
        for x in 0..<r.count {
          poses.push(
            @solid.translation(
              v(x.to_double() * r.angle, y.to_double() * r.angle, 0),
            ),
          )
        }
      }
    }
    PolarCut =>
      for i in 0..<r.count {
        poses.push(@solid.rz(i.to_double() * r.angle))
      }
    PathCut => {
      let rail = t.path_curve(r.path)
      for i in 0..<r.count {
        poses.push(
          @solid.translation(
            rail.at(i.to_double() / (r.count - 1).max(1).to_double()).point,
          ),
        )
      }
    }
    _ => fail("Choose a pattern")
  }
  let tools : Array[Json] = poses.mapi((i, f) => {
    let label = id + "-" + (i + 1).to_string()
    [
      "Feature",
      Json(label),
      ["Transform", Json(f), ["Extrude", Json(contours[0]), Json(r.span)]],
    ]
  })
  ["Cut", body, Json(tools)]
}

///|
fn Station::route_build(a : Station, s : Studio) -> Design raise {
  let t = s.design.timeline
  let kind = [RouteKind::Sweep, Loft, GridCut, PolarCut, PathCut][a.choices[0]]
  let start = a.index(0)
  let count = a.index(2) + 1
  let region = a.index(1)
  guard count <= 128 else { fail("Use at most 128 stations") }
  let regions = Array::makei(if kind is (Sweep | Loft) { count } else { 1 }, i => {
    guard t.sketches().get(start + i) is Some(q) &&
      q.solve(s.design).cells().get(region) is Some(c) else {
      fail("Select a closed profile")
    }
    c.key
  })
  let route : Route = {
    kind,
    start,
    regions,
    count,
    path: @string.parse_int(a.values[3]) - 1,
    span: a.number(4),
    angle: a.number(5),
    offset: @string.parse_int(a.values[6]),
    direction: a.choices[1],
  }
  let makes = kind is (Sweep | Loft)
  let next = if a.editing is Some(i) {
    guard t.steps[i].op.creates() == makes else {
      fail("Keep the output type when editing")
    }
    t.change(i, Redefine(Routed(route)))
  } else {
    t.add(
      if makes {
        "part-" + t.next_id()
      } else {
        a.key_at(s, 0).occurrence
      },
      Routed(route),
    )
  }
  rebuild(next, Some(s.design))
}
