///|
const LEFT : Int32 = 188

///|
const RIGHT : Int32 = 246

///|
const TOP : Int32 = 96

///|
const FOOT : Int32 = 34

///|
#derive(Eq)
priv enum Action {
  ReviewAction(Int32)
  Parameters
  Param(ParamAction)
  Home
  OpenTool(Command)
  SetValue(Int32)
  Cycle(Int32, Int32)
  CommandAction(Int32)
  Sketch(Int32)
  Draw(Pencil)
  PadAction(Int32)
  Rule(Int32)
  Make(Int32)
  Choose(Int32)
  Undo
  Redo
  View(Int32)
  Filter(@brep.Kind?)
  Use(Tool)
  Input
  Step(Int32)
  Snap
  Save(Bool)
  ExportScene
  Deliver
  Inspect(Int32)
  Page(Int32)
  PartPage(Int32)
  History(Int32)
  Field(Int32)
  Language
  Apply
  Cancel
}

///|
priv struct Button {
  x : Int32
  y : Int32
  width : Int32
  height : Int32
  action : Action
}

///|
fn Studio::resize(s : Studio, w : Int32, h : Int32) -> Unit {
  let a = w - LEFT - RIGHT
  let b = h - TOP - FOOT
  s.camera = {
    ..s.camera,
    x: s.camera.x + (a - s.width).to_double() / 2,
    y: s.camera.y + (b - s.height).to_double() / 2,
  }
  s.width = a
  s.height = b
  s.drawing = None
}

///|
fn Studio::save(s : Studio, step : Bool, scene~ : Bool = false) -> Unit raise {
  guard s.draft is None && s.typed.is_empty() && s.field is None && !s.rebind else {
    fail(s.l("Apply or cancel the draft first", "请先应用或取消草稿"))
  }
  guard !(step || scene) || s.design.revision is Some(_) else {
    fail(s.l("Create a solid before exporting", "请先创建实体"))
  }
  let path = fresh_file(
    "MoonMold",
    if step {
      ".step"
    } else if scene {
      ".scene.json"
    } else {
      ".mold.json"
    },
  )
  guard !step || !s.design.revision.unwrap().needs_sheet_copy() else {
    fail(
      s.l(
        "Use sheet exchange to keep the supporting files", "请使用曲面导出以保留配套文件",
      ),
    )
  }
  let data = if step {
    s.design.exchange_step()
  } else {
    (if scene { s.design.source } else { s.journal() }).stringify(indent=2) +
    "\n"
  }
  @fs.write_file(path, @utf8.encode(data)[:], create_mode=CreateNew)
  s.message(s.l("Saved ", "已保存 ") + path)
}

///|
fn Studio::action(s : Studio, a : Action) -> Unit raise {
  match a {
    ReviewAction(k) => s.review_action(k)
    Parameters => {
      s.select(None)
      s.editor = Some(ParameterEditor::new(s.design.timeline))
    }
    Param(op) => if s.editor is Some(e) { e.edit(s, op) }
    Deliver => {
      guard s.draft is None &&
        s.typed.is_empty() &&
        s.field is None &&
        !s.rebind else {
        fail(
          s.l("Apply or cancel the draft first", "请先应用或取消草稿"),
        )
      }
      let dir = fresh_file("MoonMold", ".delivery")
      s.deliver(dir)
      s.message(s.l("Saved ", "已保存 ") + dir)
    }
    OpenTool(op) => s.enter(op)
    SetValue(i) =>
      if s.station is Some(a) {
        a.reset(s)
        a.input = i
        a.typing = false
      }
    Cycle(i, n) =>
      if s.station is Some(a) {
        a.reset(s)
        a.choices[i] = (a.choices[i] + 1) % n
        a.defaults(i)
      }
    CommandAction(i) => if s.station is Some(a) { a.command(s, i) }
    Sketch(k) => s.open_pad(k)
    Draw(tool) =>
      if s.pad is Some(p) {
        p.tool = tool
        p.input = false
        p.picks = []
        p.project = false
        s.message("")
      }
    PadAction(i) =>
      if s.pad is Some(p) {
        s.message("")
        p.button(s, i)
      }
    Rule(i) =>
      if s.pad is Some(p) {
        s.message("")
        p.constrain(s, i)
      }
    Home => {
      s.start = !s.start
      s.gesture = Idle
    }
    Make(k) => {
      let source = match k {
        0 => stock(["Feature", "base", ["Box", 80, 48, 12]], "block")
        1 => stock(["Feature", "base", ["Cylinder", 24, 24, 32, 64]], "hub")
        _ => plate()
      }
      let next = compile(source, None)
      s.accept(next)
      s.camera = fit(next, s.width, s.height)
    }
    Undo | Redo =>
      if s.draft is Some(_) || !s.typed.is_empty() {
        s.cancel()
      } else {
        s.restore(a == Redo)
      }
    Choose(i) => {
      s.select(None)
      s.tree = i
    }
    View(k) => {
      let (yaw, pitch) = match k {
        0 => (0.59, 0.62)
        1 => (0.0, @math.PI * 0.5)
        2 => (0.0, 0.0)
        3 => (@math.PI * 0.5, 0.0)
        _ => (s.camera.yaw, s.camera.pitch)
      }
      s.camera = fit(s.show(), s.width, s.height, yaw~, pitch~)
      s.drawing = None
    }
    Filter(k) => {
      s.filter = k
      s.hover = None
    }
    Use(tool) => {
      s.cancel()
      s.tool = Some(tool)
      s.typing = true
    }
    Input => s.typing = true
    Step(sign) => {
      let initial = if s.tool is Some(Diameter) &&
        s.datum is Some({ radius_mm: Some(r), .. }) {
        r * 2
      } else {
        0.0
      }
      let n = @string.parse_double(s.typed) catch { _ => initial }
      s.preview(distance_text(n + s.snap * sign.to_double()))
      s.typing = false
    }
    Snap =>
      s.snap = if s.snap == 1 { 0.1 } else if s.snap == 0.1 { 5 } else { 1 }
    ExportScene => s.save(false, scene=true)
    Inspect(i) => s.focus_step(i)
    Page(n) => s.page = n
    PartPage(n) => s.parts_page = n
    Field(n) => {
      s.cancel()
      s.field = Some(n)
    }
    History(k) =>
      if s.focus is Some(i) {
        if k == 7 {
          s.cancel()
          s.rebind = true
          s.message(
            s.l(
              "Pick the new support, or Esc to cancel", "重新选择支撑，或按 Esc 取消",
            ),
          )
        } else {
          s.modify(
            match k {
              0 => Toggle
              1 => Duplicate
              2 => Reorder(i - 1)
              3 => Reorder(i + 1)
              4 => Roll(i)
              5 => Roll(s.design.timeline.steps.length())
              6 => Remove
              _ => Roll(i + 1)
            },
          )
        }
      }
    Save(step) => s.save(step)
    Language => {
      s.zh = !s.zh
      s.message("")
    }
    Apply =>
      if s.field is Some(_) {
        s.submit()
      } else if s.draft is Some(d) {
        s.accept(d)
      }
    Cancel =>
      if s.start {
        s.start = false
      } else if s.review is Some(_) ||
        s.rebind ||
        s.field is Some(_) ||
        s.draft is Some(_) ||
        !s.typed.is_empty() ||
        s.typing {
        s.cancel()
      } else {
        s.select(None)
      }
  }
}

///|
fn Studio::key(s : Studio, k : Int32, shift : Bool) -> Unit raise {
  if s.review is Some(_) {
    if k == 27 {
      s.cancel()
    } else if k == 13 && s.draft is Some(_) {
      s.action(Apply)
    }
    return
  }
  if s.editor is Some(e) {
    if k == 27 {
      s.cancel()
    } else if k == 13 {
      e.edit(
        s,
        if s.field is Some(_) {
          Set
        } else if s.draft is Some(_) {
          Commit
        } else {
          Preview
        },
      )
    } else if (k == 8 || k == 127) && !s.typed.is_empty() {
      let chars = s.typed.to_array()
      ignore(chars.pop())
      s.typed = String::from_array(chars)
    }
    return
  }
  if s.station is Some(a) {
    a.key(s, k)
    return
  }
  if s.pad is Some(p) {
    p.key(s, k)
    return
  }
  if k == 27 {
    s.action(Cancel)
    return
  }
  if s.start {
    return
  }
  if s.field is Some(_) {
    if k == 13 {
      s.submit()
    } else if (k == 8 || k == 127) && !s.typed.is_empty() {
      let chars = s.typed.to_array()
      ignore(chars.pop())
      s.typed = String::from_array(chars)
    }
    return
  }
  if ((k >= 48 && k <= 57) || k == 45 || k == 46) && s.tool is Some(_) {
    let a = if s.typing { s.typed } else { "" }
    if a.length() < 16 {
      s.typing = true
      s.preview(a + k.unsafe_to_char().to_string())
    }
    return
  }
  match k {
    8 | 127 =>
      if !s.typed.is_empty() {
        s.typing = true
        s.preview(s.typed[:s.typed.length() - 1].to_owned())
      }
    13 => s.action(Apply)
    122 => s.action(if shift { Redo } else { Undo })
    121 => s.action(Redo)
    115 => s.action(Save(false))
    110 => s.action(Home)
    102 => s.action(View(4))
    105 => s.action(View(0))
    116 => s.action(View(1))
    _ => ()
  }
}
