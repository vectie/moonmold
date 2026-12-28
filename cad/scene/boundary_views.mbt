///|
priv struct DrawingProjection {
  mode : String
  views : Array[Json]
  mut sampled : Int32
}

///|
// Subdivide only after deciding visibility. Every transition survives
// as a stroke endpoint even if it is narrower than a display chord.
fn stroke_intervals(
  spans : Array[@brep.VisibilitySpan],
  project : (Vec) -> Vec,
) -> Array[ViewLine] {
  let lines : Array[ViewLine] = []
  for span in spans {
    let count = match span.curve {
      Line(_, _) => 1
      Arc(_, _, _, angle) => (angle * 64).ceil().to_int().max(8)
      Rational(net, _, _) => (net.poles.length() * 8).max(128)
      // The fitted ring contour already has tightly spaced knots.
      // Keep them in the stroke, even on a clipped interval.
      Trace(points) =>
        if span.face is Some(_) {
          points.length() / 3
        } else {
          (points.length() * 4).max(128)
        }
      Bezier(_, _, _, _) => 128
    }
    let range = span.end - span.start
    let knots = span.face is Some(_) && span.curve is Trace(_)
    let first = (span.start * count.to_double()).floor()
    let n = if knots {
      (span.end * count.to_double()).ceil().to_int() - first.to_int()
    } else {
      (range * count.to_double()).ceil().to_int().max(1)
    }
    let mut a = project(span.curve.at(span.start))
    for i in 1..<=n {
      let b = project(
        span.curve.at(
          if knots {
            ((first + i.to_double()) / count.to_double()).min(span.end)
          } else {
            span.start + range * i.to_double() / n.to_double()
          },
        ),
      )
      if (a.x - b.x).abs() + (a.y - b.y).abs() > 1.0e-10 {
        lines.push({ a, b, hidden: span.hidden, })
      }
      a = b
    }
  }
  lines
}

///|
fn DrawingProjection::lines(
  job : DrawingProjection,
  view : String,
  ids : Array[String],
  bodies : Array[@brep.Body],
  displays : Array[@brep.Display],
  project : (Vec) -> Vec,
) -> Array[ViewLine] raise {
  let eye = v(
    project(v(1, 0, 0)).z,
    project(v(0, 1, 0)).z,
    project(v(0, 0, 1)).z,
  )
  if job.mode == "mesh" {
    job.sampled += 1
    job.views.push({
      "view": view,
      "objects": ids,
      "toward": eye,
      "method": "display",
    })
    return visible_lines(displays, project)
  }
  let spans = @brep.visibility(bodies, eye) catch {
    err => {
      if job.mode == "boundary" {
        fail(
          "Boundary visibility unavailable for " +
          view +
          " / " +
          ids[0] +
          " / " +
          detail(err),
        )
      }
      job.sampled += 1
      job.views.push({
        "view": view,
        "objects": ids,
        "toward": eye,
        "method": "display",
        "reason": detail(err),
      })
      return visible_lines(displays, project)
    }
  }
  let intervals : Array[Json] = []
  for s in spans {
    let row : Map[String, Json] = {
      "object": Json(ids[s.body]),
      "hidden": Json(s.hidden),
      "start": Json(s.start),
      "end": Json(s.end),
      "from_mm": Json(s.curve.at(s.start)),
      "to_mm": Json(s.curve.at(s.end)),
    }
    if s.edge is Some(i) {
      row["edge"] = Json(i)
    }
    if s.face is Some(i) {
      row["face"] = Json(i)
      row["contour"] = Json(s.curve)
    }
    intervals.push(Json::object(row))
  }
  job.views.push({
    "view": view,
    "objects": ids,
    "toward": eye,
    "method": "boundary",
    "intervals": intervals,
  })
  stroke_intervals(spans, project)
}

///|
fn right_view(p : Vec) -> Vec {
  v(p.y, p.z, p.x)
}

///|
// A common scale and datum let a rear rail be traced from an opening
// in the plan to the corresponding front and end views.
fn DrawingPlan::orthographic(
  plan : DrawingPlan,
  job : DrawingProjection,
  ids : Array[String],
  bodies : Array[@brep.Body],
  displays : Array[@brep.Display],
) -> Sheet raise {
  let s = plan.sheet("Assembly   /   Orthographic views", "ASSEMBLY")
  let mut low = v(1.0e40, 1.0e40, 1.0e40)
  let mut high = low.scale(-1)
  for body in bodies {
    let (a, b) = body.bounds()
    low = lower_corner(low, a)
    high = upper_corner(high, b)
  }
  let mid = low.add(high).scale(0.5)
  let span = high.sub(low)
  let scale = (166.0 / span.x).min(72.0 / span.y.max(span.z))
  let top : Viewport = { x: 110, y: 87, u: mid.x, w: mid.y, scale, }
  let front : Viewport = { ..top, y: 188, w: mid.z, }
  let right : Viewport = { ..front, x: 310, u: mid.y, }
  s.line(210, 30, 210, 232, Guide)
  s.line(10, 132, 410, 132, Guide)
  s.line(10, 232, 410, 232, Guide)
  s.label(18, 41, "01   PLAN", 3.6, Measure)
  s.label(18, 143, "02   FRONT", 3.6, Measure)
  s.label(218, 143, "03   RIGHT", 3.6, Measure)
  s.label(218, 41, "VISIBILITY", 3.6, Measure)
  for
    i, entry in [
      ("assembly-plan", "PLAN", top_view, top),
      ("assembly-front", "FRONT", front_view, front),
      ("assembly-right", "RIGHT", right_view, right),
    ] {
    let (key, title, project, frame) = entry
    let before = job.sampled
    let lines = job.lines(key, ids, bodies, displays, project)
    frame.paint(s, lines, dashed=true)
    let y = 61.0 + i.to_double() * 15
    s.label(218, y, title, 3.6, Object)
    s.label(
      282,
      y,
      if job.sampled == before {
        "TRIMMED BOUNDARIES"
      } else {
        "DISPLAY MESH"
      },
      3.6,
      Border,
    )
    s.line(218, y + 5, 402, y + 5, Guide)
  }
  s.line(218, 115, 238, 115, Object)
  s.label(244, 116, "VISIBLE", 3.2, Border)
  s.line(310, 115, 330, 115, Hidden)
  s.label(336, 116, "HIDDEN", 3.2, Border)
  s.label(18, 244, "PAPER / MODEL   " + dimension_text(scale), 3.2, Border)
  s.label(
    218,
    244,
    "REVIEW ONLY   /   World placement   /   Do not scale",
    3.2,
    Border,
  )
  s
}
