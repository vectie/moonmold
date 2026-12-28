///|
priv struct SectionPath {
  cut : DrawingSection
  lines : Array[(Vec, Vec)]
  loops : Array[@brep.SectionLoop]?
  contacts : Array[@brep.SectionContact]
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
    {
      cut,
      lines: cut_view(display.mesh, cut),
      loops: None,
      contacts: [],
      reason,
    }
  }
  if policy == "mesh" {
    return sampled(None)
  }
  let (loops, contacts) = body.section_with_contacts(cut.normal, cut.offset) catch {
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
      let chord = if e.curve is Rational(net, a, b) {
        section_chords(net, a, b)
      } else {
        []
      }
      let steps = match e.curve {
        Line(_, _) => 1
        Arc(_, _, _, angle) => (angle * 64).ceil().to_int().max(8)
        Trace(ps) => ps.length() / 3
        Bezier(_, _, _, _) => 128
        Rational(_, _, _) => chord.length()
      }
      let mut a = pos(e.curve.at(0))
      for i in 1..<=steps {
        let b = if i == steps {
          pos(w.edges[(j + 1) % w.edges.length()].curve.at(0))
        } else if !chord.is_empty() {
          pos(chord[i - 1])
        } else {
          pos(e.curve.at(i.to_double() / steps.to_double()))
        }
        lines.push((a, b))
        a = b
      }
    }
  }
  { cut, lines, loops: Some(loops), contacts, reason: None, }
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
    if !path.contacts.is_empty() {
      fields["contacts"] = Json(path.contacts)
    }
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

///|
// Every pole of a positive-weight Bezier span inside a convex
// tube around the chord puts the entire span inside that tube.
// Use the size of the trimmed edge, independent of knot count or
// degree elevation. The caller replaces the last point by the
// exact start vertex of the next edge.
fn section_chords(
  net : @nurbs.Curve,
  a : Double,
  b : Double,
) -> Array[Vec] raise {
  let spans = net.spans(a, b)
  guard spans.length() > 0 else { fail("Empty section edge") }
  let start = spans[0].2[0].point
  let mut extent = 0.0
  for (_, _, row) in spans {
    for p in row {
      extent = extent.max(p.point.sub(start).length())
    }
  }
  let tolerance = extent / 24000
  let out = []
  fn add(row : Array[@nurbs.Pole], depth : Int32) -> Unit raise {
    let p = row[0].point
    let q = row[row.length() - 1].point
    let d = q.sub(p)
    let len = d.dot(d)
    if len > 0 &&
      row.all(k => {
        let w = k.point.sub(p)
        let t = (w.dot(d) / len).clamp(min=0, max=1)
        w.sub(d.scale(t)).length() <= tolerance
      }) {
      out.push(q)
      return
    }
    if row.all(r => r.point == p) {
      return
    }
    guard depth > 0 else { fail("Cannot bound section outline") }
    let (left, right) = @nurbs.curve(@nurbs.bezier(row.length() - 1), row).split(
      0.5,
    )
    add(left.poles, depth - 1)
    add(right.poles, depth - 1)
  }
  for (_, _, row) in spans {
    add(row, 24)
  }
  out
}
