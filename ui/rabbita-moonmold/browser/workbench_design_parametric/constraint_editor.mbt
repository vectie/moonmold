///|
fn Editor::key(self : Editor, suffix : String) -> String {
  self.tree.steps[self.active].id.to_string() + "." + suffix
}

///|
fn Editor::bind(self : Editor, key : String, field : V) -> Unit {
  if exists(field) && driven(self.tree, key) {
    self.bound[key] = field
    set(field, "readOnly", v(true))
    set(field, "title", v(l("Driven by Constraints", "由约束驱动")))
  }
}

///|
fn rule_summary(
  t : Tree,
  r : Rule,
  rows~ : Array[Dimension] = dimensions(t),
) -> String {
  fn label(k : String) -> String {
    label_for(rows, k)
  }
  fn mm(k : String) -> Double {
    for row in rows {
      if row.key == k {
        return row.value
      }
    }
    0
  }
  match r {
    Reference(k, id, key, m, b) =>
      label(k) +
      " ← " +
      id +
      " · " +
      key +
      (if geometric_key(key) { "" } else { " × " + m.to_string() }) +
      (if b == 0 {
        ""
      } else if b < 0 {
        " − " + (-b).to_string()
      } else {
        " + " + b.to_string()
      }) +
      " → " +
      snap(mm(k)).to_string() +
      " mm"
    Input(n, x) => n + " = " + x.to_string() + " mm"
    Lock(k, x) =>
      label(k) + l(" locked at ", " 锁定 ") + x.to_string() + " mm"
    Link(k, s, m, b) =>
      label(k) +
      " = " +
      label(s) +
      " × " +
      m.to_string() +
      (if b == 0 {
        ""
      } else if b < 0 {
        " − " + (-b).to_string()
      } else {
        " + " + b.to_string()
      }) +
      " → " +
      mm(k).to_string() +
      " mm"
    Align(id, axis, other, delta) => {
      let ref_name = if other == 0 {
        l("face centre", "面中心")
      } else {
        l("sketch ", "草图 ") + other.to_string()
      }
      l("Sketch ", "草图 ") +
      id.to_string() +
      " · " +
      axis.to_upper() +
      l(" from ", " 相对 ") +
      ref_name +
      " · " +
      delta.to_string() +
      " mm"
    }
    Range(k, lo, hi, want) => {
      let x = mm(k)
      label(k) +
      " " +
      x.to_string() +
      " mm · " +
      lo.to_string() +
      "–" +
      hi.to_string() +
      l(" · preferred ", " · 偏好 ") +
      want.to_string() +
      " · Δ " +
      snap(x - want).to_string() +
      " mm"
    }
    Fit(id, w, d, h, gap) => {
      let wall = mm(id.to_string() + ".wall")
      let cavity : Stock = Box(
        snap(mm("width") - 2 * wall),
        snap(mm("depth") - 2 * wall),
        snap(mm("height") - wall),
      )
      l("Item ", "物品 ") +
      dims(Box(w, d, h)) +
      l(" mm · per side ", " mm · 单侧间隙 ") +
      gap.to_string() +
      l(" mm · flush top", " mm · 顶面齐平") +
      "\n" +
      l("Cavity ", "内腔 ") +
      dims(cavity) +
      l(" mm · outer ", " mm · 外部 ") +
      dims(t.base) +
      " mm"
    }
  }
}

///|
fn Editor::clear_solution(self : Editor) -> Unit {
  if self.active == -2 {
    set(
      self.hint,
      "textContent",
      v(
        l(
          "Unresolved · check the dimensions.", "约束未满足，请检查尺寸。",
        ),
      ),
    )
  }
  for
    node in @host.entries(
      call(self.form, "querySelectorAll", [v(".ft-result")]),
    ) {
    set(node, "textContent", v(""))
  }
}

///|
fn Editor::show_solution(self : Editor) -> Unit {
  let t = self.tree
  if self.active != -2 && self.bound.is_empty() {
    return
  }
  let rows = dimensions(t)
  for d in rows {
    if self.bound.get(d.key) is Some(node) {
      set(node, "value", v(d.value))
    }
  }
  if self.active != -2 {
    return
  }
  set(
    self.hint,
    "textContent",
    v(
      l(
        "Change a driving dimension to update the part.", "调整驱动尺寸，零件会同步更新。",
      ),
    ),
  )
  let mut driver_count = 0
  for r in t.rules {
    driver_count += drivers(r).length()
  }
  if self.context is Some(c) {
    driver_count += dimensions(c.members[c.index].tree).length()
  }
  let free = rows.length() - driver_count
  let mut inputs = 0
  for r in t.rules {
    match r {
      Fit(_, _, _, _, _) => inputs += 4
      Input(_, _) => inputs += 1
      _ => ()
    }
  }
  let counts = (free + inputs).to_string() +
    l(" independent · ", " 个独立尺寸 · ") +
    driver_count.to_string() +
    l(" driven", " 个从动尺寸")
  set(
    call(self.form, "querySelector", [v(".ft-count")]),
    "textContent",
    v(counts),
  )
  for i, r in t.rules {
    if r is Fit(_, _, _, _, _) {
      set(
        self.hint,
        "textContent",
        v(l("Outer ", "外部 ") + dims(t.base) + " mm"),
      )
    }
    set(
      call(self.form, "querySelector", [v(".ft-result-" + i.to_string())]),
      "textContent",
      v(rule_summary(t, r, rows~)),
    )
  }
}

///|
fn constraint_fields(e : Editor) -> () -> Unit {
  let t = e.tree
  let rules = t.rules
  let p = e.form
  let rows = dimensions(t)
  let sketches = t.steps
    .filter(f => f.enabled && sketch(f.operation) is Some(_))
    .map(f => (f.id.to_string(), f.id.to_string() + " · " + name(f.operation)))
  let choices = rows.map(d => (d.key, d.label))
  let targets = match e.context {
    Some(c) => choices.filter(row => !c.shared(row.0))
    None => choices
  }
  let sources = choices.copy()
  let option_indices : Map[Int32, Int32] = Map([])
  for i, rule in rules {
    if rule is Input(n, _) {
      option_indices[i] = sources.length()
      sources.push(("$" + n, n))
    }
  }
  el(p, "h2", l("Constraints · mm", "约束 · mm"), "") |> ignore
  if e.brief != "" {
    el(p, "p", e.brief, "ai-request") |> ignore
    el(
      p,
      "small",
      l(
        "Verify every inferred size, especially the clearance.", "请核对推断的尺寸，尤其是单侧间隙。",
      ),
      "",
    )
    |> ignore
  }
  el(p, "small", "", "ft-count ft-result") |> ignore
  if e.context is Some(_) {
    el(
      p,
      "p",
      l(
        "Shared dimensions come from Assembly. Drive a local dimension from another part with Part reference.",
        "共享尺寸来自装配。选择“零件引用”可用另一零件驱动局部尺寸。",
      ),
      "",
    )
    |> ignore
  } else if rules.is_empty() {
    el(
      p,
      "p",
      l(
        "Link dimensions, lock a value or specify a required range.", "可关联尺寸、锁定数值或设置必须满足的范围。",
      ),
      "",
    )
    |> ignore
  }
  let readers : Array[() -> Rule] = []
  fn choose(
    block : V,
    title : String,
    k : String,
    options : Array[(String, String)],
  ) -> V {
    let list = options.copy()
    if !list.any(item => item.0 == k) {
      list.push((k, l("Missing · ", "已缺失 · ") + k))
    }
    choice(block, title, list, k)
  }
  for i, rule in rules {
    let block = el(p, "div", "", "ft-rule")
    if e.context is Some(_) {
      set(
        block,
        "onfocusin",
        v(fn() {
          e.focus_rule = i
          e.focus_reference()
          e.paint()
        }),
      )
    }
    let bar = el(block, "div", "", "ft-rule-top")
    let title = match rule {
      Reference(_, _, _, _, _) => l("Part reference", "零件引用")
      Lock(_, _) => l("Lock", "锁定")
      Input(_, _) => l("Variable", "变量")
      Link(_, _, _, _) => l("Link", "关联")
      Align(_, _, _, _) => l("Align sketch", "草图对齐")
      Range(_, _, _, _) => l("Required range", "硬性范围")
      Fit(_, _, _, _, _) => l("Fit an item", "容纳物品")
    }
    el(bar, "strong", title, "") |> ignore
    let remove = button(bar, l("Remove", "移除"), fn() {
      ignore(rules.remove(i))
      e.render()
    })
    set(
      remove,
      "ariaLabel",
      v(l("Remove ", "移除") + title + " " + (i + 1).to_string()),
    )
    fn target(k : String) -> V {
      choose(
        block,
        l("Dimension", "尺寸"),
        k,
        if rule is Range(_, _, _, _) {
          choices
        } else {
          targets
        },
      )
    }
    fn pair() -> V {
      el(block, "div", "", "ft-pair")
    }
    let read : () -> Rule = match rule {
      Reference(k, id, key, m, offset) => {
        let a = target(k)
        let parts = []
        let refs = []
        if e.context is Some(c) {
          for j, src in c.trees {
            if j == c.index {
              continue
            }
            parts.push((c.id(j), c.names[j] + " · " + c.id(j)))
            if c.id(j) == id {
              let entries = available_datums(c.members[j], src, t, k)
              for d in entries {
                refs.push(
                  (d.key, d.label + " · " + snap(d.value).to_string() + " mm"),
                )
              }
            }
          }
        }
        let b = choose(block, l("Source part", "来源零件"), id, parts)
        let d = choose(
          block,
          l("Source dimension or datum", "来源尺寸或基准"),
          key,
          refs,
        )
        let group = pair()
        let factor = field(group, l("Ratio", "比例"), m)
        let projected = geometric_key(key)
        set(factor, "readOnly", v(projected))
        if projected {
          set(factor, "value", v(1))
          el(
            block,
            "small",
            l(
              "Offset from the projected datum in the positive world direction.",
              "偏移量沿世界坐标轴正方向从投影基准计算。",
            ),
            "",
          )
          |> ignore
        }
        let distance = field(group, l("Offset · mm", "偏移 · mm"), offset)
        fn() {
          Reference(
            value(a),
            value(b),
            value(d),
            if geometric_key(value(d)) {
              1
            } else {
              num(factor)
            },
            num(distance),
          )
        }
      }
      Input(n, x) => {
        let a = dom("field", [
          block,
          v(l("Variable name", "变量名")),
          v(n),
          v("text"),
        ])
        set(a, "required", v(true))
        set(a, "maxLength", v(48))
        let b = field(block, l("Value", "数值"), x)
        // Keep variable references attached while the name is being typed.
        let option_index = option_indices[i]
        set(
          a,
          "oninput",
          v(fn() {
            let next = "$" + value(a)
            for
              select in @host.entries(
                call(p, "querySelectorAll", [v(".ft-source")]),
              ) {
              let option = @host.lookup(
                prop(select, "options"),
                v(option_index),
              )
              set(option, "value", v(next))
              set(option, "textContent", v(value(a)))
            }
          }),
        )
        fn() { Input(value(a), num(b)) }
      }
      Lock(k, x) => {
        let a = target(k)
        let b = field(block, l("Locked value", "锁定值"), x)
        fn() { Lock(value(a), num(b)) }
      }
      Link(k, source, m, offset) => {
        let a = target(k)
        let b = choose(block, l("Driven by", "驱动来源"), source, sources)
        set(b, "className", v("ft-source"))
        let group = pair()
        let c = field(group, l("Ratio", "比例"), m)
        let d = field(group, l("Offset · mm", "偏移 · mm"), offset)
        fn() { Link(value(a), value(b), num(c), num(d)) }
      }
      Align(id, axis, other, delta) => {
        let a = choose(block, l("Sketch", "草图"), id.to_string(), sketches)
        let refs = sketches.copy()
        refs.insert(0, ("0", l("Face centre", "面中心")))
        let b = choose(block, l("Reference", "参照"), other.to_string(), refs)
        let group = pair()
        let c = choice(
          group,
          l("Face axis", "平面轴向"),
          [("u", "U"), ("v", "V")],
          axis,
        )
        let d = field(group, l("Offset · mm", "偏移 · mm"), delta)
        fn() {
          Align(
            @host.number(prop(a, "value")).to_int(),
            value(c),
            @host.number(prop(b, "value")).to_int(),
            num(d),
          )
        }
      }
      Range(k, lo, hi, preferred) => {
        let a = target(k)
        let group = pair()
        let b = field(group, l("Minimum", "最小值"), lo)
        let c = field(group, l("Maximum", "最大值"), hi)
        let d = field(block, l("Preferred", "偏好值"), preferred)
        if e.context is None && !driven(t, k) {
          e.comparison(block, i)
        }
        fn() { Range(value(a), num(b), num(c), num(d)) }
      }
      Fit(id, w, d, h, g) => {
        let group = pair()
        let a = field(group, l("Item width", "物品宽度"), w)
        let b = field(group, l("Item depth", "物品深度"), d)
        let c = field(group, l("Item height", "物品高度"), h)
        let gap = field(group, l("Gap per side", "单侧间隙"), g)
        let index = t.steps.search_by(f => f.id == id)
        let wall = field(
          block,
          l("Wall and floor", "壁厚与底厚"),
          if index is Some(idx) && t.steps[idx].operation is Shell(x) {
            x
          } else {
            0
          },
        )
        e.bind(id.to_string() + ".wall", wall)
        fn() {
          if index is Some(idx) && t.steps[idx].operation is Shell(_) {
            t.steps[idx] = { ..t.steps[idx], operation: Shell(num(wall)), }
          }
          Fit(id, num(a), num(b), num(c), num(gap))
        }
      }
    }
    readers.push(read)
    el(block, "output", "", "ft-result ft-result-" + i.to_string()) |> ignore
  }
  let options = [
    ("link", l("Link dimensions", "关联尺寸")),
    ("input", l("Named variable", "命名变量")),
    ("lock", l("Lock dimension", "锁定尺寸")),
    ("range", l("Required range", "硬性范围")),
  ]
  if e.context is Some(_) && !targets.is_empty() {
    options.push(("reference", l("Part reference", "零件引用")))
  }
  if targets.is_empty() {
    options.clear()
    options.append([
      ("range", l("Required range", "硬性范围")),
      ("input", l("Named variable", "命名变量")),
    ])
  }
  if !sketches.is_empty() && !targets.is_empty() {
    options.push(("align", l("Align sketch", "草图对齐")))
  }
  if e.context is None &&
    t.base is Box(_, _, _) &&
    !rules.any(r => r is Fit(_, _, _, _, _)) {
    options.push(("fit", l("Fit an item", "容纳物品")))
  }
  let add = el(p, "div", "", "ft-new-rule")
  let kind = choice(add, l("New constraint", "新约束"), options, "link")
  set(kind, "className", v("ft-kind"))
  let plus = button(add, l("Add", "添加"), fn() {
    let current = dimensions(e.tree)
    let row = if e.context is Some(c) &&
      current.search_by(d => !c.shared(d.key)) is Some(j) {
      current[j]
    } else {
      current[0]
    }
    let mut n = rules.length() + 1
    while rules.any(r => r is Input(name, _) && name == "P" + n.to_string()) {
      n += 1
    }
    let candidate : Rule = match value(kind) {
      "reference" => {
        guard e.context is Some(c) else { return }
        let j = if c.index == 0 { 1 } else { 0 }
        let src = dimensions(c.trees[j])[0]
        Reference(row.key, c.id(j), src.key, 1, row.value - src.value)
      }
      "align" =>
        Align(
          @host.number(v(sketches[sketches.length() - 1].0)).to_int(),
          "u",
          0,
          0,
        )
      "input" => Input("P" + n.to_string(), row.value)
      "lock" => Lock(row.key, row.value)
      "range" => Range(row.key, row.value / 2, row.value * 2, row.value)
      "fit" => {
        let mut id = t.next_id
        let mut wall = 2.0
        if t.steps.search_by(f => f.enabled && f.operation is Shell(_))
          is Some(i) &&
          t.steps[i].operation is Shell(x) {
          id = t.steps[i].id
          wall = x
        } else {
          if t.steps.length() >= 32 {
            return
          }
          t.steps.insert(0, { id, enabled: true, operation: Shell(wall), })
          e.tree = { ..e.tree, next_id: id + 1, }
        }
        guard e.tree.base is Box(w, d, h) else { return }
        Fit(
          id,
          (w - 2 * wall - 2).max(1),
          (d - 2 * wall - 2).max(1),
          (h - wall).max(1),
          1,
        )
      }
      _ =>
        if e.context is Some(_) {
          Link(row.key, current[0].key, 1, row.value - current[0].value)
        } else {
          Link(current[1].key, row.key, 1, current[1].value - row.value)
        }
    }
    e.focus_rule = rules.length()
    rules.push(candidate)
    e.render()
    call_void(
      prop(
        call(p, "querySelector", [
          v(".ft-result-" + (rules.length() - 1).to_string()),
        ]),
        "parentElement",
      ),
      "scrollIntoView",
      [obj([("block", v("nearest"))])],
    )
  })
  set(plus, "disabled", v(rules.length() >= 64))
  fn() {
    for i, read in readers {
      rules[i] = read()
    }
  }
}
