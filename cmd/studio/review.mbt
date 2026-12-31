///|
priv struct Review {
  id : String
  rims : Array[Rim]
  mut index : Int32
  mut minimum : Double
  mut step : Double
  summary : String
}

///|
fn Studio::review_part(s : Studio, summary : String) -> Unit raise {
  let d = s.show()
  guard d.parts.get(s.tree) is Some(p) && !p.presentation else {
    fail(s.l("Select a solid", "请选择实体"))
  }
  let rims = d.rims(p.id)
  rims.sort_by((a, b) => {
    a.edge_mm.unwrap_or(-1).compare(b.edge_mm.unwrap_or(-1))
  })
  let mut minimum = 0.0
  for req in d.timeline.requirements.unwrap_or([]) {
    if req is EndMargin(id, n) && id == p.id {
      minimum = n
    }
  }
  s.review = Some({ id: p.id, rims, index: 0, minimum, step: 1, summary, })
  s.drawing = None
}

///|
fn Studio::review_action(s : Studio, k : Int32) -> Unit raise {
  if k == 0 {
    s.select(None)
    s.review_part("")
    return
  }
  guard s.review is Some(r) else { return }
  match k {
    1 | 2 => {
      r.index = (r.index + r.rims.length() + (if k == 1 { -1 } else { 1 })) %
        r.rims.length()
      s.drawing = None
    }
    3 | 4 => {
      r.minimum = (r.minimum + (if k == 3 { -r.step } else { r.step })).max(0)
      s.message("")
    }
    5 =>
      r.step = if r.step == 1 { 0.1 } else if r.step == 0.1 { 0.01 } else { 1 }
    6 | 7 => {
      let requirements = s.design.timeline.requirements
        .unwrap_or([])
        .filter(item => !(item is EndMargin(id, _) && id == r.id))
      if r.minimum > 0 {
        requirements.push(EndMargin(r.id, r.minimum))
      }
      let edit : RevisionEdit = if k == 6 {
        Require(requirements)
      } else {
        DimensionSheet(r.id)
      }
      let next = s.design.revise([edit])
      if k == 7 {
        guard next.drawing_review() is { "sheets": Array(sheets), .. } &&
          sheets.last() is Some({ "conflicts": [], .. }) else {
          fail(s.l("Check drawing layout", "请检查图纸布局"))
        }
      }
      s.draft = Some(next)
      s.review_part(
        if k == 6 {
          s.l("End margin", "边距要求")
        } else {
          s.l("Dimensioned sheet", "尺寸图纸")
        },
      )
      s.message(s.l("Preview · apply or cancel", "预览 · 应用或取消"))
    }
    _ => ()
  }
}

///|
fn Review::panel(r : Review, s : Studio, p : Paint) -> Array[Button] raise {
  let list = []
  let w = p.canvas.width
  let h = p.canvas.height
  let x = w - RIGHT + 18
  let y = TOP + 30
  fn l(en : String, zh : String) {
    s.l(en, zh)
  }
  let preview = s.draft is Some(_)
  p.rect(0, 0, w, h, 0xffffff)
  p.rect(0, 0, w, 51, 0x142937)
  p.text(
    18,
    32,
    l("Design review", "设计复核"),
    0xffffff,
    strong=true,
    size=17,
  )
  p.text(LEFT + 12, 31, r.id, 0xDDE8EC, strong=true, limit=w - LEFT - 270)
  control(p, list, w - 216, 10, 94, l("Cancel", "取消"), Cancel)
  control(
    p,
    list,
    w - 114,
    10,
    96,
    l("Apply", "应用"),
    Apply,
    enabled=preview,
    primary=true,
  )
  p.text(
    18,
    79,
    if preview {
      l("Preview  ", "预览  ") + r.summary
    } else {
      l(
        "Drop a revision JSON here to preview it", "拖入修改请求 JSON 预览变更",
      )
    },
    INK,
    limit=w - 350,
  )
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
  s.draw_model(p)
  p.text(
    16,
    y,
    l("BORES", "孔位") + "  " + r.rims.length().to_string(),
    SUB,
    strong=true,
    size=12,
  )
  let capacity = ((h - y - 105) / 32).max(1)
  let start = r.index / capacity * capacity
  for i in start..<(start + capacity).min(r.rims.length()) {
    let m = r.rims[i]
    p.text(
      16,
      y + 32 + (i - start) * 32,
      m.copy_key,
      if i == r.index {
        ACCENT
      } else {
        INK
      },
      strong=i == r.index,
      limit=155,
    )
  }
  if r.rims.get(r.index) is Some(m) {
    control(
      p,
      list,
      16,
      h - 82,
      70,
      "<",
      ReviewAction(1),
      enabled=r.rims.length() > 1,
    )
    control(
      p,
      list,
      96,
      h - 82,
      70,
      ">",
      ReviewAction(2),
      enabled=r.rims.length() > 1,
    )
    p.text(x, y, l("Opening margin", "孔口余量"), INK, strong=true, size=17)
    for
      i, (name, number) in [
        (l("Edge", "边距"), m.edge_mm),
        (l("Web", "净距"), m.web_mm),
      ] {
      p.text(x, y + 34 + 28 * i, name, SUB)
      p.text(
        x + 85,
        y + 34 + 28 * i,
        number.map(n => distance_text(n) + " mm").unwrap_or("—"),
        INK,
        strong=true,
        limit=120,
      )
    }
    p.text(
      x,
      y + 108,
      l("Minimum edge · all bores", "最小边距 · 全部孔"),
      SUB,
    )
    control(p, list, x, y + 121, 40, "−", ReviewAction(3), enabled=!preview)
    control(
      p,
      list,
      x + 166,
      y + 121,
      40,
      "+",
      ReviewAction(4),
      enabled=!preview,
    )
    p.text(x + 54, y + 142, distance_text(r.minimum) + " mm", INK, limit=109)
    control(
      p,
      list,
      x,
      y + 162,
      206,
      l("Step  ", "步长  ") + distance_text(r.step) + " mm",
      ReviewAction(5),
      enabled=!preview,
    )
    control(
      p,
      list,
      x,
      y + 203,
      206,
      l("Preview limit", "预览边距要求"),
      ReviewAction(6),
      enabled=!preview,
    )
  } else {
    p.text(x, y, l("No plain bores", "无直孔"), SUB)
  }
  control(
    p,
    list,
    x,
    y + 262,
    206,
    l("Add dimensioned sheet", "添加尺寸图纸"),
    ReviewAction(7),
    enabled=!preview,
  )
  p.text(
    x,
    y + 334,
    l("Volume  ", "体积  ") +
    distance_text(s.show().parts[s.tree].volume) +
    l(" mm³", " 立方毫米"),
    INK,
    limit=208,
  )
  p.rect(0, h - FOOT, w, FOOT, if s.problem { 0xFAE9DF } else { PAGE })
  p.text(
    16,
    h - 12,
    s.notice,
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
