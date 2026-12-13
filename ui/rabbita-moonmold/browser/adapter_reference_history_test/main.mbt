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
  then_value,
  default_value,
  type_name,
  wait,
  promise,
  scalar,
  wrap_async,
}

///|
let api_bindings : V = obj([])

///|
let html : Ref[V] = Ref(undef())

///|
let seed : Ref[V] = Ref(undef())

///|
let clone : Ref[V] = Ref(undef())

///|
let single : Ref[V] = Ref(undef())

///|
let event : Ref[V] = Ref(undef())

///|
fn harness(arg_0 : V) -> V {
  let group_1283 : V = default_value(arg_0, () => obj([]))
  let page : V = default_value(prop(group_1283, "page"), () => html.val)
  let transport : V = prop(group_1283, "transport")
  let elements : V = make(global_value("Map"), [])
  let blobs : V = make(global_value("Map"), [])
  let revoked : V = sequence([])
  let calls : V = sequence([])
  let mut serial : V = v(0)
  let mut failure : V = v(false)
  let mut mismatch : V = v(false)
  let mut hold : V = v(false)
  let mut release : V = undef()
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
                let items : V = @host.call(args_list, "slice", [@host.v(0)])
                call(
                  prop(receiver, "children"),
                  "push",
                  spread([v(call(global_value("Array"), "from", [items]))]).cast(),
                )
                |> ignore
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
  put(el(v("preview")), "width", v(1000)) |> ignore
  put(el(v("preview")), "height", v(400)) |> ignore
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
        ("arc", v(fn() -> V { undef() })),
        ("fill", v(fn() -> V { undef() })),
      ])
    }),
  )
  |> ignore
  for
    id in entries(
      sequence([v("layout-undo"), v("layout-redo"), v("discard-placement")]),
    ) {
    put(el(id), "disabled", v(true)) |> ignore
  }
  let production_fetch : V = v(fn(url : V, options : V) -> V {
    promise(() => {
      let input : V = @host.checked(() => {
        call(global_value("JSON"), "parse", [prop(options, "body")])
      })
      @host.checked(() => {
        call(calls, "push", [obj([("url", url), ("input", input)])])
      })
      |> ignore
      if truthy(hold) {
        wait(() => {
          make(global_value("Promise"), [
            v(fn(resolve : V) -> V {
              ({
                release = resolve
                release
              })
              |> ignore
              undef()
            }),
          ])
        })
        |> ignore
      }
      if truthy(failure) {
        return obj([
          ("ok", v(false)),
          (
            "json",
            v(fn() -> V {
              promise(() => {
                return obj([
                  ("message", v("Composition temporarily unavailable")),
                ])
              })
            }),
          ),
        ])
      }
      if truthy(transport) {
        return @host.checked(() => invoke(transport, [url, options]))
      }
      let attempted = wrap_async(() => {
        if truthy(@host.checked(() => call(url, "endsWith", [v("/glb")]))) {
          return @host.checked(() => {
            obj([
              ("ok", v(true)),
              (
                "arrayBuffer",
                v(fn() -> V {
                  promise(() => {
                    return @host.checked(() => {
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_12"),
                          "exportReferenceLayoutGlb",
                        ),
                        [input],
                      )
                    })
                  })
                }),
              ),
            ])
          })
        }
        let mut next : V = undef()
        if truthy(
            @host.checked(() => call(url, "endsWith", [v("/replace-source")])),
          ) {
          @host.checked(() => {
            next = invoke(
              prop(
                prop(api_bindings, "dependency_8"),
                "replaceReferenceSources",
              ),
              [input],
            )
            next
          })
          |> ignore
        } else if truthy(
            @host.checked(() => call(url, "endsWith", [v("/cut")])),
          ) {
          @host.checked(() => {
            next = invoke(
              prop(prop(api_bindings, "dependency_9"), "cutReferenceLayout"),
              [input],
            )
            next
          })
          |> ignore
        } else if truthy(
            @host.checked(() => call(url, "endsWith", [v("/measure")])),
          ) {
          @host.checked(() => {
            next = invoke(
              prop(
                prop(api_bindings, "dependency_13"),
                "measureReferenceLayout",
              ),
              [input],
            )
            next
          })
          |> ignore
        } else if truthy(
            @host.checked(() => call(url, "endsWith", [v("/dimension-drawing")])),
          ) {
          @host.checked(() => {
            next = invoke(
              prop(
                prop(api_bindings, "dependency_11"),
                "drawReferenceDimensions",
              ),
              [input],
            )
            next
          })
          |> ignore
        } else if truthy(
            @host.checked(() => call(url, "endsWith", [v("/drawing")])),
          ) {
          @host.checked(() => {
            next = invoke(
              prop(prop(api_bindings, "dependency_10"), "drawReferenceLayout"),
              [input],
            )
            next
          })
          |> ignore
        } else if truthy(
            @host.checked(() => call(url, "endsWith", [v("/section")])),
          ) {
          @host.checked(() => {
            next = invoke(
              prop(
                prop(api_bindings, "dependency_14"),
                "sectionReferenceLayout",
              ),
              [prop(input, "layout"), prop(input, "plane")],
            )
            next
          })
          |> ignore
        } else {
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              url,
              v("/api/reference-layout/compose"),
            ])
          })
          |> ignore
          @host.checked(() => {
            next = invoke(
              prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
              [input],
            )
            next
          })
          |> ignore
        }
        if truthy(mismatch) {
          @host.checked(() => {
            put(
              next,
              "layout",
              merge([
                obj([]),
                prop(next, "layout"),
                obj([("name", v("wrong-layout-with-copied-hashes"))]),
              ]),
            )
          })
          |> ignore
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
  })
  invoke(prop(prop(api_bindings, "dependency_6"), "runInNewContext"), [
    lookup(
      call(page, "match", [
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
      ("TextDecoder", global_value("TextDecoder")),
      (
        "btoa",
        v(fn(value : V) -> V {
          return call(
            call(global_value("Buffer"), "from", [value, v("binary")]),
            "toString",
            [v("base64")],
          )
        }),
      ),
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
      ("fetch", production_fetch),
    ]),
  ])
  |> ignore
  let fire : V = v(fn(id : V, arg_1 : V) -> V {
    let type_value : V = default_value(arg_1, () => v("click"))
    return call(prop(el(id), "handlers"), string(type_value), [event.val])
  })
  let file : V = v(fn(name : V, data : V) -> V {
    let bytes : V = call(global_value("Buffer"), "from", [
      if truthy(v(same(v(type_name(data)), v("string")))) {
        data
      } else {
        call(global_value("JSON"), "stringify", [data])
      },
    ])
    return obj([
      ("name", name),
      ("size", prop(bytes, "length")),
      (
        "text",
        v(fn() -> V {
          promise(() => {
            return @host.checked(() => call(bytes, "toString", []))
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
  let load : V = v(fn(arg_0 : V) -> V {
    promise(() => {
      let layout : V = default_value(arg_0, () => seed.val)
      @host.checked(() => {
        put(
          el(v("layout-file")),
          "files",
          sequence([invoke(file, [v("saved.layout.json"), layout])]),
        )
      })
      |> ignore
      wait(() => invoke(fire, [v("load-form"), v("submit")])) |> ignore
      undef()
    })
  })
  let output : V = v(fn(suffix : V) -> V {
    promise(() => {
      let a : V = @host.checked(() => {
        call(prop(el(v("downloads")), "children"), "find", [
          v(fn(c : V) -> V {
            return call(prop(c, "download"), "endsWith", [suffix])
          }),
        ])
      })
      @host.checked(() => {
        call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
          a,
          v(
            "Missing " +
            string(suffix) +
            ": " +
            string(prop(el(v("status")), "textContent")),
          ),
        ])
      })
      |> ignore
      return @host.checked(() => {
        call(call(blobs, "get", [prop(a, "href")]), "text", [])
      })
    })
  })
  return obj([
    ("el", v(el)),
    ("blobs", blobs),
    ("revoked", revoked),
    ("calls", calls),
    ("fire", fire),
    ("file", file),
    ("load", load),
    ("output", output),
    (
      "saved",
      v(fn() -> V {
        promise(() => {
          return call(global_value("JSON"), "parse", [
            wait(() => invoke(output, [v(".layout.json")])),
          ])
        })
      }),
    ),
    (
      "report",
      v(fn() -> V {
        promise(() => {
          return call(global_value("JSON"), "parse", [
            wait(() => invoke(output, [v(".report.json")])),
          ])
        })
      }),
    ),
    (
      "edit",
      v(fn(id : V, value : V) -> V {
        promise(() => {
          @host.checked(() => {
            put(el(id), "value", invoke(global_value("String"), [value]))
          })
          |> ignore
          wait(() => invoke(fire, [id, v("input")])) |> ignore
          wait(() => invoke(fire, [v("edit-form"), v("submit")])) |> ignore
          undef()
        })
      }),
    ),
    (
      "failure",
      v(fn(value : V) -> V {
        ({
          failure = value
          failure
        })
        |> ignore
        undef()
      }),
    ),
    (
      "mismatch",
      v(fn(value : V) -> V {
        ({
          mismatch = value
          mismatch
        })
        |> ignore
        undef()
      }),
    ),
    (
      "hold",
      v(fn() -> V {
        ({
          hold = v(true)
          hold
        })
        |> ignore
        undef()
      }),
    ),
    (
      "release",
      v(fn() -> V {
        ({
          hold = v(false)
          hold
        })
        |> ignore
        invoke(release, []) |> ignore
        undef()
      }),
    ),
  ])
}

///|
let history : Ref[V] = Ref(undef())

///|
let assert_layout : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    html.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        make(global_value("URL"), [
          v("../ui/reference-layout/index.html"),
          prop(prop(api_bindings, "meta"), "url"),
        ]),
        v("utf8"),
      ])
    })
    seed.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/reference-measurement.layout.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    clone.val = v(fn(value : V) -> V {
      return invoke(global_value("structuredClone"), [value])
    })
    single.val = @host.checked(() => {
      merge([
        obj([]),
        invoke(clone.val, [seed.val]),
        obj([
          (
            "instances",
            sequence([
              invoke(clone.val, [lookup(prop(seed.val, "instances"), v(0))]),
            ]),
          ),
        ]),
      ])
    })
    event.val = obj([("preventDefault", v(fn() -> V { undef() }))])
    history.val = v(fn(h : V) -> V {
      return call(
        call(
          call(
            prop(call(h, "el", [v("history-status")]), "textContent"),
            "match",
            [
              make(global_value("RegExp"), [
                v("^(\\d+) undo · (\\d+) redo"),
                v(""),
              ]),
            ],
          ),
          "slice",
          [v(1)],
        ),
        "map",
        [global_value("Number")],
      )
    })
    assert_layout.val = v(fn(h : V, expected : V) -> V {
      promise(() => {
        let normalized : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
            [expected],
          )
        })
        let report : V = wait(() => call(h, "report", []))
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => call(h, "saved", [])),
          prop(normalized, "layout"),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "layout_sha256"),
            prop(normalized, "layout_sha256"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "geometry_sha256"),
            prop(normalized, "geometry_sha256"),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          wait(() => call(h, "output", [v(".obj")])),
          prop(prop(normalized, "exports"), "obj"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          wait(() => call(h, "output", [v(".stl")])),
          prop(prop(normalized, "exports"), "stl"),
        ])
        |> ignore
        undef()
      })
    })
    ({
      let arguments : FixedArray[V] = [
        v(
          "actual workbench handlers undo and redo placement, duplication and removal with exact exports and selection",
        ),
        v(fn() -> V {
          promise(() => {
            let h : V = @host.checked(() => harness(undef()))
            wait(() => call(h, "load", [])) |> ignore
            let baseline : V = wait(() => call(h, "saved", []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [invoke(history.val, [h]), sequence([v(0), v(0)])],
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                call(h, "el", [v("selected")]),
                "value",
                prop(lookup(prop(baseline, "instances"), v(1)), "id"),
              )
            })
            |> ignore
            wait(() => call(h, "fire", [v("selected"), v("change")])) |> ignore
            wait(() => call(h, "edit", [v("tx"), v(43)])) |> ignore
            let placed : V = wait(() => call(h, "saved", []))
            let chosen : V = @host.checked(() => {
              prop(call(h, "el", [v("selected")]), "value")
            })
            wait(() => call(h, "fire", [v("duplicate")])) |> ignore
            let duplicate : V = wait(() => call(h, "saved", []))
            let duplicate_id : V = @host.checked(() => {
              prop(call(h, "el", [v("selected")]), "value")
            })
            wait(() => call(h, "fire", [v("remove")])) |> ignore
            let removed : V = wait(() => call(h, "saved", []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [invoke(history.val, [h]), sequence([v(3), v(0)])],
              )
            })
            |> ignore
            wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
            wait(() => invoke(assert_layout.val, [h, duplicate])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("selected")]), "value"), duplicate_id],
              )
            })
            |> ignore
            wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
            wait(() => invoke(assert_layout.val, [h, placed])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("selected")]), "value"), chosen],
              )
            })
            |> ignore
            wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
            wait(() => invoke(assert_layout.val, [h, baseline])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("selected")]), "value"), chosen],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("layout-undo")]), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => call(h, "fire", [v("layout-redo")])) |> ignore
            wait(() => invoke(assert_layout.val, [h, placed])) |> ignore
            wait(() => call(h, "fire", [v("layout-redo")])) |> ignore
            wait(() => invoke(assert_layout.val, [h, duplicate])) |> ignore
            wait(() => call(h, "fire", [v("layout-redo")])) |> ignore
            wait(() => invoke(assert_layout.val, [h, removed])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("layout-redo")]), "disabled"), v(true)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                seed.val,
                call(global_value("JSON"), "parse", [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [
                        make(global_value("URL"), [
                          v("../fixtures/reference-measurement.layout.json"),
                          prop(prop(api_bindings, "meta"), "url"),
                        ]),
                        v("utf8"),
                      ],
                    )
                  }),
                ]),
              ],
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
          "remove the final reference, undo to exact source, redo empty, and undo an initial add",
        ),
        v(fn() -> V {
          promise(() => {
            let h : V = @host.checked(() => harness(undef()))
            wait(() => call(h, "load", [single.val])) |> ignore
            let initial : V = wait(() => call(h, "saved", []))
            let old_links : V = @host.checked(() => {
              call(prop(call(h, "el", [v("downloads")]), "children"), "map", [
                v(fn(a : V) -> V { return prop(a, "href") }),
              ])
            })
            wait(() => call(h, "fire", [v("remove")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(h, "el", [v("downloads")]), "children"),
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
                [prop(call(h, "el", [v("edit-controls")]), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("layout-undo")]), "disabled"), v(false)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(old_links, "every", [
                  v(fn(url : V) -> V {
                    return call(prop(h, "revoked"), "includes", [url])
                  }),
                ]),
              ])
            })
            |> ignore
            wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
            wait(() => invoke(assert_layout.val, [h, initial])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("edit-controls")]), "disabled"),
                  v(false),
                ],
              )
            })
            |> ignore
            let calls : V = prop(prop(h, "calls"), "length")
            wait(() => call(h, "fire", [v("layout-redo")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(h, "calls"), "length"), calls],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(h, "el", [v("downloads")]), "children"),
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
                [prop(call(h, "el", [v("glb-export")]), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("drawing-export")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            let fresh : V = @host.checked(() => harness(undef()))
            @host.checked(() => {
              put(
                call(fresh, "el", [v("mesh-file")]),
                "files",
                sequence([
                  call(fresh, "file", [
                    v("triangle.obj"),
                    prop(
                      prop(
                        lookup(prop(single.val, "instances"), v(0)),
                        "source",
                      ),
                      "text",
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            @host.checked(() => {
              put(call(fresh, "el", [v("source-units")]), "value", v("mm"))
            })
            |> ignore
            wait(() => call(fresh, "fire", [v("add-form"), v("submit")]))
            |> ignore
            let added : V = wait(() => call(fresh, "saved", []))
            wait(() => call(fresh, "fire", [v("layout-undo")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(fresh, "el", [v("downloads")]), "children"),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            wait(() => call(fresh, "fire", [v("layout-redo")])) |> ignore
            wait(() => invoke(assert_layout.val, [fresh, added])) |> ignore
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
          "source replacement restores original embedded bytes and reports fresh composition rather than old mutation receipts",
        ),
        v(fn() -> V {
          promise(() => {
            let h : V = @host.checked(() => harness(undef()))
            wait(() => call(h, "load", [single.val])) |> ignore
            let initial : V = wait(() => call(h, "saved", []))
            let revision : V = combine(
              prop(
                prop(lookup(prop(initial, "instances"), v(0)), "source"),
                "text",
              ),
              v("# retained revised source\n"),
            )
            @host.checked(() => {
              put(
                call(h, "el", [v("replace-file")]),
                "files",
                sequence([call(h, "file", [v("revised.obj"), revision])]),
              )
            })
            |> ignore
            @host.checked(() => {
              put(call(h, "el", [v("replace-units")]), "value", v("cm"))
            })
            |> ignore
            wait(() => call(h, "fire", [v("replace-form"), v("submit")]))
            |> ignore
            let changed : V = wait(() => call(h, "saved", []))
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  prop(wait(() => call(h, "report", [])), "replacement"),
                  "instance_ids",
                ),
                "length",
              ),
              v(1),
            ])
            |> ignore
            wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
            wait(() => invoke(assert_layout.val, [h, initial])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => call(h, "report", [])), "replacement"),
              undef(),
            ])
            |> ignore
            wait(() => call(h, "fire", [v("layout-redo")])) |> ignore
            wait(() => invoke(assert_layout.val, [h, changed])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  lookup(
                    prop(wait(() => call(h, "saved", [])), "instances"),
                    v(0),
                  ),
                  "source",
                ),
                "text",
              ),
              revision,
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => call(h, "report", [])), "replacement"),
              undef(),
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
    ({
      let arguments : FixedArray[V] = [
        v(
          "surface-cut history retains the embedded original recipe and restores its revise-cut control",
        ),
        v(fn() -> V {
          promise(() => {
            let h : V = @host.checked(() => harness(undef()))
            wait(() => call(h, "load", [single.val])) |> ignore
            let original : V = wait(() => call(h, "saved", []))
            @host.checked(() => {
              put(call(h, "el", [v("cut-axis")]), "value", v("x"))
            })
            |> ignore
            @host.checked(() => {
              put(call(h, "el", [v("cut-position")]), "value", v("1"))
            })
            |> ignore
            @host.checked(() => {
              put(call(h, "el", [v("cut-keep")]), "value", v("positive"))
            })
            |> ignore
            wait(() => call(h, "fire", [v("cut-form"), v("submit")])) |> ignore
            let cut : V = wait(() => call(h, "saved", []))
            let recipe : V = wait(() => call(h, "output", [v(".cut.json")]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("cut-restore")]), "disabled"), v(false)],
              )
            })
            |> ignore
            wait(() => call(h, "edit", [v("tx"), v(7)])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("cut-restore")]), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
            wait(() => invoke(assert_layout.val, [h, cut])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => call(h, "output", [v(".cut.json")])),
              recipe,
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("cut-restore")]), "disabled"), v(false)],
              )
            })
            |> ignore
            wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
            wait(() => invoke(assert_layout.val, [h, original])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("cut-restore")]), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => call(h, "fire", [v("layout-redo")])) |> ignore
            wait(() => invoke(assert_layout.val, [h, cut])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => call(h, "output", [v(".cut.json")])),
              recipe,
            ])
            |> ignore
            wait(() => call(h, "fire", [v("cut-restore")])) |> ignore
            wait(() => invoke(assert_layout.val, [h, original])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("layout-redo")]), "disabled"), v(true)],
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
          "failed or mismatched restoration preserves applied outputs and both stacks; pending repeats issue one request",
        ),
        v(fn() -> V {
          promise(() => {
            let h : V = @host.checked(() => harness(undef()))
            wait(() => call(h, "load", [])) |> ignore
            wait(() => call(h, "edit", [v("tx"), v(10)])) |> ignore
            let edited : V = wait(() => call(h, "saved", []))
            for mode in entries(sequence([v("failure"), v("mismatch")])) {
              let links : V = @host.checked(() => {
                prop(call(h, "el", [v("downloads")]), "children")
              })
              @host.checked(() => call(h, string(mode), [v(true)])) |> ignore
              wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
              @host.checked(() => call(h, string(mode), [v(false)])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(call(h, "el", [v("downloads")]), "children"), links],
                )
              })
              |> ignore
              wait(() => invoke(assert_layout.val, [h, edited])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [invoke(history.val, [h]), sequence([v(1), v(0)])],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "match",
                  [
                    prop(call(h, "el", [v("status")]), "textContent"),
                    make(global_value("RegExp"), [
                      v("unavailable|does not match"),
                      v(""),
                    ]),
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => call(h, "hold", [])) |> ignore
            let pending : V = @host.checked(() => {
              call(h, "fire", [v("layout-undo")])
            })
            let count : V = prop(prop(h, "calls"), "length")
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("layout-undo")]), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("layout-redo")]), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
            wait(() => call(h, "fire", [v("layout-redo")])) |> ignore
            wait(() => call(h, "fire", [v("duplicate")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(h, "calls"), "length"), count],
              )
            })
            |> ignore
            @host.checked(() => call(h, "release", [])) |> ignore
            wait(() => pending) |> ignore
            wait(() => invoke(assert_layout.val, [h, seed.val])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [invoke(history.val, [h]), sequence([v(0), v(1)])],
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
          "unapplied fields gate history until explicitly applied or discarded; failed new edits retain redo",
        ),
        v(fn() -> V {
          promise(() => {
            let h : V = @host.checked(() => harness(undef()))
            wait(() => call(h, "load", [])) |> ignore
            wait(() => call(h, "edit", [v("tx"), v(10)])) |> ignore
            wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
            @host.checked(() => put(call(h, "el", [v("tx")]), "value", v("12")))
            |> ignore
            wait(() => call(h, "fire", [v("tx"), v("input")])) |> ignore
            let count : V = prop(prop(h, "calls"), "length")
            wait(() => call(h, "fire", [v("layout-redo")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(h, "calls"), "length"), count],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("discard-placement")]), "disabled"),
                  v(false),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [invoke(history.val, [h]), sequence([v(0), v(1)])],
              )
            })
            |> ignore
            wait(() => call(h, "fire", [v("discard-placement")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("tx")]), "value"),
                  invoke(global_value("String"), [
                    lookup(
                      prop(
                        prop(
                          lookup(
                            prop(
                              prop(
                                invoke(
                                  prop(
                                    prop(api_bindings, "dependency_7"),
                                    "composeReferenceLayout",
                                  ),
                                  [seed.val],
                                ),
                                "layout",
                              ),
                              "instances",
                            ),
                            v(0),
                          ),
                          "transform",
                        ),
                        "translation_mm",
                      ),
                      v(0),
                    ),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [invoke(history.val, [h]), sequence([v(0), v(1)])],
              )
            })
            |> ignore
            wait(() => call(h, "edit", [v("scale"), v(-1.0)])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("scale|Scale"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [invoke(history.val, [h]), sequence([v(0), v(1)])],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("layout-redo")]), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => call(h, "fire", [v("discard-placement")])) |> ignore
            wait(() => call(h, "fire", [v("layout-redo")])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              lookup(
                prop(
                  prop(
                    lookup(
                      prop(wait(() => call(h, "saved", [])), "instances"),
                      v(0),
                    ),
                    "transform",
                  ),
                  "translation_mm",
                ),
                v(0),
              ),
              v(10),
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
    ({
      let arguments : FixedArray[V] = [
        v(
          "identical applied placements preserve redo, successful new edits branch it, and failed opens preserve history",
        ),
        v(fn() -> V {
          promise(() => {
            let h : V = @host.checked(() => harness(undef()))
            wait(() => call(h, "load", [])) |> ignore
            wait(() => call(h, "edit", [v("tx"), v(10)])) |> ignore
            wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
            wait(() => call(h, "fire", [v("edit-form"), v("submit")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [invoke(history.val, [h]), sequence([v(0), v(1)])],
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                call(h, "el", [v("layout-file")]),
                "files",
                sequence([call(h, "file", [v("broken.json"), v("{broken")])]),
              )
            })
            |> ignore
            wait(() => call(h, "fire", [v("load-form"), v("submit")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [invoke(history.val, [h]), sequence([v(0), v(1)])],
              )
            })
            |> ignore
            wait(() => call(h, "edit", [v("tx"), v(20)])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [invoke(history.val, [h]), sequence([v(1), v(0)])],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("layout-redo")]), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => call(h, "load", [single.val])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [invoke(history.val, [h]), sequence([v(0), v(0)])],
              )
            })
            |> ignore
            wait(() => invoke(assert_layout.val, [h, single.val])) |> ignore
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
          "restoration clears old measurement, named dimensions, drawing, section and GLB object URLs",
        ),
        v(fn() -> V {
          promise(() => {
            let h : V = @host.checked(() => harness(undef()))
            wait(() => call(h, "load", [single.val])) |> ignore
            wait(() => call(h, "edit", [v("tx"), v(10)])) |> ignore
            for side in entries(sequence([v("a"), v("b")])) {
              @host.checked(() => {
                put(
                  call(h, "el", [v("measure-" + string(side) + "-instance")]),
                  "value",
                  prop(lookup(prop(single.val, "instances"), v(0)), "id"),
                )
              })
              |> ignore
              @host.checked(() => {
                put(
                  call(h, "el", [v("measure-" + string(side) + "-vertex")]),
                  "value",
                  if truthy(v(same(side, v("a")))) {
                    v("0")
                  } else {
                    v("1")
                  },
                )
              })
              |> ignore
            }
            wait(() => call(h, "fire", [v("measure-form"), v("submit")]))
            |> ignore
            @host.checked(() => {
              put(call(h, "el", [v("dimension-name")]), "value", v("Diagonal"))
            })
            |> ignore
            wait(() => call(h, "fire", [v("dimension-add")])) |> ignore
            wait(() => call(h, "fire", [v("dimension-export")])) |> ignore
            wait(() => call(h, "fire", [v("drawing-export")])) |> ignore
            wait(() => call(h, "fire", [v("glb-export")])) |> ignore
            @host.checked(() => {
              put(call(h, "el", [v("section-axis")]), "value", v("x"))
            })
            |> ignore
            @host.checked(() => {
              put(call(h, "el", [v("section-position")]), "value", v("11"))
            })
            |> ignore
            wait(() => call(h, "fire", [v("section-form"), v("submit")]))
            |> ignore
            let containers : V = sequence([
              v("measure-download"),
              v("dimension-save"),
              v("dimension-download"),
              v("drawing-download"),
              v("glb-download"),
              v("section-downloads"),
            ])
            let old : V = sequence([])
            for id in entries(containers) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "ok",
                  [
                    prop(prop(call(h, "el", [id]), "children"), "length"),
                    combine(
                      combine(id, v(": ")),
                      prop(call(h, "el", [v("status")]), "textContent"),
                    ),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  old,
                  "push",
                  spread([
                    v(
                      call(global_value("Array"), "from", [
                        call(
                          call(prop(call(h, "el", [id]), "children"), "map", [
                            v(fn(a : V) -> V { return prop(a, "href") }),
                          ]),
                          "filter",
                          [global_value("Boolean")],
                        ),
                      ]),
                    ),
                  ]).cast(),
                )
              })
              |> ignore
            }
            wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
            wait(() => invoke(assert_layout.val, [h, single.val])) |> ignore
            for id in entries(containers) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(prop(call(h, "el", [id]), "children"), "length"),
                    v(0),
                    id,
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(old, "every", [
                  v(fn(url : V) -> V {
                    return call(prop(h, "revoked"), "includes", [url])
                  }),
                ]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("measure-a-vertex")]), "value"), v("")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("section-preview")]), "hidden"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("dimension-export")]), "disabled"),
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
          "session retains at most twenty applied states, with contiguous nearest undo and redo",
        ),
        v(fn() -> V {
          promise(() => {
            let h : V = @host.checked(() => harness(undef()))
            wait(() => call(h, "load", [single.val])) |> ignore
            for x = v(1); truthy(v(number(x) <= 23.0)); x = v(number(x) + 1.0) {
              wait(() => call(h, "edit", [v("tx"), x])) |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [invoke(history.val, [h]), sequence([v(20), v(0)])],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("history-status")]), "textContent"),
                  make(global_value("RegExp"), [v("limit reached"), v("")]),
                ],
              )
            })
            |> ignore
            for x = v(22); truthy(v(number(x) >= 3.0)); x = v(number(x) - 1.0) {
              wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  lookup(
                    prop(
                      prop(
                        lookup(
                          prop(wait(() => call(h, "saved", [])), "instances"),
                          v(0),
                        ),
                        "transform",
                      ),
                      "translation_mm",
                    ),
                    v(0),
                  ),
                  x,
                ],
              )
              |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("layout-undo")]), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [invoke(history.val, [h]), sequence([v(0), v(20)])],
              )
            })
            |> ignore
            for x = v(4); truthy(v(number(x) <= 23.0)); x = v(number(x) + 1.0) {
              wait(() => call(h, "fire", [v("layout-redo")])) |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  lookup(
                    prop(
                      prop(
                        lookup(
                          prop(wait(() => call(h, "saved", [])), "instances"),
                          v(0),
                        ),
                        "transform",
                      ),
                      "translation_mm",
                    ),
                    v(0),
                  ),
                  x,
                ],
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
          "large embedded sources are bounded by retained UTF-16 snapshot text, without limiting current valid layout",
        ),
        v(fn() -> V {
          promise(() => {
            let large : V = @host.checked(() => invoke(clone.val, [single.val]))
            @host.checked(() => {
              put(
                large,
                "instances",
                call(global_value("Array"), "from", [
                  obj([("length", v(4))]),
                  v(fn(__value : V, i : V) -> V {
                    return merge([
                      obj([]),
                      invoke(clone.val, [
                        lookup(prop(single.val, "instances"), v(0)),
                      ]),
                      obj([("id", v("large-" + string(i)))]),
                    ])
                  }),
                ]),
              )
            })
            |> ignore
            for item in entries(prop(large, "instances")) {
              @host.checked(() => {
                put(
                  prop(item, "source"),
                  "text",
                  combine(
                    prop(prop(item, "source"), "text"),
                    combine(
                      combine(v("#"), call(v("x"), "repeat", [v(310000)])),
                      v("\n"),
                    ),
                  ),
                )
              })
              |> ignore
            }
            let h : V = @host.checked(() => harness(undef()))
            wait(() => call(h, "load", [large])) |> ignore
            for x = v(1); truthy(v(number(x) <= 9.0)); x = v(number(x) + 1.0) {
              wait(() => call(h, "edit", [v("tx"), x])) |> ignore
            }
            let group_15005 : V = @host.checked(() => invoke(history.val, [h]))
            let undos : V = opt(group_15005, "0")
            let redos : V = opt(group_15005, "1")
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                then_value(v(number(undos) > 0.0), () => v(number(undos) < 9.0)),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [redos, v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("history-status")]), "textContent"),
                  make(global_value("RegExp"), [v("limit reached"), v("")]),
                ],
              )
            })
            |> ignore
            for n = v(0)
                truthy(v(number(n) < number(undos)))
                n = v(number(n) + 1.0) {
              wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "el", [v("layout-undo")]), "disabled"), v(true)],
              )
            })
            |> ignore
            let retained_text : V = v(
              scalar(
                wait(() => call(h, "output", [v(".layout.json")])),
                "length",
              ) *
              2.0,
            )
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(
                  number(retained_text) * number(undos) < 17.0 * 1024.0 * 1024.0,
                ),
              ])
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  lookup(
                    prop(wait(() => call(h, "saved", [])), "instances"),
                    v(0),
                  ),
                  "source",
                ),
                "text",
              ),
              prop(
                prop(lookup(prop(large, "instances"), v(0)), "source"),
                "text",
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
    ({
      let arguments : FixedArray[V] = [
        v(
          "new page sessions have no history and do not restore source bytes from storage",
        ),
        v(fn() -> V {
          promise(() => {
            let first : V = @host.checked(() => harness(undef()))
            wait(() => call(first, "load", [])) |> ignore
            wait(() => call(first, "edit", [v("tx"), v(7)])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [invoke(history.val, [first]), sequence([v(1), v(0)])],
              )
            })
            |> ignore
            let second : V = @host.checked(() => harness(undef()))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(second, "el", [v("layout-undo")]), "disabled"),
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
                    prop(call(second, "el", [v("downloads")]), "children"),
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
                [prop(prop(second, "calls"), "length"), v(0)],
              )
            })
            |> ignore
            ({
              let pending_item = call(second, "load", [
                wait(() => call(first, "saved", [])),
              ])
              wait(() => pending_item)
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [invoke(history.val, [second]), sequence([v(0), v(0)])],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              lookup(
                prop(
                  prop(
                    lookup(
                      prop(wait(() => call(second, "saved", [])), "instances"),
                      v(0),
                    ),
                    "transform",
                  ),
                  "translation_mm",
                ),
                v(0),
              ),
              v(7),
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
    ({
      let arguments : FixedArray[V] = [
        v(
          "served production page performs exact undo/redo through real loopback composer without a browser",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let workspace : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [
                    invoke(prop(prop(api_bindings, "dependency_3"), "tmpdir"), []),
                    v("moonmold-history-"),
                  ],
                ),
              ])
            })
            let server : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_15"),
                  "createOperatorServer",
                ),
                [obj([("workspaceRoot", workspace)])],
              )
            })
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V, reject : V) -> V {
                  call(server, "once", [v("error"), reject]) |> ignore
                  call(server, "listen", [v(0), v("127.0.0.1"), resolve])
                  |> ignore
                  undef()
                }),
              ])
            })
            |> ignore
            call(t, "after", [
              v(fn() -> V {
                promise(() => {
                  wait(() => {
                    make(global_value("Promise"), [
                      v(fn(resolve : V) -> V {
                        return call(server, "close", [resolve])
                      }),
                    ])
                  })
                  |> ignore
                  wait(() => {
                    invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
                      workspace,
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  page,
                  make(global_value("RegExp"), [v("Undo layout change"), v("")]),
                ],
              )
            })
            |> ignore
            let syntax : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_5"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence([v("--input-type=module"), v("--check")]),
                obj([
                  (
                    "input",
                    lookup(
                      call(page, "match", [
                        make(global_value("RegExp"), [
                          v("<script type=\"module\">([\\s\\S]*?)<\\/script>"),
                          v(""),
                        ]),
                      ]),
                      v(1),
                    ),
                  ),
                  ("encoding", v("utf8")),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(syntax, "status"), v(0), prop(syntax, "stderr")],
              )
            })
            |> ignore
            let h : V = @host.checked(() => {
              harness(
                obj([
                  ("page", page),
                  (
                    "transport",
                    v(fn(url : V, options : V) -> V {
                      return invoke(global_value("fetch"), [
                        combine(base, url),
                        options,
                      ])
                    }),
                  ),
                ]),
              )
            })
            wait(() => call(h, "load", [])) |> ignore
            wait(() => call(h, "edit", [v("tx"), v(52)])) |> ignore
            let edited : V = wait(() => call(h, "saved", []))
            wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
            wait(() => invoke(assert_layout.val, [h, seed.val])) |> ignore
            wait(() => call(h, "fire", [v("layout-redo")])) |> ignore
            wait(() => invoke(assert_layout.val, [h, edited])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(prop(h, "calls"), "map", [
                    v(fn(c : V) -> V { return prop(c, "url") }),
                  ]),
                  call(invoke(global_value("Array"), [v(4)]), "fill", [
                    v("/api/reference-layout/compose"),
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
    obj([])
  })
}
