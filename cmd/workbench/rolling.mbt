///|
priv struct Rim {
  key : @brep.Reference
  paths : Array[@brep.Curve]
  closed : Bool
}

///|
fn rims(body : @brep.Body, id : String) -> Array[Rim] {
  let loops = body
    .rolling_loops(id)
    .map(p => Rim::{ key: p.0, paths: p.1, closed: true, })
  let chains = body
    .rolling_chains(id)
    .map(p => Rim::{ key: p.0, paths: p.1, closed: false, })
  loops + chains
}

///|
priv struct Rolling {
  step : RimStep
  paths : Array[@brep.Curve]
}

///|
// Planar fillets share the typed operation. Only list bands with
// an actual spline strip in the finished body.
fn rolling_features(shape : Json, body : @brep.Body) -> Array[Rolling] raise {
  let rounds = []
  for step in rim_steps(shape) {
    let paths = []
    for i, face in body.faces {
      if face.sources is [label] &&
        label.has_prefix(step.name + "/round/") &&
        face.surface is Spline(_) {
        let path = body.rolling_midline(i) catch { _ => continue }
        paths.push(path)
      }
    }
    if !paths.is_empty() {
      rounds.push(Rolling::{ step, paths, })
    }
  }
  rounds
}

///|
fn Item::rounded(
  p : Item,
  index : Int32,
  radius : Double,
  profile : (Double, Double)?,
) -> Json raise {
  guard p.rims.get(index) is Some(rim) else {
    fail("Select a spline intersection")
  }
  let text = p.shape.stringify()
  let mut n = 1
  while text.contains("\"round-\{n}\"") {
    n += 1
  }
  [
    "Direct",
    "round-\{n}",
    Json(rim.key),
    rim_operation(radius, profile),
    p.shape,
  ]
}

///|
fn rim_position(key : @brep.Reference) -> String {
  guard key.witness is Some(w) else { return "" }
  let p = w.point
  "X " +
  diagram_number(p.x) +
  " · Y " +
  diagram_number(p.y) +
  " · Z " +
  diagram_number(p.z)
}

///|
fn project_rim(
  view : @format.Viewport,
  paths : Array[@brep.Curve],
) -> (String, Double, Double) {
  let data = StringBuilder()
  let mut lo = 1.0e30
  let mut hi = -1.0e30
  let mut bottom = -1.0e30
  let mut top = 1.0e30
  for c in paths {
    for k in 0..<=128 {
      let (x, y) = view.project(c.at(k.to_double() / 128))
      lo = lo.min(x)
      hi = hi.max(x)
      top = top.min(y)
      bottom = bottom.max(y)
      data.write_string(if k == 0 { "M\{x} \{y}" } else { "L\{x} \{y}" })
    }
  }
  (data.to_string(), (lo + hi) / 2, (top + bottom) / 2)
}

///|
// Different edges of a thin wall often share a projected endpoint.
// Keep free labels in place. Move a colliding one to the closest
// available site on the board without changing its path index.
priv struct RimLabels {
  centers : Array[(Double, Double)]
  pitch : Double
}

///|
fn RimLabels::place(
  labels : RimLabels,
  x : Double,
  y : Double,
) -> (Double, Double) {
  let step = labels.pitch
  fn clear(a : Double, b : Double) -> Bool {
    labels.centers.all(p => {
      (a - p.0).abs() >= step - 1.0e-6 || (b - p.1).abs() >= step - 1.0e-6
    })
  }
  let mut best = (x, y)
  if !clear(x, y) {
    let mut cost = 1.0e30
    for i in -(800.0 / step).to_int()..<=(800.0 / step).to_int() {
      let a = x + step * i.to_double()
      if a < 48 || a > 848 {
        continue
      }
      for j in -(576.0 / step).to_int()..<=(576.0 / step).to_int() {
        let b = y + step * j.to_double()
        // Prefer fanning out vertically to drawing over the same leader.
        let d = (2 * i * i + j * j).to_double()
        if b >= 48 && b <= 624 && d < cost && clear(a, b) {
          best = (a, b)
          cost = d
        }
      }
    }
  }
  labels.centers.push(best)
  best
}

///|
fn RimLabels::markers(
  labels : RimLabels,
  view : @format.Viewport,
  paths : Array[@brep.Curve],
  tint : String,
  numbered : Bool,
  cx : Double,
  cy : Double,
) -> (String, Double, Double) {
  guard paths.get(0) is Some(first) && paths.last() is Some(last) else {
    return ("", cx, cy)
  }
  let a = first.at(0)
  let b = last.at(1)
  let open = a.sub(b).length() > 1.0e-7
  if !open && !numbered {
    return ("", cx, cy)
  }
  let p = view.project(a)
  let q = view.project(b)
  let (start, y) = if p.0 >= q.0 { p } else { q }
  let (start, y, dx) = if !open {
    (cx, cy, 0.0)
  } else if start < 755 {
    (start, y, 88.0)
  } else {
    let (left, h) = if p.0 < q.0 { p } else { q }
    (left, h, -88.0)
  }
  let x = (start + dx).clamp(min=48, max=848)
  let y1 = y.clamp(min=48, max=624)
  let svg = StringBuilder()
  let (x, y1) = if numbered { labels.place(x, y1) } else { (x, y1) }
  if numbered && (open || x != cx || y1 != cy) {
    svg.write_string(
      "<path d='M\{start} \{y} L\{x} \{y1}' stroke='#192f40' stroke-width='4'/><path d='M\{start} \{y} L\{x} \{y1}' stroke='\{tint}' stroke-width='2'/>",
    )
  }
  if !open {
    return (svg.to_string(), x, y1)
  }
  svg.write_string(
    "<rect x='\{p.0-6}' y='\{p.1-6}' width='12' height='12' fill='\{tint}' stroke='#192f40' stroke-width='2'/>",
  )
  let (px, py) = q
  svg.write_string(
    "<circle cx='\{px}' cy='\{py}' r='5' fill='\{tint}' stroke='#192f40' stroke-width='2'/>",
  )
  (svg.to_string(), x, y1)
}

///|
fn Desk::rim_overlay(d : Desk, p : Item) -> String {
  guard !p.rounds.is_empty() || !p.rims.is_empty() else { return "" }
  let view = d.viewport() catch { _ => return "" }
  let svg = StringBuilder()
  svg.write_string(
    "<svg aria-hidden=true viewBox='0 0 896 672' style='position:absolute;inset:0;width:100%;height:100%;pointer-events:none' fill=none>",
  )
  let labels = RimLabels::{ centers: [], pitch: 40, }
  let numbers = StringBuilder()
  fn draw(paths : Array[@brep.Curve], tint : String, label : String?) {
    let (data, x, y) = project_rim(view, paths)
    svg.write_string(
      "<path d='\{data}' stroke='#28323d' stroke-width='6'/><path d='\{data}' stroke='\{tint}' stroke-width='3'/>",
    )
    let (marks, x, y) = labels.markers(
      view,
      paths,
      tint,
      label is Some(_),
      x,
      y,
    )
    svg.write_string(marks)
    if label is Some(n) {
      numbers.write_string(
        "<circle cx='\{x}' cy='\{y}' r='16' fill='#192f40' stroke='\{tint}' stroke-width='2'/><text x='\{x}' y='\{y}' dy='.35em' text-anchor='middle' fill='white' font-size='16'>\{n}</text>",
      )
    }
  }
  for i, f in p.rounds {
    draw(
      f.paths,
      "#ffd289",
      if p.rounds.length() > 1 {
        Some("#" + (i + 1).to_string())
      } else {
        None
      },
    )
  }
  for i, item in p.rims {
    let numbered = p.rims.length() > 1 || !p.rounds.is_empty()
    draw(
      item.paths,
      if numbered {
        "#e9f4ff"
      } else {
        "#ffd289"
      },
      if numbered {
        Some((i + 1).to_string())
      } else {
        None
      },
    )
  }
  svg.write_string(numbers.to_string())
  svg.write_string("</svg>")
  svg.to_string()
}
