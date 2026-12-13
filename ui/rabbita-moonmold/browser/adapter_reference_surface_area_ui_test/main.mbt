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
  let revoked : V = sequence([])
  let calls : V = sequence([])
  let mut serial : V = v(0)
  let state : V = obj([
    ("fail", v(false)),
    ("mismatch", v(false)),
    ("hold", absent),
  ])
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
        ("clearRect", v(fn() -> V { undef() })),
        ("beginPath", v(fn() -> V { undef() })),
        ("moveTo", v(fn() -> V { undef() })),
        ("lineTo", v(fn() -> V { undef() })),
        ("stroke", v(fn() -> V { undef() })),
        ("fillText", v(fn() -> V { undef() })),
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
                @host.checked(() => call(url, "endsWith", [v("/surface-area")])),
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
                        return obj([("message", v("Area unavailable"))])
                      })
                    }),
                  ),
                ])
              }
              let result_value : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_5"),
                    "measureReferenceSurfaceArea",
                  ),
                  [input],
                )
              })
              if truthy(v(same(prop(state, "mismatch"), v("hash")))) {
                @host.checked(() => {
                  put(
                    result_value,
                    "layout_sha256",
                    call(v("0"), "repeat", [v(64)]),
                  )
                })
                |> ignore
              }
              if truthy(v(same(prop(state, "mismatch"), v("selection")))) {
                @host.checked(() => {
                  put(
                    result_value,
                    "instance_ids",
                    sequence([v("not-requested")]),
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
    (
      "open",
      v(fn() -> V {
        return call(prop(el(v("load-form")), "handlers"), "submit", [event])
      }),
    ),
    (
      "calculate",
      v(fn() -> V {
        return call(prop(el(v("surface-area-form")), "handlers"), "submit", [
          event,
        ])
      }),
    ),
    (
      "choose",
      v(fn(ids : V) -> V {
        call(prop(el(v("surface-area-targets")), "children"), "forEach", [
          v(fn(option : V) -> V {
            return put(
              option,
              "selected",
              call(ids, "includes", [prop(option, "value")]),
            )
          }),
        ])
        |> ignore
        call(prop(el(v("surface-area-targets")), "handlers"), "change", [])
        |> ignore
        undef()
      }),
    ),
    (
      "links",
      v(fn() -> V { return prop(el(v("surface-area-downloads")), "children") }),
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
            v("../fixtures/reference-surface-area.layout.json"),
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
          "production UI selects references, shows literal area, exports CSV/JSON and invalidates applied edits or selection changes",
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("surface-area-controls")]), "disabled"),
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
                  prop(
                    prop(
                      call(ui, "el", [v("surface-area-targets")]),
                      "selectedOptions",
                    ),
                    "length",
                  ),
                  v(3),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(ui, "choose", [sequence([v("base"), v("selected-bracket")])])
            })
            |> ignore
            wait(() => call(ui, "calculate", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(
                    call(ui, "el", [v("surface-area-status")]),
                    "textContent",
                  ),
                  make(global_value("RegExp"), [v("Total: 500 mm²"), v("")]),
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
                    call(ui, "el", [v("surface-area-status")]),
                    "textContent",
                  ),
                  make(global_value("RegExp"), [
                    v("Not exposed exterior area"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "links", []), "length"), v(2)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(lookup(call(ui, "links", []), v(0)), "download"),
                  v("surface-panels.surface-area.json"),
                ],
              )
            })
            |> ignore
            let first_url : V = @host.checked(() => {
              prop(lookup(call(ui, "links", []), v(0)), "href")
            })
            let report : V = call(global_value("JSON"), "parse", [
              wait(() => {
                call(call(prop(ui, "blobs"), "get", [first_url]), "text", [])
              }),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(report, "instance_ids"),
                  sequence([v("base"), v("selected-bracket")]),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                call(
                  call(prop(ui, "blobs"), "get", [
                    prop(lookup(call(ui, "links", []), v(1)), "href"),
                  ]),
                  "text",
                  [],
                )
              }),
              prop(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_5"),
                      "measureReferenceSurfaceArea",
                    ),
                    [
                      obj([
                        ("layout", layout.val),
                        ("instance_ids", prop(report, "instance_ids")),
                      ]),
                    ],
                  ),
                  "exports",
                ),
                "csv",
              ),
            ])
            |> ignore
            @host.checked(() => call(ui, "choose", [sequence([v("upright")])]))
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
                call(prop(ui, "revoked"), "includes", [first_url]),
              ])
            })
            |> ignore
            wait(() => call(ui, "calculate", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(
                    call(ui, "el", [v("surface-area-status")]),
                    "textContent",
                  ),
                  make(global_value("RegExp"), [v("Total: 1350 mm²"), v("")]),
                ],
              )
            })
            |> ignore
            let previous : V = @host.checked(() => {
              prop(lookup(call(ui, "links", []), v(0)), "href")
            })
            @host.checked(() => {
              put(call(ui, "el", [v("scale")]), "value", v("2"))
            })
            |> ignore
            @host.checked(() => {
              call(prop(call(ui, "el", [v("scale")]), "handlers"), "input", [])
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
                call(prop(ui, "revoked"), "includes", [previous]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("surface-area-controls")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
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
            wait(() => {
              call(
                prop(call(ui, "el", [v("edit-form")]), "handlers"),
                "submit",
                [prop(ui, "event")],
              )
            })
            |> ignore
            wait(() => call(ui, "calculate", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(
                    call(ui, "el", [v("surface-area-status")]),
                    "textContent",
                  ),
                  make(global_value("RegExp"), [v("Total: 2450 mm²"), v("")]),
                ],
              )
            })
            |> ignore
            let changed : V = call(global_value("JSON"), "parse", [
              wait(() => {
                call(
                  call(prop(ui, "blobs"), "get", [
                    prop(lookup(call(ui, "links", []), v(0)), "href"),
                  ]),
                  "text",
                  [],
                )
              }),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [prop(changed, "layout_sha256"), prop(report, "layout_sha256")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    lookup(prop(changed, "parts"), v(0)),
                    "triangle_sum_area_mm2",
                  ),
                  v(800),
                ],
              )
            })
            |> ignore
            let editable : V = @host.checked(() => {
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
                  call(prop(ui, "blobs"), "get", [prop(editable, "href")]),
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
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "measureReferenceSurfaceArea",
                      ),
                      [
                        obj([
                          ("layout", saved),
                          ("instance_ids", prop(changed, "instance_ids")),
                        ]),
                      ],
                    ),
                    "layout_sha256",
                  ),
                  prop(changed, "layout_sha256"),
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
          "UI preserves valid reports on failed responses and rejects repeat, mismatched or superseded requests",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "open", [])) |> ignore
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
                  make(global_value("RegExp"), [v("Area unavailable"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => put(prop(ui, "state"), "fail", v(false)))
            |> ignore
            for mismatch in entries(sequence([v("hash"), v("selection")])) {
              @host.checked(() => put(prop(ui, "state"), "mismatch", mismatch))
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
                      v("does not match the requested layout and selection"),
                      v(""),
                    ]),
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => put(prop(ui, "state"), "mismatch", v(false)))
            |> ignore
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
                  prop(call(ui, "el", [v("surface-area-controls")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "choose", [sequence([v("upright")])]))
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
                  prop(call(ui, "el", [v("surface-area-controls")]), "disabled"),
                  v(false),
                ],
              )
            })
            |> ignore
            wait(() => call(ui, "calculate", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(
                    call(ui, "el", [v("surface-area-status")]),
                    "textContent",
                  ),
                  make(global_value("RegExp"), [v("Total: 1350 mm²"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "choose", [sequence([])])) |> ignore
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Choose at least one instance"),
                    v(""),
                  ]),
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
          "last removal clears area choices and downloads, and reopening restores the complete source workflow",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "open", [])) |> ignore
            wait(() => call(ui, "calculate", [])) |> ignore
            let old : V = @host.checked(() => {
              prop(lookup(call(ui, "links", []), v(0)), "href")
            })
            while truthy(
                    v(
                      !truthy(
                        prop(
                          call(ui, "el", [v("surface-area-controls")]),
                          "disabled",
                        ),
                      ),
                    ),
                  ) {
              wait(() => {
                call(prop(call(ui, "el", [v("remove")]), "handlers"), "click", [])
              })
              |> ignore
            }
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
                  prop(
                    prop(
                      call(ui, "el", [v("surface-area-targets")]),
                      "children",
                    ),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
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
            wait(() => call(ui, "open", [])) |> ignore
            wait(() => call(ui, "calculate", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(
                    call(ui, "el", [v("surface-area-status")]),
                    "textContent",
                  ),
                  make(global_value("RegExp"), [v("Total: 1850 mm²"), v("")]),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                call(global_value("JSON"), "parse", [
                  wait(() => {
                    call(
                      call(prop(ui, "blobs"), "get", [
                        prop(lookup(call(ui, "links", []), v(0)), "href"),
                      ]),
                      "text",
                      [],
                    )
                  }),
                ]),
                "layout_sha256",
              ),
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_4"),
                    "composeReferenceLayout",
                  ),
                  [layout.val],
                ),
                "layout_sha256",
              ),
            ])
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
