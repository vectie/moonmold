///|
fn Studio::part_capacity(s : Studio, h : Int32) -> Int32 {
  let occupied = if s.design.timeline.steps.is_empty() { 215 } else { 304 }
  ((h - occupied - TOP - 46) / 35 + 1).max(1)
}

///|
fn Studio::history_list(
  s : Studio,
  p : Paint,
  list : Array[Button],
  h : Int32,
) -> Unit {
  let t = s.design.timeline
  if t.steps.is_empty() {
    return
  }
  let y = TOP + 52 + 35 * s.design.parts.length().max(1).min(s.part_capacity(h))
  let cap = ((h - 178 - y - 35) / 31).max(1)
  let n = t.steps.length()
  let first = s.page.min((n - cap).max(0)).max(0)
  p.text(
    18,
    y + 20,
    s.l("HISTORY", "历史") +
    "   " +
    t.cursor.to_string() +
    "/" +
    n.to_string(),
    SUB,
    size=12,
    strong=true,
    limit=90,
  )
  if n > cap {
    control(
      p,
      list,
      111,
      y,
      30,
      "<",
      Page((first - cap).max(0)),
      enabled=first > 0,
    )
    control(
      p,
      list,
      146,
      y,
      30,
      ">",
      Page(first + cap),
      enabled=first + cap < n,
    )
  }
  for i in first..<(first + cap).min(n) {
    let f = t.steps[i]
    let b = y + 35 + (i - first) * 31
    let active = s.focus == Some(i)
    if active {
      p.rect(10, b, LEFT - 20, 29, WASH, r=5)
    }
    let color = if active {
      ACCENT
    } else if f.enabled && i < t.cursor {
      INK
    } else {
      SUB
    }
    let mark = if i >= t.cursor {
      ">"
    } else if !f.enabled {
      "–"
    } else {
      (i + 1).to_string()
    }
    p.text(18, b + 19, mark, color, limit=24)
    p.text(46, b + 19, f.label, color, strong=active, limit=128)
    list.push({ x: 10, y: b, width: LEFT - 20, height: 29, action: Inspect(i), })
    if i + 1 == t.cursor && t.cursor != n {
      p.rect(14, b + 29, LEFT - 28, 2, ACCENT)
    }
  }
}

///|
fn Studio::inspector(
  s : Studio,
  p : Paint,
  list : Array[Button],
  x : Int32,
  i : Int32,
) -> Unit {
  let t = s.design.timeline
  let f = t.steps[i]
  let y = TOP + 29
  fn l(en : String, zh : String) {
    s.l(en, zh)
  }
  p.text(x, y, f.label, INK, strong=true, size=17, limit=207)
  p.text(x, y + 25, f.part + "  /  " + f.id, SUB, limit=208)
  let keys = if f.op is Build(r) {
    l("Sketch ", "草图 ") + (r.sketch + 1).to_string()
  } else {
    t.supports(i).map(k => k.owners.map(g => g.join("+")).join(", ")).join(", ")
  }
  let children = t.dependents(i).map(j => t.steps[j].label)
  p.text(x, y + 49, l("From   ", "来源   ") + keys, SUB, limit=210)
  p.text(
    x,
    y + 72,
    l("Used by   ", "引用   ") +
    (if children.is_empty() { "–" } else { children.join(", ") }),
    SUB,
    limit=210,
  )
  if s.field is Some(field) {
    let prompt = if field < 0 {
      l("Feature name", "特征名称")
    } else if (
        f.op is Routed({ kind: Sweep | Loft | PolarCut, .. }) && field == 1
      ) ||
      (f.op is Build({ tool: Turn, .. }) && field == 0) ||
      (f.op is Build({ tool: Taper, .. }) && field == 1) {
      l("New angle in degrees", "新角度（度）")
    } else {
      l("New value in mm", "新值（毫米）")
    }
    p.text(x, y + 120, prompt, INK, strong=true)
    p.rect(x, y + 133, 208, 36, WASH, r=6)
    p.text(x + 9, y + 156, s.typed + "|", ACCENT, limit=190)
    control(p, list, x, y + 185, 98, l("Cancel", "取消"), Cancel)
    control(
      p,
      list,
      x + 108,
      y + 185,
      100,
      l("Apply", "应用"),
      Apply,
      primary=true,
      enabled=!s.typed.is_empty(),
    )
    return
  }
  let values = f.op.numbers()
  for k, n in values {
    let width = if values.length() > 1 { 65 } else { 208 }
    let prefix = if values.length() > 1 {
      match f.op {
        Build(r) =>
          if k == 0 {
            "H "
          } else if r.tool == Taper {
            "° "
          } else {
            "W "
          }
        Formed(Fold(_, _, _, _, _, _, _, _, _)) => ["A ", "B ", "W "][k]
        Formed(Beam(_, _, _, _, _, _)) => ["L ", "W ", "H "][k]
        Formed(Bent(_)) => ["L1 ", "W ", "T "][k]
        Mold(_, _) => ["W ", "H ", "T "][k]
        Row(_, _) => ["D ", "P ", "V "][k]
        Routed(r) =>
          if k == 0 {
            if r.kind == Sweep {
              "Tol "
            } else {
              "H "
            }
          } else if r.kind == GridCut {
            "P "
          } else {
            "° "
          }
        _ => ["D ", "U ", "V "][k]
      }
    } else {
      l("Edit    ", "编辑    ")
    }
    control(
      p,
      list,
      x + 71 * k,
      y + 92,
      width,
      prefix + distance_text(n),
      Field(k),
      on=true,
    )
  }
  fn pair(
    row : Int32,
    a : String,
    ac : Action,
    b : String,
    bc : Action,
    ea : Bool,
    eb : Bool,
  ) {
    control(p, list, x, y + 138 + row * 38, 100, a, ac, enabled=ea)
    control(p, list, x + 108, y + 138 + row * 38, 100, b, bc, enabled=eb)
  }
  pair(
    0,
    l("Rename", "重命名"),
    Field(-1),
    l("Copy", "复制"),
    History(1),
    true,
    true,
  )
  pair(
    1,
    l("Earlier", "前移"),
    History(2),
    l("Later", "后移"),
    History(3),
    i > 0,
    i + 1 < t.steps.length(),
  )
  pair(
    2,
    if f.enabled {
      l("Suppress", "抑制")
    } else {
      l("Enable", "启用")
    },
    History(0),
    l("Rebind", "重选支撑"),
    History(7),
    true,
    !f.op.keys().is_empty(),
  )
  pair(
    3,
    l("Before", "回退到之前"),
    History(4),
    l("Through", "回放到此"),
    History(8),
    true,
    true,
  )
  pair(
    4,
    l("Replay all", "回放全部"),
    History(5),
    l("Delete", "删除"),
    History(6),
    t.cursor != t.steps.length(),
    children.is_empty(),
  )
  control(
    p,
    list,
    x,
    y + 340,
    208,
    l("Done", "完成"),
    Choose(s.tree),
    primary=true,
  )
}
