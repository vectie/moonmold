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
  Home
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
fn Studio::save(s : Studio, step : Bool) -> Unit raise {
  guard s.draft is None && s.typed.is_empty() else {
    fail(s.l("Apply or cancel the draft first", "请先应用或取消草稿"))
  }
  let ext = if step { ".step" } else { ".scene.json" }
  let mut serial = 1
  let mut path = "MoonMold" + ext
  while @fs.path_exists(path) {
    serial += 1
    path = "MoonMold-" + serial.to_string() + ext
  }
  guard !step || !s.design.revision.needs_sheet_copy() else {
    fail(
      s.l(
        "Use sheet exchange to keep the supporting files", "请使用曲面导出以保留配套文件",
      ),
    )
  }
  let data = if step {
    s.design.revision.step
  } else {
    s.design.source.stringify(indent=2) + "\n"
  }
  @fs.write_string_to_file(path, data)
  s.message(s.l("Saved ", "已保存 ") + path)
}

///|
fn Studio::action(s : Studio, a : Action) -> Unit raise {
  match a {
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
    Save(step) => s.save(step)
    Language => {
      s.zh = !s.zh
      s.message("")
    }
    Apply => if s.draft is Some(d) { s.accept(d) }
    Cancel =>
      if s.start {
        s.start = false
      } else if s.draft is Some(_) || !s.typed.is_empty() || s.typing {
        s.cancel()
      } else {
        s.select(None)
      }
  }
}

///|
fn Studio::key(s : Studio, k : Int32, shift : Bool) -> Unit raise {
  if k == 27 {
    s.action(Cancel)
    return
  }
  if s.start {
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
