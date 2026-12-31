///|
fn Studio::open_pad(s : Studio, k : Int32) -> Unit raise {
  if s.start && !s.design.parts.is_empty() {
    s.accept(compile(blank(), None))
  }
  let profiles = s.design.timeline.sketches()
  let (i, p) = if k >= 0 {
    guard profiles.get(k) is Some(p) else { fail("Select a sketch") }
    (k, p)
  } else {
    let plane : Support = match k {
      -2 => XZ
      -3 => YZ
      -4 => {
        guard s.selected is Some(hit) && hit.kind is Face else {
          fail(s.l("Pick a planar face", "请先选择平面"))
        }
        Attached(s.design.reference(hit))
      }
      _ => XY
    }
    (profiles.length(), empty_profile(plane))
  }
  let pad = Pad::new(s.design, i, p, s.width, s.height)
  s.select(None)
  s.start = false
  s.pad = Some(pad)
}

///|
fn Pad::button(p : Pad, s : Studio, i : Int32) -> Unit raise {
  p.input = false
  let d = s.design
  let q = p.model
  match i {
    0 => s.pad = None
    1 => {
      guard !q.points.is_empty() || q.rail is Some(_) else {
        fail(s.l("Draw a sketch first", "请先绘制草图"))
      }
      let t = d.timeline.sketch(p.index, q)
      let result = rebuild(t, Some(d))
      s.pad = None
      s.accept(result)
    }
    2 | 3 => p.history(i == 3, d)
    4 => p.fit(s.width, s.height)
    5 => {
      p.input = true
      p.amount = ""
    }
    6 => if !s.design.parts.is_empty() { p.project = !p.project }
    7 => p.update(q.copy_entity(p.current, Mirror), d)
    8 => p.update(q.copy_entity(p.current, Offset(p.number())), d)
    9 => p.update(q.copy_entity(p.current, Pattern(2, p.number())), d)
    10 | 11 => p.update(q.meet(d, p.prior, p.current, i == 11), d)
    16 | 17 => {
      guard p.node is Some(id) else { fail("Select a point") }
      let a = q.point(id)
      let b = if i == 16 {
        v(p.number(), a.y, 0)
      } else {
        v(a.x, p.number(), 0)
      }
      p.update(q.drag(d, id, b), d)
    }
    12 => {
      guard !q.plan.rules.is_empty() else { fail("No constraints") }
      let rules = q.plan.rules.copy()
      ignore(rules.pop())
      p.update({ ..q, plan: { ..q.plan, rules, }, }, d)
    }
    13 => {
      let entities = q.plan.entities.copy()
      guard entities.get(p.current) is Some(e) else { fail("Select geometry") }
      entities[p.current] = { ..e, construction: !e.construction, }
      p.update({ ..q, plan: { ..q.plan, entities, }, }, d)
    }
    14 => {
      let entities = q.plan.entities.copy()
      guard entities.get(p.current) is Some(e) else { fail("Select geometry") }
      let n = p.number()
      entities[p.current] = {
        ..e,
        shape: match e.shape {
          Arc(a, b, _) => Arc(a, b, n)
          Ellipse(a, _, y) => Ellipse(a, n, y)
          Circle(a, _) => Circle(a, n)
          _ => fail("Select an arc, circle or ellipse")
        },
      }
      p.update({ ..q, plan: { ..q.plan, entities, }, }, d)
    }
    15 => {
      let entities = q.plan.entities.copy()
      guard entities.get(p.current) is Some(e) && e.shape is Ellipse(a, x, _) else {
        fail("Select an ellipse")
      }
      entities[p.current] = { ..e, shape: Ellipse(a, x, p.number()), }
      p.update({ ..q, plan: { ..q.plan, entities, }, }, d)
    }
    _ => ()
  }
}

///|
fn Pad::key(p : Pad, s : Studio, k : Int32) -> Unit raise {
  if k == 27 {
    if p.input || p.project || !p.picks.is_empty() || p.tool != Select {
      p.input = false
      p.project = false
      p.picks = []
      p.tool = Select
      s.message("")
    } else {
      s.pad = None
    }
    return
  }
  if (k >= 48 && k <= 57) || k == 45 || k == 46 {
    let text = if p.input { p.amount } else { "" }
    if text.length() < 12 {
      p.amount = text + k.unsafe_to_char().to_string()
    }
    p.input = true
    return
  }
  match k {
    8 | 127 =>
      if !p.amount.is_empty() {
        p.amount = p.amount[:p.amount.length() - 1].to_owned()
        p.input = true
      }
    13 => if p.input { p.input = false } else { p.button(s, 1) }
    122 | 121 => p.history(k == 121, s.design)
    102 => p.fit(s.width, s.height)
    _ => ()
  }
}
