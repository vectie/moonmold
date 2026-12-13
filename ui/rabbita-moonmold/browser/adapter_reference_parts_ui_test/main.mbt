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
  combine,
  obj,
  merge,
  sequence,
  entries,
  default_value,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
let text : Ref[V] = Ref(undef())

///|
let sha : Ref[V] = Ref(undef())

///|
let event : Ref[V] = Ref(undef())

///|
let file : Ref[V] = Ref(undef())

///|
let deferred : Ref[V] = Ref(undef())

///|
fn controller(t : V) -> V {
  promise(() => {
    let server : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "createOperatorServer"), [
        obj([
          (
            "workspaceRoot",
            invoke(prop(prop(api_bindings, "dependency_2"), "fileURLToPath"), [
              make(global_value("URL"), [
                v(".."),
                prop(prop(api_bindings, "meta"), "url"),
              ]),
            ]),
          ),
        ]),
      ])
    })
    wait(() => {
      make(global_value("Promise"), [
        v(fn(resolve : V, reject : V) -> V {
          call(server, "once", [v("error"), reject]) |> ignore
          call(server, "listen", [v(0), v("127.0.0.1"), resolve]) |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(t, "after", [
        v(fn() -> V {
          return make(global_value("Promise"), [
            v(fn(resolve : V) -> V {
              call(server, "close", [resolve]) |> ignore
              call(server, "closeAllConnections", []) |> ignore
              undef()
            }),
          ])
        }),
      ])
    })
    |> ignore
    let base : V = @host.checked(() => {
      v("http://127.0.0.1:" + string(prop(call(server, "address", []), "port")))
    })
    let response : V = wait(() => {
      invoke(global_value("fetch"), [v(string(base) + "/reference-mesh")])
    })
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(response, "status"),
        v(200),
      ])
    })
    |> ignore
    let html : V = wait(() => call(response, "text", []))
    let elements : V = @host.checked(() => make(global_value("Map"), []))
    let blobs : V = @host.checked(() => make(global_value("Map"), []))
    let revoked : V = @host.checked(() => make(global_value("Set"), []))
    let calls : V = sequence([])
    let mut serial : V = v(0)
    let mut pause : V = undef()
    fn element(id : V) -> V {
      if truthy(v(!truthy(call(elements, "has", [id])))) {
        call(elements, "set", [
          id,
          obj([
            ("value", v("0")),
            ("checked", v(false)),
            ("disabled", v(false)),
            ("hidden", v(false)),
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
              @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                // DOM children belong to the harness realm even when invoked by the VM.
                let children : V = call(global_value("Array"), "from", [
                  args_list,
                ])
                put(receiver, "children", children) |> ignore
                undef()
              }),
            ),
            (
              "append",
              @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                let child : V = @host.prop(args_list, "0")
                call(prop(receiver, "children"), "push", [child]) |> ignore
                undef()
              }),
            ),
            (
              "removeAttribute",
              @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                let name : V = @host.prop(args_list, "0")
                call(global_value("Reflect"), "deleteProperty", [
                  receiver,
                  v(string(name)),
                ])
                |> ignore
                undef()
              }),
            ),
            ("setPointerCapture", v(fn() -> V { undef() })),
          ]),
        ])
        |> ignore
      }
      return call(elements, "get", [id])
    }
    @host.checked(() => {
      put(
        element(v("preview")),
        "getContext",
        v(fn() -> V {
          return obj([
            ("clearRect", v(fn() -> V { undef() })),
            ("beginPath", v(fn() -> V { undef() })),
            ("moveTo", v(fn() -> V { undef() })),
            ("lineTo", v(fn() -> V { undef() })),
            ("stroke", v(fn() -> V { undef() })),
            ("fillText", v(fn() -> V { undef() })),
          ])
        }),
      )
    })
    |> ignore
    @host.checked(() => put(element(v("preview")), "width", v(1000))) |> ignore
    @host.checked(() => put(element(v("preview")), "height", v(400))) |> ignore
    @host.checked(() => put(element(v("units")), "value", v("cm"))) |> ignore
    @host.checked(() => put(element(v("scale")), "value", v("1"))) |> ignore
    @host.checked(() => put(element(v("yaw")), "value", v("35"))) |> ignore
    @host.checked(() => put(element(v("pitch")), "value", v("25"))) |> ignore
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
              ("getElementById", v(element)),
              (
                "querySelector",
                v(fn() -> V { return element(v("import-button")) }),
              ),
              (
                "createElement",
                v(fn(tag : V) -> V { return obj([("tagName", tag)]) }),
              ),
            ]),
          ),
          ("Blob", global_value("Blob")),
          ("TextDecoder", global_value("TextDecoder")),
          ("btoa", global_value("btoa")),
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
                  call(revoked, "add", [url]) |> ignore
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
                        "body",
                        call(global_value("JSON"), "parse", [
                          prop(options, "body"),
                        ]),
                      ),
                    ]),
                  ])
                })
                |> ignore
                let gate : V = pause
                @host.checked(() => {
                  pause = undef()
                  pause
                })
                |> ignore
                if truthy(gate) {
                  @host.checked(() => call(prop(gate, "started"), "resolve", []))
                  |> ignore
                  wait(() => prop(prop(gate, "release"), "promise")) |> ignore
                }
                return @host.checked(() => {
                  invoke(global_value("fetch"), [combine(base, url), options])
                })
              })
            }),
          ),
        ]),
      ]
      @host.checked(() => {
        invoke(
          prop(prop(api_bindings, "dependency_3"), "runInNewContext"),
          arguments,
        )
      })
    })
    |> ignore
    let downloaded_text : V = v(fn(arg_0 : V, arg_1 : V) -> V {
      promise(() => {
        let id : V = default_value(arg_0, () => v("downloads"))
        let index : V = default_value(arg_1, () => v(0))
        return @host.checked(() => {
          call(
            call(blobs, "get", [
              prop(lookup(prop(element(id), "children"), index), "href"),
            ]),
            "text",
            [],
          )
        })
      })
    })
    return obj([
      ("element", v(element)),
      ("calls", calls),
      ("revoked", revoked),
      ("html", html),
      (
        "import",
        v(fn(arg_0 : V, arg_1 : V) -> V {
          promise(() => {
            let contents : V = default_value(arg_0, () => text.val)
            let name : V = default_value(arg_1, () => v("parts.obj"))
            @host.checked(() => {
              put(
                element(v("file")),
                "files",
                sequence([invoke(file.val, [name, contents])]),
              )
            })
            |> ignore
            wait(() => {
              call(prop(element(v("import-form")), "handlers"), "submit", [
                event.val,
              ])
            })
            |> ignore
            undef()
          })
        }),
      ),
      (
        "choose",
        v(fn(ids : V) -> V {
          for option in entries(prop(element(v("part-list")), "children")) {
            put(
              option,
              "selected",
              call(ids, "includes", [prop(option, "value")]),
            )
            |> ignore
          }
          call(prop(element(v("part-list")), "handlers"), "change", [])
          |> ignore
          undef()
        }),
      ),
      (
        "click",
        v(fn(id : V) -> V {
          return call(prop(element(id), "handlers"), "click", [])
        }),
      ),
      (
        "submit",
        v(fn(id : V) -> V {
          return call(prop(element(id), "handlers"), "submit", [event.val])
        }),
      ),
      (
        "json",
        v(fn(arg_0 : V) -> V {
          promise(() => {
            let id : V = default_value(arg_0, () => v("downloads"))
            return call(global_value("JSON"), "parse", [
              wait(() => invoke(downloaded_text, [id])),
            ])
          })
        }),
      ),
      ("downloadedText", downloaded_text),
      (
        "post",
        v(fn(route : V, body : V) -> V {
          promise(() => {
            let result_value : V = wait(() => {
              invoke(global_value("fetch"), [
                v(string(base) + "/api/" + string(route)),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [body])),
                ]),
              ])
            })
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(result_value, "status"),
              v(200),
              wait(() => call(call(result_value, "clone", []), "text", [])),
            ])
            |> ignore
            return @host.checked(() => call(result_value, "json", []))
          })
        }),
      ),
      (
        "pauseNextRequest",
        v(fn() -> V {
          ({
            pause = obj([
              ("started", invoke(deferred.val, [])),
              ("release", invoke(deferred.val, [])),
            ])
            pause
          })
          |> ignore
          return pause
        }),
      ),
    ])
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  text.val = combine(
    v("﻿"),
    call(
      sequence([
        v("# Named reference"),
        v("v 0 0 0"),
        v("v 2 0 0"),
        v("v 2 2 0"),
        v("v 0 2 0"),
        v("v 10 0 0"),
        v("v 11 0 0"),
        v("v 10 1 0"),
        v("v 99 99 99"),
        v("o Panel café <safe>"),
        v("g skin shell"),
        v("f 1 2 3 4"),
        v("o Panel café <safe>"),
        v("g tail"),
        v("f 5 6 7"),
        v("g skin"),
        v("f 1 3 4"),
        v(""),
      ]),
      "join",
      [v("\r\n")],
    ),
  )
  sha.val = v(fn(value : V) -> V {
    return call(
      call(
        invoke(prop(prop(api_bindings, "dependency_1"), "createHash"), [
          v("sha256"),
        ]),
        "update",
        [value],
      ),
      "digest",
      [v("hex")],
    )
  })
  event.val = obj([("preventDefault", v(fn() -> V { undef() }))])
  file.val = v(fn(name : V, contents : V) -> V {
    let bytes : V = if truthy(
        call(global_value("Buffer"), "isBuffer", [contents]),
      ) {
      contents
    } else {
      call(global_value("Buffer"), "from", [contents])
    }
    return obj([
      ("name", name),
      ("size", prop(bytes, "length")),
      (
        "text",
        v(fn() -> V {
          promise(() => {
            return @host.checked(() => call(bytes, "toString", [v("utf8")]))
          })
        }),
      ),
      (
        "arrayBuffer",
        v(fn() -> V {
          promise(() => {
            return @host.checked(() => {
              prop(call(global_value("Uint8Array"), "from", [bytes]), "buffer")
            })
          })
        }),
      ),
    ])
  })
  deferred.val = v(fn() -> V {
    let mut resolve : V = undef()
    let promise_value : V = make(global_value("Promise"), [
      v(fn(done : V) -> V {
        ({
          resolve = done
          resolve
        })
        |> ignore
        undef()
      }),
    ])
    return obj([("promise", promise_value), ("resolve", resolve)])
  })
  invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
    v(
      "served picker extracts overlapping occurrences once, places only selected geometry, resets and restores full source",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let ui : V = wait(() => controller(t))
        let el : V = prop(ui, "element")
        wait(() => call(ui, "import", [])) |> ignore
        let whole : V = wait(() => call(ui, "json", []))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(whole, "vertex_count"),
            v(8),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(whole, "triangle_count"),
            v(4),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(whole, "source_sha256"),
            invoke(sha.val, [text.val]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(whole, "source"), "text"),
            text.val,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(invoke(el, [v("downloads")]), "children"), "length"),
            v(3),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("parts-controls")]), "hidden"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("parts-controls")]), "disabled"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(invoke(el, [v("part-list")]), "children"), "length"),
            v(6),
          ])
        })
        |> ignore
        let panels : V = @host.checked(() => {
          call(prop(invoke(el, [v("part-list")]), "children"), "filter", [
            v(fn(option : V) -> V {
              return call(prop(option, "textContent"), "includes", [
                v("object: Panel café <safe>"),
              ])
            }),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(panels, "length"),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(lookup(panels, v(0)), "textContent"),
              prop(lookup(panels, v(1)), "textContent"),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(ui, "html"),
            make(global_value("RegExp"), [v("<label for=\"part-list\">"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(ui, "html"),
            make(global_value("RegExp"), [v("id=\"part-list\" multiple"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("extract-parts")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(ui, "choose", [sequence([v("object-1"), v("group-1")])])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(invoke(el, [v("parts-status")]), "textContent"),
            make(global_value("RegExp"), [
              v("2 occurrence\\(s\\) selected · 1 unique source face\\(s\\)"),
              v(""),
            ]),
          ])
        })
        |> ignore
        wait(() => call(ui, "click", [v("extract-parts")])) |> ignore
        let selected : V = wait(() => call(ui, "json", []))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(selected, "vertex_count"),
            v(4),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(selected, "triangle_count"),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(selected, "selection"), "part_ids"),
              sequence([v("object-1"), v("group-1")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(selected, "bounds"), "size"),
              sequence([v(20), v(20), v(0)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(selected, "source_sha256"),
            prop(whole, "source_sha256"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(selected, "obj_parts"), prop(whole, "obj_parts")],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("restore-source")]), "disabled"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(invoke(el, [v("downloads")]), "children"), "length"),
            v(3),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(invoke(el, [v("source-downloads")]), "children"),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        let saved : V = wait(() => call(ui, "json", [v("source-downloads")]))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(saved, "text"),
            text.val,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(saved, "units"),
            v("cm"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(saved, "part_ids"), sequence([v("object-1"), v("group-1")])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("source-help")]), "hidden"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => put(invoke(el, [v("scale")]), "value", v("2")))
        |> ignore
        @host.checked(() => put(invoke(el, [v("tx")]), "value", v("7")))
        |> ignore
        wait(() => call(ui, "submit", [v("edit-form")])) |> ignore
        let edited : V = wait(() => call(ui, "json", []))
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(prop(edited, "bounds"), "min"), sequence([v(7), v(0), v(0)])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(edited, "bounds"), "size"),
              sequence([v(40), v(40), v(0)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(edited, "source"), saved],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(edited, "triangle_count"),
            v(2),
          ])
        })
        |> ignore
        let derived : V = wait(() => {
          call(ui, "downloadedText", [v("downloads"), v(1)])
        })
        let layout : V = wait(() => {
          call(ui, "post", [
            v("reference-layout/compose"),
            obj([
              ("contract_id", v("moonmold.reference-layout.v1")),
              ("name", v("picked-layout")),
              (
                "instances",
                sequence([
                  obj([
                    ("id", v("picked")),
                    (
                      "source",
                      obj([
                        ("input_format", v("obj")),
                        ("text", derived),
                        ("units", v("mm")),
                        ("name", v("picked")),
                      ]),
                    ),
                  ]),
                ]),
              ),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(layout, "triangle_count"),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(layout, "vertices"), prop(edited, "vertices")],
          )
        })
        |> ignore
        @host.checked(() => {
          put(invoke(el, [v("section-axis")]), "value", v("x"))
        })
        |> ignore
        @host.checked(() => {
          put(invoke(el, [v("section-position")]), "value", v("27"))
        })
        |> ignore
        wait(() => call(ui, "submit", [v("section-form")])) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
          v(
            number(
              prop(
                wait(() => call(ui, "json", [v("section-downloads")])),
                "segment_count",
              ),
            ) >
            0.0,
          ),
        ])
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(call(prop(ui, "calls"), "at", [v(-1.0)]), "body"),
                "part_ids",
              ),
              prop(saved, "part_ids"),
            ],
          )
        })
        |> ignore
        wait(() => call(ui, "click", [v("reset")])) |> ignore
        let reset : V = wait(() => call(ui, "json", []))
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(reset, "selection"), "part_ids"),
              prop(saved, "part_ids"),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(reset, "vertices"), prop(selected, "vertices")],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("scale")]), "value"),
            v("1"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("tx")]), "value"),
            v("0"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(invoke(el, [v("section-downloads")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        wait(() => call(ui, "click", [v("restore-source")])) |> ignore
        let restored : V = wait(() => call(ui, "json", []))
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(restored, "vertices"), prop(whole, "vertices")],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(restored, "triangles"), prop(whole, "triangles")],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(restored, "selection"),
            undef(),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => call(ui, "json", [v("source-downloads")])),
            "part_ids",
          ),
          undef(),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("restore-source")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(prop(invoke(el, [v("part-list")]), "children"), "some", [
              v(fn(option : V) -> V { return prop(option, "selected") }),
            ]),
            v(false),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
    v(
      "saved selection source reopens with embedded units, restores full original and rejects malformed source without replacing success",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let ui : V = wait(() => controller(t))
        let el : V = prop(ui, "element")
        wait(() => call(ui, "import", [])) |> ignore
        @host.checked(() => call(ui, "choose", [sequence([v("object-2")])]))
        |> ignore
        wait(() => call(ui, "click", [v("extract-parts")])) |> ignore
        let saved : V = wait(() => call(ui, "json", [v("source-downloads")]))
        let expected : V = wait(() => call(ui, "json", []))
        wait(() => call(ui, "click", [v("restore-source")])) |> ignore
        @host.checked(() => put(invoke(el, [v("units")]), "value", v("m")))
        |> ignore
        @host.checked(() => {
          put(
            invoke(el, [v("source-file")]),
            "files",
            sequence([
              invoke(file.val, [
                v("selection.json"),
                call(global_value("JSON"), "stringify", [saved]),
              ]),
            ]),
          )
        })
        |> ignore
        wait(() => call(ui, "submit", [v("source-form")])) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          prop(wait(() => call(ui, "json", [])), "vertices"),
          prop(expected, "vertices"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          prop(prop(wait(() => call(ui, "json", [])), "selection"), "part_ids"),
          sequence([v("object-2")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(wait(() => call(ui, "json", [])), "source_units"),
          v("cm"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => call(ui, "json", [v("source-downloads")])),
          saved,
        ])
        |> ignore
        let old : V = @host.checked(() => {
          prop(invoke(el, [v("downloads")]), "children")
        })
        let source_links : V = @host.checked(() => {
          prop(invoke(el, [v("source-downloads")]), "children")
        })
        for
          payload in entries(
            sequence([
              v("{invalid"),
              call(global_value("JSON"), "stringify", [expected]),
              call(global_value("JSON"), "stringify", [
                merge([obj([]), saved, obj([("part_ids", sequence([]))])]),
              ]),
              call(global_value("JSON"), "stringify", [
                merge([
                  obj([]),
                  saved,
                  obj([("part_ids", sequence([v("unknown")]))]),
                ]),
              ]),
              call(global_value("JSON"), "stringify", [
                merge([
                  obj([]),
                  saved,
                  obj([("part_ids", sequence([v("object-2"), v("object-2")]))]),
                ]),
              ]),
            ]),
          ) {
          @host.checked(() => {
            put(
              invoke(el, [v("source-file")]),
              "files",
              sequence([invoke(file.val, [v("bad.json"), payload])]),
            )
          })
          |> ignore
          wait(() => call(ui, "submit", [v("source-form")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(invoke(el, [v("downloads")]), "children"),
              old,
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(invoke(el, [v("source-downloads")]), "children"),
              source_links,
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(invoke(el, [v("status")]), "textContent"),
              make(global_value("RegExp"), [v("unchanged"), v("")]),
            ])
          })
          |> ignore
        }
        let corrupted : V = @host.checked(() => {
          call(global_value("Buffer"), "from", [
            call(global_value("JSON"), "stringify", [saved]),
          ])
        })
        @host.checked(() => {
          put(
            corrupted,
            string(
              call(corrupted, "indexOf", [
                call(global_value("Buffer"), "from", [v("Named")]),
              ]),
            ),
            v(255),
          )
        })
        |> ignore
        let before_corrupted : V = prop(prop(ui, "calls"), "length")
        @host.checked(() => {
          put(
            invoke(el, [v("source-file")]),
            "files",
            sequence([invoke(file.val, [v("corrupted.source.json"), corrupted])]),
          )
        })
        |> ignore
        wait(() => call(ui, "submit", [v("source-form")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(ui, "calls"), "length"),
            before_corrupted,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("downloads")]), "children"),
            old,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("source-downloads")]), "children"),
            source_links,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(invoke(el, [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("unchanged"), v("")]),
          ])
        })
        |> ignore
        wait(() => call(ui, "click", [v("restore-source")])) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(wait(() => call(ui, "json", [])), "vertex_count"),
          v(8),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(prop(wait(() => call(ui, "json", [])), "source"), "text"),
          text.val,
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
    v(
      "empty/failed selections and failed edits/imports retain last successful geometry, source and download URLs",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let ui : V = wait(() => controller(t))
        let el : V = prop(ui, "element")
        wait(() => call(ui, "import", [])) |> ignore
        @host.checked(() => call(ui, "choose", [sequence([v("group-3")])]))
        |> ignore
        wait(() => call(ui, "click", [v("extract-parts")])) |> ignore
        @host.checked(() => put(invoke(el, [v("tx")]), "value", v("15")))
        |> ignore
        wait(() => call(ui, "submit", [v("edit-form")])) |> ignore
        let old : V = @host.checked(() => {
          prop(invoke(el, [v("downloads")]), "children")
        })
        let source_links : V = @host.checked(() => {
          prop(invoke(el, [v("source-downloads")]), "children")
        })
        let saved : V = wait(() => call(ui, "json", [v("source-downloads")]))
        let revoked : V = prop(prop(ui, "revoked"), "size")
        let count : V = prop(prop(ui, "calls"), "length")
        @host.checked(() => call(ui, "choose", [sequence([])])) |> ignore
        wait(() => call(ui, "click", [v("extract-parts")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(ui, "calls"), "length"),
            count,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("downloads")]), "children"),
            old,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(invoke(el, [v("status")]), "textContent"),
            make(global_value("RegExp"), [v("Choose at least one"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(invoke(el, [v("part-list")]), "children"), "push", [
            obj([
              ("value", v("missing-part")),
              ("selected", v(false)),
              ("textContent", v("invalid")),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => call(ui, "choose", [sequence([v("missing-part")])]))
        |> ignore
        wait(() => call(ui, "click", [v("extract-parts")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(invoke(el, [v("status")]), "textContent"),
            make(global_value("RegExp"), [
              v("Unknown or empty OBJ part ID"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("downloads")]), "children"),
            old,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("source-downloads")]), "children"),
            source_links,
          ])
        })
        |> ignore
        @host.checked(() => put(invoke(el, [v("scale")]), "value", v("-1")))
        |> ignore
        wait(() => call(ui, "submit", [v("edit-form")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("downloads")]), "children"),
            old,
          ])
        })
        |> ignore
        wait(() => call(ui, "import", [v("o malformed\nf 1 2 3")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("downloads")]), "children"),
            old,
          ])
        })
        |> ignore
        wait(() => {
          call(ui, "import", [
            call(global_value("Buffer"), "from", [
              sequence([v(255), v(254), v(65)]),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("downloads")]), "children"),
            old,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("source-downloads")]), "children"),
            source_links,
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => call(ui, "json", [v("source-downloads")])),
          saved,
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(ui, "revoked"), "size"),
            revoked,
          ])
        })
        |> ignore
        wait(() => call(ui, "click", [v("reset")])) |> ignore
        let reset : V = wait(() => call(ui, "json", []))
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(reset, "selection"), "part_ids"),
              sequence([v("group-3")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(prop(reset, "bounds"), "min"), sequence([v(100), v(0), v(0)])],
          )
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
    v(
      "busy imports/extractions freeze selection and snapshot source units; repeated clicks cannot corrupt committed source",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let ui : V = wait(() => controller(t))
        let el : V = prop(ui, "element")
        wait(() => call(ui, "import", [])) |> ignore
        @host.checked(() => call(ui, "choose", [sequence([v("object-1")])]))
        |> ignore
        let gate : V = @host.checked(() => call(ui, "pauseNextRequest", []))
        let extracting : V = @host.checked(() => {
          call(ui, "click", [v("extract-parts")])
        })
        wait(() => prop(prop(gate, "started"), "promise")) |> ignore
        let count : V = prop(prop(ui, "calls"), "length")
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("parts-controls")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("file")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("units")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("open-source")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("edits")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => call(ui, "choose", [sequence([v("object-2")])]))
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(
                call(prop(invoke(el, [v("part-list")]), "children"), "filter", [
                  v(fn(option : V) -> V { return prop(option, "selected") }),
                ]),
                "map",
                [v(fn(option : V) -> V { return prop(option, "value") })],
              ),
              sequence([v("object-1")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => put(invoke(el, [v("scale")]), "value", v("3")))
        |> ignore
        wait(() => call(ui, "click", [v("extract-parts")])) |> ignore
        wait(() => call(ui, "click", [v("restore-source")])) |> ignore
        wait(() => call(ui, "click", [v("reset")])) |> ignore
        wait(() => call(ui, "click", [v("fit")])) |> ignore
        wait(() => call(ui, "submit", [v("edit-form")])) |> ignore
        wait(() => call(ui, "submit", [v("import-form")])) |> ignore
        wait(() => call(ui, "submit", [v("source-form")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(ui, "calls"), "length"),
            count,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("scale")]), "value"),
            v("3"),
          ])
        })
        |> ignore
        @host.checked(() => call(prop(gate, "release"), "resolve", []))
        |> ignore
        wait(() => extracting) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          prop(prop(wait(() => call(ui, "json", [])), "selection"), "part_ids"),
          sequence([v("object-1")]),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("scale")]), "value"),
            v("1"),
          ])
        })
        |> ignore
        let reading : V = @host.checked(() => invoke(deferred.val, []))
        let picked_file : V = @host.checked(() => {
          invoke(file.val, [v("slow.obj"), text.val])
        })
        @host.checked(() => {
          put(
            picked_file,
            "arrayBuffer",
            v(fn() -> V { return prop(reading, "promise") }),
          )
        })
        |> ignore
        @host.checked(() => put(invoke(el, [v("units")]), "value", v("in")))
        |> ignore
        @host.checked(() => {
          put(invoke(el, [v("file")]), "files", sequence([picked_file]))
        })
        |> ignore
        let importing : V = @host.checked(() => {
          call(ui, "submit", [v("import-form")])
        })
        @host.checked(() => put(invoke(el, [v("units")]), "value", v("m")))
        |> ignore
        @host.checked(() => {
          put(
            invoke(el, [v("file")]),
            "files",
            sequence([invoke(file.val, [v("newer.obj"), v("invalid")])]),
          )
        })
        |> ignore
        wait(() => call(ui, "submit", [v("import-form")])) |> ignore
        wait(() => call(ui, "click", [v("extract-parts")])) |> ignore
        @host.checked(() => {
          call(reading, "resolve", [
            prop(
              call(global_value("Uint8Array"), "from", [
                call(global_value("Buffer"), "from", [text.val]),
              ]),
              "buffer",
            ),
          ])
        })
        |> ignore
        wait(() => importing) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(wait(() => call(ui, "json", [])), "source_units"),
          v("in"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(prop(wait(() => call(ui, "json", [])), "source"), "text"),
          text.val,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(wait(() => call(ui, "json", [])), "selection"),
          undef(),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("file")]), "disabled"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(el, [v("parts-controls")]), "disabled"),
            v(false),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
    v(
      "successful STL and PLY switches clear OBJ parts/source downloads; failed switches preserve them",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let ui : V = wait(() => controller(t))
        let el : V = prop(ui, "element")
        let stl : V = v(
          "solid shape\nfacet normal 0 0 1\nouter loop\nvertex 0 0 0\nvertex 1 0 0\nvertex 0 1 0\nendloop\nendfacet\nendsolid shape\n",
        )
        let ply : V = v(
          "ply\nformat ascii 1.0\nelement vertex 3\nproperty float x\nproperty float y\nproperty float z\nelement face 1\nproperty list uchar int vertex_indices\nend_header\n0 0 0\n1 0 0\n0 1 0\n3 0 1 2\n",
        )
        for
          element_13812 in entries(
            sequence([sequence([v("stl"), stl]), sequence([v("ply"), ply])]),
          ) {
          let group_13812 : V = element_13812
          let extension_value : V = opt(group_13812, "0")
          let contents : V = opt(group_13812, "1")
          wait(() => call(ui, "import", [])) |> ignore
          @host.checked(() => call(ui, "choose", [sequence([v("object-1")])]))
          |> ignore
          wait(() => call(ui, "click", [v("extract-parts")])) |> ignore
          let old : V = @host.checked(() => {
            prop(invoke(el, [v("downloads")]), "children")
          })
          wait(() => {
            call(ui, "import", [
              v("invalid"),
              v("bad." + string(extension_value)),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(invoke(el, [v("downloads")]), "children"),
              old,
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(invoke(el, [v("parts-controls")]), "hidden"),
              v(false),
            ])
          })
          |> ignore
          wait(() => {
            call(ui, "import", [contents, v("next." + string(extension_value))])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(wait(() => call(ui, "json", [])), "source_format"),
            extension_value,
          ])
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(invoke(el, [v("parts-controls")]), "hidden"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(invoke(el, [v("parts-controls")]), "disabled"),
              v(true),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(invoke(el, [v("part-list")]), "children"), "length"),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(invoke(el, [v("source-downloads")]), "children"),
                "length",
              ),
              v(0),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(invoke(el, [v("source-help")]), "hidden"),
              v(true),
            ])
          })
          |> ignore
          let count : V = prop(prop(ui, "calls"), "length")
          wait(() => call(ui, "click", [v("extract-parts")])) |> ignore
          wait(() => call(ui, "click", [v("restore-source")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(ui, "calls"), "length"),
              count,
            ])
          })
          |> ignore
          @host.checked(() => put(invoke(el, [v("scale")]), "value", v("2")))
          |> ignore
          wait(() => call(ui, "submit", [v("edit-form")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(call(prop(ui, "calls"), "at", [v(-1.0)]), "body"),
                "part_ids",
              ),
              undef(),
            ])
          })
          |> ignore
          wait(() => call(ui, "click", [v("reset")])) |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(wait(() => call(ui, "json", [])), "triangle_count"),
            v(1),
          ])
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
