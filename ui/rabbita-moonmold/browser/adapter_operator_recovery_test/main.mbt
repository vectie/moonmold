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
  same,
  obj,
  merge,
  sequence,
  entries,
  spread,
  then_value,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let sha256 : Ref[V] = Ref(undef())

///|
fn call_value(workspace : V, method_value : V, url : V, body : V) -> V {
  promise(() => {
    let server : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "createOperatorServer"), [
        obj([("workspaceRoot", workspace)]),
      ])
    })
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(server, "listening"),
        v(false),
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
    let mut payload : V = undef()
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
          v(fn(bytes : V) -> V {
            ({
              payload = call(global_value("JSON"), "parse", [bytes])
              payload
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
        prop(server, "listening"),
        v(false),
      ])
    })
    |> ignore
    return obj([("status", status), ("body", payload)])
  })
}

///|
fn successful_call(args : V) -> V {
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
        call(global_value("JSON"), "stringify", [prop(response, "body")]),
      ])
    })
    |> ignore
    return prop(response, "body")
  })
}

///|
fn workspace_for(t : V, source : V) -> V {
  promise(() => {
    let workspace : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
          call(prop(prop(api_bindings, "dependency_3"), "default"), "tmpdir", []),
          v("moonmold-recovery-"),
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
    if truthy(source) {
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "cp"), [
          source,
          workspace,
          obj([("recursive", v(true))]),
        ])
      })
      |> ignore
    }
    return workspace
  })
}

///|
fn spatial_request() -> V {
  return obj([
    ("contract_id", v("moonmold.spatial-operation-request.v1")),
    ("request_id", v("spatial-request-1")),
    ("idempotency_key", v("spatial-operation-1")),
    ("project_id", v("recovery-project")),
    ("model_id", v("recovery-model")),
    ("expected_parent_digest", v("mm1-empty-scene")),
    ("authority", v("WorkspaceMutation")),
    ("intent", v("Inspect exact fixture-reference recovery evidence.")),
    ("reference_artifacts", sequence([])),
    ("constraints", sequence([v("No physical authority")])),
    ("backend_preference", v("mock-reference")),
    (
      "operation",
      obj([
        ("method", v("scene.create-model")),
        (
          "params",
          obj([
            ("name", v("recovery-model")),
            ("units", v("mm")),
            ("coordinateFrame", v("z-up-right-handed")),
          ]),
        ),
      ]),
    ),
  ])
}

///|
fn refs(run : V) -> V {
  let root : V = v(
    ".moonsuite/products/moonmold/adapter-attempts/" +
    string(prop(prop(run, "flow_request"), "attempt_id")),
  )
  return obj([
    ("input", lookup(prop(prop(run, "flow_request"), "input_artifacts"), v(0))),
    ("flow", prop(run, "flow_request_ref")),
    ("attempt", v(string(root) + "/attempt.json")),
    ("spatial", v(string(root) + "/input.json")),
    ("receipt", v(string(root) + "/operation-receipt.json")),
    ("result", v(string(root) + "/adapter-result.json")),
  ])
}

///|
fn read_json(workspace : V, reference : V) -> V {
  promise(() => {
    return call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
            workspace, reference,
          ]),
          v("utf8"),
        ])
      }),
    ])
  })
}

///|
fn write_json(workspace : V, reference : V, value : V) -> V {
  promise(() => {
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
        call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
          workspace, reference,
        ]),
        v(
          string(call(global_value("JSON"), "stringify", [value, absent, v(2)])) +
          "\n",
        ),
      ])
    })
    |> ignore
    undef()
  })
}

///|
fn mutate_json(workspace : V, reference : V, mutate : V) -> V {
  promise(() => {
    let value : V = wait(() => read_json(workspace, reference))
    @host.checked(() => invoke(mutate, [value])) |> ignore
    wait(() => write_json(workspace, reference, value)) |> ignore
    undef()
  })
}

///|
fn rebind_flow_input(workspace : V, references : V) -> V {
  promise(() => {
    let bytes : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
          workspace,
          prop(references, "input"),
        ]),
      ])
    })
    wait(() => {
      mutate_json(
        workspace,
        prop(references, "flow"),
        v(fn(flow : V) -> V {
          put(
            flow,
            "input_digest",
            invoke(sha256.val, [
              v(
                string(prop(references, "input")) +
                "|" +
                string(invoke(sha256.val, [bytes])),
              ),
            ]),
          )
          |> ignore
          undef()
        }),
      )
    })
    |> ignore
    undef()
  })
}

///|
fn mutate_receipt(workspace : V, references : V, mutate : V) -> V {
  promise(() => {
    wait(() => mutate_json(workspace, prop(references, "receipt"), mutate))
    |> ignore
    let bytes : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
          workspace,
          prop(references, "receipt"),
        ]),
      ])
    })
    wait(() => {
      mutate_json(
        workspace,
        prop(references, "result"),
        v(fn(result_value : V) -> V {
          put(result_value, "output_digest", invoke(sha256.val, [bytes]))
          |> ignore
          undef()
        }),
      )
    })
    |> ignore
    undef()
  })
}

///|
fn rejected_recovery(workspace : V, message : V) -> V {
  promise(() => {
    let response : V = wait(() => {
      call_value(workspace, v("GET"), v("/api/recovery/latest"), undef())
    })
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(response, "status"),
        v(400),
        call(global_value("JSON"), "stringify", [prop(response, "body")]),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(prop(response, "body"), "code"),
        v("recovery-integrity"),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
        prop(prop(response, "body"), "message"),
        message,
      ])
    })
    |> ignore
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  sha256.val = v(fn(bytes : V) -> V {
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
  invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
    v("operator adapter commands use fixed stripped single-worker builds"),
    v(fn() -> V {
      for command in entries(sequence([v("invoke"), v("reconcile-report")])) {
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          invoke(
            prop(prop(api_bindings, "dependency_7"), "adapterCommandArgs"),
            [
              command,
              v("/tmp/model workspace"),
              v("/tmp/model workspace/request.json"),
            ],
          ),
          sequence([
            v("run"),
            v("--strip"),
            v("-j1"),
            v("cmd/moonflow_adapter"),
            v("--"),
            command,
            v("/tmp/model workspace"),
            v("/tmp/model workspace/request.json"),
          ]),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_7"), "adapterCommandArgs"),
            [v("unbounded-command"), v("/tmp/model"), v("request.json")],
          )
        }),
        obj([("code", v("invalid-operation"))]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
    v("a later model change keeps older siblings separate from its new export"),
    obj([("timeout", v(120000))]),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace : V = wait(() => workspace_for(t, undef()))
        let request : V = @host.checked(() => spatial_request())
        let created : V = wait(() => {
          successful_call(
            sequence([
              workspace,
              v("POST"),
              v("/api/run"),
              obj([("mode", v("execute")), ("request", request)]),
            ]),
          )
        })
        let output_root : V = v(
          ".moonsuite/products/moonmold/projects/recovery-project/recovery-model/representations",
        )
        let first_request : V = merge([
          obj([]),
          request,
          obj([
            ("request_id", v("spatial-request-2")),
            ("idempotency_key", v("spatial-operation-2")),
            (
              "expected_parent_digest",
              prop(prop(created, "receipt"), "after_digest"),
            ),
            (
              "operation",
              obj([
                ("method", v("representation.export")),
                (
                  "params",
                  obj([
                    ("representation", v("editable-source")),
                    (
                      "outputPath",
                      v(string(output_root) + "/editable-source-2.json"),
                    ),
                  ]),
                ),
              ]),
            ),
          ]),
        ])
        let first : V = wait(() => {
          successful_call(
            sequence([
              workspace,
              v("POST"),
              v("/api/run"),
              obj([("mode", v("execute")), ("request", first_request)]),
            ]),
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(first, "representations"), "length"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(first, "receipt"), "artifacts"),
              sequence([
                prop(
                  prop(prop(first_request, "operation"), "params"),
                  "outputPath",
                ),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(first, "representations"), v(0)), "parent_digest"),
            prop(prop(first, "receipt"), "after_digest"),
          ])
        })
        |> ignore
        let changed : V = wait(() => {
          successful_call(
            sequence([
              workspace,
              v("POST"),
              v("/api/run"),
              obj([
                ("mode", v("execute")),
                (
                  "request",
                  merge([
                    obj([]),
                    request,
                    obj([
                      ("request_id", v("spatial-request-3")),
                      ("idempotency_key", v("spatial-operation-3")),
                      (
                        "expected_parent_digest",
                        prop(prop(first, "receipt"), "after_digest"),
                      ),
                      (
                        "operation",
                        obj([
                          ("method", v("scene.create-box")),
                          (
                            "params",
                            obj([
                              ("objectId", v("primary-mass")),
                              ("widthMm", v(1200)),
                              ("depthMm", v(800)),
                              ("heightMm", v(600)),
                            ]),
                          ),
                        ]),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ]),
          )
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(prop(changed, "receipt"), "after_digest"),
              prop(prop(first, "receipt"), "after_digest"),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(prop(changed, "receipt"), "artifacts"), sequence([])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(changed, "representations"), "length"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(changed, "representations"), v(0)),
              "parent_digest",
            ),
            prop(prop(first, "receipt"), "after_digest"),
          ])
        })
        |> ignore
        let next_request : V = merge([
          obj([]),
          first_request,
          obj([
            ("request_id", v("spatial-request-4")),
            ("idempotency_key", v("spatial-operation-4")),
            (
              "expected_parent_digest",
              prop(prop(changed, "receipt"), "after_digest"),
            ),
            (
              "operation",
              obj([
                ("method", v("representation.export")),
                (
                  "params",
                  obj([
                    ("representation", v("editable-source")),
                    (
                      "outputPath",
                      v(string(output_root) + "/editable-source-4.json"),
                    ),
                  ]),
                ),
              ]),
            ),
          ]),
        ])
        let next : V = wait(() => {
          successful_call(
            sequence([
              workspace,
              v("POST"),
              v("/api/run"),
              obj([("mode", v("execute")), ("request", next_request)]),
            ]),
          )
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(next, "receipt"), "artifacts"),
              sequence([
                prop(
                  prop(prop(next_request, "operation"), "params"),
                  "outputPath",
                ),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(prop(next, "result"), "output_artifacts"), "includes", [
              prop(
                prop(prop(next_request, "operation"), "params"),
                "outputPath",
              ),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(next, "representations"), "length"),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(next, "representations"), "some", [
              v(fn(artifact : V) -> V {
                return then_value(
                  then_value(
                    v(
                      same(
                        prop(artifact, "parent_digest"),
                        prop(prop(next, "receipt"), "after_digest"),
                      ),
                    ),
                    () => {
                      v(
                        same(
                          prop(artifact, "representation"),
                          v("editable-source"),
                        ),
                      )
                    },
                  ),
                  () => v(same(prop(artifact, "physical_authority"), v(false))),
                )
              }),
            ]),
          ])
        })
        |> ignore
        let recovered : V = wait(() => {
          successful_call(
            sequence([workspace, v("GET"), v("/api/recovery/latest")]),
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(recovered, "attempt_id"),
            prop(prop(next, "flow_request"), "attempt_id"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(prop(recovered, "run"), "receipt"), prop(next, "receipt")],
          )
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
    v(
      "actual validation recovery binds exact input bytes and all receipt subjects",
    ),
    obj([("timeout", v(120000))]),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace : V = wait(() => workspace_for(t, undef()))
        let request : V = @host.checked(() => spatial_request())
        let run : V = wait(() => {
          successful_call(
            sequence([
              workspace,
              v("POST"),
              v("/api/run"),
              obj([("mode", v("validate")), ("request", request)]),
            ]),
          )
        })
        let references : V = @host.checked(() => refs(run))
        let input_bytes : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              workspace,
              prop(references, "input"),
            ]),
          ])
        })
        let expected_digest : V = @host.checked(() => {
          invoke(sha256.val, [input_bytes])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(run, "result"), "status"),
            v("succeeded"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(run, "receipt"), "operation_ref"),
            v("moonmold/spatial.operation.validate@0.2.0"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [expected_digest, prop(request, "expected_parent_digest")],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(run, "receipt"), "before_digest"),
            expected_digest,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(run, "receipt"), "after_digest"),
            expected_digest,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(prop(run, "receipt"), "validation_evidence"),
              "subject_digest",
            ),
            expected_digest,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(run, "receipt"), "validation_evidence"), "accepted"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(prop(run, "receipt"), "backend_qualification"),
              "evidence_class",
            ),
            v("fixture-reference-only"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(prop(run, "receipt"), "backend_qualification"),
              "blender_evidence",
            ),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(prop(run, "receipt"), "backend_qualification"),
              "production_qualified",
            ),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(run, "receipt"), "physical_authority"),
            v(false),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "rejects", [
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
            ]),
            obj([("code", v("ENOENT"))]),
          ])
        })
        |> ignore
        let recovery : V = wait(() => {
          successful_call(
            sequence([workspace, v("GET"), v("/api/recovery/latest")]),
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(recovery, "recovered"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(recovery, "attempt_id"),
            prop(prop(run, "flow_request"), "attempt_id"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(prop(recovery, "run"), "request"), request],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(prop(recovery, "run"), "receipt"), prop(run, "receipt")],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(prop(recovery, "run"), "result"), prop(run, "result")],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(prop(recovery, "run"), "reviews"), sequence([])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(recovery, "next_request_id"),
            v("spatial-request-2"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(recovery, "next_idempotency_key"),
            v("spatial-operation-2"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(recovery, "physical_authority"),
            v(false),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => {
            successful_call(
              sequence([workspace, v("GET"), v("/api/recovery/latest")]),
            )
          }),
          recovery,
        ])
        |> ignore
        ({
          let pending_item = call(t, "test", [
            v(
              "validation reconciliation returns the same receipt without replay",
            ),
            v(fn(t : V) -> V {
              promise(() => {
                let copy : V = wait(() => workspace_for(t, workspace))
                let reconciled : V = wait(() => {
                  successful_call(
                    sequence([
                      copy,
                      v("POST"),
                      v("/api/reconcile"),
                      obj([
                        ("flow_request", prop(run, "flow_request")),
                        ("request", request),
                      ]),
                    ]),
                  )
                })
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(prop(reconciled, "reconciliation"), "decision"),
                      v("recovered-succeeded"),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(prop(reconciled, "reconciliation"), "retry_allowed"),
                      v(false),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "deepEqual",
                    [prop(reconciled, "receipt"), prop(run, "receipt")],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "deepEqual",
                    [prop(reconciled, "result"), prop(run, "result")],
                  )
                })
                |> ignore
                undef()
              })
            }),
          ])
          wait(() => pending_item)
        })
        |> ignore
        ({
          let pending_item = call(t, "test", [
            v("named review stays bound to the exact validation receipt"),
            v(fn(t : V) -> V {
              promise(() => {
                let copy : V = wait(() => workspace_for(t, workspace))
                let review : V = wait(() => {
                  successful_call(
                    sequence([
                      copy,
                      v("POST"),
                      v("/api/review"),
                      obj([
                        (
                          "attempt_id",
                          prop(prop(run, "flow_request"), "attempt_id"),
                        ),
                        ("reviewer", v("Recovery Test Reviewer")),
                        ("decision", v("request-changes")),
                        (
                          "notes",
                          v("Fixture validation does not approve execution."),
                        ),
                      ]),
                    ]),
                  )
                })
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(prop(review, "review"), "receipt_digest"),
                      prop(prop(run, "result"), "output_digest"),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [prop(prop(review, "review"), "self_approved"), v(false)],
                  )
                })
                |> ignore
                let recovered : V = wait(() => {
                  successful_call(
                    sequence([copy, v("GET"), v("/api/recovery/latest")]),
                  )
                })
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "deepEqual",
                    [
                      prop(prop(recovered, "run"), "reviews"),
                      sequence([prop(review, "review")]),
                    ],
                  )
                })
                |> ignore
                wait(() => {
                  mutate_json(
                    copy,
                    prop(review, "reference"),
                    v(fn(value : V) -> V {
                      put(value, "receipt_digest", v("sha256:stale")) |> ignore
                      undef()
                    }),
                  )
                })
                |> ignore
                wait(() => {
                  rejected_recovery(
                    copy,
                    make(global_value("RegExp"), [
                      v("review record is not bound"),
                      v(""),
                    ]),
                  )
                })
                |> ignore
                undef()
              })
            }),
          ])
          wait(() => pending_item)
        })
        |> ignore
        ({
          let pending_item = call(t, "test", [
            v(
              "changed input bytes are rejected even when JSON and aggregate digest agree",
            ),
            v(fn(t : V) -> V {
              promise(() => {
                let copy : V = wait(() => workspace_for(t, workspace))
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_2"), "writeFile"),
                    [
                      call(
                        prop(prop(api_bindings, "dependency_4"), "default"),
                        "join",
                        [copy, prop(references, "input")],
                      ),
                      v(
                        " \n" +
                        string(call(input_bytes, "toString", [v("utf8")])),
                      ),
                    ],
                  )
                })
                |> ignore
                wait(() => rebind_flow_input(copy, references)) |> ignore
                wait(() => {
                  rejected_recovery(
                    copy,
                    make(global_value("RegExp"), [
                      v("operation receipt binding"),
                      v(""),
                    ]),
                  )
                })
                |> ignore
                undef()
              })
            }),
          ])
          wait(() => pending_item)
        })
        |> ignore
        ({
          let pending_item = call(t, "test", [
            v(
              "tampered spatial input and recomputed aggregate cannot reuse validation",
            ),
            v(fn(t : V) -> V {
              promise(() => {
                let copy : V = wait(() => workspace_for(t, workspace))
                let mutate : V = v(fn(value : V) -> V {
                  put(
                    prop(prop(value, "operation"), "params"),
                    "units",
                    v("cm"),
                  )
                  |> ignore
                  undef()
                })
                wait(() => mutate_json(copy, prop(references, "input"), mutate))
                |> ignore
                wait(() => {
                  mutate_json(copy, prop(references, "spatial"), mutate)
                })
                |> ignore
                wait(() => rebind_flow_input(copy, references)) |> ignore
                wait(() => {
                  rejected_recovery(
                    copy,
                    make(global_value("RegExp"), [
                      v("operation receipt binding"),
                      v(""),
                    ]),
                  )
                })
                |> ignore
                undef()
              })
            }),
          ])
          wait(() => pending_item)
        })
        |> ignore
        for
          field in entries(
            sequence([
              v("before_digest"),
              v("after_digest"),
              v("validation_evidence.subject_digest"),
              v("operation_ref"),
            ]),
          ) {
          ({
            let pending_item = call(t, "test", [
              v(
                "mismatched validation " +
                string(field) +
                " is rejected with a valid outer checksum",
              ),
              v(fn(t : V) -> V {
                promise(() => {
                  let copy : V = wait(() => workspace_for(t, workspace))
                  wait(() => {
                    mutate_receipt(
                      copy,
                      references,
                      v(fn(receipt : V) -> V {
                        if truthy(
                            v(
                              same(
                                field,
                                v("validation_evidence.subject_digest"),
                              ),
                            ),
                          ) {
                          put(
                            prop(receipt, "validation_evidence"),
                            "subject_digest",
                            prop(request, "expected_parent_digest"),
                          )
                          |> ignore
                        } else {
                          put(
                            receipt,
                            string(field),
                            if truthy(v(same(field, v("operation_ref")))) {
                              v("moonmold/spatial.operation.execute@0.2.0")
                            } else {
                              prop(request, "expected_parent_digest")
                            },
                          )
                          |> ignore
                        }
                        undef()
                      }),
                    )
                  })
                  |> ignore
                  wait(() => {
                    rejected_recovery(
                      copy,
                      make(global_value("RegExp"), [
                        v("operation receipt binding"),
                        v(""),
                      ]),
                    )
                  })
                  |> ignore
                  undef()
                })
              }),
            ])
            wait(() => pending_item)
          })
          |> ignore
        }
        for
          element_12730 in entries(
            sequence([
              sequence([
                v("aggregate input digest"),
                prop(references, "flow"),
                v(fn(value : V) -> V {
                  put(value, "input_digest", v("sha256:tampered")) |> ignore
                  undef()
                }),
                make(global_value("RegExp"), [v("MoonFlow input digest"), v("")]),
              ]),
              sequence([
                v("attempt reference"),
                prop(references, "attempt"),
                v(fn(value : V) -> V {
                  put(value, "receipt_ref", prop(references, "result"))
                  |> ignore
                  undef()
                }),
                make(global_value("RegExp"), [v("attempt references"), v("")]),
              ]),
              sequence([
                v("flow identity"),
                prop(references, "flow"),
                v(fn(value : V) -> V {
                  put(value, "request_id", v("unrelated-request")) |> ignore
                  undef()
                }),
                make(global_value("RegExp"), [
                  v("MoonFlow request binding"),
                  v(""),
                ]),
              ]),
              sequence([
                v("receipt identity"),
                prop(references, "receipt"),
                v(fn(value : V) -> V {
                  put(value, "source_request_id", v("unrelated-request"))
                  |> ignore
                  undef()
                }),
                make(global_value("RegExp"), [
                  v("operation receipt binding"),
                  v(""),
                ]),
              ]),
              sequence([
                v("result digest"),
                prop(references, "result"),
                v(fn(value : V) -> V {
                  put(value, "output_digest", v("sha256:tampered")) |> ignore
                  undef()
                }),
                make(global_value("RegExp"), [
                  v("adapter result binding"),
                  v(""),
                ]),
              ]),
              sequence([
                v("result attempt"),
                prop(references, "result"),
                v(fn(value : V) -> V {
                  put(value, "attempt_id", v("unrelated-attempt")) |> ignore
                  undef()
                }),
                make(global_value("RegExp"), [
                  v("adapter result binding"),
                  v(""),
                ]),
              ]),
            ]),
          ) {
          let group_12730 : V = element_12730
          let label : V = opt(group_12730, "0")
          let reference : V = opt(group_12730, "1")
          let mutate : V = opt(group_12730, "2")
          let message : V = opt(group_12730, "3")
          ({
            let pending_item = call(t, "test", [
              v(
                "existing " +
                string(label) +
                " integrity check remains enforced",
              ),
              v(fn(t : V) -> V {
                promise(() => {
                  let copy : V = wait(() => workspace_for(t, workspace))
                  wait(() => mutate_json(copy, reference, mutate)) |> ignore
                  wait(() => rejected_recovery(copy, message)) |> ignore
                  undef()
                })
              }),
            ])
            wait(() => pending_item)
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
    v("actual execution recovery remains bound to the expected scene parent"),
    obj([("timeout", v(120000))]),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace : V = wait(() => workspace_for(t, undef()))
        let request : V = @host.checked(() => spatial_request())
        let run : V = wait(() => {
          successful_call(
            sequence([
              workspace,
              v("POST"),
              v("/api/run"),
              obj([("mode", v("execute")), ("request", request)]),
            ]),
          )
        })
        let references : V = @host.checked(() => refs(run))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(run, "result"), "status"),
            v("succeeded"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(run, "receipt"), "operation_ref"),
            v("moonmold/spatial.operation.execute@0.2.0"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(run, "receipt"), "before_digest"),
            prop(request, "expected_parent_digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(prop(run, "receipt"), "after_digest"),
              prop(request, "expected_parent_digest"),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(run, "receipt"), "physical_authority"),
            v(false),
          ])
        })
        |> ignore
        let recovered : V = wait(() => {
          successful_call(
            sequence([workspace, v("GET"), v("/api/recovery/latest")]),
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(recovered, "recovered"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(prop(recovered, "run"), "receipt"), prop(run, "receipt")],
          )
        })
        |> ignore
        ({
          let pending_item = call(t, "test", [
            v(
              "execution reconciliation returns the same receipt without replay",
            ),
            v(fn(t : V) -> V {
              promise(() => {
                let copy : V = wait(() => workspace_for(t, workspace))
                let reconciled : V = wait(() => {
                  successful_call(
                    sequence([
                      copy,
                      v("POST"),
                      v("/api/reconcile"),
                      obj([
                        ("flow_request", prop(run, "flow_request")),
                        ("request", request),
                      ]),
                    ]),
                  )
                })
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(prop(reconciled, "reconciliation"), "decision"),
                      v("recovered-succeeded"),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(prop(reconciled, "reconciliation"), "retry_allowed"),
                      v(false),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "deepEqual",
                    [prop(reconciled, "receipt"), prop(run, "receipt")],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "deepEqual",
                    [prop(reconciled, "result"), prop(run, "result")],
                  )
                })
                |> ignore
                undef()
              })
            }),
          ])
          wait(() => pending_item)
        })
        |> ignore
        ({
          let pending_item = call(t, "test", [
            v("stale execution receipt scene is rejected"),
            v(fn(t : V) -> V {
              promise(() => {
                let copy : V = wait(() => workspace_for(t, workspace))
                wait(() => {
                  mutate_receipt(
                    copy,
                    references,
                    v(fn(receipt : V) -> V {
                      put(receipt, "before_digest", v("mm1-stale-scene"))
                      |> ignore
                      undef()
                    }),
                  )
                })
                |> ignore
                wait(() => {
                  rejected_recovery(
                    copy,
                    make(global_value("RegExp"), [
                      v("operation receipt binding"),
                      v(""),
                    ]),
                  )
                })
                |> ignore
                undef()
              })
            }),
          ])
          wait(() => pending_item)
        })
        |> ignore
        ({
          let pending_item = call(t, "test", [
            v("input digest cannot replace execution scene-parent binding"),
            v(fn(t : V) -> V {
              promise(() => {
                let copy : V = wait(() => workspace_for(t, workspace))
                let digest : V = {
                  let arguments : FixedArray[V] = [
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "readFile"),
                        [
                          call(
                            prop(prop(api_bindings, "dependency_4"), "default"),
                            "join",
                            [copy, prop(references, "input")],
                          ),
                        ],
                      )
                    }),
                  ]
                  @host.checked(() => invoke(sha256.val, arguments))
                }
                wait(() => {
                  mutate_receipt(
                    copy,
                    references,
                    v(fn(receipt : V) -> V {
                      put(receipt, "before_digest", digest) |> ignore
                      put(receipt, "after_digest", digest) |> ignore
                      put(
                        prop(receipt, "validation_evidence"),
                        "subject_digest",
                        digest,
                      )
                      |> ignore
                      undef()
                    }),
                  )
                })
                |> ignore
                wait(() => {
                  rejected_recovery(
                    copy,
                    make(global_value("RegExp"), [
                      v("operation receipt binding"),
                      v(""),
                    ]),
                  )
                })
                |> ignore
                undef()
              })
            }),
          ])
          wait(() => pending_item)
        })
        |> ignore
        ({
          let pending_item = call(t, "test", [
            v(
              "tampered expected scene parent is rejected after aggregate rebinding",
            ),
            v(fn(t : V) -> V {
              promise(() => {
                let copy : V = wait(() => workspace_for(t, workspace))
                let mutate : V = v(fn(value : V) -> V {
                  put(value, "expected_parent_digest", v("mm1-stale-scene"))
                  |> ignore
                  undef()
                })
                wait(() => mutate_json(copy, prop(references, "input"), mutate))
                |> ignore
                wait(() => {
                  mutate_json(copy, prop(references, "spatial"), mutate)
                })
                |> ignore
                wait(() => rebind_flow_input(copy, references)) |> ignore
                wait(() => {
                  rejected_recovery(
                    copy,
                    make(global_value("RegExp"), [
                      v("operation receipt binding"),
                      v(""),
                    ]),
                  )
                })
                |> ignore
                undef()
              })
            }),
          ])
          wait(() => pending_item)
        })
        |> ignore
        ({
          let pending_item = call(t, "test", [
            v(
              "a new execution against an old scene fails without replacing recovery",
            ),
            v(fn(t : V) -> V {
              promise(() => {
                let copy : V = wait(() => workspace_for(t, workspace))
                let stale_request : V = merge([
                  obj([]),
                  request,
                  obj([
                    ("request_id", v("spatial-request-2")),
                    ("idempotency_key", v("spatial-operation-2")),
                  ]),
                ])
                let response : V = wait(() => {
                  call_value(
                    copy,
                    v("POST"),
                    v("/api/run"),
                    obj([("mode", v("execute")), ("request", stale_request)]),
                  )
                })
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(response, "status"),
                      v(400),
                      call(global_value("JSON"), "stringify", [
                        prop(response, "body"),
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
                      prop(prop(response, "body"), "code"),
                      v("semantic-execution-rejected"),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "match",
                    [
                      prop(prop(response, "body"), "message"),
                      make(global_value("RegExp"), [v("StaleParent"), v("")]),
                    ],
                  )
                })
                |> ignore
                let after : V = wait(() => {
                  successful_call(
                    sequence([copy, v("GET"), v("/api/recovery/latest")]),
                  )
                })
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(after, "attempt_id"),
                      prop(prop(run, "flow_request"), "attempt_id"),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "deepEqual",
                    [prop(prop(after, "run"), "receipt"), prop(run, "receipt")],
                  )
                })
                |> ignore
                undef()
              })
            }),
          ])
          wait(() => pending_item)
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
