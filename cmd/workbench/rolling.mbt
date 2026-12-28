///|
priv struct Rolling {
  name : String
  key : Json
  radius : Double
  stock : Json
  paths : Array[@brep.Curve]
}

///|
// A regular planar fillet has the same typed operation. Only offer
// controls for a freeform band produced by the outermost operation.
fn rolling_feature(shape : Json, body : @brep.Body) -> Rolling? {
  guard shape
    is ["Direct", String(name), key, ["Fillet", Number(radius, ..), []], stock] else {
    return None
  }
  let paths = []
  for face in body.faces {
    if face.sources is [label] &&
      label.has_prefix(name + "/round/") &&
      face.surface is Spline(net) {
      paths.push(@brep.Curve::Rational(net.transpose().iso(0.5), 0, 1))
    }
  }
  guard !paths.is_empty() else { return None }
  Some({ name, key, radius, stock, paths, })
}

///|
fn Item::rounded(p : Item, index : Int32, radius : Double) -> Json raise {
  guard p.rims.get(index) is Some((key, _)) else {
    fail("Select a closed intersection")
  }
  let text = p.shape.stringify()
  let mut n = 1
  while text.contains("\"round-\{n}\"") {
    n += 1
  }
  ["Direct", "round-\{n}", Json(key), ["Fillet", radius, []], p.shape]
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
fn Desk::rim_overlay(d : Desk, p : Item) -> String {
  guard p.rolling is Some(_) || !p.rims.is_empty() else { return "" }
  let view = d.viewport() catch { _ => return "" }
  let svg = StringBuilder()
  svg.write_string(
    "<svg aria-hidden=true viewBox='0 0 896 672' style='position:absolute;inset:0;width:100%;height:100%;pointer-events:none' fill=none>",
  )
  fn draw(paths : Array[@brep.Curve], tint : String, label : Int32?) {
    let (data, x, y) = project_rim(view, paths)
    svg.write_string(
      "<path d='\{data}' stroke='#28323d' stroke-width='6'/><path d='\{data}' stroke='\{tint}' stroke-width='3'/>",
    )
    if label is Some(n) {
      svg.write_string(
        "<circle cx='\{x}' cy='\{y}' r='16' fill='#192f40' stroke='\{tint}' stroke-width='2'/><text x='\{x}' y='\{y}' dy='.35em' text-anchor='middle' fill='white' font-size='16'>\{n}</text>",
      )
    }
  }
  if p.rolling is Some(f) {
    draw(f.paths, "#ffd289", None)
  }
  for i, item in p.rims {
    let numbered = p.rims.length() > 1 || p.rolling is Some(_)
    draw(
      item.1,
      if numbered {
        "#e9f4ff"
      } else {
        "#ffd289"
      },
      if numbered {
        Some(i + 1)
      } else {
        None
      },
    )
  }
  svg.write_string("</svg>")
  svg.to_string()
}
