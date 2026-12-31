///|
#derive(Eq, ToJson, FromJson)
priv enum Combine {
  Create
  Union
  Subtract
  Intersect
}

///|
#derive(Eq, ToJson, FromJson)
priv enum FormTool {
  OneSide
  Symmetric
  Reverse
  Thin
  Taper
  Turn
  ToFace
  Both
  Through
  StopShort
}

///|
#derive(FromJson, ToJson)
priv struct Feature {
  sketch : Int32
  region : String
  tool : FormTool
  amount : Double
  second : Double
  mode : Combine
  stop : @brep.Reference?
}

///|
fn Feature::shape(
  f : Feature,
  part : String,
  t : Timeline,
  d : Design,
) -> Json raise {
  guard t.sketches().get(f.sketch) is Some(p) else {
    fail("The sketch is missing")
  }
  let solved = p.solve(d)
  let cells = solved.cells()
  guard cells.search_by(c => c.key == f.region) is Some(i) else {
    fail("The selected region changed. Select a region again.")
  }
  let cell = cells[i]
  let frame = p.plane.frame(d)
  let mut z = frame
  let mut offset = 0.0
  let mut length = f.amount
  match f.tool {
    Both => {
      guard f.second > 0 && length > 0 else { fail("Enter both depths") }
      offset = -f.second
      length += f.second
    }
    Through => {
      guard !d.parts.is_empty() && f.mode is (Subtract | Intersect) else {
        fail("Choose Cut or Common for Through all")
      }
      let mut lo = 0.0
      let mut hi = 0.0
      for p in d.parts {
        let (a, b) = box_placed(p.body.bounds(), frame.inverse())
        lo = lo.min(a.z)
        hi = hi.max(b.z)
      }
      offset = lo - 1
      length = hi - lo + 2
    }
    ToFace | StopShort => {
      guard f.tool != StopShort || f.amount > 0 else {
        fail("Choose a positive offset")
      }
      guard f.stop is Some(k) else { fail("Pick an end face") }
      let target = Support::Attached(k).frame(d)
      guard target.z.cross(frame.z).length() < 1.0e-7 else {
        fail("Choose a parallel limit")
      }
      let distance = frame.z.dot(target.origin.sub(frame.origin))
      length = distance.abs() - (if f.tool == StopShort { f.amount } else { 0 })
      offset = if distance < 0 { -length } else { 0 }
    }
    Symmetric => offset = -length / 2
    Reverse => offset = -length
    _ => ()
  }
  guard length > 1.0e-7 && length.is_finite() else {
    fail("Set a positive extent")
  }
  let (axis, meridian) = if f.tool == Turn {
    turn_axis(solved)
  } else {
    (@solid.identity(), @solid.identity())
  }
  if f.tool == Turn {
    z = frame.then(axis)
  }
  let built = []
  for j, outline in cell.loops {
    let edge_name = if j == 0 { part } else { part + "-loop-" + j.to_string() }
    let form : Json = match f.tool {
      Taper => {
        guard cell.loops.length() == 1 && f.second.abs() < 89 else {
          fail("Draft needs a single polygon and a valid angle")
        }
        let (bottom, top) = inset(
          outline,
          length * @math.tan(f.second * @math.PI / 180),
        )
        ["Loft", Json(bottom), Json(top.map(a => v(a.x, a.y, length)))]
      }
      Turn => {
        let profile = outline.map(e => (e.0, map_curve(e.1, meridian)))
        ["Revolved", Json(profile), Json(length), 64]
      }
      _ => ["Extrude", Json(outline), Json(length)]
    }
    built.push(Json::array(["Feature", Json(edge_name), form]))
  }
  if f.tool == Thin {
    guard cell.loops.length() == 1 && f.second > 0 else {
      fail("Use a positive polygon wall")
    }
    let (_, points) = inset(cell.loops[0], f.second)
    let edges = points.mapi((i, a) => {
      (
        "w" + i.to_string(),
        @brep.Curve::Line(a, points[(i + 1) % points.length()]),
      )
    })
    built.push(
      Json::array([
        "Feature",
        Json(part + "-wall"),
        ["Extrude", Json(edges), Json(length)],
      ]),
    )
  }
  let rawShape : Json = if built.length() > 1 {
    ["Cut", built[0], Json(built[1:].to_owned())]
  } else {
    built[0]
  }
  let place = { ..z, origin: z.origin.add(z.z.scale(offset)), }
  if place == @solid.identity() {
    rawShape
  } else {
    ["Transform", Json(place), rawShape]
  }
}

///|
// A construction line defines an in-plane revolution axis. Radius is
// measured to its right and the line's first point is the axial origin.
fn turn_axis(solved : @sketch.Layout) -> (@solid.Frame, @solid.Frame) {
  let mut a = v(0, 0, 0)
  let mut y = v(0, 1, 0)
  for e in solved.entities {
    if e.construction && e.shape is Line(_, _) {
      for (id, c) in solved.curves {
        if e.id == id {
          a = c.at(0)
          y = c.at(1).sub(a).unit()
        }
      }
      break
    }
  }
  let n = v(0, 0, 1)
  let x = y.cross(n)
  let meridian = @solid.Frame::{ origin: a, x, y, z: n, }
  ({ origin: a, x, y: y.cross(x), z: y, }, meridian.inverse())
}

///|
fn map_curve(c : @brep.Curve, f : @solid.Frame) -> @brep.Curve raise {
  match c {
    Line(a, b) => Line(f.point(a), f.point(b))
    Arc(a, x, y, t) => Arc(f.point(a), f.direction(x), f.direction(y), t)
    Bezier(a, b, c, d) => Bezier(f.point(a), f.point(b), f.point(c), f.point(d))
    _ => fail("Use a line, arc or cubic for revolution")
  }
}

///|
fn inset(
  loop_edges : Array[(String, @brep.Curve)],
  distance : Double,
) -> (Array[Vec], Array[Vec]) raise {
  let points = loop_edges.map(e => {
    guard e.1 is Line(a, _) else { fail("This wall needs a polygon") }
    a
  })
  let n = points.length()
  let moved = points.mapi((i, x) => {
    let u = x.sub(points[(i + n - 1) % n]).unit()
    let w = points[(i + 1) % n].sub(x).unit()
    guard u.cross(w).z > 1.0e-7 else {
      fail("Use a convex polygon for wall offsets")
    }
    x.add(v(0, 0, 1).cross(u.add(w)).scale(distance / (1 + u.dot(w))))
  })
  for i, a in moved {
    let j = (i + 1) % n
    guard moved[j].sub(a).dot(points[j].sub(points[i])) > 1.0e-8 else {
      fail("The wall consumes an edge")
    }
  }
  (points, moved)
}

///|
fn Timeline::make(t : Timeline, part : String, feature : Feature) -> Timeline {
  let id = t.next_id()
  let name = if feature.mode == Create { "part-" + id } else { part }
  let steps = t.steps.copy()
  steps.insert(t.cursor, {
    part: name,
    id,
    label: id,
    op: Build(feature),
    enabled: true,
    offset: None,
  })
  { ..t, steps, cursor: t.cursor + 1, }
}

///|
fn Studio::solid_preview(s : Studio, feature : Feature) -> Design raise {
  let name = if s.design.parts.get(s.tree) is Some(p) { p.id } else { "" }
  rebuild(s.design.timeline.make(name, feature), Some(s.design))
}
