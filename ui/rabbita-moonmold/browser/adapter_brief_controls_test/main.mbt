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
let fixtures : Ref[V] = Ref(undef())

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
    wait(() => {
      call(call(server, "listeners", [v("request")]), string(v(0)), [
        request,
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
        ]),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        call(server, "address", []),
        absent,
        v("Fixture never opens a browser or listener"),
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
    fixtures.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/structured-brief-controls.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    sha.val = v(fn(bytes : V) -> V {
      return v(
        "sha256:" +
        string(
          call(
            call(
              invoke(prop(prop(api_bindings, "dependency_1"), "createHash"), [
                v("sha256"),
              ]),
              "update",
              [bytes],
            ),
            "digest",
            [v("hex")],
          ),
        ),
      )
    })
    for element_1432 in entries(fixtures.val) {
      let group_1432 : V = element_1432
      let units : V = prop(group_1432, "units")
      let first : V = prop(group_1432, "first")
      let revised : V = prop(group_1432, "revised")
      ({
        let arguments : FixedArray[V] = [
          v(
            "structured brief freeze build revise recover preserves exact history in " +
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
                      v("moonmold-brief-controls-"),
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
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(first, "units"), units],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(revised, "units"), units],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(first, "revision"), v(1)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(revised, "revision"), v(2)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    prop(first, "dimensions_mm"),
                    obj([
                      ("width", v(1200)),
                      ("depth", v(800)),
                      ("height", v(600)),
                    ]),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    prop(revised, "dimensions_mm"),
                    obj([
                      ("width", v(1500)),
                      ("depth", v(800)),
                      ("height", v(600)),
                    ]),
                  ],
                )
              })
              |> ignore
              let mut binding : V = wait(() => {
                ok(
                  sequence([
                    workspace,
                    v("POST"),
                    v("/api/delivery/brief"),
                    obj([("brief", first)]),
                  ]),
                )
              })
              let first_binding : V = @host.checked(() => {
                invoke(global_value("structuredClone"), [binding])
              })
              let mut parent : V = v("mm1-empty-scene")
              let mut sequence_value : V = v(0)
              let execute : V = v(fn(method_value : V, params : V) -> V {
                promise(() => {
                  @host.checked(() => {
                    sequence_value = combine(sequence_value, v(1))
                    sequence_value
                  })
                  |> ignore
                  let request : V = obj([
                    ("contract_id", v("moonmold.spatial-operation-request.v1")),
                    ("request_id", v("brief-request-" + string(sequence_value))),
                    (
                      "idempotency_key",
                      v("brief-operation-" + string(sequence_value)),
                    ),
                    ("project_id", prop(first, "project_id")),
                    ("model_id", prop(first, "model_id")),
                    ("expected_parent_digest", parent),
                    ("authority", v("WorkspaceMutation")),
                    ("intent", v("Structured brief fixture only")),
                    (
                      "reference_artifacts",
                      sequence([prop(binding, "reference")]),
                    ),
                    ("constraints", sequence([v("No physical authority")])),
                    ("backend_preference", v("mock-reference")),
                    (
                      "operation",
                      obj([("method", method_value), ("params", params)]),
                    ),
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
              let export_model : V = v(fn() -> V {
                return invoke(execute, [
                  v("representation.export"),
                  obj([
                    ("representation", v("presentation")),
                    (
                      "outputPath",
                      v(
                        ".moonsuite/products/moonmold/projects/" +
                        string(prop(first, "project_id")) +
                        "/" +
                        string(prop(first, "model_id")) +
                        "/representations/brief-" +
                        string(sequence_value) +
                        ".json",
                      ),
                    ),
                  ]),
                ])
              })
              let build : V = v(fn(run : V) -> V {
                return ok(
                  sequence([
                    workspace,
                    v("POST"),
                    v("/api/delivery/build"),
                    obj([
                      (
                        "attempt_id",
                        prop(prop(run, "flow_request"), "attempt_id"),
                      ),
                      ("brief_ref", prop(binding, "reference")),
                    ]),
                  ]),
                )
              })
              wait(() => {
                invoke(execute, [
                  v("scene.create-model"),
                  obj([
                    ("name", prop(first, "model_id")),
                    ("units", units),
                    ("coordinateFrame", v("z-up-right-handed")),
                  ]),
                ])
              })
              |> ignore
              wait(() => {
                invoke(execute, [
                  v("scene.create-box"),
                  obj([
                    ("objectId", v("primary-mass")),
                    ("widthMm", prop(prop(first, "dimensions_mm"), "width")),
                    ("depthMm", prop(prop(first, "dimensions_mm"), "depth")),
                    ("heightMm", prop(prop(first, "dimensions_mm"), "height")),
                  ]),
                ])
              })
              |> ignore
              let original_run : V = wait(() => invoke(export_model, []))
              let original : V = wait(() => invoke(build, [original_run]))
              let package_id : V = prop(
                prop(original, "manifest"),
                "package_id",
              )
              let original_bundle : V = prop(
                wait(() => {
                  call_value(
                    workspace,
                    v("GET"),
                    prop(original, "download_url"),
                    undef(),
                  )
                }),
                "text",
              )
              let original_brief_file : V = prop(
                wait(() => {
                  call_value(
                    workspace,
                    v("GET"),
                    v(
                      "/api/delivery/" + string(package_id) + "/file/brief.json",
                    ),
                    undef(),
                  )
                }),
                "text",
              )
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    prop(
                      call(global_value("JSON"), "parse", [original_brief_file]),
                      "brief",
                    ),
                    first,
                  ],
                )
              })
              |> ignore
              let brief_member : V = @host.checked(() => {
                call(prop(prop(original, "manifest"), "files"), "find", [
                  v(fn(file : V) -> V {
                    return v(same(prop(file, "name"), v("brief.json")))
                  }),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    invoke(sha.val, [original_brief_file]),
                    prop(brief_member, "sha256"),
                  ],
                )
              })
              |> ignore
              let frozen_bytes : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  call(
                    prop(prop(api_bindings, "dependency_4"), "default"),
                    "join",
                    [workspace, prop(first_binding, "reference")],
                  ),
                ])
              })
              wait(() => {
                ok(
                  sequence([
                    workspace,
                    v("POST"),
                    v("/api/review"),
                    obj([
                      (
                        "attempt_id",
                        prop(prop(original_run, "flow_request"), "attempt_id"),
                      ),
                      ("reviewer", v("Synthetic fixture reviewer")),
                      ("decision", v("approve")),
                      ("notes", v("Fixture-only original package review")),
                      ("delivery_id", package_id),
                      ("delivery_digest", prop(original, "manifest_digest")),
                    ]),
                  ]),
                )
              })
              |> ignore
              let reviewed : V = wait(() => {
                ok(
                  sequence([
                    workspace,
                    v("GET"),
                    v("/api/delivery/" + string(package_id)),
                  ]),
                )
              })
              let reviewed_bytes : V = prop(
                wait(() => {
                  call_value(
                    workspace,
                    v("GET"),
                    prop(reviewed, "download_url"),
                    undef(),
                  )
                }),
                "text",
              )
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(reviewed, "review_status"), v("approve")],
                )
              })
              |> ignore
              ({
                binding = wait(() => {
                  ok(
                    sequence([
                      workspace,
                      v("POST"),
                      v("/api/delivery/brief"),
                      obj([("brief", revised)]),
                    ]),
                  )
                })
                binding
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "notEqual",
                  [prop(binding, "reference"), prop(first_binding, "reference")],
                )
              })
              |> ignore
              wait(() => {
                invoke(execute, [
                  v("scene.create-box"),
                  obj([
                    ("objectId", v("primary-mass")),
                    ("widthMm", prop(prop(revised, "dimensions_mm"), "width")),
                    ("depthMm", prop(prop(revised, "dimensions_mm"), "depth")),
                    ("heightMm", prop(prop(revised, "dimensions_mm"), "height")),
                  ]),
                ])
              })
              |> ignore
              let changed : V = {
                let pending_item = invoke(build, [
                  wait(() => invoke(export_model, [])),
                ])
                wait(() => pending_item)
              }
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(changed, "review_status"), v("pending")],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [prop(changed, "reviews"), sequence([])],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(prop(changed, "manifest"), "brief_revision"), v(2)],
                )
              })
              |> ignore
              let bundle : V = wait(() => {
                ok(
                  sequence([workspace, v("GET"), prop(changed, "download_url")]),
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
                  "deepEqual",
                  [
                    prop(
                      lookup(prop(prop(source, "model"), "objects"), v(0)),
                      "dimensions_mm",
                    ),
                    prop(revised, "dimensions_mm"),
                  ],
                )
              })
              |> ignore
              let obj_value : V = @host.checked(() => {
                prop(invoke(file, [v("presentation.obj")]), "text")
              })
              let first_vertex : V = @host.checked(() => {
                call(
                  call(
                    call(
                      call(call(obj_value, "split", [v("\n")]), "find", [
                        v(fn(line : V) -> V {
                          return call(line, "startsWith", [v("v ")])
                        }),
                      ]),
                      "split",
                      [v(" ")],
                    ),
                    "slice",
                    [v(1)],
                  ),
                  "map",
                  [global_value("Number")],
                )
              })
              let divisor : V = lookup(
                obj([("mm", v(1)), ("cm", v(10)), ("m", v(1000))]),
                units,
              )
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    first_vertex,
                    sequence([
                      v(-750.0 / number(divisor)),
                      v(-400.0 / number(divisor)),
                      v(-300.0 / number(divisor)),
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
                    prop(invoke(file, [v("preview.svg")]), "text"),
                    make(global_value("RegExp"), [
                      v("FIXTURE ONLY · NOT BLENDER · NO PHYSICAL AUTHORITY"),
                      v(""),
                    ]),
                  ],
                )
              })
              |> ignore
              let change : V = @host.checked(() => {
                call(global_value("JSON"), "parse", [
                  prop(invoke(file, [v("change-report.json")]), "text"),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(change, "previous_package_id"), package_id],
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
                        prop(original, "download_url"),
                        undef(),
                      )
                    }),
                    "text",
                  ),
                  original_bundle,
                ],
              )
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
                        prop(reviewed, "download_url"),
                        undef(),
                      )
                    }),
                    "text",
                  ),
                  reviewed_bytes,
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [
                        call(
                          prop(prop(api_bindings, "dependency_4"), "default"),
                          "join",
                          [workspace, prop(first_binding, "reference")],
                        ),
                      ],
                    )
                  }),
                  frozen_bytes,
                ],
              )
              |> ignore
              let historical : V = wait(() => {
                ok(
                  sequence([
                    workspace,
                    v("GET"),
                    v("/api/delivery/" + string(package_id)),
                  ]),
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(historical, "stale"), v(true)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [prop(historical, "reviews"), prop(reviewed, "reviews")],
                )
              })
              |> ignore
              let recovery : V = wait(() => {
                ok(sequence([workspace, v("GET"), v("/api/recovery/latest")]))
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(prop(recovery, "delivery"), "manifest_digest"),
                    prop(changed, "manifest_digest"),
                  ],
                )
              })
              |> ignore
              let actual_brief_file : V = wait(() => {
                call_value(
                  workspace,
                  v("GET"),
                  v(
                    "/api/delivery/" +
                    string(prop(prop(changed, "manifest"), "package_id")) +
                    "/file/brief.json",
                  ),
                  undef(),
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(actual_brief_file, "status"), v(200)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [prop(call(actual_brief_file, "json", []), "brief"), revised],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    invoke(sha.val, [prop(actual_brief_file, "text")]),
                    prop(
                      call(prop(prop(changed, "manifest"), "files"), "find", [
                        v(fn(member_value : V) -> V {
                          return v(
                            same(prop(member_value, "name"), v("brief.json")),
                          )
                        }),
                      ]),
                      "sha256",
                    ),
                  ],
                )
              })
              |> ignore
              for
                invalid in entries(
                  sequence([
                    merge([obj([]), revised, obj([("units", v("relative"))])]),
                    merge([
                      obj([]),
                      revised,
                      obj([("physical_authority", v(true))]),
                    ]),
                    merge([
                      obj([]),
                      revised,
                      obj([("title", v("not in schema"))]),
                    ]),
                  ]),
                ) {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      wait(() => {
                        call_value(
                          workspace,
                          v("POST"),
                          v("/api/delivery/brief"),
                          obj([("brief", invalid)]),
                        )
                      }),
                      "status",
                    ),
                    v(400),
                  ],
                )
                |> ignore
              }
              if truthy(
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONMOLD_BRIEF_EVIDENCE_DIR",
                  ),
                ) {
                let destination : V = @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_4"), "default"),
                    "join",
                    [
                      prop(
                        prop(global_value("process"), "env"),
                        "MOONMOLD_BRIEF_EVIDENCE_DIR",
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
                        [destination, v("host-brief-ui-bridge.json")],
                      ),
                      call(global_value("JSON"), "stringify", [
                        obj([
                          ("delivery", prop(recovery, "delivery")),
                          ("record", call(actual_brief_file, "json", [])),
                          ("expected_brief", revised),
                        ]),
                      ]),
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
                        [destination, v("first-reviewed.json")],
                      ),
                      reviewed_bytes,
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
                        [destination, v("revised-bundle.json")],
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
                        [destination, v("historical-package.json")],
                      ),
                      v(
                        string(
                          call(global_value("JSON"), "stringify", [
                            historical,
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
