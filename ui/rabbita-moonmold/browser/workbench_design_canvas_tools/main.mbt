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
  put,
  lookup,
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  accessor,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  coalesce,
  then_value,
  default_value,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let labels : Ref[V] = Ref(undef())

///|
fn canvas_tools(arg_0 : V) -> V {
  let group_750 : V = arg_0
  let viewer : V = prop(group_750, "viewer")
  let canvas : V = prop(group_750, "canvas")
  let get_value : V = prop(group_750, "get")
  let dialog : V = prop(group_750, "dialog")
  let choose : V = prop(group_750, "choose")
  let allowed : V = prop(group_750, "allowed")
  let submit : V = prop(group_750, "submit")
  let measure : V = prop(group_750, "measure")
  let notice : V = prop(group_750, "notice")
  let reset : V = prop(group_750, "reset")
  let mut begin : V = undef()
  let mut start_handle : V = undef()
  let mut pointer : V = undef()
  let layer : V = invoke(get_value, [v("overlay")])
  let panel : V = invoke(get_value, [v("panel")])
  let rail : V = invoke(get_value, [v("tools")])
  let dock : V = invoke(get_value, [v("actions")])
  let label : V = invoke(labels.val, [])
  let paint : V = invoke(prop(prop(api_bindings, "dependency_1"), "overlay"), [
    layer,
    viewer,
    canvas,
    v(fn(e : V, spec : V) -> V { invoke(start_handle, [e, spec]) }),
  ])
  let mut state : V = undef()
  let mut view : V = undef()
  let mut id : V = undef()
  let mut tool : V = undef()
  let mut b : V = undef()
  let mut mode : V = undef()
  let mut ghost : V = undef()
  let mut disabled : V = undef()
  let mut fixed_face : V = undef()
  let mut inputs : V = obj([])
  let mut step : V = v(1)
  let mut gesture : V = undef()
  let mut anchor : V = undef()
  let mut space : V = v(false)
  let mut first : V = undef()
  let mut face : V = undef()
  let mut stage : V = undef()
  let mut hint : V = undef()
  let mut done : V = undef()
  let mut proxy : V = undef()
  let pos : V = v(fn(e : V) -> V {
    let r : V = call(canvas, "getBoundingClientRect", [])
    return sequence([
      v(number(prop(e, "clientX")) - number(prop(r, "left"))),
      v(number(prop(e, "clientY")) - number(prop(r, "top"))),
    ])
  })
  let frame : V = v(fn() -> V {
    return invoke(prop(prop(api_bindings, "dependency_1"), "frameFor"), [
      viewer, canvas,
    ])
  })
  let update : V = v(fn() -> V {
    if truthy(v(!truthy(state))) {
      return undef()
    }
    let mut shown : V = b
    if truthy(
        then_value(then_value(v(same(opt(b, "kind"), v("move"))), () => tool), () =>
          proxy),
      ) {
      let delta : V = call(
        invoke(prop(prop(api_bindings, "dependency_1"), "xyz"), [
          prop(b, "origin"),
        ]),
        "map",
        [
          v(fn(x : V, i : V) -> V {
            return v(
              number(x) -
              number(
                lookup(
                  invoke(prop(prop(api_bindings, "dependency_1"), "xyz"), [
                    prop(proxy, "base"),
                  ]),
                  i,
                ),
              ),
            )
          }),
        ],
      )
      ({
        shown = merge([
          obj([]),
          prop(proxy, "bounds"),
          obj([
            (
              "origin",
              call(global_value("Object"), "fromEntries", [
                call(prop(prop(api_bindings, "dependency_0"), "axes"), "map", [
                  v(fn(k : V, i : V) -> V {
                    return sequence([
                      k,
                      combine(
                        lookup(prop(prop(proxy, "bounds"), "origin"), k),
                        lookup(delta, i),
                      ),
                    ])
                  }),
                ]),
              ]),
            ),
          ]),
        ])
        shown
      })
      |> ignore
    }
    invoke(paint, [
      obj([
        ("tool", tool),
        ("b", shown),
        ("active", v(!truthy(v(!truthy(tool))))),
        ("ghost", ghost),
        ("face", face),
        (
          "handles",
          then_value(
            then_value(
              then_value(v(!truthy(disabled)), () => v(same(mode, v("edit")))),
              () => v(!same(tool, v("measure"))),
            ),
            () => v(!same(tool, v("remove"))),
          ),
        ),
      ]),
    ])
    |> ignore
    undef()
  })
  fn clear() -> V {
    ({
      fixed_face = absent
      fixed_face
    })
    |> ignore
    ({
      gesture = absent
      gesture
    })
    |> ignore
    ({
      anchor = absent
      anchor
    })
    |> ignore
    ({
      first = absent
      first
    })
    |> ignore
    ({
      face = absent
      face
    })
    |> ignore
    ({
      proxy = absent
      proxy
    })
    |> ignore
    ({
      inputs = obj([])
      inputs
    })
    |> ignore
    put(prop(layer, "dataset"), "drawing", v("false")) |> ignore
    ({
      tool = absent
      tool
    })
    |> ignore
    ({
      stage = absent
      stage
    })
    |> ignore
    undef()
  }
  fn cancel() -> V {
    if truthy(v(!truthy(tool))) {
      return v(false)
    }
    clear() |> ignore
    invoke(reset, []) |> ignore
    return v(true)
  }
  fn bind(context : V) -> V {
    clear() |> ignore
    ({
      let assigned = context
      ({
        state = prop(assigned, "state")
        state
      })
      |> ignore
      ({
        view = prop(assigned, "view")
        view
      })
      |> ignore
      ({
        id = prop(assigned, "id")
        id
      })
      |> ignore
      ({
        mode = prop(assigned, "mode")
        mode
      })
      |> ignore
      ({
        ghost = default_value(prop(assigned, "ghost"), () => sequence([]))
        ghost
      })
      |> ignore
      ({
        disabled = default_value(prop(assigned, "disabled"), () => v(false))
        disabled
      })
      |> ignore
      assigned
    })
    |> ignore
    ({
      b = if truthy(
          then_value(then_value(v(!truthy(disabled)), () => id), () => {
            v(same(mode, v("edit")))
          }),
        ) {
        invoke(prop(prop(api_bindings, "dependency_0"), "body"), [state, id])
      } else {
        absent
      }
      b
    })
    |> ignore
    call(rail, "replaceChildren", []) |> ignore
    if truthy(v(!truthy(disabled))) {
      let native : V = v(same(prop(state, "type"), v("scene")))
      let constrained = truthy(prop(state, "mates")) &&
        truthy(
          call(prop(state, "mates"), "some", [
            v(fn(mate : V) -> Bool { same(prop(mate, "id"), id) }),
          ]),
        )
      let names : V = sequence(
        spread([
          v(
            call(global_value("Array"), "from", [
              if truthy(native) {
                sequence([v("box"), v("cylinder")])
              } else {
                sequence([])
              },
            ]),
          ),
          v(
            call(global_value("Array"), "from", [
              if truthy(id) {
                sequence(
                  spread([
                    if constrained {
                      sequence([])
                    } else {
                      sequence([v("move")])
                    },
                    v(
                      call(global_value("Array"), "from", [
                        if truthy(
                            prop(
                              invoke(
                                prop(
                                  prop(api_bindings, "dependency_0"),
                                  "dimensions",
                                ),
                                [opt(b, "kind")],
                              ),
                              "length",
                            ),
                          ) {
                          sequence([v("resize")])
                        } else {
                          sequence([])
                        },
                      ]),
                    ),
                    v(
                      call(global_value("Array"), "from", [
                        if truthy(native) {
                          sequence([v("duplicate"), v("remove")])
                        } else {
                          sequence([])
                        },
                      ]),
                    ),
                  ]).cast(),
                )
              } else {
                sequence([])
              },
            ]),
          ),
          v(
            call(global_value("Array"), "from", [
              if truthy(v(scalar(prop(state, "ids"), "length") > 1.0)) {
                sequence([v("measure")])
              } else {
                sequence([])
              },
            ]),
          ),
        ]).cast(),
      )
      for name in entries(names) {
        if truthy(prop(state, "guided")) && !same(name, v("measure")) {
          continue
        }
        let el : V = invoke(
          prop(prop(api_bindings, "dependency_2"), "button"),
          [
            rail,
            lookup(label, name),
            v(fn() -> V { return invoke(begin, [name]) }),
          ],
        )
        put(prop(el, "dataset"), "tool", name) |> ignore
      }
    }
    put(rail, "hidden", v(!truthy(prop(rail, "childElementCount")))) |> ignore
    invoke(update, []) |> ignore
    undef()
  }
  fn announce(message : V) -> V {
    put(hint, "textContent", message) |> ignore
    undef()
  }
  fn focus(key : V) -> V {
    let input : V = lookup(inputs, key)
    if truthy(input) {
      call(input, "focus", []) |> ignore
      call(input, "select", []) |> ignore
    }
    undef()
  }
  fn write() -> V {
    for
      element_3367 in entries(call(global_value("Object"), "entries", [inputs])) {
      let group_3367 : V = element_3367
      let k : V = opt(group_3367, "0")
      let el : V = opt(group_3367, "1")
      put(
        el,
        "value",
        if truthy(
            call(prop(prop(api_bindings, "dependency_0"), "axes"), "includes", [
              k,
            ]),
          ) {
          lookup(prop(b, "origin"), k)
        } else {
          lookup(b, k)
        },
      )
      |> ignore
    }
    invoke(update, []) |> ignore
    undef()
  }
  begin = v(fn(name : V) -> V {
    if truthy(opt(state, "guided")) && !same(name, v("measure")) {
      return v(false)
    }
    if truthy(
        fallback(disabled, () => {
          v(!truthy(invoke(allowed, [v(!truthy(v(!truthy(tool))))])))
        }),
      ) {
      return v(false)
    }
    clear() |> ignore
    invoke(notice, [v("")]) |> ignore
    ({
      tool = name
      tool
    })
    |> ignore
    call(canvas, "focus", [obj([("preventScroll", v(true))])]) |> ignore
    for el in entries(prop(rail, "children")) {
      call(el, "setAttribute", [
        v("aria-pressed"),
        invoke(global_value("String"), [
          v(same(prop(prop(el, "dataset"), "tool"), name)),
        ]),
      ])
      |> ignore
      put(el, "disabled", v(true)) |> ignore
    }
    put(prop(layer, "dataset"), "drawing", v("true")) |> ignore
    put(
      invoke(get_value, [v("status")]),
      "textContent",
      invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
        v("Draft · finish or cancel"),
        v("草稿 · 完成或取消"),
      ]),
    )
    |> ignore
    for key in entries(sequence([v("save"), v("undo"), v("redo")])) {
      put(invoke(get_value, [key]), "disabled", v(true)) |> ignore
    }
    put(invoke(get_value, [v("modes")]), "inert", v(true)) |> ignore
    put(invoke(get_value, [v("tree")]), "inert", v(true)) |> ignore
    put(invoke(get_value, [v("filter")]), "inert", v(true)) |> ignore
    call(dock, "replaceChildren", []) |> ignore
    call(panel, "replaceChildren", []) |> ignore
    put(invoke(get_value, [v("tabs")]), "hidden", v(true)) |> ignore
    put(prop(panel, "parentElement"), "scrollTop", v(0)) |> ignore
    let group_value : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "section"),
      [panel],
    )
    invoke(prop(prop(api_bindings, "dependency_2"), "element"), [
      group_value,
      v("h2"),
      combine(
        lookup(label, name),
        if truthy(
            fallback(v(same(name, v("box"))), () => v(same(name, v("cylinder")))),
          ) {
          v("")
        } else {
          combine(v(" · "), id)
        },
      ),
    ])
    |> ignore
    ({
      hint = invoke(prop(prop(api_bindings, "dependency_2"), "element"), [
        group_value,
        v("p"),
      ])
      hint
    })
    |> ignore
    call(hint, "setAttribute", [v("role"), v("status")]) |> ignore
    invoke(prop(prop(api_bindings, "dependency_2"), "button"), [
      dock,
      invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
        v("Cancel"),
        v("取消"),
      ]),
      v(cancel),
    ])
    |> ignore
    if truthy(v(same(name, v("measure")))) {
      ({
        b = absent
        b
      })
      |> ignore
      announce(
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v(
            "Pick opposing faces on two boxes, or two objects for surface distance.",
          ),
          v(
            "点选两个长方体的相对面，或选择两个对象测量表面距离。",
          ),
        ]),
      )
      |> ignore
      invoke(update, []) |> ignore
      return v(true)
    }
    if truthy(v(same(name, v("remove")))) {
      ({
        b = invoke(prop(prop(api_bindings, "dependency_0"), "body"), [state, id])
        b
      })
      |> ignore
      let list : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "related"),
        [state, id],
      )
      announce(
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("The object will be removed. Undo restores it."),
          v("将移除此对象，可撤销恢复。"),
        ]),
      )
      |> ignore
      for c in entries(list) {
        invoke(prop(prop(api_bindings, "dependency_2"), "element"), [
          group_value,
          v("p"),
          combine(
            combine(
              invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
                v("Will become unresolved"),
                v("将变为未判定"),
              ]),
              v(" · "),
            ),
            call(
              call(
                sequence([prop(c, "id"), prop(c, "middle"), prop(c, "other")]),
                "filter",
                [global_value("Boolean")],
              ),
              "join",
              [v(" / ")],
            ),
          ),
        ])
        |> ignore
      }
      invoke(prop(prop(api_bindings, "dependency_2"), "button"), [
        dock,
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Delete object"),
          v("确认删除"),
        ]),
        v(fn() -> V {
          return invoke(submit, [
            sequence([obj([("kind", v("removeObject")), ("id", id)])]),
          ])
        }),
        v(true),
      ])
      |> ignore
      invoke(update, []) |> ignore
      return v(true)
    }
    let creating : V = fallback(v(same(name, v("box"))), () => {
      v(same(name, v("cylinder")))
    })
    if truthy(creating) {
      ({
        stage = v("base")
        stage
      })
      |> ignore
      ({
        b = merge([
          obj([
            ("kind", name),
            ("origin", obj([("x", v(0)), ("y", v(0)), ("z", v(0))])),
          ]),
          if truthy(v(same(name, v("box")))) {
            obj([("width", v(100)), ("depth", v(60)), ("height", v(5))])
          } else {
            obj([("diameter", v(40)), ("height", v(30))])
          },
          obj([]),
        ])
        b
      })
      |> ignore
      announce(
        if truthy(v(same(name, v("box")))) {
          invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
            v("Drag a base or tap two corners. You can also enter sizes."),
            v("拖出底面或点两个角，也可直接输入尺寸。"),
          ])
        } else {
          invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
            v("Drag from the centre to the rim, or enter a diameter."),
            v("从圆心拖至圆周，或直接输入直径。"),
          ])
        },
      )
      |> ignore
    } else {
      ({
        b = invoke(prop(prop(api_bindings, "dependency_0"), "body"), [state, id])
        b
      })
      |> ignore
      if truthy(v(same(prop(b, "kind"), v("move")))) {
        ({
          proxy = obj([
            (
              "bounds",
              invoke(prop(prop(api_bindings, "dependency_1"), "boundsShape"), [
                call(prop(view, "world"), "get", [id]),
              ]),
            ),
            ("base", merge([obj([]), prop(b, "origin"), obj([])])),
          ])
          proxy
        })
        |> ignore
      }
      if truthy(v(same(name, v("duplicate")))) {
        put(
          prop(b, "origin"),
          "x",
          combine(
            prop(prop(b, "origin"), "x"),
            combine(
              call(global_value("Math"), "ceil", [
                coalesce(
                  coalesce(prop(b, "width"), () => prop(b, "diameter")),
                  () => v(number(prop(invoke(frame, []), "span")) / 2.0),
                ),
              ]),
              v(5),
            ),
          ),
        )
        |> ignore
      }
      announce(
        if truthy(v(same(name, v("resize")))) {
          invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
            v(
              "Drag a dimension or enter its value. Opposite box face stays fixed.",
            ),
            v("拖动尺寸或输入数值。长方体对面保持固定。"),
          ])
        } else {
          invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
            v("Drag an axis or enter a position in mm."),
            v("拖动轴向手柄或输入位置，单位 mm。"),
          ])
        },
      )
      |> ignore
    }
    let form : V = invoke(prop(prop(api_bindings, "dependency_2"), "element"), [
      group_value,
      v("form"),
    ])
    fn entry(group_value : V, k : V) -> V {
      let input : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "field"),
        [
          group_value,
          if truthy(
              call(
                prop(prop(api_bindings, "dependency_0"), "axes"),
                "includes",
                [k],
              ),
            ) {
            call(k, "toUpperCase", [])
          } else {
            lookup(label, k)
          },
          v(0),
        ],
      )
      if truthy(
          v(
            !truthy(
              call(
                prop(prop(api_bindings, "dependency_0"), "axes"),
                "includes",
                [k],
              ),
            ),
          ),
        ) {
        put(input, "min", v("0.000000001")) |> ignore
      }
      put(inputs, string(k), input) |> ignore
      put(
        input,
        "oninput",
        v(fn() -> V {
          if truthy(prop(prop(input, "validity"), "valid")) {
            if truthy(
                call(
                  prop(prop(api_bindings, "dependency_0"), "axes"),
                  "includes",
                  [k],
                ),
              ) {
              put(prop(b, "origin"), string(k), prop(input, "valueAsNumber"))
              |> ignore
              if truthy(v(same(opt(fixed_face, "axis"), k))) {
                ({
                  fixed_face = absent
                  fixed_face
                })
                |> ignore
              }
            } else {
              put(b, string(k), prop(input, "valueAsNumber")) |> ignore
              if truthy(v(same(opt(fixed_face, "name"), k))) {
                let axis : V = prop(fixed_face, "axis")
                put(
                  prop(b, "origin"),
                  string(axis),
                  invoke(global_value("Number"), [
                    call(
                      v(
                        number(prop(fixed_face, "position")) -
                        number(lookup(b, k)),
                      ),
                      "toFixed",
                      [v(9)],
                    ),
                  ]),
                )
                |> ignore
                put(
                  lookup(inputs, axis),
                  "value",
                  lookup(prop(b, "origin"), axis),
                )
                |> ignore
              }
            }
            invoke(update, []) |> ignore
          }
          undef()
        }),
      )
      |> ignore
      undef()
    }
    if truthy(fallback(creating, () => v(same(name, v("resize"))))) {
      invoke(prop(prop(api_bindings, "dependency_2"), "element"), [
        form,
        v("h3"),
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Dimensions · mm"),
          v("尺寸 · mm"),
        ]),
      ])
      |> ignore
      let size : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "element"),
        [form, v("div"), undef(), v("wb-axis-row")],
      )
      for
        k in entries(
          invoke(prop(prop(api_bindings, "dependency_0"), "dimensions"), [
            prop(b, "kind"),
          ]),
        ) {
        entry(size, k) |> ignore
      }
    }
    invoke(prop(prop(api_bindings, "dependency_2"), "element"), [
      form,
      v("h3"),
      if truthy(
          fallback(v(same(name, v("move"))), () => v(same(name, v("duplicate")))),
        ) {
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Position · mm"),
          v("位置 · mm"),
        ])
      } else if truthy(v(same(prop(b, "kind"), v("box")))) {
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Lower corner · mm"),
          v("底角 · mm"),
        ])
      } else {
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Base centre · mm"),
          v("底面中心 · mm"),
        ])
      },
    ])
    |> ignore
    let position : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "element"),
      [form, v("div"), undef(), v("wb-axis-row")],
    )
    for k in entries(prop(prop(api_bindings, "dependency_0"), "axes")) {
      entry(position, k) |> ignore
    }
    let grid : V = invoke(prop(prop(api_bindings, "dependency_2"), "select"), [
      form,
      invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
        v("Snap · mm"),
        v("吸附步长 · mm"),
      ]),
      call(sequence([v(1), v(5), v(10), v(0.1), v(0.01), v(0.001)]), "map", [
        v(fn(n : V) -> V {
          return sequence([
            invoke(global_value("String"), [n]),
            invoke(global_value("String"), [n]),
          ])
        }),
      ]),
    ])
    put(grid, "value", invoke(global_value("String"), [step])) |> ignore
    put(
      grid,
      "onchange",
      v(fn() -> V {
        return {
          step = invoke(global_value("Number"), [prop(grid, "value")])
          step
        }
      }),
    )
    |> ignore
    ({
      done = invoke(prop(prop(api_bindings, "dependency_2"), "button"), [
        dock,
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Finish"),
          v("完成"),
        ]),
        v(fn() -> V {
          if truthy(v(!truthy(call(form, "reportValidity", [])))) {
            return undef()
          }
          let changes : V = invoke(
            prop(prop(api_bindings, "dependency_0"), "edits"),
            [state, id, name, b],
          )
          if truthy(v(!truthy(prop(changes, "length")))) {
            cancel() |> ignore
            return undef()
          }
          invoke(submit, [changes]) |> ignore
          undef()
        }),
        v(true),
      ])
      done
    })
    |> ignore
    put(
      form,
      "onsubmit",
      v(fn(e : V) -> V {
        call(e, "preventDefault", []) |> ignore
        call(done, "click", []) |> ignore
        undef()
      }),
    )
    |> ignore
    put(
      form,
      "onkeydown",
      v(fn(e : V) -> V {
        if truthy(
            then_value(v(same(prop(e, "key"), v("Enter"))), () => {
              v(same(prop(prop(e, "target"), "tagName"), v("INPUT")))
            }),
          ) {
          call(e, "preventDefault", []) |> ignore
          call(done, "click", []) |> ignore
        }
        undef()
      }),
    )
    |> ignore
    write() |> ignore
    return v(true)
  })
  start_handle = v(fn(e : V, spec : V) -> V {
    if truthy(call(dialog, "querySelector", [v("[aria-busy=\"true\"]")])) {
      return undef()
    }
    if truthy(
        then_value(v(!truthy(tool)), () => {
          v(!truthy(invoke(begin, [v("resize")])))
        }),
      ) {
      return undef()
    }
    let axis : V = lookup(
      prop(prop(api_bindings, "dependency_0"), "axes"),
      prop(spec, "k"),
    )
    ({
      fixed_face = if truthy(v(number(prop(spec, "sign")) < 0.0)) {
        obj([
          ("axis", axis),
          ("name", prop(spec, "name")),
          (
            "position",
            combine(
              lookup(prop(b, "origin"), axis),
              lookup(b, prop(spec, "name")),
            ),
          ),
        ])
      } else {
        absent
      }
      fixed_face
    })
    |> ignore
    if truthy(fixed_face) {
      announce(
        combine(
          combine(
            combine(
              combine(
                invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
                  v("Fixed face +"),
                  v("固定面 +"),
                ]),
                call(axis, "toUpperCase", []),
              ),
              v(" · "),
            ),
            invoke(prop(prop(api_bindings, "dependency_2"), "number"), [
              prop(fixed_face, "position"),
            ]),
          ),
          v(" mm"),
        ),
      )
      |> ignore
    }
    if truthy(v(!truthy(e))) {
      focus(prop(spec, "name")) |> ignore
      return undef()
    }
    call(e, "preventDefault", []) |> ignore
    let f : V = invoke(frame, [])
    ({
      gesture = obj([
        ("type", v("handle")),
        (
          "touch",
          if truthy(v(same(prop(e, "pointerType"), v("touch")))) {
            e
          } else {
            absent
          },
        ),
        ("spec", spec),
        ("base", invoke(global_value("structuredClone"), [b])),
        ("start", invoke(pos, [e])),
        ("f", f),
        ("pointer", prop(e, "pointerId")),
      ])
      gesture
    })
    |> ignore
    ({
      stage = absent
      stage
    })
    |> ignore
    call(canvas, "setPointerCapture", [prop(e, "pointerId")]) |> ignore
    undef()
  })
  fn select_hits(e : V) -> V {
    let picks : V = invoke(prop(prop(api_bindings, "dependency_0"), "hits"), [
      prop(view, "world"),
      call(
        call(prop(viewer, "meshes"), "filter", [
          v(fn(m : V) -> V {
            return v(
              !truthy(call(prop(viewer, "hidden"), "has", [prop(m, "id")])),
            )
          }),
        ]),
        "map",
        [v(fn(m : V) -> V { return prop(m, "id") })],
      ),
      invoke(frame, []),
      invoke(pos, [e]),
    ])
    if truthy(v(!truthy(prop(picks, "length")))) {
      return undef()
    }
    let pick : V = lookup(picks, v(0))
    if truthy(v(same(tool, v("measure")))) {
      if truthy(v(!truthy(first))) {
        call(dock, "replaceChildren", []) |> ignore
        invoke(prop(prop(api_bindings, "dependency_2"), "button"), [
          dock,
          invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
            v("Cancel"),
            v("取消"),
          ]),
          v(cancel),
        ])
        |> ignore
        ({
          first = pick
          first
        })
        |> ignore
        ({
          face = call(prop(first, "face"), "map", [
            v(fn(n : V) -> V {
              return lookup(
                prop(
                  call(prop(view, "world"), "get", [prop(first, "id")]),
                  "vertices",
                ),
                n,
              )
            }),
          ])
          face
        })
        |> ignore
        announce(
          combine(
            prop(first, "id"),
            invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
              v(" selected. Pick a second object."),
              v(" 已选，请点另一个对象。"),
            ]),
          ),
        )
        |> ignore
        invoke(update, []) |> ignore
        return undef()
      }
      if truthy(v(same(prop(first, "id"), prop(pick, "id")))) {
        announce(
          invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
            v("Pick a different object."),
            v("请选择不同对象。"),
          ]),
        )
        |> ignore
        return undef()
      }
      let mut gap : V = invoke(
        prop(prop(api_bindings, "dependency_0"), "faceGap"),
        [state, prop(view, "world"), first, pick],
      )
      if truthy(gap) {
        let name : V = prop(gap, "name")
        for i = v(2); truthy(undef()); i = v(number(i) + 1.0) {
          let saved : V = call(prop(state, "checks"), "find", [
            v(fn(c : V) -> V {
              return then_value(
                then_value(
                  then_value(v(same(prop(c, "kind"), v("axisGap"))), () => {
                    v(same(prop(c, "id"), prop(gap, "id")))
                  }),
                  () => v(same(prop(c, "other"), prop(gap, "other"))),
                ),
                () => v(same(prop(c, "name"), prop(gap, "name"))),
              )
            }),
          ])
          if truthy(v(!truthy(saved))) {
            break
          }
          if truthy(
              then_value(
                then_value(v(same(prop(saved, "basis"), prop(gap, "basis"))), () => {
                  v(same(prop(saved, "axis"), prop(gap, "axis")))
                }),
                () => {
                  call(prop(saved, "footprint"), "every", [
                    v(fn(n : V, k : V) -> V {
                      return v(same(n, lookup(prop(gap, "footprint"), k)))
                    }),
                  ])
                },
              ),
            ) {
            ({
              gap = saved
              gap
            })
            |> ignore
            break
          }
          put(gap, "name", combine(combine(combine(name, v(" (")), i), v(")")))
          |> ignore
        }
      }
      let check : V = coalesce(gap, () => {
        obj([
          ("kind", v("measure")),
          ("id", prop(first, "id")),
          ("other", prop(pick, "id")),
          ("purpose", v("observe")),
          ("minimum", v(0)),
        ])
      })
      call(dock, "replaceChildren", []) |> ignore
      invoke(prop(prop(api_bindings, "dependency_2"), "button"), [
        dock,
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Cancel"),
          v("取消"),
        ]),
        v(cancel),
      ])
      |> ignore
      if truthy(gap) {
        let r : V = invoke(
          prop(prop(api_bindings, "dependency_4"), "directional"),
          [state, view, gap],
        )
        announce(
          combine(
            combine(
              combine(
                combine(
                  combine(prop(gap, "name"), v(" · ")),
                  invoke(prop(prop(api_bindings, "dependency_2"), "number"), [
                    prop(r, "distance_mm"),
                  ]),
                ),
                invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
                  v(" mm over common footprint. Minimum "),
                  v(" mm，共同覆盖区域。下限 "),
                ]),
              ),
              prop(gap, "minimum"),
            ),
            v(" mm"),
          ),
        )
        |> ignore
      } else {
        announce(
          combine(
            combine(combine(prop(first, "id"), v(" / ")), prop(pick, "id")),
            invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
              v(
                " · Use whole-surface distance. Opposing box faces unavailable.",
              ),
              v(" · 未选到可验证的相对面，将测量整个表面。"),
            ]),
          ),
        )
        |> ignore
      }
      invoke(prop(prop(api_bindings, "dependency_2"), "button"), [
        dock,
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Measure & remember"),
          v("测量并记录"),
        ]),
        v(fn() -> V { return invoke(measure, [check]) }),
        v(true),
      ])
      |> ignore
      ({
        first = absent
        first
      })
      |> ignore
      ({
        face = absent
        face
      })
      |> ignore
      invoke(update, []) |> ignore
    } else if truthy(v(!truthy(tool))) {
      @host.optional_invoke(prop(group_750, "picked"), [pick]) |> ignore
      invoke(choose, [prop(pick, "id")]) |> ignore
      if truthy(v(scalar(picks, "length") > 1.0)) {
        let list : V = invoke(get_value, [v("picks")])
        call(list, "replaceChildren", []) |> ignore
        let sel : V = invoke(
          prop(prop(api_bindings, "dependency_2"), "select"),
          [
            list,
            invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
              v("Under pointer"),
              v("指针下的对象"),
            ]),
            call(picks, "map", [
              v(fn(p : V) -> V {
                return sequence([
                  prop(p, "id"),
                  combine(
                    combine(prop(p, "id"), v(" · ")),
                    prop(
                      call(prop(view, "world"), "get", [prop(p, "id")]),
                      "part",
                    ),
                  ),
                ])
              }),
            ]),
          ],
        )
        put(
          sel,
          "onchange",
          v(fn() -> V { return invoke(choose, [prop(sel, "value")]) }),
        )
        |> ignore
      }
    }
    undef()
  }
  pointer = v(fn(e : V) -> V {
    if truthy(
        fallback(
          fallback(
            fallback(fallback(disabled, () => space), () => {
              v(!same(prop(e, "button"), v(0)))
            }),
            () => prop(e, "shiftKey"),
          ),
          () => call(dialog, "querySelector", [v("[aria-busy=\"true\"]")]),
        ),
      ) {
      return undef()
    }
    if truthy(gesture) {
      if truthy(
          then_value(v(same(prop(e, "pointerType"), v("touch"))), () => {
            prop(gesture, "touch")
          }),
        ) {
        if truthy(v(!same(prop(gesture, "type"), v("tap")))) {
          ({
            b = prop(gesture, "base")
            b
          })
          |> ignore
          ({
            anchor = prop(gesture, "oldAnchor")
            anchor
          })
          |> ignore
          call(viewer, "trackPointer", [prop(gesture, "touch")]) |> ignore
          write() |> ignore
        }
        ({
          gesture = absent
          gesture
        })
        |> ignore
      }
      return undef()
    }
    if truthy(
        then_value(v(same(prop(e, "pointerType"), v("touch"))), () => {
          v(!truthy(prop(e, "isPrimary")))
        }),
      ) {
      return undef()
    }
    let type_value : V = coalesce(stage, () => v("tap"))
    if truthy(
        then_value(then_value(v(same(type_value, v("tap"))), () => tool), () => {
          v(!same(tool, v("measure")))
        }),
      ) {
      return undef()
    }
    let f : V = invoke(frame, [])
    let start : V = invoke(pos, [e])
    let g : V = obj([
      ("type", type_value),
      ("start", start),
      ("oldAnchor", anchor),
      (
        "touch",
        if truthy(v(same(prop(e, "pointerType"), v("touch")))) {
          e
        } else {
          absent
        },
      ),
      ("pointer", prop(e, "pointerId")),
      ("f", f),
      (
        "base",
        then_value(b, () => invoke(global_value("structuredClone"), [b])),
      ),
    ])
    if truthy(v(same(type_value, v("base")))) {
      let point : V = call(f, "plane", [start, prop(prop(b, "origin"), "z")])
      if truthy(v(!truthy(point))) {
        announce(
          invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
            v("Use Top view or enter dimensions."),
            v("请切换到俯视或输入尺寸。"),
          ]),
        )
        |> ignore
        return undef()
      }
      put(g, "second", v(!truthy(v(!truthy(anchor))))) |> ignore
      ({
        anchor = coalesce(anchor, () => {
          call(point, "map", [
            v(fn(n : V) -> V {
              return invoke(prop(prop(api_bindings, "dependency_0"), "snap"), [
                n, step,
              ])
            }),
          ])
        })
        anchor
      })
      |> ignore
    }
    if truthy(v(same(type_value, v("height")))) {
      put(
        g,
        "spec",
        obj([
          ("k", v(2)),
          ("sign", v(1)),
          ("name", v("height")),
          (
            "point",
            call(
              invoke(prop(prop(api_bindings, "dependency_1"), "xyz"), [
                prop(b, "origin"),
              ]),
              "map",
              [
                v(fn(n : V, i : V) -> V {
                  return if truthy(v(same(i, v(2)))) {
                    combine(n, prop(b, "height"))
                  } else {
                    n
                  }
                }),
              ],
            ),
          ),
        ]),
      )
      |> ignore
    }
    ({
      gesture = g
      gesture
    })
    |> ignore
    if truthy(v(!same(type_value, v("tap")))) {
      call(canvas, "setPointerCapture", [prop(e, "pointerId")]) |> ignore
      call(e, "preventDefault", []) |> ignore
      call(e, "stopImmediatePropagation", []) |> ignore
    }
    undef()
  })
  fn drag(e : V) -> V {
    let g : V = gesture
    if truthy(
        fallback(v(!truthy(g)), () => {
          v(!same(prop(g, "pointer"), prop(e, "pointerId")))
        }),
      ) {
      return undef()
    }
    let now : V = invoke(pos, [e])
    if truthy(
        v(
          number(
            call(global_value("Math"), "hypot", [
              v(
                number(lookup(now, v(0))) -
                number(lookup(prop(g, "start"), v(0))),
              ),
              v(
                number(lookup(now, v(1))) -
                number(lookup(prop(g, "start"), v(1))),
              ),
            ]),
          ) >
          4.0,
        ),
      ) {
      put(g, "moved", v(true)) |> ignore
    }
    if truthy(
        fallback(v(same(prop(g, "type"), v("tap"))), () => {
          then_value(v(!truthy(prop(g, "moved"))), () => {
            v(!truthy(prop(g, "second")))
          })
        }),
      ) {
      return undef()
    }
    if truthy(v(same(prop(g, "type"), v("base")))) {
      let p : V = call(prop(g, "f"), "plane", [
        now,
        prop(prop(b, "origin"), "z"),
      ])
      if truthy(v(!truthy(p))) {
        return undef()
      }
      let group_14558 : V = anchor
      let x : V = opt(group_14558, "0")
      let y : V = opt(group_14558, "1")
      if truthy(v(same(prop(b, "kind"), v("cylinder")))) {
        put(prop(b, "origin"), "x", x) |> ignore
        put(prop(b, "origin"), "y", y) |> ignore
        put(
          b,
          "diameter",
          call(global_value("Math"), "max", [
            step,
            invoke(prop(prop(api_bindings, "dependency_0"), "snap"), [
              v(
                number(
                  call(global_value("Math"), "hypot", [
                    v(number(lookup(p, v(0))) - number(x)),
                    v(number(lookup(p, v(1))) - number(y)),
                  ]),
                ) *
                2.0,
              ),
              step,
            ]),
          ]),
        )
        |> ignore
      } else {
        put(
          prop(b, "origin"),
          "x",
          call(global_value("Math"), "min", [
            x,
            invoke(prop(prop(api_bindings, "dependency_0"), "snap"), [
              lookup(p, v(0)),
              step,
            ]),
          ]),
        )
        |> ignore
        put(
          prop(b, "origin"),
          "y",
          call(global_value("Math"), "min", [
            y,
            invoke(prop(prop(api_bindings, "dependency_0"), "snap"), [
              lookup(p, v(1)),
              step,
            ]),
          ]),
        )
        |> ignore
        put(
          b,
          "width",
          call(global_value("Math"), "max", [
            step,
            invoke(prop(prop(api_bindings, "dependency_0"), "snap"), [
              call(global_value("Math"), "abs", [
                v(number(lookup(p, v(0))) - number(x)),
              ]),
              step,
            ]),
          ]),
        )
        |> ignore
        put(
          b,
          "depth",
          call(global_value("Math"), "max", [
            step,
            invoke(prop(prop(api_bindings, "dependency_0"), "snap"), [
              call(global_value("Math"), "abs", [
                v(number(lookup(p, v(1))) - number(y)),
              ]),
              step,
            ]),
          ]),
        )
        |> ignore
      }
    } else {
      let group_15058 : V = prop(g, "spec")
      let point : V = prop(group_15058, "point")
      let k : V = prop(group_15058, "k")
      let sign : V = prop(group_15058, "sign")
      let name : V = prop(group_15058, "name")
      let a : V = call(prop(g, "f"), "along", [prop(g, "start"), point, k])
      let z : V = call(prop(g, "f"), "along", [now, point, k])
      if truthy(
          fallback(v(!truthy(call(global_value("Number"), "isFinite", [a]))), () => {
            v(!truthy(call(global_value("Number"), "isFinite", [z])))
          }),
        ) {
        announce(
          invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
            v("Axis is edge-on. Enter the value."),
            v("当前轴向难以拖动，请输入数值。"),
          ]),
        )
        |> ignore
        return undef()
      }
      if truthy(
          call(prop(prop(api_bindings, "dependency_0"), "axes"), "includes", [
            name,
          ]),
        ) {
        put(
          prop(b, "origin"),
          string(name),
          invoke(prop(prop(api_bindings, "dependency_0"), "snap"), [
            v(
              number(combine(lookup(prop(prop(g, "base"), "origin"), name), z)) -
              number(a),
            ),
            step,
          ]),
        )
        |> ignore
      } else {
        ({
          b = invoke(prop(prop(api_bindings, "dependency_0"), "resize"), [
            prop(g, "base"),
            k,
            sign,
            v(number(z) - number(a)),
            step,
          ])
          b
        })
        |> ignore
      }
    }
    write() |> ignore
    undef()
  }
  fn release(e : V) -> V {
    let g : V = gesture
    if truthy(
        fallback(v(!truthy(g)), () => {
          v(!same(prop(e, "pointerId"), prop(g, "pointer")))
        }),
      ) {
      return undef()
    }
    drag(e) |> ignore
    ({
      gesture = absent
      gesture
    })
    |> ignore
    if truthy(v(same(prop(g, "type"), v("tap")))) {
      if truthy(v(!truthy(prop(g, "moved")))) {
        select_hits(e) |> ignore
      }
      return undef()
    }
    if truthy(v(same(prop(g, "type"), v("base")))) {
      if truthy(
          then_value(v(!truthy(prop(g, "moved"))), () => {
            v(!truthy(prop(g, "second")))
          }),
        ) {
        announce(
          invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
            v("Pick the opposite corner or rim."),
            v("请点对角或圆周。"),
          ]),
        )
        |> ignore
        return undef()
      }
      ({
        anchor = absent
        anchor
      })
      |> ignore
      ({
        stage = v("height")
        stage
      })
      |> ignore
      announce(
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Drag upward for height or type it. Finish to validate."),
          v("向上拖动或输入高度，完成后核验。"),
        ]),
      )
      |> ignore
      focus(v("height")) |> ignore
    } else {
      ({
        stage = absent
        stage
      })
      |> ignore
      if truthy(v(!truthy(prop(g, "moved")))) {
        focus(prop(prop(g, "spec"), "name")) |> ignore
      }
    }
    undef()
  }
  call(canvas, "addEventListener", [v("pointerdown"), pointer, v(true)])
  |> ignore
  call(canvas, "addEventListener", [v("pointermove"), v(drag), v(true)])
  |> ignore
  call(canvas, "addEventListener", [v("pointerup"), v(release), v(true)])
  |> ignore
  call(canvas, "addEventListener", [
    v("pointercancel"),
    v(fn() -> V {
      if truthy(opt(gesture, "base")) {
        ({
          b = prop(gesture, "base")
          b
        })
        |> ignore
        write() |> ignore
      }
      ({
        gesture = absent
        gesture
      })
      |> ignore
      ({
        anchor = absent
        anchor
      })
      |> ignore
      undef()
    }),
    v(true),
  ])
  |> ignore
  call(dialog, "addEventListener", [
    v("keydown"),
    v(fn(e : V) -> V {
      if truthy(
          then_value(v(same(prop(e, "code"), v("Space"))), () => {
            v(same(prop(e, "target"), canvas))
          }),
        ) {
        ({
          space = v(true)
          space
        })
        |> ignore
        call(e, "preventDefault", []) |> ignore
      }
      if truthy(
          then_value(
            then_value(v(same(prop(e, "key"), v("Escape"))), () => tool),
            () => {
              v(
                !truthy(
                  call(dialog, "querySelector", [v("[aria-busy=\"true\"]")]),
                ),
              )
            },
          ),
        ) {
        call(e, "preventDefault", []) |> ignore
        if truthy(gesture) {
          ({
            b = prop(gesture, "base")
            b
          })
          |> ignore
          ({
            gesture = absent
            gesture
          })
          |> ignore
          ({
            anchor = absent
            anchor
          })
          |> ignore
          if truthy(b) {
            write() |> ignore
          }
        } else {
          cancel() |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  call(canvas, "addEventListener", [
    v("blur"),
    v(fn() -> V {
      return {
        space = v(false)
        space
      }
    }),
  ])
  |> ignore
  call(dialog, "addEventListener", [
    v("keyup"),
    v(fn(e : V) -> V {
      if truthy(v(same(prop(e, "code"), v("Space")))) {
        ({
          space = v(false)
          space
        })
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  return accessor(
    obj([
      ("bind", v(bind)),
      ("begin", begin),
      ("update", update),
      ("cancel", v(cancel)),
      (
        "bindOverlay",
        v(fn(lines : V) -> V {
          ({
            ghost = lines
            ghost
          })
          |> ignore
          invoke(update, []) |> ignore
          undef()
        }),
      ),
    ]),
    "active",
    v(fn() -> V { return tool }),
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  labels.val = v(fn() -> V {
    return obj([
      (
        "box",
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Box"),
          v("长方体"),
        ]),
      ),
      (
        "cylinder",
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Cylinder"),
          v("圆柱"),
        ]),
      ),
      (
        "move",
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Move"),
          v("移动"),
        ]),
      ),
      (
        "resize",
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Resize"),
          v("尺寸"),
        ]),
      ),
      (
        "duplicate",
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Duplicate"),
          v("复制"),
        ]),
      ),
      (
        "remove",
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Delete"),
          v("删除"),
        ]),
      ),
      (
        "measure",
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Measure"),
          v("测量"),
        ]),
      ),
      (
        "width",
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Width"),
          v("宽度"),
        ]),
      ),
      (
        "depth",
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Depth"),
          v("深度"),
        ]),
      ),
      (
        "height",
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Height"),
          v("高度"),
        ]),
      ),
      (
        "diameter",
        invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
          v("Diameter"),
          v("直径"),
        ]),
      ),
    ])
  })
  obj([("canvasTools", v(canvas_tools))])
}
