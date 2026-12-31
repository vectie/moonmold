///|
#derive(Eq)
priv enum ParamAction {
  Explore
  NewSize
  NextSize
  SaveSize
  DropSize
  PickRow(Int32)
  Add
  Delete
  EditName
  EditNumber
  Set
  UnitNext
  Method
  Operand(Int32)
  Target(Int32)
  Link
  Preview
  Commit
  Close
}

///|
priv struct ParameterEditor {
  mut scan : Scan?
  mut sizes : Array[Variant]
  mut size : Int32
  mut table : Parameters
  sites : Array[Site]
  mut row : Int32
  mut site : Int32
}

///|
fn ParameterEditor::new(t : Timeline) -> ParameterEditor {
  {
    scan: None,
    table: t.table(),
    sites: t.sites(),
    row: 0,
    site: 0,
    sizes: t.family.unwrap_or([]).copy(),
    size: t.active_size
    .bind(name => t.family.unwrap_or([]).search_by(v => v.name == name))
    .unwrap_or(-1),
  }
}

///|
fn Relation::switch(r : Relation, a : String, b : String) -> Relation {
  match r {
    Fixed(n) => Fixed(n)
    Sum(_, _) => Sum(a, b)
    Difference(_, _) => Difference(a, b)
    Scale(_, _) => Scale(a, b)
    Divide(_, _) => Divide(a, b)
    Shorter(_, _) => Shorter(a, b)
    Longer(_, _) => Longer(a, b)
    Diagonal(_, _) => Diagonal(a, b)
    Rise(_, _) => Rise(a, b)
    Run(_, _) => Run(a, b)
    AtLeast(_, _) => AtLeast(a, b)
    AtMost(_, _) => AtMost(a, b)
    Extent(_, _, _) => r
  }
}

///|
fn Parameters::renamed(
  t : Parameters,
  old : String,
  name : String,
) -> Parameters raise {
  if name == old {
    return t
  }
  guard !name.trim().is_empty() && !t.rows.any(r => r.name == name) else {
    fail("Enter a unique name")
  }
  fn rename(x : String) {
    if x == old {
      name
    } else {
      x
    }
  }
  let rows = t.rows.map(p => {
    let source = if p.source.reads() is [a, b] {
      p.source.switch(rename(a), rename(b))
    } else {
      p.source
    }
    Parameter::{ ..p, name: rename(p.name), source, }
  })
  { rows, bindings: t.bindings.map(b => { ..b, name: rename(b.name), }), }
}

///|
fn ParameterEditor::edit(
  e : ParameterEditor,
  s : Studio,
  op : ParamAction,
) -> Unit raise {
  if op == Close {
    s.cancel()
    return
  }
  if op == Commit {
    guard s.draft is Some(d) && s.field is None else { fail("Preview first") }
    s.accept(d)
    return
  }
  if op == Explore && e.scan is Some(active) && active.direction < 2 {
    e.scan = None
    s.message("")
    return
  }
  e.scan = None
  s.draft = None
  s.drawing = None
  s.message("")
  let t = e.table
  if op == Set {
    guard t.rows.get(e.row) is Some(p) && s.field is Some(k) else {
      fail("Select a field")
    }
    if k == -2 {
      let name = s.typed.trim().to_owned()
      let item = if e.sizes.get(e.size.max(0)) is Some(base) &&
        base.settings is Some(_) {
        { ..base.updated(t), name, }
      } else {
        t.capture(name)
      }
      check_family(e.sizes + [item], t)
      e.size = e.sizes.length()
      e.sizes.push(item)
    } else if k < 0 {
      let name = s.typed.trim().to_owned()
      e.table = t.renamed(p.name, name)
      e.sizes = e.sizes.map(v => {
        ..v,
        settings: v.settings.map(opts => {
          opts.map(opt => {
            match opt {
              EnableAt(id, key, input, n) if input == p.name =>
                EnableAt(id, key, name, n)
              _ => opt
            }
          })
        }),
        inputs: v.inputs.map(input => {
          if input.name == p.name {
            { ..input, name, }
          } else {
            input
          }
        }),
      })
    } else {
      let value = @string.parse_double(s.typed)
      guard value.is_finite() else { fail("Enter a finite number") }
      e.table = t.assign({ ..p, source: Fixed(value), })
    }
  }
  s.field = None
  s.typed = ""
  match op {
    NewSize => s.field = Some(-2)
    NextSize => {
      guard !e.sizes.is_empty() else { fail("Create a size first") }
      let next = (e.size + 1) % e.sizes.length()
      e.table = e.sizes[next].apply(t)
      e.size = next
      e.edit(s, Preview)
    }
    SaveSize => {
      guard e.sizes.get(e.size) is Some(v) else { fail("Select a size") }
      e.sizes[e.size] = if v.settings is Some(_) {
        v.updated(t)
      } else {
        t.capture(v.name)
      }
    }
    DropSize => {
      guard e.sizes.get(e.size) is Some(_) else { fail("Select a size") }
      ignore(e.sizes.remove(e.size))
      e.size = -1
    }
    Set | Close | Commit => ()
    Preview | Explore => {
      let base = if e.sizes.get(e.size) is Some(size) {
        size.configure(s.design.timeline, inputs=t)
      } else {
        { ..s.design.timeline, active_size: None, }
      }
      let d = rebuild(
        {
          ..base,
          parameters: Some(t),
          family: if e.sizes.is_empty() {
            None
          } else {
            Some(e.sizes.copy())
          },
        },
        Some(s.design),
      )
      s.draft = Some(d)
      if op == Explore {
        guard t.rows.get(e.row) is Some(row) && row.source is Fixed(x) else {
          fail("Choose an input")
        }
        e.scan = Some({
          d,
          name: row.name,
          start: x,
          pass: [x, x],
          reject: [None, None],
          reason: ["", ""],
          direction: 0,
          step: 0,
        })
      }
      let count = d.timeline
        .sites()
        .filter(v => {
          e.sites.any(a => a.target == v.target && a.value != v.value)
        })
        .length()
      let reused = d.lowered.values().filter(a => a.reused).count()
      s.message(
        d.review_notice(s.zh) +
        (if e.sizes.get(e.size) is Some(size) {
          if size.inputs.any(p => !t.rows.contains(p)) {
            s.l(
              "   Temporary inputs · Update to save size", "   临时输入 · 点更新规格写回",
            )
          } else {
            s.l("   Size rules applied", "   已重算规格规则")
          }
        } else {
          ""
        }) +
        s.l("   Changed dimensions  ", "   已更新尺寸  ") +
        count.to_string() +
        s.l("    Reused features  ", "    已复用特征  ") +
        reused.to_string() +
        "/" +
        d.lowered.length().to_string(),
      )
    }
    Add => {
      let mut n = t.rows.length() + 1
      while t.rows.any(p => p.name == "P" + n.to_string()) {
        n += 1
      }
      e.row = t.rows.length()
      e.table = t.assign({
        name: "P" + n.to_string(),
        unit: Millimetres,
        source: Fixed(e.sites.get(e.site).map(v => v.value).unwrap_or(1)),
      })
    }
    PickRow(i) => {
      e.row = i
      let name = t.rows[i].name
      if e.sites.search_by(v => {
          t.bindings.any(b => b.target == v.target && b.name == name)
        })
        is Some(j) {
        e.site = j
      }
    }
    Target(k) =>
      if !e.sites.is_empty() {
        e.site = (e.site + k + e.sites.length()) % e.sites.length()
      }
    _ => {
      guard t.rows.get(e.row) is Some(p) else { fail("Select a parameter") }
      match op {
        EditName => s.field = Some(-1)
        EditNumber => s.field = Some(0)
        Delete => {
          guard !t.bindings.any(b => b.name == p.name) &&
            !t.rows.any(r => r.source.reads().contains(p.name)) else {
            fail(s.l("Unlink uses first", "请先解除引用"))
          }
          e.table = { ..t, rows: t.rows.filter(r => r.name != p.name), }
          e.row = (e.row - 1).max(0)
        }
        UnitNext => {
          let unit : Measure = match p.unit {
            Millimetres => Degrees
            Degrees => Scalar
            Scalar => Millimetres
          }
          e.table = t.assign({ ..p, unit, })
        }
        Method => {
          let a = t.rows[0].name
          let b = t.rows[(t.rows.length() - 1).min(1)].name
          let source : Relation = match p.source {
            Fixed(_) => Sum(a, b)
            Sum(x, y) => Difference(x, y)
            Difference(x, y) => Scale(x, y)
            Scale(x, y) => Divide(x, y)
            Divide(x, y) => Shorter(x, y)
            Shorter(x, y) => Longer(x, y)
            Longer(x, y) => Diagonal(x, y)
            Diagonal(x, y) => Rise(x, y)
            Rise(x, y) => Run(x, y)
            Run(x, y) => AtLeast(x, y)
            AtLeast(x, y) => AtMost(x, y)
            AtMost(_, _) => {
              guard s.design.parts.get(s.tree) is Some(part) else {
                e.table = t.assign({ ..p, source: Fixed(1), })
                return
              }
              Extent(part.id, 0, span_mm(part.body, 0))
            }
            Extent(id, k, _) if k < 2 =>
              Extent(id, k + 1, span_mm(s.design.body(id), k + 1))
            Extent(_, _, _) => Fixed(t.values()[p.name] catch { _ => 1.0 })
          }
          e.table = t.assign({ ..p, source, })
        }
        Operand(k) => {
          let pair = p.source.reads()
          guard pair.length() == 2 &&
            t.rows.search_by(r => r.name == pair[k]) is Some(index) else {
            fail("Missing input")
          }
          pair[k] = t.rows[(index + 1) % t.rows.length()].name
          e.table = t.assign({ ..p, source: p.source.switch(pair[0], pair[1]), })
        }
        Link => {
          guard e.sites.get(e.site) is Some(v) else { fail("No dimensions") }
          let linked = t.bindings.any(b => {
            b.name == p.name && b.target == v.target
          })
          guard linked || v.unit == p.unit else {
            fail(s.l("Match units first", "请先匹配单位"))
          }
          e.table = t.bind(v.target, if linked { None } else { Some(p.name) })
        }
        _ => ()
      }
    }
  }
}

///|
fn Measure::symbol(unit : Measure) -> String {
  match unit {
    Millimetres => "mm"
    Degrees => "°"
    Scalar => "×"
  }
}

///|
fn param_button(
  p : Paint,
  list : Array[Button],
  a : Int32,
  y : Int32,
  width : Int32,
  text : String,
  op : ParamAction,
  enabled~ : Bool = true,
  on~ : Bool = false,
  primary~ : Bool = false,
) -> Unit {
  control(p, list, a, y, width, text, Param(op), enabled~, on~, primary~)
}

///|
fn ParameterEditor::panel(
  e : ParameterEditor,
  s : Studio,
  p : Paint,
) -> Array[Button] raise {
  let list = []
  let w = p.canvas.width
  let h = p.canvas.height
  let x = w - RIGHT + 18
  let t = e.table
  let values = t.values() catch { _ => Map([]) }
  fn l(en : String, zh : String) {
    s.l(en, zh)
  }
  p.rect(0, 0, w, h, 0xffffff)
  if !s.show().parts.is_empty() {
    s.draw_model(p)
  }
  p.rect(0, 0, w, 51, 0x142937)
  p.text(
    18,
    32,
    l("Project parameters", "项目参数"),
    0xffffff,
    size=17,
    strong=true,
  )
  param_button(p, list, w - 318, 10, 94, l("Cancel", "取消"), Close)
  param_button(
    p,
    list,
    184,
    10,
    86,
    l("+ Size", "＋ 规格"),
    NewSize,
    enabled=!t.rows.is_empty(),
  )
  param_button(
    p,
    list,
    278,
    10,
    120,
    e.sizes
    .get(e.size)
    .map(v => v.name + "  >")
    .unwrap_or(l("Next size", "切换规格")),
    NextSize,
    enabled=!e.sizes.is_empty(),
  )
  param_button(
    p,
    list,
    406,
    10,
    82,
    l("Update", "更新规格"),
    SaveSize,
    enabled=e.size >= 0,
  )
  param_button(
    p,
    list,
    496,
    10,
    74,
    l("Remove", "移除规格"),
    DropSize,
    enabled=e.size >= 0,
  )
  param_button(
    p,
    list,
    w - 216,
    10,
    94,
    l("Preview", "预览"),
    Preview,
    enabled=s.field is None,
  )
  param_button(
    p,
    list,
    w - 114,
    10,
    96,
    l("Apply", "应用"),
    Commit,
    enabled=s.draft is Some(_),
    primary=true,
  )
  param_button(p, list, 14, 59, 160, l("+  Parameter", "＋ 新增参数"), Add)
  let cap = ((h - 186) / 36).max(1)
  let first = e.row / cap * cap
  for i in first..<(first + cap).min(t.rows.length()) {
    let r = t.rows[i]
    let value = values.get(r.name).map(distance_text).unwrap_or("?")
    param_button(
      p,
      list,
      14,
      104 + (i - first) * 36,
      160,
      r.name + "   " + value + " " + r.unit.symbol(),
      PickRow(i),
      on=i == e.row,
    )
  }
  if t.rows.length() > cap {
    param_button(
      p,
      list,
      14,
      h - 78,
      76,
      "<",
      PickRow((first - 1).max(0)),
      enabled=first > 0,
    )
    param_button(
      p,
      list,
      98,
      h - 78,
      76,
      ">",
      PickRow(first + cap),
      enabled=first + cap < t.rows.length(),
    )
  }
  if t.rows.get(e.row) is Some(r) {
    let affected = t.downstream(r.name)
    let uses = affected.filter(n => n != r.name)
    for b in t.bindings {
      if affected.contains(b.name) &&
        e.sites.search_by(v => v.target == b.target) is Some(j) {
        uses.push(e.sites[j].label)
      }
    }
    p.text(
      LEFT + 12,
      79,
      l("Used by    ", "用于    ") +
      (if uses.is_empty() { "–" } else { uses.join(", ") }),
      SUB,
      limit=w - LEFT - RIGHT - 24,
    )
    p.text(x, 80, l("Definition", "定义"), INK, strong=true, size=14)
    param_button(p, list, x, 100, 135, r.name, EditName, on=s.field == Some(-1))
    param_button(p, list, x + 143, 100, 65, r.unit.symbol(), UnitNext)
    let mode = match r.source {
      Fixed(_) => l("Value", "数值")
      Sum(_, _) => l("Add   +", "相加   +")
      Difference(_, _) => l("Subtract   −", "相减   −")
      Scale(_, _) => l("Scale   ×", "缩放   ×")
      Divide(_, _) => l("Divide   ÷", "相除   ÷")
      Shorter(_, _) => l("Minimum", "最小值")
      Longer(_, _) => l("Maximum", "最大值")
      Diagonal(_, _) => l("Hypotenuse", "斜边长")
      Rise(_, _) => l("Length × sin", "长度 × 正弦")
      Run(_, _) => l("Length × cos", "长度 × 余弦")
      AtLeast(_, _) => l("Require A ≥ B", "要求 A ≥ B")
      AtMost(_, _) => l("Require A ≤ B", "要求 A ≤ B")
      Extent(id, k, _) =>
        id + " · " + ["X", "Y", "Z"][k] + l(" span", " 跨度")
    }
    param_button(p, list, x, 140, 208, mode, Method)
    if r.source.reads() is [a, b] {
      param_button(p, list, x, 180, 100, a, Operand(0))
      param_button(p, list, x + 108, 180, 100, b, Operand(1))
    } else {
      param_button(
        p,
        list,
        x,
        180,
        208,
        l("Edit    ", "编辑    ") +
        values.get(r.name).map(n => n.to_string()).unwrap_or("?"),
        EditNumber,
        on=s.field == Some(0),
      )
    }
    if s.field is Some(k) {
      p.text(
        x,
        245,
        if k == -2 {
          l("Size name", "规格名")
        } else if k < 0 {
          l("New name", "新名称")
        } else {
          l("New value", "新值")
        },
        SUB,
      )
      p.rect(x, 256, 208, 34, WASH, r=6)
      p.text(x + 8, 278, s.typed + "|", ACCENT, limit=190)
      param_button(
        p,
        list,
        x,
        304,
        208,
        l("Set", "确认"),
        Set,
        enabled=!s.typed.is_empty(),
        primary=true,
      )
    } else {
      p.text(x, 251, l("Dimension", "关联尺寸"), INK, strong=true)
      if e.sites.get(e.site) is Some(v) {
        param_button(p, list, x + 126, 231, 37, "<", Target(-1))
        param_button(p, list, x + 171, 231, 37, ">", Target(1))
        p.text(x, 288, v.label, INK, limit=208)
        let owner = t.bindings
          .search_by(b => b.target == v.target)
          .map(i => t.bindings[i].name)
        p.text(
          x,
          313,
          distance_text(owner.bind(name => values.get(name)).unwrap_or(v.value)) +
          " " +
          v.unit.symbol() +
          "    /    " +
          owner.unwrap_or("–"),
          SUB,
          limit=208,
        )
        param_button(
          p,
          list,
          x,
          330,
          208,
          if owner == Some(r.name) {
            l("Unlink", "解除关联")
          } else if owner is Some(_) {
            l("Replace link", "替换关联")
          } else {
            l("Link", "关联")
          },
          Link,
        )
      } else {
        p.text(x, 285, l("Add a dimension first", "请先添加尺寸"), SUB)
      }
      if r.source is Fixed(_) {
        let active = e.scan is Some(scan) && scan.direction < 2
        param_button(
          p,
          list,
          x,
          378,
          208,
          if active {
            l("Stop scan", "停止扫描")
          } else {
            l("Explore range", "探查范围")
          },
          Explore,
        )
        if e.scan is Some(scan) {
          scan.paint(p, s, x)
        }
      }
      param_button(
        p,
        list,
        x,
        h - 84,
        208,
        l("Delete parameter", "删除参数"),
        Delete,
      )
    }
  } else {
    p.text(x, 126, l("Add a parameter to start", "新增参数以开始"), SUB)
  }
  p.rect(0, h - FOOT, w, FOOT, PAGE)
  p.text(
    16,
    h - 12,
    if s.notice.is_empty() && e.size >= 0 {
      l(
        "Preview recalculates size rules. Update saves inputs to this size.", "预览会重算规格规则。点更新规格才会写回本行输入。",
      )
    } else if s.notice.is_empty() {
      l(
        "Select a name or value to edit. Preview before applying.", "点选名称或数值进行编辑，预览后应用。",
      )
    } else {
      s.notice
    },
    if s.problem {
      0xA54223
    } else {
      INK
    },
    limit=w - 32,
  )
  list
}
