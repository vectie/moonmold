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
  if d.book is Some(book) && book.active {
    return d.drawing_page(book, error)
  }
  if d.sizes is Some(s) {
    return d.sizes_page(s, error)
  }
  if d.study is Some(s) {
    return d.study_page(s, error)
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
  fn radii(radius : Double, profile : (Double, Double)?) {
    field("radius", l("Start R · mm", "起点半径 · mm"), radius)
    let (mid, last) = match profile {
      Some((m, e)) => (m.to_string(), e.to_string())
      None => ("", "")
    }
    let state = if profile is Some(_) { " open" } else { "" }
    put(
      "<details\{state}><summary>" +
      l("Variable radius", "变半径") +
      "</summary>",
    )
    put(
      "<label>" +
      l("Middle · mm", "中点 · mm") +
      "<input name=middle type=number step=any min=0.001 value='\{mid}' placeholder='" +
      l("Average", "首尾平均") +
      "'></label>",
    )
    put(
      "<label>" +
      l("End · mm", "终点 · mm") +
      "<input name=end type=number step=any min=0.001 value='\{last}' placeholder='" +
      l("Same as start", "同起点") +
      "'></label>",
    )
    put(
      "<p>" +
      l(
        "Open paths run from square to dot. Match ends on loops. Clear both fields for a constant radius.",
        "开放路径从方点到圆点。闭环首尾半径须相同。清空两项可恢复等半径。",
      ) +
      "</p></details>",
    )
  }
  fn indices(i : Int32, j : Int32, m : Int32, n : Int32, minimum : Int32) {
    put(
      "<div class=pair><label>U<input type=number name=u required min='\{minimum}' max='\{m}' value='\{i}'></label><label>V<input type=number name=v required min='\{minimum}' max='\{n}' value='\{j}'></label></div>",
    )
  }
  let lang = l("en", "zh-CN")
  put(
    "<!doctype html><html lang='\{lang}'><head><meta charset=utf-8><meta name=viewport content='width=device-width, initial-scale=1'><title>MoonMold · \{active.id}</title><style>" +
    style +
    rim_style +
    "</style></head>",
  )
  if d.pending is Some(proposal) {
    return html.to_string() +
      (match proposal {
        Regions(r) => d.review_page(r, error)
        Rims(r) => d.rim_page(r, error)
      })
  }
  put("<body>")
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
  button("drawings", l("Drawings", "工程图"), "")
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
    "</form><details class=create><summary>" +
    l("+ Surface", "＋ 曲面") +
    "</summary>",
  )
  start()
  put(
    "<select name=kind aria-label='" +
    l("Surface type", "曲面类型") +
    "'><option value=net>" +
    l("NURBS net", "NURBS 控制网") +
    "</option><option value=network>" +
    l("Gordon network", "Gordon 曲线网") +
    "</option></select>",
  )
  put("<h2>" + l("Points · 2–8", "点数 · 2–8") + "</h2>")
  indices(3, 3, 8, 8, 2)
  field("width", l("Width", "宽度"), 80)
  field("depth", l("Depth", "深度"), 60)
  field("height", l("Base", "基高"), 10)
  field("rise", l("Rise", "抬升"), 24)
  button("surface", l("Add surface", "添加曲面"), "class=primary")
  button("newsurface", l("Start new scene", "新建曲面场景"), "")
  put(
    "</form></details><details><summary>" +
    l("New scene", "新建场景") +
    "</summary>",
  )
  start()
  button("newbox", l("Box", "长方体"), "")
  button("newcylinder", l("Cylinder", "圆柱"), "")
  button("sample", l("Drilled plate", "双孔板"), "")
  put(
    "</form></details><details><summary>" +
    l("Intersect sheets", "曲面相交") +
    "</summary>",
  )
  let sources = d.model.parts
    .mapi((i, p) => (i, p))
    .filter(row => open_support(row.1.shape) is Some(_))
  if sources.length() >= 2 {
    start()
    for (key, title, k) in [("first", "A", 0), ("second", "B", 1)] {
      put("<label>" + title + "<select name=" + key + ">")
      for j, item in sources {
        let state = if k == j { "selected" } else { "" }
        put(
          "<option value='\{item.0}' \{state}>" + safe(item.1.id) + "</option>",
        )
      }
      put("</select></label>")
    }
    button("divide", l("Divide sheets", "分割曲面"), "class=primary")
    put("</form>")
  } else {
    put(
      "<p>" +
      l(
        "Add two intersecting sheets or try the example.", "添加两张相交曲面，或打开示例。",
      ) +
      "</p>",
    )
  }
  start()
  button("demo-pair", l("Open example", "打开相交示例"), "")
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
  if d.surface() is Some(e) {
    let (m, n) = e.grid.size()
    if m * n <= 400 {
      button(
        "handles",
        if e.grid is Net(_) {
          l("Poles", "控制点")
        } else {
          l("Crossings", "交点")
        },
        "aria-pressed='\{d.show}'",
      )
    }
  }
  put(
    "</form><div class=view><div class=board><img src='/view.png?v=\{d.version}' alt='" +
    l("Model preview", "模型预览") +
    "'>" +
    d.rim_overlay(active) +
    (match d.surface() {
      Some(e) => d.overlay(e)
      None => ""
    }) +
    "</div></div></section><article><h1>\{active.id}</h1>",
  )
  for i, f in active.rounds {
    let title = if active.rounds.length() > 1 {
      l("Round #\{i+1}", "圆角 #\{i+1}") + " · " + safe(f.step.name)
    } else {
      l("Rounded intersection", "交线圆角")
    }
    let title = if f.step.tools.is_empty() {
      title
    } else {
      cutter_title(f.step.tools, d.zh) + " · " + title
    }
    put("<h2 id='round-\{i}'>" + title + "</h2>")
    put(
      "<form method=post action=/edit aria-labelledby='round-\{i}'><input type=hidden name=version value='\{d.version}'>",
    )
    put("<input type=hidden name=band value='\{i}'>")
    radii(f.step.radius, f.step.profile)
    button("radius", l("Update radius", "修改半径"), "class=primary")
    button("sharp", l("Remove round", "移除圆角"), "formnovalidate")
    put("</form>")
  }
  if !active.rims.is_empty() {
    for k, item in active.rims {
      let key = item.key
      if k == 0 || active.rims[k - 1].closed != item.closed {
        put(
          "<h2>" +
          (if item.closed {
            l("Closed intersections", "闭合交线")
          } else {
            l("Open intersections", "开放交线")
          }) +
          "</h2>",
        )
      }
      let full = key.owners.map(names => names.join("+")).join(" × ")
      let names = key.owners
        .map(row => {
          row
          .map(name => {
            match name.split_once("#") {
              Some((base, _)) => base.to_owned()
              None => name
            }
          })
          .join("+")
        })
        .join(" × ")
      let owners = "<span style='overflow-wrap:anywhere;text-align:right'>" +
        safe(names) +
        "</span>"
      if active.rims.length() > 1 || !active.rounds.is_empty() {
        put(
          "<p><b style='white-space:nowrap'>" +
          l("Path \{k+1}", "路径 \{k+1}") +
          "</b>" +
          owners +
          "</p><p style='font-size:12px;font-variant-numeric:tabular-nums'>" +
          rim_position(key) +
          "</p>",
        )
      } else {
        put("<p>" + owners + "</p>")
      }
      if full != names {
        put(
          "<details><summary>" +
          l("Face sources", "面来源") +
          "</summary><p style='overflow-wrap:anywhere'>" +
          safe(full) +
          "</p></details>",
        )
      }
      start()
      put("<input type=hidden name=rim value='\{k}'>")
      radii(0.01, None)
      button(
        "round",
        if item.closed {
          l("Round loop", "整圈倒圆")
        } else {
          l("Round to end faces", "倒圆至端面")
        },
        "class=primary",
      )
      put("</form>")
    }
  }
  if trim_target(active.shape, x => x) is Some(_) {
    start()
    button("regions", l("Review trim regions", "检查裁剪区域"), "")
    put("</form>")
  }
  if d.surface() is Some(e) {
    if active.surfaces.length() > 1 {
      put("<h2>" + l("Source surfaces", "源曲面") + "</h2>")
      for k, choice in active.surfaces {
        start()
        put("<input type=hidden name=branch value='\{k}'>")
        let id = if choice.name == "" {
          l("Surface", "曲面")
        } else {
          choice.name
        }
        button("branch", "\{k+1} · \{id}", "aria-pressed='\{k==d.branch}'")
        put("</form>")
      }
    }
    let (i, j) = d.selected_point(e)
    let (m, n) = e.grid.size()
    let q = e.grid.point(i, j)
    let net = e.grid is Net(_)
    let label = if net {
      l("NURBS poles", "NURBS 控制点")
    } else {
      l("Gordon crossings", "Gordon 交点")
    }
    put("<h2>" + label + "<small>\{m} × \{n}</small></h2>")
    start()
    put("<div class=locate>")
    indices(i + 1, j + 1, m, n, 1)
    button("locate", l("Select", "选择"), "")
    put("</div></form>")
    start()
    if net || !e.pad {
      field("px", if e.pad { l("Row X", "行 X") } else { "X" }, q.x)
      field("py", if e.pad { l("Column Y", "列 Y") } else { "Y" }, q.y)
    }
    field("pz", l("Local Z", "局部 Z"), q.z)
    if e.grid is Net(s) {
      field("weight", l("Weight", "权重"), s.net[i][j].weight)
      if e.pad {
        put(
          "<label>" +
          l("Scale", "联动") +
          "<select name=track><option value=v>" +
          l("Column weight", "整列权重") +
          "</option><option value=u>" +
          l("Row weight", "整行权重") +
          "</option></select></label>",
        )
      }
    }
    button(
      "point",
      if net {
        l("Move pole", "修改控制点")
      } else {
        l("Move crossing", "修改交点")
      },
      "class=primary",
    )
    put("</form>")
    if e.body is Some(b) {
      let options = [
        ("pad", l("To Z = 0", "到 Z = 0")),
        ("normal", l("Normal", "沿法线")),
      ]
      if net {
        options.push(("z", l("Along Z", "沿 Z 轴")))
      }
      let title = if b.mode == "pad" {
        l("Thickness", "厚度")
      } else {
        l("Thickness", "厚度") + " · \{b.d} mm"
      }
      put("<details><summary>" + title + "</summary>")
      start()
      put("<label>" + l("Method", "方式") + "<select name=mode>")
      for (key, label) in options {
        let state = if b.mode == key { "selected" } else { "" }
        put("<option value='\{key}' \{state}>\{label}</option>")
      }
      put("</select></label>")
      field("thickness", l("Offset", "偏移量"), b.d)
      field("tolerance", l("Normal fit", "法向公差"), b.tol)
      button("skin", l("Apply thickness", "应用厚度"), "")
      put("</form></details>")
    }
    if e.grid is Net(s) {
      put(
        "<details><summary>" +
        l("Refine net", "细化控制网") +
        "</summary><p>" +
        l("Degree", "次数") +
        "<b>U \{s.u.degree} · V \{s.v.degree}</b></p>",
      )
      start()
      put(
        "<label>" +
        l("Direction", "方向") +
        "<select name=axis><option value=u>U</option><option value=v>V</option></select></label>",
      )
      field("knot", l("Knot (0–1)", "节点 (0–1)"), 0.5)
      button("insert", l("Insert knot", "插入节点"), "")
      button("elevate", l("Raise degree", "升阶"), "formnovalidate")
      put("</form></details>")
    }
  }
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
  if d.surface() is Some(_) {
    put("<details><summary>" + l("Placement", "位置") + "</summary>")
  }
  put("<h2>" + l("Translation · mm", "平移 · mm") + "</h2>")
  field("x", "X", x)
  field("y", "Y", y)
  field("z", "Z", z)
  button("apply", l("Apply changes", "应用修改"), "class=primary")
  if d.surface() is Some(_) {
    put("</details>")
  }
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
  #|*{box-sizing:border-box}body,form,h1,h2{margin:0}button,a,textarea,input,select{border-radius:6px;font:inherit;color:inherit;border:1px solid var(--line);background:#1a242e;padding:8px 12px}button,a,summary{cursor:pointer;text-decoration:none;font-size:13px}button:disabled{opacity:.55;cursor:default}button:not(:disabled):hover,a:hover{background:#30424e;color:white}button[aria-current],button[aria-pressed=true]{background:#22473f;color:#b7ebdd;border-color:#376459}.primary{background:var(--a);color:#122a25;font-weight:600}.danger{color:#ffc1b7}
  #|:focus-visible{outline:2px solid var(--a);outline-offset:2px}::selection{background:#ace4d4;color:#10201c}header,header form,nav,section form{display:flex;align-items:center;gap:6px;flex-wrap:wrap}header{padding:12px 18px;gap:14px;background:#0c1219;border-bottom:1px solid var(--line)}strong,h1{font-size:17px}nav{margin-left:auto}.unit,small{color:var(--sub);font:13px ui-monospace,monospace}main{display:grid;grid-template-columns:195px minmax(0,1fr) 265px;min-height:calc(100dvh - 116px)}
  #|aside,article{padding:18px;background:#151e28}h1,button,b{overflow-wrap:anywhere}h2{font-size:13px;font-weight:500;color:var(--sub);margin:20px 0 10px}aside h2:first-child{margin-top:0}small,b{float:right;color:#eaf1f6}aside button{width:100%;text-align:left;margin:3px 0}summary{color:var(--a);padding:12px 0}
  #|section{display:flex;flex-direction:column;border-inline:1px solid var(--line)}section form{padding:10px 12px}section button,header button{background:transparent;border-color:transparent}.view{background:#e4ebef;flex:1;display:grid;place-items:center;overflow:hidden}.board{position:relative;aspect-ratio:4/3;width:100%;max-width:max(240px,calc((100dvh - 190px)*4/3))}.board img{display:block;width:100%;height:100%}
  #|label,p{font-size:13px;color:var(--sub);display:flex;justify-content:space-between;align-items:center;margin:8px 0;gap:5px}input{width:65%;color:#edf7fd;font:14px ui-monospace,monospace;background:#0f161e}article button{width:100%;margin-top:10px}b{font-weight:500;font-variant-numeric:tabular-nums}
  #|.source{padding:0 18px;border-top:1px solid var(--line)}textarea{width:100%;height:55vh;display:block;margin:0 0 12px;font:13px/1.5 monospace}.source button{margin-bottom:16px}[role=alert]{color:#ffcdc6;padding:12px 18px;background:#4a2325}
  #|.handles,.handles svg{padding:0;position:absolute;inset:0;width:100%;height:100%}.handles svg{fill:none;stroke:#163a46;stroke-width:1.65;stroke-opacity:.75;pointer-events:none}.handles .pin{position:absolute;width:26px;height:26px;transform:translate(-50%,-50%);padding:0;border:0;border-radius:50%;background:transparent;display:grid;place-items:center}.pin:after{content:"";width:9px;height:9px;border-radius:50%;background:#173a43;border:2px solid #edffff}.handles .pin:hover,.handles .pin:focus-visible{background:#14435866;z-index:2;outline-color:#112936}.pin[aria-pressed=true]{z-index:1}.pin[aria-pressed=true]:after{background:#ffb35a;border:3px solid #152f38;width:12px;height:12px;box-shadow:0 0 0 2px #fff}
  #|select{width:65%;min-width:0;padding:7px}.create select{width:100%}.create h2{margin-top:10px}.create summary{padding:9px 12px;background:#1a242e;border:1px solid var(--line);border-radius:6px;font-size:13px;list-style:none;color:inherit;margin:3px 0 8px}.create summary::-webkit-details-marker{display:none}.create summary:hover{background:#30424e}.create[open] summary{color:var(--a)}.pair,.locate{display:flex;gap:8px;align-items:center}.pair,.pair label{flex:1;min-width:0}.pair input{width:100%;padding:8px 5px}.locate button{width:auto;margin:0}.create input{padding-inline:6px}article summary{padding:10px 0}article details{border-bottom:1px solid var(--line)}article details button:last-child{margin-bottom:10px}article form+details{margin-top:10px}
  #|@media(min-width:861px){aside,article{max-height:calc(100dvh - 116px);overflow:auto}section{position:sticky;top:0;align-self:start;width:100%;height:max(320px,calc(100dvh - 116px))}}
  #|@media(max-width:860px){main{grid-template-columns:minmax(0,1fr) 240px}section{grid-column:1/-1;grid-row:1}.board{max-width:max(300px,60vh)}header,section form{gap:2px;padding:8px}button,a{padding:10px}aside,article{padding:12px}}
  #|@media(max-width:540px){main{display:flex;flex-direction:column}section{order:-1}nav{width:100%;justify-content:flex-end;gap:8px}aside form{display:inline-block;margin-right:6px}aside button{width:auto}aside{border-bottom:1px solid var(--line)}aside h2{display:inline-block;margin:8px 8px 8px 0}header form{margin-left:auto}section form{justify-content:center}summary{padding:10px 0}input{font-size:16px}main:has(.locate) article{order:-1}.create form{display:block;margin:0}.create input{width:58%}}
  #|.review main{grid-template-columns:minmax(0,1fr) 355px;min-height:calc(100dvh - 54px)}.review svg{width:100%;max-height:82dvh}.review p{line-height:1.6}.review article{max-height:calc(100dvh - 54px);overflow:auto}.review h2{border-top:1px solid var(--line);padding-top:14px}.review small{font-size:12px}@media(max-width:790px){.review main{display:block}.review svg{max-height:40vh}.review article{max-height:none}}
