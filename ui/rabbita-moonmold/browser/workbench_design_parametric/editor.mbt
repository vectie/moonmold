///|
priv struct Editor {
  mut tree : Tree
  context : Context?
  saved : Json
  brief : String
  bound : Map[String, V]
  mut active : Int32
  mut focus_rule : Int32
  canvas : V
  history : V
  form : V
  status : V
  hint : V
  submit : V
  mut scale : Double
  mut face : String
  mut read : () -> Unit
}

///|
fn name(op : Operation) -> String {
  match op {
    Round(_) => l("Round corners", "圆角")
    Chamfer(_) => l("Chamfer", "倒角")
    Shell(_) => l("Shell", "抽壳")
    Through(s) =>
      match s.profile {
        Circle(_) => l("Hole", "通孔")
        Slot(_, _) => l("Slot", "通槽")
        Rectangle(_, _) => l("Cut through", "贯穿切除")
      }
    Pocket(_, _) => l("Pocket", "凹槽")
    Extrude(_, _) => l("Extrude", "拉伸")
  }
}

///|
fn sketch(op : Operation) -> Sketch? {
  match op {
    Through(s) | Pocket(s, _) | Extrude(s, _) => Some(s)
    _ => None
  }
}

///|
fn replace_sketch(op : Operation, s : Sketch) -> Operation {
  match op {
    Pocket(_, h) => Pocket(s, h)
    Extrude(_, h) => Extrude(s, h)
    _ => Through(s)
  }
}

///|
fn Editor::selected(self : Editor) -> Sketch? {
  if self.active < 0 ||
    (self.context is Some(c) && c.owned(self.tree.steps[self.active].id)) {
    None
  } else {
    sketch(self.tree.steps[self.active].operation)
  }
}

///|
fn Editor::refresh(self : Editor) -> Unit {
  if self.active == -2 {
    for
      panel in @host.entries(
        call(self.form, "querySelectorAll", [v(".ft-comparison:not(:empty)")]),
      ) {
      call_void(panel, "replaceChildren", [])
    }
  }
  let err = if exists(call(self.form, "querySelector", [v("input:invalid")])) {
    l("Enter the missing dimension.", "请补全尺寸。")
  } else {
    try {
      let solved = match self.context {
        Some(c) => resolve_group(c, self.tree)[c.index]
        None => solve(self.tree)
      }
      // Existing form callbacks retain this array across live input events.
      for i, step in solved.steps {
        self.tree.steps[i] = step
      }
      self.tree = { ..self.tree, base: solved.base, }
      if self.context is None {
        ignore(build(self.tree))
      }
      self.show_solution()
      ""
    } catch {
      e => message(e)
    }
  }
  if err != "" {
    self.clear_solution()
  }
  set(self.status, "textContent", v(err))
  set(self.submit, "disabled", v(err != "" || Json(self.tree) == self.saved))
  if self.selected() is Some(s) {
    self.face = s.face
  }
  if self.active == -2 && self.context is Some(_) {
    self.focus_reference()
  }
  self.paint()
}

///|
fn Editor::render(self : Editor) -> Unit {
  let steps = self.tree.steps
  let history = self.history
  let form = self.form
  self.bound.clear()
  call_void(history, "replaceChildren", [])
  call_void(form, "replaceChildren", [])
  fn pick(label : String, i : Int32) {
    let b = button(history, label, fn() {
      self.active = i
      self.render()
    })
    set(b, "ariaPressed", v((i == self.active).to_string()))
  }
  pick(l("Constraints", "约束"), -2)
  pick(l("Base dimensions", "基体尺寸"), -1)
  for i, item in steps {
    let suffix = if self.context is Some(c) && c.owned(item.id) {
      l(" · shared", " · 共享")
    } else if item.enabled {
      ""
    } else {
      l(" · off", " · 已抑制")
    }
    pick(item.id.to_string() + "  " + name(item.operation) + suffix, i)
  }
  let i = self.active
  if i == -2 {
    if self.context is None {
      self.face = "+Z"
    }
    self.read = constraint_fields(self)
  } else if self.context is Some(c) && (i < 0 || c.owned(steps[i].id)) {
    el(
      form,
      "h2",
      if i < 0 {
        dims(self.tree.base) + " mm"
      } else {
        describe(steps[i])
      },
      "",
    )
    |> ignore
    el(
      form,
      "p",
      l(
        "Assembly controls this geometry. Add a feature here or use Assembly to change shared dimensions.",
        "此几何由装配驱动。可在此添加局部特征，或回到装配修改共享尺寸。",
      ),
      "",
    )
    |> ignore
    self.read = fn() {  }
  } else if i < 0 {
    el(form, "h2", l("Base dimensions · mm", "基体尺寸 · mm"), "")
    |> ignore
    self.read = base_fields(self)
  } else {
    let item = steps[i]
    el(form, "h2", name(item.operation) + " · " + item.id.to_string(), "")
    |> ignore
    let read = operation_fields(self, item.operation)
    self.read = fn() { steps[i] = { ..steps[i], operation: read(), } }
    let actions = el(form, "div", "", "ft-actions")
    fn shift_step(delta : Int32) {
      let before = steps[i]
      steps[i] = steps[i + delta]
      steps[i + delta] = before
      self.active = i + delta
      self.render()
    }
    set(
      button(actions, l("Earlier", "前移"), fn() { shift_step(-1) }),
      "disabled",
      v(i == 0 || (self.context is Some(c) && c.owned(steps[i - 1].id))),
    )
    set(
      button(actions, l("Later", "后移"), fn() { shift_step(1) }),
      "disabled",
      v(
        i + 1 == steps.length() ||
        (self.context is Some(c) && c.owned(steps[i + 1].id)),
      ),
    )
    button(
      actions,
      if item.enabled {
        l("Suppress", "抑制")
      } else {
        l("Resume", "恢复")
      },
      fn() {
        steps[i] = { ..steps[i], enabled: !steps[i].enabled, }
        self.render()
      },
    )
    |> ignore
    let remove = button(actions, l("Remove", "移除"), fn() {
      ignore(steps.remove(i))
      self.active = i.min(steps.length() - 1)
      self.render()
    })
    set(remove, "className", v("ft-remove"))
  }
  set(
    self.hint,
    "textContent",
    v(
      if i == -2 {
        l(
          "Change a driving dimension to update the part.", "调整驱动尺寸，零件会同步更新。",
        )
      } else if self.selected() is Some(_) {
        l(
          "Tap to position. Drag from the centre to size the sketch.", "点选定位，从中心拖出轮廓尺寸。",
        )
      } else {
        l(
          "Base plane · select a feature to edit it.", "基准面 · 选择特征以编辑。",
        )
      },
    ),
  )
  self.refresh()
}

///|
fn Editor::add(self : Editor, kind : String) -> Unit {
  let t = self.tree
  if t.steps.length() >= 32 {
    set(
      self.status,
      "textContent",
      v(l("32 features per part", "单个零件最多 32 个特征")),
    )
    return
  }
  let p = plane(t.base, self.face) catch { _ => return }
  let small = p.width.min(p.height)
  let dia = (small / 6).min(3.2)
  let profile : Profile = match kind {
    "hole" => Circle(dia)
    "slot" => Slot(3.0 * dia, dia)
    _ => Rectangle(p.width / 4, p.height / 4)
  }
  let s : Sketch = {
    face: self.face,
    profile,
    anchor_u: "mid",
    anchor_v: "mid",
    u: 0,
    v: 0,
    pattern: Single,
  }
  let r = (small / 8).min(4.0)
  let op : Operation = match kind {
    "round" => Round(r)
    "chamfer" => Chamfer(r)
    "shell" => Shell((p.span / 3).min(r).min(2.0))
    "pad" => Extrude(s, 5)
    "pocket" => Pocket(s, (p.span / 2).min(2.0))
    _ => Through(s)
  }
  let mut index = t.steps.length()
  if op is Round(_) || op is Chamfer(_) {
    index = 0
  }
  if op is Shell(_) {
    for i, f in t.steps {
      if sketch(f.operation) is Some(_) {
        index = i
        break
      }
    }
  }
  t.steps.insert(index, { id: t.next_id, enabled: true, operation: op, })
  self.tree = { ..t, next_id: t.next_id + 1, }
  self.active = index
  self.render()
}

///|
fn panel(
  tree : Tree,
  part : String,
  picked : String,
  submit : (Tree) -> Unit,
  context~ : Context? = None,
  fresh~ : Bool = false,
  brief~ : String = "",
  focus? : Int32,
) -> Unit {
  let dlg = el(
    prop(global_value("document"), "body"),
    "dialog",
    "",
    "design ft",
  )
  let label = l("Features", "特征")
  set(dlg, "ariaLabel", v(label))
  let top = el(dlg, "header", "", "wb-topbar")
  button(top, l("Cancel", "取消"), fn() { call_void(dlg, "close", []) })
  |> ignore
  el(top, "strong", label, "") |> ignore
  el(top, "span", part, "wb-title") |> ignore
  let bar = el(dlg, "div", "", "ft-bar")
  let main = el(dlg, "div", "", "ft-main")
  let history = el(main, "nav", "", "ft-history")
  let stage = el(main, "div", "", "ft-stage")
  let canvas = el(stage, "canvas", "", "")
  set(canvas, "ariaLabel", v(l("Face sketch", "面草图")))
  let hint = el(stage, "p", "", "ft-hint")
  let form = el(main, "div", "", "ft-form d-section")
  let foot = el(dlg, "footer", "", "ft-foot")
  let status = el(foot, "span", "", "")
  set(status, "role", v("status"))
  let preview = button(foot, l("Preview features", "预览特征"), fn() {  })
  set(preview, "className", v("primary"))
  let editor : Editor = {
    tree: { ..tree, steps: tree.steps.copy(), rules: tree.rules.copy(), },
    brief,
    context,
    bound: Map([]),
    saved: if fresh {
      Json::null()
    } else {
      Json(tree)
    },
    active: if focus is Some(index) {
      index
    } else if !tree.rules.is_empty() && picked == "" {
      -2
    } else if picked == "" {
      tree.steps.length() - 1
    } else {
      -1
    },
    canvas,
    focus_rule: tree.rules.length() - 1,
    history,
    form,
    status,
    hint,
    submit: preview,
    scale: 1,
    face: if picked == "" {
      "+Z"
    } else {
      picked
    },
    read: fn() {  },
  }
  set(
    preview,
    "onclick",
    v(fn() {
      call_void(dlg, "close", [])
      submit(editor.tree)
    }),
  )
  for
    (kind, title) in [
      ("hole", l("Hole", "通孔")),
      ("slot", l("Slot", "通槽")),
      ("pad", l("Extrude", "拉伸")),
      ("pocket", l("Pocket", "凹槽")),
      ("round", l("Round corners", "圆角")),
      ("chamfer", l("Chamfer", "倒角")),
      ("shell", l("Shell", "抽壳")),
    ] {
    if context is Some(c) &&
      kind == "shell" &&
      c.members[c.index].tree.steps.any(f => f.operation is Shell(_)) {
      continue
    }
    if tree.base is Cylinder(_, _, _, _) &&
      (kind == "round" || kind == "chamfer") {
      continue
    }
    button(bar, title, fn() { editor.add(kind) }) |> ignore
  }
  set(
    form,
    "oninput",
    v(fn(event : V) {
      if text(event, "target.tagName") == "SELECT" {
        return
      }
      if !exists(call(form, "querySelector", [v("input:invalid")])) {
        (editor.read)()
      }
      editor.refresh()
    }),
  )
  set(
    form,
    "onchange",
    v(fn(event : V) {
      if text(event, "target.tagName") == "SELECT" {
        if text(event, "target.className") == "ft-kind" {
          return
        }
        (editor.read)()
        editor.render()
      }
    }),
  )
  let observer = create("ResizeObserver", [v(fn() { editor.paint() })])
  call_void(observer, "observe", [canvas])
  set(
    dlg,
    "onclose",
    v(fn() {
      call_void(observer, "disconnect", [])
      call_void(dlg, "remove", [])
    }),
  )
  editor.bind_sketch()
  call_void(dlg, "showModal", [])
  editor.render()
}
