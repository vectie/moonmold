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
  lookup,
  string,
  same,
  obj,
  merge,
  sequence,
  then_value,
  type_name,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
fn post_json(base : V, path : V, body : V) -> V {
  promise(() => {
    let response : V = wait(() => {
      invoke(global_value("fetch"), [
        v(string(base) + string(path)),
        obj([
          ("method", v("POST")),
          ("headers", obj([("Content-Type", v("application/json"))])),
          ("body", call(global_value("JSON"), "stringify", [body])),
        ]),
      ])
    })
    let payload : V = wait(() => call(response, "json", []))
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(response, "status"),
        v(200),
        call(global_value("JSON"), "stringify", [payload]),
      ])
    })
    |> ignore
    return payload
  })
}

///|
fn get_json(base : V, pathname : V) -> V {
  promise(() => {
    let response : V = wait(() => {
      invoke(global_value("fetch"), [v(string(base) + string(pathname))])
    })
    let payload : V = wait(() => call(response, "json", []))
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(response, "status"),
        v(200),
        call(global_value("JSON"), "stringify", [payload]),
      ])
    })
    |> ignore
    return payload
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  invoke(prop(prop(api_bindings, "dependency_3"), "default"), [
    v("operator execution binds aggregate input digest to named review"),
    obj([("timeout", v(30000))]),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "tmpdir",
                [],
              ),
              v("moonmold-operator-server-"),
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
        let address : V = @host.checked(() => call(server, "address", []))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            then_value(address, () => {
              v(same(v(type_name(address)), v("object")))
            }),
          ])
        })
        |> ignore
        let base : V = v("http://127.0.0.1:" + string(prop(address, "port")))
        let request : V = obj([
          ("contract_id", v("moonmold.spatial-operation-request.v1")),
          ("request_id", v("operator-contract-request")),
          ("idempotency_key", v("operator-contract-key")),
          ("project_id", v("operator-contract-project")),
          ("model_id", v("operator-contract-model")),
          ("expected_parent_digest", v("mm1-empty-scene")),
          ("authority", v("WorkspaceMutation")),
          ("intent", v("Create a reviewable fixture-reference digital model.")),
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
                  ("name", v("operator-contract-model")),
                  ("units", v("mm")),
                  ("coordinateFrame", v("z-up-right-handed")),
                ]),
              ),
            ]),
          ),
        ])
        let run : V = wait(() => {
          post_json(
            base,
            v("/api/run"),
            obj([("mode", v("execute")), ("request", request)]),
          )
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
            prop(prop(run, "receipt"), "contract_id"),
            v("moonmold.spatial-operation-receipt.v1"),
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
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(run, "reviews"), sequence([])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(run, "flow_request"), "input_digest"),
            make(global_value("RegExp"), [v("^sha256:[0-9a-f]{64}$"), v("")]),
          ])
        })
        |> ignore
        let review : V = wait(() => {
          post_json(
            base,
            v("/api/review"),
            obj([
              ("attempt_id", prop(prop(run, "flow_request"), "attempt_id")),
              ("reviewer", v("Contract Reviewer")),
              ("decision", v("approve")),
              (
                "notes",
                v("Accepted only the exact fixture-reference digital receipt."),
              ),
            ]),
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(review, "review"), "receipt_ref"),
            lookup(prop(prop(run, "result"), "output_artifacts"), v(0)),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(review, "review"), "receipt_digest"),
            prop(prop(run, "result"), "output_digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(review, "review"), "physical_authority"),
            v(false),
          ])
        })
        |> ignore
        let recovery : V = wait(() => get_json(base, v("/api/recovery/latest")))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(recovery, "contract_id"),
            v("moonmold.operator-recovery.v1"),
          ])
        })
        |> ignore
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
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(recovery, "run"), "receipt"), "after_digest"),
            prop(prop(run, "receipt"), "after_digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(recovery, "run"), "reviews"), "length"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(prop(recovery, "run"), "reviews"), v(0)),
              "reviewer",
            ),
            v("Contract Reviewer"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(prop(recovery, "run"), "reviews"), v(0)),
              "receipt_digest",
            ),
            prop(prop(run, "result"), "output_digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(recovery, "next_request_id"),
            v("spatial-request-1"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(recovery, "next_idempotency_key"),
            v("spatial-operation-1"),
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
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              workspace,
              prop(review, "reference"),
            ]),
            v(
              string(
                call(global_value("JSON"), "stringify", [
                  merge([
                    obj([]),
                    prop(review, "review"),
                    obj([
                      (
                        "receipt_digest",
                        v(
                          "sha256:ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff",
                        ),
                      ),
                    ]),
                  ]),
                ]),
              ) +
              "\n",
            ),
            v("utf8"),
          ])
        })
        |> ignore
        let rejected : V = wait(() => {
          invoke(global_value("fetch"), [
            v(string(base) + "/api/recovery/latest"),
          ])
        })
        let rejection : V = wait(() => call(rejected, "json", []))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(rejected, "status"),
            v(400),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(rejection, "code"),
            v("recovery-integrity"),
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
