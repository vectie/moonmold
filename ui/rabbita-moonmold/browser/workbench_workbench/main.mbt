///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  invoke,
  make,
  put,
  lookup,
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  default_value,
  optional_method,
  wait,
  promise,
  scalar,
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let query_node : Ref[V] = Ref(undef())

///|
let page : Ref[V] = Ref(undef())

///|
let profile_page : Ref[V] = Ref(undef())

///|
let legacy_canvas : Ref[V] = Ref(undef())

///|
let legacy_view_row : Ref[V] = Ref(undef())

///|
let legacy_nodes : Ref[V] = Ref(undef())

///|
let app : Ref[V] = Ref(undef())

///|
let icon : Ref[V] = Ref(undef())

///|
fn detail(title : V, parent : V, arg_2 : V) -> V {
  let open_value : V = default_value(arg_2, () => v(false))
  let d : V = call(global_value("document"), "createElement", [v("details")])
  put(d, "className", v("wb-detail")) |> ignore
  put(d, "open", open_value) |> ignore
  let s : V = call(global_value("document"), "createElement", [v("summary")])
  put(s, "textContent", title) |> ignore
  let content : V = call(global_value("document"), "createElement", [v("div")])
  call(d, "append", [s, content]) |> ignore
  call(parent, "append", [d]) |> ignore
  return obj([("root", d), ("content", content)])
}

///|
fn move_value(id : V, parent : V) -> V {
  let el : V = invoke(query_node.val, [id])
  if truthy(el) {
    call(parent, "append", [el]) |> ignore
  }
  return el
}

///|
let claimed : Ref[V] = Ref(undef())

///|
fn form(id : V, title : V, panel : V, arg_3 : V) -> V {
  let open_value : V = default_value(arg_3, () => v(false))
  let mut el : V = invoke(query_node.val, [id])
  if truthy(v(!truthy(el))) {
    return undef()
  }
  ({
    el = fallback(call(el, "closest", [v("form")]), () => el)
    el
  })
  |> ignore
  if truthy(call(claimed.val, "has", [el])) {
    return undef()
  }
  call(claimed.val, "add", [el]) |> ignore
  let prefix : V = combine(
    call(id, "replace", [
      make(global_value("RegExp"), [v("-(controls|form)$"), v("")]),
      v(""),
    ]),
    v("-"),
  )
  let outputs : V = sequence([])
  for next = prop(el, "nextElementSibling")
      truthy(optional_method(opt(next, "id"), "startsWith", [prefix]))
      next = prop(next, "nextElementSibling") {
    call(outputs, "push", [next]) |> ignore
  }
  let container : V = detail(
    title,
    invoke(query_node.val, [v("wb-panel-" + string(panel))]),
    open_value,
  )
  call(
    prop(container, "content"),
    "append",
    spread([sequence([el]), v(call(global_value("Array"), "from", [outputs]))]).cast(),
  )
  |> ignore
  return container
}

///|
fn import_form(id : V, title : V, arg_2 : V) -> V {
  let open_value : V = default_value(arg_2, () => v(false))
  let mut el : V = invoke(query_node.val, [id])
  if truthy(v(!truthy(el))) {
    return undef()
  }
  ({
    el = fallback(call(el, "closest", [v("form")]), () => el)
    el
  })
  |> ignore
  call(claimed.val, "add", [el]) |> ignore
  let d : V = detail(
    title,
    invoke(query_node.val, [v("wb-imports")]),
    open_value,
  )
  call(prop(d, "content"), "append", [el]) |> ignore
  return d
}

///|
let native_status : Ref[V] = Ref(undef())

///|
let live_error : Ref[V] = Ref(undef())

///|
let current_scene : Ref[V] = Ref(undef())

///|
let current_name : Ref[V] = Ref(undef())

///|
let current_selection : Ref[V] = Ref(undef())

///|
let viewer : Ref[V] = Ref(undef())

///|
let mode : Ref[V] = Ref(undef())

///|
let graphics_failed : Ref[V] = Ref(undef())

///|
let group_nodes : Ref[V] = Ref(undef())

///|
let last_busy : Ref[V] = Ref(undef())

///|
let colors : Ref[V] = Ref(undef())

///|
let visibility : Ref[V] = Ref(undef())

///|
fn tab(name : V, arg_1 : V) -> V {
  let focus : V = default_value(arg_1, () => v(false))
  if truthy(
      prop(invoke(query_node.val, [v("wb-tab-" + string(name))]), "disabled"),
    ) {
    return undef()
  }
  for
    key in entries(
      sequence([v("object"), v("inspect"), v("tools"), v("export")]),
    ) {
    let active : V = v(same(key, name))
    let b : V = invoke(query_node.val, [v("wb-tab-" + string(key))])
    call(b, "setAttribute", [
      v("aria-selected"),
      invoke(global_value("String"), [active]),
    ])
    |> ignore
    put(b, "tabIndex", if truthy(active) { v(0) } else { v(-1.0) }) |> ignore
    put(
      invoke(query_node.val, [v("wb-panel-" + string(key))]),
      "hidden",
      v(!truthy(active)),
    )
    |> ignore
    if truthy(then_value(active, () => focus)) {
      call(b, "focus", []) |> ignore
    }
  }
  if truthy(then_value(v(same(name, v("inspect"))), () => current_scene.val)) {
    set_mode(v("wire")) |> ignore
  }
  undef()
}

///|
let labels : Ref[V] = Ref(undef())

///|
let native_downloads : Ref[V] = Ref(undef())

///|
let branch : Ref[V] = Ref(undef())

///|
fn open_file() -> V {
  let input : V = invoke(query_node.val, [
    if truthy(v(same(page.val, v("layout")))) {
      v("layout-file")
    } else if truthy(v(same(page.val, v("profile")))) {
      v("profile-file")
    } else if truthy(v(same(page.val, v("revolution")))) {
      v("recipe-file")
    } else {
      v("source-file")
    },
  ])
  if truthy(input) {
    call(input, "click", []) |> ignore
    return undef()
  }
  call(invoke(query_node.val, [v("wb-add")]), "click", []) |> ignore
  undef()
}

///|
let open_input : Ref[V] = Ref(undef())

///|
fn set_mode(next : V) -> V {
  ({
    mode.val = next
    mode.val
  })
  |> ignore
  let solid : V = then_value(v(same(next, v("solid"))), () => {
    v(!truthy(graphics_failed.val))
  })
  put(
    invoke(query_node.val, [v("wb-solid-canvas")]),
    "hidden",
    v(!truthy(solid)),
  )
  |> ignore
  if truthy(legacy_canvas.val) {
    put(legacy_canvas.val, "hidden", solid) |> ignore
  }
  put(invoke(query_node.val, [v("wb-wire-controls")]), "hidden", solid)
  |> ignore
  call(invoke(query_node.val, [v("wb-solid")]), "setAttribute", [
    v("aria-pressed"),
    invoke(global_value("String"), [solid]),
  ])
  |> ignore
  call(invoke(query_node.val, [v("wb-wire")]), "setAttribute", [
    v("aria-pressed"),
    invoke(global_value("String"), [v(!truthy(solid))]),
  ])
  |> ignore
  put(invoke(query_node.val, [v("wb-explode")]), "disabled", v(!truthy(solid)))
  |> ignore
  put(
    invoke(query_node.val, [v("wb-gesture-hint")]),
    "textContent",
    if truthy(solid) {
      v("Drag to rotate · Scroll to zoom · Shift-drag to pan")
    } else {
      v("Wireframe includes hidden edges · Use yaw and elevation controls")
    },
  )
  |> ignore
  for row in entries(call(group_nodes.val, "values", [])) {
    put(prop(row, "check"), "disabled", v(!truthy(solid))) |> ignore
    put(prop(row, "color"), "disabled", v(!truthy(solid))) |> ignore
  }
  optional_method(viewer.val, "invalidate", []) |> ignore
  undef()
}

///|
fn graphics_error(message : V) -> V {
  ({
    graphics_failed.val = v(true)
    graphics_failed.val
  })
  |> ignore
  put(live_error.val, "textContent", message) |> ignore
  put(live_error.val, "hidden", v(false)) |> ignore
  set_mode(v("wire")) |> ignore
  put(invoke(query_node.val, [v("wb-solid")]), "textContent", v("Retry solid"))
  |> ignore
  undef()
}

///|
fn start_viewer() -> V {
  let attempted = wrap_exception(() => {
    optional_method(viewer.val, "dispose", []) |> ignore
    ({
      viewer.val = make(
        prop(prop(api_bindings, "dependency_0"), "SolidViewer"),
        [
          invoke(query_node.val, [v("wb-solid-canvas")]),
          obj([("onError", v(graphics_error))]),
        ],
      )
      viewer.val
    })
    |> ignore
    ({
      graphics_failed.val = v(false)
      graphics_failed.val
    })
    |> ignore
    put(invoke(query_node.val, [v("wb-solid")]), "textContent", v("Solid"))
    |> ignore
    put(live_error.val, "hidden", v(true)) |> ignore
    if truthy(current_scene.val) {
      call(viewer.val, "setScene", [current_scene.val, current_selection.val])
      |> ignore
    }
    for element_23264 in entries(colors.val) {
      let group_23264 : V = element_23264
      let name : V = opt(group_23264, "0")
      let value : V = opt(group_23264, "1")
      call(viewer.val, "setColor", [name, value]) |> ignore
    }
    for element_23334 in entries(visibility.val) {
      let group_23334 : V = element_23334
      let name : V = opt(group_23334, "0")
      let visible : V = opt(group_23334, "1")
      let ids : V = call(
        call(
          sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  call(group_nodes.val, "values", []),
                ]),
              ),
            ]).cast(),
          ),
          "filter",
          [v(fn(n : V) -> V { return v(same(prop(n, "name"), name)) })],
        ),
        "flatMap",
        [v(fn(n : V) -> V { return prop(n, "ids") })],
      )
      call(viewer.val, "setVisibility", [ids, visible]) |> ignore
    }
    set_mode(v("solid")) |> ignore
    fallthrough
  })
  match attempted {
    Ok(value) => if !same(value, fallthrough) { return value }
    Err(thrown) => {
      let e = thrown
      graphics_error(prop(e, "message")) |> ignore
    }
  }
  undef()
}

///|
fn select_part(id : V) -> V {
  if truthy(v(!same(page.val, v("layout")))) {
    return undef()
  }
  let menu : V = invoke(query_node.val, [v("selected")])
  put(menu, "value", id) |> ignore
  call(menu, "dispatchEvent", [
    make(global_value("Event"), [v("change"), obj([("bubbles", v(true))])]),
  ])
  |> ignore
  tab(v("object"), undef()) |> ignore
  undef()
}

///|
fn update_groups(scene : V, selected : V) -> V {
  let groups : V = make(global_value("Map"), [])
  for
    p in entries(
      fallback(prop(scene, "parts"), () => {
        sequence([
          obj([("id", v("reference")), ("source_name", v("reference"))]),
        ])
      }),
    ) {
    let name : V = fallback(prop(p, "source_name"), () => prop(p, "id"))
    if truthy(v(!truthy(call(groups, "has", [name])))) {
      call(groups, "set", [name, sequence([])]) |> ignore
    }
    call(call(groups, "get", [name]), "push", [prop(p, "id")]) |> ignore
  }
  call(invoke(query_node.val, [v("wb-objects")]), "replaceChildren", [])
  |> ignore
  ({
    group_nodes.val = make(global_value("Map"), [])
    group_nodes.val
  })
  |> ignore
  let mut index : V = v(0)
  for element_24724 in entries(groups) {
    let group_24724 : V = element_24724
    let name : V = opt(group_24724, "0")
    let ids : V = opt(group_24724, "1")
    let row : V = call(global_value("document"), "createElement", [v("div")])
    put(row, "className", v("wb-object-row")) |> ignore
    let check : V = call(global_value("document"), "createElement", [v("input")])
    put(check, "type", v("checkbox")) |> ignore
    put(
      check,
      "checked",
      v(!same(call(visibility.val, "get", [name]), v(false))),
    )
    |> ignore
    call(check, "setAttribute", [
      v("aria-label"),
      v("Show " + string(name) + " in solid preview"),
    ])
    |> ignore
    put(check, "title", v("Show in solid preview")) |> ignore
    let b : V = call(global_value("document"), "createElement", [v("button")])
    put(b, "type", v("button")) |> ignore
    put(b, "textContent", name) |> ignore
    put(b, "title", call(ids, "join", [v("\n")])) |> ignore
    call(b, "addEventListener", [
      v("click"),
      v(fn() -> V { return select_part(lookup(ids, v(0))) }),
    ])
    |> ignore
    let color : V = call(global_value("document"), "createElement", [v("input")])
    put(color, "type", v("color")) |> ignore
    put(
      color,
      "value",
      fallback(call(colors.val, "get", [name]), () => {
        lookup(
          prop(prop(api_bindings, "dependency_0"), "partPalette"),
          v(
            number(
              {
                let prior = index
                ({
                  index = combine(index, v(1))
                  index
                })
                |> ignore
                prior
              },
            ).mod(
              scalar(
                prop(prop(api_bindings, "dependency_0"), "partPalette"),
                "length",
              ),
            ),
          ),
        )
      }),
    )
    |> ignore
    call(color, "setAttribute", [
      v("aria-label"),
      v("Preview color for " + string(name)),
    ])
    |> ignore
    put(color, "title", v("Preview color")) |> ignore
    call(check, "addEventListener", [
      v("change"),
      v(fn() -> V {
        call(visibility.val, "set", [name, prop(check, "checked")]) |> ignore
        optional_method(viewer.val, "setVisibility", [
          ids,
          prop(check, "checked"),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    call(color, "addEventListener", [
      v("input"),
      v(fn() -> V {
        call(colors.val, "set", [name, prop(color, "value")]) |> ignore
        optional_method(viewer.val, "setColor", [name, prop(color, "value")])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    call(row, "append", [check, b, color]) |> ignore
    call(invoke(query_node.val, [v("wb-objects")]), "append", [row]) |> ignore
    call(group_nodes.val, "set", [
      name,
      obj([
        ("row", row),
        ("check", check),
        ("color", color),
        ("ids", ids),
        ("name", name),
      ]),
    ])
    |> ignore
    optional_method(viewer.val, "setColor", [name, prop(color, "value")])
    |> ignore
    optional_method(viewer.val, "setVisibility", [ids, prop(check, "checked")])
    |> ignore
  }
  highlight_groups(selected) |> ignore
  set_mode(mode.val) |> ignore
  undef()
}

///|
fn highlight_groups(selected : V) -> V {
  for element_26118 in entries(call(group_nodes.val, "values", [])) {
    let group_26118 : V = element_26118
    let row : V = prop(group_26118, "row")
    let ids : V = prop(group_26118, "ids")
    call(prop(row, "classList"), "toggle", [
      v("is-selected"),
      call(ids, "includes", [selected]),
    ])
    |> ignore
  }
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  query_node.val = v(fn(id : V) -> V {
    return call(global_value("document"), "getElementById", [id])
  })
  page.val = fallback(
    prop(prop(prop(global_value("document"), "body"), "dataset"), "workbench"),
    () => v("layout"),
  )
  profile_page.val = fallback(v(same(page.val, v("profile"))), () => {
    v(same(page.val, v("revolution")))
  })
  legacy_canvas.val = invoke(query_node.val, [v("preview")])
  legacy_view_row.val = opt(legacy_canvas.val, "nextElementSibling")
  legacy_nodes.val = sequence(
    spread([
      v(
        call(global_value("Array"), "from", [
          prop(prop(global_value("document"), "body"), "children"),
        ]),
      ),
    ]).cast(),
  )
  app.val = call(global_value("document"), "createElement", [v("main")])
  put(app.val, "className", v("wb-app")) |> ignore
  icon.val = v(fn(name : V) -> V {
    return v(
      "<span class=\"wb-icon\" aria-hidden=\"true\" style=\"background:currentColor;mask:url('/workbench/icons/" +
      string(name) +
      ".svg') center/contain no-repeat;-webkit-mask:url('/workbench/icons/" +
      string(name) +
      ".svg') center/contain no-repeat\"></span>",
    )
  })
  put(
    app.val,
    "innerHTML",
    v(
      "<header class=\"wb-topbar\">\n <a class=\"wb-brand\" href=\"/\">" +
      string(invoke(icon.val, [v("package")])) +
      "MoonMold</a>\n <nav class=\"wb-nav\" aria-label=\"Workspace\"><a href=\"/reference-layout\" " +
      string(
        if truthy(v(same(page.val, v("layout")))) {
          v("aria-current=\"page\"")
        } else {
          v("")
        },
      ) +
      ">Models</a><a href=\"/reference-profile\" " +
      string(
        if truthy(profile_page.val) {
          v("aria-current=\"page\"")
        } else {
          v("")
        },
      ) +
      ">Profile</a><a href=\"/operations\" class=\"wb-operations-link\">Operations</a></nav>\n <span class=\"wb-title\" id=\"wb-model-title\"></span>\n <div class=\"wb-command\"><span id=\"wb-history-actions\"></span><button id=\"wb-open\" class=\"primary\">Open" +
      string(
        if truthy(v(same(page.val, v("profile")))) {
          v(" profile")
        } else {
          v("")
        },
      ) +
      "</button><button id=\"wb-export\">Export</button></div>\n</header>\n<div class=\"wb-main\">\n <aside class=\"wb-sources\" aria-label=\"Sources\"><div class=\"wb-pane-head\">Sources<button class=\"wb-icon-button\" id=\"wb-add\" title=\"Import a reference\" aria-label=\"Import a reference\">+</button></div><div class=\"wb-object-list\" id=\"wb-objects\"></div><div class=\"wb-source-actions\" id=\"wb-imports\"></div></aside>\n <section class=\"wb-stage\" aria-label=\"Model preview\"><div class=\"wb-view-toolbar\" role=\"toolbar\" aria-label=\"View controls\"><button id=\"wb-solid\" aria-pressed=\"true\">Solid</button><button id=\"wb-wire\" aria-pressed=\"false\">Wireframe</button><span class=\"spacer\"></span><button data-view=\"iso\" title=\"Isometric view (1)\">Isometric</button><button data-view=\"front\" title=\"Front view (2)\">Front</button><button data-view=\"right\" title=\"Side view (3)\">Side</button><button data-view=\"top\" title=\"Top view (4)\">Top</button><button data-view=\"bottom\" title=\"Bottom view (5)\">Bottom</button><button id=\"wb-fit\" class=\"wb-icon-button\" title=\"Fit model (Home)\" aria-label=\"Fit model\">" +
      string(invoke(icon.val, [v("expand")])) +
      "</button></div>\n <div class=\"wb-viewport\" id=\"wb-viewport\"><canvas id=\"wb-solid-canvas\" tabindex=\"0\" aria-label=\"3D model. Drag to rotate, scroll to zoom, Shift-drag to pan. Arrow keys rotate, plus or minus zoom, Home fits the model.\"></canvas><div class=\"wb-empty\" id=\"wb-empty\">" +
      string(invoke(icon.val, [v("package")])) +
      "<h2>" +
      string(
        if truthy(v(same(page.val, v("profile")))) {
          v("Create a profile")
        } else {
          v("Open a model")
        },
      ) +
      "</h2><p>" +
      string(
        if truthy(v(same(page.val, v("profile")))) {
          v("Build an outline to inspect it in 3D.")
        } else {
          v("Open an editable layout, or import a mesh with its source units.")
        },
      ) +
      "</p><button class=\"primary\" id=\"wb-empty-open\">" +
      string(
        if truthy(v(same(page.val, v("profile")))) {
          v("Use plate example")
        } else {
          v("Open layout")
        },
      ) +
      "</button></div></div>\n <div class=\"wb-error\" id=\"wb-error\" role=\"alert\" hidden></div>\n <div class=\"wb-wire-controls\" id=\"wb-wire-controls\" hidden></div><div class=\"wb-view-foot\"><span id=\"wb-gesture-hint\">Drag to rotate · Scroll to zoom · Shift-drag to pan</span><label>Explode<input id=\"wb-explode\" type=\"range\" min=\"0\" max=\"100\" value=\"0\" aria-label=\"Exploded view amount\"></label></div></section>\n <aside class=\"wb-inspector\" aria-label=\"Inspector\"><div class=\"wb-inspector-tabs\" role=\"tablist\" aria-label=\"Inspector\"><button role=\"tab\" id=\"wb-tab-object\" aria-controls=\"wb-panel-object\" aria-selected=\"true\">" +
      string(
        if truthy(v(same(page.val, v("profile")))) {
          v("Profile")
        } else {
          v("Object")
        },
      ) +
      "</button><button role=\"tab\" id=\"wb-tab-inspect\" aria-controls=\"wb-panel-inspect\" aria-selected=\"false\" tabindex=\"-1\">Inspect</button><button role=\"tab\" id=\"wb-tab-tools\" aria-controls=\"wb-panel-tools\" aria-selected=\"false\" tabindex=\"-1\">Tools</button><button role=\"tab\" id=\"wb-tab-export\" aria-controls=\"wb-panel-export\" aria-selected=\"false\" tabindex=\"-1\">Export</button></div><div class=\"wb-tabpanel\" role=\"tabpanel\" id=\"wb-panel-object\" aria-labelledby=\"wb-tab-object\"></div><div class=\"wb-tabpanel\" role=\"tabpanel\" id=\"wb-panel-inspect\" aria-labelledby=\"wb-tab-inspect\" hidden></div><div class=\"wb-tabpanel\" role=\"tabpanel\" id=\"wb-panel-tools\" aria-labelledby=\"wb-tab-tools\" hidden></div><div class=\"wb-tabpanel\" role=\"tabpanel\" id=\"wb-panel-export\" aria-labelledby=\"wb-tab-export\" hidden></div></aside>\n</div><footer class=\"wb-statusbar\"><span id=\"wb-brief-status\">Reference model</span><span id=\"wb-history-state\"></span><details><summary>Details</summary><div id=\"wb-source-details\"></div></details></footer>",
    ),
  )
  |> ignore
  call(prop(global_value("document"), "body"), "append", [app.val]) |> ignore
  claimed.val = make(global_value("Set"), [])
  native_status.val = invoke(query_node.val, [v("status")])
  if truthy(native_status.val) {
    move_value(v("status"), invoke(query_node.val, [v("wb-source-details")]))
    |> ignore
    call(native_status.val, "setAttribute", [v("aria-live"), v("off")])
    |> ignore
  }
  live_error.val = invoke(query_node.val, [v("wb-error")])
  current_scene.val = absent
  current_name.val = v("")
  current_selection.val = v("")
  viewer.val = absent
  mode.val = v("solid")
  graphics_failed.val = v(false)
  group_nodes.val = make(global_value("Map"), [])
  last_busy.val = v(false)
  if truthy(
      then_value(native_status.val, () => v(!same(page.val, v("layout")))),
    ) {
    call(
      make(global_value("MutationObserver"), [
        v(fn() -> V {
          let text : V = prop(native_status.val, "textContent")
          if truthy(
              call(
                make(global_value("RegExp"), [
                  v(
                    "(?:Last|Previous) successful[\\s\\S]*unchanged|Current draft[\\s\\S]*unchanged",
                  ),
                  v(""),
                ]),
                "test",
                [text],
              ),
            ) {
            put(live_error.val, "textContent", text) |> ignore
            put(live_error.val, "hidden", v(false)) |> ignore
          }
          call(global_value("globalThis"), "dispatchEvent", [
            make(global_value("Event"), [v("moonmold:request-preview")]),
          ])
          |> ignore
          undef()
        }),
      ]),
      "observe",
      [
        native_status.val,
        obj([
          ("childList", v(true)),
          ("characterData", v(true)),
          ("subtree", v(true)),
        ]),
      ],
    )
    |> ignore
  }
  colors.val = make(global_value("Map"), [])
  visibility.val = make(global_value("Map"), [])
  for
    name in entries(
      sequence([v("object"), v("inspect"), v("tools"), v("export")]),
    ) {
    call(
      invoke(query_node.val, [v("wb-tab-" + string(name))]),
      "addEventListener",
      [v("click"), v(fn() -> V { return tab(name, undef()) })],
    )
    |> ignore
    call(
      invoke(query_node.val, [v("wb-tab-" + string(name))]),
      "addEventListener",
      [
        v("keydown"),
        v(fn(e : V) -> V {
          if truthy(
              fallback(v(same(prop(e, "key"), v("ArrowRight"))), () => {
                v(same(prop(e, "key"), v("ArrowLeft")))
              }),
            ) {
            let list : V = call(
              sequence([v("object"), v("inspect"), v("tools"), v("export")]),
              "filter",
              [
                v(fn(key : V) -> V {
                  return v(
                    !truthy(
                      prop(
                        invoke(query_node.val, [v("wb-tab-" + string(key))]),
                        "disabled",
                      ),
                    ),
                  )
                }),
              ],
            )
            let i : V = call(list, "indexOf", [name])
            tab(
              lookup(
                list,
                v(
                  number(
                    combine(
                      i,
                      if truthy(v(same(prop(e, "key"), v("ArrowRight")))) {
                        v(1)
                      } else {
                        v(scalar(list, "length") - 1.0)
                      },
                    ),
                  ).mod(scalar(list, "length")),
                ),
              ),
              v(true),
            )
            |> ignore
            call(e, "preventDefault", []) |> ignore
          }
          undef()
        }),
      ],
    )
    |> ignore
  }
  if truthy(v(same(page.val, v("layout")))) {
    import_form(v("load-form"), v("Open layout or recipe"), undef()) |> ignore
    import_form(v("add-form"), v("Import mesh"), undef()) |> ignore
    import_form(v("glb-import-form"), v("Import GLB"), undef()) |> ignore
    move_value(v("edit-form"), invoke(query_node.val, [v("wb-panel-object")]))
    |> ignore
    call(claimed.val, "add", [invoke(query_node.val, [v("edit-form")])])
    |> ignore
    let source_details : V = detail(
      v("Source and placement options"),
      invoke(query_node.val, [v("edit-controls")]),
      undef(),
    )
    for
      id in entries(sequence([v("layout-name"), v("instance-id"), v("ground")])) {
      let field : V = optional_method(invoke(query_node.val, [id]), "closest", [
        v("label"),
      ])
      if truthy(field) {
        call(prop(source_details, "content"), "append", [field]) |> ignore
      }
    }
    let select_label : V = optional_method(
      invoke(query_node.val, [v("selected")]),
      "closest",
      [v("label")],
    )
    if truthy(select_label) {
      put(prop(select_label, "firstChild"), "textContent", v("Instance "))
      |> ignore
      call(invoke(query_node.val, [v("edit-form")]), "prepend", [select_label])
      |> ignore
    }
    let make_row : V = v(fn(ids : V) -> V {
      let row : V = call(global_value("document"), "createElement", [v("div")])
      put(row, "className", v("row wb-axis-row")) |> ignore
      for id in entries(ids) {
        let field : V = optional_method(
          invoke(query_node.val, [id]),
          "closest",
          [v("label")],
        )
        if truthy(field) {
          call(row, "append", [field]) |> ignore
        }
      }
      return row
    })
    let transform : V = call(global_value("document"), "createElement", [
      v("div"),
    ])
    put(transform, "className", v("wb-transform")) |> ignore
    call(transform, "append", [
      invoke(make_row, [sequence([v("scale")])]),
      invoke(make_row, [sequence([v("tx"), v("ty"), v("tz")])]),
      invoke(make_row, [sequence([v("rx"), v("ry"), v("rz")])]),
    ])
    |> ignore
    call(invoke(query_node.val, [v("edit-controls")]), "prepend", [transform])
    |> ignore
    if truthy(select_label) {
      call(invoke(query_node.val, [v("edit-controls")]), "prepend", [
        select_label,
      ])
      |> ignore
    }
    for
      element_9201 in entries(
        sequence([
          sequence([v("tx"), v("X · mm")]),
          sequence([v("ty"), v("Y · mm")]),
          sequence([v("tz"), v("Z · mm")]),
          sequence([v("rx"), v("X · °")]),
          sequence([v("ry"), v("Y · °")]),
          sequence([v("rz"), v("Z · °")]),
        ]),
      ) {
      let group_9201 : V = element_9201
      let id : V = opt(group_9201, "0")
      let title : V = opt(group_9201, "1")
      let label : V = optional_method(invoke(query_node.val, [id]), "closest", [
        v("label"),
      ])
      if truthy(label) {
        put(prop(label, "firstChild"), "textContent", title) |> ignore
      }
    }
    let actions : V = call(global_value("document"), "createElement", [v("div")])
    put(actions, "className", v("wb-object-actions")) |> ignore
    for
      element_9559 in entries(
        sequence([
          sequence([v("duplicate"), v("Duplicate")]),
          sequence([v("reset"), v("Reset placement")]),
          sequence([v("remove"), v("Remove")]),
        ]),
      ) {
      let group_9559 : V = element_9559
      let id : V = opt(group_9559, "0")
      let title : V = opt(group_9559, "1")
      let b : V = invoke(query_node.val, [id])
      if truthy(b) {
        put(b, "textContent", title) |> ignore
        call(actions, "append", [b]) |> ignore
      }
    }
    call(prop(source_details, "content"), "append", [actions]) |> ignore
    let apply_value : V = call(
      invoke(query_node.val, [v("edit-form")]),
      "querySelector",
      [v("button:not([type])")],
    )
    if truthy(apply_value) {
      call(prop(apply_value, "classList"), "add", [v("primary")]) |> ignore
    }
    for
      element_9940 in entries(
        sequence([
          sequence([v("measure-controls"), v("Distance"), v(true)]),
          sequence([v("angle-controls"), v("Angle")]),
          sequence([v("surface-area-controls"), v("Area and volume")]),
          sequence([v("section-controls"), v("Cross-section")]),
          sequence([v("dimension-controls"), v("Named dimensions")]),
          sequence([v("path-controls"), v("Vertex path")]),
          sequence([v("defect-controls"), v("Mesh defects")]),
          sequence([v("separation-controls"), v("Surface gap")]),
        ]),
      ) {
      let group_9940 : V = element_9940
      let id : V = opt(group_9940, "0")
      let title : V = opt(group_9940, "1")
      let open_value : V = opt(group_9940, "2")
      form(id, title, v("inspect"), open_value) |> ignore
    }
    for
      element_10360 in entries(
        sequence([
          sequence([v("align-controls"), v("Align")]),
          sequence([v("arrange-controls"), v("Move arrangement")]),
          sequence([v("registration-controls"), v("Register references")]),
          sequence([v("face-placement-controls"), v("Lay face flat")]),
          sequence([v("fit-envelope-controls"), v("Fit envelope")]),
          sequence([v("calibrate-controls"), v("Calibrate scale")]),
          sequence([v("array-controls"), v("Linear array")]),
          sequence([v("path-array-controls"), v("Path array")]),
          sequence([v("cut-controls"), v("Cutaway")]),
          sequence([v("islands-controls"), v("Separate islands")]),
          sequence([v("replace-controls"), v("Replace source")]),
          sequence([v("merge-controls"), v("Merge layout")]),
          sequence([v("placements-controls"), v("Placement table")]),
        ]),
      ) {
      let group_10360 : V = element_10360
      let id : V = opt(group_10360, "0")
      let title : V = opt(group_10360, "1")
      form(id, title, v("tools"), undef()) |> ignore
    }
    for id in entries(sequence([v("layout-undo"), v("layout-redo")])) {
      let b : V = move_value(
        id,
        invoke(query_node.val, [v("wb-history-actions")]),
      )
      if truthy(b) {
        put(b, "className", v("wb-icon-button")) |> ignore
        put(
          b,
          "title",
          if truthy(v(same(id, v("layout-undo")))) {
            v("Undo layout change")
          } else {
            v("Redo layout change")
          },
        )
        |> ignore
        call(b, "setAttribute", [v("aria-label"), prop(b, "title")]) |> ignore
        put(
          b,
          "innerHTML",
          invoke(icon.val, [
            if truthy(v(same(id, v("layout-undo")))) {
              v("undo")
            } else {
              v("redo")
            },
          ]),
        )
        |> ignore
      }
    }
    move_value(
      v("history-status"),
      invoke(query_node.val, [v("wb-source-details")]),
    )
    |> ignore
    move_value(v("discard-placement"), prop(source_details, "content"))
    |> ignore
    move_value(v("part-status"), prop(source_details, "content")) |> ignore
    form(v("revision-controls"), v("Compare revision"), v("export"), undef())
    |> ignore
    move_value(v("downloads"), invoke(query_node.val, [v("wb-panel-export")]))
    |> ignore
    for
      element_11612 in entries(
        sequence([
          sequence([v("glb-export"), v("GLB for 3D viewers")]),
          sequence([v("drawing-export"), v("Three-view drawing")]),
        ]),
      ) {
      let group_11612 : V = element_11612
      let id : V = opt(group_11612, "0")
      let title : V = opt(group_11612, "1")
      let el : V = invoke(query_node.val, [id])
      if truthy(el) {
        let d : V = detail(
          title,
          invoke(query_node.val, [v("wb-panel-export")]),
          undef(),
        )
        call(prop(d, "content"), "append", [
          fallback(call(el, "closest", [v("p")]), () => el),
        ])
        |> ignore
      }
    }
  }
  if truthy(v(same(page.val, v("mesh")))) {
    put(invoke(query_node.val, [v("wb-open")]), "textContent", v("Open source"))
    |> ignore
    put(
      call(invoke(query_node.val, [v("wb-empty")]), "querySelector", [v("h2")]),
      "textContent",
      v("Import a mesh"),
    )
    |> ignore
    put(
      call(invoke(query_node.val, [v("wb-empty")]), "querySelector", [v("p")]),
      "textContent",
      v("Choose OBJ, STL or PLY and set its source units."),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("wb-empty-open")]),
      "textContent",
      v("Choose mesh"),
    )
    |> ignore
    import_form(v("import-form"), v("Import mesh"), v(true)) |> ignore
    import_form(v("source-form"), v("Open saved source"), undef()) |> ignore
    move_value(v("edit-form"), invoke(query_node.val, [v("wb-panel-object")]))
    |> ignore
    call(claimed.val, "add", [invoke(query_node.val, [v("edit-form")])])
    |> ignore
    form(v("parts-controls"), v("Source parts"), v("object"), undef()) |> ignore
    let section : V = form(
      v("section-controls"),
      v("Cross-section"),
      v("inspect"),
      v(true),
    )
    for
      id in entries(
        sequence([
          v("section-downloads"),
          v("section-status"),
          v("section-preview"),
        ]),
      ) {
      move_value(
        id,
        fallback(opt(section, "content"), () => {
          invoke(query_node.val, [v("wb-panel-inspect")])
        }),
      )
      |> ignore
    }
    for
      id in entries(
        sequence([v("downloads"), v("source-downloads"), v("source-help")]),
      ) {
      move_value(id, invoke(query_node.val, [v("wb-panel-export")])) |> ignore
    }
  }
  if truthy(v(same(page.val, v("profile")))) {
    import_form(v("open-form"), v("Open profile"), undef()) |> ignore
    import_form(v("dxf-form"), v("Import DXF"), undef()) |> ignore
    import_form(v("svg-form"), v("Import SVG"), undef()) |> ignore
    move_value(
      v("profile-form"),
      invoke(query_node.val, [v("wb-panel-object")]),
    )
    |> ignore
    call(claimed.val, "add", [invoke(query_node.val, [v("profile-form")])])
    |> ignore
    form(v("transform-form"), v("Transform outline"), v("tools"), v(true))
    |> ignore
    for
      id in entries(
        sequence([
          v("transform-apply"),
          v("transform-cancel"),
          v("transform-status"),
          v("transform-preview"),
        ]),
      ) {
      move_value(id, invoke(query_node.val, [v("wb-panel-tools")])) |> ignore
    }
    for id in entries(sequence([v("downloads"), v("summary")])) {
      move_value(id, invoke(query_node.val, [v("wb-panel-export")])) |> ignore
    }
  }
  if truthy(v(same(page.val, v("revolution")))) {
    import_form(v("open-form"), v("Open profile"), undef()) |> ignore
    move_value(v("build-form"), invoke(query_node.val, [v("wb-panel-object")]))
    |> ignore
    call(claimed.val, "add", [invoke(query_node.val, [v("build-form")])])
    |> ignore
    for id in entries(sequence([v("downloads"), v("summary")])) {
      move_value(id, invoke(query_node.val, [v("wb-panel-export")])) |> ignore
    }
    put(
      invoke(query_node.val, [v("wb-open")]),
      "textContent",
      v("Open profile"),
    )
    |> ignore
    put(
      invoke(query_node.val, [v("wb-tab-object")]),
      "textContent",
      v("Profile"),
    )
    |> ignore
    put(
      call(invoke(query_node.val, [v("wb-empty")]), "querySelector", [v("h2")]),
      "textContent",
      v("Create a collar"),
    )
    |> ignore
    put(
      call(invoke(query_node.val, [v("wb-empty")]), "querySelector", [v("p")]),
      "textContent",
      v("Build a radius–height profile to inspect it in 3D."),
    )
    |> ignore
  }
  if truthy(profile_page.val) {
    let related : V = call(global_value("document"), "createElement", [v("a")])
    put(
      related,
      "href",
      if truthy(v(same(page.val, v("profile")))) {
        v("/reference-revolution")
      } else {
        v("/reference-profile")
      },
    )
    |> ignore
    put(
      related,
      "textContent",
      if truthy(v(same(page.val, v("profile")))) {
        v("Revolve a profile")
      } else {
        v("Extrude a profile")
      },
    )
    |> ignore
    call(invoke(query_node.val, [v("wb-imports")]), "append", [related])
    |> ignore
  }
  if truthy(legacy_canvas.val) {
    call(invoke(query_node.val, [v("wb-viewport")]), "prepend", [
      legacy_canvas.val,
    ])
    |> ignore
    put(legacy_canvas.val, "hidden", v(true)) |> ignore
    put(prop(legacy_canvas.val, "style"), "objectFit", v("contain")) |> ignore
  }
  if truthy(
      then_value(legacy_view_row.val, () => {
        v(
          !truthy(
            call(legacy_view_row.val, "matches", [v("form,fieldset,script")]),
          ),
        )
      }),
    ) {
    call(invoke(query_node.val, [v("wb-wire-controls")]), "append", [
      legacy_view_row.val,
    ])
    |> ignore
  }
  for node in entries(legacy_nodes.val) {
    if truthy(
        fallback(
          fallback(v(same(prop(node, "tagName"), v("SCRIPT"))), () => {
            v(same(prop(node, "tagName"), v("STYLE")))
          }),
          () => v(same(prop(node, "tagName"), v("LINK"))),
        ),
      ) {
      continue
    }
    if truthy(
        v(
          !same(
            prop(node, "parentElement"),
            prop(global_value("document"), "body"),
          ),
        ),
      ) {
      continue
    }
    if truthy(
        then_value(
          then_value(call(node, "matches", [v("h1,p,small")]), () => {
            v(!truthy(prop(node, "id")))
          }),
          () => v(!truthy(call(node, "querySelector", [v("[id]")]))),
        ),
      ) {
      call(node, "remove", []) |> ignore
      continue
    }
    if truthy(call(node, "matches", [v("form,fieldset")])) {
      let title : V = fallback(
        opt(call(node, "querySelector", [v("legend")]), "textContent"),
        () => v("Additional tools"),
      )
      if truthy(prop(node, "id")) {
        form(prop(node, "id"), title, v("tools"), undef()) |> ignore
      } else {
        call(
          prop(
            detail(
              title,
              invoke(query_node.val, [v("wb-panel-tools")]),
              undef(),
            ),
            "content",
          ),
          "append",
          [node],
        )
        |> ignore
      }
    } else if truthy(
        fallback(prop(node, "id"), () => {
          call(node, "querySelector", [v("[id]")])
        }),
      ) {
      let d : V = detail(
        v("Additional details"),
        invoke(query_node.val, [v("wb-panel-tools")]),
        undef(),
      )
      call(prop(d, "content"), "append", [node]) |> ignore
    } else {
      call(node, "remove", []) |> ignore
    }
  }
  for
    form_el in entries(call(app.val, "querySelectorAll", [v("form,fieldset")])) {
    let notes : V = call(
      sequence(
        spread([
          v(call(global_value("Array"), "from", [prop(form_el, "children")])),
        ]).cast(),
      ),
      "filter",
      [v(fn(el : V) -> V { return v(same(prop(el, "tagName"), v("SMALL"))) })],
    )
    if truthy(prop(notes, "length")) {
      let d : V = detail(v("Details"), form_el, undef())
      call(prop(prop(d, "root"), "classList"), "add", [v("wb-help")]) |> ignore
      call(
        prop(d, "content"),
        "append",
        spread([v(call(global_value("Array"), "from", [notes]))]).cast(),
      )
      |> ignore
    }
  }
  labels.val = obj([
    ("Save editable layout", v("Save layout")),
    ("Combined OBJ", v("Download OBJ")),
    ("Combined STL", v("Download STL")),
    ("Inspection report", v("Inspection report")),
  ])
  native_downloads.val = invoke(query_node.val, [v("downloads")])
  if truthy(
      fallback(v(same(page.val, v("profile"))), () => {
        v(same(page.val, v("layout")))
      }),
    ) {
    ({
      branch.val = call(global_value("document"), "createElement", [v("button")])
      branch.val
    })
    |> ignore
    put(
      branch.val,
      "textContent",
      if truthy(
          call(prop(global_value("navigator"), "language"), "startsWith", [
            v("zh"),
          ]),
        ) {
        v("在设计中继续")
      } else {
        v("Continue in design")
      },
    )
    |> ignore
    put(branch.val, "disabled", v(true)) |> ignore
    put(
      branch.val,
      "onclick",
      v(fn() -> V {
        promise(() => {
          let attempted = wrap_async(() => {
            let group_15940 : V = wait(() => {
              invoke(prop(api_bindings, "load_0"), [])
            })
            let open_studio : V = prop(group_15940, "openStudio")
            wait(() => {
              invoke(open_studio, [
                call(global_value("JSON"), "stringify", [
                  if truthy(v(same(page.val, v("profile")))) {
                    prop(prop(current_scene.val, "extrusion"), "recipe")
                  } else {
                    prop(current_scene.val, "layout")
                  },
                ]),
              ])
            })
            |> ignore
            fallthrough
          })
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => {
              let error_value = thrown
              @host.checked(() => {
                put(live_error.val, "textContent", prop(error_value, "message"))
              })
              |> ignore
              @host.checked(() => put(live_error.val, "hidden", v(false)))
              |> ignore
            }
          }
          undef()
        })
      }),
    )
    |> ignore
    call(invoke(query_node.val, [v("wb-panel-export")]), "prepend", [branch.val])
    |> ignore
  }
  if truthy(native_downloads.val) {
    call(
      make(global_value("MutationObserver"), [
        v(fn() -> V {
          for
            a in entries(
              call(native_downloads.val, "querySelectorAll", [v("a")]),
            ) {
            if truthy(
                then_value(lookup(labels.val, prop(a, "textContent")), () => {
                  v(
                    !same(
                      lookup(labels.val, prop(a, "textContent")),
                      prop(a, "textContent"),
                    ),
                  )
                }),
              ) {
              put(a, "textContent", lookup(labels.val, prop(a, "textContent")))
              |> ignore
            }
          }
          undef()
        }),
      ]),
      "observe",
      [
        native_downloads.val,
        obj([("childList", v(true)), ("subtree", v(true))]),
      ],
    )
    |> ignore
  }
  call(invoke(query_node.val, [v("wb-open")]), "addEventListener", [
    v("click"),
    v(open_file),
  ])
  |> ignore
  call(invoke(query_node.val, [v("wb-empty-open")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(v(same(page.val, v("profile")))) {
        optional_method(invoke(query_node.val, [v("sample-plate")]), "click", [])
        |> ignore
        optional_method(
          invoke(query_node.val, [v("profile-form")]),
          "requestSubmit",
          [],
        )
        |> ignore
      } else if truthy(v(same(page.val, v("revolution")))) {
        optional_method(
          invoke(query_node.val, [v("build-form")]),
          "requestSubmit",
          [],
        )
        |> ignore
      } else if truthy(v(same(page.val, v("mesh")))) {
        optional_method(invoke(query_node.val, [v("file")]), "click", [])
        |> ignore
      } else {
        open_file() |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  if truthy(v(same(page.val, v("revolution")))) {
    put(
      invoke(query_node.val, [v("wb-empty-open")]),
      "textContent",
      v("Build collar example"),
    )
    |> ignore
  }
  open_input.val = invoke(query_node.val, [
    if truthy(v(same(page.val, v("layout")))) {
      v("layout-file")
    } else if truthy(v(same(page.val, v("profile")))) {
      v("profile-file")
    } else if truthy(v(same(page.val, v("revolution")))) {
      v("recipe-file")
    } else {
      v("source-file")
    },
  ])
  if truthy(then_value(v(same(page.val, v("layout"))), () => open_input.val)) {
    put(open_input.val, "accept", v(".json,.step,.stp")) |> ignore
    put(
      open_input.val,
      "openDesign",
      v(fn(document : V, text : V) -> V {
        promise(() => {
          if !@host.step_file(text) &&
            truthy(
              then_value(v(!truthy(opt(document, "schema"))), () => {
                v(
                  !truthy(
                    optional_method(
                      opt(document, "contract_id"),
                      "startsWith",
                      [v("moonmold.reference-profile-extrusion.")],
                    ),
                  ),
                )
              }),
            ) {
            return v(false)
          }
          let group_17809 : V = wait(() => {
            invoke(prop(api_bindings, "load_1"), [])
          })
          let open_studio : V = prop(group_17809, "openStudio")
          wait(() => invoke(open_studio, [text])) |> ignore
          return v(true)
        })
      }),
    )
    |> ignore
    let zh : V = call(
      prop(global_value("navigator"), "language"),
      "startsWith",
      [v("zh")],
    )
    let start : V = invoke(query_node.val, [v("wb-empty")])
    put(
      call(start, "querySelector", [v("h2")]),
      "textContent",
      if truthy(zh) {
        v("新建设计")
      } else {
        v("New design")
      },
    )
    |> ignore
    put(
      call(start, "querySelector", [v("p")]),
      "textContent",
      if truthy(zh) {
        v(
          "描述零件、绘制底面，或打开 STEP 和设计 JSON 文件。",
        )
      } else {
        v(
          "Describe a part, sketch its base or open a STEP or design JSON file.",
        )
      },
    )
    |> ignore
    let open_value : V = invoke(query_node.val, [v("wb-empty-open")])
    put(
      open_value,
      "textContent",
      if truthy(zh) {
        v("打开设计")
      } else {
        v("Open design")
      },
    )
    |> ignore
    put(open_value, "className", v("")) |> ignore
    let primitives : V = call(global_value("document"), "createElement", [
      v("div"),
    ])
    put(primitives, "className", v("wb-command wb-primitives")) |> ignore
    for
      element_18421 in entries(
        sequence([
          sequence([
            v("plan"),
            if truthy(zh) {
              v("AI 设计")
            } else {
              v("AI design")
            },
          ]),
          sequence([
            v("ai"),
            if truthy(zh) {
              v("AI 建模")
            } else {
              v("AI model")
            },
          ]),
          sequence([
            v("assembly"),
            if truthy(zh) {
              v("AI 装配")
            } else {
              v("AI assembly")
            },
          ]),
          sequence([
            v("geometry"),
            if truthy(zh) {
              v("轮廓实体")
            } else {
              v("Profile solid")
            },
          ]),
          sequence([
            v("fit"),
            if truthy(zh) {
              v("容纳盒")
            } else {
              v("Fit box")
            },
          ]),
          sequence([
            v("box"),
            if truthy(zh) {
              v("长方体")
            } else {
              v("Box")
            },
          ]),
          sequence([
            v("cylinder"),
            if truthy(zh) {
              v("圆柱")
            } else {
              v("Cylinder")
            },
          ]),
        ]),
      ) {
      let group_18421 : V = element_18421
      let tool : V = opt(group_18421, "0")
      let title : V = opt(group_18421, "1")
      let create : V = call(global_value("document"), "createElement", [
        v("button"),
      ])
      put(create, "id", combine(v("wb-new-"), tool)) |> ignore
      put(create, "textContent", title) |> ignore
      put(create, "className", v("primary")) |> ignore
      put(
        create,
        "onclick",
        v(fn() -> V {
          promise(() => {
            @host.checked(() => put(primitives, "inert", v(true))) |> ignore
            let attempted = wrap_async(() => {
              let group_18767 : V = wait(() => {
                invoke(prop(api_bindings, "load_2"), [])
              })
              let open_studio : V = prop(group_18767, "openStudio")
              wait(() => invoke(open_studio, [undef(), tool])) |> ignore
              fallthrough
            })
            @host.checked(() => put(primitives, "inert", v(false))) |> ignore
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => {
                let e = thrown
                @host.checked(() => put(live_error.val, "hidden", v(false)))
                |> ignore
                @host.checked(() => {
                  put(live_error.val, "textContent", prop(e, "message"))
                })
                |> ignore
              }
            }
            undef()
          })
        }),
      )
      |> ignore
      call(primitives, "append", [create]) |> ignore
    }
    call(primitives, "append", [open_value]) |> ignore
    call(start, "append", [primitives]) |> ignore
    if truthy(zh) {
      put(prop(global_value("document"), "documentElement"), "lang", v("zh-CN"))
      |> ignore
      let terms : V = obj([
        ("Models", v("模型")),
        ("Profile", v("轮廓")),
        ("Operations", v("操作")),
        ("Sources", v("来源")),
        ("Open", v("打开")),
        ("Export", v("导出")),
        ("Object", v("对象")),
        ("Inspect", v("检查")),
        ("Tools", v("工具")),
        ("Open layout or recipe", v("打开布局或配方")),
        ("Import mesh", v("导入网格")),
        ("Import GLB", v("导入 GLB")),
        ("Solid", v("实体")),
        ("Wireframe", v("线框")),
        ("Isometric", v("等轴")),
        ("Front", v("前视")),
        ("Top", v("俯视")),
        ("Side", v("侧视")),
        ("Bottom", v("底视")),
        ("Explode", v("分解")),
        ("Details", v("详情")),
        (
          "Drag to rotate · Scroll to zoom · Shift-drag to pan",
          v("拖动旋转 · 滚动缩放 · Shift 拖动平移"),
        ),
      ])
      for
        el in entries(
          call(global_value("document"), "querySelectorAll", [
            v(
              ".wb-app button,.wb-app summary,.wb-app a,.wb-view-foot *,.wb-pane-head,.wb-pane-head span",
            ),
          ]),
        ) {
        for n in entries(prop(el, "childNodes")) {
          if truthy(
              then_value(v(same(prop(n, "nodeType"), v(3))), () => {
                call(global_value("Object"), "hasOwn", [
                  terms,
                  call(prop(n, "textContent"), "trim", []),
                ])
              }),
            ) {
            put(
              n,
              "textContent",
              lookup(terms, call(prop(n, "textContent"), "trim", [])),
            )
            |> ignore
          }
        }
      }
    }
    let examples : V = call(global_value("document"), "createElement", [
      v("div"),
    ])
    put(examples, "className", v("wb-command")) |> ignore
    for
      element_20199 in entries(
        sequence([
          sequence([
            v("wb-building"),
            if truthy(zh) {
              v("试用建筑方案")
            } else {
              v("Try a building")
            },
            v("habitat-a.json"),
          ]),
          sequence([
            v("wb-example"),
            if truthy(zh) {
              v("试用装配示例")
            } else {
              v("Try an assembly")
            },
            v("example.json"),
          ]),
        ]),
      ) {
      let group_20199 : V = element_20199
      let id : V = opt(group_20199, "0")
      let text : V = opt(group_20199, "1")
      let file : V = opt(group_20199, "2")
      let sample : V = call(global_value("document"), "createElement", [
        v("button"),
      ])
      put(sample, "textContent", text) |> ignore
      put(sample, "id", id) |> ignore
      put(
        sample,
        "onclick",
        v(fn() -> V {
          promise(() => {
            @host.checked(() => put(examples, "inert", v(true))) |> ignore
            let attempted = wrap_async(() => {
              let group_20566 : V = wait(() => {
                invoke(prop(api_bindings, "load_3"), [])
              })
              let open_studio : V = prop(group_20566, "openStudio")
              let response : V = wait(() => {
                invoke(global_value("fetch"), [
                  combine(v("/workbench/design/"), file),
                ])
              })
              if truthy(v(!truthy(prop(response, "ok")))) {
                return @host.reject(
                  invoke(global_value("Error"), [
                    if truthy(zh) {
                      v("无法载入示例。")
                    } else {
                      v("Could not load example.")
                    },
                  ]),
                )
              }
              ({
                let pending_item = invoke(open_studio, [
                  wait(() => call(response, "text", [])),
                ])
                wait(() => pending_item)
              })
              |> ignore
              fallthrough
            })
            let recovered = wrap_async(() => {
              match attempted {
                Ok(value) => if !same(value, fallthrough) { return value }
                Err(thrown) => {
                  let error_value = thrown
                  @host.checked(() => {
                    put(
                      live_error.val,
                      "textContent",
                      prop(error_value, "message"),
                    )
                  })
                  |> ignore
                  @host.checked(() => put(live_error.val, "hidden", v(false)))
                  |> ignore
                }
              }
              @host.fallthrough
            })
            @host.checked(() => put(examples, "inert", v(false))) |> ignore
            match recovered {
              Ok(value) =>
                if !@host.same(value, @host.fallthrough) {
                  return value
                }
              Err(reason) => return @host.reject(reason)
            }

            undef()
          })
        }),
      )
      |> ignore
      call(examples, "append", [sample]) |> ignore
    }
    call(invoke(query_node.val, [v("wb-empty")]), "append", [examples])
    |> ignore
  }
  optional_method(open_input.val, "addEventListener", [
    v("change"),
    v(fn() -> V {
      if truthy(prop(prop(open_input.val, "files"), "length")) {
        call(call(open_input.val, "closest", [v("form")]), "requestSubmit", [])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("wb-add")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      let first : V = lookup(
        call(invoke(query_node.val, [v("wb-imports")]), "querySelectorAll", [
          v("details"),
        ]),
        if truthy(v(same(page.val, v("layout")))) {
          v(1)
        } else {
          v(0)
        },
      )
      if truthy(first) {
        put(first, "open", v(true)) |> ignore
        call(first, "scrollIntoView", [obj([("block", v("nearest"))])])
        |> ignore
        optional_method(call(first, "querySelector", [v("input")]), "focus", [])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("wb-export")]), "addEventListener", [
    v("click"),
    v(fn() -> V { return tab(v("export"), undef()) }),
  ])
  |> ignore
  call(app.val, "addEventListener", [
    v("invalid"),
    v(fn(event : V) -> V {
      for parent = prop(prop(event, "target"), "parentElement")
          truthy(then_value(parent, () => v(!same(parent, app.val))))
          parent = prop(parent, "parentElement") {
        if truthy(v(same(prop(parent, "tagName"), v("DETAILS")))) {
          put(parent, "open", v(true)) |> ignore
        }
      }
      let panel : V = call(prop(event, "target"), "closest", [
        v("[role=tabpanel]"),
      ])
      if truthy(panel) {
        tab(
          call(prop(panel, "id"), "replace", [v("wb-panel-"), v("")]),
          undef(),
        )
        |> ignore
      }
      undef()
    }),
    v(true),
  ])
  |> ignore
  for
    id in entries(
      sequence([
        v("registration-form"),
        v("face-placement-form"),
        v("fit-envelope-form"),
      ]),
    ) {
    optional_method(invoke(query_node.val, [id]), "addEventListener", [
      v("submit"),
      v(fn() -> V { return set_mode(v("wire")) }),
      v(true),
    ])
    |> ignore
  }
  call(invoke(query_node.val, [v("wb-solid")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(graphics_failed.val) {
        start_viewer() |> ignore
      } else {
        set_mode(v("solid")) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("wb-wire")]), "addEventListener", [
    v("click"),
    v(fn() -> V { return set_mode(v("wire")) }),
  ])
  |> ignore
  for b in entries(call(app.val, "querySelectorAll", [v("[data-view]")])) {
    call(b, "addEventListener", [
      v("click"),
      v(fn() -> V {
        if truthy(v(!same(mode.val, v("solid")))) {
          set_mode(v("solid")) |> ignore
        }
        optional_method(viewer.val, "view", [prop(prop(b, "dataset"), "view")])
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  call(invoke(query_node.val, [v("wb-fit")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      set_mode(v("solid")) |> ignore
      optional_method(viewer.val, "view", [v("fit")]) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("wb-explode")]), "addEventListener", [
    v("input"),
    v(fn(e : V) -> V {
      return optional_method(viewer.val, "setExplode", [
        v(
          number(
            invoke(global_value("Number"), [prop(prop(e, "target"), "value")]),
          ) /
          100.0,
        ),
      ])
    }),
  ])
  |> ignore
  call(global_value("globalThis"), "addEventListener", [
    v("moonmold:preview"),
    v(fn(event : V) -> V {
      let group_26291 : V = prop(event, "detail")
      let scene : V = prop(group_26291, "scene")
      let selected : V = default_value(prop(group_26291, "selected"), () => {
        v("")
      })
      let name : V = default_value(prop(group_26291, "name"), () => v(""))
      let busy : V = default_value(prop(group_26291, "busy"), () => v(false))
      let dirty : V = default_value(prop(group_26291, "dirty"), () => v(false))
      let error_value : V = prop(group_26291, "error")
      if truthy(error_value) {
        put(live_error.val, "textContent", error_value) |> ignore
        put(live_error.val, "hidden", v(false)) |> ignore
      }
      if truthy(
          then_value(then_value(busy, () => v(!truthy(last_busy.val))), () => {
            v(!truthy(graphics_failed.val))
          }),
        ) {
        put(live_error.val, "hidden", v(true)) |> ignore
      }
      ({
        last_busy.val = busy
        last_busy.val
      })
      |> ignore
      let changed : V = v(!same(scene, current_scene.val))
      if truthy(
          then_value(
            then_value(changed, () => v(!truthy(graphics_failed.val))),
            () => v(!truthy(error_value)),
          ),
        ) {
        put(live_error.val, "hidden", v(true)) |> ignore
      }
      ({
        current_scene.val = scene
        current_scene.val
      })
      |> ignore
      if truthy(branch.val) {
        put(
          branch.val,
          "disabled",
          fallback(fallback(busy, () => dirty), () => {
            v(
              !truthy(
                if truthy(v(same(page.val, v("profile")))) {
                  opt(opt(scene, "extrusion"), "recipe")
                } else {
                  opt(scene, "layout")
                },
              ),
            )
          }),
        )
        |> ignore
      }
      ({
        current_name.val = name
        current_name.val
      })
      |> ignore
      ({
        current_selection.val = selected
        current_selection.val
      })
      |> ignore
      put(
        prop(app.val, "dataset"),
        "hasModel",
        invoke(global_value("String"), [v(!truthy(v(!truthy(scene))))]),
      )
      |> ignore
      let empty_layout : V = then_value(v(same(page.val, v("layout"))), () => {
        v(!truthy(scene))
      })
      let zh : V = call(
        prop(global_value("navigator"), "language"),
        "startsWith",
        [v("zh")],
      )
      put(
        invoke(query_node.val, [v("wb-model-title")]),
        "textContent",
        if truthy(empty_layout) {
          if truthy(zh) {
            v("原生 CAD")
          } else {
            v("Native CAD")
          }
        } else {
          name
        },
      )
      |> ignore
      put(
        invoke(query_node.val, [v("wb-empty")]),
        "hidden",
        v(!truthy(v(!truthy(scene)))),
      )
      |> ignore
      put(
        invoke(query_node.val, [v("wb-brief-status")]),
        "textContent",
        if truthy(busy) {
          v("Working…")
        } else if truthy(dirty) {
          v("Unapplied changes")
        } else if truthy(scene) {
          v(
            string(
              optional_method(
                optional_method(opt(prop(scene, "bounds"), "size"), "map", [
                  v(fn(n : V) -> V {
                    return invoke(global_value("Number"), [
                      call(n, "toPrecision", [v(5)]),
                    ])
                  }),
                ]),
                "join",
                [v(" × ")],
              ),
            ) +
            " mm",
          )
        } else if truthy(empty_layout) {
          if truthy(zh) {
            v("仅数字审查")
          } else {
            v("Digital review only")
          }
        } else {
          v("Reference model")
        },
      )
      |> ignore
      put(invoke(query_node.val, [v("wb-open")]), "disabled", busy) |> ignore
      put(invoke(query_node.val, [v("wb-add")]), "disabled", busy) |> ignore
      put(
        invoke(query_node.val, [v("wb-export")]),
        "disabled",
        v(!truthy(scene)),
      )
      |> ignore
      for key in entries(sequence([v("inspect"), v("export")])) {
        put(
          invoke(query_node.val, [v("wb-tab-" + string(key))]),
          "disabled",
          v(!truthy(scene)),
        )
        |> ignore
      }
      put(
        invoke(query_node.val, [v("wb-tab-tools")]),
        "disabled",
        then_value(v(!truthy(scene)), () => v(!truthy(profile_page.val))),
      )
      |> ignore
      for
        b in entries(
          call(app.val, "querySelectorAll", [v("[data-view],#wb-fit")]),
        ) {
        put(b, "disabled", v(!truthy(scene))) |> ignore
      }
      let attempted = wrap_exception(() => {
        optional_method(viewer.val, "setScene", [scene, selected]) |> ignore
        if truthy(changed) {
          put(invoke(query_node.val, [v("wb-explode")]), "value", v("0"))
          |> ignore
          optional_method(viewer.val, "setExplode", [v(0)]) |> ignore
          if truthy(scene) {
            update_groups(scene, selected) |> ignore
          } else {
            call(invoke(query_node.val, [v("wb-objects")]), "replaceChildren", [])
            |> ignore
            call(group_nodes.val, "clear", []) |> ignore
          }
        } else {
          highlight_groups(selected) |> ignore
        }
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let e = thrown
          graphics_error(prop(e, "message")) |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  call(prop(prop(global_value("document"), "body"), "classList"), "add", [
    v("workbench-ready"),
  ])
  |> ignore
  start_viewer() |> ignore
  call(global_value("globalThis"), "dispatchEvent", [
    make(global_value("Event"), [v("moonmold:request-preview")]),
  ])
  |> ignore
  obj([])
}
