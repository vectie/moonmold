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
  wait,
  promise,
  wrap_async,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let recipe : Ref[V] = Ref(undef())

///|
let html : Ref[V] = Ref(undef())

///|
let layout_html : Ref[V] = Ref(undef())

///|
let drawing : Ref[V] = Ref(undef())

///|
let svg_drawing : Ref[V] = Ref(undef())

///|
fn harness() -> V {
  let elements : V = make(global_value("Map"), [])
  let blobs : V = make(global_value("Map"), [])
  let revoked : V = sequence([])
  let calls : V = sequence([])
  let state : V = obj([
    ("fail", v(false)),
    ("mismatch", v(false)),
    ("mismatchCutout", v(false)),
    ("mismatchTolerance", v(false)),
    ("hold", v(false)),
  ])
  let lines : V = sequence([])
  let mut serial : V = v(0)
  fn el(id : V) -> V {
    if truthy(v(!truthy(call(elements, "has", [id])))) {
      call(elements, "set", [
        id,
        obj([
          ("value", v("")),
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
              let child : V = @host.prop(args_list, "0")
              call(prop(receiver, "children"), "push", [child]) |> ignore
              undef()
            }),
          ),
        ]),
      ])
      |> ignore
    }
    return call(elements, "get", [id])
  }
  put(el(v("preview")), "width", v(560)) |> ignore
  put(el(v("preview")), "height", v(440)) |> ignore
  put(
    el(v("preview")),
    "getContext",
    v(fn() -> V {
      return obj([
        ("clearRect", v(fn() -> V { undef() })),
        ("beginPath", v(fn() -> V { undef() })),
        (
          "moveTo",
          @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
            let p : V = @host.call(args_list, "slice", [@host.v(0)])
            call(lines, "push", [p]) |> ignore
            undef()
          }),
        ),
        (
          "lineTo",
          @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
            let p : V = @host.call(args_list, "slice", [@host.v(0)])
            call(lines, "push", [p]) |> ignore
            undef()
          }),
        ),
        ("stroke", v(fn() -> V { undef() })),
      ])
    }),
  )
  |> ignore
  put(el(v("profile-name")), "value", prop(recipe.val, "name")) |> ignore
  put(el(v("units")), "value", prop(recipe.val, "units")) |> ignore
  put(
    el(v("height")),
    "value",
    invoke(global_value("String"), [prop(recipe.val, "height")]),
  )
  |> ignore
  put(
    el(v("points")),
    "value",
    call(global_value("JSON"), "stringify", [prop(recipe.val, "vertices")]),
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
        ]),
      ),
      ("Blob", global_value("Blob")),
      ("TextDecoder", global_value("TextDecoder")),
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
                      return obj([("message", v("Build unavailable"))])
                    })
                  }),
                ),
              ])
            }
            let attempted = wrap_async(() => {
              let result_value : V = @host.checked(() => {
                if truthy(call(url, "endsWith", [v("svg-inspect")])) {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "inspectReferenceSvg",
                    ),
                    [input],
                  )
                } else if truthy(call(url, "endsWith", [v("svg-import")])) {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "importReferenceSvgProfile",
                    ),
                    [input],
                  )
                } else if truthy(call(url, "endsWith", [v("dxf-inspect")])) {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "inspectReferenceDxf",
                    ),
                    [input],
                  )
                } else if truthy(call(url, "endsWith", [v("dxf-import")])) {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "importReferenceDxfProfile",
                    ),
                    [input],
                  )
                } else {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_4"),
                      "extrudeReferenceProfile",
                    ),
                    [input],
                  )
                }
              })
              if truthy(
                  then_value(prop(state, "mismatch"), () => {
                    prop(result_value, "extrusion")
                  }),
                ) {
                @host.checked(() => {
                  put(
                    prop(prop(result_value, "extrusion"), "recipe"),
                    "height",
                    combine(
                      prop(
                        prop(prop(result_value, "extrusion"), "recipe"),
                        "height",
                      ),
                      v(1),
                    ),
                  )
                })
                |> ignore
              }
              if truthy(
                  then_value(prop(state, "mismatchCutout"), () => {
                    prop(result_value, "extrusion")
                  }),
                ) {
                @host.checked(() => {
                  put(
                    prop(prop(result_value, "extrusion"), "recipe"),
                    "cutout",
                    absent,
                  )
                })
                |> ignore
              }
              if truthy(
                  then_value(prop(state, "mismatchTolerance"), () => {
                    opt(prop(result_value, "svg_import"), "approximation")
                  }),
                ) {
                @host.checked(() => {
                  put(
                    prop(prop(result_value, "svg_import"), "approximation"),
                    "max_error",
                    v(
                      number(
                        prop(
                          prop(
                            prop(result_value, "svg_import"),
                            "approximation",
                          ),
                          "max_error",
                        ),
                      ) *
                      number(v(2)),
                    ),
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
    ("lines", lines),
    (
      "build",
      v(fn() -> V {
        return call(prop(el(v("profile-form")), "handlers"), "submit", [event])
      }),
    ),
    (
      "open",
      v(fn() -> V {
        return call(prop(el(v("open-form")), "handlers"), "submit", [event])
      }),
    ),
    (
      "change",
      v(fn(id : V, value : V) -> V {
        put(el(id), "value", value) |> ignore
        call(prop(el(id), "handlers"), "input", []) |> ignore
        undef()
      }),
    ),
    (
      "file",
      v(fn(value : V) -> V {
        let bytes : V = call(global_value("Buffer"), "from", [
          call(global_value("JSON"), "stringify", [value]),
        ])
        put(
          el(v("profile-file")),
          "files",
          sequence([
            obj([
              ("size", prop(bytes, "length")),
              ("arrayBuffer", v(fn() -> V { promise(() => { return bytes }) })),
            ]),
          ]),
        )
        |> ignore
        undef()
      }),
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
fn layout_harness(saved_layout : V) -> V {
  let elements : V = make(global_value("Map"), [])
  let blobs : V = make(global_value("Map"), [])
  let calls : V = sequence([])
  let mut serial : V = v(0)
  let el : V = v(fn(id : V) -> V {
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
  })
  put(invoke(el, [v("preview")]), "width", v(1000)) |> ignore
  put(invoke(el, [v("preview")]), "height", v(400)) |> ignore
  put(
    invoke(el, [v("preview")]),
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
  let text : V = call(global_value("JSON"), "stringify", [saved_layout])
  put(
    invoke(el, [v("layout-file")]),
    "files",
    sequence([
      obj([
        ("size", call(global_value("Buffer"), "byteLength", [text])),
        ("text", v(fn() -> V { promise(() => { return text }) })),
      ]),
    ]),
  )
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_3"), "runInNewContext"), [
    lookup(
      call(layout_html.val, "match", [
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
          ("getElementById", el),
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
                "layout:" +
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
          ("revokeObjectURL", v(fn() -> V { undef() })),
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
            let attempted = wrap_async(() => {
              return @host.checked(() => {
                obj([
                  ("ok", v(true)),
                  (
                    "json",
                    v(fn() -> V {
                      promise(() => {
                        return @host.checked(() => {
                          if truthy(call(url, "endsWith", [v("/volume")])) {
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_6"),
                                "measureReferenceVolume",
                              ),
                              [input],
                            )
                          } else {
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_5"),
                                "composeReferenceLayout",
                              ),
                              [input],
                            )
                          }
                        })
                      })
                    }),
                  ),
                ])
              })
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
    ("el", el),
    ("calls", calls),
    (
      "open",
      v(fn() -> V {
        return call(prop(invoke(el, [v("load-form")]), "handlers"), "submit", [
          event,
        ])
      }),
    ),
    (
      "measure",
      v(fn() -> V {
        put(invoke(el, [v("measurement-mode")]), "value", v("volume")) |> ignore
        call(prop(invoke(el, [v("measurement-mode")]), "handlers"), "change", [])
        |> ignore
        return call(
          prop(invoke(el, [v("surface-area-form")]), "handlers"),
          "submit",
          [event],
        )
      }),
    ),
    (
      "apply",
      v(fn() -> V {
        return call(prop(invoke(el, [v("edit-form")]), "handlers"), "submit", [
          event,
        ])
      }),
    ),
    (
      "saved",
      v(fn() -> V {
        promise(() => {
          return call(global_value("JSON"), "parse", [
            wait(() => {
              call(
                call(blobs, "get", [
                  prop(
                    call(
                      prop(invoke(el, [v("downloads")]), "children"),
                      "find",
                      [
                        v(fn(link : V) -> V {
                          return call(prop(link, "download"), "endsWith", [
                            v(".layout.json"),
                          ])
                        }),
                      ],
                    ),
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
    (
      "report",
      v(fn() -> V {
        promise(() => {
          return call(global_value("JSON"), "parse", [
            wait(() => {
              call(
                call(blobs, "get", [
                  prop(
                    lookup(
                      prop(
                        invoke(el, [v("surface-area-downloads")]),
                        "children",
                      ),
                      v(0),
                    ),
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
    recipe.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/reference-extrusion.profile.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    html.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        make(global_value("URL"), [
          v("../ui/reference-profile/index.html"),
          prop(prop(api_bindings, "meta"), "url"),
        ]),
        v("utf8"),
      ])
    })
    layout_html.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        make(global_value("URL"), [
          v("../ui/reference-layout/index.html"),
          prop(prop(api_bindings, "meta"), "url"),
        ]),
        v("utf8"),
      ])
    })
    drawing.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        make(global_value("URL"), [
          v("../fixtures/reference-outlines.dxf"),
          prop(prop(api_bindings, "meta"), "url"),
        ]),
        v("utf8"),
      ])
    })
    svg_drawing.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        make(global_value("URL"), [
          v("../fixtures/reference-outlines.svg"),
          prop(prop(api_bindings, "meta"), "url"),
        ]),
        v("utf8"),
      ])
    })
    ({
      let arguments : FixedArray[V] = [
        v(
          "production page builds a concave profile, edits height, saves recipe/layout, reopens and previews views",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("restore")]), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(lookup(prop(ui, "calls"), v(0)), "url"),
                  v("/api/reference-profile/extrude"),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".profile.json")])), recipe.val],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "composeReferenceLayout",
                      ),
                      [wait(() => call(ui, "saved", [v(".layout.json")]))],
                    ),
                    "bounds",
                  ),
                  "size",
                ),
                sequence([v(40), v(30), v(8)]),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(ui, "saved", [v(".extrusion-report.json")])),
                "physical_authority",
              ),
              v(false),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(ui, "el", [v("downloads")]), "children"),
                    "length",
                  ),
                  v(5),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("summary")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("12 vertices · 20 triangles"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(ui, "lines"), "every", [
                  v(fn(p : V) -> V {
                    return call(p, "every", [
                      prop(global_value("Number"), "isFinite"),
                    ])
                  }),
                ]),
              ])
            })
            |> ignore
            let first : V = @host.checked(() => {
              prop(
                lookup(prop(call(ui, "el", [v("downloads")]), "children"), v(0)),
                "href",
              )
            })
            @host.checked(() => call(ui, "change", [v("height"), v("12")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("Unbuilt edits"), v("")]),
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
                    lookup(
                      prop(call(ui, "el", [v("downloads")]), "children"),
                      v(0),
                    ),
                    "href",
                  ),
                  first,
                ],
              )
            })
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(ui, "revoked"), "includes", [first]),
              ])
            })
            |> ignore
            let revised : V = wait(() => call(ui, "saved", [v(".profile.json")]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(revised, "height"), v(12)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "composeReferenceLayout",
                      ),
                      [wait(() => call(ui, "saved", [v(".layout.json")]))],
                    ),
                    "bounds",
                  ),
                  "size",
                ),
                sequence([v(40), v(30), v(12)]),
              ],
            )
            |> ignore
            let hash : V = prop(
              wait(() => call(ui, "saved", [v(".extrusion-report.json")])),
              "geometry_sha256",
            )
            @host.checked(() => {
              call(prop(call(ui, "el", [v("view-top")]), "handlers"), "click", [])
            })
            |> ignore
            @host.checked(() => {
              call(prop(call(ui, "el", [v("view-iso")]), "handlers"), "click", [])
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(ui, "saved", [v(".extrusion-report.json")])),
                "geometry_sha256",
              ),
              hash,
            ])
            |> ignore
            @host.checked(() => call(ui, "file", [recipe.val])) |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("reopened"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("height")]), "value"), v("8")],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".profile.json")])), recipe.val],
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
          "production page imports selected DXF outline then edits and reopens its portable profile",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            let bytes : V = @host.checked(() => {
              call(global_value("Buffer"), "from", [drawing.val])
            })
            @host.checked(() => {
              put(
                call(ui, "el", [v("dxf-file")]),
                "files",
                sequence([
                  obj([
                    ("size", prop(bytes, "length")),
                    (
                      "arrayBuffer",
                      v(fn() -> V { promise(() => { return bytes }) }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("dxf-form")]), "handlers"),
                "submit",
                [obj([("preventDefault", v(fn() -> V { undef() }))])],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(lookup(prop(ui, "calls"), v(0)), "url"),
                  v("/api/reference-profile/dxf-inspect"),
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
                    prop(call(ui, "el", [v("dxf-entity")]), "children"),
                    "length",
                  ),
                  v(2),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("dxf-import")]), "disabled"), v(false)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("dxf-summary")]), "textContent"),
                  make(global_value("RegExp"), [v("3 drawing entities"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("dxf-import")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "composeReferenceLayout",
                      ),
                      [wait(() => call(ui, "saved", [v(".layout.json")]))],
                    ),
                    "bounds",
                  ),
                  "size",
                ),
                sequence([v(40), v(30), v(8)]),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(ui, "saved", [v(".dxf-import-report.json")])),
                "entity_index",
              ),
              v(1),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(ui, "el", [v("downloads")]), "children"),
                    "length",
                  ),
                  v(6),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(call(ui, "el", [v("dxf-entity")]), "value", v("3"))
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(call(ui, "el", [v("dxf-entity")]), "handlers"),
                "change",
                [],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("units"), v("cm")]))
            |> ignore
            @host.checked(() => call(ui, "change", [v("height"), v("2")]))
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("dxf-import")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "composeReferenceLayout",
                      ),
                      [wait(() => call(ui, "saved", [v(".layout.json")]))],
                    ),
                    "bounds",
                  ),
                  "size",
                ),
                sequence([v(200), v(200), v(20)]),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(ui, "saved", [v(".dxf-import-report.json")])),
                "layer",
              ),
              v("TRIANGLE"),
            ])
            |> ignore
            let imported : V = wait(() => {
              call(ui, "saved", [v(".profile.json")])
            })
            @host.checked(() => call(ui, "change", [v("height"), v("3")]))
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "composeReferenceLayout",
                      ),
                      [wait(() => call(ui, "saved", [v(".layout.json")]))],
                    ),
                    "bounds",
                  ),
                  "size",
                ),
                sequence([v(200), v(200), v(30)]),
              ],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(ui, "el", [v("downloads")]), "children"),
                    "length",
                  ),
                  v(5),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "file", [imported])) |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".profile.json")])), imported],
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
          "DXF file and selection changes suppress stale replies; failures preserve current fields/build",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "build", [])) |> ignore
            let links : V = @host.checked(() => {
              prop(call(ui, "el", [v("downloads")]), "children")
            })
            @host.checked(() => {
              put(
                call(ui, "el", [v("dxf-file")]),
                "files",
                sequence([
                  obj([
                    ("size", v(3)),
                    (
                      "arrayBuffer",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("Buffer"), "from", [v("bad")])
                          })
                        })
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("dxf-form")]), "handlers"),
                "submit",
                [obj([("preventDefault", v(fn() -> V { undef() }))])],
              )
            })
            |> ignore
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
                "equal",
                [prop(call(ui, "el", [v("dxf-import")]), "disabled"), v(true)],
              )
            })
            |> ignore
            let bytes : V = @host.checked(() => {
              call(global_value("Buffer"), "from", [drawing.val])
            })
            @host.checked(() => {
              put(
                call(ui, "el", [v("dxf-file")]),
                "files",
                sequence([
                  obj([
                    ("size", prop(bytes, "length")),
                    (
                      "arrayBuffer",
                      v(fn() -> V { promise(() => { return bytes }) }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("dxf-form")]), "handlers"),
                "submit",
                [obj([("preventDefault", v(fn() -> V { undef() }))])],
              )
            })
            |> ignore
            @host.checked(() => put(prop(ui, "state"), "hold", v(true)))
            |> ignore
            let pending : V = @host.checked(() => {
              call(
                prop(call(ui, "el", [v("dxf-import")]), "handlers"),
                "click",
                [],
              )
            })
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setImmediate"), [resolve])
                }),
              ])
            })
            |> ignore
            let count : V = prop(prop(ui, "calls"), "length")
            wait(() => {
              call(
                prop(call(ui, "el", [v("dxf-import")]), "handlers"),
                "click",
                [],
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
            @host.checked(() => {
              call(
                prop(call(ui, "el", [v("dxf-file")]), "handlers"),
                "change",
                [],
              )
            })
            |> ignore
            let release : V = prop(prop(ui, "state"), "hold")
            @host.checked(() => put(prop(ui, "state"), "hold", v(false)))
            |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => pending) |> ignore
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
                "equal",
                [prop(call(ui, "el", [v("dxf-import")]), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("points")]), "value"),
                  call(global_value("JSON"), "stringify", [
                    prop(recipe.val, "vertices"),
                    absent,
                    v(2),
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
                  prop(call(ui, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("Drawing changed"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("dxf-form")]), "handlers"),
                "submit",
                [obj([("preventDefault", v(fn() -> V { undef() }))])],
              )
            })
            |> ignore
            @host.checked(() => {
              put(call(ui, "el", [v("dxf-entity")]), "value", v("2"))
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("dxf-import")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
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
                  make(global_value("RegExp"), [v("Selected entity"), v("")]),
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
          "invalid drafts, server failures and mismatched replies preserve last build; restore discards unapplied fields",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "build", [])) |> ignore
            let links : V = @host.checked(() => {
              prop(call(ui, "el", [v("downloads")]), "children")
            })
            @host.checked(() => call(ui, "change", [v("points"), v("not json")]))
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), v(1)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("downloads")]), "children"), links],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(call(ui, "el", [v("restore")]), "handlers"), "click", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(global_value("JSON"), "parse", [
                    prop(call(ui, "el", [v("points")]), "value"),
                  ]),
                  prop(recipe.val, "vertices"),
                ],
              )
            })
            |> ignore
            for
              mode in entries(
                sequence([v("fail"), v("mismatch"), v("negative"), v("blank")]),
              ) {
              @host.checked(() => {
                put(prop(ui, "state"), "fail", v(same(mode, v("fail"))))
              })
              |> ignore
              @host.checked(() => {
                put(prop(ui, "state"), "mismatch", v(same(mode, v("mismatch"))))
              })
              |> ignore
              @host.checked(() => {
                call(ui, "change", [
                  v("height"),
                  if truthy(v(same(mode, v("negative")))) {
                    v("-2")
                  } else if truthy(v(same(mode, v("blank")))) {
                    v("")
                  } else {
                    v("12")
                  },
                ])
              })
              |> ignore
              wait(() => call(ui, "build", [])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(call(ui, "el", [v("downloads")]), "children"), links],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  wait(() => call(ui, "saved", [v(".profile.json")])),
                  recipe.val,
                ],
              )
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "match",
                  [
                    prop(call(ui, "el", [v("status")]), "textContent"),
                    make(global_value("RegExp"), [v("unchanged"), v("")]),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(call(ui, "el", [v("profile-controls")]), "disabled"),
                    v(false),
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => {
              call(prop(call(ui, "el", [v("restore")]), "handlers"), "click", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("height")]), "value"), v("8")],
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
          "repeated submits are single-flight and edited drafts invalidate pending responses",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "build", [])) |> ignore
            let links : V = @host.checked(() => {
              prop(call(ui, "el", [v("downloads")]), "children")
            })
            @host.checked(() => call(ui, "change", [v("height"), v("10")]))
            |> ignore
            @host.checked(() => put(prop(ui, "state"), "hold", v(true)))
            |> ignore
            let pending : V = @host.checked(() => call(ui, "build", []))
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setImmediate"), [resolve])
                }),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("profile-controls")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            let calls : V = prop(prop(ui, "calls"), "length")
            wait(() => call(ui, "build", [])) |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), calls],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("height"), v("15")]))
            |> ignore
            let release : V = prop(prop(ui, "state"), "hold")
            @host.checked(() => put(prop(ui, "state"), "hold", v(false)))
            |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => pending) |> ignore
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
                  make(global_value("RegExp"), [v("Unbuilt edits"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("profile-controls")]), "disabled"),
                  v(false),
                ],
              )
            })
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(ui, "saved", [v(".profile.json")])),
                "height",
              ),
              v(15),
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
          "file reads are bounded and strict UTF-8; a late file cannot overwrite changed fields",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "build", [])) |> ignore
            let links : V = @host.checked(() => {
              prop(call(ui, "el", [v("downloads")]), "children")
            })
            for
              file in entries(
                sequence([
                  absent,
                  obj([("size", v(32001))]),
                  obj([
                    ("size", v(1)),
                    (
                      "arrayBuffer",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("Buffer"), "from", [
                              sequence([v(255)]),
                            ])
                          })
                        })
                      }),
                    ),
                  ]),
                  obj([
                    ("size", v(1)),
                    (
                      "arrayBuffer",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("Buffer"), "alloc", [v(32001)])
                          })
                        })
                      }),
                    ),
                  ]),
                ]),
              ) {
              @host.checked(() => {
                put(
                  call(ui, "el", [v("profile-file")]),
                  "files",
                  if truthy(file) {
                    sequence([file])
                  } else {
                    sequence([])
                  },
                )
              })
              |> ignore
              wait(() => call(ui, "open", [])) |> ignore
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
                  "equal",
                  [prop(prop(ui, "calls"), "length"), v(1)],
                )
              })
              |> ignore
            }
            let mut release : V = undef()
            @host.checked(() => {
              put(
                call(ui, "el", [v("profile-file")]),
                "files",
                sequence([
                  obj([
                    ("size", v(100)),
                    (
                      "arrayBuffer",
                      v(fn() -> V {
                        return make(global_value("Promise"), [
                          v(fn(resolve : V) -> V {
                            ({
                              release = resolve
                              release
                            })
                            |> ignore
                            undef()
                          }),
                        ])
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            let pending : V = @host.checked(() => call(ui, "open", []))
            @host.checked(() => call(ui, "change", [v("height"), v("20")]))
            |> ignore
            @host.checked(() => {
              invoke(release, [
                call(global_value("Buffer"), "from", [
                  call(global_value("JSON"), "stringify", [recipe.val]),
                ]),
              ])
            })
            |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), v(1)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("height")]), "value"), v("20")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("downloads")]), "children"), links],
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
          "production page loads the cutout sample, edits both rings and height, measures saved layout and reopens recipe",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "build", [])) |> ignore
            let old_links : V = @host.checked(() => {
              prop(call(ui, "el", [v("downloads")]), "children")
            })
            @host.checked(() => {
              call(
                prop(call(ui, "el", [v("sample-plate")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("downloads")]), "children"), old_links],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("unbuilt edits"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            let sample : V = wait(() => call(ui, "saved", [v(".profile.json")]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(sample, "contract_id"),
                  v("moonmold.reference-profile-extrusion.v2"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(sample, "cutout"), "length"), v(4)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("summary")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("16 vertices · 32 triangles"),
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
                  prop(call(ui, "el", [v("summary")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Net profile area 1000 mm²"),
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
                  prop(call(ui, "el", [v("summary")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Outer area 1200 mm² · Cutout area 200 mm²"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let mut layout : V = wait(() => {
              call(ui, "saved", [v(".layout.json")])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_6"),
                        "measureReferenceVolume",
                      ),
                      [
                        obj([
                          ("layout", layout),
                          ("instance_ids", sequence([prop(sample, "name")])),
                        ]),
                      ],
                    ),
                    "shell_sum_volume_mm3",
                  ),
                  v(8000),
                ],
              )
            })
            |> ignore
            let original_hash : V = prop(
              wait(() => call(ui, "saved", [v(".extrusion-report.json")])),
              "recipe_sha256",
            )
            @host.checked(() => {
              call(ui, "change", [
                v("cutout"),
                v("[[8,10],[32,10],[32,20],[8,20]]"),
              ])
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("height"), v("12")]))
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            ({
              layout = wait(() => call(ui, "saved", [v(".layout.json")]))
              layout
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_6"),
                        "measureReferenceVolume",
                      ),
                      [
                        obj([
                          ("layout", layout),
                          ("instance_ids", sequence([prop(sample, "name")])),
                        ]),
                      ],
                    ),
                    "shell_sum_volume_mm3",
                  ),
                  v(11520),
                ],
              )
            })
            |> ignore
            let workbench : V = @host.checked(() => layout_harness(layout))
            wait(() => call(workbench, "open", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(workbench, "el", [v("edit-controls")]), "disabled"),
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
                  prop(call(workbench, "el", [v("selected")]), "value"),
                  prop(sample, "name"),
                ],
              )
            })
            |> ignore
            wait(() => call(workbench, "measure", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(
                    call(workbench, "el", [v("surface-area-status")]),
                    "textContent",
                  ),
                  make(global_value("RegExp"), [
                    v("Shell sum: 11520 mm³"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let measured : V = wait(() => call(workbench, "report", []))
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(measured, "geometry_sha256"),
              prop(
                wait(() => call(ui, "saved", [v(".extrusion-report.json")])),
                "geometry_sha256",
              ),
            ])
            |> ignore
            @host.checked(() => {
              put(call(workbench, "el", [v("tx")]), "value", v("10"))
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(call(workbench, "el", [v("tx")]), "handlers"),
                "input",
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
                    prop(
                      call(workbench, "el", [v("surface-area-downloads")]),
                      "children",
                    ),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            wait(() => call(workbench, "apply", [])) |> ignore
            wait(() => call(workbench, "measure", [])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(workbench, "report", [])),
                "shell_sum_volume_mm3",
              ),
              v(11520),
            ])
            |> ignore
            let placed : V = wait(() => call(workbench, "saved", []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  lookup(
                    prop(
                      prop(lookup(prop(placed, "instances"), v(0)), "transform"),
                      "translation_mm",
                    ),
                    v(0),
                  ),
                  v(10),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "notEqual",
              [
                prop(wait(() => call(workbench, "report", [])), "layout_sha256"),
                prop(measured, "layout_sha256"),
              ],
            )
            |> ignore
            let reopened_workbench : V = @host.checked(() => {
              layout_harness(placed)
            })
            wait(() => call(reopened_workbench, "open", [])) |> ignore
            wait(() => call(reopened_workbench, "measure", [])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(reopened_workbench, "report", [])),
                "shell_sum_volume_mm3",
              ),
              v(11520),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "notEqual",
              [
                prop(
                  wait(() => call(ui, "saved", [v(".extrusion-report.json")])),
                  "recipe_sha256",
                ),
                original_hash,
              ],
            )
            |> ignore
            @host.checked(() => {
              call(ui, "change", [
                v("points"),
                v("[[0,0],[50,0],[50,30],[0,30]]"),
              ])
            })
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(ui, "saved", [v(".extrusion-report.json")])),
                "profile_area_mm2",
              ),
              v(1260),
            ])
            |> ignore
            let edited : V = wait(() => call(ui, "saved", [v(".profile.json")]))
            @host.checked(() => call(ui, "file", [sample])) |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".profile.json")])), sample],
            )
            |> ignore
            @host.checked(() => call(ui, "file", [edited])) |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".profile.json")])), edited],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(global_value("JSON"), "parse", [
                    prop(call(ui, "el", [v("cutout")]), "value"),
                  ]),
                  prop(edited, "cutout"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(ui, "lines"), "every", [
                  v(fn(p : V) -> V {
                    return call(p, "every", [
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
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "invalid and mismatched cutout edits preserve the last build and restore returns both rings",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            @host.checked(() => {
              call(
                prop(call(ui, "el", [v("sample-plate")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            let links : V = @host.checked(() => {
              prop(call(ui, "el", [v("downloads")]), "children")
            })
            let original : V = wait(() => {
              call(ui, "saved", [v(".profile.json")])
            })
            for
              cutout in entries(
                sequence([
                  v("not json"),
                  v("[]"),
                  v("[[0,10],[10,10],[10,20],[0,20]]"),
                  v("[[50,10],[60,10],[60,20],[50,20]]"),
                ]),
              ) {
              @host.checked(() => call(ui, "change", [v("cutout"), cutout]))
              |> ignore
              wait(() => call(ui, "build", [])) |> ignore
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
                    make(global_value("RegExp"), [v("unchanged"), v("")]),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(call(ui, "el", [v("cutout")]), "value"), cutout],
                )
              })
              |> ignore
            }
            @host.checked(() => {
              call(prop(call(ui, "el", [v("restore")]), "handlers"), "click", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(global_value("JSON"), "parse", [
                    prop(call(ui, "el", [v("cutout")]), "value"),
                  ]),
                  prop(original, "cutout"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(prop(ui, "state"), "mismatchCutout", v(true))
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("height"), v("12")]))
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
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
                  make(global_value("RegExp"), [v("does not match"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(prop(ui, "state"), "mismatchCutout", v(false))
            })
            |> ignore
            @host.checked(() => {
              call(prop(call(ui, "el", [v("restore")]), "handlers"), "click", [])
            })
            |> ignore
            @host.checked(() => {
              call(ui, "file", [
                merge([obj([]), original, obj([("cutout", sequence([]))])]),
              ])
            })
            |> ignore
            wait(() => call(ui, "open", [])) |> ignore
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
                "deepEqual",
                [
                  call(global_value("JSON"), "parse", [
                    prop(call(ui, "el", [v("cutout")]), "value"),
                  ]),
                  prop(original, "cutout"),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("cutout"), v("")]))
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            let solid : V = wait(() => call(ui, "saved", [v(".profile.json")]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(solid, "contract_id"),
                  v("moonmold.reference-profile-extrusion.v2"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(solid, "cutout"), absent],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(ui, "saved", [v(".extrusion-report.json")])),
                "profile_area_mm2",
              ),
              v(1200),
            ])
            |> ignore
            @host.checked(() => call(ui, "file", [original])) |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            @host.checked(() => call(ui, "file", [recipe.val])) |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("cutout")]), "value"), v("")],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".profile.json")])), recipe.val],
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
          "cutout edits invalidate pending replies and DXF import explicitly replaces the opening",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            @host.checked(() => {
              call(
                prop(call(ui, "el", [v("sample-plate")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            let links : V = @host.checked(() => {
              prop(call(ui, "el", [v("downloads")]), "children")
            })
            @host.checked(() => put(prop(ui, "state"), "hold", v(true)))
            |> ignore
            let pending : V = @host.checked(() => call(ui, "build", []))
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setImmediate"), [resolve])
                }),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(ui, "change", [
                v("cutout"),
                v("[[8,10],[32,10],[32,20],[8,20]]"),
              ])
            })
            |> ignore
            let release : V = prop(prop(ui, "state"), "hold")
            @host.checked(() => put(prop(ui, "state"), "hold", v(false)))
            |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("downloads")]), "children"), links],
              )
            })
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(ui, "saved", [v(".extrusion-report.json")])),
                "profile_area_mm2",
              ),
              v(960),
            ])
            |> ignore
            let bytes : V = @host.checked(() => {
              call(global_value("Buffer"), "from", [drawing.val])
            })
            @host.checked(() => {
              put(
                call(ui, "el", [v("dxf-file")]),
                "files",
                sequence([
                  obj([
                    ("size", prop(bytes, "length")),
                    (
                      "arrayBuffer",
                      v(fn() -> V { promise(() => { return bytes }) }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("dxf-form")]), "handlers"),
                "submit",
                [obj([("preventDefault", v(fn() -> V { undef() }))])],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("dxf-import")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("cutout")]), "value"), v("")],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(ui, "saved", [v(".profile.json")])),
                "contract_id",
              ),
              v("moonmold.reference-profile-extrusion.v1"),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  html.val,
                  make(global_value("RegExp"), [
                    v("replaces the current outer outline and cutout"),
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
          "SVG workbench journey requires scale/convention, saves original bytes and editable derivatives, revises and reopens",
        ),
        v(fn() -> V {
          promise(() => {
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  html.val,
                  make(global_value("RegExp"), [
                    v(
                      "<button\\s+formnovalidate>Inspect SVG outlines<\\/button>",
                    ),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let ui : V = @host.checked(() => harness())
            let bytes : V = @host.checked(() => {
              call(global_value("Buffer"), "from", [svg_drawing.val])
            })
            @host.checked(() => {
              put(
                call(ui, "el", [v("svg-file")]),
                "files",
                sequence([
                  obj([
                    ("size", prop(bytes, "length")),
                    (
                      "arrayBuffer",
                      v(fn() -> V { promise(() => { return bytes }) }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("svg-form")]), "handlers"),
                "submit",
                [obj([("preventDefault", v(fn() -> V { undef() }))])],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(lookup(prop(ui, "calls"), v(0)), "url"),
                  v("/api/reference-profile/svg-inspect"),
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
                    prop(call(ui, "el", [v("svg-element")]), "children"),
                    "length",
                  ),
                  v(4),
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
                    lookup(
                      prop(call(ui, "el", [v("svg-element")]), "children"),
                      v(2),
                    ),
                    "disabled",
                  ),
                  v(true),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("svg-import")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("explicit scale"), v("")]),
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
                    prop(call(ui, "el", [v("downloads")]), "children"),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(call(ui, "el", [v("svg-scale")]), "value", v("1"))
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("svg-import")]), "handlers"),
                "click",
                [],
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
                    v("explicit scale, convention"),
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
                  prop(
                    prop(call(ui, "el", [v("downloads")]), "children"),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "el", [v("svg-convention")]),
                "value",
                v("svg-y-down-to-xy-y-up"),
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("svg-import")]), "handlers"),
                "click",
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
                    prop(call(ui, "el", [v("downloads")]), "children"),
                    "length",
                  ),
                  v(7),
                ],
              )
            })
            |> ignore
            let original : V = wait(() => {
              call(ui, "saved", [v(".profile.json")])
            })
            let record : V = wait(() => {
              call(ui, "saved", [v(".svg-import-record.json")])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(record, "element_index"), v(4)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(record, "units_per_svg_unit"), v(1)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(global_value("Buffer"), "from", [
                    prop(prop(record, "source"), "bytes"),
                    v("base64"),
                  ]),
                  bytes,
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                call(
                  call(prop(ui, "blobs"), "get", [
                    prop(
                      call(
                        prop(call(ui, "el", [v("downloads")]), "children"),
                        "find",
                        [
                          v(fn(link : V) -> V {
                            return call(prop(link, "download"), "endsWith", [
                              v(".original.svg"),
                            ])
                          }),
                        ],
                      ),
                      "href",
                    ),
                  ]),
                  "text",
                  [],
                )
              }),
              svg_drawing.val,
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "composeReferenceLayout",
                      ),
                      [wait(() => call(ui, "saved", [v(".layout.json")]))],
                    ),
                    "bounds",
                  ),
                  "size",
                ),
                sequence([v(40), v(30), v(8)]),
              ],
            )
            |> ignore
            @host.checked(() => call(ui, "change", [v("height"), v("12")]))
            |> ignore
            @host.checked(() => {
              call(ui, "change", [
                v("points"),
                call(global_value("JSON"), "stringify", [
                  call(prop(original, "vertices"), "map", [
                    v(fn(arg_0 : V) -> V {
                      let group_21446 : V = arg_0
                      let x : V = opt(group_21446, "0")
                      let y : V = opt(group_21446, "1")
                      return sequence([v(2.0 * number(x)), y])
                    }),
                  ]),
                ]),
              ])
            })
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(ui, "el", [v("downloads")]), "children"),
                    "length",
                  ),
                  v(5),
                ],
              )
            })
            |> ignore
            let edited : V = wait(() => call(ui, "saved", [v(".profile.json")]))
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "composeReferenceLayout",
                      ),
                      [wait(() => call(ui, "saved", [v(".layout.json")]))],
                    ),
                    "bounds",
                  ),
                  "size",
                ),
                sequence([v(80), v(30), v(12)]),
              ],
            )
            |> ignore
            let layout : V = layout_harness(
              wait(() => call(ui, "saved", [v(".layout.json")])),
            )
            wait(() => call(layout, "open", [])) |> ignore
            wait(() => call(layout, "measure", [])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(layout, "report", [])),
                "shell_sum_volume_mm3",
              ),
              v(16800),
            ])
            |> ignore
            @host.checked(() => call(ui, "file", [original])) |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".profile.json")])), original],
            )
            |> ignore
            @host.checked(() => call(ui, "file", [edited])) |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".profile.json")])), edited],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "notEqual",
              [
                prop(
                  wait(() => call(ui, "saved", [v(".extrusion-report.json")])),
                  "recipe_sha256",
                ),
                prop(record, "recipe_sha256"),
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
          "SVG changed files/choices, duplicate submits, malformed input and mismatched replies preserve last build",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "build", [])) |> ignore
            let links : V = @host.checked(() => {
              prop(call(ui, "el", [v("downloads")]), "children")
            })
            @host.checked(() => {
              put(
                call(ui, "el", [v("svg-file")]),
                "files",
                sequence([
                  obj([
                    ("size", v(3)),
                    (
                      "arrayBuffer",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("Buffer"), "from", [v("bad")])
                          })
                        })
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("svg-form")]), "handlers"),
                "submit",
                [obj([("preventDefault", v(fn() -> V { undef() }))])],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("svg-import")]), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("downloads")]), "children"), links],
              )
            })
            |> ignore
            let bytes : V = @host.checked(() => {
              call(global_value("Buffer"), "from", [svg_drawing.val])
            })
            @host.checked(() => {
              put(
                call(ui, "el", [v("svg-file")]),
                "files",
                sequence([
                  obj([
                    ("size", prop(bytes, "length")),
                    (
                      "arrayBuffer",
                      v(fn() -> V { promise(() => { return bytes }) }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("svg-form")]), "handlers"),
                "submit",
                [obj([("preventDefault", v(fn() -> V { undef() }))])],
              )
            })
            |> ignore
            @host.checked(() => {
              put(call(ui, "el", [v("svg-scale")]), "value", v("1"))
            })
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "el", [v("svg-convention")]),
                "value",
                v("svg-y-down-to-xy-y-up"),
              )
            })
            |> ignore
            @host.checked(() => put(prop(ui, "state"), "hold", v(true)))
            |> ignore
            let pending : V = @host.checked(() => {
              call(
                prop(call(ui, "el", [v("svg-import")]), "handlers"),
                "click",
                [],
              )
            })
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setImmediate"), [resolve])
                }),
              ])
            })
            |> ignore
            let count : V = prop(prop(ui, "calls"), "length")
            wait(() => {
              call(
                prop(call(ui, "el", [v("svg-import")]), "handlers"),
                "click",
                [],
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
            @host.checked(() => {
              put(call(ui, "el", [v("svg-scale")]), "value", v("2"))
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(call(ui, "el", [v("svg-scale")]), "handlers"),
                "input",
                [],
              )
            })
            |> ignore
            let release : V = prop(prop(ui, "state"), "hold")
            @host.checked(() => put(prop(ui, "state"), "hold", v(false)))
            |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => pending) |> ignore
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
                  make(global_value("RegExp"), [v("choices changed"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => put(prop(ui, "state"), "mismatch", v(true)))
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("svg-import")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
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
                  make(global_value("RegExp"), [v("does not match"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => put(prop(ui, "state"), "mismatch", v(false)))
            |> ignore
            @host.checked(() => {
              put(call(ui, "el", [v("svg-element")]), "value", v("6"))
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("svg-import")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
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
                  make(global_value("RegExp"), [v("explicitly repeat"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(call(ui, "el", [v("svg-file")]), "handlers"),
                "change",
                [],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("svg-import")]), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("downloads")]), "children"), links],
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
          "production curved SVG controls require tolerance, save approximation and reopen point/height edits",
        ),
        v(fn() -> V {
          promise(() => {
            let drawing : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                make(global_value("URL"), [
                  v("../fixtures/reference-curved-outline.svg"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                v("utf8"),
              ])
            })
            let ui : V = @host.checked(() => harness())
            let bytes : V = @host.checked(() => {
              call(global_value("Buffer"), "from", [drawing])
            })
            @host.checked(() => {
              put(
                call(ui, "el", [v("svg-file")]),
                "files",
                sequence([
                  obj([
                    ("size", prop(bytes, "length")),
                    (
                      "arrayBuffer",
                      v(fn() -> V { promise(() => { return bytes }) }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("svg-form")]), "handlers"),
                "submit",
                [obj([("preventDefault", v(fn() -> V { undef() }))])],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(
                    lookup(
                      prop(call(ui, "el", [v("svg-element")]), "children"),
                      v(0),
                    ),
                    "textContent",
                  ),
                  make(global_value("RegExp"), [
                    v("explicit error limit required"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(call(ui, "el", [v("svg-scale")]), "value", v("1"))
            })
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "el", [v("svg-convention")]),
                "value",
                v("svg-y-down-to-xy-y-up"),
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("svg-import")]), "handlers"),
                "click",
                [],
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
                    v("explicit curve maximum approximation error"),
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
                  prop(
                    prop(call(ui, "el", [v("downloads")]), "children"),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(ui, "change", [v("svg-max-error"), v("0.25")])
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("svg-import")]), "handlers"),
                "click",
                [],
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
                    v("maximum error 0.25 mm"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let record : V = wait(() => {
              call(ui, "saved", [v(".svg-import-record.json")])
            })
            let original : V = wait(() => {
              call(ui, "saved", [v(".profile.json")])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(record, "contract_id"),
                  v("moonmold.reference-svg-profile-import.v2"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(record, "approximation"), "max_error"), v(0.25)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(global_value("Buffer"), "from", [
                    prop(prop(record, "source"), "bytes"),
                    v("base64"),
                  ]),
                  bytes,
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "composeReferenceLayout",
                      ),
                      [wait(() => call(ui, "saved", [v(".layout.json")]))],
                    ),
                    "bounds",
                  ),
                  "size",
                ),
                sequence([v(45), v(39), v(8)]),
              ],
            )
            |> ignore
            let revised : V = @host.checked(() => {
              call(prop(original, "vertices"), "map", [
                v(fn(point : V) -> V {
                  return sequence(
                    spread([v(call(global_value("Array"), "from", [point]))]).cast(),
                  )
                }),
              ])
            })
            @host.checked(() => {
              put(lookup(revised, v(0)), string(v(0)), v(-2.0))
            })
            |> ignore
            @host.checked(() => {
              call(ui, "change", [
                v("points"),
                call(global_value("JSON"), "stringify", [revised]),
              ])
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("height"), v("12")]))
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            let edited : V = wait(() => call(ui, "saved", [v(".profile.json")]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(ui, "el", [v("downloads")]), "children"),
                    "length",
                  ),
                  v(5),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_5"),
                        "composeReferenceLayout",
                      ),
                      [wait(() => call(ui, "saved", [v(".layout.json")]))],
                    ),
                    "bounds",
                  ),
                  "size",
                ),
                sequence([v(47), v(39), v(12)]),
              ],
            )
            |> ignore
            let layout : V = layout_harness(
              wait(() => call(ui, "saved", [v(".layout.json")])),
            )
            wait(() => call(layout, "open", [])) |> ignore
            wait(() => call(layout, "measure", [])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              v(
                number(
                  prop(
                    wait(() => call(layout, "report", [])),
                    "shell_sum_volume_mm3",
                  ),
                ) >
                0.0,
              ),
            ])
            |> ignore
            @host.checked(() => call(ui, "file", [original])) |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".profile.json")])), original],
            )
            |> ignore
            @host.checked(() => call(ui, "file", [edited])) |> ignore
            wait(() => call(ui, "open", [])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".profile.json")])), edited],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "notEqual",
              [
                prop(
                  wait(() => call(ui, "saved", [v(".extrusion-report.json")])),
                  "recipe_sha256",
                ),
                prop(record, "recipe_sha256"),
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
          "production basic-shape controls import each shape, edit/save/reopen and retain original SVG",
        ),
        v(fn() -> V {
          promise(() => {
            let drawing : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                make(global_value("URL"), [
                  v("../fixtures/reference-basic-shapes.svg"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                v("utf8"),
              ])
            })
            for
              element_26436 in entries(
                sequence([
                  sequence([v(2), sequence([v(40), v(20), v(8)])]),
                  sequence([v(3), sequence([v(20), v(20), v(8)])]),
                  sequence([v(4), sequence([v(40), v(16), v(8)])]),
                ]),
              ) {
              let group_26436 : V = element_26436
              let element : V = opt(group_26436, "0")
              let size : V = opt(group_26436, "1")
              let ui : V = @host.checked(() => harness())
              let bytes : V = @host.checked(() => {
                call(global_value("Buffer"), "from", [drawing])
              })
              @host.checked(() => {
                put(
                  call(ui, "el", [v("svg-file")]),
                  "files",
                  sequence([
                    obj([
                      ("size", prop(bytes, "length")),
                      (
                        "arrayBuffer",
                        v(fn() -> V { promise(() => { return bytes }) }),
                      ),
                    ]),
                  ]),
                )
              })
              |> ignore
              wait(() => {
                call(
                  prop(call(ui, "el", [v("svg-form")]), "handlers"),
                  "submit",
                  [obj([("preventDefault", v(fn() -> V { undef() }))])],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      prop(call(ui, "el", [v("svg-element")]), "children"),
                      "length",
                    ),
                    v(3),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                put(
                  call(ui, "el", [v("svg-element")]),
                  "value",
                  invoke(global_value("String"), [element]),
                )
              })
              |> ignore
              @host.checked(() => {
                put(call(ui, "el", [v("svg-scale")]), "value", v("1"))
              })
              |> ignore
              @host.checked(() => {
                put(
                  call(ui, "el", [v("svg-convention")]),
                  "value",
                  v("svg-y-down-to-xy-y-up"),
                )
              })
              |> ignore
              if truthy(v(!same(element, v(2)))) {
                wait(() => {
                  call(
                    prop(call(ui, "el", [v("svg-import")]), "handlers"),
                    "click",
                    [],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "match",
                    [
                      prop(call(ui, "el", [v("status")]), "textContent"),
                      make(global_value("RegExp"), [v("explicit curve"), v("")]),
                    ],
                  )
                })
                |> ignore
              }
              @host.checked(() => {
                call(ui, "change", [v("svg-max-error"), v("0.1")])
              })
              |> ignore
              wait(() => {
                call(
                  prop(call(ui, "el", [v("svg-import")]), "handlers"),
                  "click",
                  [],
                )
              })
              |> ignore
              let record : V = wait(() => {
                call(ui, "saved", [v(".svg-import-record.json")])
              })
              let original : V = wait(() => {
                call(ui, "saved", [v(".profile.json")])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(record, "contract_id"),
                    v("moonmold.reference-svg-profile-import.v3"),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    call(global_value("Buffer"), "from", [
                      prop(prop(record, "source"), "bytes"),
                      v("base64"),
                    ]),
                    bytes,
                  ],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_5"),
                          "composeReferenceLayout",
                        ),
                        [wait(() => call(ui, "saved", [v(".layout.json")]))],
                      ),
                      "bounds",
                    ),
                    "size",
                  ),
                  size,
                ],
              )
              |> ignore
              @host.checked(() => call(ui, "change", [v("height"), v("12")]))
              |> ignore
              @host.checked(() => {
                call(ui, "change", [
                  v("points"),
                  call(global_value("JSON"), "stringify", [
                    call(prop(original, "vertices"), "map", [
                      v(fn(arg_0 : V) -> V {
                        let group_27586 : V = arg_0
                        let x : V = opt(group_27586, "0")
                        let y : V = opt(group_27586, "1")
                        return sequence([combine(x, v(2)), y])
                      }),
                    ]),
                  ]),
                ])
              })
              |> ignore
              wait(() => call(ui, "build", [])) |> ignore
              let edited : V = wait(() => {
                call(ui, "saved", [v(".profile.json")])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      prop(call(ui, "el", [v("downloads")]), "children"),
                      "length",
                    ),
                    v(5),
                  ],
                )
              })
              |> ignore
              @host.checked(() => call(ui, "file", [edited])) |> ignore
              wait(() => call(ui, "open", [])) |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [wait(() => call(ui, "saved", [v(".profile.json")])), edited],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_5"),
                          "composeReferenceLayout",
                        ),
                        [wait(() => call(ui, "saved", [v(".layout.json")]))],
                      ),
                      "bounds",
                    ),
                    "size",
                  ),
                  sequence([lookup(size, v(0)), lookup(size, v(1)), v(12)]),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [
                  prop(
                    wait(() => call(ui, "saved", [v(".extrusion-report.json")])),
                    "recipe_sha256",
                  ),
                  prop(record, "recipe_sha256"),
                ],
              )
              |> ignore
              let layout : V = layout_harness(
                wait(() => call(ui, "saved", [v(".layout.json")])),
              )
              wait(() => call(layout, "open", [])) |> ignore
              wait(() => call(layout, "measure", [])) |> ignore
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(
                  number(
                    prop(
                      wait(() => call(layout, "report", [])),
                      "shell_sum_volume_mm3",
                    ),
                  ) >
                  0.0,
                ),
              ])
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
          "changed path tolerance/units and mismatched approximation suppress pending replies and preserve last model",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = @host.checked(() => harness())
            wait(() => call(ui, "build", [])) |> ignore
            let links : V = @host.checked(() => {
              prop(call(ui, "el", [v("downloads")]), "children")
            })
            let bytes : V = @host.checked(() => {
              call(global_value("Buffer"), "from", [svg_drawing.val])
            })
            @host.checked(() => {
              put(
                call(ui, "el", [v("svg-file")]),
                "files",
                sequence([
                  obj([
                    ("size", prop(bytes, "length")),
                    (
                      "arrayBuffer",
                      v(fn() -> V { promise(() => { return bytes }) }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("svg-form")]), "handlers"),
                "submit",
                [obj([("preventDefault", v(fn() -> V { undef() }))])],
              )
            })
            |> ignore
            @host.checked(() => {
              put(call(ui, "el", [v("svg-element")]), "value", v("7"))
            })
            |> ignore
            @host.checked(() => {
              put(call(ui, "el", [v("svg-scale")]), "value", v("1"))
            })
            |> ignore
            @host.checked(() => {
              put(
                call(ui, "el", [v("svg-convention")]),
                "value",
                v("svg-y-down-to-xy-y-up"),
              )
            })
            |> ignore
            @host.checked(() => {
              call(ui, "change", [v("svg-max-error"), v("0.25")])
            })
            |> ignore
            for
              element_28801 in entries(
                sequence([
                  sequence([v("svg-max-error"), v("0.1")]),
                  sequence([v("units"), v("cm")]),
                ]),
              ) {
              let group_28801 : V = element_28801
              let field : V = opt(group_28801, "0")
              let value : V = opt(group_28801, "1")
              @host.checked(() => put(prop(ui, "state"), "hold", v(true)))
              |> ignore
              let pending : V = @host.checked(() => {
                call(
                  prop(call(ui, "el", [v("svg-import")]), "handlers"),
                  "click",
                  [],
                )
              })
              wait(() => {
                make(global_value("Promise"), [
                  v(fn(resolve : V) -> V {
                    return invoke(global_value("setImmediate"), [resolve])
                  }),
                ])
              })
              |> ignore
              let count : V = prop(prop(ui, "calls"), "length")
              wait(() => {
                call(
                  prop(call(ui, "el", [v("svg-import")]), "handlers"),
                  "click",
                  [],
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
              @host.checked(() => call(ui, "change", [field, value])) |> ignore
              let release : V = prop(prop(ui, "state"), "hold")
              @host.checked(() => put(prop(ui, "state"), "hold", v(false)))
              |> ignore
              @host.checked(() => invoke(release, [])) |> ignore
              wait(() => pending) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(call(ui, "el", [v("downloads")]), "children"), links],
                )
              })
              |> ignore
            }
            @host.checked(() => call(ui, "change", [v("units"), v("mm")]))
            |> ignore
            @host.checked(() => {
              put(prop(ui, "state"), "mismatchTolerance", v(true))
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("svg-import")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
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
                  make(global_value("RegExp"), [v("does not match"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(prop(ui, "state"), "mismatchTolerance", v(false))
            })
            |> ignore
            @host.checked(() => {
              call(ui, "change", [v("svg-max-error"), v("0.000001")])
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("svg-import")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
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
                  make(global_value("RegExp"), [v("128|subdivision"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(ui, "change", [v("svg-max-error"), v("0.25")])
            })
            |> ignore
            wait(() => {
              call(
                prop(call(ui, "el", [v("svg-import")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [prop(call(ui, "el", [v("downloads")]), "children"), links],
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
