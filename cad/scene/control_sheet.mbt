///|
// Draw the characteristic with native strokes so every export has
// the same mark, independent of fonts or Unicode support.
fn Sheet::characteristic(s : Sheet, rule : SurfaceRule) -> Unit {
  fn line(a : Double, b : Double, c : Double, d : Double) {
    s.line(32 + a, 47 + b, 32 + c, 47 + d, Object)
  }
  fn arc(r : Double, turns : Int32) {
    let mut x = r
    let mut y = 0.0
    for i in 1..<=turns {
      let t = @math.PI * i.to_double() / 24
      let u = r * @math.cos(t)
      let w = -r * @math.sin(t)
      line(x, y, u, w)
      x = u
      y = w
    }
  }
  match rule {
    Profile => {
      arc(5, 24)
      line(-7, 0, 7, 0)
    }
    Flatness => {
      line(-7, 3, 3, 3)
      line(3, 3, 7, -3)
      line(7, -3, -3, -3)
      line(-3, -3, -7, 3)
    }
    Cylindricity => {
      arc(4, 48)
      line(-7, 4, -3, -4)
      line(3, 4, 7, -4)
    }
    Parallelism => {
      line(-5, 5, 0, -5)
      line(0, 5, 5, -5)
    }
    Perpendicularity => {
      line(-6, 4, 6, 4)
      line(0, 4, 0, -5)
    }
    Angularity(_) => {
      line(-6, 4, 6, 4)
      line(-6, 4, 3, -5)
    }
  }
}

///|
// A locator is a wire projection with the complete trim of one face
// overlaid. Draw the entire part at left, isolate the trim at right
// for controls with no datum. Never use this display for resolution.
fn Sheet::locate_surface(
  sheet : Sheet,
  body : @brep.Body,
  display : @brep.Display,
  members : Array[Int32],
  right~ : Bool,
  isolated~ : Bool,
) -> Unit {
  let face = body.faces[members[0]]
  let edges = Map([])
  for index in members {
    for loop_ in body.faces[index].loops {
      for use_ in loop_ {
        edges[use_.edge] = true
      }
    }
  }
  let points = if isolated && plane_direction(face) is Some(n) {
    let axis = if n.x.abs() < 0.9 { v(1, 0, 0) } else { v(0, 1, 0) }
    let y = n.cross(axis).unit()
    let x = y.cross(n)
    display.mesh.vertices.map(p => v(x.dot(p), y.dot(p), 0))
  } else if isolated {
    display.mesh.vertices.map(p => iso_view(v(-p.y, p.x, p.z)))
  } else {
    display.mesh.vertices.map(iso_view)
  }
  let mut lo = points[display.paths[face.loops[0][0].edge][0]]
  let mut hi = lo
  for j, path in display.paths {
    if !isolated || edges.contains(j) {
      for k in path {
        lo = lower_corner(lo, points[k])
        hi = upper_corner(hi, points[k])
      }
    }
  }
  let view : Viewport = {
    x: if right {
      308
    } else {
      112
    },
    y: 151,
    u: (hi.x + lo.x) / 2,
    w: (hi.y + lo.y) / 2,
    scale: (162.0 / (hi.x - lo.x).max(1.0e-7)).min(
      124.0 / (hi.y - lo.y).max(1.0e-7),
    ),
  }
  for highlight in [false, true] {
    if isolated && !highlight {
      continue
    }
    for j, path in display.paths {
      if edges.contains(j) == highlight {
        for k in 1..<path.length() {
          let a = view.map(points[path[k - 1]])
          let b = view.map(points[path[k]])
          sheet.line(
            a.x,
            a.y,
            b.x,
            b.y,
            if highlight {
              CutLine
            } else {
              Guide
            },
          )
        }
      }
    }
  }
}

///|
fn DrawingPlan::control_sheets(
  plan : DrawingPlan,
  part : Component,
  body : @brep.Body,
  display : @brep.Display,
  entries : Array[ResolvedControl],
  sheets : Array[Sheet],
) -> Array[Json] {
  let rows : Array[Json] = []
  for i, c in entries {
    let name = "G" + (i + 1).to_string()
    let t = c.source
    let width = limit_text(t.zone_mm)
    let s = plan.sheet(
      "Surface control   /   " + name + "   /   " + short_label(part.id, 38),
      short_label(part.material, 40),
    )
    s.box(18, 37, if c.reference is Some(_) { 112 } else { 88 }, 20, Object)
    s.line(46, 37, 46, 57, Object)
    s.characteristic(t.rule)
    s.label(51, 49, width, 4, Object)
    if c.datum_label is Some(label) {
      s.line(106, 37, 106, 57, Object)
      s.label(111, 49, label, 4, Object)
    }
    let title = if t.rule is Angularity(deg) {
      "Angularity   /   Basic " + limit_text(deg) + " deg"
    } else if t.rule is Profile {
      "Surface profile"
    } else {
      t.rule.name()
    }
    s.label(142, 44, title, 4.4, Measure)
    let description = match t.rule {
      Profile =>
        "Equal offsets about the nominal surface   /   +/- " +
        limit_text(t.zone_mm / 2) +
        " mm"
      Cylindricity => "Radial width between coaxial cylinders"
      Flatness => "Width between two parallel planes"
      _ => "Width between two planes oriented to the marked datum"
    }
    s.label(142, 53, description, 3.4, Border)
    s.line(18, 65, 402, 65, Border)
    s.line(210, 65, 210, 230, Guide)
    s.label(18, 76, "01   CONTROLLED FACE", 3.8, Measure)
    s.locate_surface(body, display, c.members, right=false, isolated=false)
    let caption = short_label(
      c.members.map(j => face_caption(body, j)).join(" + "),
      80,
    )
    s.label(18, 227, caption, 3.2, Object)
    let other = c.reference.unwrap_or(c.target)
    let right = if c.datum_label is Some(label) {
      "02   DATUM FACE   /   " + label
    } else {
      "02   ISOLATED BOUNDARY"
    }
    s.label(219, 76, right, 3.8, Measure)
    s.locate_surface(
      body,
      display,
      if c.reference is Some(j) {
        [j]
      } else {
        c.members
      },
      right=true,
      isolated=c.reference is None,
    )
    s.label(
      219,
      227,
      if c.reference is None {
        caption
      } else {
        face_caption(body, other)
      },
      3.2,
      Object,
    )
    s.line(18, 232, 402, 232, Guide)
    s.label(
      18,
      244,
      "REVIEW ONLY   /   Heavy lines locate face boundaries   /   Sampled wire views   /   No inspection result",
      3.2,
      Border,
    )
    let sources = []
    for j in c.members {
      sources.append(body.faces[j].sources)
    }
    let row : Map[String, Json] = {
      "ref": Json(name),
      "page": Json(sheets.length() + 1),
      "control": Json(t),
      "face_sources": Json(sources),
    }
    if c.datum_label is Some(id) &&
      c.reference is Some(j) &&
      c.angle is Some(deg) {
      row["datum_id"] = Json(id)
      row["datum_sources"] = Json(body.faces[j].sources)
      row["nominal_angle_deg"] = Json(deg)
    }
    rows.push(Json::object(row))
    sheets.push(s)
  }
  rows
}

///|
// Vector files use the sheet's portable text repertoire. Keep every
// original name in the report even if the caption needs a face number.
fn face_caption(body : @brep.Body, index : Int32) -> String {
  let title = body.faces[index].sources.join(" + ")
  for c in title {
    if !(c is (' '..<='~')) || c is ('<' | '>' | '&') {
      return "Face " + (index + 1).to_string()
    }
  }
  short_label(title, 80)
}

///|
/// Diagnostic only. Show both revised boundaries and their current
/// angle even while the invalid draft has no deliverable drawing pages.
pub fn DrawingReview::angle_preview(
  r : DrawingReview,
  object : String,
) -> String raise {
  guard r.objects.search_by(id => id == object) is Some(i) else {
    fail("Control part")
  }
  let body = r.bodies[i]
  for j, c in r.controls {
    if c.object != object || r.control_issues.get(j) != Some("angle") {
      continue
    }
    guard c.datum is Some(d) && c.rule.angle() is Some(wanted) else {
      fail("Control datum")
    }
    let a = body.locate("part", c.face)
    let b = body.locate("part", d)
    let now = r.basic_angle(object, c.face, d)
    let s : Sheet = { lines: [], labels: [], }
    let display = body.display(density=64)
    s.label(18, 25, "ANGLE CHANGE   /   " + short_label(object, 38), 6, Object)
    s.label(18, 42, "REQUIRED   " + limit_text(wanted) + " deg", 4.6, Border)
    s.label(219, 42, "MODEL   " + limit_text(now) + " deg", 4.6, Measure)
    s.line(18, 56, 402, 56, Border)
    s.label(18, 72, "CONTROLLED FACE", 4, Measure)
    s.label(219, 72, "DATUM FACE", 4, Measure)
    s.locate_surface(body, display, [a], right=false, isolated=false)
    s.locate_surface(body, display, [b], right=true, isolated=false)
    s.label(18, 229, face_caption(body, a), 3.2, Object)
    s.label(219, 229, face_caption(body, b), 3.2, Object)
    s.line(18, 244, 402, 244, Guide)
    s.label(
      18,
      263,
      "UNRESOLVED   /   Revised geometry only   /   No drawing issued",
      4,
      Border,
    )
    return s.svg()
  }
  fail("Control angle")
}
