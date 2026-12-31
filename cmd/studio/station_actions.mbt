///|
fn Studio::enter(s : Studio, op : Command) -> Unit raise {
  s.cancel()
  let next = Station::new(s, op)
  if op == Replicate {
    next.edit_series(s)
  }
  if op == Surfaces {
    next.patch_edit(s)
  }
  if op == Routes &&
    s.focus is Some(i) &&
    s.design.timeline.steps[i].op is Routed(r) {
    next.editing = Some(i)
    next.choices[0] = [RouteKind::Sweep, Loft, GridCut, PolarCut, PathCut]
      .search_by(k => k == r.kind)
      .unwrap()
    next.choices[1] = r.direction
    let q = s.design.timeline.sketches()[r.start]
    let index = q
      .solve(s.design)
      .cells()
      .search_by(c => c.key == r.regions[0])
      .unwrap_or(-1) catch {
        _ => -1
      }
    next.values[0] = (r.start + 1).to_string()
    next.values[1] = (index + 1).to_string()
    next.values[2] = r.count.to_string()
    next.values[3] = (r.path + 1).to_string()
    next.values[4] = r.span.to_string()
    next.values[5] = r.angle.to_string()
    next.values[6] = r.offset.to_string()
  }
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
    Drawings | Attach | Measure | Tolerances | Construct => None
    _ => Some(Face)
  }
}

///|
fn Station::reset(a : Station, s : Studio) -> Unit {
  a.flat = false
  a.samples = []
  a.playing = false
  a.frame = -1
  a.pose = None
  a.result = ""
  s.cancel()
}

///|
fn Station::defaults(a : Station, i : Int32) -> Unit {
  if i == 1 && a.op == Drill && a.choices[1] > 0 {
    a.values[0] = ["", "3.4", "4.5", "5.5", "6.6", "9"][a.choices[1]]
  }
  if i == 0 {
    match a.op {
      Surfaces => {
        let values = match a.choices[0] {
          6 => ["1", "0.1", "0.9", "0", "1"]
          7 => ["1", "0.5"]
          8 => ["1", "1", "2"]
          9 => ["1", "2", "2", "1"]
          _ => ["1", "2", "1", "0", "1"]
        }
        for j, value in values {
          a.values[j] = value
        }
      }
      Library => {
        let defaults = match a.choices[0] {
          3 => ["80", "12", "20", "1", "90", "0", "0", "0.4"]
          4 => ["70", "50", "4", "6", "90", "3", "0", "0.4"]
          5 => ["20", "10", "1", "0", "1", "1", "0", "0.4"]
          _ => ["40", "18", "30", "2", "90", "3", "0", "0.4"]
        }
        for j, value in defaults {
          a.values[j] = value
        }
      }
      Components => {
        a.values[1] = if a.choices[0] < 3 || a.choices[0] == 6 {
          "0"
        } else {
          "1"
        }
        if a.choices[0] == 6 {
          a.values[5] = "0"
          a.values[2] = "0"
        }
        if a.choices[0] == 7 {
          a.values[2] = "1"
        }
      }
      Routes => {
        let k = a.choices[0]
        a.values[2] = ["1", "2", "2", "4", "4"][k]
        a.values[3] = if k == 1 { "0" } else { "2" }
        a.values[4] = if k == 0 { "0.01" } else { "20" }
        a.values[5] = ["0", "0", "10", "90", "0"][k]
        a.values[6] = if k == 2 { "2" } else { "0" }
      }
      Solid => {
        let k = a.choices[0]
        a.values[2] = if k == 5 { "360" } else if k == 9 { "1" } else { "12" }
        if k == 8 && a.choices[1] < 2 {
          a.choices[1] = 2
        }
      }
      Drill => {
        a.choices[1] = 0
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
    80 => a.play(s)
    81 | 82 => {
      a.playing = false
      a.seek(
        s,
        (a.frame + (if i == 81 { -1 } else { 1 }))
        .max(0)
        .min(a.samples.length() - 1),
      )
    }
    7 => {
      let (report, _) = a.recipe().review(timeline=s.design.timeline)
      s.report(".stock.json", report.stringify(indent=2) + "\n")
    }
    6 => {
      a.reset(s)
      let (_, pattern) = a.recipe().review(timeline=s.design.timeline)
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
        if a.choices[0] > 0 {
          let g = Gauge::TravelLimit(a.study(s))
          let d = s.design
          let checks = d.timeline.gauges.unwrap_or([])
          guard !checks.contains(g) else { fail("Already saved in Results") }
          let next = rebuild(
            { ..d.timeline, gauges: Some(checks + [g]), },
            Some(d),
          )
          a.result = next.findings.last().unwrap().label(s)
          s.draft = Some(next)
          return
        }
        a.samples = s.design.trajectory(
          a.index(0),
          a.index(1),
          a.number(2),
          a.index(3) + 1,
        )
        let contacts = a.samples.filter(r => {
          r.pairs.any(p => !(p.distance.contact is Separated))
        })
        a.result = contacts.length().to_string() +
          s.l(" contact samples", " 个接触采样点")
        return
      }
      let d = a.build(s)
      let part = if a.op == Components {
        if a.choices[0] == 6 {
          0
        } else if a.choices[0] < 3 {
          d.parts.length() - 1
        } else {
          d.parts.length() - d.timeline.copies().length() + a.index(1)
        }
      } else if a.op == Replicate && a.choices[1] == 0 {
        if a.editing is Some(i) {
          d.parts.search_by(p => p.id == d.timeline.steps[i].part).unwrap()
        } else {
          d.parts.length() - 1
        }
      } else if a.op == Surfaces {
        if a.editing is Some(_) {
          s.tree
        } else {
          d.parts.length() - 1
        }
      } else if a.op == Routes && a.choices[0] < 2 && a.editing is None {
        d.parts.length() - 1
      } else if (a.op.shop() || a.op == Routes) && a.editing is Some(_) {
        s.tree
      } else if a.op is (Member | Flange | Library) {
        d.parts.length() - 1
      } else if a.op == Solid && a.choices[1] == 0 {
        d.parts.length() - 1
      } else {
        a.picks.get(0).map(p => p.part).unwrap_or(s.tree)
      }
      a.result = if a.op == Surfaces && a.choices[0] >= 4 && a.choices[0] != 11 {
        s.l("Open sheets · ", "开放曲面 · ") +
        d.timeline.nets().length().to_string()
      } else if a.op == Construct {
        s.l("Work plane · Sketch ", "构造平面 · 草图 ") +
        (if a.number(5) == 0 {
          d.timeline.sketches().length()
        } else {
          a.index(5) + 1
        }).to_string()
      } else if a.op == Surfaces &&
        a.choices[0] == 2 &&
        d.timeline.steps[a.editing.unwrap_or(d.timeline.cursor - 1)].op
        is Skin(patch) {
        patch.surfaces(d.timeline).1
      } else if a.op.checking() {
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
        if a.op == Construct {
          s.open_pad(
            if a.number(5) == 0 {
              d.timeline.sketches().length() - 1
            } else {
              a.index(5)
            },
          )
        }
        if (a.op == Replicate && a.choices[1] == 0 && a.editing is None) ||
          (a.op == Solid && a.choices[1] == 0) ||
          (
            a.op is (Member | Flange | Library | Surfaces) &&
            a.editing is None &&
            d.parts.length() > 0 &&
            (a.op != Surfaces || a.choices[0] < 4 || a.choices[0] == 11)
          ) ||
          (a.op == Routes && a.choices[0] < 2 && a.editing is None) {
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
  if a.op == Travel && !a.samples.is_empty() {
    match k {
      32 => {
        a.command(s, 80)
        return
      }
      1073741904 => {
        a.command(s, 81)
        return
      }
      1073741903 => {
        a.command(s, 82)
        return
      }
      _ => ()
    }
  }
  if a.op == SurveyModel &&
    a.choices[1] == 5 &&
    (k == 1073741906 || k == 1073741905) {
    a.values[0] = (a.number(0) +
    (if k == 1073741906 { s.snap } else { -s.snap })).to_string()
    a.command(s, 1)
    return
  }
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
  if a.op == Drill &&
    a.input == 0 &&
    ((k >= 48 && k <= 57) || k == 45 || k == 46 || k == 8 || k == 127) {
    a.choices[1] = 0
  }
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
