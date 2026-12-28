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
    offset: low + (high - low) * fraction,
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
  display : @brep.Display,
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
  view.paint(
    s,
    visible_lines([display], p => cut.project(p)).filter(l => !l.hidden),
  )
  let y = view.map(v(0, cut.offset, 0)).y
  s.line(343, y, 399, y, Measure)
  for x in [343.0, 399] {
    s.line(x, y + 7, x, y, Measure)
    s.line(x - 1.2, y + 2.4, x, y, Measure)
    s.line(x + 1.2, y + 2.4, x, y, Measure)
    s.label(x - 1, y + 11, "A", 3, Measure)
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
