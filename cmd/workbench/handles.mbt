///|
// Native form buttons stay usable by keyboard and share the exact camera
// fit of the PNG even if the poles lie beyond the rendered solid.
fn Desk::overlay(d : Desk, e : Editor) -> String {
  let points = d.points()
  guard !points.is_empty() else { return "" }
  let view = d.viewport() catch { _ => return "" }
  let (a, b) = d.selected_point(e)
  let (_, n) = e.grid.size()
  let coords = points.map(p => view.project(p))
  let path = StringBuilder()
  let buttons = StringBuilder()
  let label = if e.grid is Net(_) {
    if d.zh {
      "控制点"
    } else {
      "Pole"
    }
  } else if d.zh {
    "交点"
  } else {
    "Crossing"
  }
  let highlights = StringBuilder()
  fn draw(curve : @nurbs.Curve, pen : StringBuilder) {
    let stops = curve.basis.breaks()
    for i in 1..<stops.length() {
      for k in 0..<=24 {
        let t = stops[i - 1] + (stops[i] - stops[i - 1]) * k.to_double() / 24
        let (x, y) = view.project(e.frame.point(curve.at(t).point))
        pen.write_string(if k == 0 { "M\{x} \{y}" } else { "L\{x} \{y}" })
      }
    }
  }
  if e.grid is Crossing(_, rows, _, guides) {
    for curve in rows + guides {
      draw(curve, path)
    }
  } else if e.grid is Path(_) || e.grid is Sketch(_, _) {
    let spine = StringBuilder()
    if e.grid is Path(c) {
      draw(c, spine)
    }
    if e.grid is Sketch(_, solution) {
      draw(solution.curve, spine)
    }
    highlights.write_string(
      "<path stroke='#f59532' stroke-width='3' stroke-opacity='1' d='" +
      spine.to_string() +
      "'/>",
    )
  } else if e.grid is Sections(s) {
    let section = StringBuilder()
    let extensions = StringBuilder()
    let guide = StringBuilder()
    for i, row in s.rows {
      for j, edge in row {
        let c = if e.walls.get(j) is Some(w) { w.iso(s.ts[i]) } else { edge }
        draw(
          c,
          if i == a {
            section
          } else if s.beyond_floor(i) {
            extensions
          } else {
            path
          },
        )
      }
    }
    if s.stop is Some(limit) {
      let floor = StringBuilder()
      for w in e.walls {
        draw(w.iso(limit.station), floor)
      }
      highlights.write_string(
        "<path stroke-dasharray='2 5' d='" + extensions.to_string() + "'/>",
      )
      let ring = floor.to_string()
      highlights.write_string(
        "<path stroke='#0c252b' stroke-width='5' stroke-opacity='1' d='\{ring}'/>" +
        "<path stroke='#ffffff' stroke-width='3' stroke-dasharray='6 3' stroke-opacity='1' d='\{ring}'/>",
      )
    }
    let seams = if e.walls.is_empty() {
      s.rails
    } else {
      e.walls.map(w => w.transpose().iso(0))
    }
    for j, c in seams {
      draw(c, if j == b { guide } else { path })
    }
    highlights.write_string(
      "<g stroke-width='3' stroke-opacity='1'><path stroke='#f59532' d='" +
      section.to_string() +
      (if s.beyond_floor(a) { "' stroke-dasharray='2 5'/>" } else { "'/>" }),
    )
    if !s.rails.is_empty() && seams.get(b) is Some(c) {
      let (_, t) = s.midpoint(a)
      let (x, y) = view.project(e.frame.point(c.at(t).point))
      highlights.write_string(
        "<path stroke='#15489c' d='" +
        guide.to_string() +
        "'/><circle cx='\{x}' cy='\{y}' r='5' fill='#15489c' stroke='white'/>",
      )
    }
    highlights.write_string("</g>")
  }
  for k, pair in coords {
    let (i, j) = (k / n, k % n)
    let (x, y) = pair
    fn join(h : Int32) {
      let (u, v) = coords[h]
      path.write_string("M\{u} \{v}L\{x} \{y}")
    }
    if i > 0 && (e.grid is Net(_) || e.grid is Path(_)) {
      join(k - n)
    }
    if j > 0 && e.grid is Net(_) {
      join(k - 1)
    }
    let title = if e.grid is Sketch(_, solution) {
      "P\{solution.points[i].0}"
    } else if e.grid is Path(_) {
      if d.zh {
        "路径控制点 \{i+1}"
      } else {
        "Path pole \{i+1}"
      }
    } else if e.grid is Sections(_) {
      if d.zh {
        "截面 \{i+1} · 顶点 \{j+1}"
      } else {
        "Section \{i+1} · Vertex \{j+1}"
      }
    } else {
      "\{label} U\{i+1} V\{j+1}"
    }
    let selected = i == a && j == b
    buttons.write_string(
      "<button class=pin name=index value='\{k}' aria-pressed='\{selected}' title='\{title}' aria-label='\{title}' style='left:\{x/8.96}%;top:\{y/6.72}%'></button>",
    )
  }
  let lines = path.to_string()
  "<form method=post action=/edit class=handles><input type=hidden name=version value='\{d.version}'><input type=hidden name=action value=select><svg aria-hidden=true viewBox='0 0 896 672'><path d='\{lines}'/>" +
  highlights.to_string() +
  "</svg>" +
  buttons.to_string() +
  "</form>"
}
