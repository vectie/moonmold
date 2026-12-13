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
  entries,
  wait,
  promise,
  wrap_async,
}

///|
let api_bindings : V = obj([])

///|
let fixture : Ref[V] = Ref(undef())

///|
let ascii : Ref[V] = Ref(undef())

///|
let binary : Ref[V] = Ref(undef())

///|
let recipe : Ref[V] = Ref(undef())

///|
let request : Ref[V] = Ref(undef())

///|
let sha : Ref[V] = Ref(undef())

///|
let coordinates : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = v(fn(name : V) -> V {
      return make(global_value("URL"), [
        v("../fixtures/" + string(name)),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    ascii.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        invoke(fixture.val, [v("reference-tetrahedron-ascii.stl")]),
        v("utf8"),
      ])
    })
    binary.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        invoke(fixture.val, [v("reference-tetrahedron-binary.stl")]),
      ])
    })
    recipe.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          invoke(fixture.val, [v("reference-placement.json")]),
          v("utf8"),
        ])
      }),
    ])
    request.val = v(fn(bytes : V) -> V {
      return obj([
        ("input_format", v("stl")),
        ("data_base64", call(bytes, "toString", [v("base64")])),
        ("units", v("cm")),
      ])
    })
    sha.val = v(fn(bytes : V) -> V {
      return call(
        call(
          invoke(prop(prop(api_bindings, "dependency_1"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [bytes],
        ),
        "digest",
        [v("hex")],
      )
    })
    coordinates.val = v(fn(mesh : V) -> V {
      return call(prop(mesh, "triangles"), "map", [
        v(fn(face : V) -> V {
          return call(face, "map", [
            v(fn(i : V) -> V { return lookup(prop(mesh, "vertices"), i) }),
          ])
        }),
      ])
    })
    near.val = v(fn(actual : V, expected : V) -> V {
      return call(actual, "forEach", [
        v(fn(n : V, i : V) -> V {
          return call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "ok",
            [
              v(
                number(
                  call(global_value("Math"), "abs", [
                    v(number(n) - number(lookup(expected, i))),
                  ]),
                ) <
                1.0e-10,
              ),
            ],
          )
        }),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "ASCII STL preserves winding, explicit units and exact original bytes while indexing shared coordinates",
        ),
        v(fn() -> V {
          let text : V = combine(
            v("﻿"),
            call(ascii.val, "replaceAll", [v("\n"), v("\r\n")]),
          )
          let mesh : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
            [
              obj([
                ("input_format", v("stl")),
                ("text", text),
                ("units", v("cm")),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "source_encoding"),
            v("ascii"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "source_format"),
            v("stl"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "source_sha256"),
            invoke(sha.val, [text]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(mesh, "bounds"), "size"),
              sequence([v(20), v(30), v(40)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "vertex_count"),
            v(4),
          ])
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
              lookup(invoke(coordinates.val, [mesh]), v(0)),
              sequence([
                sequence([v(0), v(0), v(0)]),
                sequence([v(0), v(30), v(0)]),
                sequence([v(20), v(0), v(0)]),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(mesh, "losses"),
              sequence([
                v("facet normals (recomputed from winding)"),
                v("solid name"),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(mesh, "exports"), "stl"),
            make(global_value("RegExp"), [v("facet normal 0 0 -1"), v("")]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(coordinates.val, [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "importReferenceMesh",
                  ),
                  [
                    obj([
                      ("text", prop(prop(mesh, "exports"), "obj")),
                      ("units", v("mm")),
                    ]),
                  ],
                ),
              ]),
              invoke(coordinates.val, [mesh]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "binary STL with a solid header is recognized by byte count and retains byte identity",
        ),
        v(fn() -> V {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            call(call(binary.val, "subarray", [v(0), v(80)]), "toString", []),
            make(global_value("RegExp"), [v("^solid"), v("")]),
          ])
          |> ignore
          let mesh : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
            [invoke(request.val, [binary.val])],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "source_encoding"),
            v("binary"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "source_sha256"),
            invoke(sha.val, [binary.val]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(mesh, "bounds"), "size"),
              sequence([v(20), v(30), v(40)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(coordinates.val, [mesh]),
              invoke(coordinates.val, [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "importReferenceMesh",
                  ),
                  [
                    obj([
                      ("text", ascii.val),
                      ("input_format", v("stl")),
                      ("units", v("cm")),
                    ]),
                  ],
                ),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(mesh, "losses"),
              sequence([
                v("binary header"),
                v("facet normals (recomputed from winding)"),
              ]),
            ],
          )
          |> ignore
          let attributed : V = call(global_value("Buffer"), "from", [binary.val])
          call(attributed, "writeUInt16LE", [v(32769), v(132)]) |> ignore
          let colored : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
            [invoke(request.val, [attributed])],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(colored, "losses"), "includes", [
              v("binary facet attributes (including possible colors)"),
            ]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(colored, "vertices"), prop(mesh, "vertices")],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "ASCII STL imports inches, scientific notation and omitted closing names",
        ),
        v(fn() -> V {
          let text : V = v(
            "solid sample\nfacet normal 0 0 0\nouter loop\nvertex 0 0 0\nvertex 1e0 0 0\nvertex 0 +.5 0\nendloop\nendfacet\nendsolid\n",
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "importReferenceMesh",
                    ),
                    [
                      obj([
                        ("input_format", v("stl")),
                        ("text", text),
                        ("units", v("in")),
                      ]),
                    ],
                  ),
                  "bounds",
                ),
                "size",
              ),
              sequence([v(25.4), v(12.7), v(0)]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "STL editing and both exports remain reusable with original STL provenance",
        ),
        v(fn() -> V {
          for
            bytes in entries(
              sequence([
                call(global_value("Buffer"), "from", [ascii.val]),
                binary.val,
              ]),
            ) {
            let original : V = invoke(
              prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
              [invoke(request.val, [bytes])],
            )
            let edited : V = invoke(
              prop(prop(api_bindings, "dependency_9"), "transformReferenceMesh"),
              [
                merge([
                  obj([]),
                  invoke(request.val, [bytes]),
                  obj([("transform", recipe.val)]),
                ]),
              ],
            )
            invoke(near.val, [
              prop(prop(edited, "bounds"), "size"),
              sequence([v(40), v(80), v(60)]),
            ])
            |> ignore
            invoke(near.val, [
              prop(prop(edited, "bounds"), "min"),
              sequence([v(80), v(10), v(0)]),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(edited, "source_format"),
              v("stl"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(edited, "source_encoding"),
              prop(original, "source_encoding"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(edited, "source_sha256"),
              invoke(sha.val, [bytes]),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [prop(edited, "source_bounds"), prop(original, "bounds")],
            )
            |> ignore
            for format in entries(sequence([v("obj"), v("stl")])) {
              let roundtrip : V = invoke(
                prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
                [
                  obj([
                    ("text", lookup(prop(edited, "exports"), format)),
                    ("input_format", format),
                    ("units", v("mm")),
                  ]),
                ],
              )
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  invoke(coordinates.val, [roundtrip]),
                  invoke(coordinates.val, [edited]),
                ],
              )
              |> ignore
            }
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "transformReferenceMesh",
                    ),
                    [invoke(request.val, [bytes])],
                  ),
                  "vertices",
                ),
                prop(original, "vertices"),
              ],
            )
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "malformed, multi-solid, missing and degenerate ASCII STL produce bounded parse errors",
        ),
        v(fn() -> V {
          for
            text in entries(
              sequence([
                v(""),
                v("solid empty\nendsolid empty"),
                call(ascii.val, "replace", [v("endfacet"), v("")]),
                call(ascii.val, "replace", [v("outer loop"), v("loop")]),
                call(ascii.val, "replace", [
                  v("vertex 2 0 0"),
                  v("vertex 0 0 0"),
                ]),
                call(ascii.val, "replace", [
                  v("vertex 2 0 0"),
                  v("vertex NaN 0 0"),
                ]),
                call(ascii.val, "replace", [
                  v("vertex 2 0 0"),
                  v("vertex 1e999 0 0"),
                ]),
                call(ascii.val, "replace", [
                  v("vertex 2 0 0"),
                  v("vertex 1e9 0 0"),
                ]),
                call(ascii.val, "replace", [
                  v("endsolid synthetic_tetrahedron_cm"),
                  v("endsolid wrong"),
                ]),
                combine(ascii.val, ascii.val),
                combine(ascii.val, v("call script.py\n")),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "importReferenceMesh",
                    ),
                    [
                      obj([
                        ("input_format", v("stl")),
                        ("text", text),
                        ("units", v("cm")),
                      ]),
                    ],
                  )
                }),
                obj([("code", v("invalid-reference-mesh"))]),
              ],
            )
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "truncated, trailing, inconsistent and invalid binary facets are rejected",
        ),
        v(fn() -> V {
          let count : V = call(global_value("Buffer"), "from", [binary.val])
          call(count, "writeUInt32LE", [v(4294967295.0), v(80)]) |> ignore
          let nan : V = call(global_value("Buffer"), "from", [binary.val])
          call(nan, "writeFloatLE", [global_value("NaN"), v(96)]) |> ignore
          let degenerate : V = call(global_value("Buffer"), "from", [binary.val])
          call(degenerate, "fill", [v(0), v(96), v(132)]) |> ignore
          for
            bytes in entries(
              sequence([
                call(binary.val, "subarray", [v(0), v(83)]),
                call(binary.val, "subarray", [v(0), v(-1.0)]),
                call(global_value("Buffer"), "concat", [
                  sequence([
                    binary.val,
                    call(global_value("Buffer"), "from", [sequence([v(0)])]),
                  ]),
                ]),
                count,
                nan,
                degenerate,
                call(global_value("Buffer"), "alloc", [v(84)]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "importReferenceMesh",
                    ),
                    [invoke(request.val, [bytes])],
                  )
                }),
                obj([("code", v("invalid-reference-mesh"))]),
              ],
            )
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v("format, base64 and unit selection cannot silently reinterpret input"),
        v(fn() -> V {
          for
            input in entries(
              sequence([
                merge([
                  obj([]),
                  invoke(request.val, [binary.val]),
                  obj([("text", ascii.val)]),
                ]),
                merge([
                  obj([]),
                  invoke(request.val, [binary.val]),
                  obj([("data_base64", v("!!!!"))]),
                ]),
                merge([
                  obj([]),
                  invoke(request.val, [binary.val]),
                  obj([("data_base64", v("YR=="))]),
                ]),
                merge([
                  obj([]),
                  invoke(request.val, [binary.val]),
                  obj([("input_format", v("step"))]),
                ]),
                merge([
                  obj([]),
                  invoke(request.val, [binary.val]),
                  obj([("units", undef())]),
                ]),
                merge([
                  obj([]),
                  invoke(request.val, [binary.val]),
                  obj([("units", v("constructor"))]),
                ]),
                obj([("text", ascii.val), ("units", v("cm"))]),
                merge([
                  obj([]),
                  invoke(request.val, [binary.val]),
                  obj([
                    (
                      "data_base64",
                      call(
                        call(global_value("Buffer"), "alloc", [v(400001)]),
                        "toString",
                        [v("base64")],
                      ),
                    ),
                  ]),
                ]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "importReferenceMesh",
                    ),
                    [input],
                  )
                }),
                obj([("code", v("invalid-reference-mesh"))]),
              ],
            )
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "real-file CLI accepts ASCII/binary STL, saved placement, and explicit input format",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_5"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("moonmold-stl-cli-"),
                  ],
                ),
              ])
            })
            @host.checked(() => {
              call(t, "after", [
                v(fn() -> V {
                  return invoke(
                    prop(prop(api_bindings, "dependency_2"), "rm"),
                    [dir, obj([("recursive", v(true)), ("force", v(true))])],
                  )
                }),
              ])
            })
            |> ignore
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-mesh.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            for
              name in entries(
                sequence([
                  v("reference-tetrahedron-ascii.stl"),
                  v("reference-tetrahedron-binary.stl"),
                ]),
              ) {
              for format in entries(sequence([v("json"), v("obj"), v("stl")])) {
                let target : V = @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_6"), "default"),
                    "join",
                    [dir, v(string(name) + "." + string(format))],
                  )
                })
                let args : V = @host.checked(() => {
                  sequence([
                    cli,
                    v("--input"),
                    prop(invoke(fixture.val, [name]), "pathname"),
                    v("--units"),
                    v("cm"),
                    v("--input-format"),
                    v("stl"),
                    v("--transform"),
                    prop(
                      invoke(fixture.val, [v("reference-placement.json")]),
                      "pathname",
                    ),
                    v("--format"),
                    format,
                    v("--output"),
                    target,
                  ])
                })
                let result_value : V = @host.checked(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_3"), "spawnSync"),
                    [
                      prop(global_value("process"), "execPath"),
                      args,
                      obj([("encoding", v("utf8"))]),
                    ],
                  )
                })
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(result_value, "status"),
                      v(0),
                      prop(result_value, "stderr"),
                    ],
                  )
                })
                |> ignore
                let contents : V = wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    target,
                    v("utf8"),
                  ])
                })
                let mesh : V = @host.checked(() => {
                  if truthy(v(same(format, v("json")))) {
                    call(global_value("JSON"), "parse", [contents])
                  } else {
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "importReferenceMesh",
                      ),
                      [
                        obj([
                          ("input_format", format),
                          ("text", contents),
                          ("units", v("mm")),
                        ]),
                      ],
                    )
                  }
                })
                @host.checked(() => {
                  invoke(near.val, [
                    prop(prop(mesh, "bounds"), "size"),
                    sequence([v(40), v(80), v(60)]),
                  ])
                })
                |> ignore
                let again : V = @host.checked(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_3"), "spawnSync"),
                    [
                      prop(global_value("process"), "execPath"),
                      args,
                      obj([("encoding", v("utf8"))]),
                    ],
                  )
                })
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [prop(again, "status"), v(1)],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "match",
                    [
                      prop(again, "stderr"),
                      make(global_value("RegExp"), [v("EEXIST"), v("")]),
                    ],
                  )
                })
                |> ignore
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "readFile"),
                        [target, v("utf8")],
                      )
                    }),
                    contents,
                  ],
                )
                |> ignore
              }
              let automatic : V = @host.checked(() => {
                invoke(prop(prop(api_bindings, "dependency_3"), "spawnSync"), [
                  prop(global_value("process"), "execPath"),
                  sequence([
                    cli,
                    v("--input"),
                    prop(invoke(fixture.val, [name]), "pathname"),
                    v("--units"),
                    v("cm"),
                  ]),
                  obj([("encoding", v("utf8"))]),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(automatic, "status"), v(0), prop(automatic, "stderr")],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      call(global_value("JSON"), "parse", [
                        prop(automatic, "stdout"),
                      ]),
                      "source_format",
                    ),
                    v("stl"),
                  ],
                )
              })
              |> ignore
            }
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "HTTP imports both STL encodings, applies placement, and accepts the full binary byte limit",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let workspace : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_5"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("moonmold-stl-http-"),
                  ],
                ),
              ])
            })
            let server : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_10"),
                  "createOperatorServer",
                ),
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
            let post : V = v(fn(operation : V, payload : V) -> V {
              return invoke(global_value("fetch"), [
                v(string(base) + "/api/reference-mesh/" + string(operation)),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [payload])),
                ]),
              ])
            })
            for
              bytes in entries(
                sequence([
                  call(global_value("Buffer"), "from", [ascii.val]),
                  binary.val,
                ]),
              ) {
              let imported : V = wait(() => {
                invoke(post, [v("import"), invoke(request.val, [bytes])])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(imported, "status"), v(200)],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(wait(() => call(imported, "json", [])), "source_sha256"),
                  invoke(sha.val, [bytes]),
                ],
              )
              |> ignore
              let edited : V = wait(() => {
                invoke(post, [
                  v("transform"),
                  merge([
                    obj([]),
                    invoke(request.val, [bytes]),
                    obj([("transform", recipe.val)]),
                  ]),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(edited, "status"), v(200)],
                )
              })
              |> ignore
              ({
                let arguments : FixedArray[V] = [
                  prop(
                    prop(wait(() => call(edited, "json", [])), "bounds"),
                    "size",
                  ),
                  sequence([v(40), v(80), v(60)]),
                ]
                @host.checked(() => invoke(near.val, arguments))
              })
              |> ignore
            }
            let count : V = v(7998)
            let largest : V = @host.checked(() => {
              call(global_value("Buffer"), "alloc", [
                combine(v(84), v(number(count) * 50.0)),
              ])
            })
            @host.checked(() => call(largest, "writeUInt32LE", [count, v(80)]))
            |> ignore
            for i = v(0)
                truthy(v(number(i) < number(count)))
                i = v(number(i) + 1.0) {
              @host.checked(() => {
                call(binary.val, "copy", [
                  largest,
                  combine(v(84), v(number(i) * 50.0)),
                  v(84),
                  v(134),
                ])
              })
              |> ignore
            }
            let full : V = wait(() => {
              invoke(post, [v("import"), invoke(request.val, [largest])])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(full, "status"), v(200)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => call(full, "json", [])), "triangle_count"),
              count,
            ])
            |> ignore
            let invalid : V = wait(() => {
              invoke(post, [
                v("import"),
                invoke(request.val, [
                  call(binary.val, "subarray", [v(0), v(-1.0)]),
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
            let html : V = {
              let pending_item = call(
                wait(() => {
                  invoke(global_value("fetch"), [
                    v(string(base) + "/reference-mesh"),
                  ])
                }),
                "text",
                [],
              )
              wait(() => pending_item)
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  html,
                  make(global_value("RegExp"), [
                    v("accept=\".obj,.stl,.ply\""),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  html,
                  make(global_value("RegExp"), [
                    v("ASCII and binary STL"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let syntax : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence([v("--input-type=module"), v("--check")]),
                obj([
                  (
                    "input",
                    lookup(
                      call(html, "match", [
                        make(global_value("RegExp"), [
                          v("<script type=\"module\">([\\s\\S]*?)<\\/script>"),
                          v(""),
                        ]),
                      ]),
                      v(1),
                    ),
                  ),
                  ("encoding", v("utf8")),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(syntax, "status"), v(0), prop(syntax, "stderr")],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "UI reads raw STL bytes and retains last valid source and downloads after a failed import",
        ),
        v(fn() -> V {
          promise(() => {
            let html : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                make(global_value("URL"), [
                  v("../ui/reference-mesh/index.html"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                v("utf8"),
              ])
            })
            let elements : V = @host.checked(() => make(global_value("Map"), []))
            let blobs : V = sequence([])
            let payloads : V = sequence([])
            fn element(id : V) -> V {
              if truthy(v(!truthy(call(elements, "has", [id])))) {
                call(elements, "set", [
                  id,
                  obj([
                    ("value", v("0")),
                    ("checked", v(false)),
                    ("disabled", v(false)),
                    ("textContent", v("")),
                    ("children", sequence([])),
                    ("handlers", obj([])),
                    (
                      "addEventListener",
                      @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                        let type_value : V = @host.prop(args_list, "0")
                        let fn_value : V = @host.prop(args_list, "1")
                        put(
                          prop(receiver, "handlers"),
                          string(type_value),
                          fn_value,
                        )
                        |> ignore
                        undef()
                      }),
                    ),
                    (
                      "replaceChildren",
                      @host.wrap_method(fn(receiver : V, _args_list : V) -> V {
                        put(receiver, "children", sequence([])) |> ignore
                        undef()
                      }),
                    ),
                    (
                      "append",
                      @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                        let a : V = @host.prop(args_list, "0")
                        call(prop(receiver, "children"), "push", [a]) |> ignore
                        undef()
                      }),
                    ),
                    (
                      "removeAttribute",
                      @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                        let name : V = @host.prop(args_list, "0")
                        call(global_value("Reflect"), "deleteProperty", [
                          receiver,
                          v(string(name)),
                        ])
                        |> ignore
                        undef()
                      }),
                    ),
                    ("setPointerCapture", v(fn() -> V { undef() })),
                  ]),
                ])
                |> ignore
              }
              return call(elements, "get", [id])
            }
            @host.checked(() => {
              put(
                element(v("preview")),
                "getContext",
                v(fn() -> V {
                  return obj([
                    ("clearRect", v(fn() -> V { undef() })),
                    ("beginPath", v(fn() -> V { undef() })),
                    ("moveTo", v(fn() -> V { undef() })),
                    ("lineTo", v(fn() -> V { undef() })),
                    ("stroke", v(fn() -> V { undef() })),
                    ("fillText", v(fn() -> V { undef() })),
                  ])
                }),
              )
            })
            |> ignore
            @host.checked(() => put(element(v("units")), "value", v("cm")))
            |> ignore
            @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_4"), "runInNewContext"),
                [
                  lookup(
                    call(html, "match", [
                      make(global_value("RegExp"), [
                        v("<script type=\"module\">([\\s\\S]*?)<\\/script>"),
                        v(""),
                      ]),
                    ]),
                    v(1),
                  ),
                  obj([
                    (
                      "document",
                      obj([
                        ("getElementById", v(element)),
                        (
                          "querySelector",
                          v(fn() -> V { return element(v("import-button")) }),
                        ),
                        ("createElement", v(fn() -> V { return obj([]) })),
                      ]),
                    ),
                    ("Blob", global_value("Blob")),
                    ("btoa", global_value("btoa")),
                    (
                      "URL",
                      obj([
                        (
                          "createObjectURL",
                          v(fn(blob : V) -> V {
                            call(blobs, "push", [blob]) |> ignore
                            return v(
                              "blob:test-" + string(prop(blobs, "length")),
                            )
                          }),
                        ),
                        ("revokeObjectURL", v(fn() -> V { undef() })),
                      ]),
                    ),
                    (
                      "fetch",
                      v(fn(_url : V, options : V) -> V {
                        promise(() => {
                          let payload : V = @host.checked(() => {
                            call(global_value("JSON"), "parse", [
                              prop(options, "body"),
                            ])
                          })
                          @host.checked(() => call(payloads, "push", [payload]))
                          |> ignore
                          let attempted = wrap_async(() => {
                            return @host.checked(() => {
                              obj([
                                ("ok", v(true)),
                                (
                                  "json",
                                  v(fn() -> V {
                                    promise(() => {
                                      return @host.checked(() => {
                                        invoke(
                                          prop(
                                            prop(api_bindings, "dependency_9"),
                                            "transformReferenceMesh",
                                          ),
                                          [payload],
                                        )
                                      })
                                    })
                                  }),
                                ),
                              ])
                            })
                          })
                          match attempted {
                            Ok(value) => return value
                            Err(thrown) => {
                              let error_value = thrown
                              return obj([
                                ("ok", v(false)),
                                (
                                  "json",
                                  v(fn() -> V {
                                    promise(() => {
                                      return obj([
                                        (
                                          "message",
                                          prop(error_value, "message"),
                                        ),
                                      ])
                                    })
                                  }),
                                ),
                              ])
                            }
                          }
                        })
                      }),
                    ),
                  ]),
                ],
              )
            })
            |> ignore
            let event : V = obj([("preventDefault", v(fn() -> V { undef() }))])
            for
              bytes in entries(
                sequence([
                  call(global_value("Buffer"), "from", [ascii.val]),
                  binary.val,
                ]),
              ) {
              @host.checked(() => {
                put(
                  element(v("file")),
                  "files",
                  sequence([
                    obj([
                      ("name", v("sample.STL")),
                      ("size", prop(bytes, "length")),
                      (
                        "arrayBuffer",
                        v(fn() -> V {
                          promise(() => {
                            return @host.checked(() => {
                              prop(
                                call(global_value("Uint8Array"), "from", [bytes]),
                                "buffer",
                              )
                            })
                          })
                        }),
                      ),
                    ]),
                  ]),
                )
              })
              |> ignore
              wait(() => {
                call(prop(element(v("import-form")), "handlers"), "submit", [
                  event,
                ])
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(call(payloads, "at", [v(-1.0)]), "data_base64"),
                    call(bytes, "toString", [v("base64")]),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(element(v("edits")), "disabled"), v(false)],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    call(global_value("JSON"), "parse", [
                      wait(() => call(call(blobs, "at", [v(-3.0)]), "text", [])),
                    ]),
                    "source_sha256",
                  ),
                  invoke(sha.val, [bytes]),
                ],
              )
              |> ignore
            }
            let successful_downloads : V = prop(
              element(v("downloads")),
              "children",
            )
            @host.checked(() => {
              put(
                element(v("file")),
                "files",
                sequence([
                  obj([
                    ("name", v("broken.stl")),
                    ("size", v(2)),
                    (
                      "arrayBuffer",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            prop(
                              make(global_value("Uint8Array"), [
                                sequence([v(1), v(2)]),
                              ]),
                              "buffer",
                            )
                          })
                        })
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(prop(element(v("import-form")), "handlers"), "submit", [
                event,
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(element(v("downloads")), "children"),
                  successful_downloads,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(element(v("status")), "textContent"),
                  make(global_value("RegExp"), [
                    v("Previous successful geometry"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => put(element(v("scale")), "value", v("2")))
            |> ignore
            @host.checked(() => {
              call(prop(element(v("edit-form")), "handlers"), "submit", [event])
            })
            |> ignore
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setImmediate"), [resolve])
                }),
              ])
            })
            |> ignore
            let edited : V = call(global_value("JSON"), "parse", [
              wait(() => call(call(blobs, "at", [v(-3.0)]), "text", [])),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(edited, "source_sha256"), invoke(sha.val, [binary.val])],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(prop(edited, "bounds"), "size"),
                  sequence([v(40), v(60), v(80)]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(element(v("reset")), "handlers"), "click", [])
            })
            |> ignore
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setImmediate"), [resolve])
                }),
              ])
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    call(global_value("JSON"), "parse", [
                      wait(() => call(call(blobs, "at", [v(-3.0)]), "text", [])),
                    ]),
                    "bounds",
                  ),
                  "size",
                ),
                sequence([v(20), v(30), v(40)]),
              ],
            )
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
