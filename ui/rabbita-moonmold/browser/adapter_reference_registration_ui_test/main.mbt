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
fn harness(arg_0 : V) -> V {
  let options : V = default_value(arg_0, () => obj([]))
  let drawing : V = obj([("points", sequence([])), ("labels", sequence([]))])
  let elements : V = make(global_value("Map"), [])
  let blobs : V = make(global_value("Map"), [])
  let calls : V = sequence([])
  let revoked : V = sequence([])
  let state : V = obj([
    ("hold", absent),
    ("fail", v(false)),
    ("tamper", absent),
    ("honorAbort", v(false)),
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
  invoke(prop(prop(api_bindings, "dependency_5"), "runInNewContext"), [
    lookup(
      call(coalesce(prop(options, "html"), () => html.val), "match", [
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
        v(fn(url : V, request : V) -> V {
          promise(() => {
            let input : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [prop(request, "body")])
            })
            @host.checked(() => {
              call(calls, "push", [obj([("url", url), ("input", input)])])
            })
            |> ignore
            if truthy(prop(options, "base")) {
              return @host.checked(() => {
                invoke(global_value("fetch"), [
                  combine(prop(options, "base"), url),
                  request,
                ])
              })
            }
            if truthy(
                @host.checked(() => {
                  call(url, "endsWith", [v("/register-vertices")])
                }),
              ) {
              if truthy(prop(state, "hold")) {
                wait(() => {
                  make(global_value("Promise"), [
                    v(fn(resolve : V, reject : V) -> V {
                      put(state, "hold", resolve) |> ignore
                      if truthy(prop(state, "honorAbort")) {
                        call(prop(request, "signal"), "addEventListener", [
                          v("abort"),
                          v(fn() -> V {
                            return invoke(reject, [
                              invoke(global_value("Error"), [v("Aborted")]),
                            ])
                          }),
                          obj([("once", v(true))]),
                        ])
                        |> ignore
                      }
                      undef()
                    }),
                  ])
                })
                |> ignore
              }
              if truthy(prop(state, "fail")) {
                return @host.reject(
                  invoke(global_value("Error"), [
                    v("Registration service unavailable"),
                  ]),
                )
              }
            }
            let attempted = wrap_async(() => {
              let next : V = @host.checked(() => {
                if truthy(call(url, "endsWith", [v("/register-vertices")])) {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "registerReferenceVertices",
                    ),
                    [input],
                  )
                } else if truthy(call(url, "endsWith", [v("/place-face")])) {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "placeReferenceFace",
                    ),
                    [input],
                  )
                } else if truthy(call(url, "endsWith", [v("/fit-envelope")])) {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "fitReferenceEnvelope",
                    ),
                    [input],
                  )
                } else {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "composeReferenceLayout",
                    ),
                    [input],
                  )
                }
              })
              if truthy(
                  @host.checked(() => {
                    then_value(
                      call(url, "endsWith", [v("/register-vertices")]),
                      () => prop(state, "tamper"),
                    )
                  }),
                ) {
                @host.checked(() => call(state, "tamper", [next])) |> ignore
              }
              return obj([
                ("ok", v(true)),
                ("json", v(fn() -> V { promise(() => { return next }) })),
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
    ("calls", calls),
    ("revoked", revoked),
    ("state", state),
    ("drawing", drawing),
    ("event", event),
    (
      "open",
      v(fn() -> V {
        return call(prop(el(v("load-form")), "handlers"), "submit", [event])
      }),
    ),
    (
      "preview",
      v(fn() -> V {
        return call(prop(el(v("registration-form")), "handlers"), "submit", [
          event,
        ])
      }),
    ),
    (
      "click",
      v(fn(id : V) -> V { return call(prop(el(id), "handlers"), "click", []) }),
    ),
    (
      "choose",
      v(fn() -> V {
        for side in entries(sequence([v("moving"), v("fixed")])) {
          for i = v(1); truthy(v(number(i) <= 3.0)); i = v(number(i) + 1.0) {
            put(
              el(v("registration-" + string(side) + "-" + string(i))),
              "value",
              invoke(global_value("String"), [v(number(i) - 1.0)]),
            )
            |> ignore
            call(
              prop(
                el(v("registration-" + string(side) + "-" + string(i))),
                "handlers",
              ),
              "input",
              [],
            )
            |> ignore
          }
        }
        undef()
      }),
    ),
    (
      "input",
      v(fn(id : V, value : V) -> V {
        put(el(id), "value", invoke(global_value("String"), [value])) |> ignore
        call(prop(el(id), "handlers"), "input", []) |> ignore
        undef()
      }),
    ),
    (
      "saved",
      v(fn(arg_0 : V, arg_1 : V) -> V {
        promise(() => {
          let suffix : V = default_value(arg_0, () => v(".layout.json"))
          let json : V = default_value(arg_1, () => v(true))
          let link : V = @host.checked(() => {
            call(prop(el(v("downloads")), "children"), "find", [
              v(fn(link : V) -> V {
                return call(prop(link, "download"), "endsWith", [suffix])
              }),
            ])
          })
          let text : V = wait(() => {
            call(call(blobs, "get", [prop(link, "href")]), "text", [])
          })
          return @host.checked(() => {
            if truthy(json) {
              call(global_value("JSON"), "parse", [text])
            } else {
              text
            }
          })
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
    put(
      prop(lookup(prop(layout.val, "instances"), v(0)), "source"),
      "text",
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/reference-tetrahedron.obj"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    )
    |> ignore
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
          "fresh two-file import feeds paired registration and retains both original source files",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness(undef()))
            @host.checked(() => {
              put(call(ui, "el", [v("source-units")]), "value", v("mm"))
            })
            |> ignore
            let sources : V = sequence([
              v("v 0 0 0\nv 2 0 0\nv 0 3 0\nf 1 2 3\n"),
              v("v 8 9 5\nv 8 11 5\nv 5 9 5\nf 1 2 3\n"),
            ])
            for i = v(0); truthy(v(number(i) < 2.0)); i = v(number(i) + 1.0) {
              @host.checked(() => {
                put(
                  call(ui, "el", [v("mesh-file")]),
                  "files",
                  sequence([
                    obj([
                      ("name", v("source-" + string(i) + ".obj")),
                      ("size", prop(lookup(sources, i), "length")),
                      (
                        "text",
                        v(fn() -> V {
                          promise(() => { return lookup(sources, i) })
                        }),
                      ),
                    ]),
                  ]),
                )
              })
              |> ignore
              wait(() => {
                call(
                  prop(call(ui, "el", [v("add-form")]), "handlers"),
                  "submit",
                  [prop(ui, "event")],
                )
              })
              |> ignore
            }
            let original : V = wait(() => call(ui, "saved", []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(original, "instances"), "length"), v(2)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("registration-controls")]), "disabled"),
                  v(false),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            wait(() => call(ui, "preview", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("registration-apply")]), "disabled"),
                  v(false),
                ],
              )
            })
            |> ignore
            wait(() => call(ui, "click", [v("registration-apply")])) |> ignore
            let applied : V = wait(() => call(ui, "saved", []))
            let report : V = wait(() => call(ui, "saved", [v(".report.json")]))
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(
                  number(prop(prop(report, "registration"), "max_residual_mm")) <
                  1.0e-12,
                ),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(lookup(prop(applied, "instances"), v(0)), "source"),
                    "text",
                  ),
                  lookup(sources, v(0)),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(lookup(prop(applied, "instances"), v(1)), "source"),
                    "text",
                  ),
                  lookup(sources, v(1)),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  lookup(prop(applied, "instances"), v(0)),
                  lookup(prop(original, "instances"), v(0)),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notDeepEqual",
                [
                  prop(lookup(prop(applied, "instances"), v(1)), "transform"),
                  prop(lookup(prop(original, "instances"), v(1)), "transform"),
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
          "mounted production workflow labels all pairs, previews honest residuals, cancels, applies once and saves editable history",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness(undef()))
            wait(() => call(ui, "preview", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), v(0)],
              )
            })
            |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            let original : V = wait(() => call(ui, "saved", []))
            let obj_value : V = wait(() => {
              call(ui, "saved", [v(".obj"), v(false)])
            })
            let report : V = wait(() => call(ui, "saved", [v(".report.json")]))
            let urls : V = @host.checked(() => {
              call(prop(call(ui, "el", [v("downloads")]), "children"), "map", [
                v(fn(link : V) -> V { return prop(link, "href") }),
              ])
            })
            let old_drawing : V = @host.checked(() => {
              call(global_value("JSON"), "stringify", [
                prop(prop(ui, "drawing"), "points"),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(
                    call(ui, "el", [v("registration-selection")]),
                    "textContent",
                  ),
                  make(global_value("RegExp"), [v("M1 \\[0\\]"), v("")]),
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
                    call(ui, "el", [v("registration-selection")]),
                    "textContent",
                  ),
                  make(global_value("RegExp"), [v("F3 \\[2\\]"), v("")]),
                ],
              )
            })
            |> ignore
            for
              label in entries(
                sequence([v("M1"), v("M2"), v("M3"), v("F1"), v("F2"), v("F3")]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "ok",
                  [
                    call(prop(prop(ui, "drawing"), "labels"), "includes", [
                      label,
                    ]),
                  ],
                )
              })
              |> ignore
            }
            wait(() => call(ui, "preview", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("registration-apply")]), "disabled"),
                  v(false),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(prop(ui, "drawing"), "labels"), "some", [
                  v(fn(text : V) -> V {
                    return call(text, "includes", [v("REGISTRATION PREVIEW")])
                  }),
                ]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [
                  call(global_value("JSON"), "stringify", [
                    prop(prop(ui, "drawing"), "points"),
                  ]),
                  old_drawing,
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
                    call(ui, "el", [v("registration-status")]),
                    "textContent",
                  ),
                  make(global_value("RegExp"), [
                    v("Pair 1:.*\\nPair 2:.*\\nPair 3:.*\\nRMS:.*maximum:"),
                    v(""),
                  ]),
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
                    call(ui, "el", [v("registration-status")]),
                    "textContent",
                  ),
                  make(global_value("RegExp"), [v("Unequal triangles"), v("")]),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [])), original],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => call(ui, "saved", [v(".obj"), v(false)])),
              obj_value,
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".report.json")])), report],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(
                    prop(call(ui, "el", [v("downloads")]), "children"),
                    "map",
                    [v(fn(link : V) -> V { return prop(link, "href") })],
                  ),
                  urls,
                ],
              )
            })
            |> ignore
            wait(() => call(ui, "click", [v("registration-cancel")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("registration-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(
                  !truthy(
                    call(prop(prop(ui, "drawing"), "labels"), "some", [
                      v(fn(text : V) -> V {
                        return call(text, "includes", [
                          v("REGISTRATION PREVIEW"),
                        ])
                      }),
                    ]),
                  ),
                ),
              ])
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [])), original],
            )
            |> ignore
            wait(() => call(ui, "preview", [])) |> ignore
            wait(() => call(ui, "click", [v("registration-apply")])) |> ignore
            let registered : V = wait(() => call(ui, "saved", []))
            let applied_report : V = wait(() => {
              call(ui, "saved", [v(".report.json")])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notDeepEqual",
                [registered, original],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(lookup(prop(registered, "instances"), v(0)), "source"),
                  prop(lookup(prop(original, "instances"), v(0)), "source"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(
                      lookup(prop(registered, "instances"), v(0)),
                      "transform",
                    ),
                    "scale",
                  ),
                  prop(
                    prop(lookup(prop(original, "instances"), v(0)), "transform"),
                    "scale",
                  ),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(prop(registered, "instances"), "slice", [v(1)]),
                  call(prop(original, "instances"), "slice", [v(1)]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(
                  number(
                    prop(
                      prop(applied_report, "registration"),
                      "max_residual_mm",
                    ),
                  ) >
                  1.0,
                ),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(prop(applied_report, "registration"), "moving"),
                    "instance_id",
                  ),
                  prop(lookup(prop(original, "instances"), v(0)), "id"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(prop(applied_report, "registration"), "fixed"),
                    "instance_id",
                  ),
                  prop(lookup(prop(original, "instances"), v(1)), "id"),
                ],
              )
            })
            |> ignore
            wait(() => call(ui, "click", [v("registration-apply")])) |> ignore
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
              [wait(() => call(ui, "saved", [])), original],
            )
            |> ignore
            wait(() => call(ui, "click", [v("layout-redo")])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [])), registered],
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
                            call(global_value("JSON"), "stringify", [registered])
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
              [wait(() => call(ui, "saved", [])), registered],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(ui, "saved", [v(".report.json")])),
                "geometry_sha256",
              ),
              prop(applied_report, "geometry_sha256"),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("registration-moving-1")]), "value"),
                  v(""),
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
          "pending cancel, vertex and fixed-reference edits invalidate late success and failure while duplicate and conflicting operations stay locked",
        ),
        v(fn() -> V {
          promise(() => {
            for
              interrupt in entries(
                sequence([v("cancel"), v("vertex"), v("fixed")]),
              ) {
              for fail in entries(sequence([v(false), v(true)])) {
                let ui : V = @host.checked(() => harness(undef()))
                wait(() => call(ui, "open", [])) |> ignore
                @host.checked(() => call(ui, "choose", [])) |> ignore
                let original : V = wait(() => call(ui, "saved", []))
                @host.checked(() => put(prop(ui, "state"), "hold", v(true)))
                |> ignore
                let pending : V = @host.checked(() => call(ui, "preview", []))
                let count : V = prop(prop(ui, "calls"), "length")
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(
                        call(ui, "el", [v("registration-controls")]),
                        "disabled",
                      ),
                      v(true),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(
                        call(ui, "el", [v("registration-cancel")]),
                        "disabled",
                      ),
                      v(false),
                    ],
                  )
                })
                |> ignore
                wait(() => call(ui, "preview", [])) |> ignore
                wait(() => call(ui, "click", [v("registration-apply")]))
                |> ignore
                wait(() => call(ui, "click", [v("layout-undo")])) |> ignore
                wait(() => {
                  call(
                    prop(call(ui, "el", [v("face-placement-form")]), "handlers"),
                    "submit",
                    [prop(ui, "event")],
                  )
                })
                |> ignore
                wait(() => {
                  call(
                    prop(call(ui, "el", [v("fit-envelope-form")]), "handlers"),
                    "submit",
                    [prop(ui, "event")],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [prop(prop(ui, "calls"), "length"), count],
                  )
                })
                |> ignore
                if truthy(v(same(interrupt, v("cancel")))) {
                  wait(() => call(ui, "click", [v("registration-cancel")]))
                  |> ignore
                } else if truthy(v(same(interrupt, v("vertex")))) {
                  @host.checked(() => {
                    call(ui, "input", [v("registration-moving-1"), v(1)])
                  })
                  |> ignore
                } else {
                  @host.checked(() => {
                    put(
                      call(ui, "el", [v("registration-fixed")]),
                      "value",
                      prop(lookup(prop(layout.val, "instances"), v(2)), "id"),
                    )
                  })
                  |> ignore
                  @host.checked(() => {
                    call(
                      prop(
                        call(ui, "el", [v("registration-fixed")]),
                        "handlers",
                      ),
                      "change",
                      [],
                    )
                  })
                  |> ignore
                }
                @host.checked(() => put(prop(ui, "state"), "fail", fail))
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
                      prop(
                        call(ui, "el", [v("registration-apply")]),
                        "disabled",
                      ),
                      v(true),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(
                        call(ui, "el", [v("registration-controls")]),
                        "disabled",
                      ),
                      v(false),
                    ],
                  )
                })
                |> ignore
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [wait(() => call(ui, "saved", [])), original],
                )
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "doesNotMatch",
                    [
                      prop(call(ui, "el", [v("status")]), "textContent"),
                      make(global_value("RegExp"), [v("unavailable"), v("")]),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => put(prop(ui, "state"), "fail", v(false)))
                |> ignore
                @host.checked(() => call(ui, "choose", [])) |> ignore
                wait(() => call(ui, "preview", [])) |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(
                        call(ui, "el", [v("registration-apply")]),
                        "disabled",
                      ),
                      v(false),
                    ],
                  )
                })
                |> ignore
              }
            }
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
          "dirty placement, selected instance, fresh layout and competing face or envelope previews clear registration ownership",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness(undef()))
            wait(() => call(ui, "open", [])) |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            let original : V = wait(() => call(ui, "saved", []))
            wait(() => call(ui, "preview", [])) |> ignore
            @host.checked(() => call(ui, "input", [v("tx"), v(9)])) |> ignore
            wait(() => call(ui, "click", [v("registration-apply")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("registration-controls")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [])), original],
            )
            |> ignore
            let count : V = prop(prop(ui, "calls"), "length")
            wait(() => call(ui, "preview", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), count],
              )
            })
            |> ignore
            wait(() => call(ui, "click", [v("discard-placement")])) |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            wait(() => call(ui, "preview", [])) |> ignore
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("registration-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            wait(() => call(ui, "preview", [])) |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("face-placement-form")]), "handlers"),
                "submit",
                [prop(ui, "event")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("registration-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("face-placement-apply")]), "disabled"),
                  v(false),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            wait(() => call(ui, "preview", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("face-placement-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            for axis in entries(sequence([v("x"), v("y"), v("z")])) {
              @host.checked(() => {
                call(ui, "input", [combine(v("fit-envelope-"), axis), v(1)])
              })
              |> ignore
            }
            wait(() => {
              call(
                prop(call(ui, "el", [v("fit-envelope-form")]), "handlers"),
                "submit",
                [prop(ui, "event")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("registration-apply")]), "disabled"),
                  v(true),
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
                  v(false),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            wait(() => call(ui, "preview", [])) |> ignore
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
            wait(() => call(ui, "open", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("registration-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [])), original],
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
          "invalid choices, server errors and mismatched responses never change the applied downloads",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness(undef()))
            wait(() => call(ui, "open", [])) |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            let original : V = wait(() => call(ui, "saved", []))
            let mutations : V = @host.checked(() => {
              sequence([
                v(fn(n : V) -> V {
                  return put(
                    prop(n, "registration"),
                    "parent_layout_sha256",
                    v("bad"),
                  )
                }),
                v(fn(n : V) -> V {
                  return put(
                    prop(n, "registration"),
                    "parent_geometry_sha256",
                    v("bad"),
                  )
                }),
                v(fn(n : V) -> V {
                  return put(prop(n, "registration"), "layout_sha256", v("bad"))
                }),
                v(fn(n : V) -> V {
                  return put(
                    prop(n, "registration"),
                    "geometry_sha256",
                    v("bad"),
                  )
                }),
                v(fn(n : V) -> V {
                  return put(
                    prop(prop(n, "registration"), "moving"),
                    "vertex_indices",
                    sequence([v(1), v(2), v(0)]),
                  )
                }),
                v(fn(n : V) -> V {
                  return put(
                    prop(prop(n, "registration"), "fixed"),
                    "instance_id",
                    v("wrong"),
                  )
                }),
                v(fn(n : V) -> V {
                  return put(
                    lookup(prop(prop(n, "registration"), "residuals"), v(0)),
                    "before_mm",
                    sequence([v(77), v(88), v(99)]),
                  )
                }),
                v(fn(n : V) -> V {
                  return put(
                    lookup(prop(prop(n, "registration"), "residuals"), v(0)),
                    "distance_mm",
                    v(0),
                  )
                }),
                v(fn(n : V) -> V {
                  return put(prop(n, "registration"), "rms_residual_mm", v(0))
                }),
                v(fn(n : V) -> V {
                  return put(
                    prop(
                      lookup(prop(prop(n, "layout"), "instances"), v(0)),
                      "transform",
                    ),
                    "scale",
                    v(7),
                  )
                }),
                v(fn(n : V) -> V {
                  return put(
                    prop(
                      lookup(prop(prop(n, "layout"), "instances"), v(0)),
                      "source",
                    ),
                    "text",
                    v("wrong"),
                  )
                }),
                v(fn(n : V) -> V {
                  return put(
                    prop(
                      prop(
                        lookup(prop(prop(n, "layout"), "instances"), v(1)),
                        "transform",
                      ),
                      "translation_mm",
                    ),
                    string(v(0)),
                    v(9),
                  )
                }),
                v(fn(n : V) -> V {
                  return put(
                    lookup(prop(prop(n, "registration"), "residuals"), v(0)),
                    "after_mm",
                    sequence([v(1), v(2), v(3)]),
                  )
                }),
                v(fn(n : V) -> V {
                  return put(
                    prop(n, "exports"),
                    "layout",
                    call(global_value("JSON"), "stringify", [original]),
                  )
                }),
                v(fn(n : V) -> V {
                  return put(
                    prop(n, "triangles"),
                    string(v(0)),
                    sequence([v(0), v(0), v(0)]),
                  )
                }),
                v(fn(n : V) -> V {
                  return put(
                    lookup(prop(n, "vertices"), v(0)),
                    string(v(0)),
                    combine(
                      lookup(lookup(prop(n, "vertices"), v(0)), v(0)),
                      v(1),
                    ),
                  )
                }),
                v(fn(n : V) -> V {
                  return put(
                    call(prop(n, "vertices"), "at", [v(-1.0)]),
                    string(v(0)),
                    combine(
                      lookup(call(prop(n, "vertices"), "at", [v(-1.0)]), v(0)),
                      v(1),
                    ),
                  )
                }),
                v(fn(n : V) -> V {
                  return put(
                    lookup(
                      prop(prop(n, "registration"), "world_rotation"),
                      v(0),
                    ),
                    string(v(0)),
                    v(-9.0),
                  )
                }),
              ])
            })
            for mutate in entries(mutations) {
              @host.checked(() => put(prop(ui, "state"), "tamper", mutate))
              |> ignore
              wait(() => call(ui, "preview", [])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(call(ui, "el", [v("registration-apply")]), "disabled"),
                    v(true),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "match",
                  [
                    prop(call(ui, "el", [v("status")]), "textContent"),
                    make(global_value("RegExp"), [v("does not match"), v("")]),
                  ],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [wait(() => call(ui, "saved", [])), original],
              )
              |> ignore
            }
            @host.checked(() => put(prop(ui, "state"), "tamper", absent))
            |> ignore
            @host.checked(() => put(prop(ui, "state"), "fail", v(true)))
            |> ignore
            wait(() => call(ui, "preview", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("unavailable"), v("")]),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [])), original],
            )
            |> ignore
            @host.checked(() => put(prop(ui, "state"), "fail", v(false)))
            |> ignore
            for
              value in entries(
                sequence([v(-1.0), v("0.1"), v(999), v(""), v("NaN"), v(1)]),
              ) {
              @host.checked(() => call(ui, "choose", [])) |> ignore
              @host.checked(() => {
                call(ui, "input", [v("registration-moving-1"), value])
              })
              |> ignore
              wait(() => call(ui, "preview", [])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(call(ui, "el", [v("registration-apply")]), "disabled"),
                    v(true),
                  ],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [wait(() => call(ui, "saved", [])), original],
              )
              |> ignore
            }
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
          "cancel aborts an active transport and unlocks editing without error or stale apply",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness(undef()))
            wait(() => call(ui, "open", [])) |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            let original : V = wait(() => call(ui, "saved", []))
            @host.checked(() => put(prop(ui, "state"), "hold", v(true)))
            |> ignore
            @host.checked(() => put(prop(ui, "state"), "honorAbort", v(true)))
            |> ignore
            let pending : V = @host.checked(() => call(ui, "preview", []))
            wait(() => call(ui, "click", [v("registration-cancel")])) |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("edit-controls")]), "disabled"),
                  v(false),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("registration-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [])), original],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "doesNotMatch",
                [
                  prop(call(ui, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("Aborted"), v("")]),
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
          "actual served DOM handlers register through the real endpoint, apply, undo, redo and reopen",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let root : V = @host.checked(() => {
              fallback(
                prop(
                  prop(global_value("process"), "env"),
                  "MOONMOLD_TEST_OUTPUT_ROOT",
                ),
                () => {
                  call(
                    prop(prop(api_bindings, "dependency_4"), "default"),
                    "tmpdir",
                    [],
                  )
                },
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
                root,
                obj([("recursive", v(true))]),
              ])
            })
            |> ignore
            let workspace : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_3"), "default"),
                  "join",
                  [root, v("registration-ui-http-")],
                ),
              ])
            })
            let server : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_10"),
                  "createOperatorServer",
                ),
                [obj([("workspaceRoot", workspace)])],
              )
            })
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return call(server, "listen", [v(0), v("127.0.0.1"), resolve])
                }),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(t, "after", [
                v(fn() -> V {
                  return make(global_value("Promise"), [
                    v(fn(resolve : V) -> V {
                      return call(server, "close", [resolve])
                    }),
                  ])
                }),
              ])
            })
            |> ignore
            let base : V = @host.checked(() => {
              v(
                "http://127.0.0.1:" +
                string(prop(call(server, "address", []), "port")),
              )
            })
            let page : V = {
              let pending_item = call(
                wait(() => {
                  invoke(global_value("fetch"), [
                    combine(base, v("/reference-layout")),
                  ])
                }),
                "text",
                [],
              )
              wait(() => pending_item)
            }
            let ui : V = @host.checked(() => {
              harness(obj([("base", base), ("html", page)]))
            })
            wait(() => call(ui, "open", [])) |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            let original : V = wait(() => call(ui, "saved", []))
            wait(() => call(ui, "preview", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("registration-apply")]), "disabled"),
                  v(false),
                ],
              )
            })
            |> ignore
            wait(() => call(ui, "click", [v("registration-apply")])) |> ignore
            let changed : V = wait(() => call(ui, "saved", []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notDeepEqual",
                [changed, original],
              )
            })
            |> ignore
            wait(() => call(ui, "click", [v("layout-undo")])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [])), original],
            )
            |> ignore
            wait(() => call(ui, "click", [v("layout-redo")])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [])), changed],
            )
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "el", [v("layout-file")]),
                "files",
                sequence([
                  obj([
                    ("size", v(4000)),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("JSON"), "stringify", [changed])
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
              [wait(() => call(ui, "saved", [])), changed],
            )
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(ui, "calls"), "some", [
                  v(fn(call_value : V) -> V {
                    return v(
                      same(
                        prop(call_value, "url"),
                        v("/api/reference-layout/register-vertices"),
                      ),
                    )
                  }),
                ]),
              ])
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
    obj([])
  })
}
