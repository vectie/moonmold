///|
fn SectionEditor::edit_transition(
  e : SectionEditor,
  op : (TransitionSpec) -> TransitionSpec,
  render~ : Bool = false,
) -> Unit {
  let s = e.current()
  guard s.form is Transition(spec) else { return }
  e.update({ ..s, form: Transition(op(spec)), suggestion: None, })
  if render {
    e.render()
  }
}

///|
fn SectionEditor::bridge_trims(
  e : SectionEditor,
) -> Array[(String, Trim)] raise {
  let s = e.current()
  if e.compiler.values.get(s.id) is Some(value) && value.source == s {
    return value.trims
  }
  let trims = []
  ignore(s.samples(trims~))
  trims
}

///|
fn SectionEditor::save_sheet(e : SectionEditor, p : V) -> Unit {
  button(p, l("Save open sheet", "保存开放曲面"), fn() {
    try {
      let s = e.current()
      let form = if s.form.trim_links().is_empty() {
        s.form
      } else {
        e.compiler.resolve_trims(s.form, e.transition_frame())
      }
      guard form.freeform(e.bridge_trims()) is SheetSkin(sheet, _, _) else {
        fail("Select an open sheet")
      }
      dom("download", [
        v("g" + s.id.to_string() + ".sheet.json"),
        v(Json(sheet).stringify()),
      ])
      |> ignore
    } catch {
      err => set(e.status, "textContent", v(message(err)))
    }
  })
  |> ignore
}

///|
fn read_parent(raw : String) -> @brep.Sheet raise {
  let data = @json.parse(raw)
  let sheet : @brep.Sheet = @json.from_json(data)
  guard Json(sheet) == data else { fail("Choose an open sheet recipe") }
  ignore(sheet.face())
  sheet
}

///|
fn SectionEditor::parent_file(e : SectionEditor, body : V, end : Bool) -> Unit {
  let file = el(body, "input", "", "bridge-input")
  set(file, "type", v("file"))
  set(file, "hidden", v(true))
  set(file, "accept", v(".json"))
  set(file, "ariaLabel", v(l("Open sheet JSON", "开放曲面 JSON")))
  let load = button(body, l("Load open sheet", "载入开放曲面"), fn() {
    call_void(file, "click", [])
  })
  let note = el(body, "small", "", "")
  set(note, "role", v("status"))
  set(
    file,
    "onchange",
    v(fn() -> V {
      let f = get(file, "files.0")
      if !exists(f) {
        return undef()
      }
      set(file, "value", v(""))
      set(load, "disabled", v(true))
      set(
        note,
        "textContent",
        v(l("Reading sheet…", "正在读取曲面…")),
      )
      let current = e.current().freeze()
      @host.promise(() => {
        let input = @host.wrap_async(() => @host.wait(() => call(f, "text", [])))
        let sheet = try {
          guard input is Ok(raw) else { fail("Cannot read sheet") }
          Some(read_parent(string(raw)))
        } catch {
          _ => None
        }
        set(load, "disabled", v(false))
        guard e.current() == current && e.bridge_end == end else {
          set(
            note,
            "textContent",
            v(
              l(
                "The design changed. Choose the sheet again.", "设计已改变，请重新选择曲面。",
              ),
            ),
          )
          return undef()
        }
        guard sheet is Some(s) else {
          set(
            note,
            "textContent",
            v(
              l(
                "Choose a valid open .sheet.json file. The previous sheet is still active.",
                "请选择有效的开放曲面 .sheet.json 文件。原曲面仍然有效。",
              ),
            ),
          )
          return undef()
        }
        e.edit_transition(
          spec => {
            let p = spec.port(end)
            spec.replace(end, {
              ..p,
              live: None,
              parent: Some(s),
              shift: vec(0, 0, 0),
            })
          },
          render=true,
        )
        undef()
      })
    }),
  )
}

///|
fn SectionEditor::select_trim(
  e : SectionEditor,
  end : Bool,
  name : String,
  edge : Int32,
) -> Unit {
  e.bridge_end = end
  if e.current().form is Transition(current) &&
    current.port(end).live is Some(link) {
    try {
      let hit = e.compiler.trim_face(link.face, e.transition_frame())
      let key = hit.edge_key(link.face, name, edge)
      e.edit_transition(
        spec => spec.replace(end, { ..spec.port(end), live: Some(key), }),
        render=true,
      )
    } catch {
      err => set(e.status, "textContent", v(message(err)))
    }
    return
  }
  e.edit_transition(
    spec => {
      let p = spec.port(end)
      spec.replace(end, { ..p, join: { ..p.join, loop_name: name, edge, }, })
    },
    render=true,
  )
}

///|
fn SectionEditor::transition_fields(
  e : SectionEditor,
  s : TransitionSpec,
) -> Unit {
  let end = e.bridge_end
  let p = s.port(end)
  let displayed = e.display_port(p)
  let j = displayed.join
  fn edit(f : (BridgeEnd) -> BridgeEnd) {
    e.edit_transition(spec => spec.replace(end, f(spec.port(end))))
  }
  fn update_join(f : (@brep.TrimJoin) -> @brep.TrimJoin) {
    edit(a => { ..a, join: f(a.join), })
  }
  if !e.bridge_sketch {
    let status = el(e.fields, "div", "", "geo-stack bridge-result")
    set(status, "role", v("status"))
  }
  button(
    e.fields,
    if e.bridge_sketch {
      l("Show blend", "查看过渡面")
    } else {
      l("Edit footprint", "编辑基准轮廓")
    },
    fn() {
      e.bridge_sketch = !e.bridge_sketch
      e.render()
    },
  )
  |> ignore
  let row = el(e.fields, "div", "", "ft-pair")
  section_choices(
    row,
    l("Parent", "父曲面"),
    [l("1 · Start", "1 · 起点"), l("2 · Finish", "2 · 终点")],
    if end {
      1
    } else {
      0
    },
    fn(k) {
      e.bridge_end = k == 1
      e.render()
    },
  )
  section_num(row, l("Thickness (mm)", "厚度（mm）"), s.thickness, fn(d) {
    e.edit_transition(a => { ..a, thickness: d, })
  })
  let edge_list : Array[(String, Int32)] = []
  if p.live is Some(link) {
    el(
      e.fields,
      "small",
      link.face.occurrence + " · " + owner_label(link.face),
      "bridge-live",
    )
    |> ignore
  }
  let physical = e.pick_port(p, displayed)
  let interval = physical.parent != displayed.parent
  if physical.parent is Some(sheet) {
    try {
      for w in sheet.face().loops {
        for i in 0..<w.edges.length() {
          edge_list.push((w.name, i))
        }
      }
    } catch {
      _ => ()
    }
  } else if p.live is None {
    for i in 0..<4 {
      edge_list.push(("rim", i))
    }
  }
  let names = edge_list.map(a => {
    let name = if a.0 == "" || (a.0 == "rim" && p.parent is None) {
      l("Rim", "外边界")
    } else {
      a.0
    }
    name + " · " + l("edge ", "边 ") + (a.1 + 1).to_string()
  })
  let current = if interval {
    -1
  } else {
    edge_list.search_by(pair => pair == (j.loop_name, j.edge)).unwrap_or(-1)
  }
  if current < 0 {
    names.push(
      if interval {
        j.loop_name + l(" · linked interval", " · 关联区间")
      } else {
        l("Choose an edge", "选择边")
      },
    )
  }
  let edge_row = el(e.fields, "div", "", "ft-pair")
  section_choices(
    edge_row,
    l("Trim edge", "裁剪边"),
    names,
    if current < 0 {
      names.length() - 1
    } else {
      current
    },
    fn(i) {
      if edge_list.get(i) is Some((name, k)) {
        e.select_trim(end, name, k)
      }
    },
  )
  section_choices(
    edge_row,
    l("Continuity", "连续性"),
    ["G0", "G1", "G2"],
    j.order,
    fn(k) {
      update_join(a => {
        ..a,
        order: k,
        scale: if a.scale > 0 {
          a.scale
        } else {
          1
        },
      })
      e.render()
    },
  )
  let line = el(e.fields, "div", "", "ft-pair")
  section_num(line, l("From %", "起始 %"), j.from_t * 100, fn(n) {
    update_join(a => { ..a, from_t: n / 100, })
  })
  section_num(line, l("To %", "结束 %"), j.to_t * 100, fn(n) {
    update_join(a => { ..a, to_t: n / 100, })
  })
  let options = el(e.fields, "div", "", "ft-pair")
  if j.order > 0 {
    section_num(options, l("Tangent scale", "切向比例"), j.scale, fn(n) {
      update_join(a => { ..a, scale: n, })
    })
  }
  button(options, l("Reverse interval", "反向区间"), fn() {
    update_join(a => { ..a, from_t: a.to_t, to_t: a.from_t, })
    e.render()
  })
  |> ignore
  if p.live is None && p.parent is None {
    let grid = el(e.fields, "div", "", "ft-pair")
    section_num(grid, l("Trim bow %", "裁剪弯度 %"), p.bow * 100, fn(n) {
      edit(a => { ..a, bow: n / 100, })
    })
    section_num(grid, l("Crown (mm)", "拱高（mm）"), p.crown, fn(n) {
      edit(a => { ..a, crown: n, })
    })
  }
  if p.live is None {
    vector_inputs(e.fields, l("Move ", "平移 "), p.shift, fn(delta) {
      edit(a => { ..a, shift: delta, })
    })
  }
  let box = el(e.fields, "details", "", "geo-datum")
  el(box, "summary", l("Source sheets", "来源曲面"), "") |> ignore
  let body = el(box, "div", "", "geo-stack")
  e.live_parent(body, end, p)
  el(
    body,
    "small",
    l(
      "Open a sheet saved from Trimmed sheet. The design keeps an editable copy in local coordinates.",
      "载入从「裁剪曲面」保存的曲面。设计中会保留局部坐标下的可编辑副本。",
    ),
    "",
  )
  |> ignore
  e.parent_file(body, end)
  button(body, l("Save selected parent", "保存选中父曲面"), fn() {
    try {
      guard e.current().form is Transition(cur) else { return }
      let pick = cur.port(end)
      let sheet = e.display_port(pick).sheet(end, e.bridge_trims())
      ignore(sheet.face())
      dom("download", [
        v(if end { "finish.sheet.json" } else { "start.sheet.json" }),
        v(Json(sheet).stringify()),
      ])
      |> ignore
    } catch {
      err => set(e.status, "textContent", v(message(err)))
    }
  })
  |> ignore
  if p.parent is Some(_) || p.live is Some(_) {
    button(body, l("Use sketch patch", "改用草图曲面"), fn() {
      edit(_ => BridgeEnd::initial(end))
      e.render()
    })
    |> ignore
  }
  e.save_sheet(body)
  e.edit_assistant(
    "trim_bridge",
    l("Ask AI to edit the blend", "让 AI 修改过渡面"),
    l("End 2 to G2 at scale 0.8", "第 2 端改为 G2，切向比例 0.8"),
    "/api/design/freeform",
    "moonmold.freeform-plan.v1",
    freeform_suggestion,
  )
}

///|
fn SectionEditor::live_parent(
  e : SectionEditor,
  body : V,
  end : Bool,
  p : BridgeEnd,
) -> Unit {
  let ids = e.compiler.peers.keys().to_array()
  ids.sort()
  if ids.is_empty() {
    return
  }
  let selected = if p.live is Some(link) {
    link.face.occurrence
  } else {
    ids[0]
  }
  let source = choice(
    body,
    l("Source part", "来源零件"),
    ids.map(id => (id, id)),
    selected,
  )
  button(body, l("Link a face", "关联零件面"), fn() {
    let id = value(source)
    guard e.compiler.peers.get(id) is Some(peer) else { return }
    pick_support(
      id,
      () => peer.shape,
      "",
      fn(key) {
        try {
          let face = support(key).reference
          ignore(e.compiler.trim_face(face, e.transition_frame()))
          e.edit_transition(
            spec => {
              let parent = spec.port(end)
              spec.replace(end, {
                ..parent,
                parent: None,
                shift: vec(0, 0, 0),
                join: { ..parent.join, loop_name: "", edge: -1, },
                live: Some({ face, edge: None, edge_count: 0, path: None, }),
              })
            },
            render=true,
          )
          set(e.fields, "scrollTop", v(0))
        } catch {
          _ =>
            set(
              e.status,
              "textContent",
              v(
                l(
                  "Choose an intact planar face or a spline face with known trims.",
                  "请选择完整的平面或具有已知裁剪边的样条面。",
                ),
              ),
            )
        }
      },
      trim_face=true,
    )
  })
  |> ignore
  el(
    body,
    "small",
    l(
      "Choose a face, then tap its edge. The blend follows changes to the part.",
      "选择零件面，再点选其边。过渡面会跟随零件更新。",
    ),
    "",
  )
  |> ignore
  if p.live is Some(_) {
    button(body, l("Keep a local copy", "转为本地副本"), fn() {
      try {
        let copy = e.compiler.resolve_port(p, e.transition_frame())
        e.edit_transition(spec => spec.replace(end, copy), render=true)
      } catch {
        err => set(e.status, "textContent", v(message(err)))
      }
    })
    |> ignore
  }
}
