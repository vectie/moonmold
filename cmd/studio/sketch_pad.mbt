///|
priv struct Pad {
  mut mobile : Array[@sketch.Variable]
  mut details : Bool
  mut infer : Bool
  mut copies : Int32
  mut adjusting : (Int32, Int32, Profile)?
  index : Int32
  mut model : Profile
  mut layout : @sketch.Layout
  mut cells : Array[@brep.Cell]
  mut issue : String
  mut tool : Pencil
  mut picks : Array[Vec]
  mut current : Int32
  mut prior : Int32
  mut node : Int32?
  mut grip : Int32?
  mut moving : Profile?
  mut scale : Double
  mut pan : (Double, Double)
  mut scroll : (Int32, Int32, Double, Double)?
  mut pointing : Vec?
  mut amount : String
  mut input : Bool
  mut project : Bool
  undo : Array[Profile]
  redo : Array[Profile]
}

///|
fn Pad::new(
  d : Design,
  i : Int32,
  p : Profile,
  w : Int32,
  h : Int32,
) -> Pad raise {
  let pad = Pad::{
    mobile: [],
    details: false,
    infer: true,
    copies: 2,
    adjusting: None,
    index: i,
    model: p,
    layout: p.solve(d),
    cells: [],
    issue: "",
    tool: Select,
    picks: [],
    current: -1,
    prior: -1,
    node: None,
    grip: None,
    moving: None,
    scale: 1,
    pan: (0, 0),
    scroll: None,
    pointing: None,
    amount: "5",
    input: false,
    project: false,
    undo: [],
    redo: [],
  }
  pad.display(p, d)
  pad.fit(w, h)
  pad
}

///|
fn Pad::fit(p : Pad, w : Int32, h : Int32) -> Unit {
  let mut x = 50.0
  let mut y = 32.0
  fn include_point(a : Vec) {
    x = x.max(a.x.abs())
    y = y.max(a.y.abs())
  }
  for a in p.layout.points {
    include_point(a)
  }
  for (_, c) in p.layout.curves {
    for i in 0..<=12 {
      include_point(c.at(i.to_double() / 12))
    }
  }
  if p.model.rail is Some(r) {
    for (_, a) in r.points {
      include_point(a)
    }
  }
  p.scale = (w.to_double() / x).min(h.to_double() / y) * 0.43
  p.pan = (w.to_double() / 2, h.to_double() / 2)
}

///|
fn Pad::display(p : Pad, q : Profile, d : Design) -> Unit raise {
  let solved = q.settle(d)
  let layout = solved.solve(d)
  p.layout = layout
  p.mobile = []
  p.model = solved
  p.issue = ""
  p.cells = if layout.curves.is_empty() {
    []
  } else {
    layout.cells() catch {
      err => {
        p.issue = err.to_string()
        []
      }
    }
  }
}

///|
fn Pad::update(p : Pad, q : Profile, d : Design) -> Unit raise {
  let old = p.model
  p.display(q, d)
  p.undo.push(old)
  p.redo.clear()
  p.picks = []
}

///|
fn Pad::history(p : Pad, forward : Bool, d : Design) -> Unit raise {
  let (a, b) = if forward { (p.redo, p.undo) } else { (p.undo, p.redo) }
  if a.last() is Some(q) {
    let old = p.model
    p.display(q, d)
    b.push(old)
    ignore(a.pop())
  }
  p.node = None
  p.prior = -1
  p.current = -1
  p.picks = []
}

///|
fn Pad::screen(p : Pad, a : Vec) -> (Int32, Int32) {
  (
    (p.pan.0 + a.x * p.scale).round().to_int(),
    (p.pan.1 - a.y * p.scale).round().to_int(),
  )
}

///|
fn Pad::world(p : Pad, x : Int32, y : Int32) -> Vec {
  v((x.to_double() - p.pan.0) / p.scale, (p.pan.1 - y.to_double()) / p.scale, 0)
}

///|
fn Pad::zoom(p : Pad, x : Double, y : Double, steps : Double) -> Unit {
  let scale = (p.scale * @math.exp(steps * 0.13)).max(0.01).min(1000)
  let r = scale / p.scale
  p.pan = (x + (p.pan.0 - x) * r, y + (p.pan.1 - y) * r)
  p.scale = scale
}

///|
fn Pad::snap(p : Pad, a : Vec, step : Double) -> Vec {
  let mut q = v((a.x / step).round() * step, (a.y / step).round() * step, 0)
  let mut limit = 7.0 / p.scale
  for (id, b) in p.model.points {
    let dist = a.sub(b).length()
    if p.grip != Some(id) && dist < limit {
      q = b
      limit = dist
    }
  }
  for (_, curve) in p.layout.curves {
    if curve is Line(x, y) &&
      p.grip is Some(id) &&
      p.model.points.any(row => row.0 == id && (row.1 == x || row.1 == y)) {
      continue
    }
    let mid = curve.at(0.5)
    if a.sub(mid).length() < limit {
      q = mid
      limit = a.sub(mid).length()
    }
    if curve is Arc(o, _, _, _) && a.sub(o).length() < limit {
      q = o
      limit = a.sub(o).length()
    }
  }
  q
}

///|
fn Pad::number(p : Pad) -> Double raise {
  let n = @string.parse_double(p.amount)
  guard n.is_finite() else { fail("Enter a dimension") }
  n
}

///|
fn Pad::press(
  p : Pad,
  s : Studio,
  x : Int32,
  y : Int32,
  button : Int32,
) -> Unit raise {
  s.message("")
  if button != 1 {
    p.scroll = Some((x, y, p.pan.0, p.pan.1))
    return
  }
  p.input = false
  if p.project {
    guard s.frame().pick(s.design, x, y, None) is Some(hit) else {
      fail("Pick an edge or vertex")
    }
    p.update(p.model.project(s.design, s.design.reference(hit)), s.design)
    p.project = false
    p.fit(s.width, s.height)
    return
  }
  let a = p.world(x, y)
  if p.tool == Select {
    if p.details {
      for j, r in p.model.plan.rules {
        if p.dimension_anchor(r) is Some((u, v1)) &&
          (x - u).abs() <= 36 &&
          (y - v1).abs() <= 11 {
          p.adjusting = Some((j, x, p.model))
          return
        }
      }
    }
    let mut best = 8.0 / p.scale
    for (id, q) in p.model.points {
      let dist = q.sub(a).length()
      if dist < best {
        p.grip = Some(id)
        best = dist
      }
    }
    p.node = p.grip
    if p.grip is Some(_) {
      p.moving = Some(p.model)
      return
    }
    let mut selected = -1
    for (id, c) in p.layout.curves {
      let n = if c is Line(_, _) { 1 } else { 48 }
      let mut q = c.at(0)
      for j in 1..<=n {
        let b = c.at(j.to_double() / n.to_double())
        let u = b.sub(q)
        let h = (a.sub(q).dot(u) / u.dot(u).max(1.0e-16)).max(0).min(1)
        let distance = a.sub(q.add(u.scale(h))).length()
        if distance < best {
          best = distance
          selected = p.model.plan.entities
            .search_by(e => e.id == id)
            .unwrap_or(-1)
        }
        q = b
      }
    }
    if selected != p.current {
      p.prior = p.current
      p.current = selected
    }
    return
  }
  let b = p.snap(a, s.snap)
  let q = if p.tool == Path { v(b.x, b.y, p.number()) } else { b }
  if p.tool == Path && p.model.rail is None {
    if p.picks.is_empty() {
      p.picks.push(q)
      return
    }
    let start = p.model.draw(Path, p.picks)
    p.update(start.draw(Path, [q]), s.design)
    return
  }
  let picks = p.picks + [q]
  if picks.length() < p.tool.count() {
    p.picks = picks
    return
  }
  let drawn = p.model.draw(p.tool, picks)
  p.update(
    if p.infer && p.tool == Segment {
      drawn.infer_segment(drawn.plan.entities.length() - 1)
    } else {
      drawn
    },
    s.design,
  )
  p.current = p.model.plan.entities.length() - 1
}

///|
fn Pad::move_pointer(p : Pad, s : Studio, x : Int32, y : Int32) -> Bool raise {
  if p.adjusting is Some((index, start, q)) {
    let rules = q.plan.rules.copy()
    let r = rules[index]
    let delta = ((x - start).to_double() / p.scale / s.snap).round() * s.snap
    rules[index] = { ..r, value: r.value + delta, }
    s.message("")
    p.display({ ..q, plan: { ..q.plan, rules, }, }, s.design)
    return true
  }
  if p.scroll is Some((a, b, u, w)) {
    p.pan = (u + (x - a).to_double(), w + (y - b).to_double())
    return true
  }
  if p.project {
    return false
  }
  let q = p.snap(p.world(x, y), s.snap)
  p.pointing = Some(q)
  if p.moving is Some(start) && p.grip is Some(id) {
    s.message("")
    p.display(start.drag(s.design, id, q), s.design)
  }
  true
}

///|
fn Pad::release(p : Pad, s : Studio) -> Unit raise {
  if p.adjusting is Some((_, _, q)) {
    p.adjusting = None
    if s.problem {
      p.display(q, s.design)
    } else if p.model.plan.rules != q.plan.rules {
      p.undo.push(q)
      p.redo.clear()
    }
    return
  }
  p.scroll = None
  if p.moving is Some(q) {
    p.moving = None
    p.grip = None
    if s.problem {
      p.display(q, s.design)
    } else if p.model.points != q.points {
      p.undo.push(q)
      p.redo.clear()
    }
  }
}

///|
fn Pad::constrain(p : Pad, s : Studio, k : Int32) -> Unit raise {
  let q = p.model
  let shape = q.shape(p.current)
  let id = q.plan.entities[p.current].id
  let r : @sketch.Rule = match k {
    0 | 1 => {
      guard shape is Line(a, b) else { fail("Select a line") }
      {
        kind: if k == 0 {
          Horizontal
        } else {
          Vertical
        },
        a,
        b,
        axis: 0,
        value: 0,
      }
    }
    2 =>
      {
        kind: if shape is Line(_, _) {
          Length
        } else {
          Radius
        },
        a: id,
        b: 0,
        axis: 0,
        value: p.number(),
      }
    _ => {
      guard q.plan.entities.get(p.prior) is Some(e) else {
        fail("Select two entities")
      }
      {
        kind: match k {
          3 => Equal
          4 => Parallel
          5 => Perpendicular
          _ => Concentric
        },
        a: e.id,
        b: id,
        axis: 0,
        value: 0,
      }
    }
  }
  let updated = q.rule(s.design, r) catch {
    err => {
      if r.dimension() &&
        q.plan.rules.search_by(a => a.kind == r.kind && a.a == r.a && a.b == r.b)
        is Some(j) {
        fail(
          s.l(
            "Conflicting dimension. Drag the existing value in Refine. Rule ", "尺寸冲突，请在细化中拖动原尺寸。约束 ",
          ) +
          (j + 1).to_string(),
        )
      }
      fail(s.l("Constraint failed  ", "约束失败  ") + err.to_string())
    }
  }
  p.update(updated, s.design)
}
