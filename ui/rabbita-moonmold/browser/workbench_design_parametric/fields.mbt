///|
fn field(p : V, label : String, value : Double) -> V {
  dom("field", [p, v(label), v(value)])
}

///|
fn num(input : V) -> Double {
  scalar(input, "valueAsNumber")
}

///|
fn value(input : V) -> String {
  text(input, "value")
}

///|
fn choice(
  p : V,
  label : String,
  options : Array[(String, String)],
  selected : String,
) -> V {
  let list = sequence(
    FixedArray::makei(options.length(), i => {
      sequence([v(options[i].0), v(options[i].1)])
    }),
  )
  let node = dom("select", [p, v(label), list])
  set(node, "value", v(selected))
  node
}

///|
fn base_fields(e : Editor) -> () -> Unit {
  let f = e.form
  match e.tree.base {
    Box(x, y, z) => {
      let a = field(f, l("Width", "宽度"), x)
      let b = field(f, l("Depth", "深度"), y)
      let c = field(f, l("Height", "高度"), z)
      e.bind("width", a)
      e.bind("depth", b)
      e.bind("height", c)
      fn() { e.tree = { ..e.tree, base: Box(num(a), num(b), num(c)), } }
    }
    Cylinder(d, _, h, n) => {
      let a = field(f, l("Diameter", "直径"), d)
      let b = field(f, l("Height", "高度"), h)
      e.bind("diameter", a)
      e.bind("height", b)
      fn() { e.tree = { ..e.tree, base: Cylinder(num(a), num(a), num(b), n), } }
    }
  }
}

///|
fn operation_fields(e : Editor, op : Operation) -> () -> Operation {
  let f = e.form
  match op {
    Round(r) | Chamfer(r) | Shell(r) => {
      let label = match op {
        Round(_) => l("Corner radius · mm", "圆角半径 · mm")
        Chamfer(_) => l("Corner setback · mm", "倒角边距 · mm")
        _ => l("Wall and floor · mm", "壁厚与底厚 · mm")
      }
      let x = field(f, label, r)
      e.bind(
        e.key(
          match op {
            Round(_) => "radius"
            Shell(_) => "wall"
            _ => "setback"
          },
        ),
        x,
      )
      el(
        f,
        "p",
        if op is Shell(_) {
          l("Open at +Z", "开口朝 +Z")
        } else {
          l("Four vertical edges", "四条竖直边")
        },
        "",
      )
      |> ignore
      fn() {
        match op {
          Round(_) => Round(num(x))
          Chamfer(_) => Chamfer(num(x))
          _ => Shell(num(x))
        }
      }
    }
    Through(s) | Extrude(s, _) | Pocket(s, _) => sketch_fields(e, op, s)
  }
}

///|
fn sketch_fields(e : Editor, op : Operation, s : Sketch) -> () -> Operation {
  let f = e.form
  let pair = el(f, "div", "", "ft-pair")
  let faces = if e.tree.base is Box(_, _, _) {
    ["+Z", "-Z", "+X", "-X", "+Y", "-Y"]
  } else {
    ["+Z", "-Z"]
  }
  let face = choice(
    pair,
    l("Base face", "基准面"),
    faces.map(x => (x, x)),
    s.face,
  )
  let (mode, h) = match op {
    Pocket(_, h) => ("pocket", h)
    Extrude(_, h) => ("pad", h)
    _ => ("through", 1.0)
  }
  let action = choice(
    pair,
    l("Operation", "操作"),
    [
      ("through", l("Through", "贯穿")),
      ("pocket", l("Pocket", "凹槽")),
      ("pad", l("Extrude", "拉伸")),
    ],
    mode,
  )
  let depth = if mode == "through" {
    undef()
  } else {
    field(f, l("Distance · mm", "距离 · mm"), h)
  }
  let kind = match s.profile {
    Circle(_) => "circle"
    Rectangle(_, _) => "rect"
    Slot(_, _) => "slot"
  }
  let shape = choice(
    f,
    l("Profile", "轮廓"),
    [
      ("circle", l("Circle", "圆")),
      ("rect", l("Rectangle", "矩形")),
      ("slot", l("Slot", "长圆槽")),
    ],
    kind,
  )
  let (w, d) = s.profile.size()
  let dims = el(f, "div", "", "ft-pair")
  let width = field(
    dims,
    if kind == "circle" {
      l("Diameter · mm", "直径 · mm")
    } else {
      l("Length · mm", "长度 · mm")
    },
    w,
  )
  let height = if kind == "circle" {
    undef()
  } else {
    field(dims, l("Width · mm", "宽度 · mm"), d)
  }
  let axes = match s.face {
    "+X" | "-X" => ("Y", "Z")
    "+Y" | "-Y" => ("Z", "X")
    _ => ("X", "Y")
  }
  let anchors = [
    ("min", l("Min edge", "起边")),
    ("mid", l("Centre", "中心")),
    ("max", l("Max edge", "末边")),
  ]
  let p = el(f, "div", "", "ft-pair")
  let au = choice(p, axes.0 + l(" reference", " 基准"), anchors, s.anchor_u)
  let av = choice(p, axes.1 + l(" reference", " 基准"), anchors, s.anchor_v)
  let u = field(p, axes.0 + l(" offset · mm", " 偏移 · mm"), s.u)
  let y = field(p, axes.1 + l(" offset · mm", " 偏移 · mm"), s.v)
  let (key, n, du, dv) = match s.pattern {
    Single => ("one", 4, 10.0, 0.0)
    MirrorU => ("u", 2, 10.0, 0.0)
    MirrorV => ("v", 2, 10.0, 0.0)
    Four => ("four", 4, 10.0, 0.0)
    Circular(n) => ("circle", n, 10.0, 0.0)
    Linear(n, du, dv) => ("line", n, du, dv)
  }
  let repeat = choice(
    f,
    l("Pattern", "阵列"),
    [
      ("one", l("Single", "单个")),
      ("u", l("Mirror along ", "沿轴镜像 ") + axes.0),
      ("v", l("Mirror along ", "沿轴镜像 ") + axes.1),
      ("four", l("Mirror both axes", "双轴镜像")),
      ("line", l("Linear", "线性阵列")),
      ("circle", l("Circular", "圆周阵列")),
    ],
    key,
  )
  let count = if key == "line" || key == "circle" {
    field(f, l("Count", "数量"), n.to_double())
  } else {
    undef()
  }
  let pitch = if key == "line" { el(f, "div", "", "ft-pair") } else { undef() }
  let x_step = if key == "line" {
    field(pitch, axes.0 + l(" pitch", " 间距"), du)
  } else {
    undef()
  }
  let y_step = if key == "line" {
    field(pitch, axes.1 + l(" pitch", " 间距"), dv)
  } else {
    undef()
  }
  e.bind(e.key(if kind == "circle" { "diameter" } else { "length" }), width)
  e.bind(e.key("width"), height)
  e.bind(e.key("distance"), depth)
  e.bind(e.key("u"), u)
  e.bind(e.key("v"), y)
  e.bind(e.key("du"), x_step)
  e.bind(e.key("dv"), y_step)
  fn() {
    let a = num(width)
    let b = if exists(height) { num(height) } else { a }
    let profile : Profile = match value(shape) {
      "rect" => Rectangle(a, b)
      "slot" => if kind == "slot" { Slot(a, b) } else { Slot(a * 2, b) }
      _ => Circle(a)
    }
    let copies = if exists(count) {
      let x = num(count)
      if x >= 2 && x <= 32 && x == x.floor() {
        x.to_int()
      } else {
        0
      }
    } else {
      n
    }
    let pattern : Pattern = match value(repeat) {
      "u" => MirrorU
      "v" => MirrorV
      "four" => Four
      "line" =>
        if key == "line" {
          Linear(copies, num(x_step), num(y_step))
        } else {
          Linear(copies, du, dv)
        }
      "circle" => Circular(copies)
      _ => Single
    }
    let sketch : Sketch = {
      face: value(face),
      profile,
      anchor_u: value(au),
      anchor_v: value(av),
      u: num(u),
      v: num(y),
      pattern,
    }
    let distance = if exists(depth) { num(depth) } else { h }
    match value(action) {
      "pocket" => Pocket(sketch, distance)
      "pad" => Extrude(sketch, distance)
      _ => Through(sketch)
    }
  }
}
