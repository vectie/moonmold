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
    (if d.pending is Some(Profile(_)) { outline_style } else { "" }) +
    rim_style +
    "</style></head>",
  )
  if d.pending is Some(proposal) {
    return html.to_string() +
      (match proposal {
        Profile(b) => d.profile_page(b, error)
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
  if d.model.source is { "schema": "vectie.moonmold.native-scene.v3", .. } {
    button("table", l("Create size table", "创建配置表"), "")
  }
  button("drawings", l("Drawings", "工程图"), "")
  put(
    "</form><nav><a download href=/model.scene.json>" +
    l("Save scene", "保存场景") +
    "</a>",
  )
  if d.model.revision.needs_sheet_copy() {
    put(
      "<a href='/sheet.zip?v=\{d.version}' title='" +
      l(
        "Download a STEP copy up to degree 25, the source and error report", "下载最高 25 次的 STEP 副本、源场景与误差报告",
      ) +
      "'>" +
      l("Compatible STEP · ZIP", "兼容 STEP · ZIP") +
      "</a>",
    )
  }
  put(
    "<a class=primary download href=/model.step>" +
    l("Export STEP", "导出 STEP") +
    "</a></nav></header>",
  )
  if error is Some(msg) {
    let note = match msg {
      "Tube radius must be smaller than ring radius" =>
        l(msg, "截面半径应小于中心半径。")
      "Sheet copy unavailable" =>
        l(
          "Could not verify this copy. Save the scene or export the original STEP.",
          "无法验证兼容副本。请保存场景或导出原始 STEP。",
        )
      "Use an interior edge parameter" =>
        l(msg, "请在 0 和 1 之间选择边参数。")
      "Select a planar section" | "Select a horizontal section" =>
        l("Select a planar section.", "请选择平面截面。")
      "Choose a new station strictly between 0 and 1" =>
        l(msg, "请在 0 和 1 之间输入未使用的截面参数。")
      "Use 3–8 path points" => l(msg, "请输入 3 到 8 个路径点。")
      "Choose another section and a valid edge" =>
        l(msg, "请选择另一截面及其有效边。")
      "Choose one matching length or radius on B" =>
        l(
          msg, "请确认 B 只有一个匹配的边长或半径尺寸，或取消替换。",
        )
      _ if msg.contains("Cannot solve section") =>
        l(
          msg +
          ". Check conflicting dimensions or release coordinates in Edit profile.",
          msg
          .replace_all(
            old="Cannot solve section link",
            new="无法求解跨截面约束",
          )
          .replace_all(old="Cannot solve section", new="无法求解截面") +
          "。请检查冲突尺寸，或在「编辑轮廓」中允许调整坐标。",
        )
      _ if msg.contains("Check section link") =>
        l(msg, "请使用非零比例，夹角范围为 −180° 到 180°。")
      _ if msg.contains("Choose a line") => l(msg, "请选择直线边。")
      _ if msg.contains("Choose a circle or arc") =>
        l(msg, "请选择可识别的圆弧。")
      _ if msg.contains("Missing sketch entity") =>
        l(msg, "请用直线或圆弧，或关联顶点坐标与弦长。")
      _ if msg.has_prefix("Cannot solve constraint #") =>
        l(
          msg + ". Check the driving dimensions and free axes.",
          msg.replace_all(
            old="Cannot solve constraint #",
            new="无法求解约束 #",
          ) +
          "。请检查驱动尺寸和允许求解的坐标轴。",
        )
      _ if msg.has_suffix("Choose a section axis transverse to the path") =>
        l(
          msg,
          msg.replace_all(
            old="Choose a section axis transverse to the path",
            new="初始 X 轴不能为零或与起点切线平行。",
          ),
        )
      _ if msg.has_suffix("Stationary sweep path") =>
        l(
          msg,
          msg.replace_all(
            old="Stationary sweep path",
            new="路径切线为零，请调整相邻路径点。",
          ),
        )
      "Use a positive fit tolerance smaller than the wall thickness" =>
        l(msg, "请输入大于 0 且小于壁厚绝对值的拟合公差。")
      _ if msg.has_suffix("Normal offset reaches a curvature centre") =>
        l(
          msg,
          msg.replace_all(
            old="Normal offset reaches a curvature centre",
            new="偏移已达到曲率中心，请减小壁厚。",
          ),
        )
      _ if msg.contains("Sweep clearance unresolved at station ") =>
        l(
          msg,
          msg
          .replace_all(
            old="Sweep clearance unresolved at station ",
            new="无法确认扫掠间隙，截面编号 ",
          )
          .replace_all(
            old=". Reduce the profile or increase the bend radius",
            new="。请减小截面或增大弯曲半径。",
          ),
        )
      "Use a positive length" => l(msg, "距离必须大于零。")
      "Use an interior angle" =>
        l(msg, "请输入大于 0° 且小于 180° 的内角。")
      "Use 2–8 sections" => l(msg, "请输入 2 到 8 个截面。")
      _ if msg.has_suffix("Nonplanar end section") =>
        msg.replace_all(
          old="Nonplanar end section",
          new=l(
            "Keep the end section planar. Move the whole section to change its height.",
            "端面顶点必须共面。请用「变换截面」调整整个端面的高度。",
          ),
        )
      _ if msg.contains("Choose a floor station") ||
        msg.contains("Cap clearance") ||
        msg.contains("Nonplanar passage floor") ||
        msg.contains("Keep passage") ||
        msg.contains("Wall clearance") => profile_error(msg, d.zh)
      "Invalid dimension" =>
        l(
          "Enter a positive dimension or scale.", "请输入正数尺寸或缩放比例。",
        )
      _ => station_message(msg, l)
    }
    put(
      "<div role=alert>" +
      l(
        "Change not applied. Check the input. ", "修改未应用，请检查输入。 ",
      ) +
      safe(note) +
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
  put("</form></details>")
  put(
    "<details class=create><summary>" +
    l("+ Revolved ring", "＋ 旋转圆环") +
    "</summary>",
  )
  start()
  field("major", l("Ring radius", "中心半径"), 13)
  field("minor", l("Tube radius", "截面半径"), 4)
  put(
    "<p>" +
    l(
      "Keep the tube radius smaller than the ring radius.", "截面半径应小于中心半径。",
    ) +
    "</p>",
  )
  button("ring", l("Add ring", "添加圆环"), "class=primary")
  button("newring", l("Start new scene", "新建圆环场景"), "")
  put("</form></details>")
  for sweep in [false, true] {
    put(
      "<details class=create><summary>" +
      (if sweep {
        l("+ Path sweep", "＋ 路径扫掠")
      } else {
        l("+ Guided loft", "＋ 导轨放样")
      }) +
      "</summary>",
    )
    start()
    put(
      "<select name=profile aria-label='" +
      l("Profile", "截面轮廓") +
      "'><option value=rectangle>" +
      l("Rectangle", "矩形") +
      "</option><option value=ellipse>" +
      l("Ellipse", "椭圆") +
      "</option><option value=draw>" +
      l("Draw profile…", "绘制轮廓…") +
      "</option></select>",
    )
    put(
      "<label>" +
      l("Sections", "截面数") +
      "<input type=number name=count min=2 max=8 required value=3></label>",
    )
    put(
      "<p class=draw-note>" +
      l(
        "For a drawn profile, width and depth set the starting grid. Scaling is about the origin.",
        "绘制轮廓时，宽度和深度设定初始网格，原点为缩放中心。",
      ) +
      "</p>",
    )
    field("width", l("Width", "宽度"), if sweep { 12 } else { 40 })
    field("depth", l("Depth", "深度"), if sweep { 8 } else { 28 })
    field("height", l("Height", "高度"), 60)
    field("top", l("Top %", "顶面比例 %"), 70)
    field("shift", l("Top ΔX", "顶面偏移 X"), 8)
    if sweep {
      put(
        "<select name=driver aria-label='" +
        l("Path type", "路径类型") +
        "'><option value=guided>" +
        l("Spline + guides", "样条与导轨") +
        "</option><option value=sketch>" +
        l("Constrained poles", "约束控制点") +
        "</option><option value=interpolate>" +
        l("Through sketch points", "穿过草图点") +
        "</option></select><label>" +
        l("Path points", "路径点数") +
        "<input type=number name=pathcount min=3 max=8 required value=3></label>",
      )
      field("twist", l("Twist °", "扭转角 °"), 0)
      button("sweep", l("Add sweep", "添加扫掠"), "class=primary")
      button("newsweep", l("Start new scene", "新建扫掠场景"), "")
    } else {
      button("loft", l("Add loft", "添加放样"), "class=primary")
      button("newloft", l("Start new scene", "新建放样场景"), "")
    }
    put("</form></details>")
  }
  put("<details><summary>" + l("New scene", "新建场景") + "</summary>")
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
  button("twist-pair", l("Cut a twisted sleeve", "扭转切割套筒"), "")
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
  let mut profiles_visible = false
  if d.surface() is Some(e) {
    let (m, n) = e.grid.size()
    if m * n <= 400 {
      profiles_visible = d.show &&
        (e.grid is Sections(_) || e.grid is Path(_) || e.grid is Sketch(_, _))
      button(
        "handles",
        if e.grid is Sketch(_, _) {
          l("Sketch points", "草图点")
        } else if e.grid is Path(_) {
          l("Path poles", "路径控制点")
        } else if e.grid is Net(_) {
          l("Poles", "控制点")
        } else if e.grid is Sections(_) {
          l("Profiles", "截面")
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
    (if profiles_visible { "" } else { d.rim_overlay(active) }) +
    (match d.surface() {
      Some(e) => d.overlay(e)
      None => ""
    }) +
    "</div></div></section><article><h1>\{active.id}</h1>",
  )
  let fold_rounds = profiles_visible &&
    (!active.rounds.is_empty() || !active.rims.is_empty())
  if fold_rounds {
    put(
      "<details><summary>" +
      l("Edge rounds", "边线倒圆") +
      "</summary><p>" +
      l(
        "Hide the handles to see path numbers.", "隐藏控制点或截面可查看路径编号。",
      ) +
      "</p>",
    )
  }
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
    if f.step.law is Some(rows) {
      put("<div class=radiusvalues>")
      for j, (t, r) in rows {
        field("rad\{j}", "R @ \{t} · mm", r)
      }
      put("</div>")
      put(
        "<p>" +
        l(
          "Match ends on loops. Open paths run from square to dot.", "闭环首尾半径须相同。开放路径从方点到圆点。",
        ) +
        "</p>",
      )
    } else {
      radii(f.step.radius, f.step.profile)
    }
    button("radius", l("Update radius", "修改半径"), "class=primary")
    station_controls(
      0,
      f.step.stations(),
      l,
      put,
      expanded=f.step.law is Some(_),
    )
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
  if fold_rounds {
    put("</details>")
  }
  if active.sleeve is Some(s) {
    let (wall, tol) = s.current.unwrap_or((0.5, 0.01))
    let title = if s.current is Some(_) {
      l("Sleeve", "空心壁") + " · " + diagram_number(wall) + " mm"
    } else {
      l("Open both ends", "双端抽壳")
    }
    put("<details><summary>" + title + "</summary>")
    start()
    put(
      "<p>" +
      l(
        "Positive offsets inward. Negative offsets outward.", "正值向内偏移，负值向外偏移。",
      ) +
      "</p>",
    )
    field("wall", l("Wall · mm", "壁厚 · mm"), wall)
    field("tolerance", l("Fit · mm", "拟合公差 · mm"), tol)
    button(
      "sleeve",
      if s.current is Some(_) {
        l("Update wall", "更新壁厚")
      } else {
        l("Hollow", "抽壳")
      },
      "class=primary",
    )
    if s.current is Some(_) {
      button("solid", l("Restore solid", "恢复实心"), "formnovalidate")
    }
    put("</form></details>")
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
        let id = if choice.grid is Sections(loft) && loft.group is Some(_) {
          (if loft.inner() {
            if loft.stop is Some(_) {
              l("Blind passage", "盲孔")
            } else {
              l("Passage", "贯通孔")
            }
          } else {
            l("Outer profile", "外轮廓")
          }) +
          (if choice.name.is_empty() { "" } else { " · " + choice.name })
        } else if choice.grid is Sketch(_, _) {
          l("Path sketch", "路径草图") + " · " + choice.name
        } else if choice.grid is Path(_) {
          l("Path", "路径") + " · " + choice.name
        } else if choice.grid is Sections({ sweep: Some(_), .. }) {
          l("Profiles", "截面") + " · " + choice.name
        } else if choice.name == "" {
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
    let label = if e.grid is Sketch(_, _) {
      l("Sketch points", "草图点")
    } else if e.grid is Path(_) {
      l("Path poles", "路径控制点")
    } else if net {
      l("NURBS poles", "NURBS 控制点")
    } else if e.grid is Sections(_) {
      l("Section / vertex", "截面 / 顶点")
    } else {
      l("Gordon crossings", "Gordon 交点")
    }
    let extent = if n == 1 { m.to_string() } else { "\{m} × \{n}" }
    put("<h2>" + label + "<small>\{extent}</small></h2>")
    if e.grid.closed_path() {
      put(
        "<p>" +
        l(
          "Closed path. The first and last poles move together.", "闭合路径。首尾控制点同步移动。",
        ) +
        "</p>",
      )
    }
    start()
    put("<div class=locate>")
    if e.grid is Sketch(_, solved) {
      put("<label class=pair>" + l("Point", "点") + "<select name=u>")
      for k, (id, _) in solved.points {
        let picked = if k == i { "selected" } else { "" }
        put("<option value='\{k+1}' \{picked}>P\{id}</option>")
      }
      put("</select></label><input type=hidden name=v value=1>")
    } else if e.grid is Path(_) {
      put(
        "<div class=pair><label>" +
        l("Pole", "控制点") +
        "<input type=number name=u min=1 max='\{m}' required value='\{i+1}'></label></div><input type=hidden name=v value=1>",
      )
    } else if e.grid is Sections(_) {
      put(
        "<div class=pair><label>" +
        l("Sec.", "截面") +
        "<input type=number name=u min=1 max='\{m}' required value='\{i+1}'></label><label>" +
        l("Pt.", "顶点") +
        "<input type=number name=v min=1 max='\{n}' required value='\{j+1}'></label></div>",
      )
    } else {
      indices(i + 1, j + 1, m, n, 1)
    }
    button("locate", l("Select", "选择"), "")
    put("</div></form>")
    if e.grid is Sketch(plan, solved) {
      put(
        "<p>" +
        l("Degrees of freedom", "自由度") +
        "<b>\{solved.freedom}</b></p>",
      )
      path_rules(plan, solved, l, put, start, button, field)
    }
    if e.grid is Sections(loft) {
      if e.stations is Some(set) &&
        set.base is ["Passages", _, _] &&
        loft.sweep is Some(_) {
        put(
          "<p class=stations>" +
          l(
            "Shared fit. The first profile edit fits each contour separately. Check clearances after switching.",
            "当前为共同拟合。首次修改轮廓后将分别拟合，请复核各壁间隙。",
          ) +
          "</p>",
        )
      }
      if e.stations is Some(set) && loft.ts != set.driver.ts {
        if set.marks.contains(loft.ts[i]) {
          put(
            "<p>" +
            l("Reference section", "参考截面") +
            "<b>t = " +
            diagram_number(loft.ts[i]) +
            "</b></p>",
          )
          start()
          button("unmark", l("Remove reference", "移除参考截面"), "")
          put("</form>")
        } else if !set.driver.ts.contains(loft.ts[i]) {
          put(
            "<p>" +
            l("Driven by another contour", "由其他轮廓定位") +
            "</p>",
          )
        }
        put(
          "<p class=stations>" +
          l(
            "Profile edits drive the selected section. Constraint changes hold the other references fixed.",
            "修改轮廓只驱动当前截面。修改约束时会固定该轮廓的其他参考截面。",
          ) +
          "</p>",
        )
      }
      start()
      button("editprofile", l("Edit profile", "编辑轮廓"), "")
      put("</form>")
      if loft.inner() {
        if loft.beyond_floor(i) {
          put(
            "<p class=stations>" +
            l(
              "This section lies beyond the floor. It still shapes the wall.", "当前截面位于孔底之外，仍参与孔壁拟合。",
            ) +
            "</p>",
          )
        }
        let (side, t) = match loft.stop {
          None => ("through", 0.5)
          Some(stop) =>
            (if stop.from_start { "start" } else { "end" }, stop.station)
        }
        let open_start = l("From start", "首端开口")
        let open_end = l("From end", "末端开口")
        let through = l("Through", "贯通")
        let mode = if side == "through" {
          through
        } else {
          (if side == "start" { open_start } else { open_end }) +
          " · t = " +
          diagram_number(t)
        }
        put(
          "<details><summary>" +
          l("Depth", "孔深") +
          " · " +
          mode +
          "</summary>",
        )
        start()
        put("<label>" + l("Opening", "开口") + "<select name=side>")
        for
          (key, title) in [
            ("through", through),
            ("start", open_start),
            ("end", open_end),
          ] {
          let state = if key == side { " selected" } else { "" }
          put("<option value='" + key + "'" + state + ">" + title + "</option>")
        }
        put("</select></label>")
        field("station", l("Floor station t", "孔底位置 t"), t)
        put(
          "<p class=stations>" +
          l(
            "For a blind passage, set t between start (0) and end (1). The dashed line marks the floor. All profiles still drive the wall.",
            "盲孔的孔底位置介于首端 (0) 和末端 (1) 之间。虚线标记孔底，全部截面仍参与拟合。",
          ) +
          "</p>",
        )
        button("limit", l("Apply depth", "应用孔深"), "")
        put("</form></details>")
        put(
          "<details><summary>" +
          l("Remove passage", "移除孔道") +
          "</summary>",
        )
        start()
        button(
          "fillpassage",
          l("Fill across all sections", "填平所有截面的此孔"),
          "",
        )
        put("</form></details>")
      } else {
        start()
        button("drawpassage", l("Draw through passage", "绘制贯通孔"), "")
        put("</form>")
      }
      section_links(loft, i, j, l, put, start, button, field)
      if !loft.inner() && loft.sweep is Some(p) {
        put(
          "<details><summary>" +
          l("Twist & orientation", "扭转与朝向") +
          " · " +
          diagram_number(p.twist) +
          "°</summary>",
        )
        start()
        field("twist", l("Twist °", "扭转角 °"), p.twist)
        field("tolerance", l("Fit · mm", "拟合公差 · mm"), p.tolerance)
        put("<p>" + l("Initial X direction", "初始 X 轴方向") + "</p>")
        field("xx", "X", p.x.x)
        field("xy", "Y", p.x.y)
        field("xz", "Z", p.x.z)
        button("route", l("Apply orientation", "应用朝向"), "class=primary")
        put("</form></details>")
      }
      let o = loft.centre(i)
      let (k, t) = loft.midpoint(i)
      put(
        "<details><summary>" +
        l("Transform section ", "变换截面 ") +
        "\{i+1} · t = " +
        diagram_number(loft.ts[i]) +
        "</summary>",
      )
      start()
      put(
        "<p>" +
        l("Local centre of vertices · mm", "顶点平均位置 · mm") +
        "</p>",
      )
      field("cx", "X", o.x)
      field("cy", "Y", o.y)
      if loft.sweep is None {
        field("cz", "Z", o.z)
      }
      field("sx", l("Scale X %", "缩放 X %"), 100)
      field("sy", l("Scale Y %", "缩放 Y %"), 100)
      field("angle", l("Rotate Z °", "绕 Z 旋转 °"), 0)
      if loft.group is Some(_) && !loft.inner() {
        put(
          "<div class=joins><label class=exchange><input type=checkbox name=together value=yes checked>" +
          l("Include passages", "同时变换所有孔") +
          "</label></div>",
        )
      }
      button(
        "contour",
        l("Apply to section", "应用到截面"),
        "class=primary",
      )
      put("</form></details>")
      if loft.rails.get(j) is Some(rail) {
        let mid = rail.at(t).point
        put(
          "<details><summary>" +
          l("Bend guide ", "弯曲导轨 ") +
          "\{j+1} · " +
          l("span ", "区间 ") +
          "\{k}–\{k+1}</summary>",
        )
        start()
        put(
          "<p>" +
          l("Local midpoint · mm", "参数中点 · mm") +
          "<b>t = " +
          diagram_number(t) +
          "</b></p>",
        )
        field("gx", "X", mid.x)
        field("gy", "Y", mid.y)
        if loft.sweep is None {
          field("gz", "Z", mid.z)
        }
        button(
          "guide",
          l("Move guide midpoint", "移动导轨中点"),
          "class=primary",
        )
        put("</form></details>")
      }
      put(
        "<details><summary>" +
        l("Insert section", "插入截面") +
        "</summary>",
      )
      start()
      put(
        "<p class=stations>" +
        l("Stations", "截面参数") +
        " · " +
        loft.ts.map(t => t.to_string()).join(", ") +
        "</p>",
      )
      put(
        "<p class=stations>" +
        l(
          "Reference sections follow the walls without changing the solid.", "参考截面跟随曲面，插入时保持实体形状。",
        ) +
        "</p>",
      )
      field("station", l("Position t", "位置 t"), t)
      button(
        "station",
        l("Insert on walls", "沿曲面插入"),
        "class=primary",
      )
      put("</form></details>")
      if independent_sections(active.shape) {
        put(
          "<details><summary>" +
          l("Split edge ", "拆分边 ") +
          "\{j+1}</summary>",
        )
        start()
        field("knot", l("Position t", "位置 t"), 0.5)
        button(
          "seam",
          l("Add vertex to all profiles", "为所有截面添加顶点"),
          "class=primary",
        )
        put("</form></details>")
      }
      put("<h2>" + l("Local vertex · mm", "局部顶点 · mm") + "</h2>")
    }
    start()
    if net || !e.pad {
      field("px", if e.pad { l("Row X", "行 X") } else { "X" }, q.x)
      field("py", if e.pad { l("Column Y", "列 Y") } else { "Y" }, q.y)
    }
    if !(e.grid is Sections({ sweep: Some(_), .. })) {
      field("pz", l("Local Z", "局部 Z"), q.z)
    }
    if e.grid is Sketch(plan, solved) {
      let id = solved.points[i].0
      if plan.rail is Rational(ids, _, _, ws) {
        for k, key in ids {
          if key == id {
            field("w\{k}", l("Weight", "权重") + " \{k+1}", ws[k])
          }
        }
      }
      put("<p>" + l("Let solver vary", "允许求解") + "</p><div class=pair>")
      for (key, axis) in path_axes {
        let checked = if plan.free.contains((id, axis)) {
          "checked"
        } else {
          ""
        }
        let title = axis_name(axis)
        put(
          "<label>\{title}<input type=checkbox name='\{key}' \{checked}></label>",
        )
      }
      put("</div>")
    }
    if e.grid is Path(c) {
      field("weight", l("Weight", "权重"), c.poles[i].weight)
    }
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
      if e.grid is Sketch(_, _) {
        l("Solve point", "求解点位置")
      } else if net || e.grid is Path(_) {
        l("Move pole", "修改控制点")
      } else if e.grid is Sections(_) {
        l("Move vertex", "移动顶点")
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
    if e.grid is Net(_) || e.grid is Path(_) {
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
      } else if e.grid is Path(c) {
        put(
          "<details><summary>" +
          l("Refine path", "细化路径") +
          "</summary><p>" +
          l("Degree", "次数") +
          "<b>\{c.basis.degree}</b></p>",
        )
        start()
      }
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
  #|.joins label.exchange{justify-content:flex-start}.joins input[type=checkbox]{width:16px;height:16px;flex:none;accent-color:var(--a)}.joins form:has(option[value=turn]:checked) .scalar{display:none}.create form:not(:has(option[value=draw]:checked)) .draw-note{display:none}.stations{display:block;overflow-wrap:anywhere}.locate .pair label{font-size:12px;white-space:nowrap;gap:4px}.locate .pair input{min-width:0}
  #|main>*,label input,section .view{min-width:0}.view{grid-template-columns:minmax(0,1fr)}.unit{margin-left:5px}aside small{margin-left:6px}h1{overflow-wrap:anywhere}
  #|:root{font:14px/1.45 system-ui,'PingFang SC',sans-serif;color-scheme:dark;color:#eaf1f6;background:#10171f;--line:#34424f;--a:#a6d6c9;--sub:#afbecb}
  #|*{box-sizing:border-box}body,form,h1,h2{margin:0}button,a,textarea,input,select{border-radius:6px;font:inherit;color:inherit;border:1px solid var(--line);background:#1a242e;padding:8px 12px}button,a,summary{cursor:pointer;text-decoration:none;font-size:13px}button:disabled{opacity:.55;cursor:default}button:not(:disabled):hover,a:hover{background:#30424e;color:white}button[aria-current],button[aria-pressed=true]{background:#22473f;color:#b7ebdd;border-color:#376459}.primary{background:var(--a);color:#122a25;font-weight:600}.danger{color:#ffc1b7}
  #|:focus-visible{outline:2px solid var(--a);outline-offset:2px}::selection{background:#ace4d4;color:#10201c}header,header form,nav,section form{display:flex;align-items:center;gap:6px;flex-wrap:wrap}header{padding:12px 18px;gap:14px;background:#0c1219;border-bottom:1px solid var(--line)}strong,h1{font-size:17px}nav{margin-left:auto}.unit,small{color:var(--sub);font:13px ui-monospace,monospace}main{display:grid;grid-template-columns:195px minmax(0,1fr) 265px;min-height:calc(100dvh - 116px)}
  #|aside,article{padding:18px;background:#151e28}h1,button,b{overflow-wrap:anywhere}h2{font-size:13px;font-weight:500;color:var(--sub);margin:20px 0 10px}aside h2:first-child{margin-top:0}small,b{float:right;color:#eaf1f6}aside button{width:100%;text-align:left;margin:3px 0}summary{color:var(--a);padding:12px 0}
  #|section{display:flex;flex-direction:column;border-inline:1px solid var(--line)}section form{padding:10px 12px}section button,header button{background:transparent;border-color:transparent}.view{background:#e4ebef;flex:1;display:grid;place-items:center;overflow:hidden}.board{position:relative;aspect-ratio:4/3;width:100%;max-width:max(240px,calc((100dvh - 190px)*4/3))}.board img{display:block;width:100%;height:100%}
  #|label,p{font-size:13px;color:var(--sub);display:flex;justify-content:space-between;align-items:center;margin:8px 0;gap:5px}input{width:65%;color:#edf7fd;font:14px ui-monospace,monospace;background:#0f161e}article button{width:100%;margin-top:10px}b{font-weight:500;font-variant-numeric:tabular-nums}
  #|.radiusvalues input{width:48%}.radiusvalues label{overflow-wrap:anywhere}.stationedit{margin-top:8px;min-width:0}.stationedit .peak{display:block;font-size:12px;color:var(--sub);text-align:center;margin:0 auto 4px}.stationedit svg{width:100%;max-width:330px;display:block;margin:auto}.stationedit>div{display:flex;gap:5px;align-items:center}.stationedit label{flex:1;min-width:0;overflow-wrap:anywhere}.stationedit input{flex:1;min-width:46px;width:60px;padding:6px}.stationedit button,article details.stationedit button:last-child{margin:0;width:auto;padding:6px 8px;font-size:13px}.stationedit p{display:block;line-height:1.5}.stationedit summary{overflow-wrap:anywhere}
  #|.source{padding:0 18px;border-top:1px solid var(--line)}textarea{width:100%;height:55vh;display:block;margin:0 0 12px;font:13px/1.5 monospace}.source button{margin-bottom:16px}[role=alert]{color:#ffcdc6;padding:12px 18px;background:#4a2325}
  #|.handles,.handles svg{padding:0;position:absolute;inset:0;width:100%;height:100%}.handles svg{fill:none;stroke:#163a46;stroke-width:1.65;stroke-opacity:.75;pointer-events:none}.handles .pin{position:absolute;width:26px;height:26px;transform:translate(-50%,-50%);padding:0;border:0;border-radius:50%;background:transparent;display:grid;place-items:center}.pin:after{content:"";width:9px;height:9px;border-radius:50%;background:#173a43;border:2px solid #edffff}.handles .pin:hover,.handles .pin:focus-visible{background:#14435866;z-index:2;outline-color:#112936}.pin[aria-pressed=true]{z-index:1}.pin[aria-pressed=true]:after{background:#ffb35a;border:3px solid #152f38;width:12px;height:12px;box-shadow:0 0 0 2px #fff}
  #|select{width:65%;min-width:0;padding:7px}.create select{width:100%}.create h2{margin-top:10px}.create summary{padding:9px 12px;background:#1a242e;border:1px solid var(--line);border-radius:6px;font-size:13px;list-style:none;color:inherit;margin:3px 0 8px}.create summary::-webkit-details-marker{display:none}.create summary:hover{background:#30424e}.create[open] summary{color:var(--a)}.pair,.locate{display:flex;gap:8px;align-items:center}.pair,.pair label{flex:1;min-width:0}.pair input{width:100%;padding:8px 5px}.locate button{width:auto;margin:0}.create input{padding-inline:6px}article summary{padding:10px 0}article details{border-bottom:1px solid var(--line)}article details button:last-child{margin-bottom:10px}article form+details{margin-top:10px}
  #|@media(min-width:861px){aside,article{max-height:calc(100dvh - 116px);overflow:auto}section{position:sticky;top:0;align-self:start;width:100%;height:max(320px,calc(100dvh - 116px))}}
  #|@media(max-width:860px){main{grid-template-columns:minmax(0,1fr) 240px}section{grid-column:1/-1;grid-row:1}.board{max-width:max(300px,60vh)}header,section form{gap:2px;padding:8px}button,a{padding:10px}aside,article{padding:12px}}
  #|@media(max-width:540px){main{display:flex;flex-direction:column}section{order:-1}nav{width:100%;justify-content:flex-end;gap:8px}aside form{display:inline-block;margin-right:6px}aside button{width:auto}aside{border-bottom:1px solid var(--line)}aside h2{display:inline-block;margin:8px 8px 8px 0}header form{margin-left:auto}section form{justify-content:center}summary{padding:10px 0}input{font-size:16px}main:has(.locate) article{order:-1}.create form{display:block;margin:0}.create input{width:58%}}
  #|.review main{grid-template-columns:minmax(0,1fr) 355px;min-height:calc(100dvh - 54px)}.review svg{width:100%;max-height:82dvh}.review p{line-height:1.6}.review article{max-height:calc(100dvh - 54px);overflow:auto}.review h2{border-top:1px solid var(--line);padding-top:14px}.review small{font-size:12px}@media(max-width:790px){.review main{display:block}.review svg{max-height:40vh}.review article{max-height:none}}
