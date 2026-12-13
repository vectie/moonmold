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
  spread,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
let seed : Ref[V] = Ref(undef())

///|
let request : Ref[V] = Ref(undef())

///|
let close : Ref[V] = Ref(undef())

///|
fn server_for(t : V) -> V {
  promise(() => {
    let dir : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_5"), "default"), "join", [
          call(prop(prop(api_bindings, "dependency_4"), "default"), "tmpdir", []),
          v("moonmold-path-array-http-"),
        ]),
      ])
    })
    let server : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_9"), "createOperatorServer"), [
        obj([("workspaceRoot", dir)]),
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
            v(fn(resolve : V) -> V { return call(server, "close", [resolve]) }),
          ])
        }),
      ])
    })
    |> ignore
    return @host.checked(() => {
      v("http://127.0.0.1:" + string(prop(call(server, "address", []), "port")))
    })
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    seed.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/reference-array-seed.layout.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    request.val = v(fn() -> V {
      return obj([
        ("layout", invoke(global_value("structuredClone"), [seed.val])),
        ("instance_id", v("panel")),
        ("count", v(5)),
        (
          "points_mm",
          sequence([
            sequence([v(0), v(0), v(0)]),
            sequence([v(30), v(0), v(0)]),
            sequence([v(30), v(0), v(70)]),
          ]),
        ),
      ])
    })
    close.val = v(fn(a : V, b : V) -> V {
      return call(a, "forEach", [
        v(fn(n : V, i : V) -> V {
          return call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "ok",
            [
              v(
                number(
                  call(global_value("Math"), "abs", [
                    v(number(n) - number(lookup(b, i))),
                  ]),
                ) <
                1.0e-8,
              ),
            ],
          )
        }),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "unequal 3D segments use equal arc length and preserve editable source transforms",
        ),
        v(fn() -> V {
          let input : V = invoke(request.val, [])
          let copy : V = invoke(global_value("structuredClone"), [input])
          let r : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "arrayReferencePath"),
            [input],
          )
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [seed.val],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input, copy],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(r, "instance_count"),
            v(5),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(r, "path_array"), "spacing_mm"),
            v(25),
          ])
          |> ignore
          let expected : V = sequence([
            sequence([v(0), v(0), v(0)]),
            sequence([v(25), v(0), v(0)]),
            sequence([v(30), v(0), v(20)]),
            sequence([v(30), v(0), v(45)]),
            sequence([v(30), v(0), v(70)]),
          ])
          call(prop(prop(r, "layout"), "instances"), "forEach", [
            v(fn(item : V, i : V) -> V {
              invoke(close.val, [
                prop(prop(item, "transform"), "translation_mm"),
                lookup(expected, i),
              ])
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(item, "source"),
                  prop(
                    lookup(prop(prop(before, "layout"), "instances"), v(0)),
                    "source",
                  ),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(prop(item, "transform"), "rotation_deg"),
                  prop(
                    prop(
                      lookup(prop(prop(before, "layout"), "instances"), v(0)),
                      "transform",
                    ),
                    "rotation_deg",
                  ),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(prop(item, "transform"), "scale"),
                  prop(
                    prop(
                      lookup(prop(prop(before, "layout"), "instances"), v(0)),
                      "transform",
                    ),
                    "scale",
                  ),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(lookup(prop(r, "parts"), i), "source_sha256"),
                  prop(lookup(prop(before, "parts"), v(0)), "source_sha256"),
                ],
              )
              |> ignore
              undef()
            }),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(r, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [
                  call(global_value("JSON"), "parse", [
                    prop(prop(r, "exports"), "layout"),
                  ]),
                ],
              ),
              "geometry_sha256",
            ),
            prop(r, "geometry_sha256"),
          ])
          |> ignore
          let edited : V = call(global_value("JSON"), "parse", [
            prop(prop(r, "exports"), "layout"),
          ])
          put(
            prop(
              prop(lookup(prop(edited, "instances"), v(2)), "transform"),
              "translation_mm",
            ),
            string(v(0)),
            combine(
              lookup(
                prop(
                  prop(lookup(prop(edited, "instances"), v(2)), "transform"),
                  "translation_mm",
                ),
                v(0),
              ),
              v(9),
            ),
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "composeReferenceLayout",
                    ),
                    [edited],
                  ),
                  "parts",
                ),
                v(3),
              ),
              lookup(prop(r, "parts"), v(3)),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "corners, negative coordinates, id collisions and unrelated instances",
        ),
        v(fn() -> V {
          let q : V = invoke(request.val, [])
          call(prop(prop(q, "layout"), "instances"), "push", [
            merge([
              obj([]),
              invoke(global_value("structuredClone"), [
                lookup(prop(seed.val, "instances"), v(0)),
              ]),
              obj([("id", v("path-1"))]),
            ]),
          ])
          |> ignore
          put(
            q,
            "points_mm",
            sequence([
              sequence([v(0), v(0), v(0)]),
              sequence([v(-10.0), v(0), v(0)]),
              sequence([v(-10.0), v(-10.0), v(0)]),
            ]),
          )
          |> ignore
          put(q, "count", v(3)) |> ignore
          let r : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "arrayReferencePath"),
            [q],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(prop(r, "layout"), "instances"), v(1)),
              lookup(
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "composeReferenceLayout",
                      ),
                      [prop(q, "layout")],
                    ),
                    "layout",
                  ),
                  "instances",
                ),
                v(1),
              ),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(prop(r, "path_array"), "samples"), v(1)),
              "instance_id",
            ),
            v("path-2"),
          ])
          |> ignore
          invoke(close.val, [
            prop(
              lookup(prop(prop(r, "path_array"), "samples"), v(1)),
              "origin_mm",
            ),
            sequence([v(-10.0), v(0), v(0)]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_7"), "arrayReferencePath"),
                [
                  merge([
                    obj([]),
                    invoke(request.val, []),
                    obj([("count", v(16))]),
                  ]),
                ],
              ),
              "instance_count",
            ),
            v(16),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v("invalid paths and excessive output rejected without mutation"),
        v(fn() -> V {
          for
            change in entries(
              sequence([
                obj([("count", v(1))]),
                obj([("count", v(17))]),
                obj([("count", v(2.5))]),
                obj([
                  (
                    "points_mm",
                    sequence([
                      sequence([v(0), v(0), v(0)]),
                      sequence([v(0), v(0), v(0)]),
                    ]),
                  ),
                ]),
                obj([
                  (
                    "points_mm",
                    sequence([
                      sequence([v(0), v(0), v(0)]),
                      sequence([global_value("NaN"), v(0), v(0)]),
                    ]),
                  ),
                ]),
                obj([
                  (
                    "points_mm",
                    sequence([
                      sequence([v(0), v(0), v(0)]),
                      sequence([v("1"), v(0), v(0)]),
                    ]),
                  ),
                ]),
                obj([("instance_id", v("missing"))]),
                obj([("extra", v(1))]),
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
                      "arrayReferencePath",
                    ),
                    [
                      merge([
                        obj([]),
                        invoke(request.val, []),
                        obj([]),
                        change,
                        obj([]),
                      ]),
                    ],
                  )
                }),
              ],
            )
            |> ignore
          }
          let q : V = invoke(request.val, [])
          put(q, "count", v(16)) |> ignore
          call(prop(prop(q, "layout"), "instances"), "push", [
            merge([
              obj([]),
              invoke(global_value("structuredClone"), [
                lookup(prop(seed.val, "instances"), v(0)),
              ]),
              obj([("id", v("other"))]),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "arrayReferencePath"),
                [q],
              )
            }),
            make(global_value("RegExp"), [v("16 instances"), v("")]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v("CLI produces saved editable path layout and refuses overwriting"),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_4"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("moonmold-path-array-cli-"),
                  ],
                ),
              ])
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-path-array.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let args : V = @host.checked(() => {
              sequence([
                cli,
                v("--input"),
                prop(
                  make(global_value("URL"), [
                    v("../fixtures/reference-array-seed.layout.json"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  "pathname",
                ),
                v("--instance"),
                v("panel"),
                v("--count"),
                v("5"),
                v("--points-mm"),
                v("0,0,0;30,0,0;30,0,70"),
              ])
            })
            let run : V = v(fn(extra : V) -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_2"), "spawnSync"),
                [
                  prop(global_value("process"), "execPath"),
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [args])),
                      v(call(global_value("Array"), "from", [extra])),
                    ]).cast(),
                  ),
                  obj([("encoding", v("utf8"))]),
                ],
              )
            })
            let r : V = @host.checked(() => invoke(run, [sequence([])]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(r, "status"), v(0), prop(r, "stderr")],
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
                      call(global_value("JSON"), "parse", [prop(r, "stdout")]),
                      "instances",
                    ),
                    "length",
                  ),
                  v(5),
                ],
              )
            })
            |> ignore
            let file : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_5"), "default"),
                "join",
                [dir, v("placed.json")],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(invoke(run, [sequence([v("--output"), file])]), "status"),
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
                  prop(invoke(run, [sequence([v("--output"), file])]), "status"),
                  v(1),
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
                    invoke(run, [sequence([v("--count"), v("6")])]),
                    "status",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_6"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "actual HTTP route returns editable geometry and rejects bad requests",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let base : V = wait(() => server_for(t))
            let send : V = v(fn(body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/path-array")),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [body])),
                ]),
              ])
            })
            let r : V = wait(() => invoke(send, [invoke(request.val, [])]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(r, "status"), v(200)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => call(r, "json", [])),
                invoke(
                  prop(prop(api_bindings, "dependency_7"), "arrayReferencePath"),
                  [invoke(request.val, [])],
                ),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => {
                  invoke(send, [
                    merge([
                      obj([]),
                      invoke(request.val, []),
                      obj([("count", v(0))]),
                    ]),
                  ])
                }),
                "status",
              ),
              v(400),
            ])
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_6"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "served UI applies path, saves/reopens, and keeps prior layout on invalid input",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let base : V = wait(() => server_for(t))
            let html : V = {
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
            let elements : V = @host.checked(() => make(global_value("Map"), []))
            let blobs : V = @host.checked(() => make(global_value("Map"), []))
            let mut serial : V = v(0)
            fn el(id : V) -> V {
              if truthy(v(!truthy(call(elements, "has", [id])))) {
                call(elements, "set", [
                  id,
                  obj([
                    ("value", v("0")),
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
                        let child : V = @host.prop(args_list, "0")
                        call(prop(receiver, "children"), "push", [child])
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
            @host.checked(() => put(el(v("preview")), "width", v(1000)))
            |> ignore
            @host.checked(() => put(el(v("preview")), "height", v(400)))
            |> ignore
            @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_3"), "runInNewContext"),
                [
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
                      ]),
                    ),
                    ("Blob", global_value("Blob")),
                    ("Uint8Array", global_value("Uint8Array")),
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
                        ("revokeObjectURL", v(fn() -> V { undef() })),
                      ]),
                    ),
                    (
                      "fetch",
                      v(fn(route : V, options : V) -> V {
                        return invoke(global_value("fetch"), [
                          combine(base, route),
                          options,
                        ])
                      }),
                    ),
                  ]),
                ],
              )
            })
            |> ignore
            let event : V = obj([("preventDefault", v(fn() -> V { undef() }))])
            let saved : V = v(fn() -> V {
              promise(() => {
                return call(global_value("JSON"), "parse", [
                  wait(() => {
                    call(
                      call(blobs, "get", [
                        prop(
                          lookup(prop(el(v("downloads")), "children"), v(0)),
                          "href",
                        ),
                      ]),
                      "text",
                      [],
                    )
                  }),
                ])
              })
            })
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
                            call(global_value("JSON"), "stringify", [seed.val])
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
              call(prop(el(v("load-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("path-array-controls")), "disabled"), v(false)],
              )
            })
            |> ignore
            @host.checked(() => put(el(v("path-array-count")), "value", v("5")))
            |> ignore
            @host.checked(() => {
              put(
                el(v("path-array-points")),
                "value",
                call(global_value("JSON"), "stringify", [
                  prop(invoke(request.val, []), "points_mm"),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(prop(el(v("path-array-form")), "handlers"), "submit", [event])
            })
            |> ignore
            let result_value : V = wait(() => invoke(saved, []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(result_value, "instances"), "length"), v(5)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(
                    prop(
                      call(prop(result_value, "instances"), "at", [v(-1.0)]),
                      "transform",
                    ),
                    "translation_mm",
                  ),
                  sequence([v(30), v(0), v(70)]),
                ],
              )
            })
            |> ignore
            let old : V = prop(
              lookup(prop(el(v("downloads")), "children"), v(0)),
              "href",
            )
            @host.checked(() => {
              put(el(v("path-array-points")), "value", v("invalid"))
            })
            |> ignore
            wait(() => {
              call(prop(el(v("path-array-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    lookup(prop(el(v("downloads")), "children"), v(0)),
                    "href",
                  ),
                  old,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                el(v("layout-file")),
                "files",
                sequence([
                  obj([
                    ("size", v(10000)),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("JSON"), "stringify", [
                              result_value,
                            ])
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
              call(prop(el(v("load-form")), "handlers"), "submit", [event])
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => invoke(saved, [])), result_value],
            )
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_6"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
