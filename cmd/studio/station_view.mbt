///|
fn Command::caption(c : Command, s : Studio) -> String {
  match c {
    Solid => s.l("Sketch to solid", "草图生成实体")
    Drill => s.l("Hole", "孔")
    Rows => s.l("Hole pattern", "孔阵列")
    Hollow => s.l("Shell", "抽壳")
    RoundEdges => s.l("Edge treatment", "边处理")
    FaceChange => s.l("Edit face", "编辑面")
  }
}

///|
fn Station::fields(
  a : Station,
  s : Studio,
) -> (Array[Array[String]], Array[String]) {
  fn l(en : String, zh : String) {
    s.l(en, zh)
  }
  let diameter = l("Diameter", "直径")
  let pitch = l("Pitch", "螺距")
  let groove = l("Groove", "牙深")
  let plain = l("Plain", "直孔")
  let rh = l("Round thread RH", "右旋圆牙")
  let lh = l("Round thread LH", "左旋圆牙")
  match a.op {
    Solid =>
      (
        [
          [
            l("Extrude", "拉伸"),
            l("Symmetric", "对称"),
            l("Reverse", "反向"),
            l("Thin wall", "薄壁"),
            l("Draft", "拔模"),
            l("Revolve", "旋转"),
            l("To face", "到面"),
          ],
          [
            l("New part", "新零件"),
            l("Join", "合并"),
            l("Cut", "切除"),
            l("Common", "交集"),
          ],
        ],
        [
          l("Sketch", "草图"),
          l("Region", "区域"),
          if a.choices[0] == 5 {
            l("Angle °", "角度 °")
          } else {
            l("Depth", "深度")
          },
          if a.choices[0] == 4 {
            l("Draft °", "拔模角 °")
          } else {
            l("Wall", "壁厚")
          },
        ],
      )
    Drill => {
      let k = a.choices[0]
      (
        [
          [
            plain,
            l("Counterbore", "沉孔"),
            l("Countersink", "锥形沉孔"),
            rh,
            lh,
          ],
        ],
        [
          diameter,
          "U",
          "V",
          l("0 through", "0 贯通"),
          if k >= 3 {
            pitch
          } else {
            l("Entry D", "入口直径")
          },
          if k >= 3 {
            groove
          } else if k == 2 {
            l("Angle °", "角度 °")
          } else {
            l("Seat", "沉孔深度")
          },
        ],
      )
    }
    Rows =>
      (
        [
          [
            l("Linear U", "沿 U 线性"),
            l("Linear V", "沿 V 线性"),
            l("Circular", "圆周"),
            l("Mirror U", "U 镜像"),
          ],
          [plain, rh, lh],
        ],
        [
          diameter,
          if a.choices[0] == 2 {
            l("Radius", "半径")
          } else {
            l("Spacing", "间距")
          },
          l("Count", "数量"),
          l("Offset", "偏移"),
          pitch,
          groove,
        ],
      )
    Hollow => ([], [l("Wall", "壁厚")])
    RoundEdges =>
      ([[l("Fillet", "圆角"), l("Chamfer", "倒角")]], [l("Size", "尺寸")])
    FaceChange =>
      (
        [
          [
            l("Offset", "偏移"),
            l("Move XYZ", "移动 XYZ"),
            diameter,
            l("Heal", "修补"),
            l("Match face", "匹配面"),
            l("Slice", "剖切"),
          ],
        ],
        [l("Value / X", "数值 / X"), "Y", "Z"],
      )
  }
}

///|
fn Station::visible(a : Station, i : Int32) -> Bool {
  let k = a.choices[0]
  match a.op {
    Solid => i < 2 || (i == 2 && k != 6) || (i == 3 && (k == 3 || k == 4))
    Drill => i < 4 || k != 0
    Rows => (i != 2 || k != 3) && (i < 4 || a.choices[1] != 0)
    FaceChange => k != 3 && (i == 0 || k == 1)
    _ => true
  }
}

///|
fn Station::panel(a : Station, s : Studio, p : Paint) -> Array[Button] raise {
  fn l(en : String, zh : String) {
    s.l(en, zh)
  }
  let w = p.canvas.width
  let h = p.canvas.height
  let x = w - RIGHT + 18
  let buttons = []
  p.rect(0, 0, w, h, 0xffffff)
  p.rect(0, 0, w, 51, 0x142937)
  p.text(18, 32, "MoonMold", 0xFFFFFF, strong=true, size=17)
  p.text(LEFT + 16, 32, a.op.caption(s), 0xDDE8EC, strong=true)
  control(p, buttons, w - 125, 10, 108, l("Close", "关闭"), CommandAction(0))
  if !s.show().parts.is_empty() {
    s.draw_model(p)
  } else if s.design.timeline.sketches().last() is Some(q) {
    let pad = Pad::new(s.design, 0, q, s.width, s.height)
    pad.plot(p, s)
  }
  for
    i, name in [
      l("Iso", "轴测"),
      l("Top", "俯视"),
      l("Front", "前视"),
      l("Right", "右视"),
      l("Fit", "适配"),
    ] {
    control(p, buttons, LEFT + 12 + 70 * i, 59, 65, name, View(i))
  }
  control(
    p,
    buttons,
    w - 223,
    59,
    203,
    l("Clear picks   ", "清空选择   ") + a.picks.length().to_string(),
    CommandAction(3),
  )
  p.rect(0, TOP - 1, w, 1, RULE)
  p.text(17, TOP + 27, l("MODEL", "建模"), SUB, strong=true, size=12)
  for i, op in [Command::Solid, Drill, Rows, Hollow, RoundEdges, FaceChange] {
    control(
      p,
      buttons,
      13,
      TOP + 42 + 37 * i,
      162,
      op.caption(s),
      OpenTool(op),
      on=op == a.op,
      enabled=op == Solid || !s.design.parts.is_empty(),
    )
  }
  if a.op == Solid {
    let idx = a.index(0) catch { _ => -1 }
    if s.design.timeline.sketches().get(idx) is Some(q) {
      let cells = q.solve(s.design).cells() catch { _ => [] }
      p.text(18, TOP + 298, l("REGIONS", "区域"), SUB, strong=true, size=12)
      for i, cell in cells {
        if TOP + 324 + i * 24 > h - FOOT - 10 {
          break
        }
        p.text(
          18,
          TOP + 324 + i * 24,
          (i + 1).to_string() + "    " + distance_text(cell.area_mm2) + " mm²",
          INK,
          limit=159,
        )
      }
    }
  }
  let (options, labels) = a.fields(s)
  let mut y = TOP + 15
  for i, values in options {
    control(
      p,
      buttons,
      x,
      y,
      208,
      values[a.choices[i]] + "   >",
      Cycle(i, values.length()),
      on=true,
    )
    y += 36
  }
  for i, label in labels {
    if !a.visible(i) {
      continue
    }
    p.text(x, y + 21, label, INK, limit=100)
    control(
      p,
      buttons,
      x + 101,
      y,
      107,
      a.values[i] + (if i == a.input && a.typing { "|" } else { "" }),
      SetValue(i),
      on=i == a.input,
    )
    y += 36
  }
  if s.draft is Some(_) {
    p.text(x, h - 131, l("PREVIEW", "预览"), SUB, size=12, strong=true)
    p.text(x, h - 107, a.result, INK, strong=true, limit=208)
  }
  control(p, buttons, x, h - 86, 99, l("Preview", "预览"), CommandAction(1))
  control(
    p,
    buttons,
    x + 108,
    h - 86,
    100,
    l("Apply", "应用"),
    CommandAction(2),
    primary=true,
    enabled=s.draft is Some(_),
  )
  let prompt = if !s.notice.is_empty() {
    s.notice
  } else if s.draft is Some(_) {
    l(
      "Enter applies the preview. Esc cancels.", "回车应用预览，Esc 取消。",
    )
  } else if a.op == Solid {
    l(
      "Choose a sketch and a region. Select the limit for To face.", "输入草图与区域编号。到面拉伸需选择终止面。",
    )
  } else if a.op == RoundEdges {
    l(
      "Select edges. Pick again to remove.", "选择一条或多条边，再次点选可移除。",
    )
  } else {
    l(
      "Select a face. Type a dimension and press Enter to preview.", "选择面。输入尺寸，按回车预览。",
    )
  }
  p.rect(0, h - FOOT, w, FOOT, if s.problem { 0xFAE9DF } else { 0xE3ECF1 })
  p.text(18, h - 12, prompt, INK, limit=w - 32)
  flush(p.ctx)
  buttons
}
