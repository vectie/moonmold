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
  wait,
  promise,
  wrap_async,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let layout : Ref[V] = Ref(undef())

///|
let html : Ref[V] = Ref(undef())

///|
fn harness() -> V {
  let drawing : V = obj([("points", sequence([])), ("labels", sequence([]))])
  let elements : V = make(global_value("Map"), [])
  let blobs : V = make(global_value("Map"), [])
  let revoked : V = sequence([])
  let calls : V = sequence([])
  let state : V = obj([
    ("fail", v(false)),
    ("mismatch", v(false)),
    ("hold", absent),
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
  put(
    el(v("preview")),
    "getContext",
    v(fn() -> V {
      return obj([
        (
          "clearRect",
          v(fn() -> V {
            put(drawing, "points", sequence([])) |> ignore
            put(drawing, "labels", sequence([])) |> ignore
            undef()
          }),
        ),
        ("beginPath", v(fn() -> V { undef() })),
        (
          "moveTo",
          @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
            let p : V = @host.call(args_list, "slice", [@host.v(0)])
            call(prop(drawing, "points"), "push", [p]) |> ignore
            undef()
          }),
        ),
        (
          "lineTo",
          @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
            let p : V = @host.call(args_list, "slice", [@host.v(0)])
            call(prop(drawing, "points"), "push", [p]) |> ignore
            undef()
          }),
        ),
        ("stroke", v(fn() -> V { undef() })),
        (
          "fillText",
          v(fn(text : V) -> V {
            call(prop(drawing, "labels"), "push", [text]) |> ignore
            undef()
          }),
        ),
      ])
    }),
  )
  |> ignore
  put(el(v("preview")), "width", v(1000)) |> ignore
  put(el(v("preview")), "height", v(400)) |> ignore
  put(
    el(v("layout-file")),
    "files",
    sequence([
      obj([
        ("size", v(2000)),
        (
          "text",
          v(fn() -> V {
            promise(() => {
              return @host.checked(() => {
                call(global_value("JSON"), "stringify", [layout.val])
              })
            })
          }),
        ),
      ]),
    ]),
  )
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_3"), "runInNewContext"), [
    lookup(
      call(html.val, "match", [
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
            let input : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [prop(options, "body")])
            })
            @host.checked(() => {
              call(calls, "push", [obj([("url", url), ("input", input)])])
            })
            |> ignore
            if truthy(
                @host.checked(() => call(url, "endsWith", [v("/fit-envelope")])),
              ) {
              if truthy(prop(state, "hold")) {
                wait(() => {
                  make(global_value("Promise"), [
                    v(fn(resolve : V) -> V {
                      put(state, "hold", resolve) |> ignore
                      undef()
                    }),
                  ])
                })
                |> ignore
              }
              if truthy(prop(state, "fail")) {
                return obj([
                  ("ok", v(false)),
                  (
                    "json",
                    v(fn() -> V {
                      promise(() => {
                        return obj([("message", v("Fit unavailable"))])
                      })
                    }),
                  ),
                ])
              }
              let attempted = wrap_async(() => {
                let result_value : V = @host.checked(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_5"),
                      "fitReferenceEnvelope",
                    ),
                    [input],
                  )
                })
                if truthy(prop(state, "mismatch")) {
                  @host.checked(() => {
                    put(
                      prop(result_value, "envelope_fit"),
                      "parent_layout_sha256",
                      call(v("0"), "repeat", [v(64)]),
                    )
                  })
                  |> ignore
                }
                return obj([
                  ("ok", v(true)),
                  (
                    "json",
                    v(fn() -> V { promise(() => { return result_value }) }),
                  ),
                ])
              })
              match attempted {
                Ok(value) => return value
                Err(thrown) => {
                  let error_value = thrown
                  return obj([
                    ("ok", v(false)),
                    (
                      "json",
                      v(fn() -> V {
                        promise(() => {
                          return obj([("message", prop(error_value, "message"))])
                        })
                      }),
                    ),
                  ])
                }
              }
            }
            return @host.checked(() => {
              obj([
                ("ok", v(true)),
                (
                  "json",
                  v(fn() -> V {
                    promise(() => {
                      return @host.checked(() => {
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_4"),
                            "composeReferenceLayout",
                          ),
                          [input],
                        )
                      })
                    })
                  }),
                ),
              ])
            })
          })
        }),
      ),
    ]),
  ])
  |> ignore
  let event : V = obj([("preventDefault", v(fn() -> V { undef() }))])
  return obj([
    ("el", v(el)),
    ("blobs", blobs),
    ("revoked", revoked),
    ("calls", calls),
    ("state", state),
    ("event", event),
    ("drawing", drawing),
    (
      "open",
      v(fn() -> V {
        return call(prop(el(v("load-form")), "handlers"), "submit", [event])
      }),
    ),
    (
      "fit",
      v(fn() -> V {
        return call(prop(el(v("fit-envelope-form")), "handlers"), "submit", [
          event,
        ])
      }),
    ),
    (
      "dimensions",
      v(fn(values : V) -> V {
        return call(sequence([v("x"), v("y"), v("z")]), "forEach", [
          v(fn(axis : V, i : V) -> V {
            put(
              el(combine(v("fit-envelope-"), axis)),
              "value",
              invoke(global_value("String"), [lookup(values, i)]),
            )
            |> ignore
            call(
              prop(el(combine(v("fit-envelope-"), axis)), "handlers"),
              "input",
              [],
            )
            |> ignore
            undef()
          }),
        ])
      }),
    ),
    (
      "click",
      v(fn(id : V) -> V { return call(prop(el(id), "handlers"), "click", []) }),
    ),
    (
      "saved",
      v(fn(suffix : V) -> V {
        promise(() => {
          return call(global_value("JSON"), "parse", [
            wait(() => {
              call(
                call(blobs, "get", [
                  prop(
                    call(prop(el(v("downloads")), "children"), "find", [
                      v(fn(link : V) -> V {
                        return call(prop(link, "download"), "endsWith", [suffix])
                      }),
                    ]),
                    "href",
                  ),
                ]),
                "text",
                [],
              )
            }),
          ])
        })
      }),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    layout.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/reference-layout.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    html.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        make(global_value("URL"), [
          v("../ui/reference-layout/index.html"),
          prop(prop(api_bindings, "meta"), "url"),
        ]),
        v("utf8"),
      ])
    })
    ({
      let arguments : FixedArray[V] = [
        v(
          "preview changes canvas only; cancel, apply once, undo/redo and reopen retain editable original sources",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "fit", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), v(0)],
              )
            })
            |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            let original : V = wait(() => call(ui, "saved", [v(".layout.json")]))
            let initial_points : V = @host.checked(() => {
              call(global_value("JSON"), "stringify", [
                prop(prop(ui, "drawing"), "points"),
              ])
            })
            @host.checked(() => {
              call(ui, "dimensions", [sequence([v(1), v(1), v(1)])])
            })
            |> ignore
            wait(() => call(ui, "fit", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [
                  call(global_value("JSON"), "stringify", [
                    prop(prop(ui, "drawing"), "points"),
                  ]),
                  initial_points,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(prop(ui, "drawing"), "labels"), "some", [
                  v(fn(text : V) -> V {
                    return call(text, "includes", [v("FIT PREVIEW")])
                  }),
                ]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("fit-envelope-apply")]), "disabled"),
                  v(false),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(
                    call(ui, "el", [v("fit-envelope-status")]),
                    "textContent",
                  ),
                  make(global_value("RegExp"), [v("PREVIEW ONLY"), v("")]),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".layout.json")])), original],
            )
            |> ignore
            wait(() => call(ui, "click", [v("fit-envelope-cancel")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  call(global_value("JSON"), "stringify", [
                    prop(prop(ui, "drawing"), "points"),
                  ]),
                  initial_points,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("fit-envelope-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".layout.json")])), original],
            )
            |> ignore
            wait(() => call(ui, "fit", [])) |> ignore
            wait(() => call(ui, "click", [v("fit-envelope-apply")])) |> ignore
            let fitted : V = wait(() => call(ui, "saved", [v(".layout.json")]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notDeepEqual",
                [fitted, original],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(lookup(prop(fitted, "instances"), v(0)), "source"),
                  prop(lookup(prop(original, "instances"), v(0)), "source"),
                ],
              )
            })
            |> ignore
            wait(() => call(ui, "click", [v("fit-envelope-apply")])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".layout.json")])), fitted],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("history-status")]), "textContent"),
                  make(global_value("RegExp"), [v("1 undo"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => call(ui, "click", [v("layout-undo")])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".layout.json")])), original],
            )
            |> ignore
            wait(() => call(ui, "click", [v("layout-redo")])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".layout.json")])), fitted],
            )
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "el", [v("layout-file")]),
                "files",
                sequence([
                  obj([
                    ("size", v(5000)),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("JSON"), "stringify", [fitted])
                          })
                        })
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".layout.json")])), fitted],
            )
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "changing envelope, placement, selection or undo invalidates preview; failures preserve applied layout",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "open", [])) |> ignore
            let original : V = wait(() => call(ui, "saved", [v(".layout.json")]))
            @host.checked(() => {
              call(ui, "dimensions", [sequence([v(1), v(1), v(1)])])
            })
            |> ignore
            wait(() => call(ui, "fit", [])) |> ignore
            @host.checked(() => {
              call(ui, "dimensions", [sequence([v(2), v(2), v(2)])])
            })
            |> ignore
            wait(() => call(ui, "click", [v("fit-envelope-apply")])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".layout.json")])), original],
            )
            |> ignore
            wait(() => call(ui, "fit", [])) |> ignore
            @host.checked(() => {
              call(prop(call(ui, "el", [v("tx")]), "handlers"), "input", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("fit-envelope-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            let count : V = prop(prop(ui, "calls"), "length")
            wait(() => call(ui, "fit", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), count],
              )
            })
            |> ignore
            wait(() => call(ui, "click", [v("discard-placement")])) |> ignore
            wait(() => call(ui, "fit", [])) |> ignore
            @host.checked(() => {
              put(
                call(ui, "el", [v("selected")]),
                "value",
                prop(lookup(prop(layout.val, "instances"), v(1)), "id"),
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(call(ui, "el", [v("selected")]), "handlers"),
                "change",
                [],
              )
            })
            |> ignore
            wait(() => call(ui, "click", [v("fit-envelope-apply")])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".layout.json")])), original],
            )
            |> ignore
            for mode in entries(sequence([v("fail"), v("mismatch")])) {
              @host.checked(() => {
                put(prop(ui, "state"), "fail", v(same(mode, v("fail"))))
              })
              |> ignore
              @host.checked(() => {
                put(prop(ui, "state"), "mismatch", v(same(mode, v("mismatch"))))
              })
              |> ignore
              wait(() => call(ui, "fit", [])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(call(ui, "el", [v("fit-envelope-apply")]), "disabled"),
                    v(true),
                  ],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [wait(() => call(ui, "saved", [v(".layout.json")])), original],
              )
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "match",
                  [
                    prop(call(ui, "el", [v("status")]), "textContent"),
                    make(global_value("RegExp"), [
                      v("unavailable|does not match"),
                      v(""),
                    ]),
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => put(prop(ui, "state"), "fail", v(false)))
            |> ignore
            @host.checked(() => put(prop(ui, "state"), "mismatch", v(false)))
            |> ignore
            @host.checked(() => {
              call(ui, "dimensions", [sequence([v(0), v(1), v(1)])])
            })
            |> ignore
            wait(() => call(ui, "fit", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("finite positive"), v("")]),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "pending preview suppresses repeated submit and ignores interrupted envelope changes",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "open", [])) |> ignore
            let original : V = wait(() => call(ui, "saved", [v(".layout.json")]))
            @host.checked(() => {
              call(ui, "dimensions", [sequence([v(1), v(1), v(1)])])
            })
            |> ignore
            @host.checked(() => put(prop(ui, "state"), "hold", v(true)))
            |> ignore
            let pending : V = @host.checked(() => call(ui, "fit", []))
            let count : V = prop(prop(ui, "calls"), "length")
            wait(() => call(ui, "fit", [])) |> ignore
            wait(() => call(ui, "click", [v("fit-envelope-apply")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), count],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("fit-envelope-controls")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(ui, "dimensions", [sequence([v(2), v(2), v(2)])])
            })
            |> ignore
            let release : V = prop(prop(ui, "state"), "hold")
            @host.checked(() => put(prop(ui, "state"), "hold", absent))
            |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("fit-envelope-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".layout.json")])), original],
            )
            |> ignore
            wait(() => call(ui, "fit", [])) |> ignore
            wait(() => call(ui, "click", [v("fit-envelope-apply")])) |> ignore
            wait(() => call(ui, "fit", [])) |> ignore
            wait(() => call(ui, "click", [v("layout-undo")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("fit-envelope-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".layout.json")])), original],
            )
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
