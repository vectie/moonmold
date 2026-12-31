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
  if s.field == Some(-3) {
    if i == 28 {
      guard p.node is Some(k) else { fail("Choose the text origin") }
      p.update(
        p.model.lettering(p.model.point(k), p.number(), s.typed),
        s.design,
      )
    }
    s.field = None
    s.typed = ""
    return
  }
  p.input = false
  let d = s.design
  let q = p.model
  match i {
    0 => s.pad = None
    1 => {
      guard !q.points.is_empty() || q.rail is Some(_) else {
        fail(s.l("Draw a sketch first", "请先绘制草图"))
      }
      let t = d.timeline.commit_sketch(p.index, q)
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
    9 => p.update(q.copy_entity(p.current, Pattern(p.copies, p.number())), d)
    18 => p.details = !p.details
    33 | 34 => p.update(q.infer_rules(d, p.node.unwrap_or(0), i == 34), d)
    35 => {
      guard q.plan.entities.get(p.prior) is Some(a) &&
        q.plan.entities.get(p.current) is Some(b) else {
        fail(s.l("Pick two cubics", "选择两条样条"))
      }
      p.update(
        q.add_rule({ kind: Curvature, a: a.id, b: b.id, axis: 0, value: 0, }, d),
        d,
      )
    }
    36 => {
      p.mobile = q.mobile(d)
      s.message(
        s.l("Movable coordinates", "可动坐标") +
        " " +
        Json(p.mobile).stringify() +
        " · " +
        s.l("Redundant", "冗余") +
        " " +
        Json(p.layout.redundant).stringify(),
      )
    }
    19 => p.infer = !p.infer
    29 | 30 => {
      let source = @string.parse_int(p.amount) - 1
      guard source >= 0 && source < p.index else {
        fail(s.l("Enter earlier sketch number", "输入靠前的草图编号"))
      }
      let shift = if i == 29 && p.node is Some(id) {
        q.point(id)
      } else {
        v(0, 0, 0)
      }
      p.update(q.insert_block(d, source, shift, i == 30), d)
    }
    31 | 32 => p.update(q.trim_cubic(p.current, p.number(), i == 31), d)
    20 => {
      let n = p.number()
      guard n >= 2 && n <= 97 && n == n.round() else {
        fail("Choose 2 to 97 items")
      }
      p.copies = n.to_int() - 1
    }
    21 => p.update(q.reflect(p.prior, p.current), d)
    22 | 23 => p.update(q.corner(p.prior, p.current, p.number(), i == 22), d)
    24 => p.update(q.slot(p.current, p.number()), d)
    25 => p.update(q.cut_circle(p.prior, p.current), d)
    26 | 27 => {
      guard q.plan.entities.get(p.prior) is Some(a) &&
        q.plan.entities.get(p.current) is Some(b) else {
        fail("Choose a line and a circle or arc")
      }
      p.update(
        q.rule(d, {
          kind: if i == 26 {
            TangentLeft
          } else {
            TangentRight
          },
          a: a.id,
          b: b.id,
          axis: 0,
          value: 0,
        }),
        d,
      )
    }
    28 => {
      guard p.node is Some(_) else {
        fail(s.l("Pick the text origin", "选择文字起点"))
      }
      s.typed = ""
      s.field = Some(-3)
    }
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
  if k == 27 && p.adjusting is Some((_, _, original)) {
    p.adjusting = None
    p.display(original, s.design)
    return
  }
  if s.field == Some(-3) {
    if k == 13 {
      p.button(s, 28)
    } else if k == 27 {
      p.button(s, 0)
    } else if k == 8 && !s.typed.is_empty() {
      let chars = s.typed.to_array()
      ignore(chars.pop())
      s.typed = String::from_array(chars)
    }
    return
  }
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
