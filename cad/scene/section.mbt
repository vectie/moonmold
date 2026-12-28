///|
// Project the model bounds along the authored direction. The fraction
// follows a part edit, independently of display density or mesh extrema.
priv struct DrawingSection {
  right : Vec
  normal : Vec
  up : Vec
  offset : Double
  auxiliary : Bool
}

///|
fn section_normal(direction : Vec) -> Vec raise {
  let scale = direction.x.abs().max(direction.y.abs()).max(direction.z.abs())
  guard scale > 0 && scale.is_finite() else { fail("Invalid section normal") }
  let n = v(direction.x / scale, direction.y / scale, direction.z / scale)
  guard n.length().is_finite() else { fail("Invalid section normal") }
  n.unit()
}

///|
fn projected_range(lo : Vec, hi : Vec, axis : Vec) -> (Double, Double) {
  let a = lo.x * axis.x
  let b = hi.x * axis.x
  let c = lo.y * axis.y
  let d = hi.y * axis.y
  let e = lo.z * axis.z
  let f = hi.z * axis.z
  (a.min(b) + c.min(d) + e.min(f), a.max(b) + c.max(d) + e.max(f))
}

///|
fn drawing_section(
  lo : Vec,
  hi : Vec,
  fraction : Double,
  direction : Vec?,
  offset? : Double,
) -> DrawingSection {
  let normal = direction.unwrap_or(v(0, 1, 0))
  let horizontal = normal.cross(v(0, 0, 1))
  let right = if horizontal.length() > 1.0e-9 {
    horizontal.unit()
  } else {
    normal.cross(v(0, 1, 0)).unit()
  }
  let (low, high) = projected_range(lo, hi, normal)
  {
    right,
    normal,
    up: right.cross(normal).unit(),
    offset: offset.unwrap_or(low + (high - low) * fraction),
    auxiliary: direction is Some(_),
  }
}

///|
fn DrawingSection::project(cut : DrawingSection, p : Vec) -> Vec {
  v(p.dot(cut.right), p.dot(cut.normal), p.dot(cut.up))
}

///|
// Auxiliary view looks down the section's up axis. The trace is
// horizontal in this view even when neither plan nor front sees it edge-on.
fn DrawingSection::locator(
  cut : DrawingSection,
  s : Sheet,
  lines : Array[ViewLine],
  lo : Vec,
  hi : Vec,
) -> Unit {
  let (a, b) = projected_range(lo, hi, cut.right)
  let (c, d) = projected_range(lo, hi, cut.normal)
  let view : Viewport = {
    x: 371,
    y: 80,
    u: (a + b) / 2,
    w: (c + d) / 2,
    scale: (46.0 / (b - a)).min(52.0 / (d - c)),
  }
  view.paint(s, lines.filter(l => !l.hidden))
  let y = view.map(v(0, cut.offset, 0)).y
  if cut.offset < c || cut.offset > d {
    s.label(341, 122, "OUTSIDE THIS PART", 3, Measure)
  } else {
    s.line(343, y, 399, y, Measure)
    for x in [343.0, 399] {
      s.line(x, y + 7, x, y, Measure)
      s.line(x - 1.2, y + 2.4, x, y, Measure)
      s.line(x + 1.2, y + 2.4, x, y, Measure)
      s.label(x - 1, y + 11, "A", 3, Measure)
    }
  }
  s.line(335, 30, 335, 132, Guide)
  s.label(341, 41, "CUT LOCATION", 3.6, Measure)
  let n = cut.normal
  let dir = "N [" +
    dimension_text(n.x) +
    ", " +
    dimension_text(n.y) +
    ", " +
    dimension_text(n.z) +
    "]"
  s.label(
    218,
    124,
    dir + "    D = " + dimension_text(cut.offset) + " mm",
    3.2,
    Border,
  )
}

///|
// Keep a common coordinate system for all components. Apply parity to
// each body separately so overlapping material is never erased.
fn DrawingPlan::assembly_sections(
  plan : DrawingPlan,
  ids : Array[String],
  cut : DrawingSection,
  paths : Array[SectionPath],
  sheets : Array[Sheet],
) -> Json raise {
  let mut low = v(1.0e100, 1.0e100, 0)
  let mut high = v(-1.0e100, -1.0e100, 0)
  for path in paths {
    for (a, b) in path.lines {
      low = lower_corner(low, lower_corner(a, b))
      high = upper_corner(high, upper_corner(a, b))
    }
  }
  let hit_ids = []
  let missed_ids = []
  for i, id in ids {
    if paths[i].lines.is_empty() {
      missed_ids.push(id)
    } else {
      hit_ids.push(id)
    }
  }
  let any = !hit_ids.is_empty()
  let fit = if any {
    (232.0 / (high.x - low.x)).min(150.0 / (high.y - low.y))
  } else {
    1.0
  }
  let frame : Viewport = {
    x: 142,
    y: 145,
    u: (high.x + low.x) / 2,
    w: (high.y + low.y) / 2,
    scale: fit,
  }
  let first = sheets.length() + 1
  for page in 0..<((ids.length() + 11) / 12) {
    let s = plan.sheet("Assembly   /   Section A-A", "ASSEMBLY")
    s.label(
      18,
      42,
      "SHARED PLANE   /   D = " + dimension_text(cut.offset) + " mm",
      3.6,
      Measure,
    )
    let n = cut.normal
    s.label(
      18,
      50,
      "N [" +
      dimension_text(n.x) +
      ", " +
      dimension_text(n.y) +
      ", " +
      dimension_text(n.z) +
      "]",
      3.2,
      Border,
    )
    s.line(273, 30, 273, 253, Guide)
    s.label(281, 42, "PART   /   AT PLANE", 3.6, Measure)
    if !any {
      s.label(114, 139, "NO MATERIAL AT CUT", 3.6, Measure)
    }
    for i, path in paths {
      if path.lines.is_empty() {
        continue
      }
      frame.hatch(s, path, reverse=i % 2 == 1, radius=68)
    }
    let leaders : Array[(Int32, Vec)] = []
    for i in (page * 12)..<((page + 1) * 12).min(ids.length()) {
      let y = 56.0 + (i % 12).to_double() * 15
      let hit = !paths[i].lines.is_empty()
      s.label(281, y, (i + 1).to_string(), 3.3, Measure)
      s.label(293, y, short_label(ids[i], 39), 3.3, Object)
      if hit {
        let mut anchor = paths[i].lines[0].0
        for (a, b) in paths[i].lines {
          if a.y > anchor.y {
            anchor = a
          }
          if b.y > anchor.y {
            anchor = b
          }
        }
        leaders.push((i, frame.map(anchor)))
        let slope = if i % 2 == 1 { 1.0 } else { -1.0 }
        for k in 0..<4 {
          let x = 377.0 + 3 * k.to_double()
          s.line(x, y - 1 - 2 * slope, x + 4, y - 1 + 2 * slope, Measure)
        }
      }
      s.label(392, y, if hit { "CUT" } else { "MISS" }, 3.1, Measure)
      s.line(282, y + 5, 402, y + 5, Guide)
    }
    // Label from left to right above the geometry. Reserve space for
    // each remaining label when several components have the same X.
    leaders.sort_by((a, b) => a.1.x.compare(b.1.x))
    let mut left = 24.0
    for j, entry in leaders {
      let (index, point) = entry
      let right = 258.0 - (leaders.length() - j - 1).to_double() * 18
      let x = point.x.clamp(min=left, max=right)
      left = x + 18
      let text = (index + 1).to_string()
      s.label(x - text.length().to_double() * 1.05, 61, text, 3.5, Measure)
      s.line(x - 4, 63, x + 4, 63, Measure)
      s.line(x, 63, point.x, point.y, Measure)
    }
    s.label(
      18,
      243,
      "REVIEW ONLY   /   PAPER / MODEL   " +
      dimension_text(fit) +
      (if paths.all(path => path.loops is Some(_)) {
        "   /   Boundary sections"
      } else if paths.any(path => path.loops is Some(_)) {
        "   /   Mixed sections"
      } else {
        "   /   Sampled sections"
      }),
      3.2,
      Border,
    )
    sheets.push(s)
  }
  {
    "first_page": first,
    "last_page": sheets.length(),
    "normal": cut.normal,
    "offset_mm": cut.offset,
    "right": cut.right,
    "up": cut.up,
    "cut": hit_ids,
    "missed": missed_ids,
  }
}
