///|
// Author the cell keys only. The owner supplies the solved arrangement,
// including any measured dimensions that came from other occurrences.
#derive(Eq, FromJson, ToJson)
priv struct RegionUse {
  sketch : Int32
  selected : Array[String]
}

///|
fn Section::has_regions(s : Section) -> Bool {
  s.drawing is Some(_) || s.reuse is Some(_)
}

///|
fn SectionEditor::display_drawing(e : SectionEditor) -> Drawing? {
  let s = e.current()
  guard s.reuse is Some(r) else { return s.drawing }
  for i in 0..<e.index {
    let owner = e.g.layers[i]
    if owner.id == r.sketch && owner.drawing is Some(d) {
      return Some({ ..d, selected: r.selected, })
    }
  }
  None
}

///|
fn SectionEditor::select_regions(
  e : SectionEditor,
  keys : Array[String],
) -> Unit {
  let s = e.current()
  if s.reuse is Some(r) {
    e.change_drawing({ ..s, reuse: Some({ ..r, selected: keys, }), })
  } else if s.drawing is Some(d) {
    e.change_drawing({ ..s, drawing: Some({ ..d, selected: keys, }), })
  }
}

///|
fn shared_section(
  id : Int32,
  mode : Combine,
  owner : Int32,
  keys : Array[String],
) -> Section {
  {
    ..new_section(id, mode),
    anchor: "g" + owner.to_string() + (if mode is Common { "" } else { ".end" }),
    cursor: 1,
    nodes: [],
    form: Prism(2, 0),
    reuse: Some({ sketch: owner, selected: keys.copy(), }),
    links: if mode is Remove {
      Some({ ..Links::new(), reverse: true, })
    } else {
      None
    },
  }
}

///|
fn SectionEditor::shared_fields(e : SectionEditor) -> Unit {
  let s = e.current()
  if s.drawing is Some(d) {
    let box = el(e.fields, "details", "", "geo-datum")
    el(box, "summary", l("Reuse sketch", "复用草图"), "") |> ignore
    let body = el(box, "div", "", "geo-stack sketch-start")
    el(
      body,
      "small",
      l(
        "Use this sketch in another operation. Select its regions independently.",
        "添加关联操作，单独选择要使用的草图区域。",
      ),
      "",
    )
    |> ignore
    let row = el(body, "div", "", "sketch-row")
    for mode in [Add, Remove, Common] {
      let b = button(row, combine_name(mode), fn() {
        if e.g.layers.length() >= 24 {
          return
        }
        let next = shared_section(e.g.next, mode, s.id, d.selected)
        e.g.layers.push(next)
        e.g.next += 1
        e.select_layer(e.g.layers.length() - 1)
      })
      set(b, "disabled", v(e.g.layers.length() >= 24))
    }
  } else if s.reuse is Some(r) {
    let row = el(e.fields, "div", "", "geo-stack")
    let owners = e.g.layers[:e.index]
      .to_owned()
      .filter(o => o.drawing is Some(_))
    if owners.is_empty() {
      el(
        row,
        "small",
        l(
          "Restore the earlier sketch or remove this operation.", "请恢复原草图或移除此操作。",
        ),
        "",
      )
      |> ignore
      return
    }
    let found = owners.search_by(o => o.id == r.sketch)
    let options = owners.map(o => "g" + o.id.to_string())
    options.push(l("Choose sketch", "选择草图"))
    section_choices(
      row,
      l("Source sketch", "源草图"),
      options,
      found.unwrap_or(owners.length()),
      fn(i) {
        guard owners.get(i) is Some(o) else {
          e.render()
          return
        }
        let current = e.current()
        let prev = "g" + r.sketch.to_string()
        let tag = "g" + o.id.to_string()
        let anchor = if current.anchor == prev {
          tag
        } else if current.anchor == prev + ".end" {
          tag + ".end"
        } else {
          current.anchor
        }
        if r.sketch != o.id {
          e.change_drawing({
            ..current,
            anchor,
            reuse: Some({
              sketch: o.id,
              selected: o.drawing.unwrap().selected.copy(),
            }),
          })
        }
      },
    )
    if found is Some(_) &&
      e.g.layers.search_by(o => o.id == r.sketch) is Some(i) {
      button(
        row,
        l("Edit source sketch", "编辑源草图") + " g" + r.sketch.to_string(),
        fn() { e.select_layer(i) },
      )
      |> ignore
    }
  }
}
