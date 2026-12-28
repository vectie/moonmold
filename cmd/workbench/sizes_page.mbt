///|
fn Desk::sizes_page(d : Desk, s : Sizes, error : String?) -> String {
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
  fn form() {
    put(
      "<form method=post action=/edit><input type=hidden name=version value='\{d.version}'>",
    )
  }
  fn action(key : String, title : String, disabled : Bool) {
    let attr = if disabled { "disabled" } else { "" }
    put("<button name=action value='\{key}' \{attr}>\{title}</button>")
  }
  fn label(cell : @scene.SizeCell) -> String {
    match cell.field {
      "Width" => l("Width", "宽度")
      "Height" => l("Height", "高度")
      "Depth" => l("Depth", "深度")
      "Diameter" => l("Diameter", "直径")
      "Thickness" => l("Thickness", "厚度")
      "Twist" => l("Twist", "扭转角") + " °"
      "Suppress" => l("Suppressed", "已抑制")
      "RadiusProfile" =>
        l("Radius", "半径") +
        " @ " +
        diagram_number(cell.station.unwrap_or(0))
      key => key.replace_all(old="Path", new=l("Constraint ", "约束 "))
    }
  }
  let rows = size_rows(s.grid)
  let bad = rows.filter(row => row is { "ok": false, .. }).length()
  let total = rows.length()
  let valid = total - bad
  let title = l("Sizes", "尺寸配置")
  put(
    "<!doctype html><html lang='" +
    l("en", "zh-CN") +
    "'><head><meta charset=utf-8><meta name=viewport content='width=device-width, initial-scale=1'><title>MoonMold · \{title}</title><style>" +
    style +
    sizes_style +
    "</style></head><body class=sizes><header><strong>MoonMold</strong>",
  )
  form()
  action("undo", l("Undo", "撤销"), s.undo.is_empty())
  action("redo", l("Redo", "重做"), s.redo.is_empty())
  action("language", l("中文", "English"), false)
  put("</form><nav>")
  form()
  action("close", l("Back to scene", "返回场景"), false)
  action("drawings", l("Drawings", "工程图"), s.selected() is None)
  put(
    "</form><a download href=/results.json>" +
    l("Report", "下载报告") +
    "</a><a class=primary download href=/sizes.json>" +
    l("Save table", "保存配置表") +
    "</a></nav></header>",
  )
  if error is Some(note) {
    let message = match note {
      "Select values to replace" => l(note, "请勾选要替换的数值。")
      "Enter a shared value" =>
        l(note, "请填写统一值，或取消勾选。")
      "Stale revision" => l(note, "页面已过期，请刷新。")
      _ => note
    }
    put("<div role=alert>" + safe(message) + "</div>")
  }
  put(
    "<main><div class=matrix><div class=totals><h1>\{title}</h1><span>" +
    l("\{valid} of \{total} built", "\{valid} / \{total} 已生成") +
    "</span>",
  )
  if bad > 0 {
    put(
      "<a class=danger href='#issue'>" +
      l("\{bad} to review", "\{bad} 项待修正") +
      "</a>",
    )
  }
  put("</div>")
  form()
  put(
    "<input type=hidden name=action value=sizes><div class=fill><label>" +
    l("Set checked values to", "统一修改勾选项") +
    "<input type=number name=fill step=any></label><button class=primary>" +
    l("Rebuild table", "重建配置表") +
    "</button></div>",
  )
  let mut issue = true
  for i, row in rows {
    guard row is { "id": String(id), .. } else { continue }
    let failed = row is { "ok": false, .. }
    let attr = if failed && issue {
      issue = false
      "id=issue"
    } else {
      ""
    }
    put(
      "<div class=entry \{attr}><div class=line><button name=show value='\{i}' aria-pressed='\{i==s.active}'>" +
      safe(id) +
      "</button>",
    )
    if row is { "error": String(message), .. } {
      put(
        "<span class=danger>" +
        l("Review", "待修正") +
        "</span></div><div class=why>" +
        safe(message) +
        "</div>",
      )
    } else if row is { "parts": Array(parts), .. } {
      let mut volume = 0.0
      for part in parts {
        if part is { "properties": { "volume_mm3": Number(n, ..), .. }, .. } {
          volume += n
        }
      }
      put("<b>" + diagram_number(volume) + " mm³</b></div>")
    }
    if s.grid.cells[i].is_empty() {
      put("<p>" + l("Source dimensions", "沿用源尺寸") + "</p>")
    }
    for cell in s.grid.cells[i] {
      let path = safe(cell.object + " / " + cell.feature).replace_all(
        old="'",
        new="&#39;",
      )
      let tag = label(cell)
      let k = cell.index
      if cell.value is Some(value) {
        let caption = safe(id) + " · " + path + " · " + tag
        put(
          "<div class=value><input type=checkbox name=link\{k} aria-label='" +
          l("Set together", "统一修改") +
          " · \{caption}'><label><span>\{path}</span><span>\{tag}</span><input type=number name=n\{k} step=any required value='\{value}' aria-label='\{caption}'></label></div>",
        )
      } else {
        put("<p>\{path}<span>\{tag}</span></p>")
      }
    }
    put("</div>")
  }
  put("</form></div><section>")
  guard rows.get(s.active) is Some(active) && active is { "id": String(id), .. } else {
    return ""
  }
  put("<div class=selected><strong>" + safe(id) + "</strong>")
  if s.selected() is Some(_) {
    form()
    for
      (key, name) in [
        ("iso", l("Isometric", "轴测")),
        ("top", l("Top", "俯视")),
        ("front", l("Front", "前视")),
        ("right", l("Right", "右视")),
      ] {
      put(
        "<button name=action value='\{key}' aria-pressed='\{d.angle==key}'>\{name}</button>",
      )
    }
    put(
      "</form></div><div class=view><img src='/view.png?v=\{d.version}' alt='" +
      l("Preview", "预览") +
      " · " +
      safe(id) +
      "'></div><div class=components>",
    )
    if active is { "parts": Array(parts), .. } {
      for part in parts {
        if part
          is {
            "id": String(key),
            "properties": { "volume_mm3": Number(n, ..), .. },
            "faces": Number(count, ..),
            ..
          } {
          put(
            "<p><span>" +
            safe(key) +
            " · " +
            l("\{count} faces", "\{count} 个面") +
            "</span><b>" +
            diagram_number(n) +
            " mm³</b></p>",
          )
        }
      }
    }
    put(
      "</div><div class=downloads><a download href=/model.scene.json>" +
      l("Save variant", "保存此配置") +
      "</a><a download href=/model.step>" +
      l("Export STEP", "导出 STEP") +
      "</a></div>",
    )
  } else {
    put(
      "</div><div class=empty>" +
      l(
        "No geometry for this size. Correct its values and rebuild.", "此配置未生成几何，请修正对应数值并重建。",
      ) +
      "</div>",
    )
  }
  put("</section></main></body></html>")
  html.to_string()
}

///|
let sizes_style : String =
  #|.sizes main{grid-template-columns:minmax(370px,42%) minmax(0,1fr);min-height:calc(100dvh - 62px)}.sizes section{height:calc(100dvh - 62px);overflow:auto}.sizes .view img{display:block;max-height:100%;max-width:100%;width:100%;height:100%;object-fit:contain}.sizes .view{min-height:200px;grid-template-rows:minmax(0,1fr)}
  #|.matrix{background:#151e28;padding:0 18px 24px}.totals,.fill,.line,.value,.selected,.downloads{display:flex;align-items:center;gap:10px}.totals,.selected,.downloads{flex-wrap:wrap}.totals{padding:14px 0 6px}.totals span{color:var(--sub);font-size:13px}.totals a,.line b,.line span,.selected form{margin-left:auto}.fill{position:sticky;top:0;padding:8px 0;background:#151e28;border-bottom:1px solid var(--line);justify-content:space-between;z-index:1}.fill label{justify-content:start;gap:10px}.fill input,.value input[type=number]{width:92px;padding:7px}
  #|.entry{padding:12px 0;border-bottom:1px solid var(--line);scroll-margin-top:72px}.line button{padding:6px 12px}.why,.empty{color:#ffbf99;font-size:13px;overflow-wrap:anywhere}.why{margin:8px 0}.empty{padding:18px}.line b{font-size:14px}.value label{flex:1;min-width:0;margin:4px 0;gap:10px}.value span:first-child{flex:1;overflow-wrap:anywhere}.value input[type=checkbox]{width:16px;height:16px;accent-color:var(--a);margin:0}.selected,.components,.downloads{padding:10px 16px}.selected strong{overflow-wrap:anywhere}.selected form{padding:0}.components{max-height:22vh;overflow:auto}.downloads{padding-top:0}
  #|@media(max-width:860px){.sizes main{display:flex;flex-direction:column}.sizes section{position:static;height:auto;order:-1}.sizes .view{height:32vh}.matrix{padding:0 12px}.selected{padding:8px 12px}.sizes header{justify-content:space-between}.sizes nav{flex-wrap:wrap}.sizes .components{padding:4px 12px}.fill input,.value input[type=number]{width:74px}.fill{flex-wrap:wrap}.selected form{margin:0}.sizes header form{margin:0}}
