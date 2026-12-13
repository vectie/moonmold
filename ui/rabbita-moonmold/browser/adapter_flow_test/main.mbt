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
let root : Ref[V] = Ref(undef())

///|
let cli : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  root.val = invoke(prop(prop(api_bindings, "dependency_3"), "fileURLToPath"), [
    make(global_value("URL"), [
      v("../"),
      prop(prop(api_bindings, "meta"), "url"),
    ]),
  ])
  cli.val = @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
    let args : V = @host.call(args_list, "slice", [@host.v(0)])
    return invoke(prop(prop(api_bindings, "dependency_1"), "spawnSync"), [
      prop(global_value("process"), "execPath"),
      sequence(
        spread([
          sequence([v("bin/moonmold.mjs")]),
          v(call(global_value("Array"), "from", [args])),
        ]).cast(),
      ),
      obj([("cwd", root.val), ("encoding", v("utf8"))]),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
    v("CLI and MCP expose no external project provider or implicit conversion"),
    v(fn() -> V {
      promise(() => {
        for command in entries(sequence([v("live-blender"), v("live-flow")])) {
          let response : V = @host.checked(() => invoke(cli.val, [command]))
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(response, "status"),
              v(2),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "doesNotMatch",
              [
                prop(response, "stderr"),
                make(global_value("RegExp"), [v("live-|blender"), v("i")]),
              ],
            )
          })
          |> ignore
        }
        let args : V = sequence([
          v("--workspace-root"),
          root.val,
          v("--input"),
          v("fixtures/habitat-a.json"),
          v("--output"),
          v("out.BLEND"),
        ])
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(global_value("JSON"), "parse", [
                prop(
                  invoke(
                    cli.val,
                    spread([
                      sequence([v("build")]),
                      v(call(global_value("Array"), "from", [args])),
                    ]).cast(),
                  ),
                  "stderr",
                ),
              ]),
              "code",
            ),
            v("unsupported-format"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                cli.val,
                spread([
                  sequence([v("build")]),
                  v(call(global_value("Array"), "from", [args])),
                  sequence([v("--backend")]),
                  sequence([v("external")]),
                ]).cast(),
              ),
              "status",
            ),
            v(1),
          ])
        })
        |> ignore
        let flow : V = @host.checked(() => {
          invoke(cli.val, [
            v("flow-adapter"),
            v("execute"),
            v("--workspace"),
            root.val,
            v("--request"),
            v("request.json"),
            v("--result"),
            v("result.json"),
            v("--artifact"),
            v("draft.json"),
            v("--format"),
            v("blend"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(
              call(global_value("JSON"), "parse", [prop(flow, "stderr")]),
              "message",
            ),
            make(global_value("RegExp"), [v("Unexpected"), v("")]),
          ])
        })
        |> ignore
        let handle : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "createMcpHandler"), [])
        })
        let call_value : V = v(fn(name : V, args : V) -> V {
          return invoke(handle, [
            obj([
              ("jsonrpc", v("2.0")),
              ("id", v(1)),
              ("method", v("tools/call")),
              ("params", obj([("name", name), ("arguments", args)])),
            ]),
          ])
        })
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            prop(
              prop(
                wait(() => {
                  invoke(call_value, [v("moonmold_live_building"), obj([])])
                }),
                "error",
              ),
              "data",
            ),
            "moonmoldCode",
          ),
          v("unsupported-tool"),
        ])
        |> ignore
        let response : V = wait(() => {
          invoke(call_value, [
            v("moonmold_native_building"),
            obj([
              ("authority", v("workspace-mutation")),
              ("requestId", v("a")),
              ("idempotencyKey", v("b")),
              ("timeoutMs", v(2000)),
              ("workspaceRoot", root.val),
              ("inputPath", v("input.blend")),
              ("outputRoot", v("output")),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(response, "error"), "data"), "moonmoldCode"),
            v("unsupported-format"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "requireSupportedPath"),
                [v("outputs/model.blend1")],
              )
            }),
            obj([("code", v("unsupported-format"))]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
    v(
      "Flow rejects retired contracts before reserving a run, including attestation",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
            combine(root.val, v(".flow-rejection-")),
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
        let args : V = obj([
          ("workspace", workspace),
          ("requestRef", v("request.json")),
          ("resultRef", v("result.json")),
          ("draftRef", v("draft.json")),
          ("attestationRef", v("receipt.json")),
          ("attestorId", v("test")),
          ("finalRef", v("final.json")),
        ])
        let request : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              combine(root.val, v("fixtures/primitive-flow-request.json")),
              v("utf8"),
            ])
          }),
        ])
        for
          operation in entries(
            sequence([v("live-building"), v("moonmold/primitive.build@0.3.0")]),
          ) {
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
              combine(workspace, v("/request.json")),
              call(global_value("JSON"), "stringify", [
                merge([obj([]), request, obj([("operation", operation)])]),
              ]),
            ])
          })
          |> ignore
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "rejects",
              [
                invoke(
                  prop(prop(api_bindings, "dependency_5"), "executeFlow"),
                  [args],
                ),
                obj([("code", v("invalid-flow-contract"))]),
              ],
            )
          })
          |> ignore
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "rejects",
              [
                invoke(prop(prop(api_bindings, "dependency_5"), "attestFlow"), [
                  args,
                ]),
                obj([("code", v("invalid-flow-contract"))]),
              ],
            )
          })
          |> ignore
        }
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            combine(workspace, v("/request.json")),
            call(global_value("JSON"), "stringify", [request]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_5"), "executeFlow"), [
              merge([obj([]), args, obj([("draftRef", v("model.blend"))])]),
            ]),
            obj([("code", v("unsupported-format"))]),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readdir"), [
              workspace,
            ])
          }),
          sequence([v("request.json")]),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
