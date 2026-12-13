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
  string,
  obj,
  merge,
  sequence,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
    v("validation receipt recovers without changing the expected scene parent"),
    obj([("timeout", v(30000))]),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              invoke(prop(prop(api_bindings, "dependency_2"), "tmpdir"), []),
              v("moonmold-validation-"),
            ]),
          ])
        })
        let server : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_5"), "createOperatorServer"),
            [obj([("workspaceRoot", workspace)])],
          )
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
        let request : V = obj([
          ("contract_id", v("moonmold.spatial-operation-request.v1")),
          ("request_id", v("validation-contract-request")),
          ("idempotency_key", v("validation-contract-key")),
          ("project_id", v("validation-contract-project")),
          ("model_id", v("validation-contract-model")),
          ("expected_parent_digest", v("mm1-empty-scene")),
          ("authority", v("WorkspaceMutation")),
          (
            "intent",
            v("Validate a fixture-reference digital model without mutating it."),
          ),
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
                  ("name", v("validation-contract-model")),
                  ("units", v("mm")),
                  ("coordinateFrame", v("z-up-right-handed")),
                ]),
              ),
            ]),
          ),
        ])
        let response : V = wait(() => {
          invoke(global_value("fetch"), [
            v(string(base) + "/api/run"),
            obj([
              ("method", v("POST")),
              ("headers", obj([("Content-Type", v("application/json"))])),
              (
                "body",
                call(global_value("JSON"), "stringify", [
                  obj([("mode", v("validate")), ("request", request)]),
                ]),
              ),
            ]),
          ])
        })
        let run : V = wait(() => call(response, "json", []))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(response, "status"),
            v(200),
            call(global_value("JSON"), "stringify", [run]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(run, "result"), "status"),
            v("succeeded"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(run, "receipt"), "before_digest"),
            prop(prop(run, "receipt"), "after_digest"),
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
        let recovered_response : V = wait(() => {
          invoke(global_value("fetch"), [
            v(string(base) + "/api/recovery/latest"),
          ])
        })
        let recovered : V = wait(() => call(recovered_response, "json", []))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(recovered_response, "status"),
            v(200),
            call(global_value("JSON"), "stringify", [recovered]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(prop(recovered, "run"), "request"),
              "expected_parent_digest",
            ),
            v("mm1-empty-scene"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(recovered, "run"), "receipt"), "after_digest"),
            prop(prop(run, "receipt"), "after_digest"),
          ])
        })
        |> ignore
        let receipt_path : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
            workspace,
            v(".moonsuite/products/moonmold/adapter-attempts"),
            prop(prop(run, "flow_request"), "attempt_id"),
            v("operation-receipt.json"),
          ])
        })
        let receipt : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
              receipt_path,
              v("utf8"),
            ])
          }),
        ])
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
            receipt_path,
            v(
              string(
                call(global_value("JSON"), "stringify", [
                  merge([
                    obj([]),
                    receipt,
                    obj([("before_digest", v("sha256:wrong-input"))]),
                  ]),
                ]),
              ) +
              "\n",
            ),
            v("utf8"),
          ])
        })
        |> ignore
        let rejected_response : V = wait(() => {
          invoke(global_value("fetch"), [
            v(string(base) + "/api/recovery/latest"),
          ])
        })
        let rejected : V = wait(() => call(rejected_response, "json", []))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(rejected_response, "status"),
            v(400),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(rejected, "code"),
            v("recovery-integrity"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(rejected, "message"),
            make(global_value("RegExp"), [
              v("operation receipt binding is invalid"),
              v(""),
            ]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
    v("execution rejects a stale scene parent"),
    obj([("timeout", v(30000))]),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              invoke(prop(prop(api_bindings, "dependency_2"), "tmpdir"), []),
              v("moonmold-stale-parent-"),
            ]),
          ])
        })
        let server : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_5"), "createOperatorServer"),
            [obj([("workspaceRoot", workspace)])],
          )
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
        let request : V = obj([
          ("contract_id", v("moonmold.spatial-operation-request.v1")),
          ("request_id", v("stale-parent-request")),
          ("idempotency_key", v("stale-parent-key")),
          ("project_id", v("stale-parent-project")),
          ("model_id", v("stale-parent-model")),
          ("expected_parent_digest", v("mm1-wrong-parent")),
          ("authority", v("WorkspaceMutation")),
          ("intent", v("Reject a stale digital model parent.")),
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
                  ("name", v("stale-parent-model")),
                  ("units", v("mm")),
                  ("coordinateFrame", v("z-up-right-handed")),
                ]),
              ),
            ]),
          ),
        ])
        let response : V = wait(() => {
          invoke(global_value("fetch"), [
            v(string(base) + "/api/run"),
            obj([
              ("method", v("POST")),
              ("headers", obj([("Content-Type", v("application/json"))])),
              (
                "body",
                call(global_value("JSON"), "stringify", [
                  obj([("mode", v("execute")), ("request", request)]),
                ]),
              ),
            ]),
          ])
        })
        let rejected : V = wait(() => call(response, "json", []))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(response, "status"),
            v(400),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(rejected, "code"),
            v("semantic-execution-rejected"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(rejected, "message"),
            make(global_value("RegExp"), [v("StaleParent"), v("")]),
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
