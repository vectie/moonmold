///|
#derive(ToJson, FromJson)
priv struct DetailPick {
  object : String
  reference : @brep.Reference
}

///|
#derive(ToJson, FromJson)
priv struct DrawingPlan {
  schema : String
  number : String
  revision : String
  scene : Scene
  section_fraction : Double
  details : Array[DetailPick]
}

///|
priv struct Item {
  material : String
  geometry : Json
  ids : Array[String]
  volume : Double
}

///|
fn DrawingPlan::sheet(
  plan : DrawingPlan,
  title : String,
  part : String,
) -> Sheet {
  let s : Sheet = { lines: [], labels: [], }
  s.box(10, 10, 400, 277, Border)
  s.label(18, 24, title, 6.2, Object)
  s.label(350, 23, "MOONMOLD   /   A3", 4, Measure)
  s.line(10, 30, 410, 30, Border)
  s.line(10, 253, 410, 253, Border)
  for x in [183.0, 276, 338] {
    s.line(x, 253, x, 287, Border)
  }
  s.label(18, 263, "DOCUMENT   /   " + plan.number, 3.2, Measure)
  s.label(18, 277, part, 5.1, Object)
  s.label(190, 263, "REVISION", 3.2, Measure)
  s.label(190, 277, plan.revision, 5.1, Object)
  s.label(283, 263, "UNITS", 3.2, Measure)
  s.label(283, 277, "mm", 5.1, Object)
  s.label(345, 263, "SHEET", 3.2, Measure)
  s
}

///|
fn short_label(s : String, n : Int32) -> String {
  if s.length() <= n {
    s
  } else {
    s[:n - 3].to_owned() + "..."
  }
}

///|
fn unplaced(f : Form) -> Json {
  match f {
    Transform(_, c) | Move(_, c) | Dimensioned(_, c) => unplaced(c)
    _ => Json(f)
  }
}

///|
fn bill(
  parts : Array[Component],
  bodies : Array[@brep.Body],
) -> Array[Item] raise {
  let groups : Array[Item] = []
  for i, p in parts {
    let geometry = unplaced(p.shape)
    let volume = bodies[i].properties().volume_mm3
    if groups.search_by(g => g.material == p.material && g.geometry == geometry)
      is Some(j) {
      groups[j].ids.push(p.id)
    } else {
      groups.push({ material: p.material, geometry, ids: [p.id], volume, })
    }
  }
  groups
}

///|
fn DrawingPlan::overview(
  plan : DrawingPlan,
  lines : Array[ViewLine],
  groups : Array[Item],
  page : Int32,
) -> Sheet raise {
  let s = plan.sheet("Assembly   /   Parts list", "ASSEMBLY")
  guard !lines.is_empty() else { fail("No visible assembly edges") }
  let mut low = lines[0].a
  let mut high = low
  for l in lines {
    low = lower_corner(low, lower_corner(l.a, l.b))
    high = upper_corner(high, upper_corner(l.a, l.b))
  }
  let scale = (192.0 / (high.x - low.x)).min(174.0 / (high.y - low.y))
  let iso : Viewport = {
    x: 121,
    y: 137,
    u: (high.x + low.x) / 2,
    w: (high.y + low.y) / 2,
    scale,
  }
  iso.paint(s, lines.filter(l => !l.hidden))
  s.line(232, 30, 232, 253, Guide)
  s.label(18, 41, "01   ISOMETRIC", 3.6, Measure)
  s.label(
    18,
    243,
    "REVIEW ONLY   /   Derived views   /   Do not scale",
    3.2,
    Border,
  )
  s.label(240, 41, "02   BILL OF MATERIALS", 3.6, Measure)
  for
    (x, t) in [
      (240.0, "ITEM"),
      (255, "FIRST ID"),
      (305, "MATERIAL"),
      (353, "QTY"),
      (371, "UNIT MM3"),
    ] {
    s.label(x, 56, t, 3, Measure)
  }
  s.line(240, 60, 403, 60, Border)
  for i in (page * 14)..<((page + 1) * 14).min(groups.length()) {
    let g = groups[i]
    let y = 69.0 + (i % 14).to_double() * 12
    s.label(240, y, (i + 1).to_string(), 3.3, Object)
    s.label(255, y, short_label(g.ids[0], 23), 3.3, Object)
    s.label(305, y, short_label(g.material, 21), 3.3, Object)
    s.label(353, y, g.ids.length().to_string(), 3.3, Object)
    s.label(371, y, short_label(dimension_text(g.volume), 16), 3.1, Object)
    s.line(240, y + 3, 403, y + 3, Guide)
  }
  s.label(
    240,
    243,
    "Quantities by local source geometry and material",
    3.1,
    Border,
  )
  s
}

///|
fn DrawingPlan::views(
  plan : DrawingPlan,
  p : Component,
  b : @brep.Body,
  display : @brep.Display,
  cut : DrawingSection,
  path : SectionPath,
  limits : Array[DrawingTolerance],
  job : DrawingProjection,
) -> Sheet? raise {
  let s = plan.sheet(
    "Part   /   " + short_label(p.id, 54),
    short_label(p.material, 40),
  )
  let (lo, hi) = b.bounds()
  let span = hi.sub(lo)
  let scale = (136.0 / span.x).min(60.0 / span.y.max(span.z))
  let mid = lo.add(hi).scale(0.5)
  let top : Viewport = { x: 102, y: 80, u: mid.x, w: mid.y, scale, }
  let front : Viewport = { ..top, y: 188, w: mid.z, }
  let at = cut.offset
  let before = job.sampled
  let top_edges = job.lines("plan", [p.id], [b], [display], top_view)
  top.paint(s, top_edges, dashed=job.mode != "mesh")
  front.paint(
    s,
    job.lines("front", [p.id], [b], [display], front_view),
    dashed=job.mode != "mesh",
  )

  let width = if cut.auxiliary { 100.0 } else { 136.0 }
  let mut section : Viewport = {
    ..front,
    x: if cut.auxiliary {
      272
    } else {
      300
    },
    y: 80,
  }
  let sections = path.lines
  if !sections.is_empty() {
    let mut a = sections[0].0
    let mut b = a
    for (p, q) in sections {
      a = lower_corner(a, lower_corner(p, q))
      b = upper_corner(b, upper_corner(p, q))
    }
    let fit = (width / (b.x - a.x)).min(60.0 / (b.y - a.y))
    if fit.is_finite() {
      section = {
        ..section,
        u: (a.x + b.x) / 2,
        w: (a.y + b.y) / 2,
        scale: fit,
      }
    }
  }
  section.hatch(s, path)
  let (a, c) = (top.map(lo), top.map(hi))
  let bottom = front.map(front_view(lo))
  let upper = front.map(front_view(hi))
  // A detail centred on an outline extends past the part. Keep plan
  // dimensions outside its frame, including the ticks at both ends.
  let detail_half = 34.0
  let magnification = 3.0
  let radius = detail_half / magnification
  let clearance = radius + 3
  fn tag(axis : String) {
    match limits.search_by(t => t.dimension == axis) {
      Some(i) => " T" + (i + 1).to_string()
      None => ""
    }
  }
  s.dimension(a, v(c.x, a.y, 0), v(0, clearance, 0), span.x, suffix=tag("X"))
  s.dimension(v(c.x, a.y, 0), c, v(clearance, 0, 0), span.y, suffix=tag("Y"))
  s.dimension(
    v(upper.x, bottom.y, 0),
    upper,
    v(8, 0, 0),
    span.z,
    suffix=tag("Z"),
  )
  if cut.auxiliary {
    cut.locator(
      s,
      job.lines("locator", [p.id], [b], [display], point => cut.project(point)),
      lo,
      hi,
    )
  } else {
    let y = top.map(v(0, at, 0)).y
    s.line(a.x - 5, y, c.x + 5, y, Measure)
    s.label(a.x - 10, y + 1, "A", 3.4, Measure)
  }
  s.line(210, 30, 210, 231, Guide)
  s.line(10, 132, 410, 132, Guide)
  s.label(18, 41, "01   PLAN", 3.6, Measure)
  s.label(
    218,
    41,
    (if cut.auxiliary {
      "02   SECTION A-A     PAPER / MODEL   "
    } else {
      "02   SECTION A-A     Y = " + dimension_text(at) + "     PAPER / MODEL   "
    }) +
    dimension_text(section.scale),
    3.6,
    Measure,
  )
  s.label(18, 143, "03   FRONT", 3.6, Measure)
  // The centre of a channel or curved rail is often empty. Anchor the
  // default enlargement on the closest projected outline or feature.
  let mut focus = mid
  let mut best = 1.0e100
  for e in top_edges {
    if e.hidden {
      continue
    }
    let d = e.b.sub(e.a)
    let length = d.x * d.x + d.y * d.y
    if length <= 1.0e-16 {
      continue
    }
    let t = ((mid.x - e.a.x) * d.x + (mid.y - e.a.y) * d.y) / length
    let p = e.a.add(d.scale(t.clamp(min=0, max=1)))
    let r = (p.x - mid.x) * (p.x - mid.x) + (p.y - mid.y) * (p.y - mid.y)
    if r < best {
      best = r
      focus = p
    }
  }
  let mut label = "OUTLINE"
  // Prefer a bounded circular feature over an arbitrary straight span.
  for edge in b.edges {
    if edge.curve is Arc(o, x, y, a) &&
      a >= @math.PI / 2 &&
      x.z.abs() < 1.0e-7 &&
      y.z.abs() < 1.0e-7 &&
      x.length() * scale <= 10 &&
      y.length() * scale <= 10 {
      focus = o
      label = "FEATURE"
      break
    }
  }
  for pick in plan.details {
    if pick.object == p.id {
      focus = b.datum("part", pick.reference).frame.origin
      label = "REFERENCE"
    }
  }
  let zoom : Viewport = {
    x: 300,
    y: 189,
    u: focus.x,
    w: focus.y,
    scale: scale * magnification,
  }
  zoom.paint(s, top_edges, half=detail_half, dashed=job.mode != "mesh")
  if !s.lines.any(l => {
      l.ink is Object &&
      (l.a.x - zoom.x).abs() <= detail_half + 0.01 &&
      (l.a.y - zoom.y).abs() <= detail_half + 0.01
    }) {
    if label == "REFERENCE" {
      return None
    }
    fail("Detail lies outside the visible outline of " + p.id)
  }
  s.box(
    zoom.x - detail_half,
    zoom.y - detail_half,
    detail_half * 2,
    detail_half * 2,
    Guide,
  )
  let q = top.map(focus)
  s.box(q.x - radius, q.y - radius, radius * 2, radius * 2, Guide)
  s.label(
    218,
    143,
    "04   DETAIL   /   " + label + "   /   3x PLAN",
    3.6,
    Measure,
  )
  s.line(10, 231, 410, 231, Guide)
  s.label(
    18,
    244,
    "PAPER / MODEL   " + dimension_text(scale) + "     VISIBLE",
    3.2,
    Border,
  )
  s.line(95, 243, 111, 243, Object)
  s.label(118, 244, "HIDDEN", 3.2, Border)
  s.line(134, 243, 150, 243, Hidden)
  s.label(
    218,
    244,
    if job.mode == "mesh" && path.loops is None {
      "REVIEW ONLY   /   Sampled views   /   Dimensions from model"
    } else {
      let label = if job.mode == "mesh" || before != job.sampled {
        "REVIEW ONLY   /   Includes display visibility"
      } else {
        "REVIEW ONLY   /   Boundary visibility"
      }
      label +
      (if path.loops is Some(_) {
        "   /   Boundary section"
      } else {
        "   /   Sampled section"
      })
    },
    3.2,
    Border,
  )
  Some(s)
}
