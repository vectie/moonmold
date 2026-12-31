///|
fn Board::paint(
  b : Board,
  a : Station,
  s : Studio,
  p : Paint,
  buttons : Array[Button],
) -> Unit raise {
  let w = p.canvas.width
  let h = p.canvas.height
  let x = w - RIGHT + 18
  let leaf = b.leaves[b.page]
  let book = b.book(s.design, true)
  fn l(en : String, zh : String) {
    s.l(en, zh)
  }
  fn button(u : Int32, y : Int32, size : Int32, title : String, id : Int32) {
    control(
      p,
      buttons,
      u,
      y,
      size,
      title,
      CommandAction(id),
      on=(id == 4 && b.picking) ||
        (id >= 20 && id == (if b.tool > 9 { 22 + b.tool } else { 20 + b.tool })),
      primary=id == 2,
    )
  }
  button(
    13,
    59,
    162,
    l("Sheet ", "图纸 ") +
    (b.page + 1).to_string() +
    " / " +
    b.leaves.length().to_string() +
    "     > ",
    5,
  )
  button(LEFT + 6, 59, 120, l("Assembly +", "新增装配图"), 6)
  button(LEFT + 131, 59, 140, l("Picked part +", "新增选中零件图"), 7)
  button(LEFT + 276, 59, 128, l("Remove sheet", "移除图纸"), 8)
  button(
    x,
    59,
    210,
    l("Issue revision ", "发布修订 ") + book.revision.to_string(),
    2,
  )
  p.rect(0, TOP - 1, w, 1, RULE)
  let mut status = if b.picking {
    l(
      "Pick datums in order. Return to sheet to place a label.", "依次选择基准，返回图纸放置标注。",
    )
  } else if b.tool == 0 {
    l(
      "Drag a view or label. Select a view before annotating.", "拖动视图或标注。标注前先选择视图。",
    )
  } else {
    l("Click the sheet to place.", "单击图纸放置。")
  }
  if b.picking {
    s.draw_model(p)
    for
      i, t in [
        l("Iso", "轴测"),
        l("Top", "俯视"),
        l("Front", "前视"),
        l("Right", "右视"),
      ] {
      control(p, buttons, LEFT + 9 + 78 * i, TOP + 9, 73, t, View(i))
    }
  } else {
    p.rect(LEFT, TOP, s.width, s.height, 0xdde6ea)
    let (ox, oy, k) = b.fit(s)
    fn xx(u : Double) {
      LEFT + (ox + k * u.max(-25).min(445)).to_int()
    }
    fn yy(y : Double) {
      TOP + (oy + k * y.max(-10).min(307)).to_int()
    }
    p.rect(xx(0), yy(0), xx(420) - xx(0), yy(297) - yy(0), 0xffffff)
    try {
      if b.layout is None {
        b.layout = Some(
          leaf.layout(
            s.design,
            b.page + 1,
            b.leaves.length(),
            book.revision,
            cache=b.cache,
          ),
        )
      }
      let sheet = b.layout.unwrap()
      if !sheet.conflicts.is_empty() {
        status = l("Resolve before issue   ", "发布前请处理   ") +
          sheet.conflicts.join("   ")
      }
      if sheet.areas.get(b.focus) is Some(box) {
        p.rect(
          xx(box.x) - 2,
          yy(box.y) - 2,
          xx(box.right) - xx(box.x) + 5,
          yy(box.bottom) - yy(box.y) + 5,
          WASH,
        )
      }
      sheet.paper.visit(
        (q, r, hidden) => {
          p.line(
            xx(q.x),
            yy(q.y),
            xx(r.x),
            yy(r.y),
            if hidden {
              0xb5c4cc
            } else {
              INK
            },
          )
        },
        (u, y, text, size) => {
          p.text(
            xx(u),
            yy(y),
            text,
            INK,
            size=(size * k).to_int().max(7),
            limit=(xx(420) - xx(u)).max(0),
          )
        },
      )
    } catch {
      err =>
        status = l("Repair or remove selection   ", "修复或移除选择   ") +
          err.to_string()
    }
  }
  p.text(17, TOP + 27, l("Place", "放置"), SUB, strong=true)
  for
    i, t in [
      l("Select / move", "选择 / 移动"),
      l("View", "视图"),
      l("Horizontal", "水平尺寸"),
      l("Vertical", "垂直尺寸"),
      l("Center mark", "中心标记"),
      l("Callout", "引线标注"),
      l("Note", "注释"),
      l("Balloon", "零件序号"),
      l("Parts list", "零件清单"),
      l("Section · 0–1", "剖视 · 0–1"),
      l("Detail ×2", "局部放大 ×2"),
      l("Tolerance · mm", "形位公差 · mm"),
    ] {
    button(13, TOP + 40 + i * 34, 162, t, if i > 9 { 22 + i } else { 20 + i })
  }
  let y = TOP + 12
  button(
    x,
    y,
    210,
    if b.picking {
      l("Back to sheet", "返回图纸")
    } else {
      l("Pick on model", "拾取模型基准")
    },
    4,
  )
  button(
    x,
    y + 35,
    210,
    l("Clear picks   ", "清除选择   ") + a.picks.length().to_string(),
    3,
  )
  button(
    x,
    y + 78,
    210,
    l("View ", "视图 ") +
    (b.target + 1).to_string() +
    "     " +
    l("Item ", "项目 ") +
    (b.focus + 1).to_string() +
    "   >",
    12,
  )
  button(x, y + 113, 102, l("Half scale", "比例减半"), 10)
  button(x + 108, y + 113, 102, l("Double", "比例加倍"), 11)
  button(
    x,
    y + 148,
    210,
    l("New view   ", "新视图   ") +
    [
      l("Top", "俯视"),
      l("Front", "前视"),
      l("Right", "右视"),
      l("Iso", "轴测"),
    ][a.choices[0]],
    13,
  )
  for i, title in [l("Label", "标注文字"), l("Title", "标题")] {
    let editing = s.field == Some(-3 - i)
    let t = if editing {
      s.typed + "|"
    } else if i == 0 {
      b.text
    } else {
      leaf.title
    }
    let at = y + 190 + i * 42
    button(x, at, 80, if editing { l("Done", "完成") } else { title }, 30 + i)
    p.text(x + 88, at + 20, t, INK, limit=125)
  }
  button(x, y + 276, 210, l("Remove item", "删除项目"), 9)
  button(x, h - 83, 210, l("Apply sheets", "应用图纸"), 1)
  p.rect(0, h - FOOT, w, FOOT, if s.problem { 0xFAE9DF } else { 0xE3ECF1 })
  p.text(
    18,
    h - 12,
    if s.notice.is_empty() {
      status
    } else {
      s.notice
    },
    INK,
    limit=w - 32,
  )
  flush(p.ctx)
}
