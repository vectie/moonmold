///|
/// A3 paper-space graphics, with the same hidden line engine as guided sheets.
pub struct Paper {
  priv sheet : Sheet
}

///|
pub fn Paper::new() -> Paper {
  { sheet: { lines: [], labels: [], }, }
}

///|
pub fn Paper::line(
  p : Paper,
  x : Double,
  y : Double,
  u : Double,
  w : Double,
) -> Unit {
  p.sheet.line(x, y, u, w, Measure)
}

///|
pub fn Paper::box(
  p : Paper,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
) -> Unit {
  p.sheet.box(x, y, w, h, Border)
}

///|
pub fn Paper::label(
  p : Paper,
  x : Double,
  y : Double,
  text : String,
  size : Double,
) -> Unit raise {
  guard !text.is_empty() &&
    text.to_array().every(c => c >= ' ' && c != '\u007f') else {
    fail("Use a single line of text")
  }
  p.sheet.label(x, y, text, size, Border)
}

///|
pub struct Linework {
  priv lines : Array[ViewLine]
}

///|
pub fn Linework::new(
  displays : Array[@brep.Display],
  project : (Vec) -> Vec,
) -> Linework {
  { lines: visible_lines(displays, project), }
}

///|
pub fn Paper::place(
  p : Paper,
  lines : Linework,
  center : Vec,
  origin : Vec,
  scale : Double,
) -> Unit {
  let camera = Viewport::{
    x: center.x,
    y: center.y,
    u: origin.x,
    w: origin.y,
    scale,
  }
  camera.paint(p.sheet, lines.lines)
}

///|
pub fn Paper::visit(
  p : Paper,
  stroke : (Vec, Vec, Bool) -> Unit,
  caption : (Double, Double, String, Double) -> Unit,
) -> Unit {
  for l in p.sheet.lines {
    stroke(l.a, l.b, l.ink is Hidden)
  }
  for t in p.sheet.labels {
    caption(t.x, t.y, t.text, t.size)
  }
}

///|
pub fn Paper::svg(p : Paper) -> String {
  let s = p.sheet
  let labels = s.labels.map(t => {
    let text = t.text
      .replace_all(old="&", new="&amp;")
      .replace_all(old="<", new="&lt;")
      .replace_all(old=">", new="&gt;")
    { ..t, text, }
  })
  Sheet::{ ..s, labels, }.svg()
}

///|
pub fn Paper::dxf(p : Paper) -> String {
  p.sheet.dxf()
}

///|
pub fn paper_pdf(pages : Array[Paper]) -> String raise {
  drawing_pdf(pages.map(p => p.sheet))
}

///|
/// Clip the same hidden-line result as the parent view to a paper square.
pub fn Paper::detail(
  p : Paper,
  lines : Linework,
  center : Vec,
  origin : Vec,
  scale : Double,
  half : Double,
) -> Unit {
  let frame : Viewport = {
    x: center.x,
    y: center.y,
    u: origin.x,
    w: origin.y,
    scale,
  }
  frame.paint(p.sheet, lines.lines, half~)
  p.box(center.x - half, center.y - half, 2 * half, 2 * half)
}

///|
/// Draw an exact boundary section. Reject a failed cut rather than substituting display triangles.
pub fn Paper::section(
  p : Paper,
  body : @brep.Body,
  display : @brep.Display,
  normal : Vec,
  fraction : Double,
  center : Vec,
  half : Double,
) -> Double raise {
  guard fraction > 0 && fraction < 1 && half > 0 else {
    fail("Check section location")
  }
  let (lo, hi) = body.bounds()
  let cut = drawing_section(lo, hi, fraction, Some(section_normal(normal)))
  let path = cut.path("section", body, display, "boundary")
  guard !path.lines.is_empty() else { fail("No material at cut") }
  let mut low = path.lines[0].0
  let mut high = low
  for (a, b) in path.lines {
    low = lower_corner(low, lower_corner(a, b))
    high = upper_corner(high, upper_corner(a, b))
  }
  let mid = low.add(high).scale(0.5)
  let scale = 2.0 * half / (high.x - low.x).max(high.y - low.y)
  let frame : Viewport = {
    x: center.x,
    y: center.y,
    u: mid.x,
    w: mid.y,
    scale,
  }
  frame.hatch(p.sheet, path, radius=(half * 0.7).to_int() + 1)
  scale
}
