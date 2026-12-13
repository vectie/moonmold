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
  truthy,
  string,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  coalesce,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
let sample : Ref[V] = Ref(undef())

///|
let triangle : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    sample.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
        make(global_value("URL"), [
          v("../fixtures/reference-tetrahedron.obj"),
          prop(prop(api_bindings, "meta"), "url"),
        ]),
        v("utf8"),
      ])
    })
    triangle.val = v("v 0 0 0\nv 1 0 0\nv 0 1 0\nf 1 2 3\n")
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
        v(
          "OBJ sample imports dimensions, identity, winding and downloadable siblings",
        ),
        v(fn() -> V {
          let mesh : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "importReferenceMesh"),
            [obj([("text", sample.val), ("units", v("cm"))])],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(mesh, "bounds"),
              obj([
                ("min", sequence([v(0), v(0), v(0)])),
                ("max", sequence([v(20), v(30), v(40)])),
                ("size", sequence([v(20), v(30), v(40)])),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "triangle_count"),
            v(4),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(mesh, "triangles"), v(0)),
              sequence([v(0), v(2), v(1)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(mesh, "losses"), sequence([])],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(mesh, "obj_parts"), v(0)), "name"),
            v("sample-tetrahedron"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "representation"),
            v("reference-set"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(mesh, "source_sha256"),
            make(global_value("RegExp"), [v("^[a-f0-9]{64}$"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              coalesce(
                call(prop(prop(mesh, "exports"), "stl"), "match", [
                  make(global_value("RegExp"), [v("facet normal"), v("g")]),
                ]),
                () => sequence([]),
              ),
              "length",
            ),
            v(4),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(mesh, "exports"), "stl"),
            make(global_value("RegExp"), [v("vertex 0 0 40"), v("")]),
          ])
          |> ignore
          let roundtrip : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "importReferenceMesh"),
            [
              obj([
                ("text", prop(prop(mesh, "exports"), "obj")),
                ("units", v("mm")),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(roundtrip, "vertices"), prop(mesh, "vertices")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(roundtrip, "triangles"), prop(mesh, "triangles")],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
        v("convex quad, relative indices, texture and normal references"),
        v(fn() -> V {
          let mesh : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "importReferenceMesh"),
            [
              obj([
                (
                  "text",
                  v(
                    "v 0 0 0\nv 1 0 0\nv 1 1 0\nv 0 1 0\nvt 0 0\nvn 0 0 1\nf -4/1/1 -3/1/1 -2/1/1 -1/1/1",
                  ),
                ),
                ("units", v("in")),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(mesh, "triangles"),
              sequence([
                sequence([v(0), v(1), v(2)]),
                sequence([v(0), v(2), v(3)]),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(mesh, "bounds"), "size"),
              sequence([v(25.4), v(25.4), v(0)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(mesh, "losses"),
              sequence([v("texture coordinates"), v("vertex normals")]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
        v("invalid and unsupported geometry produces explicit errors"),
        v(fn() -> V {
          for
            text in entries(
              sequence([
                v(""),
                call(triangle.val, "replace", [v("f 1 2 3"), v("f 0 2 3")]),
                call(triangle.val, "replace", [v("f 1 2 3"), v("f 1 2 4")]),
                call(triangle.val, "replace", [v("f 1 2 3"), v("f 1 1 3")]),
                call(triangle.val, "replace", [v("v 1 0 0"), v("v NaN 0 0")]),
                combine(triangle.val, v("call executable\n")),
                call(triangle.val, "replace", [v("f 1 2 3"), v("f 1/1 2/1 3/1")]),
                v("v 0 0 0\nv 1 0 0\nv 2 0 0\nf 1 2 3"),
                v("v 0 0 0\nv 1 0 0\nv 1 1 0\nv 0 1 1\nf 1 2 3 4"),
                v("v 0 0 0\nv 2 0 0\nv 1 0.5 0\nv 2 2 0\nv 0 2 0\nf 1 2 3 4 5"),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "importReferenceMesh",
                    ),
                    [obj([("text", text), ("units", v("mm"))])],
                  )
                }),
                obj([("code", v("invalid-reference-mesh"))]),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_6"), "importReferenceMesh"),
                [obj([("text", triangle.val)])],
              )
            }),
            make(global_value("RegExp"), [v("Explicit units"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_6"), "importReferenceMesh"),
                [
                  obj([
                    ("text", triangle.val),
                    ("units", v("mm")),
                    ("name", v("../outside")),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("mesh name"), v("")]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
        v("CLI exports JSON, OBJ and STL from an actual local sample"),
        v(fn() -> V {
          let executable : V = make(global_value("URL"), [
            v("../bin/moonmold-reference-mesh.mjs"),
            prop(prop(api_bindings, "meta"), "url"),
          ])
          for format in entries(sequence([v("json"), v("obj"), v("stl")])) {
            let result_value : V = invoke(
              prop(prop(api_bindings, "dependency_2"), "spawnSync"),
              [
                prop(global_value("process"), "execPath"),
                sequence([
                  prop(executable, "pathname"),
                  v("--input"),
                  prop(
                    make(global_value("URL"), [
                      v("../fixtures/reference-tetrahedron.obj"),
                      prop(prop(api_bindings, "meta"), "url"),
                    ]),
                    "pathname",
                  ),
                  v("--units"),
                  v("cm"),
                  v("--format"),
                  format,
                ]),
                obj([("encoding", v("utf8"))]),
              ],
            )
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(result_value, "status"),
              v(0),
              prop(result_value, "stderr"),
            ])
            |> ignore
            if truthy(v(same(format, v("json")))) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(
                    prop(
                      call(global_value("JSON"), "parse", [
                        prop(result_value, "stdout"),
                      ]),
                      "bounds",
                    ),
                    "size",
                  ),
                  sequence([v(20), v(30), v(40)]),
                ],
              )
              |> ignore
            } else {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(result_value, "stdout"),
                  if truthy(v(same(format, v("obj")))) {
                    make(global_value("RegExp"), [v("v 0 0 40"), v("")])
                  } else {
                    make(global_value("RegExp"), [v("vertex 0 0 40"), v("")])
                  },
                ],
              )
              |> ignore
            }
          }
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v("CLI output is reusable and never overwrites an existing file"),
        v(fn(t : V) -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_3"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("moonmold-reference-cli-"),
                  ],
                ),
              ])
            })
            @host.checked(() => {
              call(t, "after", [
                v(fn() -> V {
                  return invoke(
                    prop(prop(api_bindings, "dependency_1"), "rm"),
                    [dir, obj([("recursive", v(true)), ("force", v(true))])],
                  )
                }),
              ])
            })
            |> ignore
            let args : V = @host.checked(() => {
              sequence([
                prop(
                  make(global_value("URL"), [
                    v("../bin/moonmold-reference-mesh.mjs"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  "pathname",
                ),
                v("--input"),
                prop(
                  make(global_value("URL"), [
                    v("../fixtures/reference-tetrahedron.obj"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  "pathname",
                ),
                v("--units"),
                v("cm"),
                v("--format"),
                v("obj"),
                v("--output"),
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [dir, v("mesh.obj")],
                ),
              ])
            })
            let first : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                args,
                obj([("encoding", v("utf8"))]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(first, "status"), v(0), prop(first, "stderr")],
              )
            })
            |> ignore
            let output : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [dir, v("mesh.obj")],
                ),
                v("utf8"),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_6"),
                        "importReferenceMesh",
                      ),
                      [obj([("text", output), ("units", v("mm"))])],
                    ),
                    "triangle_count",
                  ),
                  v(4),
                ],
              )
            })
            |> ignore
            let second : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                args,
                obj([("encoding", v("utf8"))]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(second, "status"), v(1)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(second, "stderr"),
                  make(global_value("RegExp"), [v("EEXIST"), v("")]),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  call(
                    prop(prop(api_bindings, "dependency_4"), "default"),
                    "join",
                    [dir, v("mesh.obj")],
                  ),
                  v("utf8"),
                ])
              }),
              output,
            ])
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_5"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "real operator HTTP imports geometry, serves UI and reports parse failures",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let workspace : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_3"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("moonmold-reference-"),
                  ],
                ),
              ])
            })
            let server : V = @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_7"), "createOperatorServer"),
                [obj([("workspaceRoot", workspace)])],
              )
            })
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V, reject : V) -> V {
                  call(server, "once", [v("error"), reject]) |> ignore
                  call(server, "listen", [v(0), v("127.0.0.1"), resolve])
                  |> ignore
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
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                combine(base, v("/api/reference-mesh/import")),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([("text", sample.val), ("units", v("cm"))]),
                    ]),
                  ),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(response, "status"), v(200)],
              )
            })
            |> ignore
            let mesh : V = wait(() => call(response, "json", []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(mesh, "triangle_count"), v(4)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(prop(mesh, "bounds"), "size"),
                  sequence([v(20), v(30), v(40)]),
                ],
              )
            })
            |> ignore
            let ui : V = wait(() => {
              invoke(global_value("fetch"), [
                combine(base, v("/reference-mesh")),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(ui, "status"), v(200)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              wait(() => call(ui, "text", [])),
              make(global_value("RegExp"), [v("Download"), v("")]),
            ])
            |> ignore
            let invalid : V = wait(() => {
              invoke(global_value("fetch"), [
                combine(base, v("/api/reference-mesh/import")),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([("text", sample.val)]),
                    ]),
                  ),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(invalid, "status"), v(400)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => call(invalid, "json", [])), "code"),
              v("invalid-reference-mesh"),
            ])
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_5"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
