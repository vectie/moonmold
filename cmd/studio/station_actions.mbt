///|
fn Studio::enter(s : Studio, op : Command) -> Unit raise {
  s.cancel()
  let next = Station::new(s, op)
  if op == Drawings {
    next.board = Some(Board::new(s.design))
  }
  if op.shop() {
    next.shop_edit(s)
  }
  s.start = false
  s.station = Some(next)
  s.filter = match op {
    RoundEdges => Some(Edge)
    Drawings | Attach | Measure | Tolerances => None
    _ => Some(Face)
  }
}

///|
fn Station::reset(a : Station, s : Studio) -> Unit {
  a.flat = false
  a.samples = []
  a.result = ""
  s.cancel()
}

///|
fn Station::defaults(a : Station, i : Int32) -> Unit {
  if i == 0 {
    match a.op {
      Solid => a.values[2] = if a.choices[0] == 5 { "360" } else { "12" }
      Drill => {
        let k = a.choices[0]
        a.values[4] = if k >= 3 { "3" } else { "14" }
        a.values[5] = if k >= 3 { "0.4" } else if k == 2 { "90" } else { "2" }
      }
      _ => ()
    }
  }
}

///|
fn Station::command(a : Station, s : Studio, i : Int32) -> Unit raise {
  a.typing = false
  if i != 0 && a.board is Some(b) {
    b.act(a, s, i)
    return
  }
  match i {
    7 => {
      let (report, _) = a.recipe().review()
      s.report(".stock.json", report.stringify(indent=2) + "\n")
    }
    6 => {
      a.reset(s)
      let (_, pattern) = a.recipe().review()
      guard pattern is Some(d) else { fail("No development") }
      s.draft = Some(d)
      a.flat = true
      s.camera = fit(d, s.width, s.height)
      let (lo, hi) = d.bounds()
      a.result = s.l("Flat  ", "展开  ") + distance_text(hi.x - lo.x) + " mm"
    }
    5 =>
      s.report(
        ".inspection.json",
        s.design.inspection().stringify(indent=2) + "\n",
      )
    4 => s.report(".trajectory.json", a.evidence(s).stringify(indent=2) + "\n")
    0 => {
      a.reset(s)
      if s.design.parts.is_empty() && s.design.timeline.sketches().is_empty() {
        s.start = true
      }
      s.station = None
      s.filter = None
      s.select(None)
      s.camera = fit(s.design, s.width, s.height)
    }
    1 => {
      a.reset(s)
      if a.op == Travel {
        a.samples = s.design.trajectory(
          a.index(0),
          a.index(1),
          a.number(2),
          a.index(3) + 1,
        )
        let contacts = a.samples.filter(r => !(r.distance.contact is Separated))
        a.result = contacts.length().to_string() +
          s.l(" contact samples", " 个接触采样点")
        return
      }
      let d = a.build(s)
      let part = if a.op.shop() && a.editing is Some(_) {
        s.tree
      } else if a.op is (Member | Flange) {
        d.parts.length() - 1
      } else if a.op == Solid && a.choices[1] == 0 {
        d.parts.length() - 1
      } else {
        a.picks.get(0).map(p => p.part).unwrap_or(s.tree)
      }
      a.result = if a.op.checking() {
        if a.op == Results {
          s.l("Remove check", "移除检查")
        } else {
          d.findings.last().unwrap().label(s)
        }
      } else if a.op is (Attach | Actuate) && d.rig is Some(r) {
        s.l("DOF ", "自由度 ") +
        r.mobility.to_string() +
        s.l("    Free ", "    未驱动 ") +
        r.remaining.to_string()
      } else {
        distance_text(d.parts[part].volume) + " mm³"
      }
      s.draft = Some(d)
      s.camera = fit(
        d,
        s.width,
        s.height,
        yaw=s.camera.yaw,
        pitch=s.camera.pitch,
      )
    }
    2 =>
      if s.draft is Some(d) && !a.flat {
        s.station = None
        s.filter = None
        s.accept(d)
        if (a.op == Solid && a.choices[1] == 0) ||
          (a.op is (Member | Flange) && a.editing is None) {
          s.tree = d.parts.length() - 1
        }
      }
    3 => {
      a.reset(s)
      a.picks.clear()
      s.selected = None
    }
    _ => ()
  }
}

///|
fn Station::key(a : Station, s : Studio, k : Int32) -> Unit raise {
  if a.board is Some(b) {
    if s.field is Some(_) {
      if k == 13 {
        b.act(a, s, 30)
      }
      if k == 27 {
        s.cancel()
      }
      if (k == 8 || k == 127) && !s.typed.is_empty() {
        let chars = s.typed.to_array()
        ignore(chars.pop())
        s.typed = String::from_array(chars)
      }
    } else if k == 27 {
      a.command(s, 0)
    } else if k == 8 || k == 127 {
      b.act(a, s, 9)
    }
    return
  }
  if k == 27 {
    a.command(s, 0)
    return
  }
  if k == 13 {
    a.command(s, if s.draft is Some(_) && !a.flat { 2 } else { 1 })
    return
  }
  if k == 102 {
    s.action(View(4))
    return
  }
  if a.values.is_empty() {
    return
  }
  if k == 9 {
    a.input = (a.input + 1) % a.values.length()
    a.typing = false
    return
  }
  let number = a.values[a.input]
  if (k >= 48 && k <= 57) || k == 45 || k == 46 {
    a.reset(s)
    let text = if a.typing { number } else { "" }
    if text.length() < 16 {
      a.values[a.input] = text + k.unsafe_to_char().to_string()
    }
    a.typing = true
  } else if k == 8 || k == 127 {
    a.reset(s)
    if !number.is_empty() {
      a.values[a.input] = number[:number.length() - 1].to_owned()
    }
    a.typing = true
  }
}
