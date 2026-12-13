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
  spread,
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_method,
  optional_invoke,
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
fn open_studio(text : V) -> V {
  promise(() => {
    let mut visibility : V = undef()
    let mut tree : V = undef()
    let mut scene : V = undef()
    let mut render : V = undef()
    let mut label : V = undef()
    let group_756 : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "layout"), [])
    })
    let dialog : V = prop(group_756, "dialog")
    let get_value : V = prop(group_756, "get")
    let app : V = prop(dialog, "firstElementChild")
    let panel : V = @host.checked(() => invoke(get_value, [v("panel")]))
    let search : V = @host.checked(() => {
      make(prop(prop(api_bindings, "dependency_9"), "Search"), [])
    })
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
    let mut pending : V = v(fn() -> V { return v(false) })
    let discard : V = v(fn() -> V {
      return fallback(v(!truthy(invoke(pending, []))), () => {
        invoke(global_value("confirm"), [
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v("Discard edits that have not been previewed?"),
            v("放弃尚未预览的修改？"),
          ]),
        ])
      })
    })
    let identity : V = v(fn() -> V {
      return combine(
        combine(prop(prop(doc, "log"), "head"), v("|")),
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
      return fallback(fallback(draft, () => invoke(pending, [])), () => {
        v(!same(invoke(identity, []), saved))
      })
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
                  invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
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
          invoke(close, []) |> ignore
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
            invoke(get_value, [v("panel")]),
            invoke(get_value, [v("tabs")]),
            invoke(get_value, [v("filter")]),
            invoke(get_value, [v("tree")]),
            prop(invoke(get_value, [v("save")]), "parentElement"),
          ]),
        ) {
        put(node, "inert", value) |> ignore
      }
      undef()
    }
    fn action(fn_value : V) -> V {
      promise(() => {
        if truthy(busy) {
          return undef()
        }
        @host.checked(() => lock(v(true))) |> ignore
        @host.checked(() => {
          invoke(notice, [
            invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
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
    @host.checked(() => {
      invoke(notice, [
        invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
          v("Opening editable source…"),
          v("正在打开可编辑源…"),
        ]),
      ])
    })
    |> ignore
    @host.checked(() => lock(v(true))) |> ignore
    let attempted = wrap_async(() => {
      ({
        doc = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [text])
        })
        doc
      })
      |> ignore
      ({
        source = prop(
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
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
          invoke(prop(prop(api_bindings, "dependency_4"), "project"), [
            prop(doc, "state"),
          ])
        })
        projection
      })
      |> ignore
      ({
        doc = prop(
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_7"), "review"), [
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
        viewer = make(prop(prop(api_bindings, "dependency_2"), "SolidViewer"), [
          call(dialog, "querySelector", [v("canvas")]),
          obj([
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
        prop(prop(prop(doc, "state"), "request"), "project"),
      )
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
              invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
                v("Show all"),
                v("全部显示"),
              ])
            } else {
              invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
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
      invoke(prop(prop(api_bindings, "dependency_5"), "field"), [
        invoke(get_value, [v("filter")]),
        invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
          v("Find instance"),
          v("查找实例"),
        ]),
        v(""),
        v("search"),
      ])
    })
    @host.checked(() => put(filter, "oninput", tree)) |> ignore
    let show_envelopes : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "field"), [
        invoke(get_value, [v("filter")]),
        invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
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
      element_5093 in entries(
        sequence([
          sequence([
            v("edit"),
            invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
              v("Edit"),
              v("编辑"),
            ]),
          ]),
          sequence([
            v("check"),
            invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
              v("Inspect"),
              v("检查"),
            ]),
          ]),
          sequence([
            v("history"),
            invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
              v("Changes"),
              v("变更"),
            ]),
          ]),
        ]),
      ) {
      let group_5093 : V = element_5093
      let key : V = opt(group_5093, "0")
      let title : V = opt(group_5093, "1")
      @host.checked(() => {
        call(tabs, "set", [
          key,
          invoke(prop(prop(api_bindings, "dependency_5"), "button"), [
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
        invoke(prop(prop(api_bindings, "dependency_3"), "occurrence"), [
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
            invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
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
            prop(prop(api_bindings, "dependency_5"), "button"),
            [
              list,
              v(""),
              v(fn() -> V {
                if truthy(
                    fallback(v(same(selection, id)), () => {
                      v(!truthy(invoke(discard, [])))
                    }),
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
              }),
            ],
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
              invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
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
                  prop(prop(api_bindings, "dependency_2"), "partPalette"),
                  v(
                    number(i).mod(
                      scalar(
                        prop(prop(api_bindings, "dependency_2"), "partPalette"),
                        "length",
                      ),
                    ),
                  ),
                )
              },
            ),
          )
          |> ignore
          invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
            b,
            v("span"),
            name,
          ])
          |> ignore
          invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
            b,
            v("small"),
            combine(
              if truthy(envelope) {
                invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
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
      if truthy(v(!truthy(prop(list, "childElementCount")))) {
        invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
          list,
          v("p"),
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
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
        invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
          invoke(prop(prop(api_bindings, "dependency_5"), "section"), [unused]),
          v("p"),
          combine(
            invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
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
    scene = v(fn(p : V) -> V {
      if truthy(prop(p, "files")) {
        for element_7525 in entries(prop(p, "world")) {
          let group_7525 : V = element_7525
          let id : V = opt(group_7525, "0")
          let item : V = opt(group_7525, "1")
          call(viewer, "setColor", [id, prop(prop(item, "local"), "color")])
          |> ignore
        }
      }
      let camera : V = invoke(global_value("structuredClone"), [
        prop(viewer, "camera"),
      ])
      let keep : V = v(!truthy(v(!truthy(prop(viewer, "scene")))))
      let visible : V = if truthy(isolated) {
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
        call(viewer, "setScene", [prop(p, "scene"), selection]) |> ignore
      } else {
        let subset : V = invoke(
          prop(prop(api_bindings, "dependency_4"), "placedScene"),
          [prop(p, "world"), visible],
        )
        for id in entries(visible) {
          call(viewer, "setColor", [
            id,
            coalesce(
              prop(prop(call(prop(p, "world"), "get", [id]), "local"), "color"),
              () => {
                lookup(
                  prop(prop(api_bindings, "dependency_2"), "partPalette"),
                  v(
                    number(
                      call(prop(prop(doc, "state"), "ids"), "indexOf", [id]),
                    ).mod(
                      scalar(
                        prop(prop(api_bindings, "dependency_2"), "partPalette"),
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
        call(viewer, "setScene", [subset, selection]) |> ignore
      }
      if truthy(keep) {
        call(global_value("Object"), "assign", [prop(viewer, "camera"), camera])
        |> ignore
      }
      put(
        viewer,
        "witnesses",
        if truthy(
            then_value(opt(opt(report, "result"), "a"), () => {
              v(
                !truthy(
                  invoke(
                    prop(prop(api_bindings, "dependency_7"), "detailMissing"),
                    [p, prop(report, "check")],
                  ),
                ),
              )
            }),
          ) {
          sequence([
            obj([
              ("id", prop(prop(report, "check"), "id")),
              ("triangle", prop(prop(prop(report, "result"), "a"), "triangle")),
              ("color", v("#43ebfa")),
            ]),
            obj([
              ("id", prop(prop(report, "check"), "other")),
              ("triangle", prop(prop(prop(report, "result"), "b"), "triangle")),
              ("color", v("#ff8cca")),
            ]),
          ])
        } else {
          sequence([])
        },
      )
      |> ignore
      invoke(visibility, []) |> ignore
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
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v("Bounds overview · detail on request"),
            v("包围盒概览 · 按需载入原网格"),
          ])
        } else if truthy(prop(p, "files")) {
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v("STL surface · mm"),
            v("STL 表面 · mm"),
          ])
        } else {
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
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
            prop(prop(prop(viewer, "scene"), "triangles"), "length"),
            "toLocaleString",
            [],
          ),
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v(" triangles"),
            v(" 个三角形"),
          ]),
        ),
      )
      |> ignore
      undef()
    })
    fn apply_value(next : V, p : V) -> V {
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
    fn preview(actions : V, input : V) -> V {
      if truthy(
          then_value(v(!truthy(input)), () => {
            v(!truthy(prop(actions, "length")))
          }),
        ) {
        invoke(notice, [
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v("Change a value to preview it."),
            v("请先修改一个数值。"),
          ]),
        ])
        |> ignore
        return undef()
      }
      action(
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
              invoke(prop(prop(api_bindings, "dependency_5"), "button"), [
                invoke(get_value, [v("notice")]),
                invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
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
                        prop(prop(api_bindings, "dependency_4"), "post"),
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
                  invoke(prop(prop(api_bindings, "dependency_0"), "compare"), [
                    doc, projection, input, options,
                  ])
                })
              } else {
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_7"), "candidate"),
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
              } else {
                @host.checked(() => {
                  draft = result_value
                  draft
                })
                |> ignore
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
      )
      |> ignore
      undef()
    }
    let compare_options : V = v(fn(input : V) -> V {
      return preview(sequence([]), input)
    })
    fn continue_history() -> V {
      action(
        v(fn() -> V {
          promise(() => {
            let next : V = wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_3"), "continueDesign"),
                [doc],
              )
            })
            let checked_value : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_7"), "review"), [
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
            let next : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "restore"), [
                doc, count,
              ])
            })
            let p : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "project"), [
                prop(next, "state"),
                projection,
              ])
            })
            let verified : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_7"), "review"), [
                next, p,
              ])
            })
            @host.checked(() => call(redo, "push", [doc])) |> ignore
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
                      prop(prop(api_bindings, "dependency_4"), "project"),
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
          if truthy(invoke(pending, [])) {
            invoke(notice, [
              invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
                v("Preview and apply pending edits before saving."),
                v("请先预览并应用修改，再保存设计。"),
              ]),
            ])
            |> ignore
            return undef()
          }
          invoke(prop(prop(api_bindings, "dependency_5"), "download"), [
            combine(
              prop(prop(prop(doc, "state"), "request"), "project"),
              v(".design.json"),
            ),
            prop(doc, "log"),
          ])
          |> ignore
          ({
            saved = invoke(identity, [])
            saved
          })
          |> ignore
          invoke(notice, [
            invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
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
    fn measure(check : V, arg_1 : V) -> V {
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
              invoke(prop(prop(api_bindings, "dependency_7"), "inspect"), [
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
    }
    render = v(fn() -> V {
      invoke(notice, [v("")]) |> ignore
      let r : V = prop(prop(prop(doc, "log"), "changes"), "length")
      let reviewing : V = fallback(v(!truthy(v(!truthy(draft)))), () => {
        v(!truthy(v(!truthy(comparison))))
      })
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
      put(invoke(get_value, [v("save")]), "disabled", reviewing) |> ignore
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
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v("Preview only · apply or cancel"),
            v("预览中 · 应用或取消"),
          ])
        } else if truthy(v(number(r) >= 128.0)) {
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v("Revision limit · start a chapter in Changes"),
            v("修订已满，请在变更中开启新章节"),
          ])
        } else if truthy(v(same(invoke(identity, []), saved))) {
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v("Local design · digital review only"),
            v("本地设计 · 仅数字审查"),
          ])
        } else {
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v("Unsaved local revision · no review inherited"),
            v("本地修订未保存 · 不继承原评审"),
          ])
        },
      )
      |> ignore
      for element_13073 in entries(tabs) {
        let group_13073 : V = element_13073
        let key : V = opt(group_13073, "0")
        let b : V = opt(group_13073, "1")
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
      ({
        pending = v(fn() -> V { return v(false) })
        pending
      })
      |> ignore
      call(panel, "replaceChildren", []) |> ignore
      put(prop(panel, "parentElement"), "scrollTop", v(0)) |> ignore
      if truthy(draft) {
        let block : V = invoke(
          prop(prop(api_bindings, "dependency_5"), "section"),
          [panel],
        )
        invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
          block,
          v("h2"),
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v("Preview changes"),
            v("预览修改"),
          ]),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_8"), "actionList"), [
          block,
          doc,
          prop(draft, "next"),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_8"), "reviewList"), [
          block,
          prop(draft, "next"),
          obj([
            (
              "reviews",
              sequence(
                spread([
                  v(call(global_value("Array"), "from", [prop(doc, "reviews")])),
                  v(
                    call(global_value("Array"), "from", [prop(draft, "before")]),
                  ),
                ]).cast(),
              ),
            ),
          ]),
          prop(draft, "targets"),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_8"), "coveragePanel"), [
          block,
          draft,
          v(preview),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_6"), "changes"), [
          block,
          prop(doc, "state"),
          prop(prop(draft, "next"), "state"),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
          block,
          v("p"),
          if truthy(prop(prop(draft, "p"), "files")) {
            invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
              v("Native assembly and views rebuilt"),
              v("已重建原生装配与视图"),
            ])
          } else if truthy(prop(prop(prop(draft, "p"), "requested"), "length")) {
            combine(
              invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
                v("Rebuilt · "),
                v("重新计算 · "),
              ]),
              call(prop(prop(draft, "p"), "requested"), "join", [v(", ")]),
            )
          } else {
            invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
              v("Local meshes reused"),
              v("沿用局部网格"),
            ])
          },
        ])
        |> ignore
        let buttons : V = invoke(
          prop(prop(api_bindings, "dependency_5"), "row"),
          [block],
        )
        invoke(prop(prop(api_bindings, "dependency_5"), "button"), [
          buttons,
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v("Apply revision"),
            v("应用修订"),
          ]),
          v(fn() -> V {
            return apply_value(prop(draft, "next"), prop(draft, "p"))
          }),
          v(true),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_5"), "button"), [
          buttons,
          if truthy(comparison) {
            invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
              v("Back to options"),
              v("返回方案"),
            ])
          } else {
            invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
              v("Cancel"),
              v("取消"),
            ])
          },
          v(fn() -> V {
            ({
              draft = absent
              draft
            })
            |> ignore
            invoke(render, []) |> ignore
            undef()
          }),
        ])
        |> ignore
      } else if truthy(comparison) {
        invoke(prop(prop(api_bindings, "dependency_1"), "comparisonPanel"), [
          panel,
          doc,
          comparison,
          v(preview),
          v(fn() -> V {
            ({
              comparison = undef()
              comparison
            })
            |> ignore
            invoke(render, []) |> ignore
            undef()
          }),
        ])
        |> ignore
      } else if truthy(v(same(mode, v("edit")))) {
        ({
          pending = invoke(
            prop(prop(api_bindings, "dependency_6"), "editPanel"),
            [
              panel,
              doc,
              selection,
              projection,
              v(preview),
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
                                  prop(api_bindings, "dependency_4"),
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
          pending
        })
        |> ignore
      } else if truthy(v(same(mode, v("history")))) {
        invoke(prop(prop(api_bindings, "dependency_6"), "historyPanel"), [
          panel,
          doc,
          source,
          v(jump),
          v(continue_history),
        ])
        |> ignore
      } else {
        invoke(prop(prop(api_bindings, "dependency_9"), "inspectPanel"), [
          panel,
          doc,
          selection,
          report,
          v(measure),
          projection,
          compare_options,
        ])
        |> ignore
      }
      undef()
    })
    let attempted = wrap_async(() => {
      @host.checked(() => invoke(render, [])) |> ignore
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
