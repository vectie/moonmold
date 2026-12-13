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
let typed_operations : Ref[V] = Ref(undef())

///|
let sha : Ref[V] = Ref(undef())

///|
fn call_value(workspace : V, method_value : V, url : V, body : V) -> V {
  promise(() => {
    let server : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "createOperatorServer"), [
        obj([("workspaceRoot", workspace)]),
      ])
    })
    let request : V = @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_5"), "Readable"), "from", [
        if truthy(v(same(body, undef()))) {
          sequence([])
        } else {
          sequence([
            call(global_value("Buffer"), "from", [
              call(global_value("JSON"), "stringify", [body]),
            ]),
          ])
        },
      ])
    })
    @host.checked(() => put(request, "method", method_value)) |> ignore
    @host.checked(() => put(request, "url", url)) |> ignore
    let mut status : V = undef()
    let mut bytes : V = undef()
    let response : V = @host.checked(() => {
      obj([
        (
          "writeHead",
          v(fn(code : V) -> V {
            ({
              status = code
              status
            })
            |> ignore
            undef()
          }),
        ),
        (
          "end",
          v(fn(value : V) -> V {
            ({
              bytes = invoke(global_value("String"), [value])
              bytes
            })
            |> ignore
            undef()
          }),
        ),
      ])
    })
    wait(() => {
      call(call(server, "listeners", [v("request")]), string(v(0)), [
        request, response,
      ])
    })
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        call(server, "address", []),
        absent,
        v("Synthetic handler never opens a live listener"),
      ])
    })
    |> ignore
    return @host.checked(() => {
      obj([
        ("status", status),
        ("text", bytes),
        (
          "json",
          v(fn() -> V { return call(global_value("JSON"), "parse", [bytes]) }),
        ),
      ])
    })
  })
}

///|
fn ok(args : V) -> V {
  promise(() => {
    let result_value : V = wait(() => {
      invoke(
        v(call_value),
        spread([v(call(global_value("Array"), "from", [args]))]).cast(),
      )
    })
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(result_value, "status"),
        v(200),
        prop(result_value, "text"),
      ])
    })
    |> ignore
    return @host.checked(() => call(result_value, "json", []))
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    typed_operations.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/typed-object-controls.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    sha.val = v(fn(text : V) -> V {
      return v(
        "sha256:" +
        string(
          call(
            call(
              invoke(prop(prop(api_bindings, "dependency_1"), "createHash"), [
                v("sha256"),
              ]),
              "update",
              [text],
            ),
            "digest",
            [v("hex")],
          ),
        ),
      )
    })
    for units in entries(sequence([v("mm"), v("cm"), v("m")])) {
      ({
        let arguments : FixedArray[V] = [
          v(
            "typed object fixture reaches native source OBJ SVG and digest parity in " +
            string(units),
          ),
          obj([("timeout", v(180000))]),
          v(fn(t : V) -> V {
            promise(() => {
              let workspace : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                  call(
                    prop(prop(api_bindings, "dependency_4"), "default"),
                    "join",
                    [
                      call(
                        prop(prop(api_bindings, "dependency_3"), "default"),
                        "tmpdir",
                        [],
                      ),
                      v("moonmold-typed-controls-"),
                    ],
                  ),
                ])
              })
              @host.checked(() => {
                call(t, "after", [
                  v(fn() -> V {
                    return invoke(
                      prop(prop(api_bindings, "dependency_2"), "rm"),
                      [
                        workspace,
                        obj([("recursive", v(true)), ("force", v(true))]),
                      ],
                    )
                  }),
                ])
              })
              |> ignore
              let brief : V = wait(() => {
                ok(
                  sequence([
                    workspace,
                    v("POST"),
                    v("/api/delivery/brief"),
                    obj([
                      (
                        "brief",
                        obj([
                          ("contract_id", v("moonmold.digital-brief.v1")),
                          (
                            "commitment_ref",
                            v("typed-fixture-" + string(units)),
                          ),
                          ("revision", v(1)),
                          ("project_id", v("typed-project")),
                          ("model_id", v("example-model")),
                          (
                            "intended_use",
                            v("Synthetic typed editor digital geometry parity"),
                          ),
                          ("units", units),
                          ("coordinate_frame", v("z-up-right-handed")),
                          (
                            "dimensions_mm",
                            obj([
                              ("width", v(1200)),
                              ("depth", v(800)),
                              ("height", v(600)),
                            ]),
                          ),
                          (
                            "constraints",
                            sequence([v("Fixture only; no physical authority")]),
                          ),
                          (
                            "deliverables",
                            sequence([v("editable-source"), v("presentation")]),
                          ),
                          (
                            "review_criteria",
                            sequence([
                              v(
                                "Exact typed dimensions, signed absolute positions, units and file digests",
                              ),
                            ]),
                          ),
                          ("physical_authority", v(false)),
                        ]),
                      ),
                    ]),
                  ]),
                )
              })
              let mut parent : V = v("mm1-empty-scene")
              let mut revision : V = v(0)
              let operations : V = @host.checked(() => {
                invoke(global_value("structuredClone"), [typed_operations.val])
              })
              @host.checked(() => {
                put(prop(lookup(operations, v(0)), "params"), "units", units)
              })
              |> ignore
              let execute : V = v(fn(operation : V) -> V {
                promise(() => {
                  @host.checked(() => {
                    revision = combine(revision, v(1))
                    revision
                  })
                  |> ignore
                  let request : V = obj([
                    ("contract_id", v("moonmold.spatial-operation-request.v1")),
                    ("request_id", v("typed-request-" + string(revision))),
                    (
                      "idempotency_key",
                      v("typed-operation-" + string(revision)),
                    ),
                    ("project_id", v("typed-project")),
                    ("model_id", v("example-model")),
                    ("expected_parent_digest", parent),
                    ("authority", v("WorkspaceMutation")),
                    ("intent", v("Typed-control fixture only")),
                    (
                      "reference_artifacts",
                      sequence([prop(brief, "reference")]),
                    ),
                    ("constraints", sequence([v("No physical authority")])),
                    ("backend_preference", v("mock-reference")),
                    ("operation", operation),
                  ])
                  let validation : V = wait(() => {
                    ok(
                      sequence([
                        workspace,
                        v("POST"),
                        v("/api/run"),
                        obj([("mode", v("validate")), ("request", request)]),
                      ]),
                    )
                  })
                  @host.checked(() => {
                    call(
                      prop(prop(api_bindings, "dependency_0"), "default"),
                      "equal",
                      [
                        prop(
                          prop(
                            prop(validation, "receipt"),
                            "validation_evidence",
                          ),
                          "accepted",
                        ),
                        v(true),
                      ],
                    )
                  })
                  |> ignore
                  let run : V = wait(() => {
                    ok(
                      sequence([
                        workspace,
                        v("POST"),
                        v("/api/run"),
                        obj([("mode", v("execute")), ("request", request)]),
                      ]),
                    )
                  })
                  @host.checked(() => {
                    call(
                      prop(prop(api_bindings, "dependency_0"), "default"),
                      "equal",
                      [
                        prop(prop(run, "receipt"), "physical_authority"),
                        v(false),
                      ],
                    )
                  })
                  |> ignore
                  @host.checked(() => {
                    parent = prop(prop(run, "receipt"), "after_digest")
                    parent
                  })
                  |> ignore
                  return run
                })
              })
              for operation in entries(operations) {
                wait(() => invoke(execute, [operation])) |> ignore
              }
              let exported : V = wait(() => {
                invoke(execute, [
                  obj([
                    ("method", v("representation.export")),
                    (
                      "params",
                      obj([
                        ("representation", v("presentation")),
                        (
                          "outputPath",
                          v(
                            ".moonsuite/products/moonmold/projects/typed-project/example-model/representations/typed-" +
                            string(units) +
                            ".json",
                          ),
                        ),
                      ]),
                    ),
                  ]),
                ])
              })
              let delivery : V = wait(() => {
                ok(
                  sequence([
                    workspace,
                    v("POST"),
                    v("/api/delivery/build"),
                    obj([
                      (
                        "attempt_id",
                        prop(prop(exported, "flow_request"), "attempt_id"),
                      ),
                      ("brief_ref", prop(brief, "reference")),
                    ]),
                  ]),
                )
              })
              let bundle : V = wait(() => {
                ok(
                  sequence([workspace, v("GET"), prop(delivery, "download_url")]),
                )
              })
              let file : V = v(fn(name : V) -> V {
                return call(prop(bundle, "file_contents"), "find", [
                  v(fn(entry : V) -> V {
                    return v(same(prop(entry, "name"), name))
                  }),
                ])
              })
              for entry in entries(prop(bundle, "file_contents")) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      invoke(sha.val, [prop(entry, "text")]),
                      prop(entry, "sha256"),
                    ],
                  )
                })
                |> ignore
              }
              let source : V = @host.checked(() => {
                call(global_value("JSON"), "parse", [
                  prop(invoke(file, [v("editable-source.json")]), "text"),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(source, "contract_id"),
                    v("moonmold.editable-primitive-source.v1"),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [prop(source, "operations"), operations],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(prop(source, "model"), "units"), units],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    prop(
                      lookup(prop(prop(source, "model"), "objects"), v(0)),
                      "translation_mm",
                    ),
                    obj([("x", v(200)), ("y", v(-100.0)), ("z", v(300))]),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    prop(
                      lookup(prop(prop(source, "model"), "objects"), v(1)),
                      "translation_mm",
                    ),
                    obj([("x", v(-450.0)), ("y", v(200)), ("z", v(800))]),
                  ],
                )
              })
              |> ignore
              let scale : V = lookup(
                obj([("mm", v(1)), ("cm", v(10)), ("m", v(1000))]),
                units,
              )
              let obj_value : V = @host.checked(() => {
                prop(invoke(file, [v("presentation.obj")]), "text")
              })
              let vertices : V = @host.checked(() => {
                call(
                  call(call(obj_value, "split", [v("\n")]), "filter", [
                    v(fn(line : V) -> V {
                      return call(line, "startsWith", [v("v ")])
                    }),
                  ]),
                  "map",
                  [
                    v(fn(line : V) -> V {
                      return call(
                        call(call(line, "split", [v(" ")]), "slice", [v(1)]),
                        "map",
                        [global_value("Number")],
                      )
                    }),
                  ],
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(vertices, "length"), v(26)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      call(call(obj_value, "split", [v("\n")]), "filter", [
                        v(fn(line : V) -> V {
                          return call(line, "startsWith", [v("f ")])
                        }),
                      ]),
                      "length",
                    ),
                    v(17),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    lookup(vertices, v(0)),
                    sequence([
                      v(-400.0 / number(scale)),
                      v(-500.0 / number(scale)),
                      v(0),
                    ]),
                  ],
                )
              })
              |> ignore
              let minima : V = @host.checked(() => {
                call(sequence([v(0), v(1), v(2)]), "map", [
                  v(fn(axis : V) -> V {
                    return call(
                      global_value("Math"),
                      "min",
                      spread([
                        v(
                          call(global_value("Array"), "from", [
                            call(vertices, "map", [
                              v(fn(point : V) -> V {
                                return lookup(point, axis)
                              }),
                            ]),
                          ]),
                        ),
                      ]).cast(),
                    )
                  }),
                ])
              })
              let maxima : V = @host.checked(() => {
                call(sequence([v(0), v(1), v(2)]), "map", [
                  v(fn(axis : V) -> V {
                    return call(
                      global_value("Math"),
                      "max",
                      spread([
                        v(
                          call(global_value("Array"), "from", [
                            call(vertices, "map", [
                              v(fn(point : V) -> V {
                                return lookup(point, axis)
                              }),
                            ]),
                          ]),
                        ),
                      ]).cast(),
                    )
                  }),
                ])
              })
              let expected_minima : V = @host.checked(() => {
                sequence([
                  v(
                    number(
                      combine(
                        v(-450.0),
                        v(
                          350.0 *
                          number(
                            call(global_value("Math"), "cos", [
                              v(
                                8.0 *
                                number(prop(global_value("Math"), "PI")) /
                                9.0,
                              ),
                            ]),
                          ),
                        ),
                      ),
                    ) /
                    number(scale),
                  ),
                  v(-500.0 / number(scale)),
                  v(0),
                ])
              })
              let expected_maxima : V = @host.checked(() => {
                sequence([
                  v(800.0 / number(scale)),
                  v(
                    number(
                      combine(
                        v(200),
                        v(
                          350.0 *
                          number(
                            call(global_value("Math"), "sin", [
                              v(
                                4.0 *
                                number(prop(global_value("Math"), "PI")) /
                                9.0,
                              ),
                            ]),
                          ),
                        ),
                      ),
                    ) /
                    number(scale),
                  ),
                  v(1600.0 / number(scale)),
                ])
              })
              for axis = v(0)
                  truthy(v(number(axis) < 3.0))
                  axis = combine(axis, v(1)) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "ok",
                    [
                      v(
                        number(
                          call(global_value("Math"), "abs", [
                            v(
                              number(lookup(minima, axis)) -
                              number(lookup(expected_minima, axis)),
                            ),
                          ]),
                        ) <
                        0.000001,
                      ),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "ok",
                    [
                      v(
                        number(
                          call(global_value("Math"), "abs", [
                            v(
                              number(lookup(maxima, axis)) -
                              number(lookup(expected_maxima, axis)),
                            ),
                          ]),
                        ) <
                        0.000001,
                      ),
                    ],
                  )
                })
                |> ignore
              }
              let svg : V = @host.checked(() => {
                prop(invoke(file, [v("preview.svg")]), "text")
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "match",
                  [
                    svg,
                    make(global_value("RegExp"), [
                      v("FIXTURE ONLY · NOT BLENDER · NO PHYSICAL AUTHORITY"),
                      v(""),
                    ]),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "doesNotMatch",
                  [
                    svg,
                    make(global_value("RegExp"), [
                      v("NaN|Infinity|<script"),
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
                      prop(prop(delivery, "manifest"), "backend"),
                      "blender_evidence",
                    ),
                    v(false),
                  ],
                )
              })
              |> ignore
              let original_download : V = prop(
                wait(() => {
                  call_value(
                    workspace,
                    v("GET"),
                    prop(delivery, "download_url"),
                    undef(),
                  )
                }),
                "text",
              )
              let moved : V = wait(() => {
                invoke(execute, [
                  obj([
                    ("method", v("scene.set-transform")),
                    (
                      "params",
                      obj([
                        ("objectId", v("support-cylinder")),
                        ("xMm", v(-500.0)),
                        ("yMm", v(200)),
                        ("zMm", v(800)),
                      ]),
                    ),
                  ]),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "notEqual",
                  [
                    prop(prop(moved, "receipt"), "after_digest"),
                    prop(prop(exported, "receipt"), "after_digest"),
                  ],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    wait(() => {
                      call_value(
                        workspace,
                        v("GET"),
                        prop(delivery, "download_url"),
                        undef(),
                      )
                    }),
                    "text",
                  ),
                  original_download,
                ],
              )
              |> ignore
              let stale : V = wait(() => {
                call_value(
                  workspace,
                  v("POST"),
                  v("/api/run"),
                  obj([
                    ("mode", v("execute")),
                    (
                      "request",
                      merge([
                        obj([]),
                        prop(moved, "request"),
                        obj([
                          ("request_id", v("typed-stale-parent")),
                          ("idempotency_key", v("typed-stale-parent")),
                          (
                            "expected_parent_digest",
                            prop(prop(exported, "receipt"), "after_digest"),
                          ),
                        ]),
                      ]),
                    ),
                  ]),
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(stale, "status"), v(400)],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    wait(() => {
                      call_value(
                        workspace,
                        v("GET"),
                        prop(delivery, "download_url"),
                        undef(),
                      )
                    }),
                    "text",
                  ),
                  original_download,
                ],
              )
              |> ignore
              if truthy(
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONMOLD_TYPED_EVIDENCE_DIR",
                  ),
                ) {
                let destination : V = @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_4"), "default"),
                    "join",
                    [
                      prop(
                        prop(global_value("process"), "env"),
                        "MOONMOLD_TYPED_EVIDENCE_DIR",
                      ),
                      units,
                    ],
                  )
                })
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
                    destination,
                    obj([("recursive", v(true))]),
                  ])
                })
                |> ignore
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_2"), "writeFile"),
                    [
                      call(
                        prop(prop(api_bindings, "dependency_4"), "default"),
                        "join",
                        [destination, v("bundle.json")],
                      ),
                      v(
                        string(
                          call(global_value("JSON"), "stringify", [
                            bundle,
                            absent,
                            v(2),
                          ]),
                        ) +
                        "\n",
                      ),
                    ],
                  )
                })
                |> ignore
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_2"), "writeFile"),
                    [
                      call(
                        prop(prop(api_bindings, "dependency_4"), "default"),
                        "join",
                        [destination, v("typed-operations.json")],
                      ),
                      v(
                        string(
                          call(global_value("JSON"), "stringify", [
                            operations,
                            absent,
                            v(2),
                          ]),
                        ) +
                        "\n",
                      ),
                    ],
                  )
                })
                |> ignore
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "cp"), [
                    workspace,
                    call(
                      prop(prop(api_bindings, "dependency_4"), "default"),
                      "join",
                      [destination, v("workspace")],
                    ),
                    obj([("recursive", v(true))]),
                  ])
                })
                |> ignore
              }
              undef()
            })
          }),
        ]
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "default"), arguments)
        })
      })
      |> ignore
    }
    obj([])
  })
}
