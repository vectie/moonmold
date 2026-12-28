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
  if e.grid is Crossing(_, rows, _, guides) {
    for curve in rows + guides {
      let stops = curve.basis.breaks()
      for i in 1..<stops.length() {
        for k in 0..<=24 {
          let t = stops[i - 1] + (stops[i] - stops[i - 1]) * k.to_double() / 24
          let (x, y) = view.project(e.frame.point(curve.at(t).point))
          path.write_string(if k == 0 { "M\{x} \{y}" } else { "L\{x} \{y}" })
        }
      }
    }
  }
  for k, pair in coords {
    let (i, j) = (k / n, k % n)
    let (x, y) = pair
    fn join(h : Int32) {
      let (u, v) = coords[h]
      path.write_string("M\{u} \{v}L\{x} \{y}")
    }
    if i > 0 && e.grid is Net(_) {
      join(k - n)
    }
    if j > 0 && e.grid is Net(_) {
      join(k - 1)
    }
    let title = "\{label} U\{i+1} V\{j+1}"
    let selected = i == a && j == b
    buttons.write_string(
      "<button class=pin name=index value='\{k}' aria-pressed='\{selected}' title='\{title}' aria-label='\{title}' style='left:\{x/8.96}%;top:\{y/6.72}%'></button>",
    )
  }
  let lines = path.to_string()
  "<form method=post action=/edit class=handles><input type=hidden name=version value='\{d.version}'><input type=hidden name=action value=select><svg aria-hidden=true viewBox='0 0 896 672'><path d='\{lines}'/></svg>" +
  buttons.to_string() +
  "</form>"
}
