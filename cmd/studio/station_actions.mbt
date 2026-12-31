///|
fn Studio::enter(s : Studio, op : Command) -> Unit {
  s.cancel()
  s.station = Some(Station::new(s, op))
  s.filter = match op {
    RoundEdges => Some(Edge)
    _ => Some(Face)
  }
}

///|
fn Station::reset(a : Station, s : Studio) -> Unit {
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
  match i {
    0 => {
      a.reset(s)
      s.station = None
      s.filter = None
      s.select(None)
      s.camera = fit(s.design, s.width, s.height)
    }
    1 => {
      a.reset(s)
      let d = a.build(s)
      let part = if a.op == Solid && a.choices[1] == 0 {
        d.parts.length() - 1
      } else {
        a.picks.get(0).map(p => p.part).unwrap_or(s.tree)
      }
      a.result = distance_text(d.parts[part].volume) + " mm³"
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
      if s.draft is Some(d) {
        s.station = None
        s.filter = None
        s.accept(d)
        if a.op == Solid && a.choices[1] == 0 {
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
  if k == 27 {
    a.command(s, 0)
    return
  }
  if k == 13 {
    a.command(s, if s.draft is Some(_) { 2 } else { 1 })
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
