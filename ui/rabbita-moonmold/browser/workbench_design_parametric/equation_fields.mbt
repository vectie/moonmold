///|
fn relation_names() -> Array[String] {
  [
    l("Distance", "距离"),
    l("Horizontal", "水平"),
    l("Vertical", "竖直"),
    l("Equal length", "等长"),
    l("Parallel", "平行"),
    l("Perpendicular", "垂直"),
  ]
}

///|
fn vertex_name(i : Int32) -> String {
  "P" + i.to_string()
}

///|
fn Equation::description(r : Equation) -> String {
  fn chord(i : Int32, j : Int32) -> String {
    vertex_name(i) + "–" + vertex_name(j)
  }
  let names = relation_names()
  match r {
    Spacing(i, j, _) => names[0] + " · " + chord(i, j)
    Horizontal(i, j) => names[1] + " · " + chord(i, j)
    Vertical(i, j) => names[2] + " · " + chord(i, j)
    Equal(i, j, k, m) | ParallelChords(i, j, k, m) | NormalChords(i, j, k, m) => {
      let idx = match r {
        Equal(_, _, _, _) => 3
        ParallelChords(_, _, _, _) => 4
        _ => 5
      }
      names[idx] + " · " + chord(i, j) + " / " + chord(k, m)
    }
  }
}

///|
fn SectionEditor::equation_fields(e : SectionEditor, group : V) -> Unit {
  let s = e.current()
  if e.station > 0 || s.nodes.length() < 2 {
    return
  }
  let sys = match s.system {
    Some(x) => x.copy()
    None => System::empty()
  }
  let panel = el(group, "details", "", "geo-datum")
  let name = l("Sketch constraints", "草图约束")
  el(panel, "summary", name + " · " + sys.rules.length().to_string(), "")
  |> ignore
  set(panel, "open", v(s.system is Some(_)))
  let box = el(panel, "div", "", "geo-stack")
  let id = s.nodes[e.active].id
  fn save(redraw : Bool) {
    let system = if sys.free.is_empty() && sys.rules.is_empty() {
      None
    } else {
      Some(sys)
    }
    e.g.layers[e.index] = { ..e.current(), system, }
    if redraw {
      e.render()
    } else {
      e.refresh()
    }
  }
  el(
    box,
    "small",
    l(
      "Choose which offsets the solver may adjust. U and V remain starting values.",
      "选择允许求解器调整的偏移量。U、V 保留为初始值。",
    ),
    "",
  )
  |> ignore
  let u = sys.free.contains(U(id))
  let v_free = sys.free.contains(V(id))
  section_choices(
    box,
    l("Adjustable", "可调整") + " · " + vertex_name(id),
    [l("None", "无"), "U", "V", "U + V"],
    (if u { 1 } else { 0 }) + (if v_free { 2 } else { 0 }),
    fn(i) {
      sys.free.retain(x => x != U(id) && x != V(id))
      if i == 1 || i == 3 {
        sys.free.push(U(id))
      }
      if i >= 2 {
        sys.free.push(V(id))
      }
      save(true)
    },
  )
  let pair = el(box, "div", "", "ft-pair")
  let mut kind = 0
  let mut target = (e.active + 1) % s.nodes.length()
  section_choices(pair, l("Relation", "关系"), relation_names(), 0, fn(i) {
    kind = i
  })
  section_choices(
    pair,
    l("Reference point", "参考点"),
    s.nodes.map(p => vertex_name(p.id)),
    target,
    fn(i) { target = i },
  )
  el(
    box,
    "small",
    l(
      "Length and direction rules compare the outgoing chords at both points.", "等长、平行与垂直比较两点各自出边的弦。",
    ),
    "",
  )
  |> ignore
  button(box, l("Add relation", "添加关系"), fn() {
    let peer = s.nodes[target].id
    let a = s.nodes[(e.active + 1) % s.nodes.length()].id
    let b = s.nodes[(target + 1) % s.nodes.length()].id
    let rule = match kind {
      1 => Horizontal(id, peer)
      2 => Vertical(id, peer)
      3 => Equal(id, a, peer, b)
      4 => ParallelChords(id, a, peer, b)
      5 => NormalChords(id, a, peer, b)
      _ => {
        let pts = e.current().solve_profile() catch { _ => return }
        Spacing(
          id,
          peer,
          snap(pts.points[e.active].minus(pts.points[target]).norm()),
        )
      }
    }
    sys.rules.push(rule)
    save(true)
  })
  |> ignore
  for i, r in sys.rules {
    let row = el(box, "div", "", "geo-buttons")
    let num = "#" + (i + 1).to_string()
    el(row, "small", num + " · " + r.description(), "") |> ignore
    button(row, l("Remove ", "移除 ") + num, fn() {
      ignore(sys.rules.remove(i))
      save(true)
    })
    |> ignore
    if r is Spacing(a, b, d) {
      section_num(box, l("Distance ", "距离 ") + num, d, fn(n) {
        sys.rules[i] = Spacing(a, b, n)
        save(false)
      })
    }
  }
  if s.system is Some(_) {
    button(box, l("Clear constraints", "清除约束"), fn() {
      e.g.layers[e.index] = { ..e.current(), system: None, }
      e.render()
    })
    |> ignore
  }
}
