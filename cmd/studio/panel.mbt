///|
fn control(
  p : Paint,
  list : Array[Button],
  a : Int32,
  b : Int32,
  size : Int32,
  title : String,
  action : Action,
  on~ : Bool = false,
  primary~ : Bool = false,
  enabled~ : Bool = true,
) -> Unit {
  let height = 30
  let fill = if enabled && primary { ACCENT } else if on { WASH } else { PAGE }
  p.rect(a, b, size, height, fill, r=6)
  let color = if !enabled {
    0x95A5B3
  } else if primary {
    0xFFFFFF
  } else if on {
    ACCENT
  } else {
    INK
  }
  p.text(a + size / 2, b + 20, title, color, strong=primary || on, center=true)
  if enabled {
    list.push({ x: a, y: b, width: size, height, action, })
  }
}

///|
fn Studio::panel(s : Studio, p : Paint) -> Array[Button] raise {
  if s.review is Some(r) {
    return r.panel(s, p)
  }
  let w = p.canvas.width
  let h = p.canvas.height
  let x = w - RIGHT
  if s.editor is Some(e) {
    return e.panel(s, p)
  }
  if s.station is Some(a) {
    return a.panel(s, p)
  }
  if s.pad is Some(pad) {
    return pad.panel(s, p)
  }
  let list = []
  fn l(en : String, zh : String) {
    s.l(en, zh)
  }
  fn label(a : Int32, b : Int32, name : String) {
    p.text(a, b, name, SUB, size=12, strong=true)
  }
  p.rect(0, 0, w, h, 0xFFFFFF)
  p.rect(0, 0, w, 51, 0x142937)
  p.rect(18, 13, 24, 24, 0x65DECA, r=6)
  p.rect(28, 17, 10, 16, 0x142937, r=4)
  p.text(52, 32, "MoonMold", 0xffffff, size=17, strong=true)
  p.text(
    LEFT + 16,
    31,
    if s.design.parts.is_empty() {
      l("Sketches", "草图")
    } else {
      s.design.parts[s.tree].id
    },
    0xDDE8EC,
    size=14,
    strong=true,
    limit=w - LEFT - 694,
  )
  control(
    p,
    list,
    w - 470,
    10,
    86,
    l("Delivery", "交付包"),
    Deliver,
    enabled=!s.start && !s.design.parts.is_empty(),
  )
  control(
    p,
    list,
    w - 376,
    10,
    80,
    l("Scene", "导出场景"),
    ExportScene,
    enabled=!s.start && !s.design.parts.is_empty(),
  )
  control(
    p,
    list,
    w - 288,
    10,
    54,
    if s.zh {
      "EN"
    } else {
      "中文"
    },
    Language,
  )
  control(
    p,
    list,
    w - 226,
    10,
    114,
    l("Export STEP", "导出 STEP"),
    Save(true),
    enabled=!s.start && !s.design.parts.is_empty(),
  )
  control(
    p,
    list,
    w - 104,
    10,
    87,
    l("Save", "保存"),
    Save(false),
    primary=true,
    enabled=!s.start,
  )
  p.rect(0, TOP - 1, w, 1, RULE)
  if !s.start {
    control(
      p,
      list,
      w - 656,
      10,
      92,
      l("Parameters", "参数"),
      Parameters,
      enabled=s.draft is None && s.field is None && !s.rebind,
    )
    let profile = if s.selected is Some({ kind: Face, .. }) {
      -4
    } else {
      s.design.timeline.sketches().length() - 1
    }
    control(
      p,
      list,
      w - 556,
      10,
      78,
      l("Sketch", "草图"),
      Sketch(profile),
      enabled=s.draft is None,
    )
  }
  if !s.start {
    control(
      p,
      list,
      511,
      59,
      57,
      l("Tools", "工具"),
      OpenTool(Solid),
      enabled=s.draft is None,
    )
  }
  control(p, list, 14, 59, 68, l("New", "新建"), Home, on=s.start)
  if s.start {
    p.rect(0, TOP, w, h - TOP, PAGE)
    let a = w / 2 - 237
    let b = h / 2 - 74
    p.text(a, b, l("Start a design", "新建设计"), INK, size=22, strong=true)
    p.text(
      a,
      b + 32,
      l(
        "Choose a starting shape. You can undo this step.", "选择起始几何体。可以撤销本次操作。",
      ),
      SUB,
      size=14,
    )
    for
      k, title in [
        l("Block", "长方体"),
        l("Cylinder", "圆柱体"),
        l("Drilled plate", "双孔板"),
      ] {
      control(p, list, a + k * 162, b + 60, 150, title, Make(k), primary=k == 0)
    }
    control(
      p,
      list,
      a + 162,
      b + 123,
      150,
      l("Blank sketch", "空白草图"),
      Sketch(-1),
    )
    if s.design.parts.is_empty() {
      control(
        p,
        list,
        a + 324,
        b + 123,
        150,
        l("Sheet or frame", "钣金或框架"),
        OpenTool(Flange),
      )
    }
    control(p, list, a, b + 123, 106, l("Cancel", "取消"), Cancel)
    p.text(
      a,
      b + 191,
      if s.problem {
        s.notice
      } else {
        l("Or drop a STEP file here.", "也可以拖放 STEP 文件。")
      },
      if s.problem {
        0xb34a36
      } else {
        SUB
      },
      limit=474,
    )
    return list
  }
  control(
    p,
    list,
    88,
    59,
    62,
    l("Undo", "撤销"),
    Undo,
    enabled=!s.undo.is_empty() || !s.typed.is_empty(),
  )
  control(
    p,
    list,
    156,
    59,
    62,
    l("Redo", "重做"),
    Redo,
    enabled=!s.redo.is_empty() && s.typed.is_empty(),
  )
  for
    i, (name, k) in [
      (l("Auto", "自动"), None),
      (l("Face", "面"), Some(@brep.Kind::Face)),
      (l("Edge", "边"), Some(Edge)),
      (l("Vertex", "顶点"), Some(Vertex)),
    ] {
    control(p, list, 244 + i * 67, 59, 62, name, Filter(k), on=s.filter == k)
  }
  for
    i, name in [
      l("Iso", "轴测"),
      l("Top", "俯视"),
      l("Front", "前视"),
      l("Right", "右视"),
      l("Fit", "适配"),
    ] {
    control(p, list, w - 327 + i * 63, 59, 58, name, View(i))
  }
  if s.design.parts.is_empty() {
    let profiles = s.design.timeline.sketches()
    let i = profiles.length() - 1
    if profiles.last() is Some(q) {
      let pad = Pad::new(s.design, i, q, s.width, s.height)
      if s.show().grid.is_empty() {
        pad.plot(p, s)
      } else {
        s.draw_model(p)
      }
      p.text(
        18,
        TOP + 30,
        l("Sketch   ", "草图   ") + profiles.length().to_string(),
        INK,
        strong=true,
      )
      control(
        p,
        list,
        16,
        TOP + 49,
        154,
        l("Edit sketch", "编辑草图"),
        Sketch(i),
      )
      control(
        p,
        list,
        x + 18,
        TOP + 46,
        206,
        l("Create solid", "创建实体"),
        OpenTool(Solid),
        primary=true,
      )
      s.history_list(p, list, h)
      if s.focus is Some(i) {
        p.rect(x, TOP, RIGHT, s.height, 0xffffff)
        s.inspector(p, list, x + 18, i)
      } else {
        p.text(
          x + 18,
          TOP + 30,
          l("Regions   ", "区域   ") + pad.cells.length().to_string(),
          INK,
          strong=true,
        )
      }
    } else {
      control(
        p,
        list,
        LEFT + 32,
        TOP + 40,
        183,
        l("Create sketch", "创建草图"),
        Sketch(-1),
        primary=true,
      )
    }
    p.text(16, h - 14, s.notice, SUB, limit=w - 32)
    flush(p.ctx)
    return list
  }
  s.draw_model(p)
  p.rect(LEFT - 1, TOP, 1, s.height, RULE)
  p.rect(x, TOP, 1, s.height, RULE)
  label(
    18,
    TOP + 29,
    l("PARTS", "零件") + "    " + s.design.parts.length().to_string(),
  )
  let count = s.design.parts.length()
  let cap = s.part_capacity(h)
  let start = s.parts_page.min((count - cap).max(0)).max(0)
  if count > cap {
    control(
      p,
      list,
      111,
      TOP + 9,
      30,
      "<",
      PartPage((start - cap).max(0)),
      enabled=start > 0,
    )
    control(
      p,
      list,
      146,
      TOP + 9,
      30,
      ">",
      PartPage(start + cap),
      enabled=start + cap < count,
    )
  }
  for i in start..<(start + cap).min(count) {
    let part = s.design.parts[i]
    let b = TOP + 46 + (i - start) * 35
    let active = i == s.tree
    if active {
      p.rect(9, b, LEFT - 18, 32, WASH, r=6)
    }
    p.rect(20, b + 10, 12, 12, part.rgb, r=3)
    p.text(
      41,
      b + 21,
      part.id,
      if active {
        ACCENT
      } else {
        INK
      },
      strong=active,
      limit=LEFT - 55,
    )
    list.push({ x: 9, y: b, width: LEFT - 18, height: 32, action: Choose(i), })
  }
  let part = s.show().parts[s.tree]
  s.history_list(p, list, h)
  p.rect(16, h - 173, LEFT - 32, 1, RULE)
  label(18, h - 146, l("BOUNDS", "包围尺寸") + "    mm")
  let (lo, hi) = part.body.bounds()
  let delta = hi.sub(lo)
  for i, (name, size) in [("X", delta.x), ("Y", delta.y), ("Z", delta.z)] {
    let b = h - 118 + 28 * i
    p.text(19, b, name, SUB)
    p.text(55, b, distance_text(size), INK, strong=true)
  }
  let a = x + 18
  if s.focus is Some(index) {
    s.inspector(p, list, a, index)
  } else {
    let top = TOP + 32
    p.text(
      a,
      top,
      if s.selected is Some(k) {
        (match k.kind {
          Face => l("Face", "面")
          Edge => l("Edge", "边")
          Vertex => l("Vertex", "顶点")
        }) +
        "  " +
        (k.index + 1).to_string()
      } else {
        l("Selection", "选择")
      },
      INK,
      size=17,
      strong=true,
    )
    if s.draft is Some(_) {
      p.text(x + 165, top, l("Preview", "预览"), ACCENT, strong=true)
    }
    if s.selected is Some(k) {
      let tools = k.tools(s.design)
      if s.datum is Some(datum) {
        let m = if datum.area_mm2 is Some(area) {
          distance_text(area) + " mm²"
        } else if datum.length_mm is Some(length) {
          distance_text(length) + " mm"
        } else {
          l("Point", "点")
        }
        p.text(a, top + 29, m, SUB)
        if datum.radius_mm is Some(radius) {
          p.text(a + 124, top + 29, "R " + distance_text(radius), SUB, limit=88)
        }
        if k.kind is Vertex {
          let v = datum.frame.origin
          for i, (name, z) in [("X", v.x), ("Y", v.y), ("Z", v.z)] {
            p.text(
              a,
              top + 68 + 29 * i,
              name + "   " + distance_text(z) + " mm",
              INK,
            )
          }
        }
      }
      if !tools.is_empty() {
        for i, t in tools {
          let title = match t {
            Push => l("Offset", "推拉")
            Diameter => l("Diameter", "直径")
            Bore => l("Drill", "钻孔")
            Round => l("Fillet", "圆角")
            Bevel => l("Chamfer", "倒角")
          }
          control(
            p,
            list,
            a + i * 108,
            top + 54,
            100,
            title,
            Use(t),
            on=s.tool == Some(t),
          )
        }
        label(
          a,
          top + 116,
          (match s.tool {
            Some(Push) => l("Offset", "偏移")
            Some(Round) => l("Radius", "半径")
            Some(Bevel) => l("Setback", "退距")
            Some(Bore) => l("Center bore diameter", "中心孔直径")
            _ => l("Diameter", "直径")
          }) +
          "   mm",
        )
        let b = top + 129
        p.rect(
          a,
          b,
          126,
          32,
          if s.problem {
            0xAC442C
          } else if s.typing {
            ACCENT
          } else {
            RULE
          },
          r=6,
        )
        p.rect(a + 1, b + 1, 124, 30, 0xFFFFFF, r=5)
        p.text(
          a + 9,
          b + 22,
          if s.typed.is_empty() {
            l("Enter value", "输入数值")
          } else {
            s.typed
          },
          if s.typed.is_empty() {
            SUB
          } else {
            INK
          },
          size=14,
          limit=110,
        )
        list.push({ x: a, y: b, width: 126, height: 32, action: Input, })
        control(p, list, a + 134, b + 1, 34, "−", Step(-1))
        control(p, list, a + 174, b + 1, 34, "+", Step(1))
        control(p, list, a, top + 184, 99, l("Cancel", "取消"), Cancel)
        control(
          p,
          list,
          a + 107,
          top + 184,
          101,
          l("Apply", "应用"),
          Apply,
          primary=true,
          enabled=s.draft is Some(_),
        )
      }
    } else {
      p.text(
        a,
        top + 35,
        l("Pick a face, edge or vertex.", "选择一个面、边或顶点。"),
        SUB,
      )
      p.text(
        a,
        top + 60,
        l("Drag a face to change its size.", "拖动平面调整尺寸。"),
        SUB,
      )
      p.text(
        a,
        top + 85,
        l("Drag an edge to round it.", "拖动边添加圆角。"),
        SUB,
      )
      control(
        p,
        list,
        a,
        top + 180,
        208,
        l("Review design", "设计复核"),
        ReviewAction(0),
        enabled=s.draft is None && !s.design.parts[s.tree].presentation,
      )
      if s.hover is Some(hit) {
        let who = s.design.parts[hit.part].id
        p.text(a, top + 134, who, ACCENT, strong=true, limit=208)
        let kind = match hit.kind {
          Face => l("Face", "面")
          Edge => l("Edge", "边")
          Vertex => l("Vertex", "顶点")
        }
        p.text(a, top + 159, kind + "  " + (hit.index + 1).to_string(), INK)
      }
    }
    let b = h - 191
    p.rect(a, b, 208, 1, RULE)
    label(a, b + 29, l("PART VOLUME", "零件体积"))
    p.text(
      a,
      b + 57,
      distance_text(part.volume) + " mm³",
      INK,
      size=16,
      strong=true,
      limit=210,
    )
    p.text(
      a,
      b + 85,
      part.body.faces.length().to_string() +
      l(" faces     ", " 个面    ") +
      part.body.edges.length().to_string() +
      l(" edges", " 条边"),
      SUB,
    )
    control(
      p,
      list,
      a,
      b + 104,
      208,
      l("Snap    ", "捕捉    ") + s.snap.to_string() + " mm",
      Snap,
    )
  }
  p.rect(0, h - FOOT, w, FOOT, if s.problem { 0xFAE9DF } else { 0xE3ECF1 })
  let message = if !s.notice.is_empty() {
    if s.problem {
      l("Edit rejected. ", "编辑未通过。") + s.notice
    } else {
      s.notice
    }
  } else if s.tool is Some(_) {
    l(
      "Drag or type a dimension     Enter to apply     Esc to cancel", "拖动或输入尺寸     回车应用     Esc 取消",
    )
  } else {
    l(
      "Right or Option drag to orbit     Middle or Shift drag to pan     Scroll to zoom     F to fit",
      "右键或 Option 拖动旋转     中键或 Shift 拖动平移     滚轮缩放     F 适配",
    )
  }
  p.text(
    18,
    h - 12,
    message,
    if s.problem {
      0x963C22
    } else {
      INK
    },
    limit=w - 32,
  )
  flush(p.ctx)
  list
}
