///|
fn guide_panel(panel : V, state : V, part : V, preview : V, alert : V) -> V {
  let session = prop(state, "guided")
  let linked = truthy(session)
  let fields = rail_fields(parsed(prop(state, "nativeSource"))) catch {
    e => {
      ignore(invoke(alert, [v(message(e))]))
      return v(fn() { false })
    }
  }
  fn send(edit : Json) {
    ignore(invoke(preview, [native([{ "kind": "guideEdit", "edit": edit }])]))
  }
  let selected = text(session, "selected")
  let original = l("Original", "原始")
  let name = if selected == "" { original } else { selected }
  let mut pending = fn() { false }
  fn jump(section : V, label : String) {
    if linked {
      set(prop(section, "dataset"), "jump", v(label))
      set(section, "tabIndex", v(-1))
      set(section, "ariaLabel", v(label))
    }
  }
  if linked {
    let box = dom("section", [panel])
    jump(box, l("Configuration", "配置"))
    el(box, "h3", l("Configuration", "配置") + " · " + name, "") |> ignore
    let variants = @host.entries(prop(session, "rows"))
    if variants.length() > 0 {
      let options = [("", original)]
      for row in variants {
        options.push((string(row), string(row)))
      }
      let pick = choice(
        box,
        l("Select size", "选择规格"),
        options,
        selected,
      )
      let show = button(box, l("Preview configuration", "预览配置"), fn() {
        send(["Select", value(pick)])
      })
      set(show, "disabled", v(true))
      set(
        pick,
        "onchange",
        v(fn() { set(show, "disabled", v(value(pick) == selected)) }),
      )
    }
    let add = el(box, "details", "", "")
    el(add, "summary", l("Copy as new configuration", "复制为新配置"), "")
    |> ignore
    let input = dom("field", [
      add,
      v(l("Configuration ID", "配置标识")),
      v(""),
      v("text"),
    ])
    let create = button(add, l("Preview copy", "预览副本"), fn() {
      send(["CopyTo", value(input)])
    })
    set(create, "disabled", v(true))
    set(
      input,
      "oninput",
      v(fn() { set(create, "disabled", v(value(input) == "")) }),
    )
    let sizes = fields.sizes
    if !sizes.is_empty() {
      let section = dom("section", [panel])
      jump(section, l("Dimensions", "尺寸"))
      el(section, "h3", l("Dimensions", "尺寸"), "") |> ignore
      let first = sizes.search_by(s => s.0 == string(part)).unwrap_or(0)
      let names = sizes.mapi((i, s) => {
        (i.to_string(), s.0 + " / " + s.1 + " · " + size_title(s.2))
      })
      let pick = choice(
        section,
        l("Dimension", "尺寸项"),
        names,
        first.to_string(),
      )
      let x = field(section, l("Value · mm", "数值 · mm"), sizes[first].3)
      let mut index = first
      let apply = button(section, l("Preview size", "预览尺寸"), fn() {
        let (id, feature, key, _) = sizes[index]
        send([
          "Set",
          { "object": id, "feature": feature, "setting": [key, num(x)] },
        ])
      })
      pending = fn() { num(x) != sizes[index].3 }
      fn enable() {
        set(apply, "disabled", v(!pending() || !num(x).is_finite()))
      }
      enable()
      set(x, "oninput", v(enable))
      set(
        pick,
        "onchange",
        v(fn() {
          index = scalar(pick, "selectedIndex").to_int()
          set(x, "value", v(sizes[index].3))
          enable()
        }),
      )
    }
  }
  if !fields.slots.is_empty() && fields.components.length() > 1 {
    let box = dom("section", [panel])
    jump(box, l("Loft guides", "放样导轨"))
    el(box, "h3", l("Loft guides", "放样导轨"), "") |> ignore
    let links = if linked {
      @host.entries(prop(session, "links")).iter().to_array()
    } else {
      []
    }
    fn current(s : RailSlot) -> V? {
      links
      .search_by(r => {
        text(r, "target") == s.target &&
        text(r, "feature") == s.feature &&
        scalar(r, "guide") == s.guide.to_double()
      })
      .map(i => links[i])
    }
    let options = fields.slots.mapi((i, s) => {
      let suffix = match current(s) {
        Some(r) => " ← " + text(r, "edge.occurrence")
        None => ""
      }
      (
        i.to_string(),
        s.target +
        " / " +
        s.feature +
        l(" · Guide ", " · 导轨 ") +
        s.guide.to_string() +
        suffix,
      )
    })
    let first = fields.slots
      .search_by(s => s.target == string(part))
      .unwrap_or(0)
    let pick = choice(box, l("Guide", "导轨"), options, first.to_string())
    let controls = el(box, "div", "", "d-guide-fields")
    fn show() {
      call_void(controls, "replaceChildren", [])
      let s = fields.slots[scalar(pick, "selectedIndex").to_int()]
      let link = current(s)
      let parts = fields.components.filter(c => c.0 != s.target)
      let driver = match link {
        Some(r) => text(r, "edge.occurrence")
        None => parts[0].0
      }
      let source = choice(
        controls,
        l("Driving part", "驱动零件"),
        parts.map(c => (c.0, c.0)),
        driver,
      )
      if link is Some(r) {
        let edge : @brep.Reference = @json.from_json(parsed(prop(r, "edge"))) catch {
          _ => return
        }
        el(controls, "small", driver + " · " + owner_label(edge), "") |> ignore
      }
      let actions = el(controls, "div", "", "d-guide-actions")
      let choose = button(
        actions,
        if link is Some(_) {
          l("Rebind edge", "重新选择边")
        } else {
          l("Pick guide edge", "选择导轨边")
        },
        fn() {
          let (id, shape) = parts[scalar(source, "selectedIndex").to_int()]
          let bound : (@brep.Reference, @brep.Reference)? = if link is Some(r) &&
            driver == id {
            Some(
              (
                @json.from_json(parsed(prop(r, "edge"))),
                @json.from_json(parsed(prop(r, "start"))),
              ),
            ) catch {
              _ => None
            }
          } else {
            None
          }
          pick_support(
            id,
            fn() { shape },
            "",
            _ => (),
            edges_only=true,
            guide_name=s.target +
              " / " +
              s.feature +
              l(" · Guide ", " · 导轨 ") +
              s.guide.to_string() +
              " ← " +
              id,
            bound?,
            directed=fn(edge, start) {
              send([
                "Bind",
                {
                  "target": s.target,
                  "feature": s.feature,
                  "guide": s.guide,
                  "edge": Json(edge),
                  "start": Json(start),
                },
              ])
            },
          )
        },
      )
      set(choose, "className", v("primary"))
      if link is Some(_) {
        button(actions, l("Preview release", "预览解除关联"), fn() {
          send(["Release", s.target, s.feature, s.guide])
        })
        |> ignore
      }
      el(
        controls,
        "small",
        l(
          "The edge and start vertex drive the loft in every configuration.", "边和起点会驱动所有配置中的放样。",
        ),
        "",
      )
      |> ignore
    }
    set(pick, "onchange", v(show))
    show()
  }
  if linked {
    guide_drawing(panel, session, fields, pending, alert)
  }
  v(fn() { pending() })
}
