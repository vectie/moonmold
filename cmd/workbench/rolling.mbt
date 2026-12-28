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
// A short chain can project to less than one button width. Put its
// number beside an endpoint in both the editor and the draft.
fn rim_markers(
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
  guard a.sub(b).length() > 1.0e-7 else { return ("", cx, cy) }
  let p = view.project(a)
  let q = view.project(b)
  let (start, y) = if p.0 >= q.0 { p } else { q }
  let (start, y, dx) = if start < 755 {
    (start, y, 88.0)
  } else {
    let (left, h) = if p.0 < q.0 { p } else { q }
    (left, h, -88.0)
  }
  let x = (start + dx).clamp(min=48, max=848)
  let y1 = y.clamp(min=48, max=624)
  let svg = StringBuilder()
  if numbered {
    svg.write_string(
      "<path d='M\{start} \{y} L\{x} \{y1}' stroke='#192f40' stroke-width='4'/><path d='M\{start} \{y} L\{x} \{y1}' stroke='\{tint}' stroke-width='2'/>",
    )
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
  fn draw(paths : Array[@brep.Curve], tint : String, label : String?) {
    let (data, x, y) = project_rim(view, paths)
    svg.write_string(
      "<path d='\{data}' stroke='#28323d' stroke-width='6'/><path d='\{data}' stroke='\{tint}' stroke-width='3'/>",
    )
    let (marks, x, y) = rim_markers(view, paths, tint, label is Some(_), x, y)
    svg.write_string(marks)
    if label is Some(n) {
      svg.write_string(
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
  svg.write_string("</svg>")
  svg.to_string()
}
