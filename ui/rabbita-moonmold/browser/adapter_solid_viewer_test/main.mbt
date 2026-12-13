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
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  then_value,
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let scene : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  scene.val = v(fn() -> V {
    return obj([
      (
        "vertices",
        sequence([
          sequence([v(1000000000.0), v(0), v(0)]),
          sequence([combine(v(1000000000.0), v(2)), v(0), v(0)]),
          sequence([v(1000000000.0), v(3), v(0)]),
          sequence([v(1000000000.0), v(0), v(4)]),
        ]),
      ),
      (
        "triangles",
        sequence([sequence([v(0), v(1), v(2)]), sequence([v(0), v(3), v(1)])]),
      ),
      (
        "parts",
        sequence([
          obj([
            ("id", v("source-chunk-1")),
            ("source_name", v("same-source")),
            ("triangle_range", obj([("start", v(0)), ("count", v(1))])),
          ]),
          obj([
            ("id", v("source-chunk-2")),
            ("source_name", v("same-source")),
            ("triangle_range", obj([("start", v(1)), ("count", v(1))])),
          ]),
        ]),
      ),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "solid presentation normalizes before float32 conversion, preserves source data and keeps source chunks together",
    ),
    v(fn() -> V {
      let input : V = invoke(scene.val, [])
      let before : V = call(global_value("JSON"), "stringify", [input])
      call(prop(input, "vertices"), "forEach", [
        prop(global_value("Object"), "freeze"),
      ])
      |> ignore
      call(prop(input, "triangles"), "forEach", [
        prop(global_value("Object"), "freeze"),
      ])
      |> ignore
      let output : V = invoke(
        prop(prop(api_bindings, "dependency_5"), "prepareScene"),
        [input],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        call(global_value("JSON"), "stringify", [input]),
        before,
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        prop(output, "bounds"),
        obj([
          ("min", sequence([v(1000000000.0), v(0), v(0)])),
          ("max", sequence([combine(v(1000000000.0), v(2)), v(3), v(4)])),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        call(prop(lookup(prop(output, "meshes"), v(0)), "positions"), "every", [
          prop(global_value("Number"), "isFinite"),
        ]),
      ])
      |> ignore
      call(
        prop(prop(api_bindings, "dependency_0"), "default"),
        "notDeepEqual",
        [
          sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  call(
                    prop(lookup(prop(output, "meshes"), v(0)), "positions"),
                    "slice",
                    [v(0), v(3)],
                  ),
                ]),
              ),
            ]).cast(),
          ),
          sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  call(
                    prop(lookup(prop(output, "meshes"), v(0)), "positions"),
                    "slice",
                    [v(3), v(6)],
                  ),
                ]),
              ),
            ]).cast(),
          ),
        ],
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        prop(lookup(prop(output, "meshes"), v(0)), "groupCenter"),
        prop(lookup(prop(output, "meshes"), v(1)), "groupCenter"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(lookup(prop(output, "meshes"), v(0)), "color"),
        prop(lookup(prop(output, "meshes"), v(1)), "color"),
      ])
      |> ignore
      for m in entries(prop(output, "meshes")) {
        for i = v(0)
            truthy(v(number(i) < scalar(prop(m, "normals"), "length")))
            i = combine(i, v(3)) {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              number(
                call(global_value("Math"), "abs", [
                  v(
                    number(
                      call(
                        global_value("Math"),
                        "hypot",
                        spread([
                          v(
                            call(global_value("Array"), "from", [
                              call(prop(m, "normals"), "slice", [
                                i,
                                combine(i, v(3)),
                              ]),
                            ]),
                          ),
                        ]).cast(),
                      ),
                    ) -
                    1.0,
                  ),
                ]),
              ) <
              0.000001,
            ),
          ])
          |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "bad mesh references reject usefully and an empty scene is a distinct state",
    ),
    v(fn() -> V {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_5"), "prepareScene"), [
          absent,
        ]),
        absent,
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        invoke(prop(prop(api_bindings, "dependency_5"), "prepareScene"), [
          obj([("vertices", sequence([])), ("triangles", sequence([]))]),
        ]),
        absent,
      ])
      |> ignore
      let input : V = invoke(scene.val, [])
      put(lookup(prop(input, "triangles"), v(0)), string(v(0)), v(999))
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_5"), "prepareScene"),
            [input],
          )
        }),
        make(global_value("RegExp"), [v("Invalid preview triangle"), v("")]),
      ])
      |> ignore
      let points : V = invoke(scene.val, [])
      put(
        lookup(prop(points, "vertices"), v(0)),
        string(v(0)),
        global_value("NaN"),
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_5"), "prepareScene"),
            [points],
          )
        }),
        make(global_value("RegExp"), [v("Invalid preview coordinates"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "orbit completes multiple full turns, all named views and extreme zoom stay finite",
    ),
    v(fn() -> V {
      let camera : V = make(
        prop(prop(api_bindings, "dependency_5"), "OrbitCamera"),
        [],
      )
      call(camera, "orbit", [v(10000), v(10000)]) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(call(global_value("Math"), "abs", [prop(camera, "yaw")])) >
          number(prop(global_value("Math"), "PI")) * 2.0,
        ),
      ])
      |> ignore
      for
        name in entries(
          sequence([
            v("front"),
            v("back"),
            v("right"),
            v("left"),
            v("top"),
            v("bottom"),
            v("iso"),
          ]),
        ) {
        call(camera, "view", [name]) |> ignore
        for delta in entries(sequence([v(1000000000.0), v(-1000000000.0)])) {
          call(camera, "zoom", [delta]) |> ignore
          call(camera, "move", [v(100), v(-100.0), v(400)]) |> ignore
          let m : V = call(camera, "matrices", [v(0.2)])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(
              sequence(
                spread([
                  v(call(global_value("Array"), "from", [prop(m, "view")])),
                  v(
                    call(global_value("Array"), "from", [prop(m, "projection")]),
                  ),
                ]).cast(),
              ),
              "every",
              [prop(global_value("Number"), "isFinite")],
            ),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            then_value(v(number(prop(camera, "distance")) >= 0.25), () => {
              v(number(prop(camera, "distance")) <= 40.0)
            }),
          ])
          |> ignore
        }
      }
      call(camera, "reset", []) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        prop(camera, "pan"),
        sequence([v(0), v(0)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(camera, "distance"),
        v(4.2),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "camera and visibility changes reuse GPU geometry and release old buffers on a new scene",
    ),
    v(fn(t : V) -> V {
      let mut uploads : V = v(0)
      let mut deletes : V = v(0)
      let mut draws : V = v(0)
      let mut frames : V = sequence([])
      let raf : V = call(global_value("Object"), "getOwnPropertyDescriptor", [
        global_value("globalThis"),
        v("requestAnimationFrame"),
      ])
      let caf : V = call(global_value("Object"), "getOwnPropertyDescriptor", [
        global_value("globalThis"),
        v("cancelAnimationFrame"),
      ])
      put(
        global_value("globalThis"),
        "requestAnimationFrame",
        v(fn(fn_value : V) -> V {
          call(frames, "push", [fn_value]) |> ignore
          return prop(frames, "length")
        }),
      )
      |> ignore
      put(
        global_value("globalThis"),
        "cancelAnimationFrame",
        v(fn() -> V { undef() }),
      )
      |> ignore
      call(t, "after", [
        v(fn() -> V {
          if truthy(raf) {
            call(global_value("Object"), "defineProperty", [
              global_value("globalThis"),
              v("requestAnimationFrame"),
              raf,
            ])
            |> ignore
          } else {
            call(global_value("Reflect"), "deleteProperty", [
              global_value("globalThis"),
              v("requestAnimationFrame"),
            ])
            |> ignore
          }
          if truthy(caf) {
            call(global_value("Object"), "defineProperty", [
              global_value("globalThis"),
              v("cancelAnimationFrame"),
              caf,
            ])
            |> ignore
          } else {
            call(global_value("Reflect"), "deleteProperty", [
              global_value("globalThis"),
              v("cancelAnimationFrame"),
            ])
            |> ignore
          }
          undef()
        }),
      ])
      |> ignore
      let gl : V = obj([
        ("VERTEX_SHADER", v(1)),
        ("FRAGMENT_SHADER", v(2)),
        ("COMPILE_STATUS", v(3)),
        ("LINK_STATUS", v(4)),
        ("ARRAY_BUFFER", v(5)),
        ("STATIC_DRAW", v(6)),
        ("COLOR_BUFFER_BIT", v(1)),
        ("DEPTH_BUFFER_BIT", v(2)),
        ("DEPTH_TEST", v(7)),
        ("CULL_FACE", v(8)),
        ("FLOAT", v(9)),
        ("TRIANGLES", v(10)),
        ("createShader", v(fn() -> V { return obj([]) })),
        ("shaderSource", v(fn() -> V { undef() })),
        ("compileShader", v(fn() -> V { undef() })),
        ("getShaderParameter", v(fn() -> V { return v(true) })),
        ("deleteShader", v(fn() -> V { undef() })),
        ("createProgram", v(fn() -> V { return obj([]) })),
        ("attachShader", v(fn() -> V { undef() })),
        ("linkProgram", v(fn() -> V { undef() })),
        ("getProgramParameter", v(fn() -> V { return v(true) })),
        ("getAttribLocation", v(fn() -> V { return v(0) })),
        ("getUniformLocation", v(fn() -> V { return obj([]) })),
        ("createBuffer", v(fn() -> V { return obj([]) })),
        ("bindBuffer", v(fn() -> V { undef() })),
        (
          "bufferData",
          v(fn() -> V {
            ({
              let prior = uploads
              ({
                uploads = combine(uploads, v(1))
                uploads
              })
              |> ignore
              prior
            })
            |> ignore
            undef()
          }),
        ),
        (
          "deleteBuffer",
          v(fn() -> V {
            ({
              let prior = deletes
              ({
                deletes = combine(deletes, v(1))
                deletes
              })
              |> ignore
              prior
            })
            |> ignore
            undef()
          }),
        ),
        ("viewport", v(fn() -> V { undef() })),
        ("clearColor", v(fn() -> V { undef() })),
        ("clear", v(fn() -> V { undef() })),
        ("enable", v(fn() -> V { undef() })),
        ("disable", v(fn() -> V { undef() })),
        ("useProgram", v(fn() -> V { undef() })),
        ("uniformMatrix4fv", v(fn() -> V { undef() })),
        ("enableVertexAttribArray", v(fn() -> V { undef() })),
        ("vertexAttribPointer", v(fn() -> V { undef() })),
        ("uniform3fv", v(fn() -> V { undef() })),
        (
          "drawArrays",
          v(fn() -> V {
            ({
              let prior = draws
              ({
                draws = combine(draws, v(1))
                draws
              })
              |> ignore
              prior
            })
            |> ignore
            undef()
          }),
        ),
        ("deleteProgram", v(fn() -> V { undef() })),
      ])
      let canvas : V = obj([
        ("clientWidth", v(800)),
        ("clientHeight", v(500)),
        ("dataset", obj([])),
        ("getContext", v(fn() -> V { return gl })),
        ("addEventListener", v(fn() -> V { undef() })),
        ("removeEventListener", v(fn() -> V { undef() })),
      ])
      let viewer : V = make(
        prop(prop(api_bindings, "dependency_5"), "SolidViewer"),
        [canvas],
      )
      let flush : V = v(fn() -> V {
        let current_value : V = frames
        ({
          frames = sequence([])
          frames
        })
        |> ignore
        for fn_value in entries(current_value) {
          invoke(fn_value, []) |> ignore
        }
        undef()
      })
      let input : V = invoke(scene.val, [])
      let before : V = call(global_value("JSON"), "stringify", [input])
      call(viewer, "setScene", [input]) |> ignore
      invoke(flush, []) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        uploads,
        v(4),
      ])
      |> ignore
      for i = v(0); truthy(v(number(i) < 30.0)); i = v(number(i) + 1.0) {
        call(prop(viewer, "camera"), "orbit", [v(30), v(2)]) |> ignore
        call(prop(viewer, "camera"), "zoom", [v(number(i) - 15.0)]) |> ignore
        call(viewer, "setScene", [input, v("source-chunk-1")]) |> ignore
        call(viewer, "setVisibility", [
          sequence([v("source-chunk-2")]),
          v(same(v(number(i).mod(2.0)), v(0))),
        ])
        |> ignore
        call(viewer, "setExplode", [v(0.5)]) |> ignore
        invoke(flush, []) |> ignore
      }
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        uploads,
        v(4),
        v("orbit must update uniforms, not upload the mesh every frame"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(number(draws) > 30.0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        call(global_value("JSON"), "stringify", [input]),
        before,
      ])
      |> ignore
      call(viewer, "setScene", [merge([obj([]), input, obj([])])]) |> ignore
      invoke(flush, []) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        uploads,
        v(8),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        deletes,
        v(4),
      ])
      |> ignore
      call(viewer, "dispose", []) |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        deletes,
        v(8),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "operator home opens the model workspace and serves only local viewer assets with correct media types",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let root : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "fileURLToPath"), [
            make(global_value("URL"), [
              v("../evidence/generated/"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
          ])
        })
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
            root,
            obj([("recursive", v(true))]),
          ])
        })
        |> ignore
        let workspace : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
            call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
              root,
              v("workbench-test-"),
            ]),
          ])
        })
        let server : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_6"), "createOperatorServer"),
            [obj([("workspaceRoot", workspace)])],
          )
        })
        wait(() => {
          make(global_value("Promise"), [
            v(fn(resolve : V) -> V {
              return call(server, "listen", [v(0), v("127.0.0.1"), resolve])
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
                invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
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
        let home : V = wait(() => invoke(global_value("fetch"), [base]))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(home, "status"),
            v(200),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
          wait(() => call(home, "text", [])),
          make(global_value("RegExp"), [v("data-workbench=\"layout\""), v("")]),
        ])
        |> ignore
        for
          element_6569 in entries(
            sequence([
              sequence([v("workbench.mjs"), v("text/javascript")]),
              sequence([v("solid-viewer.mjs"), v("text/javascript")]),
              sequence([v("workbench.css"), v("text/css")]),
              sequence([v("icons/package.svg"), v("image/svg+xml")]),
            ]),
          ) {
          let group_6569 : V = element_6569
          let file : V = opt(group_6569, "0")
          let type_value : V = opt(group_6569, "1")
          let r : V = wait(() => {
            invoke(global_value("fetch"), [
              v(string(base) + "/workbench/" + string(file)),
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(r, "status"),
              v(200),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              call(
                call(prop(r, "headers"), "get", [v("content-type")]),
                "startsWith",
                [type_value],
              ),
            ])
          })
          |> ignore
        }
        let escape : V = wait(() => {
          invoke(global_value("fetch"), [
            v(string(base) + "/workbench/%2e%2e%2fAGENTS.md"),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              call(prop(escape, "headers"), "get", [v("content-type")]),
              v("text/markdown"),
            ],
          )
        })
        |> ignore
        call(
          prop(prop(api_bindings, "dependency_0"), "default"),
          "doesNotMatch",
          [
            wait(() => call(escape, "text", [])),
            make(global_value("RegExp"), [v("# MoonMold Agent Guide"), v("")]),
          ],
        )
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
