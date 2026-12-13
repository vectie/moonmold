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
  without,
  merge,
  sequence,
  entries,
  spread,
  coalesce,
  default_value,
  type_name,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let fixture : Ref[V] = Ref(undef())

///|
let before : Ref[V] = Ref(undef())

///|
let after : Ref[V] = Ref(undef())

///|
let compare : Ref[V] = Ref(undef())

///|
let clone : Ref[V] = Ref(undef())

///|
let workdir : Ref[V] = Ref(undef())

///|
let unxml : Ref[V] = Ref(undef())

///|
let metadata : Ref[V] = Ref(undef())

///|
let triangle : Ref[V] = Ref(undef())

///|
fn ui_harness() -> V {
  promise(() => {
    let html : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        make(global_value("URL"), [
          v("../ui/reference-layout/index.html"),
          prop(prop(api_bindings, "meta"), "url"),
        ]),
        v("utf8"),
      ])
    })
    let elements : V = @host.checked(() => make(global_value("Map"), []))
    let blobs : V = @host.checked(() => make(global_value("Map"), []))
    let revoked : V = sequence([])
    let calls : V = sequence([])
    let state : V = obj([
      ("serial", v(0)),
      ("failure", v(false)),
      ("mismatch", v(false)),
      ("hold", absent),
    ])
    fn el(id : V) -> V {
      if truthy(v(!truthy(call(elements, "has", [id])))) {
        call(elements, "set", [
          id,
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
        ])
        |> ignore
      }
      return call(elements, "get", [id])
    }
    @host.checked(() => {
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
    })
    |> ignore
    @host.checked(() => put(el(v("preview")), "width", v(1000))) |> ignore
    @host.checked(() => put(el(v("preview")), "height", v(400))) |> ignore
    @host.checked(() => {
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
                    call(global_value("JSON"), "stringify", [after.val])
                  })
                })
              }),
            ),
          ]),
        ]),
      )
    })
    |> ignore
    @host.checked(() => {
      put(
        el(v("revision-file")),
        "files",
        sequence([
          obj([
            ("size", v(1000)),
            (
              "text",
              v(fn() -> V {
                promise(() => {
                  return @host.checked(() => {
                    call(global_value("JSON"), "stringify", [before.val])
                  })
                })
              }),
            ),
          ]),
        ]),
      )
    })
    |> ignore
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
          (
            "URL",
            obj([
              (
                "createObjectURL",
                v(fn(blob : V) -> V {
                  let url : V = v(
                    "blob:" +
                    string(
                      put(state, "serial", combine(prop(state, "serial"), v(1))),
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
                      call(url, "endsWith", [v("/compare-revisions")])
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
                  if truthy(prop(state, "failure")) {
                    return obj([
                      ("ok", v(false)),
                      (
                        "json",
                        v(fn() -> V {
                          promise(() => {
                            return obj([
                              ("message", v("Comparison unavailable")),
                            ])
                          })
                        }),
                      ),
                    ])
                  }
                  let report : V = @host.checked(() => {
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "compareReferenceRevisions",
                      ),
                      [input],
                    )
                  })
                  if truthy(prop(state, "mismatch")) {
                    @host.checked(() => {
                      put(
                        prop(report, "before"),
                        "layout_sha256",
                        call(v("0"), "repeat", [v(64)]),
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
                                prop(api_bindings, "dependency_9"),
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
      ]
      @host.checked(() => {
        invoke(
          prop(prop(api_bindings, "dependency_6"), "runInNewContext"),
          arguments,
        )
      })
    })
    |> ignore
    let event : V = obj([("preventDefault", v(fn() -> V { undef() }))])
    return @host.checked(() => {
      obj([
        ("el", v(el)),
        ("state", state),
        ("blobs", blobs),
        ("revoked", revoked),
        ("calls", calls),
        ("event", event),
        (
          "load",
          v(fn() -> V {
            return call(prop(el(v("load-form")), "handlers"), "submit", [event])
          }),
        ),
        (
          "click",
          v(fn() -> V {
            return call(prop(el(v("revision-compare")), "handlers"), "click", [])
          }),
        ),
        (
          "links",
          v(fn() -> V {
            return call(
              prop(el(v("revision-download")), "children"),
              "filter",
              [v(fn(c : V) -> V { return prop(c, "href") })],
            )
          }),
        ),
      ])
    })
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = v(fn(name : V) -> V {
      return make(global_value("URL"), [
        v("../fixtures/" + string(name)),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    before.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          invoke(fixture.val, [v("reference-drawing.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    after.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          invoke(fixture.val, [v("reference-revision.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    compare.val = v(fn(arg_0 : V, arg_1 : V) -> V {
      let a : V = default_value(arg_0, () => before.val)
      let b : V = default_value(arg_1, () => after.val)
      return invoke(
        prop(prop(api_bindings, "dependency_8"), "compareReferenceRevisions"),
        [obj([("before", a), ("after", b), ("same_world_frame", v(true))])],
      )
    })
    clone.val = v(fn(value : V) -> V {
      return invoke(global_value("structuredClone"), [value])
    })
    workdir.val = v(fn() -> V {
      return invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
          invoke(prop(prop(api_bindings, "dependency_3"), "tmpdir"), []),
          v("moonmold-revision-"),
        ]),
      ])
    })
    unxml.val = v(fn(text : V) -> V {
      return call(
        call(
          call(
            call(
              call(text, "replaceAll", [v("&quot;"), v("\"")]),
              "replaceAll",
              [v("&apos;"), v("'")],
            ),
            "replaceAll",
            [v("&gt;"), v(">")],
          ),
          "replaceAll",
          [v("&lt;"), v("<")],
        ),
        "replaceAll",
        [v("&amp;"), v("&")],
      )
    })
    metadata.val = v(fn(svg : V) -> V {
      return call(global_value("JSON"), "parse", [
        invoke(unxml.val, [
          lookup(
            call(svg, "match", [
              make(global_value("RegExp"), [
                v("<metadata>([\\s\\S]*?)<\\/metadata>"),
                v(""),
              ]),
            ]),
            v(1),
          ),
        ]),
      ])
    })
    triangle.val = obj([
      ("contract_id", v("moonmold.reference-layout.v1")),
      ("name", v("triangle")),
      (
        "instances",
        sequence([
          obj([
            ("id", v("face")),
            (
              "source",
              obj([
                ("name", v("face.obj")),
                ("input_format", v("obj")),
                ("units", v("mm")),
                ("text", v("v 0 0 0\nv 4 0 0\nv 0 3 0\nf 1 2 3\n")),
              ]),
            ),
          ]),
        ]),
      ),
    ])
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "review distinguishes comment-only source edit, moved placement and explicit rename",
        ),
        v(fn() -> V {
          let a : V = invoke(clone.val, [before.val])
          let b : V = invoke(clone.val, [after.val])
          let report : V = invoke(compare.val, [a, b])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(report, "summary"),
              obj([
                ("added", v(1)),
                ("removed", v(1)),
                ("changed", v(2)),
                ("unchanged", v(0)),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(report, "changes"), v(0)), "changed_fields"),
              sequence([v("source-bytes")]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(lookup(prop(report, "changes"), v(0)), "before"),
              "placed_geometry_sha256",
            ),
            prop(
              prop(lookup(prop(report, "changes"), v(0)), "after"),
              "placed_geometry_sha256",
            ),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(report, "changes"), v(1)), "changed_fields"),
              sequence([v("placement"), v("indexed-placed-geometry")]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(report, "changes"), v(1)), "bounds_delta_mm"),
              obj([
                ("min", sequence([v(0), v(45), v(0)])),
                ("max", sequence([v(0), v(45), v(0)])),
                ("size", sequence([v(0), v(0), v(0)])),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(report, "changes"), v(2)), "status"),
            v("removed"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(report, "changes"), v(3)), "status"),
            v("added"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(report, "changes"), v(2)), "bounds_delta_mm"),
            absent,
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(report, "changes"), v(3)), "bounds_delta_mm"),
            absent,
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(report, "bounds_delta_mm"), "size"),
              sequence([v(0), v(45), v(0)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "name_changed"),
            v(true),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [a, before.val],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [b, after.val],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "unchanged saved/reopened layout yields identical deterministic observation",
        ),
        v(fn() -> V {
          let normalized : V = call(global_value("JSON"), "parse", [
            prop(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
                    "composeReferenceLayout",
                  ),
                  [before.val],
                ),
                "exports",
              ),
              "layout",
            ),
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(compare.val, [before.val, normalized]),
              invoke(compare.val, [normalized, before.val]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(invoke(compare.val, [before.val, normalized]), "summary"),
              obj([
                ("added", v(0)),
                ("removed", v(0)),
                ("changed", v(0)),
                ("unchanged", v(3)),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(invoke(compare.val, [before.val, normalized]), "before"),
              "layout_sha256",
            ),
            prop(
              prop(invoke(compare.val, [before.val, normalized]), "after"),
              "layout_sha256",
            ),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(invoke(compare.val, []), "exports"), "svg"),
            prop(prop(invoke(compare.val, []), "exports"), "svg"),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "name and export ordering are visible without claiming placed geometry change",
        ),
        v(fn() -> V {
          let renamed : V = invoke(clone.val, [before.val])
          put(renamed, "name", v("new-name")) |> ignore
          let name_report : V = invoke(compare.val, [before.val, renamed])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(name_report, "name_changed"),
            v(true),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(name_report, "summary"), "unchanged"),
            v(3),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(name_report, "instance_order_changed"),
            v(false),
          ])
          |> ignore
          let reordered : V = invoke(clone.val, [before.val])
          call(prop(reordered, "instances"), "reverse", []) |> ignore
          let order_report : V = invoke(compare.val, [before.val, reordered])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(order_report, "instance_order_changed"),
            v(true),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(prop(order_report, "changes"), v(0)),
                "changed_fields",
              ),
              sequence([v("export-index")]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(prop(order_report, "changes"), v(1)),
                "changed_fields",
              ),
              sequence([]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(lookup(prop(order_report, "changes"), v(0)), "before"),
              "placed_geometry_sha256",
            ),
            prop(
              prop(lookup(prop(order_report, "changes"), v(0)), "after"),
              "placed_geometry_sha256",
            ),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "reversing revisions reverses signs and additions while retaining exact identities",
        ),
        v(fn() -> V {
          let forward : V = invoke(compare.val, [])
          let reverse : V = invoke(compare.val, [after.val, before.val])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(reverse, "before"), prop(forward, "after")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(reverse, "after"), prop(forward, "before")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(reverse, "bounds_delta_mm"), "size"),
              sequence([v(0), v(-45.0), v(0)]),
            ],
          )
          |> ignore
          for item in entries(prop(forward, "changes")) {
            let back : V = call(prop(reverse, "changes"), "find", [
              v(fn(c : V) -> V {
                return v(same(prop(c, "id"), prop(item, "id")))
              }),
            ])
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [prop(back, "before"), prop(item, "after")],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [prop(back, "after"), prop(item, "before")],
            )
            |> ignore
          }
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(reverse, "comparison_sha256"),
              prop(forward, "comparison_sha256"),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "explicit units can change while physical coordinate numbers remain equal after conversion",
        ),
        v(fn() -> V {
          let cm : V = invoke(clone.val, [triangle.val])
          put(
            prop(lookup(prop(cm, "instances"), v(0)), "source"),
            "units",
            v("cm"),
          )
          |> ignore
          put(
            prop(lookup(prop(cm, "instances"), v(0)), "source"),
            "text",
            v("v 0 0 0\nv 0.4 0 0\nv 0 0.3 0\nf 1 2 3\n"),
          )
          |> ignore
          let report : V = invoke(compare.val, [triangle.val, cm])
          let row : V = lookup(prop(report, "changes"), v(0))
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(row, "changed_fields"),
              sequence([v("source-bytes"), v("source-units")]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(row, "before"), "placed_geometry_sha256"),
            prop(prop(row, "after"), "placed_geometry_sha256"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(row, "bounds_delta_mm"), "size"),
              sequence([v(0), v(0), v(0)]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "part selections and binary retained sources use the same source-aware composer",
        ),
        v(fn() -> V {
          promise(() => {
            let obj_value : V = obj([
              ("input_format", v("obj")),
              ("name", v("parts")),
              ("units", v("cm")),
              (
                "text",
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    invoke(fixture.val, [v("reference-shelf-assembly.obj")]),
                    v("utf8"),
                  ])
                }),
              ),
              ("part_ids", sequence([v("object-2")])),
            ])
            let a : V = @host.checked(() => invoke(clone.val, [triangle.val]))
            @host.checked(() => {
              put(lookup(prop(a, "instances"), v(0)), "source", obj_value)
            })
            |> ignore
            call(prop(a, "instances"), "push", [
              obj([
                ("id", v("binary")),
                (
                  "source",
                  obj([
                    ("input_format", v("stl")),
                    ("units", v("in")),
                    (
                      "data_base64",
                      call(
                        wait(() => {
                          invoke(
                            prop(prop(api_bindings, "dependency_2"), "readFile"),
                            [
                              invoke(fixture.val, [
                                v("reference-tetrahedron-binary.stl"),
                              ]),
                            ],
                          )
                        }),
                        "toString",
                        [v("base64")],
                      ),
                    ),
                  ]),
                ),
              ]),
            ])
            |> ignore
            let b : V = @host.checked(() => invoke(clone.val, [a]))
            @host.checked(() => {
              put(
                prop(lookup(prop(b, "instances"), v(0)), "source"),
                "part_ids",
                sequence([v("object-1")]),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                lookup(prop(b, "instances"), v(1)),
                "transform",
                obj([
                  ("rotation_deg", sequence([v(0), v(0), v(90)])),
                  ("translation_mm", sequence([v(12), v(0), v(0)])),
                ]),
              )
            })
            |> ignore
            let report : V = @host.checked(() => invoke(compare.val, [a, b]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(lookup(prop(report, "changes"), v(0)), "before"),
                    "source_sha256",
                  ),
                  prop(
                    prop(lookup(prop(report, "changes"), v(0)), "after"),
                    "source_sha256",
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
                  prop(lookup(prop(report, "changes"), v(0)), "changed_fields"),
                  sequence([v("source-part_ids"), v("indexed-placed-geometry")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(lookup(prop(report, "changes"), v(1)), "changed_fields"),
                  sequence([v("placement"), v("indexed-placed-geometry")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                prop(
                  prop(
                    prop(lookup(prop(report, "changes"), v(1)), "before"),
                    "source_losses",
                  ),
                  "length",
                ),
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
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "index topology changes are exact data changes even with equal vertex bounds",
        ),
        v(fn() -> V {
          let changed : V = invoke(clone.val, [triangle.val])
          put(
            prop(lookup(prop(changed, "instances"), v(0)), "source"),
            "text",
            call(
              prop(
                prop(lookup(prop(changed, "instances"), v(0)), "source"),
                "text",
              ),
              "replace",
              [v("f 1 2 3"), v("f 1 3 2")],
            ),
          )
          |> ignore
          let row : V = lookup(
            prop(invoke(compare.val, [triangle.val, changed]), "changes"),
            v(0),
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(row, "changed_fields"),
              sequence([v("source-bytes"), v("indexed-placed-geometry")]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(row, "bounds_delta_mm"), "size"),
              sequence([v(0), v(0), v(0)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(
              invoke(compare.val, [triangle.val, changed]),
              "comparison_policy",
            ),
            make(global_value("RegExp"), [v("surface is equivalent"), v("")]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "SVG uses literal common-coordinate overlay and embeds complete independently hashed report",
        ),
        v(fn() -> V {
          let moved : V = invoke(clone.val, [triangle.val])
          put(
            lookup(prop(moved, "instances"), v(0)),
            "transform",
            obj([("translation_mm", sequence([v(4), v(0), v(0)]))]),
          )
          |> ignore
          let report : V = invoke(compare.val, [triangle.val, moved])
          let group_6877 : V = report
          let exports : V = prop(group_6877, "exports")
          let comparison_sha256 : V = prop(group_6877, "comparison_sha256")
          let unhashed : V = without(group_6877, [
            "exports", "comparison_sha256",
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            comparison_sha256,
            call(
              call(
                invoke(prop(prop(api_bindings, "dependency_7"), "createHash"), [
                  v("sha256"),
                ]),
                "update",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_10"), "canonicalJson"),
                    [unhashed],
                  ),
                ],
              ),
              "digest",
              [v("hex")],
            ),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(metadata.val, [prop(exports, "svg")]),
              merge([
                obj([]),
                unhashed,
                obj([("comparison_sha256", comparison_sha256)]),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(report, "overlay_bounds_mm"),
              obj([
                ("min", sequence([v(0), v(0), v(0)])),
                ("max", sequence([v(8), v(3), v(0)])),
                ("size", sequence([v(8), v(3), v(0)])),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(report, "views"), v(0)), "sheet_units_per_mm"),
            v(35),
          ])
          |> ignore
          let paths : V = call(
            sequence(
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(prop(exports, "svg"), "matchAll", [
                      make(global_value("RegExp"), [
                        v("<path data-edge-count=\"3\" d=\"([^\"]*)\""),
                        v("g"),
                      ]),
                    ]),
                  ]),
                ),
              ]).cast(),
            ),
            "map",
            [v(fn(m : V) -> V { return lookup(m, v(1)) })],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(paths, "length"),
            v(6),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(paths, v(0)),
            v("M100 412.5L240 412.5M240 412.5L100 307.5M100 307.5L100 412.5"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(paths, v(1)),
            v("M240 412.5L380 412.5M380 412.5L240 307.5M240 307.5L240 412.5"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(exports, "svg"),
            make(global_value("RegExp"), [v("stroke-dasharray=\"5 3\""), v("")]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "doesNotMatch",
            [
              prop(exports, "svg"),
              make(global_value("RegExp"), [
                v(
                  "<script|<image|<foreignObject|\\bhref=|\\bonload=|data_base64|\"text\":",
                ),
                v(""),
              ]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "removed and added unused vertices remain visible; sixteen disjoint IDs per revision are supported",
        ),
        v(fn() -> V {
          let old : V = invoke(clone.val, [triangle.val])
          put(
            prop(lookup(prop(old, "instances"), v(0)), "source"),
            "text",
            combine(
              prop(prop(lookup(prop(old, "instances"), v(0)), "source"), "text"),
              v("v 9 9 9\n"),
            ),
          )
          |> ignore
          let report : V = invoke(compare.val, [old, triangle.val])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              coalesce(
                call(prop(prop(report, "exports"), "svg"), "match", [
                  make(global_value("RegExp"), [v("<circle "), v("g")]),
                ]),
                () => sequence([]),
              ),
              "length",
            ),
            v(3),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(lookup(prop(report, "changes"), v(0)), "bounds_delta_mm"),
                "size",
              ),
              sequence([v(-5.0), v(-6.0), v(-9.0)]),
            ],
          )
          |> ignore
          let many : V = invoke(clone.val, [triangle.val])
          put(
            many,
            "instances",
            call(global_value("Array"), "from", [
              obj([("length", v(16))]),
              v(fn(__value : V, i : V) -> V {
                return merge([
                  obj([]),
                  invoke(clone.val, [
                    lookup(prop(triangle.val, "instances"), v(0)),
                  ]),
                  obj([("id", v("a" + string(i)))]),
                ])
              }),
            ]),
          )
          |> ignore
          let many_new : V = invoke(clone.val, [many])
          call(prop(many_new, "instances"), "forEach", [
            v(fn(p : V, i : V) -> V { return put(p, "id", v("b" + string(i))) }),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(invoke(compare.val, [many, many_new]), "summary"),
              obj([
                ("added", v(16)),
                ("removed", v(16)),
                ("changed", v(0)),
                ("unchanged", v(0)),
              ]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v("input and frame declarations are required before comparison"),
        v(fn() -> V {
          for
            input in entries(
              sequence([
                absent,
                obj([]),
                obj([("before", before.val), ("after", after.val)]),
                obj([
                  ("before", before.val),
                  ("after", after.val),
                  ("same_world_frame", v(false)),
                ]),
                obj([
                  ("before", before.val),
                  ("after", after.val),
                  ("same_world_frame", v(true)),
                  ("tolerance", v(1)),
                ]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "compareReferenceRevisions",
                    ),
                    [input],
                  )
                }),
                obj([("code", v("invalid-reference-revision"))]),
              ],
            )
            |> ignore
          }
          let bad : V = invoke(clone.val, [before.val])
          put(
            prop(lookup(prop(bad, "instances"), v(0)), "source"),
            "units",
            v("unknown"),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V { return invoke(compare.val, [bad, after.val]) }),
            obj([("code", v("invalid-reference-layout"))]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "actual CLI writes reusable report/SVG and refuses existing output or unconfirmed frame",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => invoke(workdir.val, []))
            let output : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [dir, v("revision.svg")],
              )
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-compare.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let run : V = v(fn(args : V) -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_5"), "spawnSync"),
                [
                  prop(global_value("process"), "execPath"),
                  sequence(
                    spread([
                      sequence([cli]),
                      v(call(global_value("Array"), "from", [args])),
                    ]).cast(),
                  ),
                  obj([("encoding", v("utf8"))]),
                ],
              )
            })
            let args : V = @host.checked(() => {
              sequence([
                v("--before"),
                prop(
                  invoke(fixture.val, [v("reference-drawing.layout.json")]),
                  "pathname",
                ),
                v("--after"),
                prop(
                  invoke(fixture.val, [v("reference-revision.layout.json")]),
                  "pathname",
                ),
                v("--same-world-frame"),
                v("yes"),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [
                      sequence(
                        spread([
                          v(call(global_value("Array"), "from", [args])),
                          sequence([v("--output")]),
                          sequence([output]),
                        ]).cast(),
                      ),
                    ]),
                    "status",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              }),
              prop(prop(invoke(compare.val, []), "exports"), "svg"),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [
                      sequence(
                        spread([
                          v(call(global_value("Array"), "from", [args])),
                          sequence([v("--output")]),
                          sequence([output]),
                        ]).cast(),
                      ),
                    ]),
                    "status",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              }),
              prop(prop(invoke(compare.val, []), "exports"), "svg"),
            ])
            |> ignore
            let result_value : V = @host.checked(() => {
              invoke(run, [
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [args])),
                    sequence([v("--format")]),
                    sequence([v("json")]),
                  ]).cast(),
                ),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(result_value, "status"),
                  v(0),
                  prop(result_value, "stderr"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(global_value("JSON"), "parse", [
                    prop(result_value, "stdout"),
                  ]),
                  invoke(metadata.val, [
                    prop(prop(invoke(compare.val, []), "exports"), "svg"),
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
                    invoke(run, [call(args, "slice", [v(0), v(4)])]),
                    "status",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            for
              bad in entries(
                sequence([
                  sequence([v("--format"), v("obj")]),
                  sequence([v("--format")]),
                  sequence([v("--before"), v("duplicate")]),
                ]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      invoke(run, [
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [args])),
                            v(call(global_value("Array"), "from", [bad])),
                          ]).cast(),
                        ),
                      ]),
                      "status",
                    ),
                    v(1),
                  ],
                )
              })
              |> ignore
            }
            let broken : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [dir, v("bad.json")],
              )
            })
            let absent_value : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [dir, v("absent.svg")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                broken,
                v("{broken"),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [
                      sequence([
                        v("--before"),
                        broken,
                        v("--after"),
                        lookup(args, v(3)),
                        v("--same-world-frame"),
                        v("yes"),
                        v("--output"),
                        absent_value,
                      ]),
                    ]),
                    "status",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  invoke(prop(prop(api_bindings, "dependency_2"), "access"), [
                    absent_value,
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
          "actual HTTP returns identical comparison and serves complete operator entry",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let server : V = {
              let arguments : FixedArray[V] = [
                obj([("workspaceRoot", wait(() => invoke(workdir.val, [])))]),
              ]
              @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_11"),
                    "createOperatorServer",
                  ),
                  arguments,
                )
              })
            }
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
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v(string(base) + "/api/reference-layout/compare-revisions"),
                obj([
                  ("method", v("POST")),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([
                        ("before", before.val),
                        ("after", after.val),
                        ("same_world_frame", v(true)),
                      ]),
                    ]),
                  ),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(response, "status"), v(200)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(response, "json", [])), invoke(compare.val, [])],
            )
            |> ignore
            let bad : V = wait(() => {
              invoke(global_value("fetch"), [
                v(string(base) + "/api/reference-layout/compare-revisions"),
                obj([
                  ("method", v("POST")),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([("before", before.val), ("after", after.val)]),
                    ]),
                  ),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(bad, "status"), v(400)],
              )
            })
            |> ignore
            let html : V = {
              let pending_item = call(
                wait(() => {
                  invoke(global_value("fetch"), [
                    v(string(base) + "/reference-layout"),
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
                  html,
                  make(global_value("RegExp"), [
                    v("Compare saved revision"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let check : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_5"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence([v("--input-type=module"), v("--check")]),
                obj([
                  (
                    "input",
                    lookup(
                      call(html, "match", [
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
                [prop(check, "status"), v(0), prop(check, "stderr")],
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
          "production operator compares saved baseline without replacing current applied layout",
        ),
        v(fn() -> V {
          promise(() => {
            let h : V = wait(() => ui_harness())
            wait(() => call(h, "click", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(h, "calls"), "length"), v(0)],
              )
            })
            |> ignore
            wait(() => call(h, "load", [])) |> ignore
            let original_downloads : V = @host.checked(() => {
              call(prop(call(h, "el", [v("downloads")]), "children"), "map", [
                v(fn(a : V) -> V { return prop(a, "href") }),
              ])
            })
            wait(() => call(h, "click", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("same intended world origin"),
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
                [prop(call(h, "links", []), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              put(call(h, "el", [v("revision-frame")]), "checked", v(true))
            })
            |> ignore
            wait(() => call(h, "click", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "links", []), "length"), v(2)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("revision-preview")]), "hidden"),
                  v(false),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                call(
                  call(prop(h, "blobs"), "get", [
                    prop(lookup(call(h, "links", []), v(0)), "href"),
                  ]),
                  "text",
                  [],
                )
              }),
              prop(prop(invoke(compare.val, []), "exports"), "svg"),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                call(global_value("JSON"), "parse", [
                  wait(() => {
                    call(
                      call(prop(h, "blobs"), "get", [
                        prop(lookup(call(h, "links", []), v(1)), "href"),
                      ]),
                      "text",
                      [],
                    )
                  }),
                ]),
                invoke(metadata.val, [
                  prop(prop(invoke(compare.val, []), "exports"), "svg"),
                ]),
              ],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(
                    prop(call(h, "el", [v("downloads")]), "children"),
                    "map",
                    [v(fn(a : V) -> V { return prop(a, "href") })],
                  ),
                  original_downloads,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("revision-status")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Added 1; removed 1; changed 2; unchanged 0"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let previous : V = @host.checked(() => {
              prop(lookup(call(h, "links", []), v(0)), "href")
            })
            for mode in entries(sequence([v("failure"), v("mismatch")])) {
              @host.checked(() => {
                put(prop(h, "state"), "failure", v(same(mode, v("failure"))))
              })
              |> ignore
              @host.checked(() => {
                put(prop(h, "state"), "mismatch", v(same(mode, v("mismatch"))))
              })
              |> ignore
              wait(() => call(h, "click", [])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(lookup(call(h, "links", []), v(0)), "href"), previous],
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
                      v("Comparison unavailable|does not match"),
                      v(""),
                    ]),
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => put(prop(h, "state"), "failure", v(false)))
            |> ignore
            @host.checked(() => put(prop(h, "state"), "mismatch", v(false)))
            |> ignore
            @host.checked(() => {
              put(
                call(h, "el", [v("revision-file")]),
                "files",
                sequence([
                  obj([
                    ("size", v(12)),
                    (
                      "text",
                      v(fn() -> V { promise(() => { return v("{broken") }) }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => call(h, "click", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(lookup(call(h, "links", []), v(0)), "href"), previous],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(call(h, "el", [v("revision-file")]), "handlers"),
                "change",
                [],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "links", []), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(h, "revoked"), "includes", [previous]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("revision-preview")]), "hidden"),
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
          "production operator invalidates comparison after pending or applied edits and history restore",
        ),
        v(fn() -> V {
          promise(() => {
            let h : V = wait(() => ui_harness())
            wait(() => call(h, "load", [])) |> ignore
            @host.checked(() => {
              put(call(h, "el", [v("revision-frame")]), "checked", v(true))
            })
            |> ignore
            wait(() => call(h, "click", [])) |> ignore
            let previous : V = @host.checked(() => {
              prop(lookup(call(h, "links", []), v(0)), "href")
            })
            @host.checked(() => put(call(h, "el", [v("tx")]), "value", v("500")))
            |> ignore
            @host.checked(() => {
              call(prop(call(h, "el", [v("tx")]), "handlers"), "input", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "links", []), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(h, "revoked"), "includes", [previous]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("revision-controls")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            let calls : V = prop(prop(h, "calls"), "length")
            wait(() => call(h, "click", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(h, "calls"), "length"), calls],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(h, "el", [v("edit-form")]), "handlers"),
                "submit",
                [prop(h, "event")],
              )
            })
            |> ignore
            wait(() => call(h, "click", [])) |> ignore
            let report : V = call(global_value("JSON"), "parse", [
              wait(() => {
                call(
                  call(prop(h, "blobs"), "get", [
                    prop(lookup(call(h, "links", []), v(1)), "href"),
                  ]),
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
                  lookup(
                    prop(
                      prop(
                        prop(lookup(prop(report, "changes"), v(0)), "after"),
                        "transform",
                      ),
                      "translation_mm",
                    ),
                    v(0),
                  ),
                  v(500),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(call(h, "el", [v("layout-undo")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "links", []), "length"), v(0)],
              )
            })
            |> ignore
            wait(() => call(h, "click", [])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  call(global_value("JSON"), "parse", [
                    wait(() => {
                      call(
                        call(prop(h, "blobs"), "get", [
                          prop(lookup(call(h, "links", []), v(1)), "href"),
                        ]),
                        "text",
                        [],
                      )
                    }),
                  ]),
                  "after",
                ),
                "layout_sha256",
              ),
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
                    "composeReferenceLayout",
                  ),
                  [after.val],
                ),
                "layout_sha256",
              ),
            ])
            |> ignore
            while truthy(
                    v(
                      !truthy(
                        prop(
                          call(h, "el", [v("revision-controls")]),
                          "disabled",
                        ),
                      ),
                    ),
                  ) {
              wait(() => {
                call(prop(call(h, "el", [v("remove")]), "handlers"), "click", [])
              })
              |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "links", []), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("revision-preview")]), "hidden"),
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
                  prop(call(h, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("Layout is empty"), v("")]),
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
          "production operator ignores repeated clicks and stale responses after baseline or frame changes",
        ),
        v(fn() -> V {
          promise(() => {
            let h : V = wait(() => ui_harness())
            wait(() => call(h, "load", [])) |> ignore
            @host.checked(() => {
              put(call(h, "el", [v("revision-frame")]), "checked", v(true))
            })
            |> ignore
            for
              changed in entries(
                sequence([v("revision-file"), v("revision-frame")]),
              ) {
              @host.checked(() => put(prop(h, "state"), "hold", v(true)))
              |> ignore
              let pending : V = @host.checked(() => call(h, "click", []))
              while truthy(
                      v(
                        !same(
                          v(type_name(prop(prop(h, "state"), "hold"))),
                          v("function"),
                        ),
                      ),
                    ) {
                wait(() => {
                  make(global_value("Promise"), [
                    v(fn(resolve : V) -> V {
                      return invoke(global_value("setTimeout"), [resolve, v(0)])
                    }),
                  ])
                })
                |> ignore
              }
              let calls : V = prop(prop(h, "calls"), "length")
              wait(() => call(h, "click", [])) |> ignore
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
                    prop(call(h, "el", [v("revision-controls")]), "disabled"),
                    v(true),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(prop(call(h, "el", [changed]), "handlers"), "change", [])
              })
              |> ignore
              let release : V = prop(prop(h, "state"), "hold")
              @host.checked(() => put(prop(h, "state"), "hold", absent))
              |> ignore
              @host.checked(() => invoke(release, [])) |> ignore
              wait(() => pending) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(call(h, "links", []), "length"), v(0)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(call(h, "el", [v("revision-controls")]), "disabled"),
                    v(false),
                  ],
                )
              })
              |> ignore
            }
            wait(() => call(h, "click", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(h, "links", []), "length"), v(2)],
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
