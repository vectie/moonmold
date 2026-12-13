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
  default_value,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let assignments : Ref[V] = Ref(undef())

///|
let scene_url : Ref[V] = Ref(undef())

///|
let create : Ref[V] = Ref(undef())

///|
let box : Ref[V] = Ref(undef())

///|
let cylinder : Ref[V] = Ref(undef())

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
    let mut text : V = undef()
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
                text = invoke(global_value("String"), [value])
                text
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
      ])
    })
    |> ignore
    return @host.checked(() => {
      obj([
        ("status", status),
        ("text", text),
        (
          "json",
          v(fn() -> V { return call(global_value("JSON"), "parse", [text]) }),
        ),
      ])
    })
  })
}

///|
fn ok(args : V) -> V {
  promise(() => {
    let response : V = wait(() => {
      invoke(
        v(call_value),
        spread([v(call(global_value("Array"), "from", [args]))]).cast(),
      )
    })
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(response, "status"),
        v(200),
        prop(response, "text"),
      ])
    })
    |> ignore
    return @host.checked(() => call(response, "json", []))
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    assignments.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/typed-material-controls.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    scene_url.val = v(fn(arg_0 : V) -> V {
      let model : V = default_value(arg_0, () => v("model-a"))
      return v(
        "/api/scene/retained?project_id=material-project&model_id=" +
        string(model),
      )
    })
    create.val = obj([
      ("method", v("scene.create-model")),
      (
        "params",
        obj([
          ("name", v("material-fixture")),
          ("units", v("mm")),
          ("coordinateFrame", v("z-up-right-handed")),
        ]),
      ),
    ])
    box.val = obj([
      ("method", v("scene.create-box")),
      (
        "params",
        obj([
          ("objectId", v("primary-mass")),
          ("widthMm", v(10)),
          ("depthMm", v(20)),
          ("heightMm", v(30)),
        ]),
      ),
    ])
    cylinder.val = obj([
      ("method", v("scene.create-cylinder")),
      (
        "params",
        obj([
          ("objectId", v("cylinder-b")),
          ("radiusMm", v(5)),
          ("heightMm", v(25)),
          ("sides", v(9)),
        ]),
      ),
    ])
    ({
      let arguments : FixedArray[V] = [
        v(
          "typed material IDs round-trip through native receipts retained selection recovery and delivery without geometry changes",
        ),
        obj([("timeout", v(240000))]),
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
                    v("moonmold-material-"),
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
            let journal_path : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [
                  workspace,
                  v(
                    ".moonsuite/products/moonmold/runtime/semantic-journal.json",
                  ),
                ],
              )
            })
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
                        ("commitment_ref", v("material-fixture")),
                        ("revision", v(1)),
                        ("project_id", v("material-project")),
                        ("model_id", v("model-a")),
                        (
                          "intended_use",
                          v("Semantic material identity delivery fixture"),
                        ),
                        ("units", v("mm")),
                        ("coordinate_frame", v("z-up-right-handed")),
                        (
                          "dimensions_mm",
                          obj([
                            ("width", v(10)),
                            ("depth", v(20)),
                            ("height", v(30)),
                          ]),
                        ),
                        (
                          "constraints",
                          sequence([
                            v("Semantic labels only; no physical properties"),
                          ]),
                        ),
                        (
                          "deliverables",
                          sequence([v("editable-source"), v("presentation")]),
                        ),
                        (
                          "review_criteria",
                          sequence([
                            v(
                              "Exact material identity and unchanged primitive geometry",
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
            let mut serial : V = v(0)
            let request : V = v(fn(operation : V, arg_1 : V, arg_2 : V) -> V {
              let model : V = default_value(arg_1, () => v("model-a"))
              let overrides : V = default_value(arg_2, () => obj([]))
              return merge([
                obj([
                  ("contract_id", v("moonmold.spatial-operation-request.v1")),
                  (
                    "request_id",
                    v(
                      "material-" +
                      string(
                        {
                          serial = combine(serial, v(1))
                          serial
                        },
                      ),
                    ),
                  ),
                  ("idempotency_key", v("material-" + string(serial))),
                  ("project_id", v("material-project")),
                  ("model_id", model),
                  ("expected_parent_digest", parent),
                  ("authority", v("WorkspaceMutation")),
                  ("intent", v("Semantic identity regression fixture")),
                  ("reference_artifacts", sequence([prop(brief, "reference")])),
                  ("constraints", sequence([v("No physical authority")])),
                  ("backend_preference", v("mock-reference")),
                  ("operation", operation),
                ]),
                overrides,
                obj([]),
              ])
            })
            let execute : V = v(fn(operation : V, arg_1 : V, arg_2 : V) -> V {
              promise(() => {
                let model : V = default_value(arg_1, () => v("model-a"))
                let overrides : V = default_value(arg_2, () => obj([]))
                let run : V = wait(() => {
                  ok(
                    sequence([
                      workspace,
                      v("POST"),
                      v("/api/run"),
                      obj([
                        ("mode", v("execute")),
                        (
                          "request",
                          invoke(request, [operation, model, overrides]),
                        ),
                      ]),
                    ]),
                  )
                })
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [prop(prop(run, "receipt"), "physical_authority"), v(false)],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(
                        prop(prop(run, "receipt"), "backend_qualification"),
                        "blender_evidence",
                      ),
                      v(false),
                    ],
                  )
                })
                |> ignore
                if truthy(
                    v(same(prop(prop(run, "receipt"), "outcome"), v("applied"))),
                  ) {
                  @host.checked(() => {
                    parent = prop(prop(run, "receipt"), "after_digest")
                    parent
                  })
                  |> ignore
                }
                return run
              })
            })
            wait(() => invoke(execute, [create.val])) |> ignore
            wait(() => invoke(execute, [box.val])) |> ignore
            wait(() => invoke(execute, [cylinder.val])) |> ignore
            wait(() => {
              invoke(execute, [
                obj([
                  ("method", v("scene.set-transform")),
                  (
                    "params",
                    obj([
                      ("objectId", v("primary-mass")),
                      ("xMm", v(-12.0)),
                      ("yMm", v(22)),
                      ("zMm", v(33)),
                    ]),
                  ),
                ]),
              ])
            })
            |> ignore
            wait(() => {
              invoke(execute, [
                obj([
                  ("method", v("scene.set-transform")),
                  (
                    "params",
                    obj([
                      ("objectId", v("cylinder-b")),
                      ("xMm", v(42)),
                      ("yMm", v(-5.0)),
                      ("zMm", v(9)),
                    ]),
                  ),
                ]),
              ])
            })
            |> ignore
            let before : V = wait(() => {
              ok(sequence([workspace, v("GET"), invoke(scene_url.val, [])]))
            })
            let geometry : V = @host.checked(() => {
              call(prop(before, "objects"), "map", [
                prop(prop(api_bindings, "dependency_8"), "objectMesh"),
              ])
            })
            let runs : V = sequence([])
            for operation in entries(assignments.val) {
              let draft : V = @host.checked(() => invoke(request, [operation]))
              let saved : V = wait(() => {
                ok(
                  sequence([
                    workspace,
                    v("POST"),
                    v("/api/request/save"),
                    obj([("request", draft)]),
                  ]),
                )
              })
              let loaded : V = wait(() => {
                ok(
                  sequence([
                    workspace,
                    v("POST"),
                    v("/api/request/load"),
                    obj([("reference", prop(saved, "reference"))]),
                  ]),
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [prop(loaded, "request"), draft],
                )
              })
              |> ignore
              let bytes : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  journal_path,
                ])
              })
              let validation : V = wait(() => {
                ok(
                  sequence([
                    workspace,
                    v("POST"),
                    v("/api/run"),
                    obj([("mode", v("validate")), ("request", draft)]),
                  ]),
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      prop(prop(validation, "receipt"), "validation_evidence"),
                      "accepted",
                    ),
                    v(true),
                  ],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [journal_path],
                    )
                  }),
                  bytes,
                  v("validation never applies assignment"),
                ],
              )
              |> ignore
              let run : V = wait(() => {
                ok(
                  sequence([
                    workspace,
                    v("POST"),
                    v("/api/run"),
                    obj([("mode", v("execute")), ("request", draft)]),
                  ]),
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(prop(run, "receipt"), "outcome"), v("applied")],
                )
              })
              |> ignore
              @host.checked(() => {
                parent = prop(prop(run, "receipt"), "after_digest")
                parent
              })
              |> ignore
              @host.checked(() => call(runs, "push", [run])) |> ignore
            }
            let scene : V = wait(() => {
              ok(sequence([workspace, v("GET"), invoke(scene_url.val, [])]))
            })
            for operation in entries(assignments.val) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      call(prop(scene, "objects"), "find", [
                        v(fn(object_value : V) -> V {
                          return v(
                            same(
                              prop(object_value, "object_id"),
                              prop(prop(operation, "params"), "objectId"),
                            ),
                          )
                        }),
                      ]),
                      "material_id",
                    ),
                    prop(prop(operation, "params"), "materialId"),
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(prop(scene, "objects"), "map", [
                    prop(prop(api_bindings, "dependency_8"), "objectMesh"),
                  ]),
                  geometry,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(prop(scene, "objects"), "map", [
                    v(fn(arg_0 : V) -> V {
                      let group_5516 : V = arg_0
                      let _material_id : V = prop(group_5516, "material_id")
                      let object_value : V = without(group_5516, ["material_id"])
                      return object_value
                    }),
                  ]),
                  call(prop(before, "objects"), "map", [
                    v(fn(arg_0 : V) -> V {
                      let group_5576 : V = arg_0
                      let _material_id : V = prop(group_5576, "material_id")
                      let object_value : V = without(group_5576, ["material_id"])
                      return object_value
                    }),
                  ]),
                ],
              )
            })
            |> ignore
            let recovery : V = wait(() => {
              ok(sequence([workspace, v("GET"), v("/api/recovery/latest")]))
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(prop(prop(recovery, "run"), "request"), "operation"),
                  lookup(assignments.val, v(1)),
                ],
              )
            })
            |> ignore
            let replay : V = wait(() => {
              invoke(execute, [
                lookup(assignments.val, v(0)),
                v("model-a"),
                obj([
                  (
                    "idempotency_key",
                    prop(prop(lookup(runs, v(0)), "request"), "idempotency_key"),
                  ),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(replay, "receipt"), "outcome"),
                  v("idempotent-no-op"),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  wait(() => {
                    ok(
                      sequence([workspace, v("GET"), invoke(scene_url.val, [])]),
                    )
                  }),
                  "objects",
                ),
                prop(scene, "objects"),
              ],
            )
            |> ignore
            let failures : V = sequence([])
            let stable : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                journal_path,
              ])
            })
            for
              material_id in entries(
                sequence([
                  v(""),
                  v("bad label"),
                  v("../bad"),
                  v("-bad"),
                  v("a/b"),
                  v("a\nb"),
                  v("é"),
                  call(v("a"), "repeat", [v(129)]),
                ]),
              ) {
              let response : V = wait(() => {
                call_value(
                  workspace,
                  v("POST"),
                  v("/api/run"),
                  obj([
                    ("mode", v("execute")),
                    (
                      "request",
                      invoke(request, [
                        obj([
                          ("method", v("scene.assign-material")),
                          (
                            "params",
                            obj([
                              ("objectId", v("primary-mass")),
                              ("materialId", material_id),
                            ]),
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
                  [prop(response, "status"), v(400)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(failures, "push", [call(response, "json", [])])
              })
              |> ignore
            }
            for mode in entries(sequence([v("validate"), v("execute")])) {
              let response : V = wait(() => {
                call_value(
                  workspace,
                  v("POST"),
                  v("/api/run"),
                  obj([
                    ("mode", mode),
                    (
                      "request",
                      invoke(request, [
                        obj([
                          ("method", v("scene.assign-material")),
                          (
                            "params",
                            obj([
                              ("objectId", v("missing")),
                              ("materialId", v("blue")),
                            ]),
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
                  [prop(response, "status"), v(400)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(call(response, "json", []), "code"),
                    v("unknown-material-object"),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(failures, "push", [call(response, "json", [])])
              })
              |> ignore
            }
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    journal_path,
                  ])
                }),
                stable,
                v("invalid assignments leave journal bytes unchanged"),
              ],
            )
            |> ignore
            wait(() => invoke(execute, [create.val, v("model-b")])) |> ignore
            wait(() => {
              invoke(execute, [
                merge([
                  obj([]),
                  box.val,
                  obj([
                    (
                      "params",
                      merge([
                        obj([]),
                        prop(box.val, "params"),
                        obj([("objectId", v("foreign-only"))]),
                      ]),
                    ),
                  ]),
                ]),
                v("model-b"),
              ])
            })
            |> ignore
            let global_scene : V = wait(() => {
              ok(sequence([workspace, v("GET"), invoke(scene_url.val, [])]))
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [prop(global_scene, "objects"), prop(scene, "objects")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(global_scene, "workspace_parent_digest"), parent],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [
                  prop(global_scene, "workspace_parent_digest"),
                  prop(scene, "workspace_parent_digest"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(global_scene, "source_digest"),
                  prop(scene, "source_digest"),
                ],
              )
            })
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
                    invoke(request, [
                      lookup(assignments.val, v(0)),
                      v("model-a"),
                      obj([
                        (
                          "expected_parent_digest",
                          prop(scene, "workspace_parent_digest"),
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
            @host.checked(() => {
              call(failures, "push", [call(stale, "json", [])])
            })
            |> ignore
            let foreign : V = wait(() => {
              call_value(
                workspace,
                v("POST"),
                v("/api/run"),
                obj([
                  ("mode", v("execute")),
                  (
                    "request",
                    invoke(request, [
                      obj([
                        ("method", v("scene.assign-material")),
                        (
                          "params",
                          obj([
                            ("objectId", v("foreign-only")),
                            ("materialId", v("blue")),
                          ]),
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
                [prop(foreign, "status"), v(400)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(foreign, "json", []), "code"),
                  v("unknown-material-object"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(failures, "push", [call(foreign, "json", [])])
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  wait(() => {
                    ok(
                      sequence([workspace, v("GET"), invoke(scene_url.val, [])]),
                    )
                  }),
                  "objects",
                ),
                prop(scene, "objects"),
              ],
            )
            |> ignore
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
                          ".moonsuite/products/moonmold/projects/material-project/model-a/representations/material.json",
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
            for file in entries(prop(bundle, "file_contents")) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(file, "sha256"),
                    v(
                      "sha256:" +
                      string(
                        call(
                          call(
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_1"),
                                "createHash",
                              ),
                              [v("sha256")],
                            ),
                            "update",
                            [prop(file, "text")],
                          ),
                          "digest",
                          [v("hex")],
                        ),
                      ),
                    ),
                  ],
                )
              })
              |> ignore
            }
            let source : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [
                prop(
                  call(prop(bundle, "file_contents"), "find", [
                    v(fn(file : V) -> V {
                      return v(
                        same(prop(file, "name"), v("editable-source.json")),
                      )
                    }),
                  ]),
                  "text",
                ),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [prop(prop(source, "model"), "objects"), prop(scene, "objects")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(prop(source, "operations"), "filter", [
                    v(fn(operation : V) -> V {
                      return v(
                        same(
                          prop(operation, "method"),
                          v("scene.assign-material"),
                        ),
                      )
                    }),
                  ]),
                  assignments.val,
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
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "reconstructModel",
                      ),
                      [prop(source, "operations")],
                    ),
                    "objects",
                  ),
                  prop(scene, "objects"),
                ],
              )
            })
            |> ignore
            wait(() => invoke(execute, [box.val])) |> ignore
            wait(() => invoke(execute, [cylinder.val])) |> ignore
            let replacement : V = wait(() => {
              ok(sequence([workspace, v("GET"), invoke(scene_url.val, [])]))
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(prop(replacement, "objects"), "map", [
                    v(fn(object_value : V) -> V {
                      return prop(object_value, "material_id")
                    }),
                  ]),
                  sequence([absent, absent]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(prop(replacement, "objects"), "map", [
                    v(fn(object_value : V) -> V {
                      return prop(object_value, "translation_mm")
                    }),
                  ]),
                  sequence([
                    obj([("x", v(0)), ("y", v(0)), ("z", v(0))]),
                    obj([("x", v(0)), ("y", v(0)), ("z", v(0))]),
                  ]),
                ],
              )
            })
            |> ignore
            let frozen_bundle : V = wait(() => {
              ok(
                sequence([workspace, v("GET"), prop(delivery, "download_url")]),
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  frozen_bundle,
                  bundle,
                  v(
                    "later replacements cannot rewrite the frozen assigned delivery",
                  ),
                ],
              )
            })
            |> ignore
            if truthy(
                prop(
                  prop(global_value("process"), "env"),
                  "MOONMOLD_MATERIAL_EVIDENCE_DIR",
                ),
              ) {
              let destination : V = prop(
                prop(global_value("process"), "env"),
                "MOONMOLD_MATERIAL_EVIDENCE_DIR",
              )
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
                  destination,
                  obj([("recursive", v(true))]),
                ])
              })
              |> ignore
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                  call(
                    prop(prop(api_bindings, "dependency_4"), "default"),
                    "join",
                    [destination, v("snapshots.json")],
                  ),
                  v(
                    string(
                      call(global_value("JSON"), "stringify", [
                        obj([
                          ("before", before),
                          ("scene", scene),
                          ("globalScene", global_scene),
                          ("recovery", recovery),
                          ("replacement", replacement),
                          ("assignments", assignments.val),
                          ("failures", failures),
                          ("source", source),
                          ("delivery", delivery),
                          ("runs", runs),
                        ]),
                        absent,
                        v(2),
                      ]),
                    ) +
                    "\n",
                  ),
                ])
              })
              |> ignore
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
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
                ])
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
    obj([])
  })
}
