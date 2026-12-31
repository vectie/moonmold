///|
#derive(Eq)
priv enum Tool {
  Push
  Diameter
  Bore
  Bevel
  Round
}

///|
fn Pick::tools(p : Pick, d : Design) -> Array[Tool] {
  let part = d.parts[p.part]
  if part.presentation {
    return []
  }
  match p.kind {
    Vertex => []
    Edge => [Round, Bevel]
    Face =>
      match part.body.faces[p.index].surface {
        Plane(_, _) => [Push, Bore]
        Cylinder(_, _) => [Diameter]
        _ => []
      }
  }
}

///|
fn Tool::edit(t : Tool, value : Double) -> @brep.Edit {
  match t {
    Push => Offset(value)
    Diameter => Diameter(value)
    Bore => Drill({ u: 0, v: 0, diameter: value, depth: None, entry: Plain, })
    Bevel => Chamfer(value, [])
    Round => Fillet(value, [])
  }
}

///|
priv enum Gesture {
  SlideDrive(Int32, Int32, Int32, Double, Double, Double)
  Idle
  Orbit(Int32, Int32, Camera)
  Pan(Int32, Int32, Camera)
  Drag(Int32, Int32, Double, Double, Double)
}

///|
priv struct Studio {
  mut review : Review?
  mut editor : ParameterEditor?
  mut design : Design
  mut camera : Camera
  mut selected : Pick?
  mut datum : @brep.Datum?
  mut hover : Pick?
  mut tool : Tool?
  mut gesture : Gesture
  mut draft : Design?
  mut typed : String
  mut typing : Bool
  mut snap : Double
  mut notice : String
  mut problem : Bool
  mut zh : Bool
  mut filter : @brep.Kind?
  undo : Array[Timeline]
  redo : Array[Timeline]
  mut focus : Int32?
  mut field : Int32?
  mut rebind : Bool
  mut recovery : String?
  mut page : Int32
  mut parts_page : Int32
  mut width : Int32
  mut height : Int32
  mut drawing : Picture?
  mut station : Station?
  mut pad : Pad?
  mut start : Bool
  mut tree : Int32
}

///|
fn Studio::new(source : Json, width : Int32, height : Int32) -> Studio raise {
  let book : Journal = if source is { "schema": String(schema), .. } &&
    schema == BOOK {
    @json.from_json(source)
  } else {
    { schema: BOOK, undo: [], redo: [], design: Timeline::read(source), }
  }
  Studio::loaded(
    rebuild(book.design, None),
    width,
    height,
    undo=book.undo,
    redo=book.redo,
  )
}

///|
fn Studio::loaded(
  design : Design,
  width : Int32,
  height : Int32,
  undo~ : Array[Timeline] = [],
  redo~ : Array[Timeline] = [],
) -> Studio {
  {
    design,
    review: None,
    editor: None,
    camera: fit(design, width, height),
    selected: None,
    datum: None,
    hover: None,
    tool: None,
    gesture: Idle,
    draft: None,
    typed: "",
    typing: false,
    snap: 1,
    notice: "",
    problem: false,
    zh: false,
    filter: None,
    undo,
    redo,
    focus: None,
    field: None,
    rebind: false,
    recovery: None,
    page: 0,
    parts_page: 0,
    width,
    height,
    drawing: None,
    station: None,
    pad: None,
    start: false,
    tree: 0,
  }
}

///|
fn Studio::l(s : Studio, en : String, zh : String) -> String {
  if s.zh {
    zh
  } else {
    en
  }
}

///|
fn Studio::show(s : Studio) -> Design {
  if s.station is Some({ pose: Some(p), .. }) {
    return p
  }
  s.draft.unwrap_or(s.design)
}

///|
fn Studio::frame(s : Studio) -> Picture raise {
  if s.drawing is Some(f) {
    return f
  }
  let f = Picture::render(
    s.show(),
    s.camera,
    s.width,
    s.height,
    if s.draft is None {
      s.selected
    } else {
      None
    },
    overlay=s.overlay(),
  )
  s.drawing = Some(f)
  f
}

///|
fn Studio::message(s : Studio, text : String, problem~ : Bool = false) -> Unit {
  s.notice = text
  s.problem = problem
}

///|
fn Studio::cancel(s : Studio) -> Unit {
  s.review = None
  s.editor = None
  s.field = None
  s.rebind = false
  s.draft = None
  s.gesture = Idle
  s.typed = ""
  s.typing = false
  s.message("")
  s.drawing = None
}

///|
fn Studio::select(s : Studio, pick : Pick?) -> Unit {
  s.cancel()
  s.focus = None
  s.selected = pick
  s.hover = None
  s.datum = None
  s.tool = None
  if pick is Some(p) {
    s.tree = p.part
    let part = s.design.parts[p.part]
    if !part.presentation {
      s.datum = Some(part.body.datum(part.id, s.design.reference(p))) catch {
        _ => None
      }
      s.tool = p.tools(s.design).get(0)
    }
  }
}

///|
fn distance_text(n : Double) -> String {
  ((n * 1000).round() / 1000).to_string()
}

///|
fn Studio::preview(s : Studio, value : String) -> Unit {
  s.draft = None
  s.drawing = None
  s.typed = value
  s.message("")
  guard s.selected is Some(p) && s.tool is Some(t) else { return }
  if value.is_empty() || value == "-" || value == "." {
    return
  }
  try {
    let n = @string.parse_double(value)
    guard n.is_finite() && n != 0 && (t == Push || n > 0) else {
      fail(s.l("Check the distance", "请检查距离"))
    }
    s.draft = Some(s.design.change(p, t.edit(n)))
  } catch {
    e => s.message(e.to_string(), problem=true)
  }
}

///|
fn Studio::accept(s : Studio, d : Design) -> Unit {
  s.undo.push(s.design.timeline)
  s.redo.clear()
  s.design = d
  s.tree = 0
  s.start = false
  s.page = 0
  s.parts_page = 0
  s.select(None)
  s.checkpoint()
}

///|
fn Studio::restore(s : Studio, forward : Bool) -> Unit raise {
  let (a, b) = if forward { (s.redo, s.undo) } else { (s.undo, s.redo) }
  guard a.last() is Some(source) else { return }
  let next = rebuild(source, Some(s.design))
  b.push(s.design.timeline)
  ignore(a.pop())
  s.design = next
  s.tree = 0
  s.page = 0
  s.parts_page = 0
  s.select(None)
  s.checkpoint()
}

///|
fn Studio::begin(
  s : Studio,
  x : Int32,
  y : Int32,
  button : Int32,
) -> Unit raise {
  if s.station is Some(a) && a.board is Some(b) && !b.picking {
    let (u, w, k) = b.fit(s)
    b.place(a, s, (x.to_double() - u) / k, (y.to_double() - w) / k)
    return
  }
  if s.pad is Some(pad) {
    pad.press(s, x, y, button)
    return
  }
  if s.design.parts.is_empty() {
    return
  }
  if button == 3 {
    s.gesture = Orbit(x, y, s.camera)
    return
  }
  if button == 2 {
    s.gesture = Pan(x, y, s.camera)
    return
  }
  if s.draft is Some(_) || s.review is Some(_) {
    return
  }
  let p = s.frame().pick(s.design, x, y, s.filter)
  if s.station is Some(a) {
    if a.op == Actuate && a.choices[0] == 0 && p is Some(hit) {
      let j = a.index(0)
      let k = a.index(1)
      if s.design.timeline.joints().get(j) is Some(m) &&
        s.design.parts[hit.part].id == m.follower.occurrence &&
        m.channels.get(k) is Some(c) &&
        c.input is Drive(q) {
        s.gesture = SlideDrive(x, j, k, q, c.low, c.high)
        return
      }
    }
    if p is Some(hit) {
      if a.picks.search_by(q => q == hit) is Some(k) {
        ignore(a.picks.remove(k))
      } else {
        if !(a.op
          is (Hollow
          | RoundEdges
          | FaceChange
          | Attach
          | Travel
          | Construct
          | Drawings
          | Measure
          | Tolerances
          | Interference)) {
          a.picks.clear()
        }
        a.picks.push(hit)
      }
      s.selected = a.picks.last()
      s.message("")
    }
    return
  }
  if s.rebind && s.focus is Some(index) {
    guard p is Some(hit) else {
      fail(s.l("Pick a new support", "重新选取支撑"))
    }
    let f = s.design.timeline.steps[index]
    guard s.design.parts[hit.part].id == f.part else {
      fail(s.l("Select the same part", "请选择同一零件"))
    }
    let key = s.design.reference(hit)
    guard f.op.keys().get(0) is Some(existing) && key.kind == existing.kind else {
      fail(s.l("Select the same entity type", "请选择同一类型"))
    }
    let op = match f.op {
      BevelPair(_, side, x, y) => BevelPair(key, side, x, y)
      Perimeter(_, n, round) => Perimeter(key, n, round)
      Direct(_, e) => Direct(key, e)
      Finish(_, e) => Finish(key, e)
      Formed(_)
      | Routed(_)
      | Thicken(_, _)
      | Skin(_)
      | Repeat(_)
      | SewSheets(_) => fail("No support to rebind")
      Mold(_, r) => Mold(key, r)
      Row(_, r) => Row(key, r)
      Build(r) => Build({ ..r, stop: Some(key), })
    }
    s.modify(Redefine(op))
    return
  }
  let last = s.tool
  let same = p == s.selected
  s.select(p)
  if same {
    s.tool = last
  }
  guard s.tool is Some(t) && p is Some(hit) else { return }
  let basis = s.camera.basis()
  let (dx, dy, base) = match t {
    Push => {
      guard s.design.parts[hit.part].body.faces[hit.index].surface
        is Plane(_, n) else {
        return
      }
      let sign = if s.design.parts[hit.part].body.faces[hit.index].positive {
        1.0
      } else {
        -1.0
      }
      let a = n.dot(basis.right) * sign
      let b = n.dot(basis.down) * sign
      let length = a * a + b * b
      if length < 0.04 {
        (0.0, -1.0, 0.0)
      } else {
        (a / length, b / length, 0.0)
      }
    }
    Diameter => {
      guard s.design.parts[hit.part].body.faces[hit.index].surface
        is Cylinder(_, r) else {
        return
      }
      (0.0, -1.0, 2 * r)
    }
    _ => (0.0, -1.0, 0.0)
  }
  s.gesture = Drag(x, y, dx, dy, base)
}

///|
fn Studio::motion(s : Studio, x : Int32, y : Int32) -> Bool raise {
  if s.station is Some(a) && a.board is Some(b) && !b.picking {
    return b.move_pointer(s, x, y)
  }
  if s.pad is Some(pad) {
    return pad.move_pointer(s, x, y)
  }
  if s.design.parts.is_empty() {
    return false
  }
  match s.gesture {
    SlideDrive(start, j, k, q, lo, hi) => {
      guard s.station is Some(a) && a.op == Actuate else { return false }
      let n = (q + (x - start).to_double() * (hi - lo) / s.width.to_double())
        .min(hi)
        .max(lo)
      a.values[2] = n.to_string()
      s.draft = None
      s.draft = Some(s.design.revise([Position([(j, k)], [n])]))
      a.result = s.l("Drive ", "驱动 ") + distance_text(n)
    }
    Idle => {
      if s.draft is Some(_) {
        return false
      }
      let p = s.frame().pick(s.design, x, y, s.filter)
      if p == s.hover {
        return false
      }
      s.hover = p
      return true
    }
    Orbit(a, b, c) =>
      s.camera = {
        ..c,
        yaw: c.yaw - (x - a).to_double() * 0.009,
        pitch: (c.pitch + (y - b).to_double() * 0.009)
        .max(-1.5707963)
        .min(1.5707963),
      }
    Pan(a, b, c) =>
      s.camera = {
        ..c,
        x: c.x + (x - a).to_double(),
        y: c.y + (y - b).to_double(),
      }
    Drag(a, b, dx, dy, base) => {
      if (x - a).abs() + (y - b).abs() < 4 && s.typed.is_empty() {
        return false
      }
      let delta = (dx * (x - a).to_double() + dy * (y - b).to_double()) /
        s.camera.scale
      let value = base + (delta / s.snap).round() * s.snap
      let next = if (value - base).abs() < 1.0e-9 {
        ""
      } else {
        distance_text(value)
      }
      if next == s.typed {
        return false
      }
      s.preview(next)
    }
  }
  s.drawing = None
  true
}
