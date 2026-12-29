///|
fn SketchBoard::screen(b : SketchBoard, p : @solid.Vec) -> (Double, Double) {
  (
    288 + (p.x - b.centre.x) * 24 / b.step,
    216 - (p.y - b.centre.y) * 24 / b.step,
  )
}

///|
fn SketchBoard::svg(b : SketchBoard) -> String {
  let s = b.now
  let out = StringBuilder()
  fn add(t : String) {
    out.write_string(t)
  }
  add(
    "<svg xmlns='http://www.w3.org/2000/svg' width='576' height='432' viewBox='0 0 576 432'><rect width='576' height='432' fill='#eef5f7'/>",
  )
  add("<g stroke='#d3e0e6' stroke-width='1'>")
  for i in 0..<=24 {
    add("<path d='M\{i*24} 0v432'/>")
    if i <= 18 {
      add("<path d='M0 \{i*24}h576'/>")
    }
  }
  let (x, y) = b.screen(@solid.v(0, 0, 0))
  add(
    "</g><path stroke='#89a6b4' stroke-width='1.5' d='M\{x} 0v432M0 \{y}h576'/>",
  )
  add("<g fill='#546f7b' font-family='monospace' font-size='12'>")
  for k in -2..<=2 {
    let x = diagram_number(b.centre.x + 4 * k.to_double() * b.step)
    let y = diagram_number(b.centre.y + 3 * k.to_double() * b.step)
    add("<text text-anchor='middle' x='\{288+k*96}' y='420'>\{x}</text>")
    add("<text x='6' y='\{212-k*72}'>\{y}</text>")
  }
  add("</g>")
  fn xy(p : @solid.Vec) {
    let (a, t) = b.screen(p)
    "\{a} \{t}"
  }
  for row in b.context {
    let trace = StringBuilder()
    trace.write_string("M" + xy(row[0].at(0).point))
    for c in row {
      let ts = c.basis.breaks()
      for k in 1..<ts.length() {
        let n = if c.basis.degree == 1 { 1 } else { 32 }
        for i in 1..<=n {
          let t = ts[k - 1] +
            (ts[k] - ts[k - 1]) * i.to_double() / n.to_double()
          trace.write_string("L" + xy(c.at(t).point))
        }
      }
    }
    add(
      "<path fill='none' stroke='#527183' stroke-width='2' stroke-dasharray='6 3' d='" +
      trace.to_string() +
      "Z'/>",
    )
  }
  let path = StringBuilder()
  let active = StringBuilder()
  if s.origin is Some(start) {
    path.write_string("M" + xy(start))
    for j, c in s.edges {
      if j == s.edge {
        active.write_string("M" + xy(c.poles[0].point))
      }
      let knots = c.basis.breaks()
      for k in 1..<knots.length() {
        let n = if c.basis.degree == 1 { 1 } else { 48 }
        for i in 1..<=n {
          let t = knots[k - 1] +
            (knots[k] - knots[k - 1]) * i.to_double() / n.to_double()
          let seg = "L" + xy(c.at(t).point)
          path.write_string(seg)
          if j == s.edge {
            active.write_string(seg)
          }
        }
      }
    }
    let fill = if s.closed { "#c0e5dc" } else { "none" }
    add(
      "<path fill='\{fill}' fill-opacity='0.72' stroke='#104e54' stroke-width='2.3' stroke-linejoin='round' d='\{path.to_string()}'/>",
    )
    if s.closed {
      let ps = s.edges[s.edge].poles
      if ps.length() > 2 {
        add(
          "<path stroke='#406a8e' stroke-dasharray='5 4' fill='none' d='M" +
          ps.map(p => xy(p.point)).join("L") +
          "'/>",
        )
      }
      add(
        "<path stroke='#dd7112' stroke-width='3' fill='none' d='\{active.to_string()}'/>",
      )
    } else {
      for p in [start] + s.edges.map(c => c.at(1).point) {
        let (u, v) = b.screen(p)
        add(
          "<circle cx='\{u}' cy='\{v}' r='5' fill='#154f57' stroke='white' stroke-width='2'/>",
        )
      }
    }
  }
  add(
    "<g fill='#355767' font-family='monospace' font-size='12'><text x='9' y='18'>+Y</text><text x='541' y='419'>+X</text></g></svg>",
  )
  out.to_string()
}

///|
fn Desk::profile_page(d : Desk, b : SketchBoard, error : String?) -> String {
  let s = b.now
  let out = StringBuilder()
  fn l(en : String, zh : String) {
    if d.zh {
      zh
    } else {
      en
    }
  }
  fn put(t : String) {
    out.write_string(t)
  }
  fn form() {
    put(
      "<form action=/edit method=post><input type=hidden name=version value='\{d.version}'>",
    )
  }
  fn button(key : String, label : String, attr : String) {
    put("<button name=action value='\{key}' \{attr}>\{label}</button>")
  }
  fn field(key : String, label : String, n : Double) {
    put(
      "<label>\{label}<input type=number step=any required name=\{key} value='\{n}'></label>",
    )
  }
  fn pick(i : Int32, j : Int32, title : String, attr : String) {
    form()
    put(
      "<input type=hidden name=edge value=\{i}><input type=hidden name=pole value=\{j}>",
    )
    button(
      "pickpole",
      title,
      attr + " aria-pressed='\{s.edge==i && s.pole==j}'",
    )
    put("</form>")
  }
  let title = match b.target {
    Create({ sweep: None, .. }, _) => l("Loft profile", "放样轮廓")
    Create(_, _) => l("Sweep profile", "扫掠轮廓")
    Passage => l("Through passage · first section", "贯通孔 · 首截面")
    Revise(i) => l("Section ", "截面 ") + (i + 1).to_string()
  }
  put(
    "<body class=outline><header><strong>MoonMold</strong><span class=unit>\{title} · mm</span>",
  )
  form()
  button(
    "undo",
    l("Undo", "撤销"),
    if b.undo.is_empty() {
      "disabled"
    } else {
      ""
    },
  )
  button(
    "redo",
    l("Redo", "重做"),
    if b.redo.is_empty() {
      "disabled"
    } else {
      ""
    },
  )
  button("language", l("中文", "English"), "")
  put("</form><nav>")
  form()
  button("cancel", l("Cancel", "取消"), "")
  button(
    "useprofile",
    match b.target {
      Passage => l("Create passage", "生成贯通孔")
      Revise(_) => l("Apply section", "应用截面")
      Create({ sweep: None, .. }, _) => l("Build loft", "生成放样")
      Create(_, _) => l("Build sweep", "生成扫掠")
    },
    if s.closed {
      "class=primary"
    } else {
      "disabled"
    },
  )
  put("</form></nav></header>")
  if error is Some(msg) {
    put(
      "<div role=alert>" +
      l("Draft retained. ", "已保留草稿。") +
      safe(profile_error(msg, d.zh)) +
      "</div>",
    )
  }
  put(
    "<main><aside><h2>" +
    l("Edges", "轮廓边") +
    "<small>\{s.edges.length()}</small></h2>",
  )
  if s.closed {
    for j, c in s.edges {
      let desc = if c.basis.degree == 1 {
        l("Line", "直线")
      } else {
        l("Degree ", "次数 ") + c.basis.degree.to_string()
      }
      pick(j, 0, "\{j+1} · \{desc}", "")
    }
    if b.target is Revise(i) &&
      d.surface() is Some({ grid: Sections(loft), .. }) &&
      loft.links.any(c => c.first == loft.ts[i] || c.second == loft.ts[i]) {
      put(
        "<p>" +
        l(
          "Local draft. Linked sections solve together when you apply.", "当前预览只计算本截面。应用时将联立求解关联截面。",
        ) +
        "</p>",
      )
    }
    profile_rules(s, l, put, form, button, field)
  } else {
    if s.origin is Some(p) {
      for i, q in [p] + s.edges.map(c => c.at(1).point) {
        put(
          "<p>P\{i+1}<b>" +
          diagram_number(q.x) +
          ", " +
          diagram_number(q.y) +
          "</b></p>",
        )
      }
    } else {
      put(
        "<p>" +
        l(
          "Place the first point on the grid or enter X and Y.", "点选网格或输入 X、Y 放置起点。",
        ) +
        "</p>",
      )
    }
    form()
    button(
      "closepath",
      l("Close profile", "闭合轮廓"),
      if s.edges.is_empty() {
        "disabled"
      } else {
        "class=primary"
      },
    )
    put("</form>")
  }
  put(
    "</aside><section><div class=caption><strong>XY</strong><span>" +
    l("Grid", "网格") +
    " · " +
    diagram_number(b.step) +
    " mm</span>",
  )
  if s.closed {
    let area = @brep.profile_area(s.edges) catch { _ => 0.0 }
    put(
      "<b>" +
      (if area == 0 {
        l("Check contour", "请检查轮廓")
      } else {
        diagram_number(area.abs()) + " mm²"
      }) +
      "</b>",
    )
  }
  put("</div><div class=paper><div class=pad>")
  for cmd in ["plot", "smallplot"] {
    form()
    put(
      "<input type=hidden name=action value='\{cmd}'><input class='\{cmd}' type=image src='/outline.svg?v=\{d.version}' alt='" +
      l("Place point on grid", "在网格上放置点") +
      "'></form>",
    )
  }
  if s.closed {
    for i, c in s.edges {
      for j, p in c.poles {
        if j + 1 == c.poles.length() || (j > 0 && i != s.edge) {
          continue
        }
        let (x, y) = b.screen(p.point)
        let name = l("Edge ", "边 ") +
          "\{i+1} · " +
          l("Pole ", "控制点 ") +
          "\{j+1}"
        pick(
          i,
          j,
          "",
          "class=pin aria-label='\{name}' title='\{name}' style='left:\{x/5.76}%;top:\{y/4.32}%'",
        )
      }
    }
  }
  put(
    "</div></div><div class=note>" +
    (if b.target is Passage {
      l(
        "Draw inside the dashed outline, clear of existing holes. The opening follows every section. ",
        "在虚线外圈内绘制，避开已有孔。新孔将贯穿所有截面。",
      )
    } else {
      ""
    }) +
    (if s.closed {
      l(
        "Select a point, then click the grid to move it. Orange marks the active edge.",
        "选择控制点后点击网格移动。橙色表示当前边。",
      )
    } else {
      l(
        "Click to add points. Return to the start or choose Close profile.", "点击添加顶点。回到起点或选择「闭合轮廓」。",
      )
    }) +
    "</div></section><article>",
  )
  if s.closed {
    let c = s.edges[s.edge]
    put("<h1>" + l("Edge ", "边 ") + "\{s.edge+1}</h1><div class=poles>")
    for i in 0..<(c.poles.length() - 1) {
      pick(s.edge, i, if i == 0 { l("Start", "起点") } else { "P\{i+1}" }, "")
    }
    put("</div>")
    let p = c.poles[s.pole]
    form()
    field("px", "X", p.point.x)
    field("py", "Y", p.point.y)
    field("weight", l("Weight", "权重"), p.weight)
    button("vertex", l("Move point", "移动点"), "class=primary")
    put("</form><h2>" + l("Shape edge", "调整边形") + "</h2>")
    form()
    field("angle", l("Arc °", "圆弧角 °"), 90)
    button("arc", l("Make circular arc", "改为圆弧"), "")
    put("</form>")
    form()
    button("straight", l("Straighten", "改为直线"), "")
    button("raise", l("Raise degree", "升阶"), "")
    put("</form>")
    form()
    field("knot", l("Position t", "位置 t"), 0.5)
    button("refine", l("Insert knot", "插入节点"), "")
    if !(b.target is Revise(_)) && !s.plan.active() {
      button("divide", l("Split edge", "拆分边"), "")
      if s.edges.length() > 2 {
        button(
          "drop",
          l("Remove start and join straight", "删除起点并直连"),
          "class=danger formnovalidate",
        )
      }
    }
    put("</form>")
  } else {
    put("<h1>" + l("Next point", "下一个顶点") + "</h1>")
    form()
    field("px", "X", b.centre.x)
    field("py", "Y", b.centre.y)
    button("vertex", l("Add point", "添加顶点"), "class=primary")
    put("</form>")
  }
  put("<h2>" + l("Grid · mm", "网格 · mm") + "</h2>")
  form()
  field("step", l("Spacing", "间距"), b.step)
  field("cx", l("Centre X", "中心 X"), b.centre.x)
  field("cy", l("Centre Y", "中心 Y"), b.centre.y)
  button("grid", l("Update grid", "更新网格"), "")
  put("</form></article></main></body></html>")
  out.to_string()
}

///|
fn profile_error(msg : String, zh : Bool) -> String {
  let text = match msg {
    _ if msg.contains("Choose a floor station") =>
      (
        "Enter a floor station strictly between 0 and 1.", "请输入大于 0 且小于 1 的孔底位置。",
      )
    _ if msg.contains("Cap clearance") =>
      (
        msg + ". Check the gap between walls, floors and end faces.",
        "请检查孔壁与孔底、端面之间的间距。",
      )
    _ if msg.contains("Nonplanar passage floor") =>
      (
        "Choose a planar section for the floor or adjust the guides.", "请选择共面截面作为孔底，或调整导轨。",
      )
    _ if msg.contains("Keep passage") =>
      (
        msg + ". Draw inside the outer profile, clear of other holes.",
        "请将孔画在外轮廓内，与其他孔分开。各端面上的轮廓须共面，孔之间不能嵌套。",
      )
    _ if msg.contains("Wall clearance") =>
      (
        msg + ". Check the clearance along the entire path.",
        "无法确认壁面之间有足够间隙。请缩小轮廓或调整导轨，检查整个路径。",
      )
    _ if msg.contains("Cannot solve section") =>
      (
        msg + ". Check the linked sections.",
        msg
        .replace_all(
          old="Cannot solve section link",
          new="无法求解跨截面约束",
        )
        .replace_all(old="Cannot solve section", new="无法求解截面") +
        "。请检查关联截面的尺寸和自由坐标。",
      )
    _ if msg.has_prefix("Cannot solve constraint #") =>
      (
        msg + ". Check dimensions and allow the solver to move a coordinate.",
        msg.replace_all(
          old="Cannot solve constraint #",
          new="无法求解约束 #",
        ) +
        "。请检查尺寸，或允许求解器调整相应坐标。",
      )
    _ if msg.contains("Choose a line") => (msg, "请选择直线边。")
    _ if msg.contains("Choose a circle or arc") ||
      msg.contains("Release a radius or arc rise") =>
      (msg, "请选择圆弧边。")
    _ if msg.contains("Missing sketch entity") =>
      (msg, "请使用直线或圆弧，或对顶点添加约束。")
    _ if msg.contains("Check sketch dimension") =>
      (msg, "请输入不超过 20000 的正尺寸。")
    "Use a counterclockwise profile for constraints" =>
      (
        msg, "请先逆时针绘制轮廓，或生成实体后再编辑截面。",
      )
    "Self-intersecting sheet trim profile"
    | "Empty sheet trim profile"
    | "Collapsed trim in profile" =>
      (
        "Remove crossings or collapsed edges.", "请消除交叉或重合的轮廓边。",
      )
    "Coincident section vertices" | "Add another vertex" =>
      ("Choose a different vertex.", "请选择不同的顶点。")
    "Keep the existing section direction" =>
      (msg, "请保持原截面方向。")
    "Use a positive weight" => (msg, "权重必须大于零。")
    "Use positive grid spacing" => (msg, "请输入正网格间距。")
    "Close the section first" => (msg, "请先闭合轮廓。")
    "Use an arc angle between 0 and 360 degrees in either direction" =>
      (msg, "圆弧角绝对值应大于零且小于 360°。")
    _ => (msg, msg)
  }
  if zh {
    text.1
  } else {
    text.0
  }
}

///|
let outline_style : String =
  #|@media(min-width:1110px){.outline main{grid-template-columns:245px minmax(0,1fr) 265px}}
  #|.outline aside form:has(select[name=kind]){display:block;margin-top:16px}.outline aside label:has(select[name=kind]),.outline aside label.measure{display:grid;grid-template-columns:100%;gap:6px}.outline aside select[name=kind],.outline aside .measure input{width:100%}
  #|.outline form:has(:is(option[value=length],option[value=radius],option[value=diameter]):checked) label:has(select[name=b]),.outline form:not(:has(option[value=symmetry]:checked)) label:has(select[name=mirror]),.outline form:not(:has(:is(option[value=length],option[value=radius],option[value=diameter],option[value=angle],option[value=offset],option[value=distance]):checked)) label.measure{display:none}
  #|.axes{display:flex;gap:6px}.axes form{display:contents}.outline .axes button{width:auto}.outline aside select{min-width:0;max-width:100%}.outline input[type=number]{font-size:13px}.outline main{min-height:calc(100dvh - 64px)}.outline aside,.outline article{max-height:calc(100dvh - 64px);overflow:auto}.outline section{height:calc(100dvh - 64px)}.caption,.note{padding:14px 18px;color:var(--sub);font-size:13px}.caption{display:flex;gap:14px;align-items:center}.caption b{margin-left:auto}.paper{flex:1;background:#eef5f7;display:grid;place-items:center;overflow:auto}.pad{position:relative;overflow:hidden;width:576px;height:432px}.pad form{display:contents}.pad .plot,.pad .smallplot{cursor:crosshair;width:100%;height:100%;padding:0;border:none;border-radius:0}.pad .smallplot{display:none}.pad .pin{position:absolute;width:24px;height:24px;background:transparent;border:0;padding:0;transform:translate(-50%,-50%);display:grid;place-items:center}.poles{display:flex;flex-wrap:wrap;gap:4px}.poles button{width:auto}.outline h2{margin-top:18px}.outline .paper .pad{outline:1px solid #ccdbe1}.outline .paper{background:#e3edf1}
  #|@media(max-width:1050px),(max-height:600px){.pad{width:288px;height:216px}.pad .plot{display:none}.pad .smallplot{display:block}}
  #|@media(max-width:860px){.outline section{height:auto;position:static}.outline article,.outline aside{max-height:none}.paper{padding:12px}.outline aside button{width:auto}.outline input[type=number]{font-size:16px}.outline .caption,.outline .note{padding:9px 12px}.outline aside{order:2}.outline article{order:1}}
