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
  spread,
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let seed : Ref[V] = Ref(undef())

///|
let request : Ref[V] = Ref(undef())

///|
let close : Ref[V] = Ref(undef())

///|
fn server_for(t : V) -> V {
  promise(() => {
    let dir : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_5"), "default"), "join", [
          call(prop(prop(api_bindings, "dependency_4"), "default"), "tmpdir", []),
          v("moonmold-array-http-"),
        ]),
      ])
    })
    let server : V = @host.checked(() => {
      invoke(
        prop(prop(api_bindings, "dependency_10"), "createOperatorServer"),
        [obj([("workspaceRoot", dir)])],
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
    @host.checked(() => {
      call(t, "after", [
        v(fn() -> V {
          return make(global_value("Promise"), [
            v(fn(resolve : V) -> V { return call(server, "close", [resolve]) }),
          ])
        }),
      ])
    })
    |> ignore
    return @host.checked(() => {
      v("http://127.0.0.1:" + string(prop(call(server, "address", []), "port")))
    })
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    seed.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/reference-array-seed.layout.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    request.val = v(fn() -> V {
      return obj([
        ("layout", invoke(global_value("structuredClone"), [seed.val])),
        ("instance_id", v("panel")),
        ("counts", sequence([v(2), v(1), v(3)])),
        ("pitch_mm", sequence([v(80), v(0), v(50)])),
      ])
    })
    close.val = v(fn(a : V, b : V) -> V {
      return call(a, "forEach", [
        v(fn(n : V, i : V) -> V {
          return call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "ok",
            [
              v(
                number(
                  call(global_value("Math"), "abs", [
                    v(number(n) - number(lookup(b, i))),
                  ]),
                ) <
                1.0e-9,
              ),
              v(string(a) + " != " + string(b)),
            ],
          )
        }),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "array six placed named panels with original lineage and world-axis spacing",
        ),
        v(fn() -> V {
          let input : V = invoke(request.val, [])
          let snapshot : V = invoke(global_value("structuredClone"), [input])
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "arrayReferenceLayout"),
            [input],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input, snapshot],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "instance_count"),
            v(6),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "triangle_count"),
            v(12),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "vertex_count"),
            v(24),
          ])
          |> ignore
          invoke(close.val, [
            prop(prop(result_value, "bounds"), "min"),
            sequence([v(80), v(-10.0), v(5)]),
          ])
          |> ignore
          invoke(close.val, [
            prop(prop(result_value, "bounds"), "max"),
            sequence([v(200), v(50), v(105)]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(prop(result_value, "array"), "cells"), "map", [
                v(fn(c : V) -> V { return prop(c, "cell") }),
              ]),
              sequence([
                sequence([v(0), v(0), v(0)]),
                sequence([v(1), v(0), v(0)]),
                sequence([v(0), v(0), v(1)]),
                sequence([v(1), v(0), v(1)]),
                sequence([v(0), v(0), v(2)]),
                sequence([v(1), v(0), v(2)]),
              ]),
            ],
          )
          |> ignore
          let original : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [seed.val],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "array"), "parent_layout_sha256"),
            prop(original, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "physical_authority"),
            v(false),
          ])
          |> ignore
          for
            element_1598 in entries(
              call(prop(result_value, "parts"), "entries", []),
            ) {
            let group_1598 : V = element_1598
            let i : V = opt(group_1598, "0")
            let part : V = opt(group_1598, "1")
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(prop(part, "selection"), "part_ids"),
                sequence([v("object-1")]),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(part, "source_sha256"),
              prop(lookup(prop(original, "parts"), v(0)), "source_sha256"),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  lookup(prop(prop(result_value, "layout"), "instances"), i),
                  "source",
                ),
                prop(
                  lookup(prop(prop(original, "layout"), "instances"), v(0)),
                  "source",
                ),
              ],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(part, "triangle_source_faces"),
                prop(
                  lookup(prop(original, "parts"), v(0)),
                  "triangle_source_faces",
                ),
              ],
            )
            |> ignore
            for v_value = v(0)
                truthy(v(number(v_value) < 4.0))
                v_value = v(number(v_value) + 1.0) {
              invoke(close.val, [
                lookup(
                  prop(result_value, "vertices"),
                  combine(v(number(i) * 4.0), v_value),
                ),
                call(lookup(prop(original, "vertices"), v_value), "map", [
                  v(fn(n : V, a : V) -> V {
                    return combine(
                      n,
                      lookup(
                        prop(
                          lookup(prop(prop(result_value, "array"), "cells"), i),
                          "offset_mm",
                        ),
                        a,
                      ),
                    )
                  }),
                ]),
              ])
              |> ignore
            }
          }
          let reopened : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [
              call(global_value("JSON"), "parse", [
                prop(prop(result_value, "exports"), "layout"),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(reopened, "layout_sha256"),
            prop(result_value, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(reopened, "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_9"), "importReferenceMesh"),
                [
                  obj([
                    ("text", prop(prop(result_value, "exports"), "obj")),
                    ("units", v("mm")),
                  ]),
                ],
              ),
              "triangle_count",
            ),
            v(12),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_9"), "importReferenceMesh"),
                [
                  obj([
                    ("input_format", v("stl")),
                    ("text", prop(prop(result_value, "exports"), "stl")),
                    ("units", v("mm")),
                  ]),
                ],
              ),
              "triangle_count",
            ),
            v(12),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "save/reopen, independent edits and non-template instances remain independent",
        ),
        v(fn() -> V {
          let input : V = invoke(request.val, [])
          call(prop(prop(input, "layout"), "instances"), "push", [
            merge([
              obj([]),
              invoke(global_value("structuredClone"), [
                lookup(prop(seed.val, "instances"), v(0)),
              ]),
              obj([("id", v("array-1"))]),
            ]),
          ])
          |> ignore
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "arrayReferenceLayout"),
            [input],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(prop(result_value, "layout"), "instances"), v(1)),
              "id",
            ),
            v("array-1"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(prop(result_value, "array"), "cells"), v(1)),
              "instance_id",
            ),
            v("array-2"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(prop(result_value, "layout"), "instances"), "slice", [
                v(0),
                v(2),
              ]),
              prop(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "composeReferenceLayout",
                    ),
                    [prop(input, "layout")],
                  ),
                  "layout",
                ),
                "instances",
              ),
            ],
          )
          |> ignore
          let saved : V = call(global_value("JSON"), "parse", [
            prop(prop(result_value, "exports"), "layout"),
          ])
          put(
            prop(
              prop(lookup(prop(saved, "instances"), v(2)), "transform"),
              "translation_mm",
            ),
            string(v(1)),
            combine(
              lookup(
                prop(
                  prop(lookup(prop(saved, "instances"), v(2)), "transform"),
                  "translation_mm",
                ),
                v(1),
              ),
              v(25),
            ),
          )
          |> ignore
          let edited : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [saved],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(edited, "parts"), v(0)),
              lookup(prop(result_value, "parts"), v(0)),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(edited, "parts"), v(1)),
              lookup(prop(result_value, "parts"), v(1)),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(
              prop(prop(lookup(prop(edited, "parts"), v(2)), "bounds"), "min"),
              v(1),
            ),
            combine(
              lookup(
                prop(
                  prop(lookup(prop(result_value, "parts"), v(2)), "bounds"),
                  "min",
                ),
                v(1),
              ),
              v(25),
            ),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(edited, "parts"), v(3)),
              lookup(prop(result_value, "parts"), v(3)),
            ],
          )
          |> ignore
          call(
            prop(
              prop(
                lookup(prop(prop(result_value, "layout"), "instances"), v(2)),
                "source",
              ),
              "part_ids",
            ),
            "push",
            [v("mutation")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(
                  lookup(prop(prop(result_value, "layout"), "instances"), v(3)),
                  "source",
                ),
                "part_ids",
              ),
              sequence([v("object-1")]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v("negative pitches, all axes, and 16-instance boundary"),
        v(fn() -> V {
          let input : V = invoke(request.val, [])
          put(input, "counts", sequence([v(2), v(2), v(2)])) |> ignore
          put(input, "pitch_mm", sequence([v(-80.0), v(70), v(-50.0)]))
          |> ignore
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "arrayReferenceLayout"),
            [input],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "instance_count"),
            v(8),
          ])
          |> ignore
          invoke(close.val, [
            prop(
              prop(
                call(prop(result_value, "parts"), "at", [v(-1.0)]),
                "transform",
              ),
              "translation_mm",
            ),
            sequence([v(20), v(90), v(-45.0)]),
          ])
          |> ignore
          put(input, "counts", sequence([v(16), v(1), v(1)])) |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_7"), "arrayReferenceLayout"),
                [input],
              ),
              "instance_count",
            ),
            v(16),
          ])
          |> ignore
          put(
            lookup(prop(prop(input, "layout"), "instances"), v(0)),
            "id",
            call(v("a"), "repeat", [v(80)]),
          )
          |> ignore
          put(input, "instance_id", call(v("a"), "repeat", [v(80)])) |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_7"),
                        "arrayReferenceLayout",
                      ),
                      [input],
                    ),
                    "layout",
                  ),
                  "instances",
                ),
                "at",
                [v(-1.0)],
              ),
              "id",
            ),
            v("array-15"),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "repeats binary STL and ASCII PLY without changing source payload or units",
        ),
        v(fn() -> V {
          promise(() => {
            let binary : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                make(global_value("URL"), [
                  v("../fixtures/reference-tetrahedron-binary.stl"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
              ])
            })
            let sources : V = @host.checked(() => {
              sequence([
                obj([
                  ("input_format", v("stl")),
                  ("units", v("in")),
                  ("data_base64", call(binary, "toString", [v("base64")])),
                ]),
                obj([
                  ("input_format", v("ply")),
                  ("units", v("m")),
                  (
                    "text",
                    v(
                      "ply\nformat ascii 1.0\nelement vertex 3\nproperty float x\nproperty float y\nproperty float z\nelement face 1\nproperty list uchar int vertex_indices\nend_header\n0 0 0\n1 0 0\n0 1 0\n3 0 1 2\n",
                    ),
                  ),
                ]),
              ])
            })
            for source in entries(sources) {
              let input : V = @host.checked(() => invoke(request.val, []))
              @host.checked(() => {
                put(
                  lookup(prop(prop(input, "layout"), "instances"), v(0)),
                  "source",
                  source,
                )
              })
              |> ignore
              @host.checked(() => {
                put(input, "counts", sequence([v(2), v(1), v(1)]))
              })
              |> ignore
              let r : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "arrayReferenceLayout",
                  ),
                  [input],
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(lookup(prop(r, "parts"), v(0)), "source_sha256"),
                    prop(lookup(prop(r, "parts"), v(1)), "source_sha256"),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    prop(
                      lookup(prop(prop(r, "layout"), "instances"), v(0)),
                      "source",
                    ),
                    prop(
                      lookup(prop(prop(r, "layout"), "instances"), v(1)),
                      "source",
                    ),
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
        invoke(prop(prop(api_bindings, "dependency_6"), "default"), arguments)
      })
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "rejects invalid arrays atomically including coordinate and expanded source limits",
        ),
        v(fn() -> V {
          for
            counts in entries(
              sequence([
                absent,
                sequence([]),
                sequence([v(1), v(1), v(1)]),
                sequence([v(0), v(1), v(2)]),
                sequence([v(2.5), v(1), v(1)]),
                sequence([v(17), v(1), v(1)]),
                sequence([v(16), v(2), v(1)]),
                sequence([v(2), v(1), v(1), v(1)]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "arrayReferenceLayout",
                    ),
                    [
                      merge([
                        obj([]),
                        invoke(request.val, []),
                        obj([("counts", counts)]),
                      ]),
                    ],
                  )
                }),
              ],
            )
            |> ignore
          }
          for
            pitch_mm in entries(
              sequence([
                absent,
                sequence([]),
                sequence([v(0), v(0), v(50)]),
                sequence([global_value("NaN"), v(0), v(50)]),
                sequence([global_value("Infinity"), v(0), v(50)]),
                sequence([v("80"), v(0), v(50)]),
                sequence([v(10000000000.0), v(0), v(50)]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "arrayReferenceLayout",
                    ),
                    [
                      merge([
                        obj([]),
                        invoke(request.val, []),
                        obj([("pitch_mm", pitch_mm)]),
                      ]),
                    ],
                  )
                }),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "arrayReferenceLayout"),
                [
                  merge([
                    obj([]),
                    invoke(request.val, []),
                    obj([("instance_id", v("missing"))]),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("existing"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "arrayReferenceLayout"),
                [
                  merge([
                    obj([]),
                    invoke(request.val, []),
                    obj([("unexpected", v(true))]),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("Expected"), v("")]),
          ])
          |> ignore
          let input : V = invoke(request.val, [])
          put(input, "pitch_mm", sequence([v(1000000000.0), v(0), v(50)]))
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "arrayReferenceLayout"),
                [input],
              )
            }),
            make(global_value("RegExp"), [v("coordinate exceeds"), v("")]),
          ])
          |> ignore
          put(input, "pitch_mm", sequence([v(80), v(0), v(50)])) |> ignore
          put(
            prop(
              lookup(prop(prop(input, "layout"), "instances"), v(0)),
              "source",
            ),
            "text",
            combine(
              prop(
                prop(
                  lookup(prop(prop(input, "layout"), "instances"), v(0)),
                  "source",
                ),
                "text",
              ),
              combine(v("#"), call(v("x"), "repeat", [v(350000)])),
            ),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "arrayReferenceLayout"),
                [input],
              )
            }),
            make(global_value("RegExp"), [v("2000000"), v("")]),
          ])
          |> ignore
          let unchanged : V = invoke(global_value("structuredClone"), [seed.val])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [seed.val, unchanged],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v("combined triangle budget still applies to a valid repeated source"),
        v(fn() -> V {
          let input : V = invoke(request.val, [])
          put(
            lookup(prop(prop(input, "layout"), "instances"), v(0)),
            "source",
            obj([
              ("input_format", v("obj")),
              ("units", v("mm")),
              (
                "text",
                combine(
                  v("v 0 0 0\nv 1 0 0\nv 0 1 0\n"),
                  call(v("f 1 2 3\n"), "repeat", [v(7000)]),
                ),
              ),
            ]),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [prop(input, "layout")],
              ),
              "triangle_count",
            ),
            v(7000),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "arrayReferenceLayout"),
                [input],
              )
            }),
            make(global_value("RegExp"), [v("40000"), v("")]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "CLI emits portable layout by default, real exports, and refuses overwrite and bad flags",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_4"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("moonmold-array-cli-"),
                  ],
                ),
              ])
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-array.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let input : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../fixtures/reference-array-seed.layout.json"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let args : V = sequence([
              v("--input"),
              input,
              v("--instance"),
              v("panel"),
              v("--counts"),
              v("2,1,3"),
              v("--pitch-mm"),
              v("80,0,50"),
            ])
            let run : V = v(fn(extra : V) -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_2"), "spawnSync"),
                [
                  prop(global_value("process"), "execPath"),
                  sequence(
                    spread([
                      sequence([cli]),
                      v(call(global_value("Array"), "from", [args])),
                      v(call(global_value("Array"), "from", [extra])),
                    ]).cast(),
                  ),
                  obj([("encoding", v("utf8"))]),
                ],
              )
            })
            let result_value : V = @host.checked(() => {
              invoke(run, [sequence([])])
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(
                      call(global_value("JSON"), "parse", [
                        prop(result_value, "stdout"),
                      ]),
                      "instances",
                    ),
                    "length",
                  ),
                  v(6),
                ],
              )
            })
            |> ignore
            for
              format in entries(
                sequence([v("layout"), v("json"), v("obj"), v("stl")]),
              ) {
              let output : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [dir, v("out." + string(format))],
                )
              })
              let r : V = @host.checked(() => {
                invoke(run, [
                  sequence([v("--format"), format, v("--output"), output]),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(r, "status"), v(0), prop(r, "stderr")],
                )
              })
              |> ignore
              let contents : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "ok",
                  [v(scalar(contents, "length") > 100.0)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      invoke(run, [
                        sequence([v("--format"), format, v("--output"), output]),
                      ]),
                      "status",
                    ),
                    v(1),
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
                      prop(prop(api_bindings, "dependency_1"), "readFile"),
                      [output, v("utf8")],
                    )
                  }),
                  contents,
                ],
              )
              |> ignore
            }
            for
              extra in entries(
                sequence([
                  sequence([v("--format"), v("svg")]),
                  sequence([v("--counts"), v("2,1,1")]),
                  sequence([v("--wrong"), v("x")]),
                ]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(invoke(run, [extra]), "status"), v(1)],
                )
              })
              |> ignore
            }
            let bad : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_5"), "default"),
                "join",
                [dir, v("bad.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
                bad,
                call(global_value("Buffer"), "from", [sequence([v(255)])]),
              ])
            })
            |> ignore
            let r : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence([
                  cli,
                  v("--input"),
                  bad,
                  v("--instance"),
                  v("panel"),
                  v("--counts"),
                  v("2,1,1"),
                  v("--pitch-mm"),
                  v("20,0,0"),
                ]),
                obj([("encoding", v("utf8"))]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(r, "status"), v(1)],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_6"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "real HTTP array output reopens through existing compose endpoint; invalid requests are 400",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let base : V = wait(() => server_for(t))
            let send : V = v(fn(route : V, body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, route),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [body])),
                ]),
              ])
            })
            let response : V = wait(() => {
              invoke(send, [
                v("/api/reference-layout/array"),
                invoke(request.val, []),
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
            let result_value : V = wait(() => call(response, "json", []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  result_value,
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "arrayReferenceLayout",
                    ),
                    [invoke(request.val, [])],
                  ),
                ],
              )
            })
            |> ignore
            let reopened : V = wait(() => {
              invoke(send, [
                v("/api/reference-layout/compose"),
                prop(result_value, "layout"),
              ])
            })
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => call(reopened, "json", [])), "geometry_sha256"),
              prop(result_value, "geometry_sha256"),
            ])
            |> ignore
            for
              body in entries(
                sequence([
                  absent,
                  obj([]),
                  merge([
                    obj([]),
                    invoke(request.val, []),
                    obj([("counts", sequence([v(99), v(1), v(1)]))]),
                  ]),
                ]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    wait(() => {
                      invoke(send, [v("/api/reference-layout/array"), body])
                    }),
                    "status",
                  ),
                  v(400),
                ],
              )
              |> ignore
            }
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_6"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "served UI creates array, edits copy, saves/reopens, and keeps output on errors and repeated clicks",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let base : V = wait(() => server_for(t))
            let html : V = {
              let pending_item = call(
                wait(() => {
                  invoke(global_value("fetch"), [
                    combine(base, v("/reference-layout")),
                  ])
                }),
                "text",
                [],
              )
              wait(() => pending_item)
            }
            let elements : V = @host.checked(() => make(global_value("Map"), []))
            let blobs : V = @host.checked(() => make(global_value("Map"), []))
            let calls : V = sequence([])
            let mut serial : V = v(0)
            let mut hold : V = absent
            fn el(id : V) -> V {
              if truthy(v(!truthy(call(elements, "has", [id])))) {
                call(elements, "set", [
                  id,
                  obj([
                    ("value", v("0")),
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
                        let child : V = @host.prop(args_list, "0")
                        call(prop(receiver, "children"), "push", [child])
                        |> ignore
                        undef()
                      }),
                    ),
                  ]),
                ])
                |> ignore
              }
              return call(elements, "get", [id])
            }
            @host.checked(() => {
              put(
                el(v("preview")),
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
            @host.checked(() => put(el(v("preview")), "width", v(1000)))
            |> ignore
            @host.checked(() => put(el(v("preview")), "height", v(400)))
            |> ignore
            ({
              let arguments : FixedArray[V] = [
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
                      ("getElementById", v(el)),
                      ("createElement", v(fn() -> V { return obj([]) })),
                    ]),
                  ),
                  ("Blob", global_value("Blob")),
                  ("Uint8Array", global_value("Uint8Array")),
                  ("btoa", global_value("btoa")),
                  (
                    "URL",
                    obj([
                      (
                        "createObjectURL",
                        v(fn(blob : V) -> V {
                          let url : V = v(
                            "blob:" +
                            string(
                              {
                                serial = combine(serial, v(1))
                                serial
                              },
                            ),
                          )
                          call(blobs, "set", [url, blob]) |> ignore
                          return url
                        }),
                      ),
                      ("revokeObjectURL", v(fn() -> V { undef() })),
                    ]),
                  ),
                  (
                    "fetch",
                    v(fn(route : V, options : V) -> V {
                      promise(() => {
                        @host.checked(() => {
                          call(calls, "push", [
                            obj([
                              ("route", route),
                              (
                                "body",
                                call(global_value("JSON"), "parse", [
                                  prop(options, "body"),
                                ]),
                              ),
                            ]),
                          ])
                        })
                        |> ignore
                        if truthy(hold) {
                          wait(() => {
                            make(global_value("Promise"), [
                              v(fn(resolve : V) -> V {
                                ({
                                  hold = resolve
                                  hold
                                })
                                |> ignore
                                undef()
                              }),
                            ])
                          })
                          |> ignore
                        }
                        return @host.checked(() => {
                          invoke(global_value("fetch"), [
                            combine(base, route),
                            options,
                          ])
                        })
                      })
                    }),
                  ),
                ]),
              ]
              @host.checked(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_3"), "runInNewContext"),
                  arguments,
                )
              })
            })
            |> ignore
            let event : V = obj([("preventDefault", v(fn() -> V { undef() }))])
            let saved : V = v(fn() -> V {
              promise(() => {
                return call(global_value("JSON"), "parse", [
                  wait(() => {
                    call(
                      call(blobs, "get", [
                        prop(
                          lookup(prop(el(v("downloads")), "children"), v(0)),
                          "href",
                        ),
                      ]),
                      "text",
                      [],
                    )
                  }),
                ])
              })
            })
            @host.checked(() => {
              put(
                el(v("layout-file")),
                "files",
                sequence([
                  obj([
                    ("size", v(1000)),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("JSON"), "stringify", [seed.val])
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
              call(prop(el(v("load-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("array-controls")), "disabled"), v(false)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                sequence([v("count-x"), v("count-y"), v("count-z")]),
                "forEach",
                [
                  v(fn(id : V, i : V) -> V {
                    return put(
                      el(id),
                      "value",
                      invoke(global_value("String"), [
                        lookup(sequence([v(2), v(1), v(3)]), i),
                      ]),
                    )
                  }),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                sequence([v("array-x"), v("array-y"), v("array-z")]),
                "forEach",
                [
                  v(fn(id : V, i : V) -> V {
                    return put(
                      el(id),
                      "value",
                      invoke(global_value("String"), [
                        lookup(sequence([v(80), v(0), v(50)]), i),
                      ]),
                    )
                  }),
                ],
              )
            })
            |> ignore
            @host.checked(() => put(el(v("tx")), "value", v("999"))) |> ignore
            @host.checked(() => {
              hold = v(true)
              hold
            })
            |> ignore
            let pending : V = @host.checked(() => {
              call(prop(el(v("array-form")), "handlers"), "submit", [event])
            })
            let n : V = prop(calls, "length")
            wait(() => {
              call(prop(el(v("array-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), n],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("array-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => invoke(hold, [])) |> ignore
            @host.checked(() => {
              hold = absent
              hold
            })
            |> ignore
            wait(() => pending) |> ignore
            let array : V = wait(() => invoke(saved, []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(array, "instances"), "length"), v(6)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(
                    prop(lookup(prop(array, "instances"), v(0)), "transform"),
                    "translation_mm",
                  ),
                  sequence([v(100), v(20), v(5)]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("selected")), "value"), v("array-5")],
              )
            })
            |> ignore
            @host.checked(() => put(el(v("ty")), "value", v("70"))) |> ignore
            wait(() => {
              call(prop(el(v("edit-form")), "handlers"), "submit", [event])
            })
            |> ignore
            let edited : V = wait(() => invoke(saved, []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  lookup(
                    prop(
                      prop(lookup(prop(edited, "instances"), v(5)), "transform"),
                      "translation_mm",
                    ),
                    v(1),
                  ),
                  v(70),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  lookup(prop(edited, "instances"), v(0)),
                  lookup(prop(array, "instances"), v(0)),
                ],
              )
            })
            |> ignore
            let old : V = prop(
              lookup(prop(el(v("downloads")), "children"), v(0)),
              "href",
            )
            @host.checked(() => put(el(v("count-x")), "value", v("16")))
            |> ignore
            wait(() => {
              call(prop(el(v("array-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    lookup(prop(el(v("downloads")), "children"), v(0)),
                    "href",
                  ),
                  old,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(el(v("status")), "textContent"),
                  make(global_value("RegExp"), [v("unchanged"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                el(v("layout-file")),
                "files",
                sequence([
                  obj([
                    ("size", v(10000)),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("JSON"), "stringify", [edited])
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
              call(prop(el(v("load-form")), "handlers"), "submit", [event])
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => invoke(saved, [])), edited],
            )
            |> ignore
            @host.checked(() => put(el(v("count-x")), "value", v(""))) |> ignore
            wait(() => {
              call(prop(el(v("array-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(el(v("status")), "textContent"),
                  make(global_value("RegExp"), [v("Enter all"), v("")]),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_6"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
