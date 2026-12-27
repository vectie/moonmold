///|
fn local_profile(nodes : Array[Knot], z : Double) -> LoftStation {
  { nodes: nodes.copy(), sketch: None, seam: nodes[0].id, z, }
}

///|
fn SectionEditor::linked_section(e : SectionEditor) -> Int32? {
  if e.station > 0 &&
    e.current().form.loft_data() is Some((rows, _)) &&
    rows.get(e.station - 1) is Some(r) {
    r.sketch
  } else {
    None
  }
}

///|
fn SectionEditor::show_station(e : SectionEditor, i : Int32) -> Unit {
  e.station = i
  e.active = 0
  e.render()
}

///|
fn SectionEditor::loft_fields(
  e : SectionEditor,
  rows : Array[LoftStation],
  bends : Array[GuideBend],
) -> Unit {
  let s = e.current()
  let group = el(e.fields, "div", "", "geo-group")
  let heights = [0.0] + rows.map(r => r.z)
  let spatial = s.form is PathLoft(_, _, _)
  let total = heights[rows.length()]
  fn position(z : Double) -> String {
    if spatial {
      snap(z / total * 100).to_string() + "%"
    } else {
      z.to_string() + " mm"
    }
  }
  fn label(i : Int32) -> String {
    "#" + (i + 1).to_string()
  }
  let station = e.station
  section_choices(
    group,
    l("Edit section", "编辑截面"),
    heights.mapi((i, z) => label(i) + " · " + position(z)),
    station,
    i => e.show_station(i),
  )
  let mut live = bends
  fn change(next : Array[LoftStation], guides : Array[GuideBend]) {
    live = guides
    e.update({
      ..e.current(),
      form: e.current().form.with_loft(next, guides),
      suggestion: None,
    })
  }
  if station > 0 && rows.get(station - 1) is Some(row) {
    let sources = [(0, l("Local outline", "独立轮廓"))]
    for i in 0..<e.index {
      let prev = e.g.layers[i]
      if prev.loft_source() {
        sources.push((prev.id, prev.title()))
      }
    }
    let id = row.sketch.unwrap_or(0)
    if !sources.any(p => p.0 == id) {
      sources.push((id, l("Missing g", "缺失 g") + id.to_string()))
    }
    let pair = el(group, "div", "", "ft-pair")
    section_choices(
      pair,
      l("Section profile", "截面轮廓"),
      sources.map(p => p.1),
      sources.search_by(p => p.0 == id).unwrap_or(0),
      fn(i) {
        let key = sources[i].0
        let link = if key == 0 { None } else { Some(key) }
        let nodes = if link is Some(k) {
          guard e.g.layers.search_by(r => r.id == k) is Some(j) else { return }
          e.g.layers[j].nodes
        } else {
          row.nodes
        }
        rows[station - 1] = {
          ..rows[station - 1],
          sketch: link,
          seam: nodes[0].id,
        }
        e.active = 0
        change(rows, live)
        e.render()
      },
    )
    if spatial && station == rows.length() {
      el(pair, "small", l("Path end · 100%", "路径终点 · 100%"), "")
      |> ignore
    } else {
      section_num(
        pair,
        if spatial {
          l("Position %", "位置 %")
        } else {
          l("Height mm", "高度 mm")
        },
        if spatial {
          snap(row.z / total * 100)
        } else {
          row.z
        },
        fn(n) {
          let z = if spatial { total * n / 100 } else { n }
          rows[station - 1] = { ..rows[station - 1], z, }
          change(rows, live)
          let option = call(group, "querySelector", [v("select option:checked")])
          set(option, "textContent", v(label(station) + " · " + position(z)))
        },
      )
    }
    let nodes = if row.sketch is Some(k) &&
      e.g.layers.search_by(r => r.id == k) is Some(i) {
      e.g.layers[i].nodes
    } else {
      row.nodes
    }
    let picks = nodes.map(p => p.id)
    if !picks.contains(row.seam) {
      picks.push(row.seam)
    }
    section_choices(
      group,
      l("Align start to", "对齐起点"),
      picks.map(id => {
        (if nodes.any(p => p.id == id) { "" } else { l("Missing ", "缺失 ") }) +
        "P" +
        id.to_string()
      }),
      picks.search_by(p => p == row.seam).unwrap_or(0),
      fn(i) {
        rows[station - 1] = { ..rows[station - 1], seam: picks[i], }
        change(rows, live)
      },
    )
    if row.sketch is Some(k) {
      el(
        group,
        "small",
        l("Uses sketch coordinates from g", "引用草图坐标，来源 g") +
        k.to_string(),
        "",
      )
      |> ignore
      if e.g.layers.search_by(r => r.id == k) is Some(i) && i < e.index {
        button(group, l("Edit source sketch", "编辑源草图"), fn() {
          e.select_layer(i)
        })
        |> ignore
      }
    }
  }
  let buttons = el(group, "div", "", "geo-buttons")
  if rows.length() < 63 {
    button(buttons, l("Add section", "添加截面"), fn() {
      let last = rows[rows.length() - 1]
      rows.push({ ..last, nodes: last.nodes.copy(), z: last.z + 24, })
      change(rows, live)
      e.show_station(rows.length())
    })
    |> ignore
  }
  if rows.length() > 1 {
    button(buttons, l("Remove last", "移除末段"), fn() {
      ignore(rows.pop())
      e.station = station.min(rows.length())
      e.active = 0
      e.span = e.span.min(rows.length())
      change(rows, live.filter(b => b.span <= rows.length()))
      e.render()
    })
    |> ignore
  }
  let rail = el(e.fields, "div", "", "geo-group")
  let selectors = el(rail, "div", "", "ft-pair")
  let ids = s.nodes.map(p => p.id)
  if !ids.contains(e.guide) {
    e.guide = ids[0]
  }
  let key = e.guide
  let span = e.span
  section_choices(
    selectors,
    l("Guide from", "导线起点"),
    ids.map(id => "P" + id.to_string()),
    ids.search_by(id => id == key).unwrap_or(0),
    fn(i) {
      e.guide = ids[i]
      e.render()
    },
  )
  section_choices(
    selectors,
    l("Span", "区间"),
    rows.mapi((i, _) => label(i) + " → " + label(i + 1)),
    span - 1,
    fn(i) {
      e.span = i + 1
      e.render()
    },
  )
  let mut bend = e.selected_bend(bends)
  let pair = el(rail, "div", "", "ft-pair")
  fn offset(b : GuideBend) {
    bend = b
    if e.current().form.loft_data() is Some((stations, existing)) {
      change(stations, replace_bend(existing, b))
    }
  }
  section_num(pair, l("Midpoint ΔX mm", "中点 ΔX mm"), bend.dx, fn(dx) {
    offset({ ..bend, dx, })
  })
  section_num(pair, l("Midpoint ΔY mm", "中点 ΔY mm"), bend.dy, fn(dy) {
    offset({ ..bend, dy, })
  })
  el(rail, "small", "", "loft-reading") |> ignore
  let resets = el(rail, "div", "", "geo-buttons")
  button(resets, l("Reset guide", "重置导线"), fn() {
    if e.current().form.loft_data() is Some((stations, existing)) {
      change(stations, existing.filter(b => b.vertex != key))
      e.render()
    }
  })
  |> ignore
  if bends.any(b => !ids.contains(b.vertex)) {
    button(resets, l("Remove missing guides", "移除缺失的导线"), fn() {
      change(rows, live.filter(b => ids.contains(b.vertex)))
      e.render()
    })
    |> ignore
  }
  e.path_fields()
  e.edit_assistant(
    if spatial {
      "path_loft"
    } else {
      "guided"
    },
    l("Ask AI to edit the loft", "让 AI 修改放样"),
    l(
      "Guide P1, span 1, ΔX 3 mm, ΔY 0 mm", "导线 P1，第 1 段，ΔX 3 mm，ΔY 0 mm",
    ),
    "/api/design/freeform",
    "moonmold.freeform-plan.v1",
    freeform_suggestion,
  )
}
