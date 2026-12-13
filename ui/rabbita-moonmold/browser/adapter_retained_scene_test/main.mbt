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
  spread,
  default_value,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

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
let scene_url : Ref[V] = Ref(undef())

///|
let box : Ref[V] = Ref(undef())

///|
let cylinder : Ref[V] = Ref(undef())

///|
let create : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  scene_url.val = v(fn(arg_0 : V, arg_1 : V) -> V {
    let project : V = default_value(arg_0, () => v("project-a"))
    let model : V = default_value(arg_1, () => v("model-a"))
    return v(
      "/api/scene/retained?project_id=" +
      string(project) +
      "&model_id=" +
      string(model),
    )
  })
  box.val = v(fn(arg_0 : V) -> V {
    let id : V = default_value(arg_0, () => v("shared"))
    return obj([
      ("method", v("scene.create-box")),
      (
        "params",
        obj([
          ("objectId", id),
          ("widthMm", v(10)),
          ("depthMm", v(20)),
          ("heightMm", v(30)),
        ]),
      ),
    ])
  })
  cylinder.val = v(fn(arg_0 : V) -> V {
    let id : V = default_value(arg_0, () => v("round"))
    return obj([
      ("method", v("scene.create-cylinder")),
      (
        "params",
        obj([
          ("objectId", id),
          ("radiusMm", v(5)),
          ("heightMm", v(25)),
          ("sides", v(9)),
        ]),
      ),
    ])
  })
  create.val = obj([
    ("method", v("scene.create-model")),
    (
      "params",
      obj([
        ("name", v("retained-model")),
        ("units", v("cm")),
        ("coordinateFrame", v("z-up-right-handed")),
      ]),
    ),
  ])
  invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
    v(
      "retained inventory verifies global lineage but filters geometry across interleaved models and projects",
    ),
    obj([("timeout", v(180000))]),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "tmpdir",
                [],
              ),
              v("moonmold-retained-"),
            ]),
          ])
        })
        @host.checked(() => {
          call(t, "after", [
            v(fn() -> V {
              return invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
                workspace,
                obj([("recursive", v(true)), ("force", v(true))]),
              ])
            }),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              ok(sequence([workspace, v("GET"), invoke(scene_url.val, [])]))
            }),
            "status",
          ),
          v("empty"),
        ])
        |> ignore
        let mut parent : V = v("mm1-empty-scene")
        let mut serial : V = v(0)
        let execute : V = v(fn(
          operation : V,
          arg_1 : V,
          arg_2 : V,
          arg_3 : V,
        ) -> V {
          promise(() => {
            let project : V = default_value(arg_1, () => v("project-a"))
            let model : V = default_value(arg_2, () => v("model-a"))
            let extra : V = default_value(arg_3, () => obj([]))
            @host.checked(() => {
              serial = combine(serial, v(1))
              serial
            })
            |> ignore
            let request : V = merge([
              obj([
                ("contract_id", v("moonmold.spatial-operation-request.v1")),
                ("request_id", v("retained-" + string(serial))),
                ("idempotency_key", v("retained-" + string(serial))),
                ("project_id", project),
                ("model_id", model),
                ("expected_parent_digest", parent),
                ("authority", v("WorkspaceMutation")),
                ("intent", v("Retained-scene regression fixture")),
                ("reference_artifacts", sequence([])),
                ("constraints", sequence([v("No physical authority")])),
                ("backend_preference", v("mock-reference")),
                ("operation", operation),
              ]),
              extra,
              obj([]),
            ])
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
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            prop(
              wait(() => {
                ok(sequence([workspace, v("GET"), invoke(scene_url.val, [])]))
              }),
              "objects",
            ),
            "length",
          ),
          v(0),
        ])
        |> ignore
        let declared : V = wait(() => invoke(execute, [invoke(box.val, [])]))
        wait(() => invoke(execute, [invoke(cylinder.val, [])])) |> ignore
        wait(() => {
          invoke(execute, [
            obj([
              ("method", v("scene.set-transform")),
              (
                "params",
                obj([
                  ("objectId", v("shared")),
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
              ("method", v("scene.assign-material")),
              (
                "params",
                obj([("objectId", v("shared")), ("materialId", v("blue-steel"))]),
              ),
            ]),
          ])
        })
        |> ignore
        wait(() => invoke(execute, [create.val, v("project-a"), v("model-b")]))
        |> ignore
        wait(() => {
          invoke(execute, [
            invoke(cylinder.val, [v("shared")]),
            v("project-a"),
            v("model-b"),
          ])
        })
        |> ignore
        wait(() => invoke(execute, [create.val, v("project-b"), v("model-a")]))
        |> ignore
        let last : V = wait(() => {
          invoke(execute, [
            invoke(box.val, [v("foreign-only")]),
            v("project-b"),
            v("model-a"),
          ])
        })
        let before_bytes : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              workspace,
              v(".moonsuite/products/moonmold/runtime/semantic-journal.json"),
            ]),
          ])
        })
        let scene : V = wait(() => {
          ok(sequence([workspace, v("GET"), invoke(scene_url.val, [])]))
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(scene, "objects"), "map", [
                v(fn(o : V) -> V { return prop(o, "object_id") }),
              ]),
              sequence([v("round"), v("shared")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(scene, "objects"), v(1)), "kind"),
            v("box"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(scene, "objects"), v(1)), "translation_mm"),
              obj([("x", v(-12.0)), ("y", v(22)), ("z", v(33))]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(scene, "objects"), v(1)), "material_id"),
            v("blue-steel"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(scene, "workspace_parent_digest"),
            prop(prop(last, "receipt"), "after_digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(scene, "workspace_parent_digest"),
              prop(scene, "source_digest"),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(scene, "model"), "units"),
            v("cm"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(scene, "dimension_units"),
            v("mm"),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            lookup(
              prop(
                wait(() => {
                  ok(
                    sequence([
                      workspace,
                      v("GET"),
                      invoke(scene_url.val, [v("project-a"), v("model-b")]),
                    ]),
                  )
                }),
                "objects",
              ),
              v(0),
            ),
            "kind",
          ),
          v("cylinder"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            lookup(
              prop(
                wait(() => {
                  ok(
                    sequence([
                      workspace,
                      v("GET"),
                      invoke(scene_url.val, [v("project-b"), v("model-a")]),
                    ]),
                  )
                }),
                "objects",
              ),
              v(0),
            ),
            "object_id",
          ),
          v("foreign-only"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [
                  workspace,
                  v(
                    ".moonsuite/products/moonmold/runtime/semantic-journal.json",
                  ),
                ],
              ),
            ])
          }),
          before_bytes,
          v("GET does not mutate retained state"),
        ])
        |> ignore
        let svg : V = @host.checked(() => {
          call(
            call(global_value("Buffer"), "from", [
              lookup(
                call(prop(scene, "preview_data_url"), "split", [v(",")]),
                v(1),
              ),
              v("base64"),
            ]),
            "toString",
            [],
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            svg,
            make(global_value("RegExp"), [
              v("FIXTURE ONLY · NOT BLENDER · NO PHYSICAL AUTHORITY"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "doesNotMatch",
            [
              svg,
              make(global_value("RegExp"), [
                v("foreign-only|NaN|Infinity|<script"),
                v(""),
              ]),
            ],
          )
        })
        |> ignore
        let replay : V = wait(() => {
          invoke(execute, [
            invoke(box.val, []),
            v("project-a"),
            v("model-a"),
            obj([
              (
                "idempotency_key",
                prop(prop(declared, "request"), "idempotency_key"),
              ),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(replay, "receipt"), "outcome"),
            v("idempotent-no-op"),
          ])
        })
        |> ignore
        let replayed : V = wait(() => {
          ok(sequence([workspace, v("GET"), invoke(scene_url.val, [])]))
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(replayed, "objects"), prop(scene, "objects")],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(replayed, "workspace_parent_digest"),
            parent,
          ])
        })
        |> ignore
        let recovered_replay : V = wait(() => {
          ok(sequence([workspace, v("GET"), v("/api/recovery/latest")]))
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(recovered_replay, "attempt_id"),
            prop(prop(replay, "flow_request"), "attempt_id"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(recovered_replay, "run"), "receipt"), "outcome"),
            v("idempotent-no-op"),
          ])
        })
        |> ignore
        let replaced : V = wait(() => {
          invoke(execute, [invoke(cylinder.val, [v("shared")])])
        })
        let replacement : V = wait(() => {
          ok(sequence([workspace, v("GET"), invoke(scene_url.val, [])]))
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(replacement, "objects"), v(1)), "kind"),
            v("cylinder"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(replacement, "objects"), v(1)), "translation_mm"),
              obj([("x", v(0)), ("y", v(0)), ("z", v(0))]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(replacement, "objects"), v(1)), "material_id"),
            absent,
          ])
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
                merge([
                  obj([]),
                  prop(replaced, "request"),
                  obj([
                    ("request_id", v("stale-selection")),
                    ("idempotency_key", v("stale-selection")),
                    (
                      "expected_parent_digest",
                      prop(scene, "workspace_parent_digest"),
                    ),
                    (
                      "operation",
                      obj([
                        ("method", v("scene.set-transform")),
                        (
                          "params",
                          obj([
                            ("objectId", v("shared")),
                            ("xMm", v(99)),
                            ("yMm", v(0)),
                            ("zMm", v(0)),
                          ]),
                        ),
                      ]),
                    ),
                  ]),
                ]),
              ),
            ]),
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(stale, "status"),
            v(400),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          prop(
            wait(() => {
              ok(sequence([workspace, v("GET"), invoke(scene_url.val, [])]))
            }),
            "objects",
          ),
          prop(replacement, "objects"),
        ])
        |> ignore
        wait(() => invoke(execute, [create.val])) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          prop(
            wait(() => {
              ok(sequence([workspace, v("GET"), invoke(scene_url.val, [])]))
            }),
            "objects",
          ),
          sequence([]),
          v("Create model resets only the selected model inventory"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            lookup(
              prop(
                wait(() => {
                  ok(
                    sequence([
                      workspace,
                      v("GET"),
                      invoke(scene_url.val, [v("project-b"), v("model-a")]),
                    ]),
                  )
                }),
                "objects",
              ),
              v(0),
            ),
            "object_id",
          ),
          v("foreign-only"),
        ])
        |> ignore
        wait(() => invoke(execute, [invoke(cylinder.val, [v("shared")])]))
        |> ignore
        wait(() => invoke(execute, [invoke(cylinder.val, [v("round")])]))
        |> ignore
        wait(() => {
          invoke(execute, [
            obj([
              ("method", v("scene.boolean-subtract")),
              (
                "params",
                obj([("targetId", v("shared")), ("cutterId", v("round"))]),
              ),
            ]),
          ])
        })
        |> ignore
        let unsupported : V = wait(() => {
          ok(sequence([workspace, v("GET"), invoke(scene_url.val, [])]))
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(unsupported, "status"),
            v("unsupported"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(unsupported, "objects"), sequence([])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(unsupported, "preview_data_url"),
            absent,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(unsupported, "message"),
            make(global_value("RegExp"), [
              v("unsupported-delivery-operation"),
              v(""),
            ]),
          ])
        })
        |> ignore
        if truthy(
            prop(
              prop(global_value("process"), "env"),
              "MOONMOLD_RETAINED_EVIDENCE_DIR",
            ),
          ) {
          let destination : V = prop(
            prop(global_value("process"), "env"),
            "MOONMOLD_RETAINED_EVIDENCE_DIR",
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
                      ("scene", scene),
                      ("replayed", replayed),
                      ("recoveredReplay", recovered_replay),
                      ("replacement", replacement),
                      ("unsupported", unsupported),
                      ("stale", call(stale, "json", [])),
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
        let replay_root : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
            workspace,
            v(
              ".moonsuite/products/moonmold/adapter-attempts/" +
              string(prop(prop(replay, "flow_request"), "attempt_id")),
            ),
          ])
        })
        let replay_bytes : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              replay_root,
              v("operation-receipt.json"),
            ]),
          ])
        })
        let result_bytes : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              replay_root,
              v("adapter-result.json"),
            ]),
          ])
        })
        let forged_receipt : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [replay_bytes])
        })
        @host.checked(() => put(forged_receipt, "before_digest", parent))
        |> ignore
        @host.checked(() => put(forged_receipt, "after_digest", parent))
        |> ignore
        let forged_bytes : V = @host.checked(() => {
          call(global_value("JSON"), "stringify", [forged_receipt])
        })
        let forged_result : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [result_bytes])
        })
        @host.checked(() => {
          put(
            forged_result,
            "output_digest",
            v(
              "sha256:" +
              string(
                call(
                  call(
                    invoke(
                      prop(prop(api_bindings, "dependency_1"), "createHash"),
                      [v("sha256")],
                    ),
                    "update",
                    [forged_bytes],
                  ),
                  "digest",
                  [v("hex")],
                ),
              ),
            ),
          )
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              replay_root,
              v("operation-receipt.json"),
            ]),
            forged_bytes,
          ])
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              replay_root,
              v("adapter-result.json"),
            ]),
            call(global_value("JSON"), "stringify", [forged_result]),
          ])
        })
        |> ignore
        let forged : V = wait(() => {
          call_value(workspace, v("GET"), invoke(scene_url.val, []), undef())
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(forged, "status"),
            v(400),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(forged, "json", []), "message"),
            make(global_value("RegExp"), [
              v("replay digest is not bound"),
              v(""),
            ]),
          ])
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              replay_root,
              v("operation-receipt.json"),
            ]),
            replay_bytes,
          ])
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              replay_root,
              v("adapter-result.json"),
            ]),
            result_bytes,
          ])
        })
        |> ignore
        let receipt_path : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
            workspace,
            v(
              ".moonsuite/products/moonmold/adapter-attempts/" +
              string(prop(prop(last, "flow_request"), "attempt_id")) +
              "/operation-receipt.json",
            ),
          ])
        })
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            receipt_path,
            v("{}\n"),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              call_value(
                workspace,
                v("GET"),
                invoke(scene_url.val, []),
                undef(),
              )
            }),
            "status",
          ),
          v(400),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
    v("retained projection bounds and concurrent changes fail closed"),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "tmpdir",
                [],
              ),
              v("moonmold-retained-bounds-"),
            ]),
          ])
        })
        @host.checked(() => {
          call(t, "after", [
            v(fn() -> V {
              return invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
                workspace,
                obj([("recursive", v(true)), ("force", v(true))]),
              ])
            }),
          ])
        })
        |> ignore
        let file : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
            workspace,
            v(".moonsuite/products/moonmold/runtime/semantic-journal.json"),
          ])
        })
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
            call(
              prop(prop(api_bindings, "dependency_4"), "default"),
              "dirname",
              [file],
            ),
            obj([("recursive", v(true))]),
          ])
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            file,
            call(v(" "), "repeat", [
              combine(
                prop(
                  prop(prop(api_bindings, "dependency_8"), "RETAINED_LIMITS"),
                  "journal_bytes",
                ),
                v(1),
              ),
            ]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_8"), "retainedScene"), [
              workspace,
              v("p"),
              v("m"),
              v(fn() -> V { return absent }),
            ]),
            obj([("code", v("retained-scene-limit"))]),
          ])
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            file,
            call(global_value("JSON"), "stringify", [
              call(
                invoke(global_value("Array"), [
                  combine(
                    prop(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "RETAINED_LIMITS",
                      ),
                      "journal_entries",
                    ),
                    v(1),
                  ),
                ]),
                "fill",
                [obj([])],
              ),
            ]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_8"), "retainedScene"), [
              workspace,
              v("p"),
              v("m"),
              v(fn() -> V { return absent }),
            ]),
            obj([("code", v("retained-scene-limit"))]),
          ])
        })
        |> ignore
        let entry : V = obj([
          (
            "spatial_request",
            obj([
              ("project_id", v("p")),
              ("model_id", v("m")),
              ("operation", create.val),
            ]),
          ),
          (
            "flow_request",
            obj([
              ("attempt_id", v("test")),
              ("operation", v("spatial.operation.execute")),
            ]),
          ),
        ])
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            file,
            call(global_value("JSON"), "stringify", [sequence([entry])]),
          ])
        })
        |> ignore
        ({
          let pending_item = call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "rejects",
            [
              invoke(
                prop(prop(api_bindings, "dependency_8"), "retainedScene"),
                [
                  workspace,
                  v("p"),
                  v("m"),
                  v(fn() -> V {
                    promise(() => {
                      wait(() => {
                        invoke(
                          prop(prop(api_bindings, "dependency_2"), "writeFile"),
                          [file, v("[]")],
                        )
                      })
                      |> ignore
                      return obj([
                        ("request", prop(entry, "spatial_request")),
                        ("flow_request", prop(entry, "flow_request")),
                        ("result", obj([("status", v("succeeded"))])),
                        (
                          "receipt",
                          obj([
                            ("outcome", v("applied")),
                            ("before_digest", v("mm1-empty-scene")),
                            ("after_digest", v("mm1-next")),
                            ("physical_authority", v(false)),
                            (
                              "backend_qualification",
                              obj([
                                (
                                  "selected_backend",
                                  v("deterministic-mock-reference"),
                                ),
                                ("blender_evidence", v(false)),
                              ]),
                            ),
                          ]),
                        ),
                      ])
                    })
                  }),
                ],
              ),
              obj([("code", v("retained-scene-changed"))]),
            ],
          )
          wait(() => pending_item)
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              call_value(
                workspace,
                v("GET"),
                v("/api/scene/retained?project_id=../bad&model_id=m"),
                undef(),
              )
            }),
            "status",
          ),
          v(400),
        ])
        |> ignore
        let entries_value : V = @host.checked(() => {
          call(
            sequence(
              spread([
                sequence([create.val]),
                v(
                  call(global_value("Array"), "from", [
                    call(global_value("Array"), "from", [
                      obj([("length", v(101))]),
                      v(fn(__value : V, index : V) -> V {
                        return invoke(box.val, [v("object-" + string(index))])
                      }),
                    ]),
                  ]),
                ),
              ]).cast(),
            ),
            "map",
            [
              v(fn(operation : V, index : V) -> V {
                return obj([
                  (
                    "spatial_request",
                    obj([
                      ("project_id", v("p")),
                      ("model_id", v("m")),
                      ("operation", operation),
                    ]),
                  ),
                  (
                    "flow_request",
                    obj([
                      ("attempt_id", v("bound-" + string(index))),
                      ("operation", v("spatial.operation.execute")),
                    ]),
                  ),
                ])
              }),
            ],
          )
        })
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            file,
            call(global_value("JSON"), "stringify", [entries_value]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_8"), "retainedScene"), [
              workspace,
              v("p"),
              v("m"),
              v(fn(id : V) -> V {
                promise(() => {
                  let index : V = @host.checked(() => {
                    invoke(global_value("Number"), [call(id, "slice", [v(6)])])
                  })
                  return obj([
                    (
                      "request",
                      prop(lookup(entries_value, index), "spatial_request"),
                    ),
                    (
                      "flow_request",
                      prop(lookup(entries_value, index), "flow_request"),
                    ),
                    ("result", obj([("status", v("succeeded"))])),
                    (
                      "receipt",
                      obj([
                        ("outcome", v("applied")),
                        (
                          "before_digest",
                          if truthy(v(same(index, v(0)))) {
                            v("mm1-empty-scene")
                          } else {
                            v("mm1-" + string(v(number(index) - 1.0)))
                          },
                        ),
                        ("after_digest", v("mm1-" + string(index))),
                        ("physical_authority", v(false)),
                        (
                          "backend_qualification",
                          obj([
                            (
                              "selected_backend",
                              v("deterministic-mock-reference"),
                            ),
                            ("blender_evidence", v(false)),
                          ]),
                        ),
                      ]),
                    ),
                  ])
                })
              }),
            ]),
            obj([("code", v("retained-scene-limit"))]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
