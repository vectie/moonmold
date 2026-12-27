///|
fn SectionEditor::edge_fields(
  e : SectionEditor,
  op : @brep.Edit,
  size : Double,
  others : Array[@brep.Reference],
) -> Unit {
  let s = e.current()
  let panel = el(e.fields, "div", "", "geo-stack direct-panel")
  let key = support(s.anchor) catch { _ => return }
  let fillet = op is Fillet(_, _)
  let variable = op is VaryRadius(_, _, _)
  let mut middle = if op is VaryRadius(_, m, _) { m } else { size }
  let mut last = if op is VaryRadius(_, _, b) { b } else { size }
  let mut amount = size
  fn profile(anchor : String, refresh : Bool) {
    e.g.layers[e.index] = direct_layer(
      s.id,
      anchor,
      VaryRadius(amount, middle, last),
    )
    if refresh {
      e.render()
    } else {
      e.refresh()
    }
  }
  fn revise(
    anchor : String,
    round : Bool,
    keys : Array[@brep.Reference],
    refresh : Bool,
  ) {
    let change : @brep.Edit = if round {
      Fillet(amount, keys)
    } else {
      Chamfer(amount, keys)
    }
    e.g.layers[e.index] = direct_layer(s.id, anchor, change)
    if refresh {
      e.render()
    } else {
      e.refresh()
    }
  }
  let names = [l("Fillet", "圆角"), l("Chamfer", "倒角")]
  if others.is_empty() {
    names.push(l("Variable fillet", "变半径圆角"))
  }
  section_choices(
    panel,
    l("Edge treatment", "边处理"),
    names,
    if variable {
      2
    } else if fillet {
      0
    } else {
      1
    },
    fn(i) {
      if i == 2 {
        profile(s.anchor, true)
      } else {
        revise(s.anchor, i == 0, others, true)
      }
    },
  )
  let input = field(
    panel,
    if variable {
      l("Start radius mm", "起点半径 mm")
    } else if fillet {
      l("Radius mm", "半径 mm")
    } else {
      l("Setback mm", "退距 mm")
    },
    size,
  )
  set(
    input,
    "oninput",
    v(fn() {
      amount = num(input)
      if variable {
        profile(s.anchor, false)
      } else {
        revise(s.anchor, fillet, others, false)
      }
    }),
  )
  if variable {
    let row = el(panel, "div", "", "ft-pair")
    let m = field(row, l("Midpoint mm", "中点半径 mm"), middle)
    let b = field(row, l("End radius mm", "终点半径 mm"), last)
    set(
      m,
      "oninput",
      v(fn() {
        middle = num(m)
        profile(s.anchor, false)
      }),
    )
    set(
      b,
      "oninput",
      v(fn() {
        last = num(b)
        profile(s.anchor, false)
      }),
    )
  }
  let source = e.prefix() catch { _ => return }
  guard source.0 is Some(shape) else { return }
  let body = @scene.boundary(shape) catch { _ => return }
  let view = face_view(e, key, body) catch { _ => return }
  e.surgery = Some(view)
  fn pick(replace : Bool) {
    pick_support(
      e.g.id,
      fn() { shape },
      if replace {
        s.anchor
      } else {
        ""
      },
      fn(k) {
        let next = support(k) catch { _ => return }
        if others.contains(next.reference) || next.reference == key.reference {
          set(
            e.status,
            "textContent",
            v(l("Edge already selected", "已选择此边")),
          )
          return
        }
        if variable {
          profile(k, true)
        } else if replace {
          revise(k, fillet, others, true)
        } else {
          revise(s.anchor, fillet, others + [next.reference], true)
        }
      },
      edges_only=true,
    )
  }
  el(panel, "strong", anchor_label(s.anchor), "") |> ignore
  let controls = el(panel, "div", "", "ft-pair")
  button(controls, l("Replace edge", "换边"), fn() { pick(true) }) |> ignore
  if variable {
    el(
      panel,
      "small",
      l(
        "Use a straight edge between perpendicular planes. The middle radius applies halfway along it.",
        "选择两垂直平面之间的直边，中点半径作用于边长的一半处。",
      ),
      "",
    )
    |> ignore
    e.face_assistant(key, op)
    return
  }
  button(controls, l("Add edge", "添加边"), fn() { pick(false) }) |> ignore
  for i, target in others {
    let row = el(panel, "div", "", "geo-stack")
    el(row, "small", owner_label(target), "") |> ignore
    button(row, l("Remove edge ", "移除边 ") + (i + 2).to_string(), fn() {
      let next = others.copy()
      ignore(next.remove(i))
      revise(s.anchor, fillet, next, true)
    })
    |> ignore
  }
  el(
    panel,
    "small",
    l(
      "Select meeting edges together. A circular selection follows the complete rim.",
      "相交边请同时选取，选择圆弧将处理整个圆周。",
    ),
    "",
  )
  |> ignore
  e.face_assistant(key, op)
}
