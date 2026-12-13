///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  make,
  put,
  lookup,
  truthy,
  string,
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
                      v(!truthy(call(url, "endsWith", [v("/defects")])))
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
                      v("Defect service interrupted"),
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
      ("measure", v(fn() -> V { return invoke(fire, [v("defect-inspect")]) })),
      (
        "select",
        v(fn(id : V) -> V {
          invoke(input, [v("selected"), id, v("change")]) |> ignore
          undef()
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
      "real route + served selection UI locates original OBJ edges, highlights chosen edge and exports annotated sibling",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let h : V = wait(() => harness(t))
        wait(() => call(h, "load", [])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        let report : V = wait(() => {
          call(h, "download", [v("defect-download"), v(".json")])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "instance_id"),
            v("panel"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "defect_count"),
            v(4),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              report,
              call(global_value("JSON"), "parse", [
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_7"),
                        "locateReferenceDefects",
                      ),
                      [prop(call(prop(h, "calls"), "at", [v(-1.0)]), "input")],
                    ),
                    "exports",
                  ),
                  "json",
                ),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                lookup(
                  prop(lookup(prop(report, "defects"), v(0)), "uses"),
                  v(0),
                ),
                "source_locator",
              ),
              "line",
            ),
            v(7),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(
                  lookup(
                    prop(lookup(prop(report, "defects"), v(0)), "uses"),
                    v(0),
                  ),
                  "source_locator",
                ),
                "obj_vertex_numbers",
              ),
              sequence([v(1), v(2)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(h, "input", [v("defect-edge"), v("E3"), v("change")])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("defect-detail")]), "textContent"),
            make(global_value("RegExp"), [v("\"id\": \"E3\""), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(h, "draw"), "some", [
              v(fn(r : V) -> V {
                return then_value(v(same(lookup(r, v(0)), v("line"))), () => {
                  v(same(call(r, "at", [v(-1.0)]), v("#ffffff")))
                })
              }),
            ]),
          ])
        })
        |> ignore
        let link : V = @host.checked(() => {
          call(
            prop(call(h, "el", [v("defect-download")]), "children"),
            "find",
            [
              v(fn(a : V) -> V {
                return call(prop(a, "download"), "endsWith", [v(".svg")])
              }),
            ],
          )
        })
        let svg : V = wait(() => {
          call(call(prop(h, "blobs"), "get", [prop(link, "href")]), "text", [])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            svg,
            make(global_value("RegExp"), [v("data-defect-id=\"E3\""), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            svg,
            make(global_value("RegExp"), [
              v("original OBJ face 0, line 7"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            svg,
            make(global_value("RegExp"), [prop(report, "source_sha256")]),
          ])
        })
        |> ignore
        let saved : V = wait(() => {
          call(h, "download", [v("downloads"), v(".layout.json")])
        })
        wait(() => call(h, "load", [saved])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("defect-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => call(h, "download", [v("defect-download"), v(".json")])),
          report,
        ])
        |> ignore
        @host.checked(() => call(h, "select", [v("other")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("defect-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => call(h, "download", [v("defect-download"), v(".json")])),
            "instance_id",
          ),
          v("other"),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "selection, dirty placement, undo and removal invalidate reports; failed/mismatched and stale requests do not publish",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let h : V = wait(() => harness(t))
        wait(() => call(h, "load", [])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        let old : V = @host.checked(() => {
          prop(
            lookup(
              prop(call(h, "el", [v("defect-download")]), "children"),
              v(0),
            ),
            "href",
          )
        })
        @host.checked(() => call(h, "input", [v("tx"), v(8)])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(h, "revoked"), "includes", [old]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("defect-controls")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("defect-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => call(h, "fire", [v("discard-placement")])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => call(h, "input", [v("tx"), v(8)])) |> ignore
        wait(() => call(h, "fire", [v("edit-form"), v("submit")])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          lookup(
            prop(
              prop(
                wait(() => {
                  call(h, "download", [v("defect-download"), v(".json")])
                }),
                "transform",
              ),
              "translation_mm",
            ),
            v(0),
          ),
          v(8),
        ])
        |> ignore
        wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("defect-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        for
          tamper in entries(
            sequence([
              v(fn(r : V) -> V { return put(r, "layout_sha256", v("bad")) }),
              v(fn(r : V) -> V { return put(r, "geometry_sha256", v("bad")) }),
              v(fn(r : V) -> V { return put(r, "source_sha256", v("bad")) }),
              v(fn(r : V) -> V { return put(r, "instance_id", v("other")) }),
              v(fn(r : V) -> V { return put(r, "physical_authority", v(true)) }),
            ]),
          ) {
          @host.checked(() => put(prop(h, "state"), "tamper", tamper)) |> ignore
          wait(() => call(h, "measure", [])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(call(h, "el", [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("does not match"), v("")]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(call(h, "el", [v("defect-download")]), "children"),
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
            prop(call(h, "el", [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("interrupted"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => put(prop(h, "state"), "fail", v(false))) |> ignore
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
              prop(call(h, "el", [v("defect-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("defect-controls")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => call(h, "fire", [v("discard-placement")])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        wait(() => call(h, "fire", [v("remove")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("defect-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        wait(() => call(h, "fire", [v("remove")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("defect-controls")]), "disabled"),
            v(true),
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
