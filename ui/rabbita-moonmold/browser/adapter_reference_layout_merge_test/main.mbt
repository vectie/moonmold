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
  accessor,
  merge,
  sequence,
  entries,
  spread,
  coalesce,
  default_value,
  wait,
  promise,
  wrap_async,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let fixture : Ref[V] = Ref(undef())

///|
let base : Ref[V] = Ref(undef())

///|
let incoming : Ref[V] = Ref(undef())

///|
let copy : Ref[V] = Ref(undef())

///|
let sha : Ref[V] = Ref(undef())

///|
let request : Ref[V] = Ref(undef())

///|
let merge_value : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
let workdir : Ref[V] = Ref(undef())

///|
let cli : Ref[V] = Ref(undef())

///|
let run : Ref[V] = Ref(undef())

///|
let args : Ref[V] = Ref(undef())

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
    base.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          invoke(fixture.val, [v("reference-merge-base.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    incoming.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          invoke(fixture.val, [v("reference-merge-incoming.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    copy.val = v(fn(value : V) -> V {
      return invoke(global_value("structuredClone"), [value])
    })
    sha.val = v(fn(value : V) -> V {
      return call(
        call(
          invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [value],
        ),
        "digest",
        [v("hex")],
      )
    })
    request.val = obj([
      ("layout", base.val),
      ("incoming_layout", incoming.val),
      ("id_prefix", v("left")),
      ("translation_mm", sequence([v(30), v(40), v(10)])),
    ])
    merge_value.val = v(fn(arg_0 : V) -> V {
      let overrides : V = default_value(arg_0, () => obj([]))
      return invoke(
        prop(prop(api_bindings, "dependency_8"), "mergeReferenceLayouts"),
        [merge([obj([]), request.val, obj([]), overrides, obj([])])],
      )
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
                1.0e-9,
              ),
              v(string(actual) + " != " + string(expected)),
            ],
          )
        }),
      ])
    })
    root.val = @host.checked(() => {
      coalesce(
        prop(prop(global_value("process"), "env"), "MOONMOLD_MERGE_TEST_ROOT"),
        () => {
          call(prop(prop(api_bindings, "dependency_7"), "default"), "join", [
            invoke(prop(prop(api_bindings, "dependency_6"), "tmpdir"), []),
            v("moonmold-merge-tests"),
          ])
        },
      )
    })
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
        root.val,
        obj([("recursive", v(true))]),
      ])
    })
    |> ignore
    workdir.val = v(fn() -> V {
      return invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_7"), "default"), "join", [
          root.val,
          v("case-"),
        ]),
      ])
    })
    cli.val = @host.checked(() => {
      prop(
        make(global_value("URL"), [
          v("../bin/moonmold-reference-merge.mjs"),
          prop(prop(api_bindings, "meta"), "url"),
        ]),
        "pathname",
      )
    })
    run.val = v(fn(args : V) -> V {
      return invoke(prop(prop(api_bindings, "dependency_4"), "spawnSync"), [
        prop(global_value("process"), "execPath"),
        sequence(
          spread([
            sequence([cli.val]),
            v(call(global_value("Array"), "from", [args])),
          ]).cast(),
        ),
        obj([("encoding", v("utf8"))]),
      ])
    })
    args.val = @host.checked(() => {
      sequence([
        v("--input"),
        prop(
          invoke(fixture.val, [v("reference-merge-base.layout.json")]),
          "pathname",
        ),
        v("--incoming"),
        prop(
          invoke(fixture.val, [v("reference-merge-incoming.layout.json")]),
          "pathname",
        ),
        v("--prefix"),
        v("left"),
        v("--translation-mm"),
        v("30,40,10"),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "merge reuses two placed sources, preserving current geometry and exact originals with explicit prefixed identities",
        ),
        v(fn() -> V {
          let original : V = invoke(copy.val, [request.val])
          let result_value : V = invoke(merge_value.val, [])
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [base.val],
          )
          let imported : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [incoming.val],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [request.val, original],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "layout"), "name"),
            prop(base.val, "name"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(prop(result_value, "layout"), "instances"), "map", [
                v(fn(item : V) -> V { return prop(item, "id") }),
              ]),
              sequence([v("panel"), v("left.panel"), v("left.rear")]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(prop(result_value, "layout"), "instances"), v(0)),
              lookup(prop(prop(before, "layout"), "instances"), v(0)),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(result_value, "vertices"), "slice", [v(0), v(4)]),
              prop(before, "vertices"),
            ],
          )
          |> ignore
          let expected : V = sequence([
            sequence([v(55), v(10), v(15)]),
            sequence([v(55), v(70), v(15)]),
            sequence([v(25), v(70), v(15)]),
            sequence([v(25), v(10), v(15)]),
            sequence([v(70), v(90), v(18)]),
            sequence([v(50), v(90), v(18)]),
            sequence([v(50), v(80), v(18)]),
            sequence([v(70), v(80), v(18)]),
          ])
          call(
            call(prop(result_value, "vertices"), "slice", [v(4)]),
            "forEach",
            [
              v(fn(point : V, i : V) -> V {
                return invoke(near.val, [point, lookup(expected, i)])
              }),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(result_value, "triangles"),
              sequence([
                sequence([v(0), v(1), v(2)]),
                sequence([v(0), v(2), v(3)]),
                sequence([v(4), v(5), v(6)]),
                sequence([v(4), v(6), v(7)]),
                sequence([v(8), v(9), v(10)]),
                sequence([v(8), v(10), v(11)]),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "bounds"), "min"),
              sequence([v(0), v(0), v(0)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "bounds"), "max"),
              sequence([v(160), v(120), v(18)]),
            ],
          )
          |> ignore
          for i = v(0); truthy(v(number(i) < 2.0)); i = v(number(i) + 1.0) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  lookup(
                    prop(prop(result_value, "layout"), "instances"),
                    combine(i, v(1)),
                  ),
                  "source",
                ),
                prop(
                  lookup(prop(prop(imported, "layout"), "instances"), i),
                  "source",
                ),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                lookup(prop(result_value, "parts"), combine(i, v(1))),
                "source_sha256",
              ),
              invoke(sha.val, [
                prop(
                  prop(lookup(prop(incoming.val, "instances"), i), "source"),
                  "text",
                ),
              ]),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    lookup(prop(result_value, "parts"), combine(i, v(1))),
                    "transform",
                  ),
                  "rotation_deg",
                ),
                prop(
                  prop(lookup(prop(imported, "parts"), i), "transform"),
                  "rotation_deg",
                ),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  lookup(prop(result_value, "parts"), combine(i, v(1))),
                  "transform",
                ),
                "scale",
              ),
              prop(
                prop(lookup(prop(imported, "parts"), i), "transform"),
                "scale",
              ),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  lookup(prop(result_value, "parts"), combine(i, v(1))),
                  "transform",
                ),
                "center_and_ground",
              ),
              prop(
                prop(lookup(prop(imported, "parts"), i), "transform"),
                "center_and_ground",
              ),
            ])
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "merge"), "parent_layout_sha256"),
            prop(before, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "merge"), "parent_geometry_sha256"),
            prop(before, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "merge"), "incoming_layout_sha256"),
            prop(imported, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "merge"), "incoming_geometry_sha256"),
            prop(imported, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "merge"), "layout_sha256"),
            invoke(sha.val, [
              invoke(
                prop(prop(api_bindings, "dependency_13"), "canonicalJson"),
                [prop(result_value, "layout")],
              ),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "merge"), "geometry_sha256"),
            invoke(sha.val, [
              invoke(
                prop(prop(api_bindings, "dependency_13"), "canonicalJson"),
                [
                  obj([
                    ("units", v("mm")),
                    ("vertices", prop(result_value, "vertices")),
                    ("triangles", prop(result_value, "triangles")),
                  ]),
                ],
              ),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(prop(result_value, "merge"), "instances"), v(0)),
              obj([
                ("incoming_instance_id", v("panel")),
                ("instance_id", v("left.panel")),
                ("before_translation_mm", sequence([v(10), v(0), v(5)])),
                ("after_translation_mm", sequence([v(40), v(40), v(15)])),
              ]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "zero/negative offsets, repeat import with a new prefix and independent post-merge edits retain the arrangement",
        ),
        v(fn() -> V {
          let unchanged : V = invoke(merge_value.val, [
            obj([("translation_mm", sequence([v(0), v(0), v(0)]))]),
          ])
          let imported : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [incoming.val],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(unchanged, "vertices"), "slice", [v(4)]),
              prop(imported, "vertices"),
            ],
          )
          |> ignore
          let result_value : V = invoke(merge_value.val, [
            obj([
              ("layout", prop(invoke(merge_value.val, []), "layout")),
              ("id_prefix", v("right")),
              ("translation_mm", sequence([v(-30.0), v(-40.0), v(-10.0)])),
            ]),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "instance_count"),
            v(5),
          ])
          |> ignore
          call(prop(imported, "vertices"), "forEach", [
            v(fn(point : V, i : V) -> V {
              return invoke(near.val, [
                lookup(prop(result_value, "vertices"), combine(i, v(12))),
                call(point, "map", [
                  v(fn(n : V, axis : V) -> V {
                    return combine(
                      n,
                      lookup(sequence([v(-30.0), v(-40.0), v(-10.0)]), axis),
                    )
                  }),
                ]),
              ])
            }),
          ])
          |> ignore
          let edited : V = invoke(copy.val, [prop(result_value, "layout")])
          put(
            prop(
              prop(lookup(prop(edited, "instances"), v(1)), "transform"),
              "translation_mm",
            ),
            string(v(2)),
            combine(
              lookup(
                prop(
                  prop(lookup(prop(edited, "instances"), v(1)), "transform"),
                  "translation_mm",
                ),
                v(2),
              ),
              v(7),
            ),
          )
          |> ignore
          let recomposed : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [edited],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(recomposed, "vertices"), "slice", [v(8)]),
              call(prop(result_value, "vertices"), "slice", [v(8)]),
            ],
          )
          |> ignore
          invoke(near.val, [
            lookup(prop(recomposed, "vertices"), v(4)),
            sequence([v(55), v(10), v(22)]),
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
          "binary sources and selected OBJ/GLB content retain original bytes and selections after merge and reopen",
        ),
        v(fn() -> V {
          promise(() => {
            let sources : V = sequence([
              obj([
                ("input_format", v("obj")),
                ("units", v("cm")),
                (
                  "text",
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [
                        invoke(fixture.val, [v("reference-shelf-assembly.obj")]),
                        v("utf8"),
                      ],
                    )
                  }),
                ),
                ("part_ids", sequence([v("object-2")])),
              ]),
            ])
            for
              element_5525 in entries(
                sequence([
                  sequence([
                    v("reference-tetrahedron-binary.stl"),
                    v("stl"),
                    v("cm"),
                  ]),
                  sequence([
                    v("reference-tetrahedron-be.ply"),
                    v("ply"),
                    v("in"),
                  ]),
                  sequence([v("reference-scene.glb"), v("glb"), v("m")]),
                ]),
              ) {
              let group_5525 : V = element_5525
              let file : V = opt(group_5525, "0")
              let input_format : V = opt(group_5525, "1")
              let units : V = opt(group_5525, "2")
              let data_base64 : V = call(
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    invoke(fixture.val, [file]),
                  ])
                }),
                "toString",
                [v("base64")],
              )
              let source : V = obj([
                ("input_format", input_format),
                ("units", units),
                ("data_base64", data_base64),
              ])
              if truthy(v(same(input_format, v("glb")))) {
                @host.checked(() => {
                  put(
                    source,
                    "node_ids",
                    sequence([
                      prop(
                        lookup(
                          prop(
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_12"),
                                "importReferenceMesh",
                              ),
                              [source],
                            ),
                            "glb_nodes",
                          ),
                          v(0),
                        ),
                        "node_index",
                      ),
                    ]),
                  )
                })
                |> ignore
              }
              @host.checked(() => call(sources, "push", [source])) |> ignore
            }
            let portable : V = @host.checked(() => {
              obj([
                ("contract_id", prop(base.val, "contract_id")),
                ("name", v("mixed-sources")),
                (
                  "instances",
                  call(sources, "map", [
                    v(fn(source : V, i : V) -> V {
                      return obj([
                        ("id", v("part-" + string(i))),
                        ("source", source),
                      ])
                    }),
                  ]),
                ),
              ])
            })
            let result_value : V = @host.checked(() => {
              invoke(merge_value.val, [obj([("incoming_layout", portable)])])
            })
            let normalized : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_9"),
                  "composeReferenceLayout",
                ),
                [portable],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(
                    call(
                      prop(prop(result_value, "layout"), "instances"),
                      "slice",
                      [v(1)],
                    ),
                    "map",
                    [v(fn(item : V) -> V { return prop(item, "source") })],
                  ),
                  call(prop(prop(normalized, "layout"), "instances"), "map", [
                    v(fn(item : V) -> V { return prop(item, "source") }),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(
                    call(prop(result_value, "parts"), "slice", [v(1)]),
                    "map",
                    [
                      v(fn(item : V) -> V { return prop(item, "source_sha256") }),
                    ],
                  ),
                  call(prop(normalized, "parts"), "map", [
                    v(fn(item : V) -> V { return prop(item, "source_sha256") }),
                  ]),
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
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_9"),
                        "composeReferenceLayout",
                      ),
                      [
                        call(global_value("JSON"), "parse", [
                          prop(prop(result_value, "exports"), "layout"),
                        ]),
                      ],
                    ),
                    "layout",
                  ),
                  prop(result_value, "layout"),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "merged editable layout and all existing derived formats reopen with the same source and geometry identities",
        ),
        v(fn() -> V {
          let result_value : V = invoke(merge_value.val, [])
          let reopened : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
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
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(reopened, "exports"), prop(result_value, "exports")],
          )
          |> ignore
          let obj_value : V = invoke(
            prop(prop(api_bindings, "dependency_12"), "importReferenceMesh"),
            [
              obj([
                ("input_format", v("obj")),
                ("units", v("mm")),
                ("text", prop(prop(result_value, "exports"), "obj")),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(obj_value, "vertices"), prop(result_value, "vertices")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(obj_value, "triangles"), prop(result_value, "triangles")],
          )
          |> ignore
          let stl : V = invoke(
            prop(prop(api_bindings, "dependency_12"), "importReferenceMesh"),
            [
              obj([
                ("input_format", v("stl")),
                ("units", v("mm")),
                ("text", prop(prop(result_value, "exports"), "stl")),
              ]),
            ],
          )
          invoke(near.val, [
            prop(prop(stl, "bounds"), "max"),
            sequence([v(160), v(120), v(18)]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(stl, "triangle_count"),
            v(6),
          ])
          |> ignore
          let drawing : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "drawReferenceLayout"),
            [prop(reopened, "layout")],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(drawing, "layout_sha256"),
            prop(result_value, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(drawing, "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(drawing, "exports"), "svg"),
            prop(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_10"),
                    "drawReferenceLayout",
                  ),
                  [prop(result_value, "layout")],
                ),
                "exports",
              ),
              "svg",
            ),
          ])
          |> ignore
          let glb : V = invoke(
            prop(
              prop(api_bindings, "dependency_11"),
              "exportReferenceLayoutGlb",
            ),
            [prop(reopened, "layout")],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              glb,
              invoke(
                prop(
                  prop(api_bindings, "dependency_11"),
                  "exportReferenceLayoutGlb",
                ),
                [prop(result_value, "layout")],
              ),
            ],
          )
          |> ignore
          let chunk : V = call(global_value("JSON"), "parse", [
            call(
              call(
                call(glb, "subarray", [
                  v(20),
                  combine(v(20), call(glb, "readUInt32LE", [v(12)])),
                ]),
                "toString",
                [v("utf8")],
              ),
              "trim",
              [],
            ),
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(chunk, "nodes"), "map", [
                v(fn(node : V) -> V { return prop(node, "name") }),
              ]),
              sequence([v("panel"), v("left.panel"), v("left.rear")]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "prefix collisions and invalid/oversized merged geometry reject without mutating either input",
        ),
        v(fn() -> V {
          let original : V = invoke(copy.val, [request.val])
          for
            id_prefix in entries(
              sequence([
                v(""),
                absent,
                v(2),
                v("has space"),
                v(".starts-dot"),
                call(v("a"), "repeat", [v(80)]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(merge_value.val, [
                    obj([("id_prefix", id_prefix)]),
                  ])
                }),
                obj([("code", v("invalid-reference-layout-merge"))]),
              ],
            )
            |> ignore
          }
          for
            translation_mm in entries(
              sequence([
                absent,
                sequence([]),
                sequence([v(0), v(0)]),
                sequence([v(0), v(0), v(0), v(0)]),
                sequence([v(0), v("1"), v(0)]),
                sequence([global_value("NaN"), v(0), v(0)]),
                sequence([global_value("Infinity"), v(0), v(0)]),
                sequence([combine(v(1000000000.0), v(1)), v(0), v(0)]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(merge_value.val, [
                    obj([("translation_mm", translation_mm)]),
                  ])
                }),
                obj([("code", v("invalid-reference-layout-merge"))]),
              ],
            )
            |> ignore
          }
          for
            input in entries(
              sequence([
                absent,
                sequence([]),
                obj([]),
                merge([
                  obj([]),
                  request.val,
                  obj([("url", v("https://invalid"))]),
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
                      "mergeReferenceLayouts",
                    ),
                    [input],
                  )
                }),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(merge_value.val, [
                obj([("layout", prop(invoke(merge_value.val, []), "layout"))]),
              ])
            }),
            make(global_value("RegExp"), [v("already exists"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(merge_value.val, [
                obj([("id_prefix", call(v("a"), "repeat", [v(79)]))]),
              ])
            }),
            make(global_value("RegExp"), [v("80 characters"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(merge_value.val, [
                obj([
                  ("translation_mm", sequence([v(1000000000.0), v(0), v(0)])),
                ]),
              ])
            }),
            make(global_value("RegExp"), [
              v("1000000000|1e9|1e\\+9|coordinate"),
              v("i"),
            ]),
          ])
          |> ignore
          let full : V = merge([
            obj([]),
            base.val,
            obj([
              (
                "instances",
                call(global_value("Array"), "from", [
                  obj([("length", v(15))]),
                  v(fn(__value : V, i : V) -> V {
                    return merge([
                      obj([]),
                      invoke(copy.val, [
                        lookup(prop(base.val, "instances"), v(0)),
                      ]),
                      obj([("id", v("part-" + string(i)))]),
                    ])
                  }),
                ]),
              ),
            ]),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(merge_value.val, [obj([("layout", full)])])
            }),
            make(global_value("RegExp"), [v("16 instances"), v("")]),
          ])
          |> ignore
          let heavy : V = merge([
            obj([]),
            base.val,
            obj([
              (
                "instances",
                call(global_value("Array"), "from", [
                  obj([("length", v(3))]),
                  v(fn(__value : V, i : V) -> V {
                    return obj([
                      ("id", v("heavy-" + string(i))),
                      (
                        "source",
                        merge([
                          obj([]),
                          prop(
                            lookup(prop(base.val, "instances"), v(0)),
                            "source",
                          ),
                          obj([
                            (
                              "text",
                              combine(
                                combine(
                                  prop(
                                    prop(
                                      lookup(prop(base.val, "instances"), v(0)),
                                      "source",
                                    ),
                                    "text",
                                  ),
                                  v("#"),
                                ),
                                call(v("x"), "repeat", [v(350000)]),
                              ),
                            ),
                          ]),
                        ]),
                      ),
                    ])
                  }),
                ]),
              ),
            ]),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(merge_value.val, [
                obj([("layout", heavy), ("incoming_layout", heavy)]),
              ])
            }),
            make(global_value("RegExp"), [v("2000000"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(merge_value.val, [
                obj([
                  (
                    "incoming_layout",
                    merge([
                      obj([]),
                      incoming.val,
                      obj([("instances", sequence([]))]),
                    ]),
                  ),
                ]),
              ])
            }),
            make(global_value("RegExp"), [v("1 through 16"), v("")]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [request.val, original],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "actual CLI exports, default zero offset, no-clobber files and diagnostics agree with API",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => invoke(workdir.val, []))
            let output : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_7"), "default"),
                "join",
                [dir, v("merged.layout.json")],
              )
            })
            let mut result_value : V = @host.checked(() => {
              invoke(run.val, [
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [args.val])),
                    sequence([v("--output")]),
                    sequence([output]),
                  ]).cast(),
                ),
              ])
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
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              }),
              prop(prop(invoke(merge_value.val, []), "exports"), "layout"),
            ])
            |> ignore
            @host.checked(() => {
              result_value = invoke(run.val, [
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [args.val])),
                    sequence([v("--output")]),
                    sequence([output]),
                  ]).cast(),
                ),
              ])
              result_value
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(result_value, "status"), v(1)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(result_value, "stderr"),
                  make(global_value("RegExp"), [v("EEXIST"), v("")]),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              }),
              prop(prop(invoke(merge_value.val, []), "exports"), "layout"),
            ])
            |> ignore
            for
              format in entries(
                sequence([v("layout"), v("json"), v("obj"), v("stl")]),
              ) {
              @host.checked(() => {
                result_value = invoke(run.val, [
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [args.val])),
                      sequence([v("--format")]),
                      sequence([format]),
                    ]).cast(),
                  ),
                ])
                result_value
              })
              |> ignore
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
                    prop(result_value, "stdout"),
                    if truthy(v(same(format, v("json")))) {
                      combine(
                        call(global_value("JSON"), "stringify", [
                          invoke(merge_value.val, []),
                          absent,
                          v(2),
                        ]),
                        v("\n"),
                      )
                    } else {
                      lookup(
                        prop(invoke(merge_value.val, []), "exports"),
                        format,
                      )
                    },
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => {
              result_value = invoke(run.val, [
                call(args.val, "slice", [v(0), v(6)]),
              ])
              result_value
            })
            |> ignore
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
                  prop(result_value, "stdout"),
                  prop(
                    prop(
                      invoke(merge_value.val, [
                        obj([("translation_mm", sequence([v(0), v(0), v(0)]))]),
                      ]),
                      "exports",
                    ),
                    "layout",
                  ),
                ],
              )
            })
            |> ignore
            for
              extra in entries(
                sequence([
                  sequence([v("--format"), v("svg")]),
                  sequence([v("--prefix"), v("duplicate")]),
                  sequence([v("--url"), v("bad")]),
                  sequence([v("--output")]),
                ]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      invoke(run.val, [
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [args.val])),
                            v(call(global_value("Array"), "from", [extra])),
                          ]).cast(),
                        ),
                      ]),
                      "status",
                    ),
                    v(1),
                  ],
                )
              })
              |> ignore
            }
            for
              value in entries(
                sequence([
                  v("1,,3"),
                  v("0x10,0,0"),
                  v("NaN,0,0"),
                  v("0,0"),
                  v("1,2,3,4"),
                  v("1e999,0,0"),
                ]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      invoke(run.val, [
                        sequence(
                          spread([
                            v(
                              call(global_value("Array"), "from", [
                                call(args.val, "slice", [v(0), v(6)]),
                              ]),
                            ),
                            sequence([v("--translation-mm")]),
                            sequence([value]),
                          ]).cast(),
                        ),
                      ]),
                      "status",
                    ),
                    v(1),
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run.val, [
                      sequence(
                        spread([
                          v(
                            call(global_value("Array"), "from", [
                              call(args.val, "slice", [v(0), v(6)]),
                            ]),
                          ),
                          sequence([v("--translation-mm")]),
                          sequence([v("-3e1,+4.0e1,.5")]),
                        ]).cast(),
                      ),
                    ]),
                    "status",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "CLI rejects malformed UTF-8, JSON and oversized incoming files without creating outputs",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => invoke(workdir.val, []))
            for
              element_11038 in entries(
                sequence([
                  sequence([
                    v("bad.json"),
                    call(global_value("Buffer"), "from", [sequence([v(255)])]),
                  ]),
                  sequence([
                    v("huge.json"),
                    call(global_value("Buffer"), "alloc", [v(3000001), v(32)]),
                  ]),
                  sequence([v("syntax.json"), v("{broken")]),
                ]),
              ) {
              let group_11038 : V = element_11038
              let name : V = opt(group_11038, "0")
              let bytes : V = opt(group_11038, "1")
              let file : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_7"), "default"),
                  "join",
                  [dir, name],
                )
              })
              let output : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_7"), "default"),
                  "join",
                  [dir, v(string(name) + ".out")],
                )
              })
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                  file, bytes,
                ])
              })
              |> ignore
              let result_value : V = @host.checked(() => {
                invoke(run.val, [
                  sequence([
                    v("--input"),
                    lookup(args.val, v(1)),
                    v("--incoming"),
                    file,
                    v("--prefix"),
                    v("new"),
                    v("--output"),
                    output,
                  ]),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(result_value, "status"), v(1)],
                )
              })
              |> ignore
              wait(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "rejects",
                  [
                    invoke(prop(prop(api_bindings, "dependency_2"), "access"), [
                      output,
                    ]),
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
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "real loopback HTTP merge is the same workflow; useful failures and served script syntax are verified",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let server : V = {
              let arguments : FixedArray[V] = [
                obj([("workspaceRoot", wait(() => invoke(workdir.val, [])))]),
              ]
              @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_14"),
                    "createOperatorServer",
                  ),
                  arguments,
                )
              })
            }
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
            @host.checked(() => {
              call(t, "after", [
                v(fn() -> V {
                  return make(global_value("Promise"), [
                    v(fn(resolve : V) -> V {
                      return call(server, "close", [resolve])
                    }),
                  ])
                }),
              ])
            })
            |> ignore
            let url : V = @host.checked(() => {
              v(
                "http://127.0.0.1:" +
                string(prop(call(server, "address", []), "port")),
              )
            })
            let send : V = v(fn(body : V) -> V {
              return invoke(global_value("fetch"), [
                v(string(url) + "/api/reference-layout/merge"),
                obj([("method", v("POST")), ("body", body)]),
              ])
            })
            let response : V = wait(() => {
              invoke(send, [
                call(global_value("JSON"), "stringify", [request.val]),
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
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => call(response, "json", [])),
                invoke(merge_value.val, []),
              ],
            )
            |> ignore
            for
              body in entries(
                sequence([
                  v("{broken"),
                  v("{}"),
                  call(v(" "), "repeat", [v(3000001)]),
                  call(global_value("JSON"), "stringify", [
                    merge([
                      obj([]),
                      request.val,
                      obj([
                        ("layout", prop(invoke(merge_value.val, []), "layout")),
                      ]),
                    ]),
                  ]),
                ]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(wait(() => invoke(send, [body])), "status"), v(400)],
              )
              |> ignore
            }
            let html : V = {
              let pending_item = call(
                wait(() => {
                  invoke(global_value("fetch"), [
                    v(string(url) + "/reference-layout"),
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
                    v("Merge saved arrangement"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let syntax : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "spawnSync"), [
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
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "actual UI merge handlers preserve edits and failures, clear stale outputs, ignore repeated clicks and reopen editable downloads",
        ),
        v(fn() -> V {
          promise(() => {
            let html : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                make(global_value("URL"), [
                  v("../ui/reference-layout/index.html"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                v("utf8"),
              ])
            })
            let elements : V = @host.checked(() => make(global_value("Map"), []))
            let blobs : V = @host.checked(() => make(global_value("Map"), []))
            let revoked : V = sequence([])
            let calls : V = sequence([])
            let mut serial : V = v(0)
            let mut fail : V = v(false)
            let mut hold : V = absent
            let mut mismatch : V = v(false)
            fn el(id : V) -> V {
              if truthy(v(!truthy(call(elements, "has", [id])))) {
                call(elements, "set", [
                  id,
                  accessor(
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
                        @host.wrap_method(fn(
                          receiver : V,
                          _args_list : V,
                        ) -> V {
                          put(receiver, "children", sequence([])) |> ignore
                          undef()
                        }),
                      ),
                      (
                        "append",
                        @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                          let items : V = @host.call(args_list, "slice", [
                            @host.v(0),
                          ])
                          call(
                            prop(receiver, "children"),
                            "push",
                            spread([
                              v(call(global_value("Array"), "from", [items])),
                            ]).cast(),
                          )
                          |> ignore
                          undef()
                        }),
                      ),
                    ]),
                    "selectedOptions",
                    @host.wrap_method(fn(receiver : V, _args_list : V) -> V {
                      return call(prop(receiver, "children"), "filter", [
                        v(fn(c : V) -> V { return prop(c, "selected") }),
                      ])
                    }),
                  ),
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
                            call(global_value("JSON"), "stringify", [base.val])
                          })
                        })
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            let file : V = @host.checked(() => {
              obj([
                ("name", v("incoming.layout.json")),
                ("size", v(2000)),
                (
                  "arrayBuffer",
                  v(fn() -> V {
                    promise(() => {
                      return @host.checked(() => {
                        prop(
                          call(global_value("Uint8Array"), "from", [
                            call(global_value("Buffer"), "from", [
                              call(global_value("JSON"), "stringify", [
                                incoming.val,
                              ]),
                            ]),
                          ]),
                          "buffer",
                        )
                      })
                    })
                  }),
                ),
              ])
            })
            @host.checked(() => {
              put(el(v("merge-file")), "files", sequence([file]))
            })
            |> ignore
            @host.checked(() => put(el(v("merge-prefix")), "value", v("left")))
            |> ignore
            @host.checked(() => {
              call(
                sequence([v("merge-x"), v("merge-y"), v("merge-z")]),
                "forEach",
                [
                  v(fn(id : V, i : V) -> V {
                    return put(
                      el(id),
                      "value",
                      invoke(global_value("String"), [
                        lookup(prop(request.val, "translation_mm"), i),
                      ]),
                    )
                  }),
                ],
              )
            })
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
                      (
                        "createTextNode",
                        v(fn(text : V) -> V {
                          return obj([("textContent", text)])
                        }),
                      ),
                    ]),
                  ),
                  ("Blob", global_value("Blob")),
                  ("TextDecoder", global_value("TextDecoder")),
                  (
                    "btoa",
                    v(fn(value : V) -> V {
                      return call(
                        call(global_value("Buffer"), "from", [
                          value,
                          v("binary"),
                        ]),
                        "toString",
                        [v("base64")],
                      )
                    }),
                  ),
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
                      (
                        "revokeObjectURL",
                        v(fn(url : V) -> V {
                          call(revoked, "push", [url]) |> ignore
                          undef()
                        }),
                      ),
                    ]),
                  ),
                  (
                    "fetch",
                    v(fn(url : V, options : V) -> V {
                      promise(() => {
                        let input : V = @host.checked(() => {
                          call(global_value("JSON"), "parse", [
                            prop(options, "body"),
                          ])
                        })
                        @host.checked(() => {
                          call(calls, "push", [
                            obj([("url", url), ("input", input)]),
                          ])
                        })
                        |> ignore
                        if truthy(
                            @host.checked(() => {
                              call(url, "endsWith", [v("/merge")])
                            }),
                          ) {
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
                          if truthy(fail) {
                            return obj([
                              ("ok", v(false)),
                              (
                                "json",
                                v(fn() -> V {
                                  promise(() => {
                                    return obj([
                                      ("message", v("Merge unavailable")),
                                    ])
                                  })
                                }),
                              ),
                            ])
                          }
                          let attempted = wrap_async(() => {
                            let next : V = @host.checked(() => {
                              invoke(
                                prop(
                                  prop(api_bindings, "dependency_8"),
                                  "mergeReferenceLayouts",
                                ),
                                [input],
                              )
                            })
                            if truthy(mismatch) {
                              @host.checked(() => {
                                put(
                                  prop(next, "merge"),
                                  "parent_layout_sha256",
                                  call(v("0"), "repeat", [v(64)]),
                                )
                              })
                              |> ignore
                            }
                            return obj([
                              ("ok", v(true)),
                              (
                                "json",
                                v(fn() -> V { promise(() => { return next }) }),
                              ),
                            ])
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
                        }
                        if truthy(
                            @host.checked(() => {
                              call(url, "endsWith", [v("/drawing")])
                            }),
                          ) {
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
                                          prop(api_bindings, "dependency_10"),
                                          "drawReferenceLayout",
                                        ),
                                        [input],
                                      )
                                    })
                                  })
                                }),
                              ),
                            ])
                          })
                        }
                        if truthy(
                            @host.checked(() => {
                              call(url, "endsWith", [v("/glb")])
                            }),
                          ) {
                          return @host.checked(() => {
                            obj([
                              ("ok", v(true)),
                              (
                                "arrayBuffer",
                                v(fn() -> V {
                                  promise(() => {
                                    return @host.checked(() => {
                                      invoke(
                                        prop(
                                          prop(api_bindings, "dependency_11"),
                                          "exportReferenceLayoutGlb",
                                        ),
                                        [input],
                                      )
                                    })
                                  })
                                }),
                              ),
                            ])
                          })
                        }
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
                                        "composeReferenceLayout",
                                      ),
                                      [input],
                                    )
                                  })
                                })
                              }),
                            ),
                          ])
                        })
                      })
                    }),
                  ),
                ]),
              ]
              @host.checked(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_5"), "runInNewContext"),
                  arguments,
                )
              })
            })
            |> ignore
            let event : V = obj([("preventDefault", v(fn() -> V { undef() }))])
            let mut submit : V = undef()
            submit = v(fn() -> V {
              return call(prop(el(v("merge-form")), "handlers"), "submit", [
                event,
              ])
            })
            wait(() => invoke(submit, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), v(0)],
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
                [prop(el(v("merge-controls")), "disabled"), v(false)],
              )
            })
            |> ignore
            wait(() => {
              call(prop(el(v("drawing-export")), "handlers"), "click", [])
            })
            |> ignore
            wait(() => call(prop(el(v("glb-export")), "handlers"), "click", []))
            |> ignore
            let original_links : V = prop(el(v("downloads")), "children")
            let drawing_url : V = prop(
              lookup(prop(el(v("drawing-download")), "children"), v(0)),
              "href",
            )
            let glb_url : V = prop(
              lookup(prop(el(v("glb-download")), "children"), v(0)),
              "href",
            )
            for mode in entries(sequence([v("failure"), v("mismatch")])) {
              @host.checked(() => {
                fail = v(same(mode, v("failure")))
                fail
              })
              |> ignore
              @host.checked(() => {
                mismatch = v(same(mode, v("mismatch")))
                mismatch
              })
              |> ignore
              wait(() => invoke(submit, [])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(el(v("downloads")), "children"), original_links],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      lookup(prop(el(v("drawing-download")), "children"), v(0)),
                      "href",
                    ),
                    drawing_url,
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
                    make(global_value("RegExp"), [
                      v("Merge unavailable|does not match"),
                      v(""),
                    ]),
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => {
              fail = v(false)
              fail
            })
            |> ignore
            @host.checked(() => {
              mismatch = v(false)
              mismatch
            })
            |> ignore
            @host.checked(() => put(el(v("tx")), "value", v("7"))) |> ignore
            @host.checked(() => call(prop(el(v("tx")), "handlers"), "input", []))
            |> ignore
            let count : V = prop(calls, "length")
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("merge-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => invoke(submit, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), count],
              )
            })
            |> ignore
            wait(() => {
              call(prop(el(v("edit-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              hold = v(true)
              hold
            })
            |> ignore
            let pending : V = @host.checked(() => invoke(submit, []))
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setImmediate"), [resolve])
                }),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("merge-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            let pending_count : V = prop(calls, "length")
            wait(() => invoke(submit, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), pending_count],
              )
            })
            |> ignore
            let release : V = hold
            @host.checked(() => {
              hold = absent
              hold
            })
            |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(
                    prop(
                      call(calls, "findLast", [
                        v(fn(c : V) -> V {
                          return call(prop(c, "url"), "endsWith", [v("/merge")])
                        }),
                      ]),
                      "input",
                    ),
                    "translation_mm",
                  ),
                  sequence([v(30), v(40), v(10)]),
                ],
              )
            })
            |> ignore
            let saved_link : V = @host.checked(() => {
              call(prop(el(v("downloads")), "children"), "find", [
                v(fn(c : V) -> V {
                  return call(prop(c, "download"), "endsWith", [
                    v(".layout.json"),
                  ])
                }),
              ])
            })
            let saved : V = call(global_value("JSON"), "parse", [
              wait(() => {
                call(call(blobs, "get", [prop(saved_link, "href")]), "text", [])
              }),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  lookup(
                    prop(
                      prop(lookup(prop(saved, "instances"), v(0)), "transform"),
                      "translation_mm",
                    ),
                    v(0),
                  ),
                  v(7),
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
                    prop(lookup(prop(saved, "instances"), v(1)), "source"),
                    "text",
                  ),
                  prop(
                    prop(
                      lookup(prop(incoming.val, "instances"), v(0)),
                      "source",
                    ),
                    "text",
                  ),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(prop(saved, "instances"), "map", [
                    v(fn(item : V) -> V { return prop(item, "id") }),
                  ]),
                  sequence([v("panel"), v("left.panel"), v("left.rear")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("selected")), "value"), v("left.panel")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(el(v("status")), "textContent"),
                  make(global_value("RegExp"), [v("Merged 2 instances"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(el(v("drawing-download")), "children"), "length"),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(el(v("glb-download")), "children"), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(revoked, "includes", [drawing_url]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(revoked, "includes", [glb_url]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("measure-a-instance")), "value"), v("")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("measure-a-vertex")), "value"), v("")],
              )
            })
            |> ignore
            let report : V = @host.checked(() => {
              call(prop(el(v("downloads")), "children"), "find", [
                v(fn(c : V) -> V {
                  return call(prop(c, "download"), "endsWith", [
                    v(".report.json"),
                  ])
                }),
              ])
            })
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  call(global_value("JSON"), "parse", [
                    wait(() => {
                      call(call(blobs, "get", [prop(report, "href")]), "text", [])
                    }),
                  ]),
                  "merge",
                ),
                "added_instance_count",
              ),
              v(2),
            ])
            |> ignore
            let last_good : V = prop(el(v("downloads")), "children")
            wait(() => invoke(submit, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("downloads")), "children"), last_good],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(el(v("status")), "textContent"),
                  make(global_value("RegExp"), [v("already exists"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => put(el(v("merge-prefix")), "value", v("right")))
            |> ignore
            wait(() => invoke(submit, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(el(v("status")), "textContent"),
                  make(global_value("RegExp"), [
                    v("right.panel, right.rear"),
                    v(""),
                  ]),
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
                    ("size", v(1000)),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("JSON"), "stringify", [saved])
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
            wait(() => {
              call(prop(el(v("drawing-export")), "handlers"), "click", [])
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                call(
                  call(blobs, "get", [
                    prop(
                      lookup(prop(el(v("drawing-download")), "children"), v(0)),
                      "href",
                    ),
                  ]),
                  "text",
                  [],
                )
              }),
              prop(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_10"),
                      "drawReferenceLayout",
                    ),
                    [saved],
                  ),
                  "exports",
                ),
                "svg",
              ),
            ])
            |> ignore
            let reopened_links : V = prop(el(v("downloads")), "children")
            for
              bad in entries(
                sequence([
                  merge([
                    obj([]),
                    file,
                    obj([
                      (
                        "arrayBuffer",
                        v(fn() -> V {
                          promise(() => {
                            return @host.checked(() => {
                              prop(
                                call(global_value("Uint8Array"), "from", [
                                  sequence([v(255)]),
                                ]),
                                "buffer",
                              )
                            })
                          })
                        }),
                      ),
                    ]),
                  ]),
                  merge([obj([]), file, obj([("size", v(3000001))])]),
                ]),
              ) {
              @host.checked(() => {
                put(el(v("merge-file")), "files", sequence([bad]))
              })
              |> ignore
              wait(() => invoke(submit, [])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(el(v("downloads")), "children"), reopened_links],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "match",
                  [
                    prop(el(v("status")), "textContent"),
                    make(global_value("RegExp"), [
                      v("encoded data|encoding|3000000"),
                      v("i"),
                    ]),
                  ],
                )
              })
              |> ignore
            }
            while truthy(
                    v(same(prop(el(v("merge-controls")), "disabled"), v(false))),
                  ) {
              wait(() => call(prop(el(v("remove")), "handlers"), "click", []))
              |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("merge-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
