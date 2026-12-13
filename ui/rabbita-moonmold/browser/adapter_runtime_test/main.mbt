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
  same,
  obj,
  merge,
  sequence,
  entries,
  default_value,
  wait,
  promise,
  scalar,
}

///|
let api_bindings : V = obj([])

///|
let k_repo : Ref[V] = Ref(undef())

///|
let k_root : Ref[V] = Ref(undef())

///|
let k_tmp : Ref[V] = Ref(undef())

///|
fn envelope(runtime : V, arg_1 : V) -> V {
  let overrides : V = default_value(arg_1, () => obj([]))
  return merge([
    obj([
      ("projectId", v("moonbook-building")),
      ("sessionId", v("session-1")),
      ("modelId", v("model-1")),
      ("requestId", v("request-1")),
      ("idempotencyKey", v("key-1")),
      ("expectedParentDigest", prop(runtime, "sceneDigest")),
      ("workspaceRoot", k_root.val),
      ("deadlineMs", v(30000)),
      ("authority", v("workspace-mutation")),
      ("method", v("scene.create-model")),
      (
        "params",
        obj([
          ("name", v("building")),
          ("units", v("mm")),
          ("coordinateFrame", v("z-up-right-handed")),
        ]),
      ),
    ]),
    overrides,
    obj([]),
  ])
}

///|
fn reject_code(promise_value : V, expected : V) -> V {
  promise(() => {
    wait(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "rejects", [
        promise_value,
        v(fn(error_value : V) -> V {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(
              prop(
                prop(prop(api_bindings, "dependency_8"), "AdapterRejection"),
                "prototype",
              ),
              "isPrototypeOf",
              [error_value],
            ),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(error_value, "code"),
            expected,
          ])
          |> ignore
          return v(true)
        }),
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
  k_repo.val = call(
    prop(prop(api_bindings, "dependency_3"), "default"),
    "resolve",
    [
      call(prop(prop(api_bindings, "dependency_3"), "default"), "dirname", [
        invoke(prop(prop(api_bindings, "dependency_4"), "fileURLToPath"), [
          prop(prop(api_bindings, "meta"), "url"),
        ]),
      ]),
      v(".."),
    ],
  )
  k_root.val = k_repo.val
  k_tmp.val = call(
    prop(prop(api_bindings, "dependency_3"), "default"),
    "join",
    [k_repo.val, v(".tmp")],
  )
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("capability discovery declares no script or physical surface"),
    v(fn() -> V {
      let capabilities : V = call(
        make(
          prop(prop(api_bindings, "dependency_9"), "SemanticAdapterRuntime"),
          [],
        ),
        "capabilities",
        [],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(capabilities, "protocol"),
        v("moonmold.semantic.v1"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(capabilities, "unrestrictedScripts"),
        v(false),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(capabilities, "physicalControl"),
        v(false),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(capabilities, "backend"),
        v("mock"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        call(global_value("Reflect"), "has", [capabilities, v("blender")]),
        v(false),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("capability operation returns discovery evidence without scene mutation"),
    v(fn() -> V {
      promise(() => {
        let runtime : V = @host.checked(() => {
          make(
            prop(prop(api_bindings, "dependency_9"), "SemanticAdapterRuntime"),
            [],
          )
        })
        let before : V = prop(runtime, "sceneDigest")
        let receipt : V = wait(() => {
          call(runtime, "execute", [
            envelope(
              runtime,
              obj([("method", v("capability.discover")), ("params", obj([]))]),
            ),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(receipt, "afterDigest"),
            before,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(receipt, "result"), "unrestrictedScripts"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(receipt, "result"), "physicalControl"),
            v(false),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("semantic model lifecycle returns attributable deterministic receipts"),
    v(fn() -> V {
      promise(() => {
        let runtime : V = @host.checked(() => {
          make(
            prop(prop(api_bindings, "dependency_9"), "SemanticAdapterRuntime"),
            [],
          )
        })
        let first : V = wait(() => {
          call(runtime, "execute", [envelope(runtime, undef())])
        })
        let box : V = wait(() => {
          call(runtime, "execute", [
            envelope(
              runtime,
              obj([
                ("requestId", v("request-2")),
                ("idempotencyKey", v("key-2")),
                ("method", v("scene.create-box")),
                (
                  "params",
                  obj([
                    ("objectId", v("wall")),
                    ("widthMm", v(5000)),
                    ("depthMm", v(200)),
                    ("heightMm", v(3000)),
                  ]),
                ),
              ]),
            ),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(first, "outcome"),
            v("applied"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(box, "beforeDigest"),
            prop(first, "afterDigest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(box, "changedObjects"), sequence([v("wall")])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(box, "validation"), "accepted"),
            v(true),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("identical duplicate is a no-op and conflicting duplicate fails"),
    v(fn() -> V {
      promise(() => {
        let runtime : V = @host.checked(() => {
          make(
            prop(prop(api_bindings, "dependency_9"), "SemanticAdapterRuntime"),
            [],
          )
        })
        let request : V = @host.checked(() => envelope(runtime, undef()))
        let first : V = wait(() => call(runtime, "execute", [request]))
        let duplicate : V = wait(() => {
          call(runtime, "execute", [
            merge([
              obj([]),
              request,
              obj([("requestId", v("request-duplicate"))]),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(duplicate, "outcome"),
            v("idempotent-no-op"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(duplicate, "afterDigest"),
            prop(first, "afterDigest"),
          ])
        })
        |> ignore
        wait(() => {
          reject_code(
            call(runtime, "execute", [
              merge([
                obj([]),
                request,
                obj([
                  ("requestId", v("request-conflict")),
                  (
                    "params",
                    merge([
                      obj([]),
                      prop(request, "params"),
                      obj([("name", v("different"))]),
                    ]),
                  ),
                ]),
              ]),
            ]),
            v("conflicting-idempotency-key"),
          )
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("stale parent fails without mutating current scene"),
    v(fn() -> V {
      promise(() => {
        let runtime : V = @host.checked(() => {
          make(
            prop(prop(api_bindings, "dependency_9"), "SemanticAdapterRuntime"),
            [],
          )
        })
        wait(() => call(runtime, "execute", [envelope(runtime, undef())]))
        |> ignore
        let current_value : V = prop(runtime, "sceneDigest")
        wait(() => {
          reject_code(
            call(runtime, "execute", [
              envelope(
                runtime,
                obj([
                  ("requestId", v("request-stale")),
                  ("idempotencyKey", v("key-stale")),
                  (
                    "expectedParentDigest",
                    invoke(prop(prop(api_bindings, "dependency_8"), "digest"), [
                      obj([("stale", v(true))]),
                    ]),
                  ),
                  ("method", v("scene.validate")),
                  ("params", obj([])),
                ]),
              ),
            ]),
            v("stale-parent"),
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(runtime, "sceneDigest"),
            current_value,
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("script, shell, eval and unknown methods fail closed"),
    v(fn() -> V {
      promise(() => {
        for
          element_4061 in entries(
            sequence([
              sequence([
                v("scene.create-model"),
                obj([
                  ("name", v("building")),
                  ("units", v("mm")),
                  ("coordinateFrame", v("z-up-right-handed")),
                  ("pythonScript", v("bpy.ops.wm.quit_blender()")),
                ]),
                v("unrestricted-script-surface"),
              ]),
              sequence([v("shell.run"), obj([]), v("unsupported-method")]),
              sequence([
                v("scene.create-model"),
                obj([
                  ("name", v("building")),
                  ("units", v("mm")),
                  ("coordinateFrame", v("z-up-right-handed")),
                  ("nested", obj([("evalExpression", v("1+1"))])),
                ]),
                v("unrestricted-script-surface"),
              ]),
            ]),
          ) {
          let group_4061 : V = element_4061
          let method_value : V = opt(group_4061, "0")
          let params : V = opt(group_4061, "1")
          let code : V = opt(group_4061, "2")
          let runtime : V = @host.checked(() => {
            make(
              prop(prop(api_bindings, "dependency_9"), "SemanticAdapterRuntime"),
              [],
            )
          })
          wait(() => {
            reject_code(
              call(runtime, "execute", [
                envelope(
                  runtime,
                  obj([("method", method_value), ("params", params)]),
                ),
              ]),
              code,
            )
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("undeclared parameters cannot smuggle backend behavior"),
    v(fn() -> V {
      promise(() => {
        let runtime : V = @host.checked(() => {
          make(
            prop(prop(api_bindings, "dependency_9"), "SemanticAdapterRuntime"),
            [],
          )
        })
        wait(() => {
          reject_code(
            call(runtime, "execute", [
              envelope(
                runtime,
                obj([
                  (
                    "params",
                    obj([
                      ("name", v("building")),
                      ("units", v("mm")),
                      ("coordinateFrame", v("z-up-right-handed")),
                      ("harmlessLookingFlag", v(true)),
                    ]),
                  ),
                ]),
              ),
            ]),
            v("unexpected-parameter"),
          )
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("requesting live Blender cannot silently fall back to mock"),
    v(fn() -> V {
      promise(() => {
        let runtime : V = @host.checked(() => {
          make(
            prop(prop(api_bindings, "dependency_9"), "SemanticAdapterRuntime"),
            [obj([("backend", v("blender"))])],
          )
        })
        wait(() => {
          reject_code(
            call(runtime, "execute", [envelope(runtime, undef())]),
            v("backend-unavailable"),
          )
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("external and physical authorities are categorically rejected"),
    v(fn() -> V {
      promise(() => {
        for
          authority in entries(
            sequence([v("external-effect"), v("physical-effect")]),
          ) {
          let runtime : V = @host.checked(() => {
            make(
              prop(prop(api_bindings, "dependency_9"), "SemanticAdapterRuntime"),
              [],
            )
          })
          wait(() => {
            reject_code(
              call(runtime, "execute", [
                envelope(runtime, obj([("authority", authority)])),
              ]),
              v("authority-exceeded"),
            )
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("deadlines and malformed geometry fail before mutation"),
    v(fn() -> V {
      promise(() => {
        let runtime : V = @host.checked(() => {
          make(
            prop(prop(api_bindings, "dependency_9"), "SemanticAdapterRuntime"),
            [],
          )
        })
        let initial : V = prop(runtime, "sceneDigest")
        wait(() => {
          reject_code(
            call(runtime, "execute", [
              envelope(runtime, obj([("deadlineMs", v(0))])),
            ]),
            v("invalid-deadline"),
          )
        })
        |> ignore
        wait(() => {
          reject_code(
            call(runtime, "execute", [
              envelope(
                runtime,
                obj([
                  ("method", v("scene.create-box")),
                  (
                    "params",
                    obj([
                      ("objectId", v("wall")),
                      ("widthMm", v(0)),
                      ("depthMm", v(200)),
                      ("heightMm", v(3000)),
                    ]),
                  ),
                ]),
              ),
            ]),
            v("invalid-geometry"),
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(runtime, "sceneDigest"),
            initial,
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v(
      "workspace path boundary rejects traversal while accepting an explicit portable root",
    ),
    v(fn() -> V {
      let foreign_root : V = call(
        prop(prop(api_bindings, "dependency_3"), "default"),
        "join",
        [
          call(prop(prop(api_bindings, "dependency_3"), "default"), "dirname", [
            k_root.val,
          ]),
          v("Workspace"),
        ],
      )
      for
        candidate in entries(
          sequence([
            v("/tmp/model.json"),
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              k_root.val,
              v("../escape.json"),
            ]),
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              foreign_root,
              v("model.json"),
            ]),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_8"), "resolveScopedPath"),
              [k_root.val, candidate],
            )
          }),
          obj([
            ("name", v("AdapterRejection")),
            ("code", v("workspace-boundary")),
          ]),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_8"), "resolveScopedPath"), [
          foreign_root,
          call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
            foreign_root,
            v("model.json"),
          ]),
        ]),
        call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
          foreign_root,
          v("model.json"),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_8"), "resolveScopedPath"),
            [v("relative-root"), v("relative-root/model.json")],
          )
        }),
        obj([("code", v("workspace-boundary"))]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("export is immutable, workspace-scoped, and does not mutate geometry"),
    v(fn() -> V {
      promise(() => {
        let output : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
            k_tmp.val,
            v("export-test"),
            v("engineering.moonmold.json"),
          ])
        })
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
            call(
              prop(prop(api_bindings, "dependency_3"), "default"),
              "dirname",
              [output],
            ),
            obj([("recursive", v(true)), ("force", v(true))]),
          ])
        })
        |> ignore
        let runtime : V = @host.checked(() => {
          make(
            prop(prop(api_bindings, "dependency_9"), "SemanticAdapterRuntime"),
            [],
          )
        })
        wait(() => call(runtime, "execute", [envelope(runtime, undef())]))
        |> ignore
        let before : V = prop(runtime, "sceneDigest")
        let request : V = @host.checked(() => {
          envelope(
            runtime,
            obj([
              ("requestId", v("request-export")),
              ("idempotencyKey", v("key-export")),
              ("method", v("representation.export")),
              (
                "params",
                obj([
                  ("representation", v("engineering")),
                  ("outputPath", output),
                ]),
              ),
            ]),
          )
        })
        let receipt : V = wait(() => call(runtime, "execute", [request]))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(receipt, "afterDigest"),
            before,
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            call(global_value("JSON"), "parse", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              }),
            ]),
            "physicalAuthority",
          ),
          v(false),
        ])
        |> ignore
        let duplicate : V = wait(() => {
          call(runtime, "execute", [
            merge([
              obj([]),
              request,
              obj([("requestId", v("request-export-duplicate"))]),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(duplicate, "outcome"),
            v("idempotent-no-op"),
          ])
        })
        |> ignore
        let other_runtime : V = @host.checked(() => {
          make(
            prop(prop(api_bindings, "dependency_9"), "SemanticAdapterRuntime"),
            [obj([("initialDigest", before)])],
          )
        })
        @host.checked(() => {
          put(
            other_runtime,
            "model",
            invoke(global_value("structuredClone"), [prop(runtime, "model")]),
          )
        })
        |> ignore
        let rediscovered : V = wait(() => {
          call(other_runtime, "execute", [
            merge([
              obj([]),
              request,
              obj([
                ("requestId", v("request-export-overwrite")),
                ("idempotencyKey", v("key-export-overwrite")),
              ]),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(rediscovered, "outcome"),
            v("idempotent-no-op"),
          ])
        })
        |> ignore
        let conflict_output : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
            k_tmp.val,
            v("export-test"),
            v("conflict.moonmold.json"),
          ])
        })
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            conflict_output,
            v("{}\n"),
            v("utf8"),
          ])
        })
        |> ignore
        wait(() => {
          reject_code(
            call(other_runtime, "execute", [
              merge([
                obj([]),
                request,
                obj([
                  ("requestId", v("request-export-conflict")),
                  ("idempotencyKey", v("key-export-conflict")),
                  (
                    "params",
                    merge([
                      obj([]),
                      prop(request, "params"),
                      obj([("outputPath", conflict_output)]),
                    ]),
                  ),
                ]),
              ]),
            ]),
            v("immutable-output-conflict"),
          )
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("MCP exposes one semantic tool and rejects non-allowlisted tools"),
    v(fn() -> V {
      promise(() => {
        let handle : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "createMcpHandler"), [])
        })
        let listed : V = wait(() => {
          invoke(handle, [
            obj([
              ("jsonrpc", v("2.0")),
              ("id", v(1)),
              ("method", v("tools/list")),
            ]),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(prop(listed, "result"), "tools"), "map", [
                v(fn(tool : V) -> V { return prop(tool, "name") }),
              ]),
              sequence([
                v("moonmold_semantic_operation"),
                v("moonmold_native_building"),
              ]),
            ],
          )
        })
        |> ignore
        for tool in entries(prop(prop(listed, "result"), "tools")) {
          let schema : V = prop(tool, "inputSchema")
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              call(prop(schema, "required"), "every", [
                v(fn(name : V) -> V {
                  return lookup(prop(schema, "properties"), name)
                }),
              ]),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(schema, "additionalProperties"),
              v(false),
            ])
          })
          |> ignore
        }
        let rejected : V = wait(() => {
          invoke(handle, [
            obj([
              ("jsonrpc", v("2.0")),
              ("id", v(2)),
              ("method", v("tools/call")),
              (
                "params",
                obj([("name", v("blender_python")), ("arguments", obj([]))]),
              ),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(rejected, "error"), "data"), "moonmoldCode"),
            v("unsupported-tool"),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("two structurally different buildings reuse one general procedure"),
    v(fn() -> V {
      promise(() => {
        let output_a : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
            k_tmp.val,
            v("experiment-a"),
          ])
        })
        let output_b : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
            k_tmp.val,
            v("experiment-b"),
          ])
        })
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
            output_a,
            obj([("recursive", v(true)), ("force", v(true))]),
          ])
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
            output_b,
            obj([("recursive", v(true)), ("force", v(true))]),
          ])
        })
        |> ignore
        let a : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_6"), "runBuildingExperiment"),
            [
              obj([
                (
                  "inputPath",
                  call(
                    prop(prop(api_bindings, "dependency_3"), "default"),
                    "join",
                    [k_repo.val, v("fixtures/habitat-a.json")],
                  ),
                ),
                ("outputRoot", output_a),
              ]),
            ],
          )
        })
        let b : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_6"), "runBuildingExperiment"),
            [
              obj([
                (
                  "inputPath",
                  call(
                    prop(prop(api_bindings, "dependency_3"), "default"),
                    "join",
                    [k_repo.val, v("fixtures/tower-b.json")],
                  ),
                ),
                ("outputRoot", output_b),
              ]),
            ],
          )
        })
        let repeated : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_6"), "runBuildingExperiment"),
            [
              obj([
                (
                  "inputPath",
                  call(
                    prop(prop(api_bindings, "dependency_3"), "default"),
                    "join",
                    [k_repo.val, v("fixtures/habitat-a.json")],
                  ),
                ),
                ("outputRoot", output_a),
              ]),
            ],
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(a, "output"), "accepted"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(repeated, "output"), "accepted"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(repeated, "output"), "finalSceneDigest"),
            prop(prop(a, "output"), "finalSceneDigest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(b, "output"), "accepted"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(a, "procedureId"),
            prop(b, "procedureId"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(prop(a, "input"), "digest"), prop(prop(b, "input"), "digest")],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(prop(a, "output"), "finalSceneDigest"),
              prop(prop(b, "output"), "finalSceneDigest"),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(a, "quality"), "physicalReadinessClaimed"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(b, "quality"), "physicalReadinessClaimed"),
            v(false),
          ])
        })
        |> ignore
        let presentation : V = @host.checked(() => {
          call(prop(prop(a, "output"), "representations"), "find", [
            v(fn(item : V) -> V {
              return v(same(prop(item, "class"), v("presentation")))
            }),
          ])
        })
        let engineering : V = @host.checked(() => {
          call(prop(prop(a, "output"), "representations"), "find", [
            v(fn(item : V) -> V {
              return v(same(prop(item, "class"), v("engineering")))
            }),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(presentation, "parentDigest"),
            prop(engineering, "digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(scalar(prop(presentation, "knownLosses"), "length") > 0.0),
          ])
        })
        |> ignore
        let manufacturing : V = @host.checked(() => {
          call(prop(prop(a, "output"), "representations"), "find", [
            v(fn(item : V) -> V {
              return v(same(prop(item, "class"), v("manufacturing-candidate")))
            }),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(manufacturing, "parentDigest"),
            prop(engineering, "digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(manufacturing, "claimCeiling"),
            v("analysis-only-no-machine-authority"),
          ])
        })
        |> ignore
        let presentation_artifact : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "join",
                [output_a, v("presentation.moonmold.json")],
              ),
              v("utf8"),
            ])
          }),
        ])
        let manufacturing_artifact : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "join",
                [output_a, v("manufacturing-candidate.moonmold.json")],
              ),
              v("utf8"),
            ])
          }),
        ])
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(presentation_artifact, "parentDigest"),
            prop(engineering, "digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(presentation_artifact, "lineageRelation"),
            v("styled-from"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(manufacturing_artifact, "parentDigest"),
            prop(engineering, "digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(manufacturing_artifact, "physicalAuthority"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(manufacturing_artifact, "claimCeiling"),
            v("analysis-only-no-machine-authority"),
          ])
        })
        |> ignore
        let engineering_portable : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "join",
                [output_a, v("engineering.portable.json")],
              ),
              v("utf8"),
            ])
          }),
        ])
        let presentation_portable : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "join",
                [output_a, v("presentation.portable.json")],
              ),
              v("utf8"),
            ])
          }),
        ])
        let simulation_portable : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "join",
                [output_a, v("simulation.portable.json")],
              ),
              v("utf8"),
            ])
          }),
        ])
        let editable_portable : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "join",
                [output_a, v("editable-source.portable.json")],
              ),
              v("utf8"),
            ])
          }),
        ])
        let manufacturing_portable : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "join",
                [output_a, v("manufacturing-candidate.portable.json")],
              ),
              v("utf8"),
            ])
          }),
        ])
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(presentation_portable, "manifest"), "contract_id"),
            v("moonmold.spatial-artifact.v1"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(presentation_portable, "transform"), "contract_id"),
            v("moonmold.representation-transform.v1"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(presentation_portable, "transform"), "parent_digest"),
            prop(prop(engineering_portable, "manifest"), "digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(presentation_portable, "transform"), "child_digest"),
            prop(prop(presentation_portable, "manifest"), "digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(presentation_portable, "transform"), "lineage_relation"),
            v("styled-from"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(presentation_portable, "manifest"), "claim_ceiling"),
            v("digital-artifact"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(simulation_portable, "manifest"), "representation"),
            v("simulation-model"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(simulation_portable, "manifest"), "claim_ceiling"),
            v("digital-artifact"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              scalar(
                prop(prop(simulation_portable, "manifest"), "assumptions"),
                "length",
              ) >
              0.0,
            ),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(editable_portable, "transform"), "parent_artifact_id"),
            v("arched-lunar-habitat:spatial-intent"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(editable_portable, "transform"), "parent_representation"),
            v("spatial-intent"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(editable_portable, "transform"), "parent_digest"),
            prop(prop(a, "input"), "digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(manufacturing_portable, "transform"), "parent_digest"),
            prop(prop(engineering_portable, "manifest"), "digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(manufacturing_portable, "transform"), "lineage_relation"),
            v("manufacturing-derived-from"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(manufacturing_portable, "manifest"), "claim_ceiling"),
            v("digital-artifact"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(
              prop(
                prop(manufacturing_portable, "manifest"),
                "forbidden_consumers",
              ),
              "includes",
              [v("fabrication-execution")],
            ),
          ])
        })
        |> ignore
        let summary : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "join",
                [k_repo.val, v("evidence/qualification-summary.json")],
              ),
              v("utf8"),
            ])
          }),
        ])
        for report in entries(sequence([a, b])) {
          let expected : V = @host.checked(() => {
            call(prop(summary, "experiments"), "find", [
              v(fn(item : V) -> V {
                return v(
                  same(
                    prop(item, "planId"),
                    prop(prop(report, "input"), "planId"),
                  ),
                )
              }),
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              expected,
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(expected, "inputDigest"),
              prop(prop(report, "input"), "digest"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(expected, "operationCount"),
              prop(prop(report, "output"), "operationCount"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(expected, "accepted"),
              prop(prop(report, "output"), "accepted"),
            ])
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("weak plans cannot advance to modeling"),
    v(fn() -> V {
      for
        element_14345 in entries(
          sequence([
            sequence([
              v(fn(plan : V) -> V {
                call(global_value("Reflect"), "deleteProperty", [
                  plan,
                  v("scaleEvidence"),
                ])
                |> ignore
                undef()
              }),
              v("missing-scale-evidence"),
            ]),
            sequence([
              v(fn(plan : V) -> V {
                call(global_value("Reflect"), "deleteProperty", [
                  plan,
                  v("unknowns"),
                ])
                |> ignore
                undef()
              }),
              v("implicit-unknowns"),
            ]),
            sequence([
              v(fn(plan : V) -> V {
                put(
                  plan,
                  "components",
                  sequence([lookup(prop(plan, "components"), v(0))]),
                )
                |> ignore
                undef()
              }),
              v("weak-spatial-intent"),
            ]),
            sequence([
              v(fn(plan : V) -> V {
                put(
                  lookup(prop(plan, "components"), v(1)),
                  "id",
                  prop(lookup(prop(plan, "components"), v(0)), "id"),
                )
                |> ignore
                undef()
              }),
              v("duplicate-object"),
            ]),
            sequence([
              v(fn(plan : V) -> V {
                put(
                  lookup(prop(plan, "components"), v(0)),
                  "kind",
                  v("arbitrary-script"),
                )
                |> ignore
                undef()
              }),
              v("unsupported-primitive"),
            ]),
          ]),
        ) {
        let group_14345 : V = element_14345
        let mutation : V = opt(group_14345, "0")
        let code : V = opt(group_14345, "1")
        let plan : V = obj([
          ("schema", v("moonmold-building-plan-v1")),
          ("recordedAt", v("2026-07-13T00:00:00Z")),
          ("scaleEvidence", obj([("source", v("declared"))])),
          ("unknowns", sequence([])),
          (
            "components",
            sequence([
              obj([
                ("id", v("a")),
                ("kind", v("box")),
                ("position", obj([])),
                ("materialId", v("m")),
              ]),
              obj([
                ("id", v("b")),
                ("kind", v("box")),
                ("position", obj([])),
                ("materialId", v("m")),
              ]),
            ]),
          ),
        ])
        invoke(mutation, [plan]) |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_6"), "validateBuildingPlan"),
              [plan],
            )
          }),
          obj([("code", code)]),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("image reference intake separates pixels, scale, estimates and unknowns"),
    v(fn() -> V {
      promise(() => {
        let plan_path : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
            k_repo.val,
            v("fixtures/city-hall-image-referenced.json"),
          ])
        })
        let output_root : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
            k_tmp.val,
            v("image-reference-experiment"),
          ])
        })
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
            output_root,
            obj([("recursive", v(true)), ("force", v(true))]),
          ])
        })
        |> ignore
        let report : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_6"), "runBuildingExperiment"),
            [obj([("inputPath", plan_path), ("outputRoot", output_root)])],
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(report, "output"), "accepted"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(report, "input"), "verifiedReferences"), "length"),
            v(1),
          ])
        })
        |> ignore
        let reference : V = lookup(
          prop(prop(report, "input"), "verifiedReferences"),
          v(0),
        )
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(reference, "suppliedScale"), "derivedFromPixels"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(scalar(prop(reference, "observedCues"), "length") > 0.0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(scalar(prop(reference, "estimates"), "length") > 0.0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(scalar(prop(reference, "occlusions"), "length") > 0.0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(scalar(prop(reference, "unknowns"), "length") > 0.0),
          ])
        })
        |> ignore
        let original : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              plan_path,
              v("utf8"),
            ])
          }),
        ])
        for
          mutate in entries(
            sequence([
              v(fn(plan : V) -> V {
                put(prop(plan, "referenceBundle"), "observedCues", sequence([]))
                |> ignore
                undef()
              }),
              v(fn(plan : V) -> V {
                put(prop(plan, "referenceBundle"), "occlusions", sequence([]))
                |> ignore
                undef()
              }),
              v(fn(plan : V) -> V {
                put(prop(plan, "referenceBundle"), "unknowns", sequence([]))
                |> ignore
                undef()
              }),
              v(fn(plan : V) -> V {
                put(
                  prop(prop(plan, "referenceBundle"), "suppliedScale"),
                  "derivedFromPixels",
                  v(true),
                )
                |> ignore
                undef()
              }),
              v(fn(plan : V) -> V {
                put(prop(plan, "scaleEvidence"), "valueMm", v(9000)) |> ignore
                undef()
              }),
            ]),
          ) {
          let candidate : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [original])
          })
          @host.checked(() => invoke(mutate, [candidate])) |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "validateBuildingPlan",
                    ),
                    [candidate],
                  )
                }),
                prop(prop(api_bindings, "dependency_8"), "AdapterRejection"),
              ],
            )
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("a symlinked output leaf cannot be overwritten"),
    v(fn(t : V) -> V {
      promise(() => {
        let directory : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
            k_tmp.val,
            v("symlink-test"),
          ])
        })
        call(t, "after", [
          v(fn() -> V {
            promise(() => {
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
                  directory,
                  obj([("recursive", v(true)), ("force", v(true))]),
                ])
              })
              |> ignore
              undef()
            })
          }),
        ])
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
            directory,
            obj([("recursive", v(true)), ("force", v(true))]),
          ])
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
            directory,
            obj([("recursive", v(true))]),
          ])
        })
        |> ignore
        let outside : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
            k_tmp.val,
            v("outside-target.json"),
          ])
        })
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
            outside,
            obj([("force", v(true))]),
          ])
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "symlink"), [
            outside,
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              directory,
              v("engineering.moonmold.json"),
            ]),
          ])
        })
        |> ignore
        let runtime : V = @host.checked(() => {
          make(
            prop(prop(api_bindings, "dependency_9"), "SemanticAdapterRuntime"),
            [],
          )
        })
        wait(() => call(runtime, "execute", [envelope(runtime, undef())]))
        |> ignore
        wait(() => {
          reject_code(
            call(runtime, "execute", [
              envelope(
                runtime,
                obj([
                  ("requestId", v("request-symlink")),
                  ("idempotencyKey", v("key-symlink")),
                  ("method", v("representation.export")),
                  (
                    "params",
                    obj([
                      ("representation", v("engineering")),
                      (
                        "outputPath",
                        call(
                          prop(prop(api_bindings, "dependency_3"), "default"),
                          "join",
                          [directory, v("engineering.moonmold.json")],
                        ),
                      ),
                    ]),
                  ),
                ]),
              ),
            ]),
            v("immutable-output-conflict"),
          )
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("CLI rejection is visible to shell automation"),
    v(fn() -> V {
      let result_value : V = invoke(
        prop(prop(api_bindings, "dependency_1"), "spawnSync"),
        [
          prop(global_value("process"), "execPath"),
          sequence([
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              k_repo.val,
              v("bin/moonmold.mjs"),
            ]),
            v("build"),
            v("--input"),
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              k_repo.val,
              v("fixtures/does-not-exist.json"),
            ]),
            v("--output"),
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              k_tmp.val,
              v("negative-cli"),
            ]),
          ]),
          obj([("encoding", v("utf8"))]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "notEqual", [
        prop(result_value, "status"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(
          call(global_value("JSON"), "parse", [prop(result_value, "stderr")]),
          "accepted",
        ),
        v(false),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v(
      "a symlinked output directory cannot redirect writes outside the workspace",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let directory : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
            k_tmp.val,
            v("symlink-parent-test"),
          ])
        })
        call(t, "after", [
          v(fn() -> V {
            promise(() => {
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
                  directory,
                  obj([("recursive", v(true)), ("force", v(true))]),
                ])
              })
              |> ignore
              undef()
            })
          }),
        ])
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
            directory,
            obj([("recursive", v(true)), ("force", v(true))]),
          ])
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
            directory,
            obj([("recursive", v(true))]),
          ])
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "symlink"), [
            v("/tmp/moonmold-forbidden-target"),
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              directory,
              v("redirect"),
            ]),
          ])
        })
        |> ignore
        let runtime : V = @host.checked(() => {
          make(
            prop(prop(api_bindings, "dependency_9"), "SemanticAdapterRuntime"),
            [],
          )
        })
        wait(() => call(runtime, "execute", [envelope(runtime, undef())]))
        |> ignore
        wait(() => {
          reject_code(
            call(runtime, "execute", [
              envelope(
                runtime,
                obj([
                  ("requestId", v("request-symlink-parent")),
                  ("idempotencyKey", v("key-symlink-parent")),
                  ("method", v("representation.export")),
                  (
                    "params",
                    obj([
                      ("representation", v("engineering")),
                      (
                        "outputPath",
                        call(
                          prop(prop(api_bindings, "dependency_3"), "default"),
                          "join",
                          [
                            directory,
                            v("redirect"),
                            v("engineering.moonmold.json"),
                          ],
                        ),
                      ),
                    ]),
                  ),
                ]),
              ),
            ]),
            v("workspace-boundary"),
          )
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
