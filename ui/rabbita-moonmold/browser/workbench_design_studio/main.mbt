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
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_method,
  optional_invoke,
  optional_lookup,
  wait,
  promise,
  scalar,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn open_studio(arg_0 : V, initial_tool : V) -> V {
  promise(() => {
    let text : V = default_value(arg_0, () => {
      prop(prop(api_bindings, "dependency_1"), "EMPTY")
    })
    let mut visibility : V = undef()
    let mut tree : V = undef()
    let mut scene : V = undef()
    let mut preview : V = undef()
    let mut measure : V = undef()
    let mut render : V = undef()
    let mut label : V = undef()
    let group_889 : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_9"), "layout"), [])
    })
    let dialog : V = prop(group_889, "dialog")
    let get_value : V = prop(group_889, "get")
    let app : V = prop(dialog, "firstElementChild")
    let panel : V = @host.checked(() => invoke(get_value, [v("panel")]))
    let search : V = @host.checked(() => {
      make(prop(prop(api_bindings, "dependency_12"), "Search"), [])
    })
    let studies = invoke(prop(prop(api_bindings, "dependency_13"), "session"), [
      dialog,
    ])
    let mut doc : V = undef()
    let mut source : V = undef()
    let mut projection : V = undef()
    let mut viewer : V = undef()
    let mut selection : V = undef()
    let mut report : V = undef()
    let mut draft : V = undef()
    let mut saved : V = undef()
    let mut mode : V = v("edit")
    let mut busy : V = v(false)
    let mut envelopes : V = v(true)
    let mut isolated : V = v(false)
    let mut redo : V = sequence([])
    let mut cancel_preview : V = undef()
    let mut comparison : V = undef()
    let mut tools : V = undef()
    let mut picked : V = undef()
    let mut picked_doc : V = undef()
    let mut held_layer : V = undef()
    let mut pending : V = v(fn() -> V { return v(false) })
    let discard : V = v(fn() -> V {
      return fallback(v(!truthy(invoke(pending, []))), () => {
        invoke(global_value("confirm"), [
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("Discard edits that have not been previewed?"),
            v("放弃尚未预览的修改？"),
          ]),
        ])
      })
    })
    let identity : V = v(fn() -> V {
      return combine(
        combine(prop(prop(doc, "log"), "head"), call(studies, "stamp", [])),
        call(
          call(
            coalesce(prop(prop(doc, "log"), "observations"), () => sequence([])),
            "map",
            [v(fn(o : V) -> V { return prop(o, "sha256") })],
          ),
          "join",
          [],
        ),
      )
    })
    let unsaved : V = v(fn() -> V {
      return fallback(
        fallback(fallback(opt(tools, "active"), () => draft), () => {
          invoke(pending, [])
        }),
        () => v(!same(invoke(identity, []), saved)),
      )
    })
    let mut close : V = undef()
    close = v(fn() -> V {
      if truthy(busy) {
        optional_invoke(cancel_preview, []) |> ignore
        return undef()
      }
      if truthy(
          then_value(invoke(unsaved, []), () => {
            v(
              !truthy(
                invoke(global_value("confirm"), [
                  invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
                    v("Leave without saving your design changes?"),
                    v("放弃未保存的修改并返回？"),
                  ]),
                ]),
              ),
            )
          }),
        ) {
        return undef()
      }
      call(search, "reset", []) |> ignore
      optional_method(viewer, "dispose", []) |> ignore
      call(dialog, "close", []) |> ignore
      call(dialog, "remove", []) |> ignore
      undef()
    })
    let unload : V = v(fn(e : V) -> V {
      if truthy(invoke(unsaved, [])) {
        call(e, "preventDefault", []) |> ignore
        put(e, "returnValue", v(true)) |> ignore
      }
      undef()
    })
    @host.checked(() => {
      call(dialog, "addEventListener", [
        v("close"),
        v(fn() -> V {
          return call(global_value("window"), "removeEventListener", [
            v("beforeunload"),
            unload,
          ])
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      put(
        dialog,
        "oncancel",
        v(fn(e : V) -> V {
          call(e, "preventDefault", []) |> ignore
          if truthy(busy) {
            optional_invoke(cancel_preview, []) |> ignore
            return undef()
          }
          if truthy(fallback(draft, () => comparison)) {
            if truthy(draft) {
              ({
                draft = absent
                draft
              })
              |> ignore
            } else {
              ({
                comparison = undef()
                comparison
              })
              |> ignore
            }
            invoke(render, []) |> ignore
            return undef()
          }
          if truthy(v(!truthy(optional_method(tools, "cancel", [])))) {
            invoke(close, []) |> ignore
          }
          undef()
        }),
      )
    })
    |> ignore
    @host.checked(() => put(invoke(get_value, [v("close")]), "onclick", close))
    |> ignore
    @host.checked(() => call(dialog, "showModal", [])) |> ignore
    let notice : V = v(fn(message : V, arg_1 : V) -> V {
      let error_value : V = default_value(arg_1, () => v(false))
      let el : V = invoke(get_value, [v("notice")])
      put(el, "hidden", v(!truthy(message))) |> ignore
      put(el, "textContent", message) |> ignore
      call(el, "setAttribute", [
        v("role"),
        if truthy(error_value) {
          v("alert")
        } else {
          v("status")
        },
      ])
      |> ignore
      undef()
    })
    fn lock(value : V) -> V {
      ({
        busy = value
        busy
      })
      |> ignore
      call(app, "setAttribute", [
        v("aria-busy"),
        invoke(global_value("String"), [value]),
      ])
      |> ignore
      for
        node in entries(
          sequence([
            invoke(get_value, [v("tools")]),
            invoke(get_value, [v("actions")]),
            invoke(get_value, [v("options")]),
            invoke(get_value, [v("modes")]),
            invoke(get_value, [v("panel")]),
            invoke(get_value, [v("tabs")]),
            invoke(get_value, [v("filter")]),
            invoke(get_value, [v("tree")]),
            prop(invoke(get_value, [v("save")]), "parentElement"),
          ]),
        ) {
        put(
          node,
          "inert",
          fallback(value, () => {
            invoke(global_value("Boolean"), [
              then_value(opt(tools, "active"), () => {
                call(
                  sequence([
                    invoke(get_value, [v("modes")]),
                    invoke(get_value, [v("tree")]),
                    invoke(get_value, [v("filter")]),
                  ]),
                  "includes",
                  [node],
                )
              }),
            ])
          }),
        )
        |> ignore
      }
      undef()
    }
    fn run_action(fn_value : V, recover : (() -> Unit)?) -> V {
      promise(() => {
        if truthy(busy) {
          return undef()
        }
        @host.checked(() => lock(v(true))) |> ignore
        @host.checked(() => {
          invoke(notice, [
            invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
              v("Checking geometry…"),
              v("正在核对几何…"),
            ]),
          ])
        })
        |> ignore
        let attempted = wrap_async(() => {
          wait(() => invoke(fn_value, [])) |> ignore
          @host.checked(() => invoke(notice, [v("")])) |> ignore
          fallthrough
        })
        let recovered = wrap_async(() => {
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => {
              let error_value = thrown
              @host.checked(() => {
                invoke(notice, [
                  if truthy(v(same(prop(error_value, "name"), v("AbortError")))) {
                    v("")
                  } else {
                    prop(error_value, "message")
                  },
                  v(true),
                ])
              })
              |> ignore
              if recover is Some(retry) {
                @host.checked(() => {
                  retry()
                  undef()
                })
                |> ignore
              }
            }
          }
          @host.fallthrough
        })
        @host.checked(() => lock(v(false))) |> ignore
        match recovered {
          Ok(value) => if !@host.same(value, @host.fallthrough) { return value }
          Err(reason) => return @host.reject(reason)
        }

        undef()
      })
    }
    fn action(fn_value : V) -> V {
      run_action(fn_value, None)
    }
    @host.checked(() => {
      invoke(notice, [
        invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
          v("Opening editable source…"),
          v("正在打开可编辑源…"),
        ]),
      ])
    })
    |> ignore
    @host.checked(() => lock(v(true))) |> ignore
    let attempted = wrap_async(() => {
      ({
        doc = wait(() => call(studies, "read", [text]))
        doc
      })
      |> ignore
      if truthy(
          then_value(v(same(prop(prop(doc, "state"), "type"), v("scene"))), () => {
            fallback(prop(prop(prop(doc, "log"), "changes"), "length"), () => {
              opt(prop(prop(doc, "log"), "chapters"), "length")
            })
          }),
        ) {
        @host.checked(() => {
          mode = v("history")
          mode
        })
        |> ignore
      }
      ({
        source = prop(
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_7"), "openDesign"), [
              prop(prop(doc, "log"), "source"),
            ])
          }),
          "state",
        )
        source
      })
      |> ignore
      ({
        projection = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "project"), [
            prop(doc, "state"),
          ])
        })
        projection
      })
      |> ignore
      ({
        doc = prop(
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_11"), "review"), [
              doc, projection,
            ])
          }),
          "doc",
        )
        doc
      })
      |> ignore
      @host.checked(() => {
        saved = invoke(identity, [])
        saved
      })
      |> ignore
      @host.checked(() => {
        selection = lookup(prop(prop(doc, "state"), "ids"), v(0))
        selection
      })
      |> ignore
      @host.checked(() => {
        viewer = make(prop(prop(api_bindings, "dependency_6"), "SolidViewer"), [
          call(dialog, "querySelector", [v("canvas")]),
          obj([
            (
              "onChange",
              v(fn() -> V { return optional_method(tools, "update", []) }),
            ),
            (
              "onError",
              v(fn(message : V) -> V {
                return invoke(notice, [message, v(true)])
              }),
            ),
          ]),
        ])
        viewer
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => call(dialog, "close", [])) |> ignore
        @host.checked(() => call(dialog, "remove", [])) |> ignore
        return @host.reject(error_value)
      }
    }
    @host.checked(() => lock(v(false))) |> ignore
    @host.checked(() => invoke(notice, [v("")])) |> ignore
    @host.checked(() => {
      call(global_value("window"), "addEventListener", [
        v("beforeunload"),
        unload,
      ])
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(get_value, [v("title")]),
        "textContent",
        if truthy(
            v(
              same(
                prop(prop(doc, "log"), "source"),
                prop(prop(api_bindings, "dependency_1"), "EMPTY"),
              ),
            ),
          ) {
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("Untitled"),
            v("未命名设计"),
          ])
        } else {
          prop(prop(prop(doc, "state"), "request"), "project")
        },
      )
    })
    |> ignore
    fn tree_size(collapsed : V) -> V {
      put(
        prop(dialog, "dataset"),
        "collapsed",
        invoke(global_value("String"), [collapsed]),
      )
      |> ignore
      call(invoke(get_value, [v("objects")]), "setAttribute", [
        v("aria-expanded"),
        invoke(global_value("String"), [v(!truthy(collapsed))]),
      ])
      |> ignore
      undef()
    }
    @host.checked(() => {
      tree_size(
        prop(
          call(global_value("window"), "matchMedia", [
            v("(min-width:761px) and (max-width:1080px)"),
          ]),
          "matches",
        ),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(get_value, [v("objects")]),
        "onclick",
        v(fn() -> V {
          return tree_size(
            v(!same(prop(prop(dialog, "dataset"), "collapsed"), v("true"))),
          )
        }),
      )
    })
    |> ignore
    fn expand(value : V) -> V {
      put(
        prop(dialog, "dataset"),
        "expanded",
        invoke(global_value("String"), [value]),
      )
      |> ignore
      call(invoke(get_value, [v("expand")]), "setAttribute", [
        v("aria-expanded"),
        invoke(global_value("String"), [value]),
      ])
      |> ignore
      put(
        invoke(get_value, [v("expand")]),
        "textContent",
        if truthy(value) {
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("Show canvas"),
            v("返回画布"),
          ])
        } else {
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("Expand details"),
            v("展开详情"),
          ])
        },
      )
      |> ignore
      undef()
    }
    let viewport : V = prop(global_value("window"), "visualViewport")
    fn fit_keyboard() -> V {
      let editing : V = then_value(
        then_value(viewport, () => v(same(prop(viewport, "scale"), v(1)))),
        () => {
          v(
            number(prop(viewport, "height")) <
            number(prop(global_value("window"), "innerHeight")) - 100.0,
          )
        },
      )
      put(
        prop(app, "style"),
        "height",
        if truthy(editing) {
          combine(prop(viewport, "height"), v("px"))
        } else {
          v("")
        },
      )
      |> ignore
      put(
        prop(dialog, "dataset"),
        "keyboard",
        invoke(global_value("String"), [v(!truthy(v(!truthy(editing))))]),
      )
      |> ignore
      if truthy(editing) {
        optional_method(
          prop(global_value("document"), "activeElement"),
          "scrollIntoView",
          [obj([("block", v("nearest"))])],
        )
        |> ignore
      }
      undef()
    }
    optional_method(viewport, "addEventListener", [v("resize"), v(fit_keyboard)])
    |> ignore
    @host.checked(() => {
      call(dialog, "addEventListener", [
        v("close"),
        v(fn() -> V {
          return optional_method(viewport, "removeEventListener", [
            v("resize"),
            v(fit_keyboard),
          ])
        }),
        obj([("once", v(true))]),
      ])
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(get_value, [v("expand")]),
        "onclick",
        v(fn() -> V {
          return expand(
            v(!same(prop(prop(dialog, "dataset"), "expanded"), v("true"))),
          )
        }),
      )
    })
    |> ignore
    let switch_mode : V = v(fn(key : V) -> V {
      if truthy(
          fallback(
            fallback(busy, () => {
              then_value(v(!truthy(prop(tools, "active"))), () => {
                v(same(mode, key))
              })
            }),
            () => v(!truthy(invoke(discard, []))),
          ),
        ) {
        return undef()
      }
      ({
        mode = key
        mode
      })
      |> ignore
      ({
        report = absent
        report
      })
      |> ignore
      invoke(render, []) |> ignore
      undef()
    })
    let modeling : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_9"), "button"), [
        invoke(get_value, [v("modes")]),
        invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
          v("Model"),
          v("建模"),
        ]),
        v(fn() -> V { return invoke(switch_mode, [v("edit")]) }),
      ])
    })
    let reviewing_mode : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_9"), "button"), [
        invoke(get_value, [v("modes")]),
        invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
          v("Review"),
          v("审阅"),
        ]),
        v(fn() -> V { return invoke(switch_mode, [v("history")]) }),
      ])
    })
    fn shared_edits(actions : V) -> V {
      let state = prop(doc, "state")
      let op = opt(lookup(actions, v(0)), "kind")
      if same(prop(state, "type"), v("scene")) &&
        (same(op, v("move")) || same(op, v("parameter"))) {
        let model = prop(api_bindings, "dependency_7")
        let item = invoke(prop(model, "occurrence"), [state, selection])
        let def = call(invoke(prop(model, "definitions"), [state]), "get", [
          prop(item, "part"),
        ])
        if truthy(prop(def, "assemblyLink")) {
          let group = invoke(
            prop(prop(api_bindings, "dependency_14"), "gripChange"),
            [prop(def, "assemblyLink"), selection, actions],
          )
          return group
        }
      }

      actions
    }
    fn choose(id : V) -> V {
      if truthy(
          fallback(
            fallback(
              fallback(
                fallback(fallback(busy, () => draft), () => comparison),
                () => prop(tools, "active"),
              ),
              () => v(same(selection, id)),
            ),
            () => v(!truthy(invoke(discard, []))),
          ),
        ) {
        return undef()
      }
      ({
        selection = id
        selection
      })
      |> ignore
      ({
        report = absent
        report
      })
      |> ignore
      invoke(render, []) |> ignore
      undef()
    }
    @host.checked(() => {
      tools = invoke(prop(prop(api_bindings, "dependency_2"), "canvasTools"), [
        obj([
          ("viewer", viewer),
          ("canvas", call(dialog, "querySelector", [v("canvas")])),
          ("get", get_value),
          ("dialog", dialog),
          ("choose", v(choose)),
          (
            "picked",
            v(fn(hit : V) {
              picked = hit
              picked_doc = doc
            }),
          ),
          (
            "allowed",
            v(fn(active : V) -> V {
              return then_value(
                then_value(v(!truthy(busy)), () => v(!truthy(active))),
                () => invoke(discard, []),
              )
            }),
          ),
          (
            "submit",
            v(fn(actions : V) -> V {
              let mapped = shared_edits(actions)
              return invoke(preview, [mapped, absent, v(same(actions, mapped))])
            }),
          ),
          (
            "measure",
            v(fn(check : V, replace : V) -> V {
              invoke(measure, [check, replace])
            }),
          ),
          ("notice", notice),
          ("reset", v(fn() -> V { invoke(render, []) })),
        ]),
      ])
      tools
    })
    |> ignore
    @host.checked(() => {
      call(dialog, "addEventListener", [
        v("keydown"),
        v(fn(e : V) -> V {
          if truthy(
              fallback(
                fallback(
                  fallback(fallback(busy, () => draft), () => comparison),
                  () => prop(tools, "active"),
                ),
                () => {
                  call(
                    make(global_value("RegExp"), [
                      v("INPUT|SELECT|TEXTAREA"),
                      v(""),
                    ]),
                    "test",
                    [prop(prop(e, "target"), "tagName")],
                  )
                },
              ),
            ) {
            return undef()
          }
          if truthy(
              then_value(
                fallback(prop(e, "ctrlKey"), () => prop(e, "metaKey")),
                () => v(same(call(prop(e, "key"), "toLowerCase", []), v("z"))),
              ),
            ) {
            call(e, "preventDefault", []) |> ignore
            call(
              invoke(get_value, [
                if truthy(prop(e, "shiftKey")) {
                  v("redo")
                } else {
                  v("undo")
                },
              ]),
              "click",
              [],
            )
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(dialog, "addEventListener", [
        v("keydown"),
        v(fn(e : V) -> V {
          if truthy(
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        fallback(fallback(v(!truthy(draft)), () => busy), () => {
                          v(!same(prop(e, "code"), v("KeyB")))
                        }),
                        () => prop(e, "repeat"),
                      ),
                      () => prop(e, "altKey"),
                    ),
                    () => prop(e, "metaKey"),
                  ),
                  () => prop(e, "ctrlKey"),
                ),
                () => {
                  call(
                    make(global_value("RegExp"), [
                      v("INPUT|TEXTAREA|SELECT"),
                      v(""),
                    ]),
                    "test",
                    [prop(prop(e, "target"), "tagName")],
                  )
                },
              ),
            ) {
            return undef()
          }
          ({
            held_layer = call(
              invoke(get_value, [v("tools")]),
              "querySelector",
              [v("[aria-pressed=\"true\"]")],
            )
            held_layer
          })
          |> ignore
          call(
            call(invoke(get_value, [v("tools")]), "querySelector", [
              v("[data-layer=\"original\"]"),
            ]),
            "click",
            [],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    fn restore_layer() -> V {
      if truthy(v(!truthy(busy))) {
        optional_method(held_layer, "click", []) |> ignore
      }
      ({
        held_layer = absent
        held_layer
      })
      |> ignore
      undef()
    }
    @host.checked(() => {
      call(dialog, "addEventListener", [
        v("keyup"),
        v(fn(e : V) -> V {
          if truthy(v(same(prop(e, "code"), v("KeyB")))) {
            restore_layer() |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(global_value("window"), "addEventListener", [
        v("blur"),
        v(restore_layer),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(dialog, "addEventListener", [
        v("close"),
        v(fn() -> V {
          return call(global_value("window"), "removeEventListener", [
            v("blur"),
            v(restore_layer),
          ])
        }),
        obj([("once", v(true))]),
      ])
    })
    |> ignore
    for b in entries(call(dialog, "querySelectorAll", [v("[data-view]")])) {
      @host.checked(() => {
        put(
          b,
          "onclick",
          v(fn() -> V {
            return call(viewer, "view", [prop(prop(b, "dataset"), "view")])
          }),
        )
      })
      |> ignore
    }
    @host.checked(() => {
      put(
        invoke(get_value, [v("fit")]),
        "onclick",
        v(fn() -> V { return call(viewer, "view", [v("fit")]) }),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        invoke(get_value, [v("focus")]),
        "onclick",
        v(fn() -> V {
          ({
            isolated = v(!truthy(isolated))
            isolated
          })
          |> ignore
          call(invoke(get_value, [v("focus")]), "setAttribute", [
            v("aria-pressed"),
            invoke(global_value("String"), [isolated]),
          ])
          |> ignore
          put(
            invoke(get_value, [v("focus")]),
            "textContent",
            if truthy(isolated) {
              invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
                v("Show all"),
                v("全部显示"),
              ])
            } else {
              invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
                v("Isolate"),
                v("单独显示"),
              ])
            },
          )
          |> ignore
          invoke(scene, [fallback(opt(draft, "p"), () => projection)]) |> ignore
          call(viewer, "view", [v("fit")]) |> ignore
          undef()
        }),
      )
    })
    |> ignore
    let filter : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_9"), "field"), [
        invoke(get_value, [v("filter")]),
        invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
          v("Find instance"),
          v("查找实例"),
        ]),
        v(""),
        v("search"),
      ])
    })
    @host.checked(() => {
      put(filter, "oninput", v(fn() -> V { invoke(tree, []) }))
    })
    |> ignore
    let show_envelopes : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_9"), "field"), [
        invoke(get_value, [v("filter")]),
        invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
          v("Show envelopes"),
          v("显示占位体"),
        ]),
        v(""),
        v("checkbox"),
      ])
    })
    @host.checked(() => put(show_envelopes, "checked", v(true))) |> ignore
    @host.checked(() => {
      put(
        prop(show_envelopes, "parentElement"),
        "hidden",
        v(
          !truthy(
            prop(
              prop(prop(prop(doc, "state"), "request"), "envelopes"),
              "length",
            ),
          ),
        ),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        show_envelopes,
        "onchange",
        v(fn() -> V {
          let active_before_toggle : V = selection
          let hidden : V = make(global_value("Set"), [
            call(
              prop(prop(prop(doc, "state"), "request"), "envelopes"),
              "map",
              [v(fn(d : V) -> V { return prop(d, "part") })],
            ),
          ])
          if truthy(
              then_value(v(!truthy(prop(show_envelopes, "checked"))), () => {
                call(hidden, "has", [invoke(label, [selection])])
              }),
            ) {
            let replacement : V = call(
              prop(prop(doc, "state"), "ids"),
              "find",
              [
                v(fn(id : V) -> V {
                  return v(!truthy(call(hidden, "has", [invoke(label, [id])])))
                }),
              ],
            )
            if truthy(
                fallback(
                  fallback(fallback(v(!truthy(replacement)), () => draft), () =>
                    comparison),
                  () => v(!truthy(invoke(discard, []))),
                ),
              ) {
              put(show_envelopes, "checked", v(true)) |> ignore
              return undef()
            }
            ({
              selection = replacement
              selection
            })
            |> ignore
          }
          ({
            envelopes = prop(show_envelopes, "checked")
            envelopes
          })
          |> ignore
          if truthy(
              then_value(v(!truthy(envelopes)), () => {
                fallback(v(!same(selection, active_before_toggle)), () => {
                  then_value(report, () => {
                    call(hidden, "has", [
                      invoke(label, [prop(prop(report, "check"), "other")]),
                    ])
                  })
                })
              }),
            ) {
            ({
              report = absent
              report
            })
            |> ignore
            invoke(render, []) |> ignore
            return undef()
          }
          invoke(visibility, []) |> ignore
          invoke(tree, []) |> ignore
          undef()
        }),
      )
    })
    |> ignore
    let tabs : V = @host.checked(() => make(global_value("Map"), []))
    for
      element_9118 in entries(
        sequence([
          sequence([
            v("edit"),
            invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
              v("Edit"),
              v("编辑"),
            ]),
          ]),
          sequence([
            v("check"),
            invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
              v("Inspect"),
              v("检查"),
            ]),
          ]),
          sequence([
            v("history"),
            invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
              v("Changes"),
              v("变更"),
            ]),
          ]),
        ]),
      ) {
      let group_9118 : V = element_9118
      let key : V = opt(group_9118, "0")
      let title : V = opt(group_9118, "1")
      @host.checked(() => {
        call(tabs, "set", [
          key,
          invoke(prop(prop(api_bindings, "dependency_9"), "button"), [
            invoke(get_value, [v("tabs")]),
            title,
            v(fn() -> V {
              if truthy(
                  fallback(v(same(mode, key)), () => {
                    v(!truthy(invoke(discard, [])))
                  }),
                ) {
                return undef()
              }
              ({
                mode = key
                mode
              })
              |> ignore
              ({
                report = absent
                report
              })
              |> ignore
              invoke(render, []) |> ignore
              undef()
            }),
          ]),
        ])
      })
      |> ignore
    }
    label = v(fn(id : V) -> V {
      return prop(
        invoke(prop(prop(api_bindings, "dependency_7"), "occurrence"), [
          prop(doc, "state"),
          id,
        ]),
        "part",
      )
    })
    visibility = v(fn() -> V {
      if truthy(isolated) {
        return undef()
      }
      let envelope_names : V = make(global_value("Set"), [
        call(prop(prop(prop(doc, "state"), "request"), "envelopes"), "map", [
          v(fn(d : V) -> V { return prop(d, "part") }),
        ]),
      ])
      call(viewer, "setVisibility", [
        call(prop(prop(doc, "state"), "ids"), "filter", [
          v(fn(id : V) -> V {
            return call(envelope_names, "has", [invoke(label, [id])])
          }),
        ]),
        envelopes,
      ])
      |> ignore
      undef()
    })
    tree = v(fn() -> V {
      let list : V = invoke(get_value, [v("tree")])
      let position : V = sequence([
        prop(list, "scrollTop"),
        prop(list, "scrollLeft"),
      ])
      call(list, "replaceChildren", []) |> ignore
      let envelope_names : V = make(global_value("Set"), [
        call(prop(prop(prop(doc, "state"), "request"), "envelopes"), "map", [
          v(fn(d : V) -> V { return prop(d, "part") }),
        ]),
      ])
      put(
        invoke(get_value, [v("count")]),
        "textContent",
        combine(
          combine(
            invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
              v("Instances"),
              v("实例"),
            ]),
            v(" · "),
          ),
          prop(prop(prop(doc, "state"), "ids"), "length"),
        ),
      )
      |> ignore
      call(prop(prop(doc, "state"), "ids"), "forEach", [
        v(fn(id : V, i : V) -> V {
          let name : V = invoke(label, [id])
          let envelope : V = call(envelope_names, "has", [name])
          if truthy(
              fallback(then_value(envelope, () => v(!truthy(envelopes))), () => {
                v(
                  !truthy(
                    call(
                      call(combine(combine(name, v(" ")), id), "toLowerCase", []),
                      "includes",
                      [call(prop(filter, "value"), "toLowerCase", [])],
                    ),
                  ),
                )
              }),
            ) {
            return undef()
          }
          let b : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "button"),
            [list, v(""), v(fn() -> V { return choose(id) })],
          )
          put(prop(b, "dataset"), "instance", id) |> ignore
          put(b, "title", combine(combine(name, v(" · ")), id)) |> ignore
          call(b, "setAttribute", [
            v("aria-pressed"),
            invoke(global_value("String"), [v(same(id, selection))]),
          ])
          |> ignore
          put(
            b,
            "disabled",
            fallback(v(!truthy(v(!truthy(draft)))), () => {
              v(!truthy(v(!truthy(comparison))))
            }),
          )
          |> ignore
          put(
            prop(
              invoke(prop(prop(api_bindings, "dependency_9"), "element"), [
                b,
                v("i"),
              ]),
              "style",
            ),
            "background",
            coalesce(
              opt(
                opt(call(prop(projection, "world"), "get", [id]), "local"),
                "color",
              ),
              () => {
                lookup(
                  prop(prop(api_bindings, "dependency_6"), "partPalette"),
                  v(
                    number(i).mod(
                      scalar(
                        prop(prop(api_bindings, "dependency_6"), "partPalette"),
                        "length",
                      ),
                    ),
                  ),
                )
              },
            ),
          )
          |> ignore
          invoke(prop(prop(api_bindings, "dependency_9"), "element"), [
            b,
            v("span"),
            name,
          ])
          |> ignore
          invoke(prop(prop(api_bindings, "dependency_9"), "element"), [
            b,
            v("small"),
            combine(
              if truthy(envelope) {
                invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
                  v("Env "),
                  v("占位 "),
                ])
              } else {
                v("")
              },
              id,
            ),
          ])
          |> ignore
          undef()
        }),
      ])
      |> ignore
      if truthy(v(!truthy(prop(prop(prop(doc, "state"), "ids"), "length")))) {
        invoke(prop(prop(api_bindings, "dependency_9"), "element"), [
          list,
          v("p"),
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("No objects yet."),
            v("尚无对象。"),
          ]),
        ])
        |> ignore
      }
      if truthy(v(!truthy(prop(list, "childElementCount")))) {
        invoke(prop(prop(api_bindings, "dependency_9"), "element"), [
          list,
          v("p"),
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("No matching instances."),
            v("没有匹配的实例。"),
          ]),
        ])
        |> ignore
      }
      put(list, "scrollTop", lookup(position, v(0))) |> ignore
      put(list, "scrollLeft", lookup(position, v(1))) |> ignore
      let unused : V = invoke(get_value, [v("unused")])
      call(unused, "replaceChildren", []) |> ignore
      let names : V = make(global_value("Set"), [
        call(
          prop(
            prop(prop(prop(doc, "state"), "request"), "assembly"),
            "instances",
          ),
          "map",
          [v(fn(p : V) -> V { return prop(p, "part") })],
        ),
      ])
      let missing : V = call(
        prop(prop(prop(doc, "state"), "request"), "parts"),
        "filter",
        [
          v(fn(d : V) -> V {
            return v(!truthy(call(names, "has", [prop(d, "part")])))
          }),
        ],
      )
      if truthy(prop(missing, "length")) {
        invoke(prop(prop(api_bindings, "dependency_9"), "element"), [
          invoke(prop(prop(api_bindings, "dependency_9"), "section"), [unused]),
          v("p"),
          combine(
            invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
              v("Unplaced · "),
              v("未放置 · "),
            ]),
            call(
              call(missing, "map", [
                v(fn(p : V) -> V { return prop(p, "part") }),
              ]),
              "join",
              [v(", ")],
            ),
          ),
        ])
        |> ignore
      }
      undef()
    })
    let mut pair_camera : V = undef()
    fn locate(row : V, control : V) -> V {
      expand(v(false)) |> ignore
      let on : V = v(
        !same(call(control, "getAttribute", [v("aria-pressed")]), v("true")),
      )
      if truthy(draft) {
        call(
          call(invoke(get_value, [v("tools")]), "querySelector", [
            v("[data-layer=\"candidate\"]"),
          ]),
          "click",
          [],
        )
        |> ignore
      }
      let p : V = coalesce(opt(draft, "p"), () => projection)
      invoke(scene, [p, if truthy(on) { row } else { absent }]) |> ignore
      let measured : V = then_value(then_value(on, () => prop(row, "report")), () => {
        v(
          !truthy(
            invoke(prop(prop(api_bindings, "dependency_11"), "detailMissing"), [
              p,
              prop(row, "check"),
            ]),
          ),
        )
      })
      call(tools, "bindOverlay", [
        if truthy(measured) {
          sequence([
            invoke(prop(prop(api_bindings, "dependency_0"), "witnessLines"), [
              prop(prop(row, "report"), "result"),
            ]),
          ])
        } else {
          sequence([])
        },
      ])
      |> ignore
      if truthy(on) {
        call(control, "setAttribute", [v("aria-pressed"), v("true")]) |> ignore
      }
      undef()
    }
    scene = v(fn(p : V, pair : V) -> V {
      for
        btn in entries(
          call(panel, "querySelectorAll", [v(".d-locate[aria-pressed=true]")]),
        ) {
        call(btn, "setAttribute", [v("aria-pressed"), v("false")]) |> ignore
      }
      let marker : V = coalesce(opt(pair, "report"), () => report)
      if truthy(prop(p, "files")) {
        for element_12202 in entries(prop(p, "world")) {
          let group_12202 : V = element_12202
          let id : V = opt(group_12202, "0")
          let item : V = opt(group_12202, "1")
          call(viewer, "setColor", [id, prop(prop(item, "local"), "color")])
          |> ignore
        }
      }
      let camera : V = coalesce(pair_camera, () => {
        invoke(global_value("structuredClone"), [prop(viewer, "camera")])
      })
      ({
        pair_camera = if truthy(pair) { camera } else { absent }
        pair_camera
      })
      |> ignore
      let keep : V = v(!truthy(v(!truthy(prop(viewer, "scene")))))
      let visible : V = if truthy(pair) {
        sequence([
          prop(prop(pair, "check"), "id"),
          prop(prop(pair, "check"), "other"),
        ])
      } else if truthy(
          then_value(
            then_value(
              then_value(v(!truthy(draft)), () => v(!truthy(comparison))),
              () => isolated,
            ),
            () => call(prop(p, "world"), "has", [selection]),
          ),
        ) {
        if truthy(report) {
          sequence([
            prop(prop(report, "check"), "id"),
            prop(prop(report, "check"), "other"),
          ])
        } else {
          sequence([selection])
        }
      } else {
        absent
      }
      if truthy(v(!truthy(visible))) {
        call(viewer, "setScene", [
          prop(p, "scene"),
          selection,
          opt(draft, "frame"),
        ])
        |> ignore
      } else {
        let subset : V = invoke(
          prop(prop(api_bindings, "dependency_8"), "placedScene"),
          [prop(p, "world"), visible],
        )
        for id in entries(visible) {
          call(viewer, "setColor", [
            id,
            coalesce(
              prop(prop(call(prop(p, "world"), "get", [id]), "local"), "color"),
              () => {
                lookup(
                  prop(prop(api_bindings, "dependency_6"), "partPalette"),
                  v(
                    number(
                      call(prop(prop(doc, "state"), "ids"), "indexOf", [id]),
                    ).mod(
                      scalar(
                        prop(prop(api_bindings, "dependency_6"), "partPalette"),
                        "length",
                      ),
                    ),
                  ),
                )
              },
            ),
          ])
          |> ignore
        }
        call(viewer, "setScene", [
          subset,
          coalesce(opt(opt(pair, "check"), "id"), () => selection),
        ])
        |> ignore
      }
      if truthy(then_value(keep, () => v(!truthy(pair)))) {
        call(global_value("Object"), "assign", [prop(viewer, "camera"), camera])
        |> ignore
      }
      put(
        viewer,
        "witnesses",
        if truthy(
            then_value(opt(opt(marker, "result"), "a"), () => {
              v(
                !truthy(
                  invoke(
                    prop(prop(api_bindings, "dependency_11"), "detailMissing"),
                    [p, prop(marker, "check")],
                  ),
                ),
              )
            }),
          ) {
          sequence([
            obj([
              ("id", prop(prop(marker, "check"), "id")),
              ("triangle", prop(prop(prop(marker, "result"), "a"), "triangle")),
              ("color", v("#43ebfa")),
            ]),
            obj([
              ("id", prop(prop(marker, "check"), "other")),
              ("triangle", prop(prop(prop(marker, "result"), "b"), "triangle")),
              ("color", v("#ff8cca")),
            ]),
          ])
        } else {
          sequence([])
        },
      )
      |> ignore
      if truthy(v(!truthy(pair))) {
        invoke(visibility, []) |> ignore
      }
      let proxy : V = then_value(prop(p, "large"), () => {
        fallback(v(!truthy(visible)), () => {
          call(visible, "some", [
            v(fn(id : V) -> V {
              return prop(
                prop(call(prop(p, "world"), "get", [id]), "local"),
                "overview",
              )
            }),
          ])
        })
      })
      put(
        invoke(get_value, [v("scope")]),
        "textContent",
        if truthy(proxy) {
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("Bounds overview · detail on request"),
            v("包围盒概览 · 按需载入原网格"),
          ])
        } else if truthy(prop(p, "files")) {
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("STL surface · mm"),
            v("STL 表面 · mm"),
          ])
        } else {
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("Digital geometry · mm"),
            v("数字几何 · mm"),
          ])
        },
      )
      |> ignore
      call(prop(invoke(get_value, [v("scope")]), "classList"), "toggle", [
        v("d-overview"),
        proxy,
      ])
      |> ignore
      put(
        invoke(get_value, [v("size")]),
        "textContent",
        combine(
          call(
            coalesce(opt(opt(prop(viewer, "scene"), "triangles"), "length"), () => {
              v(0)
            }),
            "toLocaleString",
            [],
          ),
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v(" triangles"),
            v(" 个三角形"),
          ]),
        ),
      )
      |> ignore
      undef()
    })
    fn apply_value(next : V, p : V) -> V {
      let change : V = optional_lookup(
        opt(
          call(prop(prop(next, "log"), "changes"), "at", [v(-1.0)]),
          "actions",
        ),
        v(0),
      )
      if truthy(
          call(
            sequence([
              v("addBox"),
              v("addCylinder"),
              v("duplicate"),
              v("assembly"),
            ]),
            "includes",
            [opt(change, "kind")],
          ),
        ) {
        ({
          selection = prop(change, "id")
          selection
        })
        |> ignore
        put(filter, "value", v("")) |> ignore
        ({
          isolated = v(false)
          isolated
        })
        |> ignore
        ({
          mode = v("edit")
          mode
        })
        |> ignore
      }
      ({
        doc = next
        doc
      })
      |> ignore
      ({
        projection = p
        projection
      })
      |> ignore
      ({
        draft = absent
        draft
      })
      |> ignore
      ({
        comparison = undef()
        comparison
      })
      |> ignore
      ({
        report = absent
        report
      })
      |> ignore
      ({
        redo = sequence([])
        redo
      })
      |> ignore
      invoke(render, []) |> ignore
      undef()
    }
    let feature_preview = v(fn(a : V) {
      invoke(preview, [
        if truthy(call(global_value("Array"), "isArray", [a])) {
          a
        } else {
          sequence([a])
        },
        absent,
        v(false),
      ])
      |> ignore
    })
    fn offer_profile_revision(rail : V, first : V) -> Unit {
      let model = prop(api_bindings, "dependency_7")
      let before = prop(doc, "state")
      let def = if truthy(prop(first, "create")) {
        undef()
      } else {
        let item = invoke(prop(model, "occurrence"), [before, prop(first, "id")])
        call(invoke(prop(model, "definitions"), [before]), "get", [
          prop(item, "part"),
        ])
      }
      invoke(prop(prop(api_bindings, "dependency_14"), "reviseGeometry"), [
        rail, first, def, feature_preview, before,
      ])
      |> ignore
    }
    preview = v(fn(actions : V, input : V, arg_2 : V) -> V {
      let direct : V = default_value(arg_2, () => v(false))
      if truthy(
          then_value(v(!truthy(input)), () => {
            v(!truthy(prop(actions, "length")))
          }),
        ) {
        invoke(notice, [
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("Change a value to preview it."),
            v("请先修改一个数值。"),
          ]),
        ])
        |> ignore
        return undef()
      }
      run_action(
        v(fn() -> V {
          promise(() => {
            let controller : V = @host.checked(() => {
              make(global_value("AbortController"), [])
            })
            @host.checked(() => {
              cancel_preview = v(fn() -> V {
                call(controller, "abort", []) |> ignore
                call(search, "reset", []) |> ignore
                undef()
              })
              cancel_preview
            })
            |> ignore
            @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_9"), "button"), [
                invoke(get_value, [v("notice")]),
                invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
                  v("Stop calculation"),
                  v("停止计算"),
                ]),
                cancel_preview,
              ])
            })
            |> ignore
            let attempted = wrap_async(() => {
              let options : V = @host.checked(() => {
                obj([
                  ("signal", prop(controller, "signal")),
                  (
                    "send",
                    v(fn(url : V, body : V) -> V {
                      return invoke(
                        prop(prop(api_bindings, "dependency_8"), "post"),
                        [url, body, prop(controller, "signal")],
                      )
                    }),
                  ),
                  (
                    "run",
                    v(fn(p : V, c : V) -> V {
                      return call(search, "run", [p, c])
                    }),
                  ),
                ])
              })
              let result_value : V = if truthy(input) {
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_4"), "compare"), [
                    doc, projection, input, options,
                  ])
                })
              } else {
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_11"), "candidate"),
                    [doc, projection, actions, options],
                  )
                })
              }
              @host.checked(() => {
                call(prop(controller, "signal"), "throwIfAborted", [])
              })
              |> ignore
              @host.checked(() => {
                report = absent
                report
              })
              |> ignore
              if truthy(input) {
                @host.checked(() => {
                  comparison = obj([
                    ("input", input),
                    ("rows", result_value),
                    ("view", projection),
                  ])
                  comparison
                })
                |> ignore
              } else if truthy(
                  then_value(direct, () => {
                    fallback(
                      v(
                        same(
                          prop(lookup(actions, v(0)), "kind"),
                          v("removeObject"),
                        ),
                      ),
                      () => {
                        then_value(
                          then_value(
                            v(
                              !truthy(
                                prop(prop(result_value, "targets"), "length"),
                              ),
                            ),
                            () => {
                              v(
                                !truthy(
                                  prop(
                                    prop(
                                      prop(result_value, "coverage"),
                                      "hints",
                                    ),
                                    "length",
                                  ),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !truthy(
                                prop(prop(result_value, "coverage"), "limited"),
                              ),
                            )
                          },
                        )
                      },
                    )
                  }),
                ) {
                @host.checked(() => {
                  apply_value(
                    prop(result_value, "next"),
                    prop(result_value, "p"),
                  )
                })
                |> ignore
                return undef()
              } else {
                @host.checked(() => {
                  draft = result_value
                  draft
                })
                |> ignore
                if truthy(
                    then_value(prop(viewer, "prepared"), () => {
                      v(!truthy(isolated))
                    }),
                  ) {
                  @host.checked(() => {
                    put(
                      draft,
                      "frame",
                      obj([
                        ("center", prop(prop(viewer, "prepared"), "center")),
                        ("span", prop(prop(viewer, "prepared"), "span")),
                      ]),
                    )
                  })
                  |> ignore
                }
              }
              @host.checked(() => invoke(render, [])) |> ignore
              fallthrough
            })
            @host.checked(() => {
              cancel_preview = absent
              cancel_preview
            })
            |> ignore
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => return @host.reject(thrown)
            }
            undef()
          })
        }),
        Some(fn() {
          let edit = opt(actions, "0")
          if same(opt(edit, "kind"), v("geometry")) {
            let rail = invoke(get_value, [v("notice")])
            put(rail, "hidden", v(false)) |> ignore
            offer_profile_revision(rail, edit)
          }
        }),
      )
      |> ignore
      undef()
    })
    let compare_options : V = v(fn(input : V) -> V {
      return invoke(preview, [sequence([]), input])
    })
    fn continue_history() -> V {
      action(
        v(fn() -> V {
          promise(() => {
            let next : V = wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_7"), "continueDesign"),
                [doc],
              )
            })
            let checked_value : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_11"), "review"), [
                next, projection,
              ])
            })
            @host.checked(() => {
              apply_value(prop(checked_value, "doc"), projection)
            })
            |> ignore
            undef()
          })
        }),
      )
      |> ignore
      undef()
    }
    fn jump(count : V) -> V {
      if truthy(v(!truthy(invoke(discard, [])))) {
        return undef()
      }
      action(
        v(fn() -> V {
          promise(() => {
            let ahead = number(count) >
              scalar(@host.get(doc, "log.changes"), "length")
            let source_doc = if ahead { opt(redo, "0") } else { doc }
            let next : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_7"), "restore"), [
                source_doc, count,
              ])
            })
            let p : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_8"), "project"), [
                prop(next, "state"),
                projection,
              ])
            })
            let verified : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_11"), "review"), [
                next, p,
              ])
            })
            if ahead {
              redo = @host.checked(() => {
                call(redo, "filter", [
                  v(fn(snapshot : V) {
                    scalar(@host.get(snapshot, "log.changes"), "length") >
                    number(count)
                  }),
                ])
              })
            } else {
              @host.checked(() => call(redo, "push", [doc])) |> ignore
            }
            @host.checked(() => {
              doc = prop(verified, "doc")
              doc
            })
            |> ignore
            @host.checked(() => {
              projection = p
              projection
            })
            |> ignore
            @host.checked(() => {
              report = absent
              report
            })
            |> ignore
            @host.checked(() => invoke(render, [])) |> ignore
            undef()
          })
        }),
      )
      |> ignore
      undef()
    }
    @host.checked(() => {
      put(
        invoke(get_value, [v("undo")]),
        "onclick",
        v(fn() -> V {
          return jump(
            v(scalar(prop(prop(doc, "log"), "changes"), "length") - 1.0),
          )
        }),
      )
    })
    |> ignore
    put(
      invoke(get_value, [v("redo")]),
      "onclick",
      v(fn() -> V {
        return {
          let condition = invoke(discard, [])
          if truthy(condition) {
            action(
              v(fn() -> V {
                promise(() => {
                  let next : V = @host.checked(() => call(redo, "at", [v(-1.0)]))
                  let p : V = wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_8"), "project"),
                      [prop(next, "state"), projection],
                    )
                  })
                  @host.checked(() => call(redo, "pop", [])) |> ignore
                  @host.checked(() => {
                    doc = next
                    doc
                  })
                  |> ignore
                  @host.checked(() => {
                    projection = p
                    projection
                  })
                  |> ignore
                  @host.checked(() => {
                    report = absent
                    report
                  })
                  |> ignore
                  @host.checked(() => invoke(render, [])) |> ignore
                  undef()
                })
              }),
            )
          } else {
            condition
          }
        }
      }),
    )
    |> ignore
    @host.checked(() => {
      put(
        invoke(get_value, [v("save")]),
        "onclick",
        v(fn() -> V {
          if truthy(fallback(invoke(pending, []), () => prop(tools, "active"))) {
            invoke(notice, [
              invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
                v("Preview and apply pending edits before saving."),
                v("请先预览并应用修改，再保存设计。"),
              ]),
            ])
            |> ignore
            return undef()
          }
          invoke(prop(prop(api_bindings, "dependency_9"), "download"), [
            combine(
              prop(prop(prop(doc, "state"), "request"), "project"),
              v(".design.json"),
            ),
            call(studies, "save", [prop(doc, "log")]),
          ])
          |> ignore
          ({
            saved = invoke(identity, [])
            saved
          })
          |> ignore
          invoke(notice, [
            invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
              v("Design downloaded with source and revision history."),
              v("已下载含来源和修订历史的设计。"),
            ]),
          ])
          |> ignore
          undef()
        }),
      )
    })
    |> ignore
    measure = v(fn(check : V, arg_1 : V) -> V {
      let replace_reverse : V = default_value(arg_1, () => v(false))
      if truthy(v(!truthy(check))) {
        ({
          report = absent
          report
        })
        |> ignore
        invoke(scene, [projection]) |> ignore
        return undef()
      }
      action(
        v(fn() -> V {
          promise(() => {
            let result_value : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_11"), "inspect"), [
                doc,
                projection,
                check,
                obj([
                  ("replaceReverse", replace_reverse),
                  (
                    "run",
                    v(fn(p : V, c : V) -> V {
                      return call(search, "run", [p, c])
                    }),
                  ),
                ]),
              ])
            })
            if truthy(
                v(
                  !same(
                    prop(prop(prop(result_value, "doc"), "log"), "head"),
                    prop(prop(doc, "log"), "head"),
                  ),
                ),
              ) {
              @host.checked(() => {
                redo = sequence([])
                redo
              })
              |> ignore
            }
            if truthy(v(same(prop(tools, "active"), v("measure")))) {
              @host.checked(() => {
                mode = v("check")
                mode
              })
              |> ignore
            }
            @host.checked(() => {
              selection = coalesce(
                opt(prop(prop(result_value, "row"), "check"), "id"),
                () => prop(check, "id"),
              )
              selection
            })
            |> ignore
            @host.checked(() => {
              report = prop(prop(result_value, "row"), "report")
              report
            })
            |> ignore
            @host.checked(() => {
              doc = prop(result_value, "doc")
              doc
            })
            |> ignore
            @host.checked(() => {
              projection = prop(result_value, "view")
              projection
            })
            |> ignore
            @host.checked(() => {
              envelopes = v(true)
              envelopes
            })
            |> ignore
            @host.checked(() => put(show_envelopes, "checked", v(true)))
            |> ignore
            @host.checked(() => invoke(render, [])) |> ignore
            undef()
          })
        }),
      )
      |> ignore
      undef()
    })
    render = v(fn() -> V {
      invoke(notice, [v("")]) |> ignore
      let r : V = prop(prop(prop(doc, "log"), "changes"), "length")
      let reviewing : V = fallback(v(!truthy(v(!truthy(draft)))), () => {
        v(!truthy(v(!truthy(comparison))))
      })
      for
        node in entries(
          sequence([
            invoke(get_value, [v("modes")]),
            invoke(get_value, [v("tree")]),
            invoke(get_value, [v("filter")]),
          ]),
        ) {
        put(node, "inert", busy) |> ignore
      }
      put(
        prop(dialog, "dataset"),
        "review",
        invoke(global_value("String"), [reviewing]),
      )
      |> ignore
      expand(v(false)) |> ignore
      put(
        prop(dialog, "dataset"),
        "empty",
        invoke(global_value("String"), [
          v(!truthy(prop(prop(prop(doc, "state"), "ids"), "length"))),
        ]),
      )
      |> ignore
      put(
        invoke(get_value, [v("objects")]),
        "hidden",
        fallback(reviewing, () => {
          v(!truthy(prop(prop(prop(doc, "state"), "ids"), "length")))
        }),
      )
      |> ignore
      if truthy(
          v(
            !truthy(
              call(prop(prop(doc, "state"), "ids"), "includes", [selection]),
            ),
          ),
        ) {
        ({
          selection = lookup(prop(prop(doc, "state"), "ids"), v(0))
          selection
        })
        |> ignore
        ({
          isolated = v(false)
          isolated
        })
        |> ignore
      }
      ({
        held_layer = absent
        held_layer
      })
      |> ignore
      call(invoke(get_value, [v("actions")]), "replaceChildren", []) |> ignore
      call(invoke(get_value, [v("picks")]), "replaceChildren", []) |> ignore
      call(invoke(get_value, [v("options")]), "replaceChildren", []) |> ignore
      put(invoke(get_value, [v("options")]), "hidden", v(true)) |> ignore
      put(
        invoke(get_value, [v("tabs")]),
        "hidden",
        fallback(v(!truthy(selection)), () => reviewing),
      )
      |> ignore
      put(
        invoke(get_value, [v("focus")]),
        "disabled",
        fallback(v(!truthy(selection)), () => reviewing),
      )
      |> ignore
      call(invoke(get_value, [v("focus")]), "setAttribute", [
        v("aria-pressed"),
        invoke(global_value("String"), [isolated]),
      ])
      |> ignore
      put(modeling, "disabled", reviewing) |> ignore
      put(reviewing_mode, "disabled", reviewing) |> ignore
      call(modeling, "setAttribute", [
        v("aria-pressed"),
        invoke(global_value("String"), [
          then_value(v(same(mode, v("edit"))), () => v(!truthy(reviewing))),
        ]),
      ])
      |> ignore
      call(reviewing_mode, "setAttribute", [
        v("aria-pressed"),
        invoke(global_value("String"), [
          fallback(v(!same(mode, v("edit"))), () => reviewing),
        ]),
      ])
      |> ignore
      put(
        invoke(get_value, [v("filter")]),
        "hidden",
        fallback(v(!truthy(selection)), () => {
          v(scalar(prop(prop(doc, "state"), "ids"), "length") < 2.0)
        }),
      )
      |> ignore
      put(
        invoke(get_value, [v("focus")]),
        "textContent",
        if truthy(isolated) {
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("Show all"),
            v("全部显示"),
          ])
        } else {
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("Isolate"),
            v("单独显示"),
          ])
        },
      )
      |> ignore
      put(
        invoke(get_value, [v("undo")]),
        "disabled",
        fallback(v(!truthy(r)), () => reviewing),
      )
      |> ignore
      put(
        invoke(get_value, [v("redo")]),
        "disabled",
        fallback(v(!truthy(prop(redo, "length"))), () => reviewing),
      )
      |> ignore
      put(
        invoke(get_value, [v("save")]),
        "disabled",
        fallback(reviewing, () => v(!truthy(selection))),
      )
      |> ignore
      put(
        invoke(get_value, [v("revision")]),
        "textContent",
        combine(
          combine(combine(v("r"), r), v(" · ")),
          call(prop(prop(doc, "log"), "head"), "slice", [v(0), v(10)]),
        ),
      )
      |> ignore
      put(
        invoke(get_value, [v("status")]),
        "textContent",
        if truthy(reviewing) {
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("Preview only · apply or cancel"),
            v("预览中 · 应用或取消"),
          ])
        } else if truthy(v(number(r) >= 128.0)) {
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("Revision limit · start a chapter in Changes"),
            v("修订已满，请在变更中开启新章节"),
          ])
        } else if truthy(v(same(invoke(identity, []), saved))) {
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("Local design · digital review only"),
            v("本地设计 · 仅数字审查"),
          ])
        } else {
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("Unsaved local revision · no review inherited"),
            v("本地修订未保存 · 不继承原评审"),
          ])
        },
      )
      |> ignore
      for element_19976 in entries(tabs) {
        let group_19976 : V = element_19976
        let key : V = opt(group_19976, "0")
        let b : V = opt(group_19976, "1")
        put(
          b,
          "disabled",
          fallback(v(!truthy(v(!truthy(draft)))), () => {
            v(!truthy(v(!truthy(comparison))))
          }),
        )
        |> ignore
        call(b, "setAttribute", [
          v("aria-pressed"),
          invoke(global_value("String"), [v(same(mode, key))]),
        ])
        |> ignore
      }
      if truthy(
          then_value(
            then_value(v(same(mode, v("check"))), () => v(!truthy(reviewing))),
            () => v(!truthy(report)),
          ),
        ) {
        ({
          report = opt(
            optional_method(prop(doc, "reviews"), "findLast", [
              v(fn(row : V) -> V {
                return v(same(prop(prop(row, "check"), "id"), selection))
              }),
            ]),
            "report",
          )
          report
        })
        |> ignore
      }
      invoke(tree, []) |> ignore
      invoke(scene, [fallback(opt(draft, "p"), () => projection)]) |> ignore
      call(tools, "bind", [
        obj([
          ("state", prop(doc, "state")),
          ("view", projection),
          ("id", selection),
          ("mode", mode),
          ("disabled", reviewing),
        ]),
      ])
      |> ignore
      if !truthy(reviewing) {
        let snapshot = doc
        let permitted = v(fn() -> Bool {
          if !same(doc, snapshot) {
            return false
          }
          if truthy(invoke(pending, [])) {
            invoke(notice, [
              invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
                v("Apply or discard your edits first."),
                v("请先应用修改或取消编辑。"),
              ]),
            ])
            |> ignore
            return false
          }
          !truthy(busy) && !truthy(prop(tools, "active"))
        })
        let rail = invoke(get_value, [v("tools")])
        if truthy(selection) {
          call(studies, "mount", [
            rail,
            doc,
            selection,
            permitted,
            v(fn() { invoke(render, []) |> ignore }),
          ])
          |> ignore
        }
        let state = prop(doc, "state")
        if same(prop(state, "type"), v("scene")) &&
          !truthy(selection) &&
          !truthy(prop(state, "guided")) {
          let id = invoke(prop(prop(api_bindings, "dependency_1"), "nextId"), [
            state,
          ])
          invoke(prop(prop(api_bindings, "dependency_14"), "mount"), [
            rail,
            undef(),
            id,
            permitted,
            feature_preview,
            undef(),
            state,
            id,
          ])
          |> ignore
        } else if same(prop(state, "type"), v("scene")) &&
          !truthy(prop(state, "guided")) {
          let model = prop(api_bindings, "dependency_7")
          let item = invoke(prop(model, "occurrence"), [state, selection])
          let def = call(invoke(prop(model, "definitions"), [state]), "get", [
            prop(item, "part"),
          ])
          if !truthy(prop(def, "assemblyLink")) {
            invoke(prop(prop(api_bindings, "dependency_14"), "mountMate"), [
              rail, state, selection, permitted, feature_preview,
            ])
            |> ignore
          }
          invoke(prop(prop(api_bindings, "dependency_14"), "mount"), [
            rail,
            def,
            selection,
            permitted,
            feature_preview,
            v(fn() -> V {
              if same(doc, picked_doc) && same(selection, opt(picked, "id")) {
                let world = call(prop(projection, "world"), "get", [selection])
                let points = call(prop(picked, "face"), "map", [
                  v(fn(i : V) -> V { lookup(prop(world, "vertices"), i) }),
                ])
                return obj([
                  ("vertices", points),
                  ("origin", prop(prop(item, "frame"), "origin")),
                  ("frame", prop(item, "frame")),
                ])
              }
              undef()
            }),
            state,
            invoke(prop(prop(api_bindings, "dependency_1"), "nextId"), [state]),
          ])
          |> ignore
        }
      }
      if truthy(then_value(v(!truthy(reviewing)), () => v(!truthy(selection)))) {
        call(panel, "replaceChildren", []) |> ignore
        let intro : V = invoke(
          prop(prop(api_bindings, "dependency_9"), "section"),
          [panel],
        )
        invoke(prop(prop(api_bindings, "dependency_9"), "element"), [
          intro,
          v("h2"),
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("Start a solid"),
            v("创建实体"),
          ]),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_9"), "element"), [
          intro,
          v("p"),
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v(
              "Use AI model to describe a part, or start with a box or cylinder.",
            ),
            v("用 AI 建模描述零件，或从长方体或圆柱开始。"),
          ]),
        ])
        |> ignore
        if truthy(prop(prop(prop(doc, "log"), "changes"), "length")) ||
          truthy(prop(redo, "length")) ||
          truthy(opt(@host.get(doc, "log.chapters"), "length")) {
          timeline(
            panel,
            doc,
            redo,
            v(jump),
            selection,
            feature_preview,
            v(fn() { !truthy(busy) }),
          )
          invoke(prop(prop(api_bindings, "dependency_10"), "historyPanel"), [
            panel,
            doc,
            source,
            v(continue_history),
            v(locate),
          ])
          |> ignore
        }
        ({
          pending = v(fn() -> V { return v(false) })
          pending
        })
        |> ignore
        return undef()
      }
      ({
        pending = v(fn() -> V { return v(false) })
        pending
      })
      |> ignore
      call(panel, "replaceChildren", []) |> ignore
      put(prop(panel, "parentElement"), "scrollTop", v(0)) |> ignore
      fn dismiss_options() -> V {
        ({
          comparison = undef()
          comparison
        })
        |> ignore
        ({
          draft = absent
          draft
        })
        |> ignore
        invoke(render, []) |> ignore
        undef()
      }
      if truthy(comparison) {
        let index : V = coalesce(
          opt(
            optional_method(
              opt(
                optional_method(
                  opt(opt(opt(draft, "next"), "log"), "changes"),
                  "at",
                  [v(-1.0)],
                ),
                "actions",
              ),
              "find",
              [v(fn(a : V) -> V { return prop(a, "proposal") })],
            ),
            "index",
          ),
          () => v(-1.0),
        )
        invoke(prop(prop(api_bindings, "dependency_5"), "comparisonTable"), [
          invoke(get_value, [v("options")]),
          doc,
          comparison,
          preview,
          v(dismiss_options),
          index,
        ])
        |> ignore
      }
      if truthy(draft) {
        invoke(prop(prop(api_bindings, "dependency_3"), "previewPanel"), [
          obj([
            ("panel", panel),
            ("get", get_value),
            ("doc", doc),
            ("draft", draft),
            ("projection", projection),
            ("comparison", comparison),
            ("preview", preview),
            ("locate", v(locate)),
            (
              "display",
              v(fn(p : V, lines : V, hidden : V) -> V {
                invoke(scene, [p]) |> ignore
                if truthy(hidden) {
                  call(viewer, "setVisibility", [sequence([hidden]), v(false)])
                  |> ignore
                }
                call(tools, "bindOverlay", [lines]) |> ignore
                undef()
              }),
            ),
            (
              "apply",
              v(fn() -> V {
                return apply_value(prop(draft, "next"), prop(draft, "p"))
              }),
            ),
            (
              "back",
              v(fn() -> V {
                ({
                  draft = absent
                  draft
                })
                |> ignore
                invoke(render, []) |> ignore
                undef()
              }),
            ),
            ("dismissOptions", v(dismiss_options)),
          ]),
        ])
        |> ignore
        let last = call(@host.get(draft, "next.log.changes"), "at", [v(-1)])
        let actions = prop(last, "actions")
        let first = call(actions, "at", [v(-1)])
        if same(opt(first, "kind"), v("geometry")) {
          offer_profile_revision(invoke(get_value, [v("actions")]), first)
        } else if same(opt(first, "kind"), v("designPlan")) {
          invoke(prop(prop(api_bindings, "dependency_14"), "reviseDesign"), [
            invoke(get_value, [v("actions")]),
            first,
            feature_preview,
          ])
          |> ignore
        } else if same(opt(first, "kind"), v("memberFeatures")) ||
          same(opt(first, "kind"), v("featureTree")) ||
          same(opt(first, "kind"), v("assistedFeatures")) {
          let item = invoke(
            prop(prop(api_bindings, "dependency_7"), "occurrence"),
            [@host.get(draft, "next.state"), prop(first, "id")],
          )
          invoke(prop(prop(api_bindings, "dependency_14"), "reviseFeatures"), [
            invoke(get_value, [v("actions")]),
            first,
            prop(item, "part"),
            feature_preview,
            v(scalar(actions, "length") > 1),
            prop(
              call(
                invoke(
                  prop(prop(api_bindings, "dependency_7"), "definitions"),
                  [@host.get(draft, "next.state")],
                ),
                "get",
                [prop(item, "part")],
              ),
              "assemblyLink",
            ),
          ])
          |> ignore
        }
      } else if truthy(comparison) {
        invoke(prop(prop(api_bindings, "dependency_5"), "comparisonPanel"), [
          panel,
          doc,
          comparison,
          v(dismiss_options),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_9"), "button"), [
          invoke(get_value, [v("actions")]),
          invoke(prop(prop(api_bindings, "dependency_9"), "local"), [
            v("Keep original"),
            v("保留原版"),
          ]),
          v(dismiss_options),
        ])
        |> ignore
      } else if truthy(v(same(mode, v("edit")))) {
        ({
          pending = invoke(
            prop(prop(api_bindings, "dependency_10"), "editPanel"),
            [
              panel,
              doc,
              selection,
              projection,
              v(fn(actions : V) -> V {
                invoke(preview, [shared_edits(actions), absent, v(false)])
              }),
              v(fn() -> V {
                return {
                  let condition = invoke(discard, [])
                  if truthy(condition) {
                    action(
                      v(fn() -> V {
                        promise(() => {
                          ({
                            projection = wait(() => {
                              invoke(
                                prop(
                                  prop(api_bindings, "dependency_8"),
                                  "project",
                                ),
                                [
                                  prop(doc, "state"),
                                  projection,
                                  undef(),
                                  sequence([selection]),
                                ],
                              )
                            })
                            projection
                          })
                          |> ignore
                          @host.checked(() => invoke(render, [])) |> ignore
                          undef()
                        })
                      }),
                    )
                  } else {
                    condition
                  }
                }
              }),
              v(fn(msg : V) -> V { return invoke(notice, [msg, v(true)]) }),
              compare_options,
            ],
          )
          if truthy(@host.get(doc, "state.guided")) {
            let rail = invoke(get_value, [v("tools")])
            for
              section in entries(
                call(panel, "querySelectorAll", [v("[data-jump]")]),
              ) {
              let label = prop(prop(section, "dataset"), "jump")
              invoke(prop(prop(api_bindings, "dependency_9"), "button"), [
                rail,
                label,
                v(fn() {
                  if same(prop(section, "tagName"), v("DETAILS")) {
                    put(section, "open", v(true)) |> ignore
                  }
                  call(section, "scrollIntoView", [obj([("block", v("start"))])])
                  |> ignore
                  call(section, "focus", [obj([("preventScroll", v(true))])])
                  |> ignore
                }),
              ])
              |> ignore
            }
          }
          pending
        })
        |> ignore
      } else if truthy(v(same(mode, v("history")))) {
        timeline(
          panel,
          doc,
          redo,
          v(jump),
          selection,
          feature_preview,
          v(fn() { !truthy(busy) && !truthy(prop(tools, "active")) }),
        )
        invoke(prop(prop(api_bindings, "dependency_10"), "historyPanel"), [
          panel,
          doc,
          source,
          v(continue_history),
          v(locate),
        ])
        |> ignore
      } else {
        invoke(prop(prop(api_bindings, "dependency_12"), "inspectPanel"), [
          panel, doc, selection, report, measure, projection, compare_options,
        ])
        |> ignore
      }
      undef()
    })
    let attempted = wrap_async(() => {
      @host.checked(() => invoke(render, [])) |> ignore
      if same(initial_tool, v("geometry")) ||
        same(initial_tool, v("plan")) ||
        same(initial_tool, v("assembly")) ||
        same(initial_tool, v("ai")) ||
        same(initial_tool, v("fit")) {
        @host.checked(() => {
          call(
            call(invoke(get_value, [v("tools")]), "querySelector", [
              v(
                if same(initial_tool, v("geometry")) {
                  "[data-geometry]"
                } else if same(initial_tool, v("plan")) {
                  "[data-design-plan]"
                } else if same(initial_tool, v("assembly")) {
                  "[data-assembly]"
                } else if same(initial_tool, v("fit")) {
                  "[data-fit]"
                } else {
                  "[data-ai]"
                },
              ),
            ]),
            "click",
            [],
          )
        })
        |> ignore
      } else if truthy(initial_tool) {
        @host.checked(() => call(tools, "begin", [initial_tool])) |> ignore
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => invoke(close, [])) |> ignore
        return @host.reject(error_value)
      }
    }
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("openStudio", v(open_studio))])
}
