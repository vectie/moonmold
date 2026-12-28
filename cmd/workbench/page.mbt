///|
fn safe(text : String) -> String {
  text
  .replace_all(old="&", new="&amp;")
  .replace_all(old="<", new="&lt;")
  .replace_all(old=">", new="&gt;")
  .replace_all(old="\"", new="&quot;")
}

///|
fn Desk::page(d : Desk, error : String?) -> String {
  fn l(en : String, zh : String) {
    if d.zh {
      zh
    } else {
      en
    }
  }
  let active = d.model.parts[d.selected]
  let html = StringBuilder()
  fn put(s : String) {
    html.write_string(s)
  }
  fn start() {
    put(
      "<form method=post action=/edit><input type=hidden name=version value='\{d.version}'>",
    )
  }
  fn button(key : String, title : String, state : String) {
    put("<button name=action value='\{key}' \{state}>\{safe(title)}</button>")
  }
  fn field(key : String, title : String, n : Double) {
    put(
      "<label>\{title}<input name='\{key}' type=number step=any required value='\{n}'></label>",
    )
  }
  let lang = l("en", "zh-CN")
  put(
    "<!doctype html><html lang='\{lang}'><head><meta charset=utf-8><meta name=viewport content='width=device-width, initial-scale=1'><title>MoonMold · \{active.id}</title><style>" +
    style +
    "</style></head><body>",
  )
  put("<header><strong>MoonMold</strong><span class=unit>mm</span>")
  start()
  button(
    "undo",
    l("Undo", "撤销"),
    if d.undo.is_empty() {
      "disabled"
    } else {
      ""
    },
  )
  button(
    "redo",
    l("Redo", "重做"),
    if d.redo.is_empty() {
      "disabled"
    } else {
      ""
    },
  )
  button("language", l("中文", "English"), "")
  put(
    "</form><nav><a download href=/model.scene.json>" +
    l("Save scene", "保存场景") +
    "</a><a class=primary download href=/model.step>" +
    l("Export STEP", "导出 STEP") +
    "</a></nav></header>",
  )
  if error is Some(msg) {
    put(
      "<div role=alert>" +
      l(
        "Change not applied. Check the input. ", "修改未应用，请检查输入。 ",
      ) +
      safe(msg) +
      "</div>",
    )
  }
  put(
    "<main><aside><h2>" +
    l("Objects", "对象") +
    " <small>\{d.model.parts.length()}</small></h2>",
  )
  for i, p in d.model.parts {
    start()
    put("<input type=hidden name=index value='\{i}'>")
    button("pick", p.id, if d.selected == i { "aria-current=true" } else { "" })
    put("</form>")
  }
  put("<h2>" + l("Add object", "添加对象") + "</h2>")
  start()
  button("box", l("+ Box", "＋ 长方体"), "")
  button("cylinder", l("+ Cylinder", "＋ 圆柱"), "")
  put(
    "</form><details><summary>" + l("New scene", "新建场景") + "</summary>",
  )
  start()
  button("newbox", l("Box", "长方体"), "")
  button("newcylinder", l("Cylinder", "圆柱"), "")
  button("sample", l("Drilled plate", "双孔板"), "")
  put("</form></details></aside><section>")
  start()
  for
    (key, label) in [
      ("iso", l("Isometric", "轴测")),
      ("top", l("Top", "俯视")),
      ("front", l("Front", "前视")),
      ("right", l("Right", "右视")),
    ] {
    button(
      key,
      label,
      if key == d.angle {
        "aria-pressed=true"
      } else {
        "aria-pressed=false"
      },
    )
  }
  put(
    "</form><div class=view><img src='/view.png?v=\{d.version}' alt='" +
    l("Model preview", "模型预览") +
    "'></div></section><article><h1>\{active.id}</h1>",
  )
  let (x, y, z, base) = placement(active.shape)
  start()
  if base is ["Cut", _, Array(tools)] {
    if tools.any(tool => bore(tool) is Some(_)) {
      put("<h2>" + l("Cut diameter · mm", "切除直径 · mm") + "</h2>")
    }
    for k, tool in tools {
      if bore(tool) is Some(diameter) {
        field(
          "bore-" + k.to_string(),
          l("Cut ", "切除 ") + (k + 1).to_string(),
          diameter,
        )
      }
    }
  } else if base is ["Box", Number(w, ..), Number(b, ..), Number(h, ..)] {
    put("<h2>" + l("Dimensions · mm", "尺寸 · mm") + "</h2>")
    field("width", l("Width", "宽度"), w)
    field("depth", l("Depth", "深度"), b)
    field("height", l("Height", "高度"), h)
  } else if base is ["Cylinder", Number(a, ..), Number(b, ..), Number(h, ..), _] &&
    a == b {
    put("<h2>" + l("Dimensions · mm", "尺寸 · mm") + "</h2>")
    field("diameter", l("Diameter", "直径"), a)
    field("height", l("Height", "高度"), h)
  }
  put("<h2>" + l("Translation · mm", "平移 · mm") + "</h2>")
  field("x", "X", x)
  field("y", "Y", y)
  field("z", "Z", z)
  button("apply", l("Apply changes", "应用修改"), "class=primary")
  put("</form><h2>" + l("Selection", "所选对象") + "</h2>")
  if active.display {
    put("<p>" + l("Presentation only", "仅供展示") + "</p>")
  } else {
    let value = (active.volume * 1000).round() / 1000
    put("<p>" + l("Volume", "体积") + "<b>\{value} mm³</b></p>")
  }
  put(
    "<p>" +
    l("Faces", "面") +
    "<b>\{active.faces}</b></p><p>" +
    l("Edges", "边") +
    "<b>\{active.edges}</b></p>",
  )
  if d.model.parts.length() > 1 {
    start()
    button("delete", l("Remove object", "移除对象"), "class=danger")
    put("</form>")
  }
  put(
    "</article></main><details class=source><summary>" +
    l(
      "Edit source or paste a STEP file", "编辑场景源文件或粘贴 STEP 内容",
    ) +
    "</summary>",
  )
  start()
  put(
    "<textarea name=text required aria-label='" +
    l("Scene JSON or STEP", "场景 JSON 或 STEP") +
    "'>" +
    safe(d.model.source.stringify(indent=2)) +
    "</textarea>",
  )
  button(
    "source",
    l("Rebuild from source", "从源文件重建"),
    "class=primary",
  )
  put("</form></details></body></html>")
  html.to_string()
}

///|
let style : String =
  #|main>*,label input,section .view{min-width:0}.view{grid-template-columns:minmax(0,1fr)}.unit{margin-left:5px}aside small{margin-left:6px}h1{overflow-wrap:anywhere}
  #|:root{font:14px/1.45 system-ui,'PingFang SC',sans-serif;color-scheme:dark;color:#eaf1f6;background:#10171f;--line:#34424f;--a:#a6d6c9;--sub:#afbecb}
  #|*{box-sizing:border-box}body,form,h1,h2{margin:0}button,a,textarea,input{border-radius:6px;font:inherit;color:inherit;border:1px solid var(--line);background:#1a242e;padding:8px 12px}button,a,summary{cursor:pointer;text-decoration:none;font-size:13px}button:disabled{opacity:.55;cursor:default}button:not(:disabled):hover,a:hover{background:#30424e;color:white}button[aria-current],button[aria-pressed=true]{background:#22473f;color:#b7ebdd;border-color:#376459}.primary{background:var(--a);color:#122a25;font-weight:600}.danger{color:#ffc1b7}
  #|:focus-visible{outline:2px solid var(--a);outline-offset:2px}::selection{background:#ace4d4;color:#10201c}header,header form,nav,section form{display:flex;align-items:center;gap:6px;flex-wrap:wrap}header{padding:12px 18px;gap:14px;background:#0c1219;border-bottom:1px solid var(--line)}strong,h1{font-size:17px}nav{margin-left:auto}.unit,small{color:var(--sub);font:13px ui-monospace,monospace}main{display:grid;grid-template-columns:195px minmax(0,1fr) 265px;min-height:calc(100dvh - 116px)}
  #|aside,article{padding:18px;background:#151e28}h1,button,b{overflow-wrap:anywhere}h2{font-size:13px;font-weight:500;color:var(--sub);margin:20px 0 10px}aside h2:first-child{margin-top:0}small,b{float:right;color:#eaf1f6}aside button{width:100%;text-align:left;margin:3px 0}summary{color:var(--a);padding:12px 0}
  #|section{display:flex;flex-direction:column;border-inline:1px solid var(--line)}section form{padding:10px 12px}section button,header button{background:transparent;border-color:transparent}.view{background:#e4ebef;flex:1;display:grid;place-items:center;overflow:hidden}.view img{width:100%;max-height:calc(100dvh - 190px);object-fit:contain}
  #|label,p{font-size:13px;color:var(--sub);display:flex;justify-content:space-between;align-items:center;margin:8px 0;gap:5px}input{width:65%;color:#edf7fd;font:14px ui-monospace,monospace;background:#0f161e}article button{width:100%;margin-top:10px}b{font-weight:500;font-variant-numeric:tabular-nums}
  #|.source{padding:0 18px;border-top:1px solid var(--line)}textarea{width:100%;height:55vh;display:block;margin:0 0 12px;font:13px/1.5 monospace}.source button{margin-bottom:16px}[role=alert]{color:#ffcdc6;padding:12px 18px;background:#4a2325}
  #|@media(max-width:860px){main{grid-template-columns:minmax(0,1fr) 240px}section{grid-column:1/-1;grid-row:1}.view img{max-height:45vh}header,section form{gap:2px;padding:8px}button,a{padding:10px}aside,article{padding:12px}}
  #|@media(max-width:540px){main{display:flex;flex-direction:column}section{order:-1}nav{width:100%;justify-content:flex-end;gap:8px}aside form{display:inline-block;margin-right:6px}aside button{width:auto}aside{border-bottom:1px solid var(--line)}aside h2{display:inline-block;margin:8px 8px 8px 0}header form{margin-left:auto}section form{justify-content:center}summary{padding:10px 0}input{font-size:16px}.view img{min-height:210px}}
