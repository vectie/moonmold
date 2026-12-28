///|
priv struct SectionPath {
  cut : DrawingSection
  lines : Array[(Vec, Vec)]
  loops : Array[@brep.SectionLoop]?
  reason : String?
}

///|
// Only the paper outline uses chords. Hatch intersections, areas and
// the downloadable profile all refer to the original spatial curves.
fn DrawingSection::path(
  cut : DrawingSection,
  id : String,
  body : @brep.Body,
  display : @brep.Display,
  policy : String,
) -> SectionPath raise {
  fn sampled(reason : String?) -> SectionPath {
    { cut, lines: cut_view(display.mesh, cut), loops: None, reason, }
  }
  if policy == "mesh" {
    return sampled(None)
  }
  let loops = body.section(cut.normal, cut.offset) catch {
    err => {
      let why = detail(err)
      if policy == "boundary" {
        fail("Boundary section unavailable for " + id + " / " + why)
      }
      return sampled(Some(why))
    }
  }
  let lines = []
  fn pos(p : Vec) {
    v(p.dot(cut.right), p.dot(cut.up), 0)
  }
  for w in loops {
    for j, e in w.edges {
      let steps = match e.curve {
        Line(_, _) => 1
        Arc(_, _, _, angle) => (angle * 64).ceil().to_int().max(8)
        Trace(ps) => ps.length() / 3
        Bezier(_, _, _, _) => 128
        Rational(net, _, _) => (net.poles.length() * 8).max(128)
      }
      let mut a = pos(e.curve.at(0))
      for i in 1..<=steps {
        let b = if i == steps {
          pos(w.edges[(j + 1) % w.edges.length()].curve.at(0))
        } else {
          pos(e.curve.at(i.to_double() / steps.to_double()))
        }
        lines.push((a, b))
        a = b
      }
    }
  }
  { cut, lines, loops: Some(loops), reason: None, }
}

///|
fn SectionPath::record(path : SectionPath) -> Json {
  let cut = path.cut
  let fields : Map[String, Json] = {
    "normal": Json(cut.normal),
    "offset_mm": Json(cut.offset),
    "right": Json(cut.right),
    "up": Json(cut.up),
    "intersects": Json(!path.lines.is_empty()),
  }
  if path.loops is Some(loops) {
    fields["method"] = "boundary"
    fields["loops"] = Json(loops)
    fields["area_mm2"] = Json(
      loops.fold(init=0.0, (a, w) => a + w.signed_area_mm2),
    )
  } else if path.reason is Some(why) {
    fields["method"] = "display"
    fields["reason"] = Json(why)
  }
  Json::object(fields)
}
