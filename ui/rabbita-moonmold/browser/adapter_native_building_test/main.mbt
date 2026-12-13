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
  number,
  combine,
  obj,
  merge,
  sequence,
  entries,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
let root : Ref[V] = Ref(undef())

///|
let fixture : Ref[V] = Ref(undef())

///|
fn workspace_for(t : V, name : V) -> V {
  promise(() => {
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
        call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
          root.val,
          v(".tmp"),
        ]),
        obj([("recursive", v(true))]),
      ])
    })
    |> ignore
    let workspace : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
          root.val,
          v(".tmp/native-building-"),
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
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
        call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
          workspace,
          v("inputs"),
        ]),
      ])
    })
    |> ignore
    ({
      let pending_item = invoke(
        prop(prop(api_bindings, "dependency_2"), "writeFile"),
        [
          call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
            workspace,
            v("inputs/plan.json"),
          ]),
          call(global_value("JSON"), "stringify", [
            wait(() => invoke(fixture.val, [name])),
          ]),
        ],
      )
      wait(() => pending_item)
    })
    |> ignore
    return workspace
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  root.val = invoke(prop(prop(api_bindings, "dependency_4"), "fileURLToPath"), [
    make(global_value("URL"), [
      v("../"),
      prop(prop(api_bindings, "meta"), "url"),
    ]),
  ])
  fixture.val = v(fn(name : V) -> V {
    promise(() => {
      return call(global_value("JSON"), "parse", [
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              root.val,
              v("fixtures"),
              combine(name, v(".json")),
            ]),
          ])
        }),
      ])
    })
  })
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v(
      "native plan compiler preserves the primitive schema and supplied dimensions",
    ),
    v(fn() -> V {
      promise(() => {
        let plan : V = wait(() => invoke(fixture.val, [v("primitive-pair")]))
        let scene : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_9"), "compileNativeScene"),
            [plan],
          )
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(lookup(prop(scene, "objects"), v(0)), "shape"), v(2)),
              sequence([v("Box"), v(2000), v(1200), v(500)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_9"), "compileNativeScene"),
                [merge([obj([]), plan, obj([("script", v("unsupported"))])])],
              )
            }),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(
            prop(lookup(prop(plan, "components"), v(0)), "dimensions"),
            "widthMm",
            v(-1.0),
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_9"), "compileNativeScene"),
                [plan],
              )
            }),
          ])
        })
        |> ignore
        let photo : V = wait(() => {
          invoke(fixture.val, [v("city-hall-image-referenced")])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                invoke(
                  prop(prop(api_bindings, "dependency_9"), "compileNativeScene"),
                  [photo],
                ),
                "objects",
              ),
              "length",
            ),
            v(7),
          ])
        })
        |> ignore
        let bad : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [photo])
        })
        @host.checked(() => {
          put(prop(bad, "referenceBundle"), "script", v("unsupported"))
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_9"), "compileNativeScene"),
                [bad],
              )
            }),
          ])
        })
        |> ignore
        let unrelated : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [photo])
        })
        @host.checked(() => {
          put(
            lookup(prop(unrelated, "referenceProvenance"), v(0)),
            "source",
            v("moonsuite-input://../outside"),
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_9"), "compileNativeScene"),
                [unrelated],
              )
            }),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(prop(photo, "scaleEvidence"), "derivedFromPixels", v(true))
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_9"), "compileNativeScene"),
                [photo],
              )
            }),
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
      "ordinary build defaults to native evidence and reference output requires an explicit command",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace : V = wait(() => workspace_for(t, v("primitive-pair")))
        let build : V = v(fn(command : V, output : V) -> V {
          return call(global_value("JSON"), "parse", [
            invoke(prop(prop(api_bindings, "dependency_1"), "execFileSync"), [
              prop(global_value("process"), "execPath"),
              sequence([
                call(
                  prop(prop(api_bindings, "dependency_3"), "default"),
                  "join",
                  [root.val, v("bin/moonmold.mjs")],
                ),
                command,
                v("--workspace-root"),
                workspace,
                v("--input"),
                call(
                  prop(prop(api_bindings, "dependency_3"), "default"),
                  "join",
                  [workspace, v("inputs/plan.json")],
                ),
                v("--output"),
                call(
                  prop(prop(api_bindings, "dependency_3"), "default"),
                  "join",
                  [workspace, output],
                ),
              ]),
              obj([("encoding", v("utf8"))]),
            ]),
          ])
        })
        let receipt : V = @host.checked(() => {
          invoke(build, [v("build"), v("default")])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(receipt, "evidenceClass"),
            v("native-cad"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(receipt, "outputs"), "includes", [v("model.3mf")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(prop(receipt, "outputs"), "includes", [v("model.blend")]),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(build, [v("native-build"), v("default")]), "outcome"),
            v("idempotent-no-op"),
          ])
        })
        |> ignore
        let reference : V = @host.checked(() => {
          invoke(build, [v("reference-build"), v("fixture")])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(reference, "accepted"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(reference, "procedureId"),
            v("parametric-building-from-explicit-spatial-intent-v1"),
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
      "native GLB and STL reopen as matching Z-up mm assemblies and immutable replay checks bytes",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace_root : V = wait(() => workspace_for(t, v("habitat-a")))
        let args : V = obj([
          ("workspaceRoot", workspace_root),
          ("inputPath", v("inputs/plan.json")),
          ("outputRoot", v("output")),
        ])
        let out_value : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
            workspace_root,
            prop(args, "outputRoot"),
          ])
        })
        let evidence : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_9"), "runNativeBuilding"),
            [args],
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(evidence, "evidenceClass"),
            v("native-cad"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(evidence, "blenderEvidence"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(evidence, "physicalEffects"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(evidence, "manufacturingAuthority"),
            v(false),
          ])
        })
        |> ignore
        let scene : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "jsonAt"), [
            out_value,
            v("model.scene.json"),
          ])
        })
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          scene,
          invoke(
            prop(prop(api_bindings, "dependency_9"), "compileNativeScene"),
            [wait(() => invoke(fixture.val, [v("habitat-a")]))],
          ),
        ])
        |> ignore
        let report : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "jsonAt"), [
            out_value,
            v("scene-manifest.json"),
          ])
        })
        for
          element_3833 in entries(
            sequence([
              sequence([v("glb"), v("m")]),
              sequence([v("stl"), v("mm")]),
            ]),
          ) {
          let group_3833 : V = element_3833
          let input_format : V = opt(group_3833, "0")
          let units : V = opt(group_3833, "1")
          let data_base64 : V = call(
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                call(
                  prop(prop(api_bindings, "dependency_3"), "default"),
                  "join",
                  [out_value, combine(v("model."), input_format)],
                ),
              ])
            }),
            "toString",
            [v("base64")],
          )
          let mesh : V = @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_10"), "importReferenceMesh"),
              [
                obj([
                  ("input_format", input_format),
                  ("units", units),
                  ("data_base64", data_base64),
                ]),
              ],
            )
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(mesh, "triangle_count"),
              call(prop(report, "objects"), "reduce", [
                v(fn(sum : V, row : V) -> V {
                  return combine(sum, prop(row, "triangles"))
                }),
                v(0),
              ]),
            ])
          })
          |> ignore
          for key in entries(sequence([v("min"), v("max")])) {
            for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "ok",
                  [
                    v(
                      number(
                        call(global_value("Math"), "abs", [
                          v(
                            number(lookup(lookup(prop(mesh, "bounds"), key), i)) -
                            number(
                              lookup(lookup(prop(report, "bounds_mm"), key), i),
                            ),
                          ),
                        ]),
                      ) <
                      0.001,
                    ),
                  ],
                )
              })
              |> ignore
            }
          }
        }
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_9"), "runNativeBuilding"),
                [args],
              )
            }),
            "outcome",
          ),
          v("idempotent-no-op"),
        ])
        |> ignore
        let png : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              out_value,
              v("render.png"),
            ]),
          ])
        })
        @host.checked(() => {
          put(
            png,
            string(v(128)),
            v(number(lookup(png, v(128))).to_int() ^ number(v(1)).to_int()),
          )
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              out_value,
              v("render.png"),
            ]),
            png,
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_9"), "runNativeBuilding"),
              [args],
            ),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "rejects", [
            invoke(
              prop(prop(api_bindings, "dependency_9"), "runNativeBuilding"),
              [merge([obj([]), args, obj([("outputRoot", v("../outside"))])])],
            ),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v("MCP native building returns a real CAD receipt and rejects extra fields"),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace_root : V = wait(() => workspace_for(t, v("tower-b")))
        let handle : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "createMcpHandler"), [])
        })
        let request : V = obj([
          ("jsonrpc", v("2.0")),
          ("id", v(23)),
          ("method", v("tools/call")),
          (
            "params",
            obj([
              ("name", v("moonmold_native_building")),
              (
                "arguments",
                obj([
                  ("workspaceRoot", workspace_root),
                  ("inputPath", v("inputs/plan.json")),
                  ("outputRoot", v("output")),
                  ("timeoutMs", v(120000)),
                  ("requestId", v("t1")),
                  ("idempotencyKey", v("t1")),
                  ("authority", v("workspace-mutation")),
                ]),
              ),
            ]),
          ),
        ])
        let response : V = wait(() => invoke(handle, [request]))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            opt(prop(response, "result"), "isError"),
            v(false),
            call(global_value("JSON"), "stringify", [prop(response, "error")]),
          ])
        })
        |> ignore
        let evidence : V = prop(
          prop(prop(response, "result"), "structuredContent"),
          "evidence",
        )
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(evidence, "evidenceClass"),
            v("native-cad"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              number(
                prop(lookup(prop(evidence, "outputs"), v("model.3mf")), "size"),
              ) >
              64.0,
            ),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(
            prop(prop(request, "params"), "arguments"),
            "script",
            v("unsupported"),
          )
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
          prop(wait(() => invoke(handle, [request])), "error"),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
    v(
      "Flow binds native execution, replay and attestation to immutable input and output bytes",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace : V = wait(() => workspace_for(t, v("primitive-pair")))
        let request : V = merge([
          obj([]),
          wait(() => invoke(fixture.val, [v("primitive-flow-request")])),
          obj([
            ("operation", v("native-building")),
            ("input_contracts", sequence([v("moonmold-building-plan-v1")])),
            (
              "output_contracts",
              sequence([v("moonmold.native-building-result.v1")]),
            ),
            (
              "input_digest",
              wait(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_7"), "artifactDigest"),
                  [workspace, sequence([v("inputs/plan.json")])],
                )
              }),
            ),
          ]),
        ])
        let args : V = obj([
          ("workspace", workspace),
          ("requestRef", v("request.json")),
          ("resultRef", v("result.json")),
          ("draftRef", v("draft.json")),
          ("attestorId", v("moonmold-native-cad-v1")),
          ("attestationRef", v("attestation.json")),
          ("finalRef", v("final.json")),
        ])
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              workspace,
              prop(args, "requestRef"),
            ]),
            call(global_value("JSON"), "stringify", [request]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_6"), "attestFlow"), [
              args,
            ]),
          ])
        })
        |> ignore
        let first : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "executeFlow"), [args])
        })
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_6"), "executeFlow"), [
              args,
            ])
          }),
          first,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_6"), "attestFlow"), [
                args,
              ])
            }),
            "accepted",
          ),
          v(true),
        ])
        |> ignore
        let draft : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "jsonAt"), [
            workspace,
            prop(args, "draftRef"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(draft, "blender_evidence"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(draft, "claim_ceiling"),
            v("digital-artifact"),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_7"), "jsonAt"), [
              workspace,
              prop(args, "finalRef"),
            ])
          }),
          draft,
        ])
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              workspace,
              prop(args, "draftRef"),
            ]),
            call(global_value("JSON"), "stringify", [
              merge([obj([]), draft, obj([("physical_effects", v(true))])]),
            ]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_6"), "attestFlow"), [
              args,
            ]),
          ])
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              workspace,
              prop(args, "draftRef"),
            ]),
            call(global_value("JSON"), "stringify", [draft]),
          ])
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              workspace,
              prop(draft, "presentation_ref"),
            ]),
            v("tampered"),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_6"), "executeFlow"), [
              args,
            ]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_6"), "attestFlow"), [
              args,
            ]),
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
