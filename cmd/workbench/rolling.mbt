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
fn Desk::rim_overlay(d : Desk, p : Item) -> String {
  let paths = match p.rolling {
    Some(f) => f.paths
    None => p.rims.map(item => item.1).flatten()
  }
  guard !paths.is_empty() else { return "" }
  let view = d.viewport() catch { _ => return "" }
  let projected = StringBuilder()
  for c in paths {
    for k in 0..<=96 {
      let (x, y) = view.project(c.at(k.to_double() / 96))
      projected.write_string(if k == 0 { "M\{x} \{y}" } else { "L\{x} \{y}" })
    }
  }
  let data = projected.to_string()
  "<svg aria-hidden=true viewBox='0 0 896 672' style='position:absolute;inset:0;width:100%;height:100%;pointer-events:none' fill=none><path d='\{data}' stroke='#28323d' stroke-width='6'/><path d='\{data}' stroke='#ffd289' stroke-width='3'/></svg>"
}
