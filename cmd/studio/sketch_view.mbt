///|
fn Pad::plot(d : Pad, p : Paint, s : Studio) -> Unit raise {
  if d.project {
    s.draw_model(p)
    return
  }
  let w = s.width
  let h = s.height
  let mut grid = 1.0
  while grid * d.scale < 20 {
    grid *= 5
  }
  let step = grid * d.scale
  let (ox, oy) = d.pan
  p.rect(LEFT, TOP, w, h, 0xF0F5F7)
  let mut x = ox - (ox / step).floor() * step
  while x < w.to_double() {
    let mut y = oy - (oy / step).floor() * step
    while y < h.to_double() {
      p.rect(LEFT + x.to_int(), TOP + y.to_int(), 2, 2, 0xC8D5DA)
      y += step
    }
    x += step
  }
  if ox >= 0 && ox < w.to_double() {
    p.rect(LEFT + ox.to_int(), TOP, 1, h, 0x96BDB9)
  }
  if oy >= 0 && oy < h.to_double() {
    p.rect(LEFT, TOP + oy.to_int(), w, 1, 0xD7ACA6)
  }
  fn stroke(a : Vec, b : Vec, color : Int32, width : Int32) {
    let (x, y) = d.screen(a)
    let (u, v) = d.screen(b)
    let dx = (u - x).to_double()
    let dy = (v - y).to_double()
    let mut lo = 0.0
    let mut hi = 1.0
    for (r, k) in [(-dx, x), (dx, w - x), (-dy, y), (dy, h - y)] {
      if r == 0 {
        if k < 0 {
          return
        }
        continue
      }
      let m = k.to_double() / r
      if r < 0 {
        lo = lo.max(m)
      } else {
        hi = hi.min(m)
      }
    }
    if lo <= hi {
      p.line(
        LEFT + x + (dx * lo).to_int(),
        TOP + y + (dy * lo).to_int(),
        LEFT + x + (dx * hi).to_int(),
        TOP + y + (dy * hi).to_int(),
        color,
        thickness=width,
      )
    }
  }
  for (id, c) in d.layout.curves {
    let selected = d.model.plan.entities.get(d.current) is Some(e) && e.id == id
    let construction = d.model.plan.entities.any(e => {
      e.id == id && e.construction
    })
    let n = if c is Line(_, _) { 1 } else { 64 }
    let mut a = c.at(0)
    for i in 1..<=n {
      let b = c.at(i.to_double() / n.to_double())
      stroke(
        a,
        b,
        if selected {
          ACCENT
        } else if construction {
          0x899CA6
        } else {
          INK
        },
        if selected {
          3
        } else {
          2
        },
      )
      a = b
    }
  }
  if d.model.rail is Some(r) {
    let curve = r.solve().curve
    let mut a = curve.at(0).point
    for i in 1..<=100 {
      let b = curve.at(i.to_double() / 100).point
      stroke(a, b, 0x985E1C, 2)
      a = b
    }
    for (_, pt) in r.points {
      let (x, y) = d.screen(pt)
      if x >= 0 && x < w - 56 && y > 16 && y < h {
        p.text(LEFT + x, TOP + y, "Z " + distance_text(pt.z), 0x985E1C)
      }
    }
  }
  for (id, a) in d.model.points {
    let (x, y) = d.screen(a)
    if x >= 12 && x < w - 12 && y >= 12 && y < h - 12 {
      if d.mobile.contains(X(id)) {
        p.rect(LEFT + x - 12, TOP + y - 1, 25, 3, 0xBF5728)
      }
      if d.mobile.contains(Y(id)) {
        p.rect(LEFT + x - 1, TOP + y - 12, 3, 25, 0xBF5728)
      }
    }
    if x >= 0 && y >= 0 && x < w && y < h {
      p.rect(
        LEFT + x - 4,
        TOP + y - 4,
        9,
        9,
        if d.model.links.any(l => l.id == id) {
          0x985E1C
        } else {
          ACCENT
        },
        r=4,
      )
      p.rect(LEFT + x - 2, TOP + y - 2, 5, 5, 0xFFFFFF, r=2)
    }
  }
  if d.details {
    for rule in d.model.plan.rules {
      if d.dimension_anchor(rule) is Some((u, y)) &&
        u >= 36 &&
        u < w - 36 &&
        y >= 11 &&
        y < h - 11 {
        p.rect(LEFT + u - 36, TOP + y - 11, 72, 22, WASH, r=5)
        p.text(
          LEFT + u,
          TOP + y + 4,
          distance_text(rule.value),
          ACCENT,
          center=true,
          limit=68,
          strong=true,
        )
      }
    }
  }
  if d.pointing is Some(q) {
    let mut a = q
    for b in d.picks.rev() {
      stroke(b, a, ACCENT, 1)
      a = b
    }
    let (x, y) = d.screen(q)
    if x >= 0 && x < w && y >= 0 && y < h {
      p.rect(LEFT + x - 4, TOP + y - 4, 9, 9, ACCENT, r=4)
    }
    p.text(
      LEFT + 16,
      TOP + h - 15,
      "X  " + distance_text(q.x) + "     Y  " + distance_text(q.y) + "   mm",
      SUB,
    )
  }
}

///|
fn Pad::panel(d : Pad, s : Studio, p : Paint) -> Array[Button] raise {
  fn l(a : String, b : String) {
    s.l(a, b)
  }
  let w = p.canvas.width
  let h = p.canvas.height
  let x = w - RIGHT + 18
  let list = []
  p.rect(0, 0, w, h, 0xffffff)
  d.plot(p, s)
  p.rect(0, 0, w, 51, 0x142937)
  p.text(
    18,
    32,
    l("Sketch  ", "草图  ") + (d.index + 1).to_string(),
    0xffffff,
    strong=true,
    size=17,
  )
  let plane = match d.model.plane {
    XY => "XY"
    XZ => "XZ"
    YZ => "YZ"
    Attached(k) => k.occurrence + " / " + l("Face", "面")
    Work(_) => l("Work plane", "构造平面")
  }
  p.text(LEFT + 16, 32, plane, 0xDDE8EC, strong=true, limit=w - LEFT - 544)
  control(
    p,
    list,
    w - 506,
    10,
    104,
    l("Refine", "细化"),
    PadAction(18),
    on=d.details,
  )
  control(
    p,
    list,
    w - 393,
    10,
    68,
    l("Undo", "撤销"),
    PadAction(2),
    enabled=!d.undo.is_empty(),
  )
  control(
    p,
    list,
    w - 318,
    10,
    68,
    l("Redo", "重做"),
    PadAction(3),
    enabled=!d.redo.is_empty(),
  )
  control(p, list, w - 221, 10, 82, l("Cancel", "取消"), PadAction(0))
  control(
    p,
    list,
    w - 131,
    10,
    115,
    l("Finish", "完成草图"),
    PadAction(1),
    primary=true,
  )
  let tools = [
    (l("Select", "选择"), Pencil::Select),
    (l("Line", "直线"), Segment),
    (l("Box", "矩形"), Rectangle),
    (l("Arc", "圆弧"), Arc),
    (l("Circle", "圆"), Circle),
    (l("Ellipse", "椭圆"), Ellipse),
    (l("Cubic", "样条"), Cubic),
    (l("3D path", "空间路径"), Path),
  ]
  for i, (label, tool) in tools {
    control(
      p,
      list,
      12 + 82 * i,
      59,
      76,
      label,
      Draw(tool),
      on=!d.project && d.tool == tool,
    )
  }
  control(
    p,
    list,
    w - 222,
    59,
    120,
    l("Project", "投影"),
    PadAction(6),
    on=d.project,
    enabled=!s.design.parts.is_empty(),
  )
  control(p, list, w - 95, 59, 80, l("Fit", "适配"), PadAction(4))
  p.rect(0, TOP - 1, w, 1, RULE)
  p.text(18, TOP + 28, l("SKETCHES", "草图列表"), SUB, strong=true, size=12)
  let count = s.design.timeline.sketches().length()
  let clean = d.undo.is_empty() && d.picks.is_empty()
  control(
    p,
    list,
    16,
    TOP + 43,
    72,
    "<",
    Sketch(d.index - 1),
    enabled=clean && d.index > 0,
  )
  control(
    p,
    list,
    98,
    TOP + 43,
    72,
    ">",
    Sketch(d.index + 1),
    enabled=clean && d.index + 1 < count,
  )
  p.text(
    18,
    TOP + 108,
    l("NEW PLANE", "新草图基准面"),
    SUB,
    strong=true,
    size=12,
  )
  for i, name in ["XY", "XZ", "YZ"] {
    control(
      p,
      list,
      16 + 54 * i,
      TOP + 122,
      48,
      name,
      Sketch(-1 - i),
      enabled=clean,
    )
  }
  p.text(
    18,
    TOP + 190,
    l("REGIONS   ", "区域   ") + d.cells.length().to_string(),
    SUB,
    strong=true,
    size=12,
  )
  for i, cell in d.cells {
    if TOP + 225 + i * 27 > h - (if d.node is Some(_) { 156 } else { 118 }) {
      break
    }
    p.text(
      18,
      TOP + 225 + i * 27,
      distance_text(cell.area_mm2) + " mm²",
      INK,
      limit=158,
    )
  }
  if d.node is Some(id) {
    let point = d.model.point(id)
    let canEdit = !d.model.links.any(l => l.id == id)
    control(
      p,
      list,
      16,
      h - 142,
      74,
      "X " + distance_text(point.x),
      PadAction(16),
      enabled=canEdit,
    )
    control(
      p,
      list,
      95,
      h - 142,
      74,
      "Y " + distance_text(point.y),
      PadAction(17),
      enabled=canEdit,
    )
  }
  if !d.issue.is_empty() {
    p.text(
      18,
      h - 91,
      l("Open or intersecting", "未闭合或相交"),
      SUB,
      limit=160,
    )
  }
  control(
    p,
    list,
    16,
    h - 78,
    155,
    l("Snap   ", "捕捉   ") + s.snap.to_string() + " mm",
    Snap,
  )
  let y = TOP + 29
  p.text(
    x,
    y,
    l("Degrees of freedom   ", "自由度   ") + d.layout.freedom.to_string(),
    INK,
    strong=true,
  )
  let caption = if d.tool == Path { "Z" } else { l("Value", "数值") }
  control(
    p,
    list,
    x,
    y + 15,
    208,
    caption + "   " + d.amount + (if d.input { "|" } else { " mm" }),
    PadAction(5),
    on=true,
  )
  p.text(
    x,
    y + 74,
    l("CONSTRAINTS    ", "约束    ") + d.model.plan.rules.length().to_string(),
    SUB,
    strong=true,
    size=12,
  )
  let sel = d.current >= 0
  if d.details {
    for
      j, (label, n) in [
        (l("Auto H/V", "自动水平竖直"), 19),
        (l("Count ", "总数 ") + (d.copies + 1).to_string(), 20),
        (l("Mirror line", "沿线镜像"), 21),
        (l("Pattern", "阵列"), 9),
        (l("Fillet", "圆角"), 22),
        (l("Chamfer", "倒角"), 23),
        (l("Slot", "槽"), 24),
        (l("Trim circle", "修剪圆"), 25),
        (l("Tangent L", "左相切"), 26),
        (l("Tangent R", "右相切"), 27),
        (l("Text", "文字"), 28),
        (l("Drop last", "移除末项"), 12),
        (l("Block #", "块编号"), 29),
        (l("Project #", "投影编号"), 30),
        (l("Split at t", "按 t 分割"), 31),
        (l("Trim to t", "保留到 t"), 32),
        (l("Constrain", "自动约束"), 33),
        (l("Dimension", "自动标注"), 34),
        (l("G2 join", "曲率连续"), 35),
        (l("Mobility", "可动方向"), 36),
      ] {
      control(
        p,
        list,
        x + j % 2 * 108,
        y + 87 + j / 2 * 35,
        100,
        label,
        PadAction(n),
        on=n == 19 && d.infer,
        enabled=match n {
          29 | 30 => d.index > 0
          31 | 32 => sel
          19 | 20 | 33 | 34 | 36 => true
          28 => d.node is Some(_)
          12 => !d.model.plan.rules.is_empty()
          9 | 24 => sel
          _ => sel && d.prior >= 0
        },
      )
    }
    p.text(
      x,
      y + 439,
      l("Picked point sets the datum.", "选中点作为标注基准"),
      SUB,
      limit=208,
    )
  } else {
    for
      i, label in [
        l("Horizontal", "水平"),
        l("Vertical", "竖直"),
        l("Length / R", "长度或半径"),
        l("Equal", "相等"),
        l("Parallel", "平行"),
        l("Normal", "垂直"),
        l("Concentric", "同心"),
        l("Drop last", "移除末项"),
      ] {
      control(
        p,
        list,
        x + i % 2 * 108,
        y + 87 + i / 2 * 35,
        100,
        label,
        if i == 7 {
          PadAction(12)
        } else {
          Rule(i)
        },
        enabled=if i == 7 {
          !d.model.plan.rules.is_empty()
        } else {
          sel && (i < 3 || d.prior >= 0)
        },
      )
    }
    for
      i, (label, n) in [
        (l("Mirror Y", "关于 Y 镜像"), 7),
        (l("Offset", "偏移"), 8),
        (l("Pattern x", "阵列 ×") + (d.copies + 1).to_string(), 9),
        (l("Guide", "构造线"), 13),
        (l("Trim", "修剪"), 10),
        (l("Extend", "延伸"), 11),
        (l("Rise / R / X", "弓高或半径"), 14),
        (l("Ellipse Y", "椭圆 Y"), 15),
      ] {
      control(
        p,
        list,
        x + i % 2 * 108,
        y + 251 + i / 2 * 35,
        100,
        label,
        PadAction(n),
        enabled=sel,
      )
    }
  }
  let msg = if s.field == Some(-3) && !s.problem {
    l("A–Z, 0–9   Enter to place    ", "A–Z、0–9  回车放置    ") +
    s.typed +
    "|"
  } else if !s.notice.is_empty() {
    s.notice
  } else if d.details && d.tool == Select {
    l(
      "Select a point for text, a line for a slot or a pair for a corner. Use Value for size.",
      "选点放置文字，选线生成槽，选两条线编辑角。用数值设定大小。",
    )
  } else if d.project {
    l(
      "Pick a straight edge or vertex to link", "选择直边或顶点建立投影关联",
    )
  } else if d.tool == Select {
    l(
      "Drag a point or pick a curve. Type a value before applying a dimension.",
      "拖动节点或选择曲线。先输入数值，再添加尺寸。",
    )
  } else if d.tool == Path {
    l(
      "Set Z, then click each waypoint. Set a new Z between points.", "设置 Z 后点击路径点。每个点可以设置不同的 Z。",
    )
  } else {
    l("Pick point ", "选择点 ") +
    (d.picks.length() + 1).to_string() +
    " / " +
    d.tool.count().to_string() +
    "    " +
    l("Esc to stop", "Esc 结束")
  }
  p.rect(0, h - FOOT, w, FOOT, if s.problem { 0xFAE9DF } else { 0xE3ECF1 })
  p.text(18, h - 12, msg, INK, limit=w - 32)
  flush(p.ctx)
  list
}
