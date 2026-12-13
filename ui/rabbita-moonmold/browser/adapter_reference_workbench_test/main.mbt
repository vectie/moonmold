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
  combine,
  obj,
  merge,
  sequence,
  entries,
  fallback,
  wait,
  promise,
  wrap_async,
}

///|
let api_bindings : V = obj([])

///|
let text : Ref[V] = Ref(undef())

///|
let transform : Ref[V] = Ref(undef())

///|
let input : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    text.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
        make(global_value("URL"), [
          v("../fixtures/reference-tetrahedron.obj"),
          prop(prop(api_bindings, "meta"), "url"),
        ]),
        v("utf8"),
      ])
    })
    transform.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/reference-placement.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    input.val = obj([
      ("text", text.val),
      ("units", v("cm")),
      ("name", v("placed-tetrahedron")),
    ])
    near.val = v(fn(actual : V, expected : V) -> V {
      return call(actual, "forEach", [
        v(fn(n : V, i : V) -> V {
          return call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "ok",
            [
              v(
                number(
                  call(global_value("Math"), "abs", [
                    v(number(n) - number(lookup(expected, i))),
                  ]),
                ) <
                1.0e-10,
              ),
              v(string(actual) + " != " + string(expected)),
            ],
          )
        }),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
        v(
          "place a scaled and rotated imported reference, retaining original lineage and reusable exports",
        ),
        v(fn() -> V {
          let original : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "importReferenceMesh"),
            [input.val],
          )
          let edited : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "transformReferenceMesh"),
            [merge([obj([]), input.val, obj([("transform", transform.val)])])],
          )
          invoke(near.val, [
            prop(prop(edited, "bounds"), "size"),
            sequence([v(40), v(80), v(60)]),
          ])
          |> ignore
          invoke(near.val, [
            prop(prop(edited, "bounds"), "min"),
            sequence([v(80), v(10), v(0)]),
          ])
          |> ignore
          invoke(near.val, [
            prop(prop(edited, "bounds"), "max"),
            sequence([v(120), v(90), v(60)]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(edited, "source_sha256"),
            prop(original, "source_sha256"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(edited, "source_bounds"), prop(original, "bounds")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(edited, "triangles"), prop(original, "triangles")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(edited, "transform"), transform.val],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(edited, "physical_authority"),
            v(false),
          ])
          |> ignore
          let roundtrip : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "importReferenceMesh"),
            [
              obj([
                ("text", prop(prop(edited, "exports"), "obj")),
                ("units", v("mm")),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(roundtrip, "vertices"), prop(edited, "vertices")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(roundtrip, "triangles"), prop(original, "triangles")],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              fallback(
                call(prop(prop(edited, "exports"), "stl"), "match", [
                  make(global_value("RegExp"), [v("facet normal"), v("g")]),
                ]),
                () => sequence([]),
              ),
              "length",
            ),
            v(4),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "doesNotMatch",
            [
              prop(prop(edited, "exports"), "stl"),
              make(global_value("RegExp"), [v("NaN|Infinity"), v("")]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "transformReferenceMesh",
                  ),
                  [input.val],
                ),
                "vertices",
              ),
              prop(original, "vertices"),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "transformReferenceMesh",
                ),
                [
                  merge([
                    obj([]),
                    input.val,
                    obj([("transform", transform.val)]),
                  ]),
                ],
              ),
              edited,
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
        v("rotations are right handed X then Y then Z, translation is last"),
        v(fn() -> V {
          let triangle : V = obj([
            ("text", v("v 1 0 0\nv 0 1 0\nv 0 0 1\nf 1 2 3")),
            ("units", v("mm")),
          ])
          invoke(near.val, [
            lookup(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "transformReferenceMesh",
                  ),
                  [
                    merge([
                      obj([]),
                      triangle,
                      obj([
                        (
                          "transform",
                          obj([("rotation_deg", sequence([v(0), v(0), v(90)]))]),
                        ),
                      ]),
                    ]),
                  ],
                ),
                "vertices",
              ),
              v(0),
            ),
            sequence([v(0), v(1), v(0)]),
          ])
          |> ignore
          invoke(near.val, [
            lookup(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "transformReferenceMesh",
                  ),
                  [
                    merge([
                      obj([]),
                      triangle,
                      obj([
                        (
                          "transform",
                          obj([("rotation_deg", sequence([v(0), v(90), v(0)]))]),
                        ),
                      ]),
                    ]),
                  ],
                ),
                "vertices",
              ),
              v(0),
            ),
            sequence([v(0), v(0), v(-1.0)]),
          ])
          |> ignore
          invoke(near.val, [
            lookup(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "transformReferenceMesh",
                  ),
                  [
                    merge([
                      obj([]),
                      triangle,
                      obj([
                        (
                          "transform",
                          obj([("rotation_deg", sequence([v(90), v(0), v(0)]))]),
                        ),
                      ]),
                    ]),
                  ],
                ),
                "vertices",
              ),
              v(1),
            ),
            sequence([v(0), v(0), v(1)]),
          ])
          |> ignore
          invoke(near.val, [
            lookup(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "transformReferenceMesh",
                  ),
                  [
                    merge([
                      obj([]),
                      triangle,
                      obj([
                        (
                          "transform",
                          obj([
                            ("rotation_deg", sequence([v(90), v(90), v(90)])),
                            ("translation_mm", sequence([v(3), v(4), v(5)])),
                          ]),
                        ),
                      ]),
                    ]),
                  ],
                ),
                "vertices",
              ),
              v(1),
            ),
            sequence([v(3), v(5), v(5)]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
        v("invalid edits fail without accepting mirrored or collapsed geometry"),
        v(fn() -> V {
          for
            transform in entries(
              sequence([
                obj([("scale", v(0))]),
                obj([("scale", v(-1.0))]),
                obj([("scale", v("2"))]),
                obj([("rotation_deg", sequence([v(0), v(0)]))]),
                obj([
                  (
                    "translation_mm",
                    sequence([v(0), v(0), global_value("Infinity")]),
                  ),
                ]),
                obj([("center_and_ground", v(1))]),
                obj([("unexpected", v(2))]),
                obj([
                  ("scale", v(1000000)),
                  ("translation_mm", sequence([v(1000000000.0), v(0), v(0)])),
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
                      prop(api_bindings, "dependency_7"),
                      "transformReferenceMesh",
                    ),
                    [
                      merge([
                        obj([]),
                        input.val,
                        obj([("transform", transform)]),
                      ]),
                    ],
                  )
                }),
                obj([("code", v("invalid-reference-transform"))]),
              ],
            )
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
        v("CLI applies a saved placement recipe and exports reusable OBJ"),
        v(fn() -> V {
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_2"), "spawnSync"),
            [
              prop(global_value("process"), "execPath"),
              sequence([
                prop(
                  make(global_value("URL"), [
                    v("../bin/moonmold-reference-mesh.mjs"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  "pathname",
                ),
                v("--input"),
                prop(
                  make(global_value("URL"), [
                    v("../fixtures/reference-tetrahedron.obj"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  "pathname",
                ),
                v("--units"),
                v("cm"),
                v("--transform"),
                prop(
                  make(global_value("URL"), [
                    v("../fixtures/reference-placement.json"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  "pathname",
                ),
                v("--format"),
                v("obj"),
              ]),
              obj([("encoding", v("utf8"))]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "status"),
            v(0),
            prop(result_value, "stderr"),
          ])
          |> ignore
          invoke(near.val, [
            prop(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_6"),
                    "importReferenceMesh",
                  ),
                  [
                    obj([
                      ("text", prop(result_value, "stdout")),
                      ("units", v("mm")),
                    ]),
                  ],
                ),
                "bounds",
              ),
              "size",
            ),
            sequence([v(40), v(80), v(60)]),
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
          "real HTTP edit workflow supports preview source, edit, export and reset",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let workspace : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_3"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("moonmold-edit-"),
                  ],
                ),
              ])
            })
            let server : V = @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_8"), "createOperatorServer"),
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
                    invoke(prop(prop(api_bindings, "dependency_1"), "rm"), [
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
            let request : V = v(fn(body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, v("/api/reference-mesh/transform")),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [body])),
                ]),
              ])
            })
            let edited : V = wait(() => {
              invoke(request, [
                merge([obj([]), input.val, obj([("transform", transform.val)])]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(edited, "status"), v(200)],
              )
            })
            |> ignore
            let mesh : V = wait(() => call(edited, "json", []))
            @host.checked(() => {
              invoke(near.val, [
                prop(prop(mesh, "bounds"), "min"),
                sequence([v(80), v(10), v(0)]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_6"),
                        "importReferenceMesh",
                      ),
                      [
                        obj([
                          ("text", prop(prop(mesh, "exports"), "obj")),
                          ("units", v("mm")),
                        ]),
                      ],
                    ),
                    "vertices",
                  ),
                  prop(mesh, "vertices"),
                ],
              )
            })
            |> ignore
            let reset : V = wait(() => invoke(request, [input.val]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(reset, "status"), v(200)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(wait(() => call(reset, "json", [])), "bounds"),
                  "size",
                ),
                sequence([v(20), v(30), v(40)]),
              ],
            )
            |> ignore
            let bad : V = wait(() => {
              invoke(request, [
                merge([
                  obj([]),
                  input.val,
                  obj([("transform", obj([("scale", v(0))]))]),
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
                    combine(base, v("/reference-mesh")),
                  ])
                }),
                "text",
                [],
              )
              wait(() => pending_item)
            }
            for
              marker in entries(
                sequence([
                  v("<canvas"),
                  v("Apply edits"),
                  v("Reset to original"),
                  v("Set scale to fit"),
                  v("/api/reference-mesh/transform"),
                ]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "ok",
                  [call(html, "includes", [marker])],
                )
              })
              |> ignore
            }
            let script : V = @host.checked(() => {
              lookup(
                call(html, "match", [
                  make(global_value("RegExp"), [
                    v("<script type=\"module\">([\\s\\S]*?)<\\/script>"),
                    v(""),
                  ]),
                ]),
                v(1),
              )
            })
            let parse : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence([v("--input-type=module"), v("--check")]),
                obj([("input", script), ("encoding", v("utf8"))]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(parse, "status"), v(0), prop(parse, "stderr")],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_5"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "served UI handlers import, apply and reset while downloads follow successful geometry",
        ),
        v(fn() -> V {
          promise(() => {
            let group_5142 : V = wait(() => {
              invoke(prop(api_bindings, "load_1"), [])
            })
            let run_in_new_context : V = prop(group_5142, "runInNewContext")
            let html : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                make(global_value("URL"), [
                  v("../ui/reference-mesh/index.html"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                v("utf8"),
              ])
            })
            let elements : V = @host.checked(() => make(global_value("Map"), []))
            let blobs : V = sequence([])
            fn element(id : V) -> V {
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
                    (
                      "addEventListener",
                      @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                        let type_value : V = @host.prop(args_list, "0")
                        let fn_value : V = @host.prop(args_list, "1")
                        put(
                          prop(receiver, "handlers"),
                          string(type_value),
                          fn_value,
                        )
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
                        let a : V = @host.prop(args_list, "0")
                        call(prop(receiver, "children"), "push", [a]) |> ignore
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
            @host.checked(() => put(element(v("preview")), "width", v(1000)))
            |> ignore
            @host.checked(() => put(element(v("preview")), "height", v(400)))
            |> ignore
            @host.checked(() => {
              put(
                element(v("file")),
                "files",
                sequence([
                  obj([
                    ("name", v("sample.obj")),
                    ("size", prop(text.val, "length")),
                    (
                      "text",
                      v(fn() -> V { promise(() => { return text.val }) }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            @host.checked(() => put(element(v("units")), "value", v("cm")))
            |> ignore
            @host.checked(() => put(element(v("scale")), "value", v("1")))
            |> ignore
            @host.checked(() => put(element(v("yaw")), "value", v("35")))
            |> ignore
            @host.checked(() => put(element(v("pitch")), "value", v("25")))
            |> ignore
            @host.checked(() => {
              invoke(run_in_new_context, [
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
                      ("createElement", v(fn() -> V { return obj([]) })),
                    ]),
                  ),
                  ("Blob", global_value("Blob")),
                  (
                    "URL",
                    obj([
                      (
                        "createObjectURL",
                        v(fn(blob : V) -> V {
                          call(blobs, "push", [blob]) |> ignore
                          return v("blob:test-" + string(prop(blobs, "length")))
                        }),
                      ),
                      ("revokeObjectURL", v(fn() -> V { undef() })),
                    ]),
                  ),
                  (
                    "fetch",
                    v(fn(_url : V, options : V) -> V {
                      promise(() => {
                        let attempted = wrap_async(() => {
                          let result_value : V = @host.checked(() => {
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_7"),
                                "transformReferenceMesh",
                              ),
                              [
                                call(global_value("JSON"), "parse", [
                                  prop(options, "body"),
                                ]),
                              ],
                            )
                          })
                          return obj([
                            ("ok", v(true)),
                            (
                              "json",
                              v(fn() -> V {
                                promise(() => { return result_value })
                              }),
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
                                    return obj([
                                      ("message", prop(error_value, "message")),
                                    ])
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
            })
            |> ignore
            let event : V = obj([("preventDefault", v(fn() -> V { undef() }))])
            wait(() => {
              call(prop(element(v("import-form")), "handlers"), "submit", [
                event,
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(element(v("edits")), "disabled"), v(false)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(element(v("downloads")), "children"), "length"),
                  v(3),
                ],
              )
            })
            |> ignore
            @host.checked(() => put(element(v("scale")), "value", v("2")))
            |> ignore
            @host.checked(() => put(element(v("rx")), "value", v("90")))
            |> ignore
            @host.checked(() => put(element(v("ground")), "checked", v(true)))
            |> ignore
            @host.checked(() => put(element(v("tx")), "value", v("100")))
            |> ignore
            @host.checked(() => put(element(v("ty")), "value", v("50")))
            |> ignore
            @host.checked(() => {
              call(prop(element(v("edit-form")), "handlers"), "submit", [event])
            })
            |> ignore
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setImmediate"), [resolve])
                }),
              ])
            })
            |> ignore
            ({
              let arguments : FixedArray[V] = [
                prop(
                  prop(
                    call(global_value("JSON"), "parse", [
                      wait(() => call(call(blobs, "at", [v(-3.0)]), "text", [])),
                    ]),
                    "bounds",
                  ),
                  "size",
                ),
                sequence([v(40), v(80), v(60)]),
              ]
              @host.checked(() => invoke(near.val, arguments))
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(
                    lookup(prop(element(v("downloads")), "children"), v(1)),
                    "download",
                  ),
                  make(global_value("RegExp"), [v("edited.obj"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(element(v("reset")), "handlers"), "click", [])
            })
            |> ignore
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setImmediate"), [resolve])
                }),
              ])
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    call(global_value("JSON"), "parse", [
                      wait(() => call(call(blobs, "at", [v(-3.0)]), "text", [])),
                    ]),
                    "bounds",
                  ),
                  "size",
                ),
                sequence([v(20), v(30), v(40)]),
              ],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(element(v("scale")), "value"), v("1")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(element(v("ground")), "checked"), v(false)],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_5"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
