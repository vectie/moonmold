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
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let input : Ref[V] = Ref(undef())

///|
let send : Ref[V] = Ref(undef())

///|
let edit : Ref[V] = Ref(undef())

///|
let step : Ref[V] = Ref(undef())

///|
let faces : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  input.val = invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
    v("ui/workbench/design/example.json"),
    v("utf8"),
  ])
  send.val = v(fn(url : V, body : V) -> V {
    promise(() => {
      return if truthy(call(url, "endsWith", [v("/compose")])) {
        invoke(
          prop(prop(api_bindings, "dependency_3"), "composeReferenceLayout"),
          [body],
        )
      } else if truthy(call(url, "endsWith", [v("/extrude")])) {
        invoke(
          prop(prop(api_bindings, "dependency_5"), "extrudeReferenceProfile"),
          [body],
        )
      } else {
        call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "nativePreview"), [
              call(global_value("process"), "cwd", []),
              body,
            ])
          }),
        ])
      }
    })
  })
  edit.val = @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
    let doc : V = @host.prop(args_list, "0")
    let actions : V = @host.call(args_list, "slice", [@host.v(1)])
    return invoke(prop(prop(api_bindings, "dependency_6"), "revise"), [
      doc,
      actions,
      prop(prop(doc, "log"), "head"),
    ])
  })
  step.val = v(fn(kind : V, id : V, field : V, value : V) -> V {
    return obj([("kind", kind), ("id", id), ("field", field), ("value", value)])
  })
  faces.val = v(fn(part : V) -> V {
    return call(prop(part, "triangles"), "map", [
      v(fn(f : V) -> V {
        return call(f, "map", [
          v(fn(i : V) -> V { return lookup(prop(part, "vertices"), i) }),
        ])
      }),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "stable occurrences, definition versus placement, source recovery and invalidation",
    ),
    v(fn() -> V {
      promise(() => {
        let base : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "openDesign"), [
            input.val,
          ])
        })
        let with_b_o_m : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "openDesign"), [
            combine(v("﻿"), input.val),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "notEqual",
            [
              prop(prop(with_b_o_m, "log"), "head"),
              prop(prop(base, "log"), "head"),
            ],
          )
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_6"), "restore"), [
                  with_b_o_m,
                ])
              }),
              "log",
            ),
            "source",
          ),
          combine(v("﻿"), input.val),
        ])
        |> ignore
        let next : V = wait(() => {
          invoke(edit.val, [
            base,
            invoke(step.val, [v("move"), v("i2"), v("z"), v(1)]),
            invoke(step.val, [v("reorder"), v("i2"), v("position"), v(3)]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(
                prop(
                  invoke(
                    prop(prop(api_bindings, "dependency_6"), "occurrence"),
                    [prop(next, "state"), v("i2")],
                  ),
                  "frame",
                ),
                "origin",
              ),
              "z",
            ),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(
                prop(
                  invoke(
                    prop(prop(api_bindings, "dependency_6"), "occurrence"),
                    [prop(next, "state"), v("i3")],
                  ),
                  "frame",
                ),
                "origin",
              ),
              "z",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            lookup(prop(prop(next, "state"), "ids"), v(3)),
            v("i2"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(
                invoke(prop(prop(api_bindings, "dependency_6"), "impacts"), [
                  prop(base, "state"),
                  prop(next, "state"),
                ]),
                "map",
                [v(fn(x : V) -> V { return prop(x, "change") })],
              ),
              sequence([v("placement"), v("order")]),
            ],
          )
        })
        |> ignore
        let changed : V = wait(() => {
          invoke(edit.val, [
            next,
            invoke(step.val, [v("parameter"), v("i3"), v(2), v(30)]),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(
                lookup(
                  invoke(prop(prop(api_bindings, "dependency_6"), "impacts"), [
                    prop(next, "state"),
                    prop(changed, "state"),
                  ]),
                  v(0),
                ),
                "ids",
              ),
              sequence([v("i3"), v("i2")]),
            ],
          )
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_6"), "openDesign"), [
              call(global_value("JSON"), "stringify", [prop(changed, "log")]),
            ])
          }),
          changed,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_6"), "restore"), [
              changed,
              v(1),
            ])
          }),
          next,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_6"), "restore"), [
              changed,
            ])
          }),
          base,
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(changed, "log"), "source"),
            input.val,
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_6"), "revise"), [
              next,
              sequence([]),
              prop(prop(base, "log"), "head"),
            ]),
            make(global_value("RegExp"), [v("Stale"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(edit.val, [
              next,
              invoke(step.val, [v("parameter"), v("i3"), v("toString"), v(1)]),
            ]),
            make(global_value("RegExp"), [v("parameter"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(edit.val, [
              next,
              invoke(step.val, [v("move"), v("i3"), v("__proto__"), v(1)]),
            ]),
            make(global_value("RegExp"), [v("range"), v("")]),
          ])
        })
        |> ignore
        for
          mutate in entries(
            sequence([
              v(fn(x : V) -> V {
                return put(lookup(prop(x, "changes"), v(0)), "parent", v("bad"))
              }),
              v(fn(x : V) -> V {
                return put(x, "source", combine(prop(x, "source"), v(" ")))
              }),
              v(fn(x : V) -> V {
                return put(
                  lookup(
                    prop(lookup(prop(x, "changes"), v(0)), "actions"),
                    v(0),
                  ),
                  "value",
                  v(8),
                )
              }),
              v(fn(x : V) -> V { return put(x, "head", v("bad")) }),
              v(fn(x : V) -> V {
                return put(x, "construction_release", v(true))
              }),
            ]),
          ) {
          let log : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [prop(changed, "log")])
          })
          @host.checked(() => invoke(mutate, [log])) |> ignore
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(prop(prop(api_bindings, "dependency_6"), "openDesign"), [
                  call(global_value("JSON"), "stringify", [log]),
                ]),
                make(global_value("RegExp"), [v("mismatch"), v("")]),
              ],
            )
          })
          |> ignore
        }
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_6"), "openDesign"), [
              call(global_value("JSON"), "stringify", [
                prop(prop(prop(base, "state"), "request"), "assembly"),
              ]),
            ]),
            make(global_value("RegExp"), [v("3 unresolved"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "profile keeps both editable dimensions and local placement through a restart",
    ),
    v(fn() -> V {
      promise(() => {
        let base : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "openDesign"), [
            invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
              v("fixtures/reference-extrusion.profile.json"),
              v("utf8"),
            ]),
          ])
        })
        let next : V = wait(() => {
          invoke(edit.val, [
            base,
            invoke(step.val, [v("move"), v("i1"), v("x"), v(3)]),
            invoke(step.val, [v("parameter"), v("i1"), v(0), v(12)]),
          ])
        })
        let copy : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "openDesign"), [
            call(global_value("JSON"), "stringify", [prop(next, "log")]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              invoke(prop(prop(api_bindings, "dependency_7"), "activeSource"), [
                prop(copy, "state"),
              ]),
              "height",
            ),
            v(12),
          ])
        })
        |> ignore
        let view : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "project"), [
            prop(copy, "state"),
            absent,
            send.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(
              global_value("Math"),
              "max",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(prop(prop(view, "scene"), "vertices"), "map", [
                      v(fn(v_value : V) -> V { return lookup(v_value, v(2)) }),
                    ]),
                  ]),
                ),
              ]).cast(),
            ),
            v(12),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(
              global_value("Math"),
              "min",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(prop(prop(view, "scene"), "vertices"), "map", [
                      v(fn(v_value : V) -> V { return lookup(v_value, v(0)) }),
                    ]),
                  ]),
                ),
              ]).cast(),
            ),
            v(3),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              prop(
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_6"), "restore"), [
                    copy,
                  ])
                }),
                "state",
              ),
              "profile",
            ),
            "height",
          ),
          v(8),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "native geometry reuses unchanged definitions and measures only placed geometry",
    ),
    v(fn() -> V {
      promise(() => {
        let base : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "openDesign"), [
            input.val,
          ])
        })
        let p : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "project"), [
            prop(base, "state"),
            absent,
            send.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(p, "scene"), "parts"), "length"),
            v(4),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(
              call(prop(prop(p, "scene"), "vertices"), "flat", []),
              "every",
              [prop(global_value("Number"), "isFinite")],
            ),
          ])
        })
        |> ignore
        let moved : V = wait(() => {
          invoke(edit.val, [
            base,
            invoke(step.val, [v("move"), v("i2"), v("x"), v(8)]),
          ])
        })
        let m : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "project"), [
            prop(moved, "state"),
            p,
            send.val,
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(m, "requested"), sequence([])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(prop(p, "world"), "get", [v("i3")]),
            call(prop(m, "world"), "get", [v("i3")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "notEqual",
            [
              call(prop(p, "world"), "get", [v("i2")]),
              call(prop(m, "world"), "get", [v("i2")]),
            ],
          )
        })
        |> ignore
        let inv : V = wait(() => {
          invoke(edit.val, [
            moved,
            invoke(step.val, [v("inventory"), v("i2"), v("quantity"), v(3)]),
            invoke(step.val, [
              v("inventory"),
              v("i2"),
              v("density_kg_per_mm3"),
              v(0.000002),
            ]),
          ])
        })
        let v_value : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "project"), [
            prop(inv, "state"),
            m,
            send.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(v_value, "scene"),
            prop(m, "scene"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(
                invoke(prop(prop(api_bindings, "dependency_6"), "impacts"), [
                  prop(moved, "state"),
                  prop(inv, "state"),
                ]),
                "map",
                [v(fn(x : V) -> V { return prop(x, "change") })],
              ),
              sequence([v("quantity"), v("density")]),
            ],
          )
        })
        |> ignore
        let changed : V = wait(() => {
          invoke(edit.val, [
            inv,
            invoke(step.val, [v("parameter"), v("i2"), v(0), v(9)]),
          ])
        })
        let c : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "project"), [
            prop(changed, "state"),
            v_value,
            send.val,
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(c, "requested"), sequence([v("leg")])],
          )
        })
        |> ignore
        let check : V = obj([
          ("kind", v("measure")),
          ("id", v("i2")),
          ("other", v("i3")),
          ("purpose", v("clearance")),
          ("minimum", v(65)),
        ])
        let inspection : V = wait(() => invoke(edit.val, [changed, check]))
        let result_value : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "inspectSurfaces"), [
            invoke(faces.val, [call(prop(c, "world"), "get", [v("i2")])]),
            invoke(faces.val, [call(prop(c, "world"), "get", [v("i3")])]),
            check,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(result_value, "distance_mm"),
            v(69),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(result_value, "relation"),
            v("separated"),
          ])
        })
        |> ignore
        let report : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "inspectionReport"), [
            inspection, c, check, result_value,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(report, "revision"),
            prop(prop(inspection, "log"), "head"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(lookup(prop(report, "inputs"), v(0)), "mesh_sha256"),
            make(global_value("RegExp"), [v("^[0-9a-f]{64}$"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(report, "inputs"), v(0)), "definition_sha256"),
            prop(lookup(prop(report, "inputs"), v(1)), "definition_sha256"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "notEqual",
            [
              prop(lookup(prop(report, "inputs"), v(0)), "mesh_sha256"),
              prop(lookup(prop(report, "inputs"), v(1)), "mesh_sha256"),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(report, "physical_authority"),
            v(false),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(
            prop(
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_6"), "openDesign"), [
                  call(global_value("JSON"), "stringify", [
                    prop(inspection, "log"),
                  ]),
                ])
              }),
              "state",
            ),
            "checks",
          ),
          sequence([check]),
        ])
        |> ignore
        let single : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "openDesign"), [
            call(global_value("JSON"), "stringify", [
              invoke(prop(prop(api_bindings, "dependency_7"), "recipe"), [
                lookup(
                  prop(prop(prop(base, "state"), "request"), "parts"),
                  v(1),
                ),
              ]),
            ]),
          ])
        })
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              prop(
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_7"), "project"), [
                    prop(single, "state"),
                    absent,
                    send.val,
                  ])
                }),
                "scene",
              ),
              "parts",
            ),
            "length",
          ),
          v(1),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  if truthy(
      v(
        same(
          prop(prop(global_value("process"), "env"), "MOONMOLD_ASSEMBLY_TRIAL"),
          v("1"),
        ),
      ),
    ) {
    for
      element_5831 in entries(
        sequence([
          sequence([v("aqua"), v(15)]),
          sequence([v("t1.request"), v(171)]),
        ]),
      ) {
      let group_5831 : V = element_5831
      let file : V = opt(group_5831, "0")
      let count : V = opt(group_5831, "1")
      invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
        combine(v("local native assembly "), file),
        v(fn() -> V {
          promise(() => {
            let doc : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_6"), "openDesign"), [
                invoke(
                  prop(prop(api_bindings, "dependency_2"), "readFileSync"),
                  [combine(combine(v(".tmp/"), file), v(".json")), v("utf8")],
                ),
              ])
            })
            let p : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_7"), "project"), [
                prop(doc, "state"),
                absent,
                send.val,
              ])
            })
            @host.checked(() => {
              call(global_value("console"), "log", [
                file,
                prop(prop(p, "local"), "size"),
                prop(prop(prop(p, "scene"), "triangles"), "length"),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(prop(prop(p, "scene"), "parts"), "length"), count],
              )
            })
            |> ignore
            if truthy(v(number(count) > 32.0)) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(prop(p, "requested"), "length"), v(0)],
                )
              })
              |> ignore
              let selected : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_7"), "project"), [
                  prop(doc, "state"),
                  p,
                  send.val,
                  sequence([v("i1")]),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(prop(selected, "requested"), "length"), v(1)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "ok",
                  [
                    v(
                      !truthy(
                        prop(
                          prop(
                            call(prop(selected, "world"), "get", [v("i1")]),
                            "local",
                          ),
                          "overview",
                        ),
                      ),
                    ),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "ok",
                  [
                    prop(
                      prop(
                        call(prop(selected, "world"), "get", [v("i2")]),
                        "local",
                      ),
                      "overview",
                    ),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(global_value("console"), "log", [
                  v("detail triangles"),
                  prop(
                    prop(
                      call(prop(selected, "world"), "get", [v("i1")]),
                      "triangles",
                    ),
                    "length",
                  ),
                ])
              })
              |> ignore
            }
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                call(prop(prop(p, "scene"), "vertices"), "every", [
                  v(fn(v_value : V) -> V {
                    return call(v_value, "every", [
                      prop(global_value("Number"), "isFinite"),
                    ])
                  }),
                ]),
              ])
            })
            |> ignore
            undef()
          })
        }),
      ])
      |> ignore
    }
  }
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "proposals bind the displayed occurrence and require a new check only for spatial changes",
    ),
    v(fn() -> V {
      promise(() => {
        let doc : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "openDesign"), [
            input.val,
          ])
        })
        let checked_value : V = wait(() => {
          invoke(edit.val, [
            doc,
            obj([
              ("kind", v("measure")),
              ("id", v("i1")),
              ("other", v("i3")),
              ("purpose", v("contact")),
              ("minimum", v(0)),
            ]),
          ])
        })
        let msg : V = @host.checked(() => {
          obj([
            ("schema", v("moonmold.design-proposal.v1")),
            ("parent", prop(prop(checked_value, "log"), "head")),
            (
              "actions",
              sequence([invoke(step.val, [v("move"), v("i3"), v("x"), v(5)])]),
            ),
          ])
        })
        let json : V = @host.checked(() => {
          call(global_value("JSON"), "stringify", [msg])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_6"), "proposal"),
                [json, doc, v("i3")],
              )
            }),
            make(global_value("RegExp"), [v("Stale"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_6"), "proposal"),
                [json, checked_value, v("i1")],
              )
            }),
            make(global_value("RegExp"), [v("instance"), v("")]),
          ])
        })
        |> ignore
        let changed : V = wait(() => {
          invoke(
            edit.val,
            spread([
              sequence([checked_value]),
              v(
                call(global_value("Array"), "from", [
                  invoke(prop(prop(api_bindings, "dependency_6"), "proposal"), [
                    json,
                    checked_value,
                    v("i3"),
                  ]),
                ]),
              ),
            ]).cast(),
          )
        })
        let count : V = v(fn(other : V) -> V {
          return prop(
            invoke(prop(prop(api_bindings, "dependency_6"), "affectedChecks"), [
              prop(checked_value, "state"),
              invoke(prop(prop(api_bindings, "dependency_6"), "impacts"), [
                prop(checked_value, "state"),
                prop(other, "state"),
              ]),
            ]),
            "length",
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            invoke(count, [changed]),
            v(1),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(count, [
            wait(() => {
              invoke(edit.val, [
                checked_value,
                invoke(step.val, [v("inventory"), v("i3"), v("quantity"), v(4)]),
              ])
            }),
          ]),
          v(0),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(count, [
            wait(() => {
              invoke(edit.val, [
                checked_value,
                invoke(step.val, [v("move"), v("i2"), v("x"), v(5)]),
              ])
            }),
          ]),
          v(0),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(count, [
            wait(() => {
              invoke(edit.val, [
                checked_value,
                invoke(step.val, [v("parameter"), v("i2"), v(2), v(30)]),
              ])
            }),
          ]),
          v(1),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_6"), "proposal"),
                [
                  call(global_value("JSON"), "stringify", [
                    merge([
                      obj([]),
                      msg,
                      obj([
                        (
                          "actions",
                          sequence(
                            spread([
                              v(
                                call(global_value("Array"), "from", [
                                  prop(msg, "actions"),
                                ]),
                              ),
                              v(
                                call(global_value("Array"), "from", [
                                  prop(msg, "actions"),
                                ]),
                              ),
                            ]).cast(),
                          ),
                        ),
                      ]),
                    ]),
                  ]),
                  checked_value,
                  v("i3"),
                ],
              )
            }),
            make(global_value("RegExp"), [v("Duplicate"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "reference branches retain embedded bytes and recompose through the reference reader",
    ),
    v(fn() -> V {
      promise(() => {
        let base : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "openDesign"), [
            invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
              v("fixtures/reference-separation.layout.json"),
              v("utf8"),
            ]),
          ])
        })
        let start : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "project"), [
            prop(base, "state"),
            absent,
            send.val,
          ])
        })
        let moved : V = wait(() => {
          invoke(edit.val, [
            base,
            invoke(step.val, [v("move"), v("i2"), v("z"), v(10)]),
          ])
        })
        let copy : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "openDesign"), [
            call(global_value("JSON"), "stringify", [prop(moved, "log")]),
          ])
        })
        let p : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "project"), [
            prop(copy, "state"),
            start,
            send.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(prop(p, "world"), "get", [v("i1")]),
            call(prop(start, "world"), "get", [v("i1")]),
          ])
        })
        |> ignore
        let report : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "inspectSurfaces"), [
            invoke(faces.val, [call(prop(p, "world"), "get", [v("i1")])]),
            invoke(faces.val, [call(prop(p, "world"), "get", [v("i2")])]),
            obj([("purpose", v("observe"))]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(report, "distance_mm"),
            v(10),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(report, "relation"),
            v("unknown"),
          ])
        })
        |> ignore
        let observation : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "inspectionReport"), [
            copy,
            p,
            obj([("id", v("i1")), ("other", v("i2"))]),
            report,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(lookup(prop(observation, "inputs"), v(0)), "reference_sha256"),
            make(global_value("RegExp"), [v("^[0-9a-f]{64}$"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(global_value("Array"), "isArray", [
              prop(lookup(prop(observation, "inputs"), v(0)), "losses"),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(
                lookup(
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_7"), "activeSource"),
                      [prop(copy, "state")],
                    ),
                    "instances",
                  ),
                  v(1),
                ),
                "source",
              ),
              prop(
                lookup(
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_7"), "activeSource"),
                      [prop(base, "state")],
                    ),
                    "instances",
                  ),
                  v(1),
                ),
                "source",
              ),
            ],
          )
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "overviews never become evidence, focused surfaces use the original geometry",
    ),
    v(fn() -> V {
      promise(() => {
        let request : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [input.val])
        })
        while truthy(
                v(
                  scalar(prop(prop(request, "assembly"), "instances"), "length") <
                  33.0,
                ),
              ) {
          @host.checked(() => {
            call(prop(prop(request, "assembly"), "instances"), "push", [
              lookup(prop(prop(request, "assembly"), "instances"), v(1)),
            ])
          })
          |> ignore
        }
        let doc : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "openDesign"), [
            call(global_value("JSON"), "stringify", [request]),
          ])
        })
        let p : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "project"), [
            prop(doc, "state"),
            absent,
            send.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(p, "large"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(p, "local"), "size"),
            v(0),
          ])
        })
        |> ignore
        let check : V = obj([
          ("kind", v("measure")),
          ("id", v("i2")),
          ("other", v("i3")),
          ("purpose", v("observe")),
          ("minimum", v(0)),
        ])
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_7"), "inspectionReport"),
              [doc, p, check, obj([])],
            ),
            make(global_value("RegExp"), [v("Load original geometry"), v("")]),
          ])
        })
        |> ignore
        let detail : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "project"), [
            prop(doc, "state"),
            p,
            send.val,
            sequence([prop(check, "id"), prop(check, "other")]),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(detail, "requested"), sequence([v("leg")])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            prop(
              prop(call(prop(detail, "world"), "get", [v("i5")]), "local"),
              "overview",
            ),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(prop(detail, "world"), "get", [v("i2")]), "local"),
            prop(call(prop(detail, "world"), "get", [v("i3")]), "local"),
          ])
        })
        |> ignore
        let result_value : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "inspectSurfaces"), [
            invoke(faces.val, [call(prop(detail, "world"), "get", [v("i2")])]),
            invoke(faces.val, [call(prop(detail, "world"), "get", [v("i3")])]),
            check,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(result_value, "distance_mm"),
            v(72),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
