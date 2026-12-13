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
  default_value,
  wait,
  promise,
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
  let elements : V = make(global_value("Map"), [])
  let blobs : V = make(global_value("Map"), [])
  let calls : V = sequence([])
  let revoked : V = sequence([])
  let drawn : V = sequence([])
  let state : V = obj([
    ("hold", absent),
    ("fail", v(false)),
    ("mismatch", v(false)),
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
                let fn_value : V = @host.prop(args_list, "1")
                put(prop(receiver, "handlers"), string(type_value), fn_value)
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
              v(fn(c : V) -> V { return prop(c, "selected") }),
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
            put(drawn, "length", v(0)) |> ignore
            undef()
          }),
        ),
        ("beginPath", v(fn() -> V { undef() })),
        ("moveTo", v(fn() -> V { undef() })),
        ("lineTo", v(fn() -> V { undef() })),
        ("stroke", v(fn() -> V { undef() })),
        (
          "fillText",
          v(fn(text : V) -> V {
            call(drawn, "push", [text]) |> ignore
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
        ("size", v(1000)),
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
                @host.checked(() => call(url, "endsWith", [v("/separation")])),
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
                        return obj([("message", v("Separation unavailable"))])
                      })
                    }),
                  ),
                ])
              }
              let report : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_5"),
                    "measureReferenceSeparation",
                  ),
                  [input],
                )
              })
              if truthy(v(same(prop(state, "mismatch"), v("identity")))) {
                @host.checked(() => {
                  put(report, "layout_sha256", call(v("0"), "repeat", [v(64)]))
                })
                |> ignore
              }
              if truthy(v(same(prop(state, "mismatch"), v("selection")))) {
                @host.checked(() => put(report, "instance_a", v("crossing")))
                |> ignore
              }
              if truthy(v(same(prop(state, "mismatch"), v("point")))) {
                @host.checked(() => {
                  put(
                    prop(report, "witness_a"),
                    "coordinates_mm",
                    sequence([absent, v(0), v(0)]),
                  )
                })
                |> ignore
              }
              return obj([
                ("ok", v(true)),
                ("json", v(fn() -> V { promise(() => { return report }) })),
              ])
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
    ("calls", calls),
    ("revoked", revoked),
    ("drawn", drawn),
    ("state", state),
    ("event", event),
    (
      "open",
      v(fn() -> V {
        return call(prop(el(v("load-form")), "handlers"), "submit", [event])
      }),
    ),
    (
      "calculate",
      v(fn() -> V {
        return call(prop(el(v("separation-form")), "handlers"), "submit", [
          event,
        ])
      }),
    ),
    (
      "choose",
      v(fn(arg_0 : V, arg_1 : V) -> V {
        let a : V = default_value(arg_0, () => v("base"))
        let b : V = default_value(arg_1, () => v("raised"))
        put(el(v("separation-a")), "value", a) |> ignore
        put(el(v("separation-b")), "value", b) |> ignore
        call(prop(el(v("separation-a")), "handlers"), "change", []) |> ignore
        undef()
      }),
    ),
    (
      "links",
      v(fn() -> V { return prop(el(v("separation-download")), "children") }),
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
            v("../fixtures/reference-separation.layout.json"),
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
          "production workbench opens, calculates interior witnesses, draws, exports, edits, saves and reopens",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "open", [])) |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            wait(() => call(ui, "calculate", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("separation-status")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Nearest triangle-surface gap: 5 mm"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(ui, "drawn"), "includes", [v("Gap A")]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(ui, "drawn"), "includes", [v("Gap B")]),
              ])
            })
            |> ignore
            let old : V = @host.checked(() => {
              prop(lookup(call(ui, "links", []), v(0)), "href")
            })
            let report : V = call(global_value("JSON"), "parse", [
              wait(() => call(call(prop(ui, "blobs"), "get", [old]), "text", [])),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(report, "distance_mm"), v(5)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(lookup(call(ui, "links", []), v(0)), "download"),
                  v("surface-gap-study.surface-separation.json"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(call(ui, "el", [v("top")]), "handlers"), "click", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(lookup(call(ui, "links", []), v(0)), "href"), old],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(ui, "drawn"), "includes", [v("Gap A")]),
              ])
            })
            |> ignore
            @host.checked(() => put(call(ui, "el", [v("tz")]), "value", v("2")))
            |> ignore
            @host.checked(() => {
              call(prop(call(ui, "el", [v("tz")]), "handlers"), "input", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "links", []), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(ui, "revoked"), "includes", [old]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("separation-controls")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("edit-form")]), "handlers"),
                "submit",
                [prop(ui, "event")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("separation-a")]), "value"), v("")],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            wait(() => call(ui, "calculate", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("separation-status")]), "textContent"),
                  make(global_value("RegExp"), [v("gap: 3 mm"), v("")]),
                ],
              )
            })
            |> ignore
            let saved_link : V = @host.checked(() => {
              call(prop(call(ui, "el", [v("downloads")]), "children"), "find", [
                v(fn(link : V) -> V {
                  return call(prop(link, "download"), "endsWith", [
                    v(".layout.json"),
                  ])
                }),
              ])
            })
            let saved : V = call(global_value("JSON"), "parse", [
              wait(() => {
                call(
                  call(prop(ui, "blobs"), "get", [prop(saved_link, "href")]),
                  "text",
                  [],
                )
              }),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(lookup(prop(saved, "instances"), v(0)), "source"),
                    "text",
                  ),
                  prop(
                    prop(lookup(prop(layout.val, "instances"), v(0)), "source"),
                    "text",
                  ),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  lookup(
                    prop(
                      prop(lookup(prop(saved, "instances"), v(0)), "transform"),
                      "translation_mm",
                    ),
                    v(2),
                  ),
                  v(2),
                ],
              )
            })
            |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            @host.checked(() => call(ui, "choose", [v("base"), v("crossing")]))
            |> ignore
            wait(() => call(ui, "calculate", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("separation-status")]), "textContent"),
                  make(global_value("RegExp"), [v("gap: 0 mm"), v("")]),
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
          "invalid selection does not send, failure retains same-input report, and malformed replies do not replace it",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "calculate", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), v(0)],
              )
            })
            |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            @host.checked(() => call(ui, "choose", [v("base"), v("base")]))
            |> ignore
            let before : V = prop(prop(ui, "calls"), "length")
            wait(() => call(ui, "calculate", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), before],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            wait(() => call(ui, "calculate", [])) |> ignore
            let good : V = @host.checked(() => {
              prop(lookup(call(ui, "links", []), v(0)), "href")
            })
            @host.checked(() => put(prop(ui, "state"), "fail", v(true)))
            |> ignore
            wait(() => call(ui, "calculate", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(lookup(call(ui, "links", []), v(0)), "href"), good],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Separation unavailable"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => put(prop(ui, "state"), "fail", v(false)))
            |> ignore
            for
              mode in entries(
                sequence([v("identity"), v("selection"), v("point")]),
              ) {
              @host.checked(() => put(prop(ui, "state"), "mismatch", mode))
              |> ignore
              wait(() => call(ui, "calculate", [])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(lookup(call(ui, "links", []), v(0)), "href"), good],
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
          "changed selection or placement fields invalidate a pending reply; repeated clicks do not dispatch",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "open", [])) |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            wait(() => call(ui, "calculate", [])) |> ignore
            @host.checked(() => put(prop(ui, "state"), "hold", v(true)))
            |> ignore
            let pending : V = @host.checked(() => call(ui, "calculate", []))
            let count : V = prop(prop(ui, "calls"), "length")
            wait(() => call(ui, "calculate", [])) |> ignore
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
                  prop(call(ui, "el", [v("separation-controls")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "choose", [v("base"), v("crossing")]))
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
                [prop(call(ui, "links", []), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("separation-controls")]), "disabled"),
                  v(false),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            @host.checked(() => put(prop(ui, "state"), "hold", v(true)))
            |> ignore
            let next : V = @host.checked(() => call(ui, "calculate", []))
            @host.checked(() => put(call(ui, "el", [v("tz")]), "value", v("2")))
            |> ignore
            @host.checked(() => {
              call(prop(call(ui, "el", [v("tz")]), "handlers"), "input", [])
            })
            |> ignore
            let release_next : V = prop(prop(ui, "state"), "hold")
            @host.checked(() => put(prop(ui, "state"), "hold", absent))
            |> ignore
            @host.checked(() => invoke(release_next, [])) |> ignore
            wait(() => next) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "links", []), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("separation-controls")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(call(ui, "el", [v("discard-placement")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
            wait(() => call(ui, "calculate", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("separation-status")]), "textContent"),
                  make(global_value("RegExp"), [v("gap: 5 mm"), v("")]),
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
          "history, removal and reopening clear derived witnesses without losing source workflow",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "open", [])) |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            wait(() => call(ui, "calculate", [])) |> ignore
            let old : V = @host.checked(() => {
              prop(lookup(call(ui, "links", []), v(0)), "href")
            })
            wait(() => {
              call(prop(call(ui, "el", [v("remove")]), "handlers"), "click", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "links", []), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(ui, "revoked"), "includes", [old]),
              ])
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("layout-undo")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "links", []), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            wait(() => call(ui, "calculate", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("separation-status")]), "textContent"),
                  make(global_value("RegExp"), [v("gap: 5 mm"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(prop(call(ui, "el", [v("remove")]), "handlers"), "click", [])
            })
            |> ignore
            wait(() => {
              call(prop(call(ui, "el", [v("remove")]), "handlers"), "click", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("separation-controls")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(prop(call(ui, "el", [v("remove")]), "handlers"), "click", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "links", []), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(ui, "el", [v("separation-a")]), "children"),
                    "length",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            @host.checked(() => call(ui, "choose", [])) |> ignore
            wait(() => call(ui, "calculate", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("separation-status")]), "textContent"),
                  make(global_value("RegExp"), [v("gap: 5 mm"), v("")]),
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
    obj([])
  })
}
