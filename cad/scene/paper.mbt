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
