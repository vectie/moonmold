///|
priv struct Review {
  regions : Array[(@brep.RegionKey, @brep.SheetRegion)]
  previous : Map[@brep.RegionKey, Bool]
  first : String
  second : String
  build : (Array[@brep.RegionChoice]) -> Json
}

///|
// A review refers to one draft and lives only until commit or cancel.
// No point sampled for the drawing is used as a persistent reference.
fn trim_target(
  shape : Json,
  wrap : (Json) -> Json,
) -> (Json, Json, Json, (Json) -> Json)? {
  guard shape is Array(args) else { return None }
  match shape {
    ["FollowTrim", a, b, choices] =>
      Some((a, b, choices, wrapped(wrap, args, 3)))
    ["Feature", _, child]
    | ["Move", _, child]
    | ["Transform", _, child]
    | ["Dimensioned", _, child] => trim_target(child, wrapped(wrap, args, 2))
    _ => None
  }
}

///|
fn review(source : Json, index : Int32) -> Review raise {
  guard source is Object(root) &&
    root.get("objects") is Some(Array(rows)) &&
    rows[index] is Object(obj) &&
    obj.get("shape") is Some(shape) &&
    trim_target(shape, x => x) is Some((a, b, choices, rebuild)) else {
    fail("Select a tracked trim")
  }
  let old : Array[@brep.RegionChoice] = @json.from_json(choices)
  let previous : Map[@brep.RegionKey, Bool] = Map([])
  for c in old {
    previous[c.key] = c.use_second
  }
  let regions = @scene.boundary(a).trim_tracks(@scene.boundary(b))
  fn name(x : Json, fallback : String) {
    if x is ["Feature", String(label), _] {
      fallback + " · " + label
    } else {
      fallback
    }
  }
  let build = selected => {
    let next = obj.copy()
    next["shape"] = rebuild(Json(selected))
    let items = rows.copy()
    items[index] = Json::object(next)
    let draft = root.copy()
    draft["objects"] = Json::array(items)
    Json::object(draft)
  }
  { regions, previous, first: name(a, "A"), second: name(b, "B"), build, }
}

///|
fn Review::changed(r : Review) -> Bool {
  r.regions.length() != r.previous.length() ||
  r.regions.any(entry => !r.previous.contains(entry.0))
}

///|
fn Review::resolve(r : Review, fields : Map[String, String]) -> Json raise {
  let choices = r.regions.mapi((i, entry) => {
    let use_second = match fields.get("cell-" + i.to_string()) {
      Some("a") => false
      Some("b") => true
      _ => fail("Choose a surface for each region")
    }
    @brep.RegionChoice::{ key: entry.0, use_second, }
  })
  (r.build)(choices)
}

///|
fn Review::diagram(r : Review) -> String {
  let loops = r.regions.map(entry => {
    entry.1.first.map(wire => {
      wire.map(c => Array::makei(33, k => c.at(k.to_double() / 32)))
    })
  })
  let mut xmin = 1.0e30
  let mut xmax = -1.0e30
  let mut ymin = 1.0e30
  let mut ymax = -1.0e30
  for cell in loops {
    for wire in cell {
      for edge in wire {
        for p in edge {
          xmin = xmin.min(p.x)
          xmax = xmax.max(p.x)
          ymin = ymin.min(p.y)
          ymax = ymax.max(p.y)
        }
      }
    }
  }
  let scale = (688.0 / (xmax - xmin)).min(448.0 / (ymax - ymin))
  fn px(x : Double) {
    380.0 + (x - (xmin + xmax) / 2) * scale
  }
  fn py(y : Double) {
    260.0 - (y - (ymin + ymax) / 2) * scale
  }
  let paths = StringBuilder()
  let labels = StringBuilder()
  for i, cell in loops {
    let (key, region) = r.regions[i]
    let shade = match r.previous.get(key) {
      Some(true) => "#89b1d2"
      Some(false) => "#88c8b6"
      None => "#ffd6a0"
    }
    paths.write_string(
      "<path fill='\{shade}' stroke='#183444' stroke-width='2' fill-rule='evenodd' d='",
    )
    for wire in cell {
      for j, edge in wire {
        for k, p in edge {
          let command = if j == 0 && k == 0 { "M" } else { "L" }
          paths.write_string("\{command}\{px(p.x)} \{py(p.y)}")
        }
      }
      paths.write_string("Z")
    }
    paths.write_string("'/>")
    let p = region.pick
    labels.write_string(
      "<g transform='translate(\{px(p.x)} \{py(p.y)})'><circle r='15' fill='#152c39'/><text y='6' font-size='18' fill='white' text-anchor='middle'>\{i+1}</text></g>",
    )
  }
  "<svg viewBox='0 0 760 520'>" +
  paths.to_string() +
  labels.to_string() +
  "</svg>"
}

///|
fn Desk::review_page(d : Desk, r : Review, error : String?) -> String {
  fn l(en : String, zh : String) {
    if d.zh {
      zh
    } else {
      en
    }
  }
  let html = StringBuilder()
  fn put(s : String) {
    html.write_string(s)
  }
  put(
    "<body class=review><header><strong>MoonMold</strong>" +
    l("Trim regions · draft", "裁剪区域 · 草稿") +
    "</header>",
  )
  if error is Some(msg) {
    put(
      "<div role=alert>" +
      l("Check all regions. ", "请检查每个区域。 ") +
      safe(msg) +
      "</div>",
    )
  }
  put(
    "<main><div class=view>" +
    r.diagram() +
    "</div><article><h1>" +
    l("Choose a surface for each region", "为各区域选择曲面") +
    "</h1>",
  )
  let count = r.regions.length()
  let fresh = r.regions.filter(item => !r.previous.contains(item.0)).length()
  if r.changed() {
    put(
      "<p>" +
      l("Regions", "区域数量") +
      "<b>\{r.previous.length()} → \{count}</b></p>",
    )
  }
  if fresh > 0 {
    put(
      "<p>" +
      l(
        "Choose a surface for the orange regions.", "请为橙色区域选择曲面。",
      ) +
      "</p>",
    )
  } else if r.changed() {
    put(
      "<p>" +
      l(
        "Some regions disappeared. Confirm the remaining choices.", "部分区域已消失，请确认保留的选择。",
      ) +
      "</p>",
    )
  }
  put(
    "<p>" +
    l(
      "Local XY view. Apply to update the model.", "局部 XY 俯视图。应用后才会更新模型。",
    ) +
    "</p>",
  )
  put(
    "<form method=post action=/edit><input type=hidden name=version value='\{d.version}'>",
  )
  fn rounded(x : Double) {
    ((x * 1000).round() / 1000).to_string()
  }
  for i, entry in r.regions {
    let (key, cell) = entry
    let old = r.previous.get(key)
    let p = cell.pick
    let top = if p.first_above { "A" } else { "B" }
    put(
      "<h2>\{i+1} · \{rounded(cell.projected_area_mm2)} mm² <small>X \{rounded(p.x)} · Y \{rounded(p.y)}</small></h2>",
    )
    put(
      "<label>" +
      top +
      l(" above", " 在上") +
      "<select required name=cell-\{i}>",
    )
    if old is None {
      put("<option value=''>" + l("Choose…", "请选择…") + "</option>")
    }
    for (key, label, v) in [("a", r.first, false), ("b", r.second, true)] {
      let attr = if old == Some(v) { "selected" } else { "" }
      put("<option value='\{key}' \{attr}>" + safe(label) + "</option>")
    }
    put("</select></label>")
  }
  put(
    "<button class=primary name=action value=resolve>" +
    l("Apply choices", "应用选择") +
    "</button><button name=action value=cancel formnovalidate>" +
    l("Discard draft", "放弃草稿") +
    "</button></form></article></main></body></html>",
  )
  html.to_string()
}
