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
                @host.checked(() => {
                  fallback(call(url, "endsWith", [v("/islands")]), () => {
                    call(url, "endsWith", [v("/split-islands")])
                  })
                }),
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
                        return obj([
                          ("message", v("Island request unavailable")),
                        ])
                      })
                    }),
                  ),
                ])
              }
              let attempted = wrap_async(() => {
                let result_value : V = @host.checked(() => {
                  if truthy(call(url, "endsWith", [v("/split-islands")])) {
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "splitReferenceIslands",
                      ),
                      [input],
                    )
                  } else {
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "inspectReferenceIslands",
                      ),
                      [input],
                    )
                  }
                })
                if truthy(prop(state, "mismatch")) {
                  if truthy(prop(result_value, "island_split")) {
                    @host.checked(() => {
                      put(
                        prop(result_value, "island_split"),
                        "parent_layout_sha256",
                        call(v("0"), "repeat", [v(64)]),
                      )
                    })
                    |> ignore
                  } else {
                    @host.checked(() => {
                      put(result_value, "instance_id", v("not-selected"))
                    })
                    |> ignore
                  }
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
    (
      "open",
      v(fn() -> V {
        return call(prop(el(v("load-form")), "handlers"), "submit", [event])
      }),
    ),
    (
      "inspect",
      v(fn() -> V {
        return call(prop(el(v("islands-inspect")), "handlers"), "click", [])
      }),
    ),
    (
      "split",
      v(fn() -> V {
        return call(prop(el(v("islands-split")), "handlers"), "click", [])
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
            v("../fixtures/reference-islands.layout.json"),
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
          "production operator inspects, separates, moves an island, saves/reopens and reverses split through existing Undo/Redo",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "inspect", [])) |> ignore
            wait(() => call(ui, "split", [])) |> ignore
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
            wait(() => call(ui, "inspect", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("islands-status")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("brackets: 2 edge-connected islands"),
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
                [
                  prop(call(ui, "el", [v("islands-split")]), "disabled"),
                  v(false),
                ],
              )
            })
            |> ignore
            let catalog_url : V = @host.checked(() => {
              prop(
                lookup(
                  prop(call(ui, "el", [v("islands-download")]), "children"),
                  v(0),
                ),
                "href",
              )
            })
            let catalog : V = call(global_value("JSON"), "parse", [
              wait(() => {
                call(call(prop(ui, "blobs"), "get", [catalog_url]), "text", [])
              }),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(prop(catalog, "components"), "map", [
                    v(fn(item : V) -> V {
                      return prop(item, "parent_local_triangle_indices")
                    }),
                  ]),
                  sequence([sequence([v(0), v(2)]), sequence([v(1), v(3)])]),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => call(ui, "saved", [v(".layout.json")])),
                original,
                v("inspection does not apply an edit"),
              ],
            )
            |> ignore
            wait(() => call(ui, "split", [])) |> ignore
            let saved : V = wait(() => call(ui, "saved", [v(".layout.json")]))
            let recipe : V = wait(() => call(ui, "saved", [v(".islands.json")]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  saved,
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "splitReferenceIslands",
                      ),
                      [
                        obj([
                          ("layout", layout.val),
                          ("instance_id", v("brackets")),
                        ]),
                      ],
                    ),
                    "layout",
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
                  prop(call(ui, "el", [v("selected")]), "value"),
                  v("brackets.island-1"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("islands-restore")]), "disabled"),
                  v(false),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(ui, "revoked"), "includes", [catalog_url]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(ui, "el", [v("islands-download")]), "children"),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("islands-split")]), "disabled"),
                  v(true),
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("islands-restore")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            wait(() => call(ui, "click", [v("layout-redo")])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".layout.json")])), saved],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".islands.json")])), recipe],
            )
            |> ignore
            @host.checked(() => put(call(ui, "el", [v("tz")]), "value", v("30")))
            |> ignore
            @host.checked(() => {
              call(prop(call(ui, "el", [v("tz")]), "handlers"), "input", [])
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
            let moved : V = wait(() => call(ui, "saved", [v(".layout.json")]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  lookup(
                    prop(
                      prop(lookup(prop(moved, "instances"), v(0)), "transform"),
                      "translation_mm",
                    ),
                    v(2),
                  ),
                  v(30),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(prop(moved, "instances"), "slice", [v(1)]),
                  call(prop(saved, "instances"), "slice", [v(1)]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("islands-restore")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(
                  !truthy(
                    call(
                      prop(call(ui, "el", [v("downloads")]), "children"),
                      "some",
                      [
                        v(fn(link : V) -> V {
                          return call(prop(link, "download"), "endsWith", [
                            v(".islands.json"),
                          ])
                        }),
                      ],
                    ),
                  ),
                ),
              ])
            })
            |> ignore
            wait(() => call(ui, "click", [v("layout-undo")])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".islands.json")])), recipe],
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
                            call(global_value("JSON"), "stringify", [saved])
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
              [wait(() => call(ui, "saved", [v(".layout.json")])), saved],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("layout-undo")]), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => call(ui, "inspect", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("islands-status")]), "textContent"),
                  make(global_value("RegExp"), [v("Nothing to separate"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("islands-split")]), "disabled"),
                  v(true),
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
          "failed, mismatched and repeated requests preserve last good layout; dirty fields and selection invalidate the catalog",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "open", [])) |> ignore
            wait(() => call(ui, "inspect", [])) |> ignore
            let links : V = @host.checked(() => {
              prop(call(ui, "el", [v("downloads")]), "children")
            })
            let catalog_url : V = @host.checked(() => {
              prop(
                lookup(
                  prop(call(ui, "el", [v("islands-download")]), "children"),
                  v(0),
                ),
                "href",
              )
            })
            for mode in entries(sequence([v("fail"), v("mismatch")])) {
              @host.checked(() => {
                put(prop(ui, "state"), "fail", v(same(mode, v("fail"))))
              })
              |> ignore
              @host.checked(() => {
                put(prop(ui, "state"), "mismatch", v(same(mode, v("mismatch"))))
              })
              |> ignore
              wait(() => call(ui, "inspect", [])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      lookup(
                        prop(
                          call(ui, "el", [v("islands-download")]),
                          "children",
                        ),
                        v(0),
                      ),
                      "href",
                    ),
                    catalog_url,
                  ],
                )
              })
              |> ignore
              wait(() => call(ui, "split", [])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(call(ui, "el", [v("downloads")]), "children"), links],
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
              put(call(ui, "el", [v("tx")]), "value", v("101"))
            })
            |> ignore
            @host.checked(() => {
              call(prop(call(ui, "el", [v("tx")]), "handlers"), "input", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("islands-controls")]), "disabled"),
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
                    prop(call(ui, "el", [v("islands-download")]), "children"),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            let count : V = prop(prop(ui, "calls"), "length")
            wait(() => call(ui, "inspect", [])) |> ignore
            wait(() => call(ui, "split", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), count],
              )
            })
            |> ignore
            wait(() => call(ui, "click", [v("discard-placement")])) |> ignore
            wait(() => call(ui, "inspect", [])) |> ignore
            @host.checked(() => {
              put(call(ui, "el", [v("selected")]), "value", v("marker"))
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
                  prop(
                    prop(call(ui, "el", [v("islands-download")]), "children"),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("islands-split")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(call(ui, "el", [v("selected")]), "value", v("brackets"))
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
            wait(() => call(ui, "inspect", [])) |> ignore
            @host.checked(() => put(prop(ui, "state"), "hold", v(true)))
            |> ignore
            let pending : V = @host.checked(() => call(ui, "split", []))
            let submitted : V = prop(prop(ui, "calls"), "length")
            wait(() => call(ui, "split", [])) |> ignore
            wait(() => call(ui, "inspect", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), submitted],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("islands-controls")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            let release : V = prop(prop(ui, "state"), "hold")
            @host.checked(() => put(prop(ui, "state"), "hold", absent))
            |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => pending) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  wait(() => call(ui, "saved", [v(".layout.json")])),
                  "instances",
                ),
                "length",
              ),
              v(3),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("islands-controls")]), "disabled"),
                  v(false),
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
          "recipe reopening restores original sources on demand; last removal clears inspection and recipe controls",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "open", [])) |> ignore
            wait(() => call(ui, "inspect", [])) |> ignore
            wait(() => call(ui, "split", [])) |> ignore
            let recipe : V = wait(() => call(ui, "saved", [v(".islands.json")]))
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
                            call(global_value("JSON"), "stringify", [recipe])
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Island recipe reopened"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".islands.json")])), recipe],
            )
            |> ignore
            wait(() => call(ui, "click", [v("islands-restore")])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => call(ui, "saved", [v(".layout.json")])),
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_4"),
                      "composeReferenceLayout",
                    ),
                    [layout.val],
                  ),
                  "layout",
                ),
              ],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("selected")]), "value"), v("brackets")],
              )
            })
            |> ignore
            wait(() => call(ui, "inspect", [])) |> ignore
            let old : V = @host.checked(() => {
              prop(
                lookup(
                  prop(call(ui, "el", [v("islands-download")]), "children"),
                  v(0),
                ),
                "href",
              )
            })
            while truthy(
                    v(
                      !truthy(
                        prop(
                          call(ui, "el", [v("islands-controls")]),
                          "disabled",
                        ),
                      ),
                    ),
                  ) {
              wait(() => call(ui, "click", [v("remove")])) |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(ui, "el", [v("islands-download")]), "children"),
                    "length",
                  ),
                  v(0),
                ],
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
                  prop(call(ui, "el", [v("islands-restore")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            let count : V = prop(prop(ui, "calls"), "length")
            wait(() => call(ui, "inspect", [])) |> ignore
            wait(() => call(ui, "split", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), count],
              )
            })
            |> ignore
            wait(() => call(ui, "click", [v("layout-undo")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("islands-controls")]), "disabled"),
                  v(false),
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
