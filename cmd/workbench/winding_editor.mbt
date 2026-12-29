///|
// One point per row, on the continuous cover used in the UV chart.
// Two periods require an explicit final displacement. Keep curved trims in
// the full sheet recipe rather than sampling them into this editor.
priv enum RimDraft {
  BandDraft(String, String, String)
  SectorDraft(String, String)
}

///|
priv struct BandEditor {
  sector : (String, String)?
  low : String
  high : String
  active : Bool
  rebuild : (@brep.Sheet) -> @brep.Sheet
  base : @brep.Sheet
}

///|
fn band_editor(sheet : @brep.Sheet, axis : Int32) -> BandEditor? {
  guard axis != 0 else { return None }
  fn linear(cs : Array[@nurbs.Curve]) {
    cs.all(c => {
      c.basis.degree == 1 &&
      c.poles.length() == 2 &&
      c.poles.all(p => p.weight == 1)
    })
  }
  fn lines(cs : Array[@nurbs.Curve], rim : Bool) {
    let rows = cs.map(c => {
      let p = c.poles[0].point
      if axis != 2 {
        "\{p.x} \{p.y}"
      } else {
        "\{p.y} \{1.0-p.x}"
      }
    })
    if axis == 3 && rim && !cs.is_empty() {
      let p = cs[cs.length() - 1].at(1).point
      rows.push("\{p.x} \{p.y}")
    }
    rows.join("\n")
  }
  fn visit(
    base : @brep.Sheet,
    wrap : (@brep.Sheet) -> @brep.Sheet,
  ) -> BandEditor? {
    match base {
      Bound(child, loops) if loops.any(w => w.outer) => {
        guard loops.filter(w => w.outer) is [w] && linear(w.edges) else {
          return None
        }
        let holes = loops.filter(w => !w.outer)
        let base = if holes.is_empty() { child } else { Bound(child, holes) }
        Some({
          low: "",
          high: "",
          active: true,
          sector: Some((w.name, lines(w.edges, false))),
          base,
          rebuild: wrap,
        })
      }
      Bound(child, loops) => visit(child, s => wrap(Bound(s, loops)))
      Shift(child, d) => visit(child, s => wrap(Shift(s, d)))
      Restore(child, key) => visit(child, s => wrap(Restore(s, key)))
      Offset(child, d, tol) => visit(child, s => wrap(Offset(s, d, tol)))
      Band(child, a, b) => {
        guard linear(a + b) else { return None }
        let (low, high) = if axis != 2 {
          (lines(a, true), lines(b, true))
        } else {
          (lines(b, false), lines(a, false))
        }
        Some({
          low,
          high,
          sector: None,
          base: child,
          active: true,
          rebuild: wrap,
        })
      }
      Swap(child) if sheet_extent(child) is None => None
      _ if sheet_extent(base) is Some(_) =>
        Some({
          low: if axis == 3 {
            "0 0.2\n1 0.2"
          } else {
            "0 0.2"
          },
          high: if axis == 3 {
            "0 0.8\n1 0.8"
          } else {
            "0 0.8"
          },
          base,
          active: false,
          sector: None,
          rebuild: wrap,
        })
      _ => None
    }
  }
  visit(sheet, s => s)
}

///|
fn band_lines(
  text : String,
  axis : Int32,
  sector~ : Bool = false,
) -> Array[@nurbs.Curve] raise {
  let points : Array[@solid.Vec] = []
  for line in text.split("\n") {
    let raw = line.trim().to_owned()
    if raw.is_empty() {
      continue
    }
    let values = raw.split(" ").filter(s => !s.is_empty()).to_array()
    guard values is [t, h] else { fail("Enter turn and height per line") }
    let u = @string.parse_double(t) catch {
      _ => fail("Enter turn and height per line")
    }
    let v = @string.parse_double(h) catch {
      _ => fail("Enter turn and height per line")
    }
    guard u.is_finite() && v.is_finite() && (axis == 3 || (v >= 0 && v <= 1)) else {
      fail("Check turn and height")
    }
    points.push(
      if axis != 2 {
        @solid.v(u, v, 0)
      } else {
        @solid.v(1 - v, u, 0)
      },
    )
  }
  if sector && points.length() < 3 {
    fail("Provide three sector vertices")
  }
  guard points.get(0) is Some(start) else { fail("Provide two winding rims") }
  if axis == 3 && !sector {
    guard points.length() >= 2 else { fail("Provide two winding rims") }
  } else {
    points.push(
      if sector {
        start
      } else {
        start.add(if axis == 1 { @solid.v(1, 0, 0) } else { @solid.v(0, 1, 0) })
      },
    )
  }
  Array::makei(points.length() - 1, i => {
    @nurbs.curve(@nurbs.bezier(1), [
      { point: points[i], weight: 1, },
      { point: points[i + 1], weight: 1, },
    ])
  })
}
