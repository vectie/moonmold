///|
priv enum Ink {
  Object
  Hidden
  CutLine
  Hatch
  Measure
  Guide
  Border
}

///|
priv struct Stroke {
  a : Vec
  b : Vec
  ink : Ink
}

///|
priv struct Caption {
  x : Double
  y : Double
  text : String
  size : Double
  ink : Ink
}

///|
priv struct Sheet {
  lines : Array[Stroke]
  labels : Array[Caption]
}

///|
fn Sheet::line(
  s : Sheet,
  x : Double,
  y : Double,
  u : Double,
  w : Double,
  ink : Ink,
) -> Unit {
  s.lines.push({ a: v(x, y, 0), b: v(u, w, 0), ink, })
}

///|
fn Sheet::box(
  s : Sheet,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
  ink : Ink,
) -> Unit {
  s.line(x, y, x + w, y, ink)
  s.line(x + w, y, x + w, y + h, ink)
  s.line(x + w, y + h, x, y + h, ink)
  s.line(x, y + h, x, y, ink)
}

///|
fn Sheet::label(
  s : Sheet,
  x : Double,
  y : Double,
  text : String,
  size : Double,
  ink : Ink,
) -> Unit {
  s.labels.push({ x, y, text, size, ink, })
}

///|
fn Ink::style(i : Ink) -> (String, Double, String, String) {
  match i {
    Object => ("VISIBLE", 0.4, "172936", "0.09 0.16 0.21")
    Hidden => ("HIDDEN", 0.21, "74828B", "0.45 0.51 0.55")
    CutLine => ("SECTION", 0.6, "172936", "0.09 0.16 0.21")
    Hatch => ("HATCH", 0.16, "617783", "0.38 0.47 0.51")
    Measure => ("DIM", 0.22, "006C70", "0 0.42 0.44")
    Guide => ("GUIDE", 0.15, "A0B1BB", "0.63 0.69 0.73")
    Border => ("BORDER", 0.3, "354D59", "0.21 0.30 0.35")
  }
}

///|
fn Sheet::svg(s : Sheet) -> String {
  let lines = [
    "<svg xmlns='http://www.w3.org/2000/svg' width='420mm' height='297mm' viewBox='0 0 420 297'>",
    "<rect width='420' height='297' fill='white'/>",
  ]
  for l in s.lines {
    let (_, width, color, _) = l.ink.style()
    let dash = if l.ink is Hidden { " stroke-dasharray='2 1.2'" } else { "" }
    lines.push(
      "<path d='M\{dimension_text(l.a.x)} \{dimension_text(l.a.y)} L\{dimension_text(l.b.x)} \{dimension_text(l.b.y)}' stroke='#\{color}' stroke-width='\{width}'\{dash}/>",
    )
  }
  for t in s.labels {
    let color = t.ink.style().2
    lines.push(
      "<text x='\{dimension_text(t.x)}' y='\{dimension_text(t.y)}' fill='#\{color}' font-family='monospace' font-size='\{t.size}'>\{t.text}</text>",
    )
  }
  lines.push("</svg>")
  lines.join("\n")
}

///|
fn Sheet::dxf(s : Sheet) -> String {
  let rows = [
    "0", "SECTION", "2", "HEADER", "9", "$ACADVER", "1", "AC1015", "9", "$INSUNITS",
    "70", "4", "0", "ENDSEC", "0", "SECTION", "2", "TABLES", "0", "TABLE", "2", "LTYPE",
    "5", "A", "330", "0", "100", "AcDbSymbolTable", "70", "1", "0", "LTYPE", "5",
    "B", "330", "A", "100", "AcDbSymbolTableRecord", "100", "AcDbLinetypeTableRecord",
    "2", "DASHED", "70", "0", "3", "Hidden", "72", "65", "73", "2", "40", "3.2",
    "49", "2", "74", "0", "49", "-1.2", "74", "0", "0", "ENDTAB", "0", "ENDSEC",
    "0", "SECTION", "2", "ENTITIES",
  ]
  for l in s.lines {
    rows.append(["0", "LINE", "100", "AcDbEntity", "8", l.ink.style().0])
    if l.ink is Hidden {
      rows.append(["6", "DASHED"])
    }
    rows.append([
      "100",
      "AcDbLine",
      "10",
      dimension_text(l.a.x),
      "20",
      dimension_text(297.0 - l.a.y),
      "11",
      dimension_text(l.b.x),
      "21",
      dimension_text(297.0 - l.b.y),
    ])
  }
  for t in s.labels {
    rows.append([
      "0",
      "TEXT",
      "100",
      "AcDbEntity",
      "8",
      t.ink.style().0,
      "100",
      "AcDbText",
      "10",
      dimension_text(t.x),
      "20",
      dimension_text(297.0 - t.y),
      "40",
      dimension_text(t.size * 0.75),
      "1",
      t.text,
      "100",
      "AcDbText",
    ])
  }
  rows.append(["0", "ENDSEC", "0", "EOF", ""])
  rows.join("\n")
}

///|
fn Sheet::pdf_stream(s : Sheet) -> String {
  let ops = ["q", "2.834645669 0 0 2.834645669 0 0 cm"]
  for l in s.lines {
    let (_, w, _, color) = l.ink.style()
    let dash = if l.ink is Hidden { "[2 1.2] 0 d" } else { "[] 0 d" }
    ops.push(
      "\{color} RG \{w} w \{dash} \{dimension_text(l.a.x)} \{dimension_text(297.0-l.a.y)} m \{dimension_text(l.b.x)} \{dimension_text(297.0-l.b.y)} l S",
    )
  }
  for t in s.labels {
    let color = t.ink.style().3
    let face = if t.size >= 5 { "/F2" } else { "/F1" }
    ops.push(
      "\{color} rg BT \{face} \{t.size} Tf \{dimension_text(t.x)} \{dimension_text(297.0-t.y)} Td (\{t.text}) Tj ET",
    )
  }
  ops.append(["Q", ""])
  ops.join("\n")
}

///|
// All captions come from valid_id identifiers and ASCII drawing
// notation. Keep this invariant for literal strings and byte offsets.
fn drawing_pdf(sheets : Array[Sheet]) -> String raise {
  let kids = Array::makei(sheets.length(), i => "\{5+i*2} 0 R").join(" ")
  let objects = [
    "<< /Type /Catalog /Pages 2 0 R >>",
    "<< /Type /Pages /Count \{sheets.length()} /Kids [\{kids}] >>",
    "<< /Type /Font /Subtype /Type1 /BaseFont /Courier >>",
    "<< /Type /Font /Subtype /Type1 /BaseFont /Courier-Bold >>",
  ]
  for i, s in sheets {
    for t in s.labels {
      for c in t.text {
        guard c is (' '..<='~') && !(c is ('(' | ')' | '\\' | '<' | '>' | '&')) else {
          fail("Unsupported drawing label")
        }
      }
    }
    let stream = s.pdf_stream()
    objects.push(
      "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 1190.551181 841.889764] /Resources << /Font << /F1 3 0 R /F2 4 0 R >> >> /Contents \{6+2*i} 0 R >>",
    )
    objects.push("<< /Length \{stream.length()} >>\nstream\n\{stream}endstream")
  }
  let result = ["%PDF-1.4\n"]
  let offsets = ["0000000000 65535 f "]
  let mut pos = result[0].length()
  for i, obj in objects {
    let n = pos.to_string()
    offsets.push("0".repeat(10 - n.length()) + n + " 00000 n ")
    let block = "\{i+1} 0 obj\n\{obj}\nendobj\n"
    result.push(block)
    pos += block.length()
  }
  let count = offsets.length()
  result.push(
    "xref\n0 \{count}\n\{offsets.join("\n")}\ntrailer\n<< /Size \{count} /Root 1 0 R >>\nstartxref\n\{pos}\n%%EOF\n",
  )
  result.join("")
}
