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
  accessor,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  default_value,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let seed : Ref[V] = Ref(undef())

///|
fn harness(t : V) -> V {
  promise(() => {
    let dir : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
          invoke(prop(prop(api_bindings, "dependency_3"), "tmpdir"), []),
          v("path-ui-"),
        ]),
      ])
    })
    let server : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "createOperatorServer"), [
        obj([("workspaceRoot", dir)]),
      ])
    })
    // The client and server share one event loop. A large layout can
    // keep it busy past the idle lifetime of the previous connection.
    // Use a fresh socket for each real request in this fixture.
    put(server, "maxRequestsPerSocket", v(1)) |> ignore
    wait(() => {
      make(global_value("Promise"), [
        v(fn(resolve : V) -> V {
          return call(server, "listen", [v(0), v("127.0.0.1"), resolve])
        }),
      ])
    })
    |> ignore
    call(t, "after", [
      v(fn() -> V {
        promise(() => {
          @host.checked(() => call(server, "closeAllConnections", [])) |> ignore
          wait(() => {
            make(global_value("Promise"), [
              v(fn(resolve : V) -> V { return call(server, "close", [resolve]) }),
            ])
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
              dir,
              obj([("recursive", v(true)), ("force", v(true))]),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ])
    |> ignore
    let base : V = @host.checked(() => {
      v("http://127.0.0.1:" + string(prop(call(server, "address", []), "port")))
    })
    let html : V = {
      let pending_item = call(
        wait(() => {
          invoke(global_value("fetch"), [combine(base, v("/reference-layout"))])
        }),
        "text",
        [],
      )
      wait(() => pending_item)
    }
    let elements : V = @host.checked(() => make(global_value("Map"), []))
    let blobs : V = @host.checked(() => make(global_value("Map"), []))
    let revoked : V = sequence([])
    let calls : V = sequence([])
    let draw : V = sequence([])
    let state : V = obj([
      ("hold", absent),
      ("tamper", absent),
      ("fail", v(false)),
    ])
    let mut serial : V = v(0)
    fn el(id : V) -> V {
      if truthy(v(!truthy(call(elements, "has", [id])))) {
        call(elements, "set", [
          id,
          accessor(
            obj([
              ("value", v("0")),
              ("checked", v(false)),
              ("disabled", v(false)),
              ("textContent", v("")),
              ("children", sequence([])),
              ("handlers", obj([])),
              ("files", sequence([])),
              (
                "addEventListener",
                @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                  let type_value : V = @host.prop(args_list, "0")
                  let handler : V = @host.prop(args_list, "1")
                  put(prop(receiver, "handlers"), string(type_value), handler)
                  |> ignore
                  undef()
                }),
              ),
              (
                "replaceChildren",
                @host.wrap_method(fn(receiver : V, _args_list : V) -> V {
                  put(receiver, "children", sequence([])) |> ignore
                  undef()
                }),
              ),
              (
                "append",
                @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                  let children : V = @host.call(args_list, "slice", [@host.v(0)])
                  call(
                    prop(receiver, "children"),
                    "push",
                    spread([v(call(global_value("Array"), "from", [children]))]).cast(),
                  )
                  |> ignore
                  undef()
                }),
              ),
              (
                "removeAttribute",
                @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                  let key : V = @host.prop(args_list, "0")
                  call(global_value("Reflect"), "deleteProperty", [
                    receiver,
                    v(string(key)),
                  ])
                  |> ignore
                  undef()
                }),
              ),
            ]),
            "selectedOptions",
            @host.wrap_method(fn(receiver : V, _args_list : V) -> V {
              return call(prop(receiver, "children"), "filter", [
                v(fn(child : V) -> V { return prop(child, "selected") }),
              ])
            }),
          ),
        ])
        |> ignore
      }
      return call(elements, "get", [id])
    }
    let ctx : V = @host.checked(() => {
      obj([
        (
          "clearRect",
          v(fn() -> V {
            put(draw, "length", v(0)) |> ignore
            undef()
          }),
        ),
        ("beginPath", v(fn() -> V { undef() })),
        (
          "moveTo",
          @host.wrap_method(fn(receiver : V, args_list : V) -> V {
            let xy : V = @host.call(args_list, "slice", [@host.v(0)])
            call(draw, "push", [
              sequence(
                spread([
                  sequence([v("move")]),
                  v(call(global_value("Array"), "from", [xy])),
                  sequence([prop(receiver, "strokeStyle")]),
                ]).cast(),
              ),
            ])
            |> ignore
            undef()
          }),
        ),
        (
          "lineTo",
          @host.wrap_method(fn(receiver : V, args_list : V) -> V {
            let xy : V = @host.call(args_list, "slice", [@host.v(0)])
            call(draw, "push", [
              sequence(
                spread([
                  sequence([v("line")]),
                  v(call(global_value("Array"), "from", [xy])),
                  sequence([prop(receiver, "strokeStyle")]),
                ]).cast(),
              ),
            ])
            |> ignore
            undef()
          }),
        ),
        ("stroke", v(fn() -> V { undef() })),
        (
          "fillText",
          @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
            let args : V = @host.call(args_list, "slice", [@host.v(0)])
            call(draw, "push", [
              sequence(
                spread([
                  sequence([v("text")]),
                  v(call(global_value("Array"), "from", [args])),
                ]).cast(),
              ),
            ])
            |> ignore
            undef()
          }),
        ),
      ])
    })
    @host.checked(() => {
      put(el(v("preview")), "getContext", v(fn() -> V { return ctx }))
    })
    |> ignore
    @host.checked(() => put(el(v("preview")), "width", v(1000))) |> ignore
    @host.checked(() => put(el(v("preview")), "height", v(400))) |> ignore
    ({
      let arguments : FixedArray[V] = [
        lookup(
          call(html, "match", [
            make(global_value("RegExp"), [
              v("<script type=\"module\">([\\s\\S]*?)<\\/script>"),
              v(""),
            ]),
          ]),
          v(1),
        ),
        obj([
          (
            "document",
            obj([
              ("getElementById", v(el)),
              ("createElement", v(fn() -> V { return obj([]) })),
              (
                "createTextNode",
                v(fn(text : V) -> V { return obj([("textContent", text)]) }),
              ),
            ]),
          ),
          ("Blob", global_value("Blob")),
          ("AbortController", global_value("AbortController")),
          (
            "URL",
            obj([
              (
                "createObjectURL",
                v(fn(blob : V) -> V {
                  let url : V = v(
                    "blob:" +
                    string(
                      {
                        serial = combine(serial, v(1))
                        serial
                      },
                    ),
                  )
                  call(blobs, "set", [url, blob]) |> ignore
                  return url
                }),
              ),
              (
                "revokeObjectURL",
                v(fn(url : V) -> V {
                  call(revoked, "push", [url]) |> ignore
                  undef()
                }),
              ),
            ]),
          ),
          (
            "fetch",
            v(fn(url : V, options : V) -> V {
              promise(() => {
                @host.checked(() => {
                  call(calls, "push", [
                    obj([
                      ("url", url),
                      (
                        "input",
                        call(global_value("JSON"), "parse", [
                          prop(options, "body"),
                        ]),
                      ),
                    ]),
                  ])
                })
                |> ignore
                let response : V = wait(() => {
                  invoke(global_value("fetch"), [combine(base, url), options])
                })
                if truthy(
                    @host.checked(() => {
                      v(!truthy(call(url, "endsWith", [v("/path")])))
                    }),
                  ) {
                  return response
                }
                let report : V = wait(() => call(response, "json", []))
                if truthy(prop(state, "hold")) {
                  let hold : V = prop(state, "hold")
                  @host.checked(() => call(hold, "arrive", [])) |> ignore
                  wait(() => prop(hold, "promise")) |> ignore
                }
                if truthy(prop(state, "fail")) {
                  return @host.reject(
                    invoke(global_value("Error"), [
                      v("Path service interrupted"),
                    ]),
                  )
                }
                if truthy(prop(state, "tamper")) {
                  @host.checked(() => call(state, "tamper", [report])) |> ignore
                }
                return obj([
                  ("ok", prop(response, "ok")),
                  ("json", v(fn() -> V { promise(() => { return report }) })),
                ])
              })
            }),
          ),
        ]),
      ]
      @host.checked(() => {
        invoke(
          prop(prop(api_bindings, "dependency_5"), "runInNewContext"),
          arguments,
        )
      })
    })
    |> ignore
    let fire : V = v(fn(id : V, arg_1 : V) -> V {
      let type_value : V = default_value(arg_1, () => v("click"))
      return call(prop(el(id), "handlers"), string(type_value), [
        obj([("preventDefault", v(fn() -> V { undef() }))]),
      ])
    })
    let input : V = v(fn(id : V, value : V, arg_2 : V) -> V {
      let type_value : V = default_value(arg_2, () => v("input"))
      put(el(id), "value", invoke(global_value("String"), [value])) |> ignore
      return invoke(fire, [id, type_value])
    })
    let mut download : V = undef()
    download = v(fn(id : V, suffix : V) -> V {
      promise(() => {
        let link : V = @host.checked(() => {
          call(prop(el(id), "children"), "find", [
            v(fn(link : V) -> V {
              return fallback(v(!truthy(suffix)), () => {
                call(prop(link, "download"), "endsWith", [suffix])
              })
            }),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            link,
            v("Missing download in " + string(id)),
          ])
        })
        |> ignore
        return call(global_value("JSON"), "parse", [
          wait(() => call(call(blobs, "get", [prop(link, "href")]), "text", [])),
        ])
      })
    })
    return obj([
      ("el", v(el)),
      ("blobs", blobs),
      ("revoked", revoked),
      ("calls", calls),
      ("draw", draw),
      ("state", state),
      ("fire", fire),
      ("input", input),
      ("download", download),
      (
        "load",
        v(fn(arg_0 : V) -> V {
          promise(() => {
            let layout : V = default_value(arg_0, () => seed.val)
            @host.checked(() => {
              put(
                el(v("layout-file")),
                "files",
                sequence([
                  obj([
                    (
                      "size",
                      prop(
                        call(global_value("JSON"), "stringify", [layout]),
                        "length",
                      ),
                    ),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("JSON"), "stringify", [layout])
                          })
                        })
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => invoke(fire, [v("load-form"), v("submit")])) |> ignore
            undef()
          })
        }),
      ),
      (
        "append",
        v(fn(index : V, arg_1 : V) -> V {
          let instance : V = default_value(arg_1, () => v("panel"))
          invoke(input, [v("path-instance"), instance, v("change")]) |> ignore
          invoke(input, [v("path-vertex"), index]) |> ignore
          invoke(fire, [v("path-add")]) |> ignore
          undef()
        }),
      ),
      (
        "choose",
        @host.wrap_method(fn(receiver : V, args_list : V) -> V {
          let indices : V = default_value(@host.prop(args_list, "0"), () => {
            sequence([v(0), v(1), v(2), v(3)])
          })
          for index in entries(indices) {
            call(receiver, "append", [index]) |> ignore
          }
          undef()
        }),
      ),
      (
        "measure",
        v(fn() -> V { return invoke(fire, [v("path-form"), v("submit")]) }),
      ),
      (
        "close",
        v(fn(value : V) -> V {
          put(el(v("path-closed")), "checked", value) |> ignore
          invoke(fire, [v("path-closed"), v("change")]) |> ignore
          undef()
        }),
      ),
      (
        "reopen",
        v(fn(report : V) -> V {
          promise(() => {
            @host.checked(() => {
              put(
                el(v("path-file")),
                "files",
                sequence([
                  obj([
                    (
                      "size",
                      prop(
                        call(global_value("JSON"), "stringify", [report]),
                        "length",
                      ),
                    ),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("JSON"), "stringify", [report])
                          })
                        })
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => invoke(fire, [v("path-open")])) |> ignore
            undef()
          })
        }),
      ),
      (
        "hold",
        v(fn() -> V {
          let mut arrive : V = undef()
          let mut release : V = undef()
          let arrived : V = make(global_value("Promise"), [
            v(fn(resolve : V) -> V {
              return {
                arrive = resolve
                arrive
              }
            }),
          ])
          let promise_value : V = make(global_value("Promise"), [
            v(fn(resolve : V) -> V {
              return {
                release = resolve
                release
              }
            }),
          ])
          put(
            state,
            "hold",
            obj([("arrive", arrive), ("promise", promise_value)]),
          )
          |> ignore
          return obj([
            ("arrived", arrived),
            (
              "release",
              v(fn() -> V {
                put(state, "hold", absent) |> ignore
                invoke(release, []) |> ignore
                undef()
              }),
            ),
          ])
        }),
      ),
    ])
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  seed.val = obj([
    ("contract_id", v("moonmold.reference-layout.v1")),
    ("name", v("path-ui-review")),
    (
      "instances",
      sequence([
        obj([
          ("id", v("panel")),
          (
            "source",
            obj([
              ("input_format", v("obj")),
              ("units", v("mm")),
              ("name", v("path-points")),
              (
                "text",
                v(
                  "v 0 0 0\nv 3 0 0\nv 3 4 0\nv 0 4 0\nv 0 4 12\nv 0 0 12\nf 1 2 3 4\n",
                ),
              ),
            ]),
          ),
          ("transform", obj([])),
        ]),
        obj([
          ("id", v("other")),
          (
            "source",
            obj([
              ("input_format", v("obj")),
              ("units", v("mm")),
              ("text", v("v 0 0 0\nv 1 0 0\nv 0 1 0\nf 1 2 3\n")),
            ]),
          ),
          ("transform", obj([("translation_mm", sequence([v(0), v(0), v(5)]))])),
        ]),
      ]),
    ),
  ])
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "actual operator appends 3/4/5 segments, shows placed order and cumulative lengths, and downloads exact JSON",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let h : V = wait(() => harness(t))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        wait(() => call(h, "load", [])) |> ignore
        @host.checked(() => call(h, "choose", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-selection")]), "textContent"),
            make(global_value("RegExp"), [
              v("1\\. panel\\[0\\]: 0, 0, 0 mm\\n2\\. panel\\[1\\]: 3, 0, 0 mm"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(prop(h, "draw"), "filter", [
                v(fn(row : V) -> V {
                  return then_value(v(same(lookup(row, v(0)), v("line"))), () => {
                    v(same(call(row, "at", [v(-1.0)]), v("#ffb668")))
                  })
                }),
              ]),
              "length",
            ),
            v(3),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(h, "draw"), "some", [
              v(fn(row : V) -> V {
                return v(same(lookup(row, v(1)), v("Path 4")))
              }),
            ]),
          ])
        })
        |> ignore
        for
          element_4891 in entries(
            sequence([
              sequence([v(3), v(10)]),
              sequence([v(4), v(22)]),
              sequence([v(5), v(26)]),
            ]),
          ) {
          let group_4891 : V = element_4891
          let count : V = opt(group_4891, "0")
          let total : V = opt(group_4891, "1")
          if truthy(v(number(count) > 3.0)) {
            @host.checked(() => call(h, "append", [count])) |> ignore
          }
          wait(() => call(h, "measure", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(call(h, "el", [v("path-status")]), "textContent"),
              make(global_value("RegExp"), [
                v(string(count) + " segments; total " + string(total) + " mm"),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(call(h, "el", [v("path-status")]), "textContent"),
              make(global_value("RegExp"), [v("cumulative 7 mm"), v("")]),
            ])
          })
          |> ignore
          let report : V = wait(() => call(h, "download", [v("path-download")]))
          let call_value : V = @host.checked(() => {
            call(prop(h, "calls"), "at", [v(-1.0)])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(call_value, "url"),
              v("/api/reference-layout/path"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                report,
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "measureReferencePath",
                  ),
                  [prop(call_value, "input")],
                ),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(report, "physical_authority"),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(report, "endpoints"), "length"),
              combine(count, v(1)),
            ])
          })
          |> ignore
        }
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(h, "draw"), "some", [
              v(fn(row : V) -> V {
                return v(same(lookup(row, v(1)), v("Path: 26 mm (3D)")))
              }),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => call(h, "input", [v("yaw"), v(70)])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(h, "draw"), "some", [
              v(fn(row : V) -> V {
                return v(same(lookup(row, v(1)), v("Path: 26 mm (3D)")))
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
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "closure, repeated points, removal, clear and cross-instance paths retain operator order",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let h : V = wait(() => harness(t))
        wait(() => call(h, "load", [])) |> ignore
        @host.checked(() => {
          call(h, "choose", [sequence([v(0), v(0), v(1), v(0)])])
        })
        |> ignore
        @host.checked(() => call(h, "close", [v(true)])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        let mut report : V = wait(() => {
          call(h, "download", [v("path-download")])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(report, "segments"), "map", [
                v(fn(s : V) -> V { return prop(s, "length_mm") }),
              ]),
              sequence([v(0), v(3), v(3), v(0)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-status")]), "textContent"),
            make(global_value("RegExp"), [
              v("Point 4 → 1 \\(closing\\): 0 mm; cumulative 6 mm"),
              v(""),
            ]),
          ])
        })
        |> ignore
        let old : V = @host.checked(() => {
          prop(
            lookup(prop(call(h, "el", [v("path-download")]), "children"), v(0)),
            "href",
          )
        })
        @host.checked(() => call(h, "fire", [v("path-remove")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(h, "revoked"), "includes", [old]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-selection")]), "textContent"),
            make(global_value("RegExp"), [v("3\\. panel\\[1\\]"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => call(h, "close", [v(false)])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        ({
          report = wait(() => call(h, "download", [v("path-download")]))
          report
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(report, "endpoints"), "map", [
                v(fn(e : V) -> V { return prop(e, "vertex_index") }),
              ]),
              sequence([v(0), v(0), v(1)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => call(h, "fire", [v("path-clear")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("path-closed")]), "checked"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => call(h, "append", [v(0)])) |> ignore
        @host.checked(() => call(h, "append", [v(0), v("other")])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        ({
          report = wait(() => call(h, "download", [v("path-download")]))
          report
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "total_length_mm"),
            v(5),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(report, "endpoints"), "map", [
                v(fn(e : V) -> V { return prop(e, "instance_id") }),
              ]),
              sequence([v("panel"), v("other")]),
            ],
          )
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "editable layout and path JSON reopen retain source-bound ordered choices, requiring a fresh observation",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let h : V = wait(() => harness(t))
        wait(() => call(h, "load", [])) |> ignore
        @host.checked(() => {
          call(h, "choose", [sequence([v(0), v(2), v(1), v(3)])])
        })
        |> ignore
        @host.checked(() => call(h, "close", [v(true)])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        let report : V = wait(() => call(h, "download", [v("path-download")]))
        let saved : V = wait(() => {
          call(h, "download", [v("downloads"), v(".layout.json")])
        })
        let link : V = @host.checked(() => {
          prop(
            lookup(prop(call(h, "el", [v("path-download")]), "children"), v(0)),
            "href",
          )
        })
        wait(() => call(h, "load", [saved])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(h, "revoked"), "includes", [link]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-selection")]), "textContent"),
            make(global_value("RegExp"), [v("Append 2 through 64"), v("")]),
          ])
        })
        |> ignore
        wait(() => call(h, "reopen", [report])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-status")]), "textContent"),
            make(global_value("RegExp"), [v("choices reopened"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("path-closed")]), "checked"),
            v(true),
          ])
        })
        |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => call(h, "download", [v("path-download")])),
          report,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => call(h, "download", [v("downloads"), v(".layout.json")])),
          saved,
        ])
        |> ignore
        let changed : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [saved])
        })
        @host.checked(() => {
          put(
            prop(lookup(prop(changed, "instances"), v(0)), "source"),
            "text",
            combine(
              prop(
                prop(lookup(prop(changed, "instances"), v(0)), "source"),
                "text",
              ),
              v("# revised identity\n"),
            ),
          )
        })
        |> ignore
        wait(() => call(h, "load", [changed])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [changed],
              ),
              "geometry_sha256",
            ),
            prop(report, "geometry_sha256"),
          ])
        })
        |> ignore
        wait(() => call(h, "reopen", [report])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-status")]), "textContent"),
            make(global_value("RegExp"), [v("does not match"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-selection")]), "textContent"),
            make(global_value("RegExp"), [v("Append 2 through 64"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "pending placement edits, discard/apply, undo/redo, and empty layouts revoke paths and require fresh choices",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let h : V = wait(() => harness(t))
        wait(() => call(h, "load", [])) |> ignore
        @host.checked(() => call(h, "choose", [])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        let link : V = @host.checked(() => {
          prop(
            lookup(prop(call(h, "el", [v("path-download")]), "children"), v(0)),
            "href",
          )
        })
        @host.checked(() => call(h, "input", [v("tx"), v(8)])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(h, "revoked"), "includes", [link]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("path-controls")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-selection")]), "textContent"),
            make(global_value("RegExp"), [v("Append 2 through 64"), v("")]),
          ])
        })
        |> ignore
        let count : V = prop(prop(h, "calls"), "length")
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(h, "calls"), "length"),
            count,
          ])
        })
        |> ignore
        @host.checked(() => call(h, "fire", [v("discard-placement")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("path-controls")]), "disabled"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => call(h, "choose", [])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => call(h, "input", [v("tx"), v(8)])) |> ignore
        wait(() => call(h, "fire", [v("edit-form"), v("submit")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => call(h, "choose", [])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-selection")]), "textContent"),
            make(global_value("RegExp"), [v("panel\\[0\\]: 8, 0, 0 mm"), v("")]),
          ])
        })
        |> ignore
        wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-selection")]), "textContent"),
            make(global_value("RegExp"), [v("Append 2 through 64"), v("")]),
          ])
        })
        |> ignore
        wait(() => call(h, "fire", [v("layout-redo")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        wait(() => {
          call(h, "load", [
            merge([
              obj([]),
              invoke(global_value("structuredClone"), [seed.val]),
              obj([
                (
                  "instances",
                  sequence([
                    invoke(global_value("structuredClone"), [
                      lookup(prop(seed.val, "instances"), v(0)),
                    ]),
                  ]),
                ),
              ]),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => call(h, "choose", [])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        wait(() => call(h, "fire", [v("remove")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("path-controls")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("path-controls")]), "disabled"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-selection")]), "textContent"),
            make(global_value("RegExp"), [v("Append 2 through 64"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "repeat submit is inert; a placement-field interruption prevents a late in-flight response publishing",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let h : V = wait(() => harness(t))
        wait(() => call(h, "load", [])) |> ignore
        @host.checked(() => call(h, "choose", [])) |> ignore
        let held : V = @host.checked(() => call(h, "hold", []))
        let pending : V = @host.checked(() => call(h, "measure", []))
        wait(() => prop(held, "arrived")) |> ignore
        let count : V = prop(prop(h, "calls"), "length")
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(h, "calls"), "length"),
            count,
          ])
        })
        |> ignore
        @host.checked(() => call(h, "input", [v("tx"), v(9)])) |> ignore
        @host.checked(() => call(held, "release", [])) |> ignore
        wait(() => pending) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("path-controls")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-status")]), "textContent"),
            make(global_value("RegExp"), [
              v("Placement fields changed during measurement"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-selection")]), "textContent"),
            make(global_value("RegExp"), [v("Append 2 through 64"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => call(h, "fire", [v("discard-placement")])) |> ignore
        @host.checked(() => call(h, "choose", [])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "closure interruption, failed response, and mismatched identity/provenance/lengths cannot publish downloads",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let h : V = wait(() => harness(t))
        wait(() => call(h, "load", [])) |> ignore
        @host.checked(() => call(h, "choose", [])) |> ignore
        let held : V = @host.checked(() => call(h, "hold", []))
        let pending : V = @host.checked(() => call(h, "measure", []))
        wait(() => prop(held, "arrived")) |> ignore
        @host.checked(() => call(h, "close", [v(true)])) |> ignore
        @host.checked(() => call(held, "release", [])) |> ignore
        wait(() => pending) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-status")]), "textContent"),
            make(global_value("RegExp"), [v("Closure changed"), v("")]),
          ])
        })
        |> ignore
        for
          tamper in entries(
            sequence([
              v(fn(r : V) -> V {
                return put(r, "layout_sha256", call(v("0"), "repeat", [v(64)]))
              }),
              v(fn(r : V) -> V {
                return put(
                  r,
                  "geometry_sha256",
                  call(v("0"), "repeat", [v(64)]),
                )
              }),
              v(fn(r : V) -> V {
                return call(prop(r, "endpoints"), "reverse", [])
              }),
              v(fn(r : V) -> V {
                return put(
                  lookup(prop(r, "endpoints"), v(0)),
                  "source_sha256",
                  call(v("0"), "repeat", [v(64)]),
                )
              }),
              v(fn(r : V) -> V {
                return put(
                  prop(lookup(prop(r, "endpoints"), v(0)), "coordinates_mm"),
                  string(v(0)),
                  combine(
                    lookup(
                      prop(lookup(prop(r, "endpoints"), v(0)), "coordinates_mm"),
                      v(0),
                    ),
                    v(1),
                  ),
                )
              }),
              v(fn(r : V) -> V {
                return put(
                  prop(
                    prop(lookup(prop(r, "endpoints"), v(0)), "transform"),
                    "translation_mm",
                  ),
                  string(v(0)),
                  combine(
                    lookup(
                      prop(
                        prop(lookup(prop(r, "endpoints"), v(0)), "transform"),
                        "translation_mm",
                      ),
                      v(0),
                    ),
                    v(1),
                  ),
                )
              }),
              v(fn(r : V) -> V {
                return put(
                  lookup(prop(r, "segments"), v(0)),
                  "length_mm",
                  combine(
                    prop(lookup(prop(r, "segments"), v(0)), "length_mm"),
                    v(1),
                  ),
                )
              }),
              v(fn(r : V) -> V {
                return put(
                  lookup(prop(r, "segments"), v(1)),
                  "cumulative_length_mm",
                  combine(
                    prop(
                      lookup(prop(r, "segments"), v(1)),
                      "cumulative_length_mm",
                    ),
                    v(1),
                  ),
                )
              }),
              v(fn(r : V) -> V {
                return put(
                  r,
                  "total_length_mm",
                  combine(prop(r, "total_length_mm"), v(1)),
                )
              }),
              v(fn(r : V) -> V { return put(r, "closed", v(false)) }),
              v(fn(r : V) -> V { return put(r, "physical_authority", v(true)) }),
              v(fn(r : V) -> V { return put(r, "endpoints", absent) }),
            ]),
          ) {
          @host.checked(() => put(prop(h, "state"), "tamper", tamper)) |> ignore
          wait(() => call(h, "measure", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(call(h, "el", [v("path-status")]), "textContent"),
              make(global_value("RegExp"), [v("does not match"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(call(h, "el", [v("path-download")]), "children"),
                "length",
              ),
              v(0),
            ])
          })
          |> ignore
        }
        @host.checked(() => put(prop(h, "state"), "tamper", absent)) |> ignore
        @host.checked(() => put(prop(h, "state"), "fail", v(true))) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-status")]), "textContent"),
            make(global_value("RegExp"), [v("service interrupted"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => put(prop(h, "state"), "fail", v(false))) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "invalid selections, path bounds and invalid saved reports fail locally without losing applied layout",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let h : V = wait(() => harness(t))
        wait(() => call(h, "load", [])) |> ignore
        let saved : V = wait(() => {
          call(h, "download", [v("downloads"), v(".layout.json")])
        })
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-status")]), "textContent"),
            make(global_value("RegExp"), [v("2 through 64"), v("")]),
          ])
        })
        |> ignore
        for
          value in entries(
            sequence([v(""), v("-1"), v("0.5"), v("6"), v("no")]),
          ) {
          @host.checked(() => {
            call(h, "input", [v("path-instance"), v("panel"), v("change")])
          })
          |> ignore
          @host.checked(() => call(h, "input", [v("path-vertex"), value]))
          |> ignore
          @host.checked(() => call(h, "fire", [v("path-add")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(call(h, "el", [v("path-status")]), "textContent"),
              make(global_value("RegExp"), [v("valid zero-based"), v("")]),
            ])
          })
          |> ignore
        }
        @host.checked(() => {
          call(h, "choose", [
            call(global_value("Array"), "from", [
              obj([("length", v(64))]),
              v(fn() -> V { return v(0) }),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => call(h, "append", [v(1)])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-status")]), "textContent"),
            make(global_value("RegExp"), [v("limited to 64"), v("")]),
          ])
        })
        |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => call(h, "download", [v("path-download")])),
            "endpoint_count",
          ),
          v(64),
        ])
        |> ignore
        for
          report in entries(
            sequence([
              obj([]),
              absent,
              obj([("endpoints", sequence([])), ("closed", v(false))]),
              obj([
                ("endpoints", sequence([absent, absent])),
                ("closed", v(false)),
              ]),
            ]),
          ) {
          wait(() => call(h, "reopen", [report])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(call(h, "el", [v("path-status")]), "textContent"),
              make(global_value("RegExp"), [v("unavailable"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(call(h, "el", [v("path-download")]), "children"),
                "length",
              ),
              v(0),
            ])
          })
          |> ignore
        }
        @host.checked(() => {
          put(
            call(h, "el", [v("path-file")]),
            "files",
            sequence([
              obj([
                (
                  "size",
                  combine(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "PATH_MAX_OBSERVATION_BYTES",
                    ),
                    v(1),
                  ),
                ),
                ("text", v(fn() -> V { promise(() => { return v("{}") }) })),
              ]),
            ]),
          )
        })
        |> ignore
        wait(() => call(h, "fire", [v("path-open")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-status")]), "textContent"),
            make(global_value("RegExp"), [v("1000000"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(
            call(h, "el", [v("path-file")]),
            "files",
            sequence([
              obj([
                ("size", v(2)),
                (
                  "text",
                  v(fn() -> V { promise(() => { return v("{broken") }) }),
                ),
              ]),
            ]),
          )
        })
        |> ignore
        wait(() => call(h, "fire", [v("path-open")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("path-status")]), "textContent"),
            make(global_value("RegExp"), [v("unavailable"), v("")]),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => call(h, "download", [v("downloads"), v(".layout.json")])),
          saved,
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "path and existing distance/angle observations remain independent; unapplied preview hides path overlays",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let h : V = wait(() => harness(t))
        wait(() => call(h, "load", [])) |> ignore
        @host.checked(() => call(h, "choose", [])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        for
          element_12882 in entries(
            sequence([sequence([v("a"), v(0)]), sequence([v("b"), v(1)])]),
          ) {
          let group_12882 : V = element_12882
          let side : V = opt(group_12882, "0")
          let index : V = opt(group_12882, "1")
          @host.checked(() => {
            put(
              call(h, "el", [v("measure-" + string(side) + "-instance")]),
              "value",
              v("panel"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              call(h, "el", [v("measure-" + string(side) + "-vertex")]),
              "value",
              invoke(global_value("String"), [index]),
            )
          })
          |> ignore
        }
        wait(() => call(h, "fire", [v("measure-form"), v("submit")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("measure-status")]), "textContent"),
            make(global_value("RegExp"), [v("Euclidean distance: 3 mm"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        for
          element_13196 in entries(
            sequence([
              sequence([v("a"), v(0)]),
              sequence([v("b"), v(1)]),
              sequence([v("c"), v(2)]),
            ]),
          ) {
          let group_13196 : V = element_13196
          let side : V = opt(group_13196, "0")
          let index : V = opt(group_13196, "1")
          @host.checked(() => {
            call(h, "input", [
              v("angle-" + string(side) + "-instance"),
              v("panel"),
              v("change"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(h, "input", [v("angle-" + string(side) + "-vertex"), index])
          })
          |> ignore
        }
        wait(() => call(h, "fire", [v("angle-form"), v("submit")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("angle-status")]), "textContent"),
            make(global_value("RegExp"), [v("90 degrees"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        for
          id in entries(
            sequence([
              v("fit-envelope-x"),
              v("fit-envelope-y"),
              v("fit-envelope-z"),
            ]),
          ) {
          @host.checked(() => call(h, "input", [id, v(100)])) |> ignore
        }
        wait(() => call(h, "fire", [v("fit-envelope-form"), v("submit")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              !truthy(
                call(prop(h, "draw"), "some", [
                  v(fn(row : V) -> V {
                    return then_value(v(same(lookup(row, v(0)), v("text"))), () => {
                      call(
                        invoke(global_value("String"), [lookup(row, v(1))]),
                        "startsWith",
                        [v("Path ")],
                      )
                    })
                  }),
                ]),
              ),
            ),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("path-download")]), "children"),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => call(h, "fire", [v("fit-envelope-cancel")]))
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(h, "draw"), "some", [
              v(fn(row : V) -> V {
                return v(same(lookup(row, v(1)), v("Path 1")))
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
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "high valid selected-part and endpoint counts download and reopen the exact pretty-printed Blob without provenance loss",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let h : V = wait(() => harness(t))
        for count in entries(sequence([v(128), v(256)])) {
          let ids : V = @host.checked(() => {
            call(global_value("Array"), "from", [
              obj([("length", count)]),
              v(fn(__value : V, i : V) -> V { return v("object-" + string(i)) }),
            ])
          })
          let source : V = @host.checked(() => {
            combine(
              v("v 0 0 0\nv 1 0 0\nv 0 1 0\nf 1 2 3\n"),
              call(
                call(global_value("Array"), "from", [
                  obj([("length", v(number(count) - 1.0))]),
                  v(fn(__value : V, i : V) -> V {
                    return v("o p" + string(combine(i, v(1))) + "\nf 1 2 3\n")
                  }),
                ]),
                "join",
                [v("")],
              ),
            )
          })
          let layout : V = obj([
            ("contract_id", prop(seed.val, "contract_id")),
            ("name", v("high-count-" + string(count))),
            (
              "instances",
              sequence([
                obj([
                  ("id", v("panel")),
                  (
                    "source",
                    obj([
                      ("input_format", v("obj")),
                      ("units", v("mm")),
                      ("text", source),
                      ("part_ids", ids),
                    ]),
                  ),
                  ("transform", obj([])),
                ]),
              ]),
            ),
          ])
          wait(() => call(h, "load", [layout])) |> ignore
          @host.checked(() => {
            call(h, "choose", [
              call(global_value("Array"), "from", [
                obj([("length", v(64))]),
                v(fn(__value : V, i : V) -> V { return v(number(i).mod(3.0)) }),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => call(h, "close", [v(true)])) |> ignore
          wait(() => call(h, "measure", [])) |> ignore
          let link : V = @host.checked(() => {
            lookup(prop(call(h, "el", [v("path-download")]), "children"), v(0))
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              link,
              prop(call(h, "el", [v("path-status")]), "textContent"),
            ])
          })
          |> ignore
          let blob : V = @host.checked(() => {
            call(prop(h, "blobs"), "get", [prop(link, "href")])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              v(number(prop(blob, "size")) > 200000.0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              v(
                number(prop(blob, "size")) <=
                number(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "PATH_MAX_OBSERVATION_BYTES",
                  ),
                ),
              ),
            ])
          })
          |> ignore
          let report : V = call(global_value("JSON"), "parse", [
            wait(() => call(blob, "text", [])),
          ])
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(report, "endpoints"), "length"),
              v(64),
            ])
          })
          |> ignore
          for endpoint in entries(prop(report, "endpoints")) {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [prop(prop(endpoint, "selection"), "part_ids"), ids],
              )
            })
            |> ignore
          }
          let saved : V = wait(() => {
            call(h, "download", [v("downloads"), v(".layout.json")])
          })
          wait(() => call(h, "load", [saved])) |> ignore
          @host.checked(() => {
            put(call(h, "el", [v("path-file")]), "files", sequence([blob]))
          })
          |> ignore
          wait(() => call(h, "fire", [v("path-open")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(call(h, "el", [v("path-status")]), "textContent"),
              make(global_value("RegExp"), [v("choices reopened"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(call(h, "el", [v("path-download")]), "children"),
                "length",
              ),
              v(0),
            ])
          })
          |> ignore
          wait(() => call(h, "measure", [])) |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [wait(() => call(h, "download", [v("path-download")])), report],
          )
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                call(prop(h, "blobs"), "get", [
                  prop(
                    lookup(
                      prop(call(h, "el", [v("path-download")]), "children"),
                      v(0),
                    ),
                    "href",
                  ),
                ]),
                "size",
              ),
              prop(blob, "size"),
            ])
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
