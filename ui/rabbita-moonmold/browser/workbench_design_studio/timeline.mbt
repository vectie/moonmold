///|
// The farthest redo snapshot already contains every intermediate prefix.
// No second feature graph or history is stored.
fn timeline(
  panel : V,
  doc : V,
  redo : V,
  jump : V,
  selection : V,
  submit : V,
  allowed : V,
) -> Unit {
  let ui = prop(api_bindings, "dependency_9")
  let model = prop(api_bindings, "dependency_7")
  let ops = prop(api_bindings, "dependency_14")
  let state = prop(doc, "state")
  let log = prop(doc, "log")
  let past = entries(coalesce(prop(log, "chapters"), () => sequence([])))
  let now = scalar(prop(log, "changes"), "length").to_int()
  let tip = if truthy(opt(redo, "0")) { @host.get(redo, "0.log") } else { log }
  let section = invoke(prop(ui, "section"), [panel])
  put(section, "className", v("d-section d-timeline")) |> ignore
  fn l(en : String, zh : String) -> String {
    @host.string(invoke(prop(ui, "local"), [v(en), v(zh)]))
  }
  fn add(p : V, tag : String, label : String, cls : String) -> V {
    invoke(prop(ui, "element"), [p, v(tag), v(label), v(cls)])
  }
  fn labels(chapter : V) -> Array[String] {
    let previous : Map[String, V] = Map([])
    let result = []
    for i, row in entries(prop(chapter, "changes")) {
      let names = []
      for a in entries(prop(row, "actions")) {
        let kind = @host.text(a, "kind")
        let id = if truthy(prop(a, "id")) { @host.text(a, "id") } else { "" }
        let key = id +
          "/" +
          (if kind is ("featureTree" | "memberFeatures" | "assistedFeatures") {
            "tree"
          } else {
            kind
          })
        let label = @host.string(
          invoke(prop(ops, "actionLabel"), [
            a,
            previous.get(key).unwrap_or(undef()),
          ]),
        )
        previous[key] = a
        names.push(
          (if id == "" { "" } else { id + " " }) +
          (if label == "" {
            @host.string(invoke(prop(ui, "fieldName"), [prop(a, "kind")]))
          } else {
            label
          }),
        )
      }
      result.push("r" + (i + 1).to_string() + " · " + names.join(", "))
    }
    result
  }
  add(
    section,
    "h3",
    l("Model timeline", "建模时间线") + " · r" + now.to_string(),
    "",
  )
  |> ignore
  if truthy(selection) && same(prop(state, "type"), v("scene")) {
    let item = invoke(prop(model, "occurrence"), [state, selection])
    let def = call(invoke(prop(model, "definitions"), [state]), "get", [
      prop(item, "part"),
    ])
    let live = add(section, "div", "", "d-steps")
    invoke(prop(ops, "mountSteps"), [
      live, def, selection, allowed, submit, state,
    ])
    |> ignore
    if truthy(prop(live, "childElementCount")) {
      let title = add(
        section,
        "h4",
        l("Edit steps", "编辑步骤") + " · " + @host.string(selection),
        "",
      )
      call(section, "insertBefore", [title, live]) |> ignore
    }
  }
  let rows = labels(tip)
  if now < rows.length() {
    add(
      section,
      "p",
      l(
        "Later revisions are available until you apply a new edit. Save keeps the current revision.",
        "应用新修改后将舍弃后续修订。保存仅保留截至当前的修订。",
      ),
      "",
    )
    |> ignore
  }
  let list = add(section, "div", "", "d-revisions")
  for i = rows.length(); i >= 0; i = i - 1 {
    let label = if i > 0 {
      rows[i - 1]
    } else if past.length() > 0 {
      l("Chapter start", "章节起点")
    } else {
      l("Original", "原版")
    }
    let caption = if i > now {
      l("Redo · ", "重做 · ") + label
    } else {
      label
    }
    let b = invoke(prop(ui, "button"), [
      list,
      v(caption),
      v(fn() { invoke(jump, [v(i)]) |> ignore }),
    ])
    put(b, "disabled", v(i == now)) |> ignore
    call(b, "setAttribute", [v("data-revision"), v(i)]) |> ignore
    if i == now {
      call(b, "setAttribute", [v("aria-current"), v("step")]) |> ignore
    }
  }
  for i, chapter in past {
    let box = add(section, "details", "", "")
    add(
      box,
      "summary",
      l("Chapter ", "章节 ") +
      (i + 1).to_string() +
      l(" · archived", " · 已归档"),
      "",
    )
    |> ignore
    put(
      box,
      "ontoggle",
      v(fn() {
        if !truthy(prop(box, "open")) {
          return
        }
        put(box, "ontoggle", undef()) |> ignore
        for label in labels(chapter) {
          add(box, "p", label, "") |> ignore
        }
        add(
          box,
          "p",
          l("Previous design SHA-256 ", "上一设计 SHA-256 ") +
          @host.text(chapter, "previous"),
          "",
        )
        |> ignore
      }),
    )
    |> ignore
  }
}
