///|
fn diagram_number(x : Double) -> String {
  ((x * 1000).round() / 1000).to_string()
}

///|
fn loop_outline(
  w : @brep.SheetLoop,
  project : (@solid.Vec) -> (Double, Double),
  spatial : Bool,
  both~ : Bool = false,
) -> String {
  let path = StringBuilder()
  for j, c in w.edges {
    let band = spatial && w.name == "/band"
    if band && w.connector(c, both~) {
      continue
    }
    let steps = (c.poles.length() * 3).clamp(
      min=if spatial { 72 } else { 24 },
      max=512,
    )
    for k in 0..<=steps {
      let (x, y) = project(c.at(k.to_double() / steps.to_double()).point)
      path.write_string(if (band || j == 0) && k == 0 { "M" } else { "L" })
      path.write_string(diagram_number(x) + " " + diagram_number(y))
    }
  }
  if !spatial || w.name != "/band" {
    path.write_string("Z")
  }
  path.to_string()
}

///|
// This is a projection of the open supports and their actual shared
// section, independent of any offset or downstream solid.
fn Desk::sheet_view(d : Desk, s : Study) -> String raise {
  let (eye, up) = d.camera()
  let a = s.division.support(false)
  let b = s.division.support(true)
  let ps = []
  for net in [a, b] {
    for row in net.net {
      for p in row {
        ps.push(p.point)
      }
    }
  }
  let camera = @format.viewport([], 720, 620, eye, up, handles=ps)
  let svg = StringBuilder()
  svg.write_string(
    "<svg viewBox='0 0 720 620' aria-hidden=true fill-rule='evenodd'>",
  )
  for
    (net, pieces, key, color, second) in [
      (a, s.division.first, s.source.keep_first, "#087961", false),
      (b, s.division.second, s.source.keep_second, "#315d9b", true),
    ] {
    let axis = s.division.axis(second)
    fn xy(p : @solid.Vec) {
      let u = if axis == 0 { p.x } else { p.x - p.x.floor() }
      let v = if axis == 3 { p.y - p.y.floor() } else { p.y }
      camera.project(net.at(u, v).point)
    }
    for piece in pieces {
      let fill = if key.contains(piece.key) { "0.48" } else { "0.12" }
      let path = piece.loops
        .map(w => {
          if axis == 3 && w.name == "" {
            ""
          } else {
            loop_outline(w, xy, true, both=axis == 3)
          }
        })
        .join("")
      let periodic = s.division.axis(second) != 0
      let swap = !periodic && net.net.length() == 2 && net.net[0].length() > 2
      let paint = if periodic ||
        swap ||
        (net.net.length() > 2 && net.net[0].length() == 2) {
        let cover = wrapped_projection(
          piece,
          xy,
          if axis == 3 {
            16
          } else if swap || net.v.degree == 1 {
            1
          } else {
            8
          },
          swap~,
          both=axis == 3,
        )
        svg.write_string(
          "<path fill='\{color}' fill-rule='nonzero' fill-opacity='\{fill}' d='\{cover}'/>",
        )
        "none"
      } else {
        color
      }
      svg.write_string(
        "<path fill='\{paint}' fill-opacity='\{fill}' stroke='\{color}' stroke-width='2' d='\{path}'/>",
      )
    }
  }
  fn spatial(edge : @brep.Curve) -> String {
    let path = StringBuilder()
    for k in 0..<=96 {
      let (x, y) = camera.project(edge.at(k.to_double() / 96))
      path.write_string(if k == 0 { "M" } else { "L" })
      path.write_string(diagram_number(x) + " " + diagram_number(y))
    }
    path.to_string()
  }
  for overlap in s.division.overlaps {
    let path = StringBuilder()
    for loop_ in overlap.loops {
      for j, seam in loop_ {
        let part = spatial(seam.edge)
        path.write_string(
          if j == 0 {
            part
          } else {
            part.replace(old="M", new="L")
          },
        )
      }
      path.write_string("Z")
    }
    svg.write_string(
      "<path fill='#007384' fill-opacity='.28' stroke='#006078' stroke-width='2' d='\{path.to_string()}'/>",
    )
  }
  for contact in s.division.tangencies {
    let line = spatial(contact.edge)
    svg.write_string(
      "<path stroke='white' stroke-width='7' fill='none' d='\{line}'/><path stroke='#005d72' stroke-width='4' stroke-dasharray='11 5' fill='none' d='\{line}'/>",
    )
  }
  for t in s.division.touches {
    let (x, y) = camera.project(t.point)
    svg.write_string(
      "<circle cx='\{x}' cy='\{y}' r='7' fill='#005d72' stroke='white' stroke-width='3'/>",
    )
  }
  for seam in s.division.seams {
    let line = spatial(seam.edge)
    svg.write_string(
      "<path fill='none' stroke='white' stroke-width='6' d='\{line}'/><path fill='none' stroke='#ab490c' stroke-width='3' d='\{line}'/>",
    )
  }
  svg.write_string("</svg>")
  svg.to_string()
}

///|
// A filled opening keeps its name in the construction history. A new
// division starts a fresh scope with just the retained boundaries.
fn rim_names(sheet : @brep.Sheet, active : Array[String]) -> Array[String] {
  let used = active.copy()
  fn collect(s : @brep.Sheet) -> Unit {
    match s {
      Restore(base, key) => {
        used.push(key)
        collect(base)
      }
      Bound(base, loops) => {
        for w in loops {
          if w.outer {
            used.push(w.name)
          }
        }
        collect(base)
      }
      Swap(base) | Shift(base, _) | Offset(base, _, _) => collect(base)
      _ => ()
    }
  }
  collect(sheet)
  used
}

///|
fn opening_label(sheet : @brep.Sheet, active : Array[String]) -> String {
  let used = rim_names(sheet, active)
  let mut serial = 1
  while used.contains("opening-" + serial.to_string()) {
    serial += 1
  }
  "opening-" + serial.to_string()
}

///|
fn Desk::study_page(d : Desk, s : Study, error : String?) -> String {
  fn l(en : String, zh : String) {
    if d.zh {
      zh
    } else {
      en
    }
  }
  let html = StringBuilder()
  fn put(text : String) {
    html.write_string(text)
  }
  fn form(key : String) {
    put(
      "<form method=post action=/edit><input type=hidden name=version value='\{d.version}'>",
    )
    if key != "" {
      put("<input type=hidden name=sheet value='\{key}'>")
    }
  }
  fn button(action : String, label : String, attr : String) {
    put(
      "<button name=action value='\{action}' \{attr}>" +
      safe(label) +
      "</button>",
    )
  }
  fn thicken(key : String, n : Int32) {
    put(
      "<details><summary>" +
      (if key == "shared" {
        l("Thicken shared sheet", "加厚重合曲面")
      } else {
        l("Thicken in a new scene", "加厚并新建场景")
      }) +
      "</summary>",
    )
    form(key)
    put(
      "<label>" +
      l("Normal", "法向厚度") +
      "<input type=number required name=distance step=any value=0.25></label><label>" +
      l("Fit", "拟合公差") +
      "<input type=number required name=tol step=any value=0.001></label>",
    )
    button(
      "solid",
      if n == 1 {
        l("Create solid", "创建实体")
      } else {
        l(
          "Create " + n.to_string() + " solids",
          "创建 " + n.to_string() + " 个实体",
        )
      },
      "class=primary",
    )
    put("</form></details>")
  }
  fn shift() {
    put("<div class=shift>")
    for (k, title) in [("dx", "ΔX"), ("dy", "ΔY"), ("dz", "ΔZ")] {
      put(
        "<label>\{title}<input type=number required step=any name='\{k}' value=0></label>",
      )
    }
    put("</div>")
  }
  put(
    "<!doctype html><html lang='" +
    l("en", "zh-CN") +
    "'><head><meta charset=utf-8><meta name=viewport content='width=device-width, initial-scale=1'><title>MoonMold · " +
    l("Sheet intersection", "曲面相交") +
    "</title><style>" +
    style +
    study_style +
    "</style></head><body class=study>",
  )
  put("<header><strong>MoonMold</strong>")
  form("")
  button(
    "undo",
    l("Undo", "撤销"),
    if s.undo.is_empty() {
      "disabled"
    } else {
      ""
    },
  )
  button(
    "redo",
    l("Redo", "重做"),
    if s.redo.is_empty() {
      "disabled"
    } else {
      ""
    },
  )
  button("language", l("中文", "English"), "")
  put("</form><nav>")
  form("")
  button("close", l("Back to scene", "返回场景"), "")
  put(
    "</form><a class=primary download href=/pair.json>" +
    l("Save sheet pair", "保存曲面对") +
    "</a></nav></header>",
  )
  if error is Some(msg) {
    put(
      "<div role=alert>" +
      l("Change rejected. ", "修改未应用。") +
      safe(
        match msg {
          "Use distinct sheet loop names" =>
            l(
              "Choose a new name without a slash. Filled openings keep their names.",
              "请用未使用过且不含斜杠的名称。填回的孔洞仍保留原名。",
            )
          "Use a normalized UV centre and positive spans below one" =>
            l(
              "Use a centre from 0 to 1 and spans strictly between 0 and 1.", "中心坐标范围为 0 到 1，跨度须大于 0 且小于 1。",
            )
          "Move the cutter or specify another sheet" =>
            l(msg, "请移动切割曲面或指定另一张曲面。")
          "Expected a sheet recipe" =>
            l(msg, "请输入有效的曲面配方。")
          "Check turn and height" =>
            l(
              "Use a finite turn and height from 0 to 1.", "周向位置须为有限数，高度须在 0 到 1 之间。",
            )
          "Sleeve reaches axis" =>
            l(
              "Increase the bulge so the sleeve stays clear of its axis.", "请增大中部鼓量，使套筒与轴线保持间距。",
            )
          "Check twist dimensions" =>
            l(
              "Use positive dimensions and 1–4 turns in either direction.", "尺寸须为正数，圈数可选正反向 1 到 4 圈。",
            )
          "Enter turn and height per line" =>
            l(
              "Enter two numbers per line, separated by a space.", "每行填写两个数，中间用空格分隔。",
            )
          "Provide three sector vertices" =>
            l(
              "Enter at least three points. The last connects back to the first.",
              "请至少输入三个点。末点会自动连回起点。",
            )
          "Crossing trims on a periodic support" =>
            l(
              "Separate the outlines on every turn. Check the spacing between turns.",
              "边界不能相交或接触，请检查各圈之间的间距。",
            )
          "Opening lies outside the selected sector" =>
            l(
              "Place the whole opening inside the outline.", "请把整个孔洞放在轮廓内。",
            )
          "Nested openings on a periodic support" =>
            l(
              "Keep each opening outside the other openings.", "孔洞之间不能嵌套。",
            )
          "Provide two winding rims" =>
            l(msg, "请同时填写下沿和上沿。")
          "Collapsed sheet band"
          | "Rims intersect across the periodic seam"
          | "Ambiguous winding seam"
          | "Self-intersecting sheet trim /band"
          | "Collapsed trim in /band" =>
            l(
              "Separate the two rims and check for crossings in adjacent turns.",
              "请分开两条边界，并检查与相邻一圈是否相交。",
            )
          "Opening lies outside the selected winding band"
          | "Opening crosses a winding rim" =>
            l(
              "Keep the opening inside the band.", "请将孔洞完整保留在环带内。",
            )
          "Invalid trim interval" =>
            l(
              "Set the start below the end, both between 0 and 1.", "起点须小于终点，且均在 0 到 1 之间。",
            )
          "No separating sheet intersection" =>
            l(
              "The sheets no longer intersect. Adjust the limits or position.", "两张曲面已无交线，请调整范围或位置。",
            )
          _ => msg
        },
      ) +
      "</div>",
    )
  }
  put("<main>")
  for
    (key, name, recipe, cells, choice) in [
      ("a", "A", s.source.first, s.division.first, s.source.keep_first),
      ("b", "B", s.source.second, s.division.second, s.source.keep_second),
    ] {
    let axis = s.division.axis(key == "b")
    let periodic = axis != 0
    put(
      "<article class='\{key}'><h1>" +
      l("Sheet ", "曲面 ") +
      name +
      "</h1><p>" +
      (if axis == 3 {
        l("Both directions wrap", "左右、上下边相接")
      } else if periodic {
        l("Edges wrap", "左右边相接")
      } else {
        l("Select regions", "选择保留区域")
      }) +
      "<b>mm²</b></p>",
    )
    let selection = s.selection(key == "b")
    let lost = selection.missing.length()
    form(key)
    put(
      "<input type=hidden name=action value='" +
      (if lost == 0 { "toggle" } else { "keep" }) +
      "'><div class=chart><svg viewBox='0 0 1 1' aria-hidden=true fill-rule='evenodd'>",
    )
    for piece in cells {
      let alpha = if choice.contains(piece.key) { "0.68" } else { "0.14" }
      // Draw all translates in one even-odd path. The end of an
      // opening across the seam subtracts from the neighbouring turn.
      let path = StringBuilder()
      let outline = StringBuilder()
      for w in piece.loops {
        for (dx, dy) in chart_copies(w, axis) {
          let data = loop_outline(w, p => (p.x + dx, 1 - p.y - dy), false)
          path.write_string(data)
          if axis == 3 && w.name == "" {
            continue
          }
          outline.write_string(
            if w.name == "/band" {
              loop_outline(
                w,
                p => (p.x + dx, 1 - p.y - dy),
                true,
                both=axis == 3,
              )
            } else {
              data
            },
          )
        }
      }
      let data = path.to_string()
      put(
        "<path fill='currentColor' fill-opacity='\{alpha}' d='\{data}'/><path fill='none' stroke='currentColor' stroke-width='.006' d='\{outline.to_string()}'/>",
      )
    }
    let marks = s.division.imprints(key == "b")
    let contacts = s.division.tangencies
    for i, seam in marks.map(index => s.division.seams[index]) + contacts {
      let ink = if i < marks.length() { "#ffac66" } else { "#a0f3ff" }
      let uv = if key == "a" { seam.first } else { seam.second }
      let n = (uv.poles.length() * 3).clamp(min=48, max=512)
      let offsets = chart_copies({ name: "", outer: false, edges: [uv], }, axis)
      let path = StringBuilder()
      for (dx, dy) in offsets {
        for j in 0..<=n {
          let p = uv.at(j.to_double() / n.to_double()).point
          path.write_string(if j == 0 { "M" } else { "L" })
          path.write_string(
            diagram_number(p.x + dx) + " " + diagram_number(1 - p.y - dy),
          )
        }
      }
      put(
        "<path fill='none' stroke='\{ink}' stroke-width='.011' stroke-dasharray='.036 .018' d='\{path.to_string()}'/>",
      )
    }
    for t in s.division.touches {
      let (u, v) = s.division.support(key == "b").project(t.point)
      put(
        "<circle cx='\{u}' cy='\{1.0-v}' r='.027' stroke='#07242c' stroke-width='.008' fill='#a0f3ff'/>",
      )
    }
    put("</svg>")
    for i, piece in cells {
      let q = if cells.length() == 1 &&
        !periodic &&
        piece.loops.length() == 1 &&
        (!contacts.is_empty() || !s.division.touches.is_empty()) &&
        piece.key.rim.all(item => item.0 == "") {
        @solid.v(0.2, 0.8, 0)
      } else {
        piece.label_uv
      }
      let label = l("Region ", "区域 ") + name + (i + 1).to_string()
      put(
        "<button name=index value='\{i}' title='\{label}' aria-label='\{label}' aria-pressed='\{choice.contains(piece.key)}' style='left:\{q.x*100}%;top:\{100.0-q.y*100}%'>\{i+1}</button>",
      )
    }
    put("</div>")
    if !marks.is_empty() {
      put(
        "<p class=imprint>" +
        l(
          "Dashed lines leave the material connected.", "虚线处材料仍相连。",
        ) +
        "</p>",
      )
    }
    for i, piece in cells {
      put(
        "<button class=area name=index value='\{i}' aria-pressed='\{choice.contains(piece.key)}'>\{name}\{i+1}<b>" +
        diagram_number(piece.area_mm2) +
        "</b></button>",
      )
    }
    put("</form>")
    form(key)
    put("<div class=pick>")
    button(
      "all",
      l("All", "全选"),
      if choice.length() == cells.length() && lost == 0 {
        "disabled"
      } else {
        ""
      },
    )
    button(
      "clear",
      l("Clear", "清空"),
      if choice.is_empty() {
        "disabled"
      } else {
        ""
      },
    )
    put("</div></form>")
    let n = selection.recipes.length()
    if n > 0 {
      let size = diagram_number(selection.area_mm2)
      put(
        "<p class=total>" +
        l(if n == 1 { "1 sheet" } else { "\{n} sheets" }, "\{n} 张曲面") +
        "<b>\{size} mm²</b></p>",
      )
      let suffix = if n == 1 { "sheet" } else { "sheets" }
      put(
        "<a download href='/\{key}.\{suffix}.json'>" +
        (if n == 1 {
          l("Save open sheet", "保存开放曲面")
        } else {
          l("Save sheet set", "保存曲面集")
        }) +
        " · \{name}</a>",
      )
      if n == 1 {
        let other = if key == "a" { "B" } else { "A" }
        put(
          "<details class=recut><summary>" +
          l("Cut again", "再次切割") +
          "</summary>",
        )
        form(key)
        put(
          "<p>" +
          l(
            "Keep \{name}. Move \{other} for the next cut (mm).",
            "保留 \{name}，移动 \{other} 继续切割（mm）。",
          ) +
          "</p>",
        )
        shift()
        put(
          "<details><summary>" +
          l("Use a different cutter", "更换切割曲面") +
          "</summary><label>" +
          l("Sheet recipe (JSON)", "曲面配方（JSON）") +
          "<textarea name=cutter></textarea></label></details>",
        )
        button("recut", l("Cut \{name} again", "再次切割 \{name}"), "")
        put("</form></details>")
      }
      thicken(key, n)
    } else if lost > 0 {
      put(
        "<p class=lost>" +
        l(
          "Missing regions · \{lost}. Pick again to replace this selection.",
          "\{lost} 个区域已失效。重新点选将替换本侧选区。",
        ) +
        "</p>",
      )
    }
    if sheet_extent(recipe) is Some((_, limits)) {
      put(
        "<details class=recut><summary>" +
        l("Surface limits", "曲面范围") +
        "</summary>",
      )
      form(key)
      put(
        "<p>" +
        l(
          "Relative to the original surface (0–1).", "相对于原始曲面的参数范围（0–1）。",
        ) +
        "</p>",
      )
      for i, axis in ["u", "v"] {
        put("<div class=shift>")
        for j, label in [l(" start", " 起点"), l(" end", " 终点")] {
          let value = limits[i * 2 + j]
          put(
            "<label>" +
            axis.to_upper() +
            label +
            "<input name='\{axis}\{j}' type=number min=0 max=1 step=any required value='\{value}'></label>",
          )
        }
        put("</div>")
      }
      button("extent", l("Apply limits", "应用范围"), "")
      if limits != [0.0, 1, 0, 1] {
        button(
          "full-extent",
          l("Restore full surface", "恢复完整曲面"),
          "formnovalidate",
        )
      }
      put("</form></details>")
    }
    if key == "b" && twist_dimensions(s.source) is Some(shape) {
      put(
        "<details class=recut open><summary>" +
        l("Twisted cut", "扭转切割") +
        "</summary>",
      )
      form(key)
      for
        (field, label, value) in [
          ("radius", l("Base radius", "下沿半径"), shape.base),
          ("top", l("Top radius", "上沿半径"), shape.top),
          ("bulge", l("Bulge", "中部鼓量"), shape.bulge),
          ("height", l("Height", "高度"), shape.height),
          ("extra", l("Overhang", "伸出量"), shape.extra),
          ("bow", l("Cutter bow", "切面弓高"), shape.bow),
        ] {
        put(
          "<label>" +
          label +
          " · mm<input type=number " +
          (if field == "bulge" || field == "bow" { "" } else { "min=0.001 " }) +
          "step=any name='\{field}' required value='\{value}'></label>",
        )
      }
      put("<label>" + l("Turns", "圈数") + "<select name=turns>")
      for turn in [-4, -3, -2, -1, 1, 2, 3, 4] {
        put(
          "<option" +
          (if turn == shape.turns { " selected" } else { "" }) +
          ">\{turn}</option>",
        )
      }
      put(
        "</select></label><p>" +
        l(
          "Bulge changes the radius at half height. Use a negative value for a waist. Bow bends the cutter between its rails. Negative turns reverse the twist.",
          "鼓量调整半高处的半径，负值收腰。弓高控制两导轨之间的弯曲。圈数为负时反向旋转。",
        ) +
        "</p>",
      )
      button("twist", l("Update cut", "更新切割"), "class=primary")
      put("</form></details>")
    }
    if band_editor(recipe, s.division.axis(key == "b")) is Some(editor) {
      if !editor.active || editor.sector is Some(_) {
        let (text, show) = match (s.band_draft, editor.sector) {
          (Some(SectorDraft(side, raw)), _) if side == key => (raw, " open")
          (_, Some((_, saved))) => (saved, " open")
          _ => ("-0.125 0.1\n0.125 0.1\n2.125 0.9\n1.875 0.9", "")
        }
        put(
          "<details class='recut belt'\{show}><summary>" +
          l("Wrapped outline", "绕面轮廓") +
          "</summary>",
        )
        form(key)
        put(
          "<p>" +
          (if axis == 3 {
            l(
              "Enter U V per line. Both can cross 0 or 1. The last point connects to the first.",
              "每行填写 U V，均可跨过 0 和 1。末点自动连回起点。",
            )
          } else {
            l(
              "Enter turn and height (0–1) per line. Turns can exceed 1. The last point connects to the first.",
              "每行填写圈数和高度，空格分隔。圈数可超过 1，高度取 0 到 1。末点自动连回起点。",
            )
          }) +
          "</p><label>" +
          l("Outline points", "轮廓点") +
          "<textarea name=outline spellcheck=false required>" +
          safe(text) +
          "</textarea></label>",
        )
        button("sector", l("Apply outline", "应用轮廓"), "class=primary")
        if editor.active {
          button(
            "unband",
            l("Remove outline", "移除轮廓"),
            "formnovalidate",
          )
        }
        put("</form></details>")
      }
      if editor.sector is None {
        let (a, b, state) = match s.band_draft {
          Some(BandDraft(side, a, b)) if side == key => (a, b, " open")
          _ =>
            (editor.low, editor.high, if editor.active { " open" } else { "" })
        }
        put(
          "<details class='recut belt'\{state}><summary>" +
          l("Winding band", "环带边界") +
          "</summary>",
        )
        form(key)
        put(
          "<p>" +
          (if axis == 3 {
            l(
              "Enter U V per line, including the endpoint. Both rims must travel the same whole turns, for example 1 1.",
              "每行填写 U V，包含末点。两条边界的首末点位移须为相同的整数圈数，例如 1 1。",
            )
          } else {
            l(
              "One turn and height per line. Heights run from 0 to 1. The last point repeats the first one turn later.",
              "每行填写周向位置和高度，用空格分隔。高度取 0 到 1。末点自动接到下一圈的起点。",
            )
          }) +
          "</p>",
        )
        for
          (field, title, text) in [
            ("lower", l("Lower rim", "下沿"), a),
            ("upper", l("Upper rim", "上沿"), b),
          ] {
          put(
            "<label>" +
            title +
            "<textarea name=\{field} spellcheck=false required>" +
            safe(text) +
            "</textarea></label>",
          )
        }
        button("band", l("Apply band", "应用环带"), "class=primary")
        if editor.active {
          button(
            "unband",
            l("Remove band limits", "移除环带边界"),
            "formnovalidate",
          )
        }
        put("</form></details>")
      }
    }
    let openings = s.division.openings(key == "b")
    put(
      "<details class=recut><summary>" +
      l("Openings", "孔洞") +
      " · " +
      openings.length().to_string() +
      "</summary>",
    )
    for i, opening in openings {
      form(key)
      put("<input type=hidden name=hole value='\{i}'>")
      button("restore-hole", l("Fill ", "填回 ") + opening, "class=fill-hole")
      put("</form>")
    }
    let suggested = opening_label(recipe, openings)
    form(key)
    put(
      "<p>" +
      l(
        "Rectangular opening in chart coordinates (0–1).", "在参数图中开矩形孔，坐标范围 0–1。",
      ) +
      "</p>",
    )
    put(
      "<label>" +
      l("Name", "名称") +
      "<input required name=label value='\{suggested}'></label>",
    )
    for
      (k, title, value) in [
        ("u", l("Centre U", "中心 U"), if periodic { "0" } else { "0.25" }),
        ("v", l("Centre V", "中心 V"), "0.25"),
        ("width", l("U span", "U 跨度"), "0.06"),
        ("height", l("V span", "V 跨度"), "0.1"),
      ] {
      put(
        "<label>" +
        title +
        "<input type=number step=any min=0 max=1 required name='\{k}' value='\{value}'></label>",
      )
    }
    button("opening", l("Add opening", "添加孔洞"), "")
    put("</form></details>")
    put(
      "<details><summary>" +
      l("Move sheet", "移动曲面") +
      " · mm</summary>",
    )
    form(key)
    shift()
    button("offset", l("Move sheet", "移动曲面") + " " + name, "")
    put("</form></details>")
    let list = editors(Json(recipe)) catch { _ => [] }
    for k, e in list {
      let (m, n) = e.grid.size()
      if e.grid is Path(_) {
        let title = l("Move rail \{k+1} pole", "移动导轨 \{k+1} 控制点")
        put("<details><summary>" + title + "</summary>")
        form(key)
        put(
          "<input type=hidden name=net value='\{k}'><input type=hidden name=v value=1><label>" +
          l("Pole", "控制点") +
          " · 1–\{m}<input type=number name=u required min=1 max='\{m}' value='\{m/2+1}'></label>",
        )
        shift()
        button("adjust", title + " · mm", "")
        put("</form></details>")
        continue
      }
      let title = if e.grid is Net(_) {
        l("Move pole", "移动控制点")
      } else {
        l("Move crossing", "移动交点")
      }
      put("<details><summary>" + title + " · \{m} × \{n}</summary>")
      form(key)
      put(
        "<input type=hidden name=net value='\{k}'><div class=pair><label>U<input type=number name=u required min=1 max='\{m}' value='\{m/2+1}'></label><label>V<input type=number name=v required min=1 max='\{n}' value='\{n/2+1}'></label></div>",
      )
      shift()
      button("adjust", title + " · mm", "")
      put("</form></details>")
    }
    put("</article>")
    if key == "a" {
      put("<section>")
      form("")
      for
        (action, title) in [
          ("iso", l("Isometric", "轴测")),
          ("top", l("Top", "俯视")),
          ("front", l("Front", "前视")),
          ("right", l("Right", "右视")),
        ] {
        button(action, title, "aria-pressed='\{d.angle==action}'")
      }
      put(
        "</form><div class=view>" +
        (d.sheet_view(s) catch {
          _ => l("View unavailable", "无法生成视图")
        }) +
        "</div><p class=meetings>",
      )
      if !s.division.seams.is_empty() {
        put("<span><i></i>" + l("Shared section", "公共交线") + "</span>")
      }
      if !s.division.touches.is_empty() {
        put(
          "<span><i class=point></i>" +
          l("Point contact", "相切点") +
          " · " +
          s.division.touches.length().to_string() +
          "</span>",
        )
      }
      if !s.division.tangencies.is_empty() {
        put(
          "<span><i class=tangent></i>" +
          l("Tangent contact", "相切曲线") +
          "</span>",
        )
      }
      if !s.division.overlaps.is_empty() {
        let mut total = 0.0
        for patch in s.division.overlaps {
          total += patch.area_mm2
        }
        put(
          "<span><i class=patch></i>" +
          l("Coincident area", "重合面积") +
          " · " +
          diagram_number(total) +
          " mm²</span>",
        )
      }
      if s.division.seams.is_empty() {
        put(
          "<span>" +
          l("Both sheets remain whole.", "两张曲面均未分割。") +
          "</span>",
        )
      }
      put("</p>")
      if s.division.shared_holes() is Some(_) {
        put(
          "<div class=shared><a download href=/shared.sheet.json>" +
          l("Save shared sheet", "保存重合曲面") +
          "</a>",
        )
        thicken("shared", 1)
        put("</div>")
      }
      put("</section>")
    }
  }
  put(
    "</main><details class=source><summary>" +
    l("Edit both sheet recipes", "编辑两张曲面的源文件") +
    "</summary>",
  )
  form("")
  put(
    "<textarea name=text required aria-label='" +
    l("Sheet pair", "曲面对") +
    "'>" +
    safe(Json(s.source).stringify(indent=2)) +
    "</textarea>",
  )
  button("source", l("Rebuild pair", "重建曲面对"), "class=primary")
  put("</form></details></body></html>")
  html.to_string()
}

///|
let study_style : String =
  #|.study main{grid-template-columns:270px minmax(0,1fr) 270px}.study h1{border-left:4px solid var(--accent);padding-left:9px}.study .a{--accent:#8cd6c3}.study .b{--accent:#99c6f6}.chart{position:relative;aspect-ratio:1;margin:16px 4px 12px;color:var(--accent);background:#0e1822}.chart svg{width:100%;height:100%;overflow:hidden}.chart button{position:absolute;transform:translate(-50%,-50%);padding:0;border-radius:50%;background:#dae7ef;color:#10202f;width:29px;height:29px;margin:0;border-color:#132430;font-weight:600}.chart button[aria-pressed=true]{color:#fff;background:#0c2636;border:2px solid white}.study article a{display:block;margin:12px 0;color:var(--accent);text-align:center}.area{margin:4px 0;text-align:left}.study .area[aria-pressed=true]{border-color:var(--accent);color:var(--accent)}.study details{border-top:1px solid var(--line);margin-top:6px}.study .view svg{width:100%;max-height:calc(100dvh - 220px)}.shift{display:flex;gap:6px}.shift label{display:block;min-width:0}.shift input{width:100%;margin-top:6px;padding:7px}.lost{color:#ffcc93}.study section p{padding:0 16px;justify-content:start;gap:10px}.study i{display:inline-block;background:#e1803c;width:24px;height:3px}
  #|.study .meetings{flex-wrap:wrap;line-height:1.45}.meetings span{display:flex;align-items:center;gap:8px}.meetings .point{width:10px;height:10px;border-radius:50%;background:#88deeb}.meetings .tangent{background:none;border-top:3px dashed #88deeb}.meetings .patch{height:12px;background:#488490;border:1px solid #88deeb}
  #|.study .shared{padding:4px 16px 10px;display:flex;align-items:baseline;flex-wrap:wrap;gap:4px 18px}.study .shared details{margin:0;border:0}.shared form{padding:0}.shared input{width:82px}.shared details[open]{flex-basis:100%}.shared summary{padding:6px 0}.shared a{color:var(--a)}.study .view{min-height:0}.study .view svg{height:100%;min-height:0}
  #|.study .imprint{display:block;color:#ffbf88;line-height:1.45;margin-bottom:10px}
  #|.fill-hole{overflow-wrap:anywhere;white-space:normal;height:auto}.recut p{display:block;line-height:1.45}.recut textarea{display:block;width:100%;height:92px;margin-top:5px}.recut label:has(textarea){display:block}.recut details summary{font-weight:400}
  #|.study .belt textarea{height:8.7em;line-height:1.25;resize:vertical;margin:4px 0 6px;padding:7px}.study .belt p{margin-top:0}.study .belt form button{margin-top:4px}
  #|.pick{display:flex;gap:6px;margin-top:5px}.pick button{flex:1;margin:0}.study .total{color:var(--accent);flex-wrap:wrap;gap:4px;font-variant-numeric:tabular-nums}.study .lost{line-height:1.5}
  #|@media(max-width:930px){.study main{display:grid;grid-template-columns:1fr 1fr}.study section{grid-column:1/-1;grid-row:1;position:static;height:auto}.study .view svg{max-height:36vh}.study article{overflow:visible;max-height:none}}@media(max-width:530px){.study article{padding:10px}.study .area{padding:8px}.study article a{padding:8px 4px}.study input{padding:6px 3px}.chart button{width:25px;height:25px}.study article form label{display:block}.study article input{width:100%}.study section p{margin:7px 0}.study header form{margin:0}.study header{justify-content:space-between}}
