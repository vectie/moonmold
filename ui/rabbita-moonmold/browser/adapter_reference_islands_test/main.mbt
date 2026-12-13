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
  default_value,
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let fixture : Ref[V] = Ref(undef())

///|
let layout : Ref[V] = Ref(undef())

///|
let request : Ref[V] = Ref(undef())

///|
let one : Ref[V] = Ref(undef())

///|
let inspect : Ref[V] = Ref(undef())

///|
let split : Ref[V] = Ref(undef())

///|
let faces : Ref[V] = Ref(undef())

///|
let temporary : Ref[V] = Ref(undef())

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
    fixture.val = @host.checked(() => {
      make(global_value("URL"), [
        v("../fixtures/reference-islands.layout.json"),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    layout.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          fixture.val,
          v("utf8"),
        ])
      }),
    ])
    request.val = obj([("layout", layout.val), ("instance_id", v("brackets"))])
    one.val = v(fn(text : V, arg_1 : V) -> V {
      let transform : V = default_value(arg_1, () => obj([]))
      return obj([
        ("contract_id", prop(layout.val, "contract_id")),
        ("name", v("one")),
        (
          "instances",
          sequence([
            obj([
              ("id", v("mesh")),
              (
                "source",
                obj([
                  ("input_format", v("obj")),
                  ("units", v("mm")),
                  ("text", text),
                ]),
              ),
              ("transform", transform),
            ]),
          ]),
        ),
      ])
    })
    inspect.val = v(fn(model : V) -> V {
      return invoke(
        prop(prop(api_bindings, "dependency_10"), "inspectReferenceIslands"),
        [obj([("layout", model), ("instance_id", v("mesh"))])],
      )
    })
    split.val = v(fn(model : V) -> V {
      return invoke(
        prop(prop(api_bindings, "dependency_10"), "splitReferenceIslands"),
        [obj([("layout", model), ("instance_id", v("mesh"))])],
      )
    })
    faces.val = v(fn(result_value : V) -> V {
      return call(
        call(prop(result_value, "triangles"), "map", [
          v(fn(triangle : V) -> V {
            return call(global_value("JSON"), "stringify", [
              call(triangle, "map", [
                v(fn(i : V) -> V {
                  return lookup(prop(result_value, "vertices"), i)
                }),
              ]),
            ])
          }),
        ]),
        "sort",
        [],
      )
    })
    temporary.val = v(fn(t : V) -> V {
      promise(() => {
        let dir : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
            call(prop(prop(api_bindings, "dependency_6"), "default"), "join", [
              invoke(prop(prop(api_bindings, "dependency_5"), "tmpdir"), []),
              v("moonmold-islands-"),
            ]),
          ])
        })
        @host.checked(() => {
          call(t, "after", [
            v(fn() -> V {
              return invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
                dir,
                obj([("recursive", v(true)), ("force", v(true))]),
              ])
            }),
          ])
        })
        |> ignore
        return dir
      })
    })
    cli.val = @host.checked(() => {
      prop(
        make(global_value("URL"), [
          v("../bin/moonmold-reference-islands.mjs"),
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
    args.val = sequence([
      v("--input"),
      prop(fixture.val, "pathname"),
      v("--instance"),
      v("brackets"),
    ])
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "inspect unnamed interleaved STL regions then separate them into editable placements with exact triangle lineage",
        ),
        v(fn() -> V {
          let original : V = invoke(global_value("structuredClone"), [
            request.val,
          ])
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
            [layout.val],
          )
          let report : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "inspectReferenceIslands"),
            [request.val],
          )
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "splitReferenceIslands"),
            [request.val],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [request.val, original],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "component_count"),
            v(2),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "resulting_instance_count"),
            v(3),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(report, "components"), "map", [
                v(fn(item : V) -> V {
                  return prop(item, "parent_local_triangle_indices")
                }),
              ]),
              sequence([sequence([v(0), v(2)]), sequence([v(1), v(3)])]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(report, "components"), "map", [
                v(fn(item : V) -> V { return prop(item, "triangle_count") }),
              ]),
              sequence([v(2), v(2)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(prop(result_value, "layout"), "instances"), "map", [
                v(fn(item : V) -> V { return prop(item, "id") }),
              ]),
              sequence([
                v("brackets.island-1"),
                v("brackets.island-2"),
                v("marker"),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(prop(result_value, "layout"), "instances"), v(2)),
              lookup(prop(prop(before, "layout"), "instances"), v(1)),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [invoke(faces.val, [result_value]), invoke(faces.val, [before])],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "triangle_count"),
            prop(before, "triangle_count"),
          ])
          |> ignore
          for
            element_2705 in entries(
              call(
                prop(prop(result_value, "island_split"), "components"),
                "entries",
                [],
              ),
            ) {
            let group_2705 : V = element_2705
            let index : V = opt(group_2705, "0")
            let component : V = opt(group_2705, "1")
            let part : V = lookup(prop(result_value, "parts"), index)
            for
              element_2824 in entries(
                call(
                  prop(component, "parent_local_triangle_indices"),
                  "entries",
                  [],
                ),
              ) {
              let group_2824 : V = element_2824
              let local_value : V = opt(group_2824, "0")
              let parent_local : V = opt(group_2824, "1")
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(
                    lookup(
                      prop(result_value, "triangles"),
                      combine(
                        prop(prop(part, "triangle_range"), "start"),
                        local_value,
                      ),
                    ),
                    "map",
                    [
                      v(fn(i : V) -> V {
                        return lookup(prop(result_value, "vertices"), i)
                      }),
                    ],
                  ),
                  call(lookup(prop(before, "triangles"), parent_local), "map", [
                    v(fn(i : V) -> V {
                      return lookup(prop(before, "vertices"), i)
                    }),
                  ]),
                ],
              )
              |> ignore
            }
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  lookup(prop(prop(result_value, "layout"), "instances"), index),
                  "transform",
                ),
                obj([
                  ("scale", v(1)),
                  ("rotation_deg", sequence([v(0), v(0), v(0)])),
                  ("center_and_ground", v(false)),
                  ("translation_mm", sequence([v(0), v(0), v(0)])),
                ]),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  lookup(prop(prop(result_value, "layout"), "instances"), index),
                  "source",
                ),
                "units",
              ),
              v("mm"),
            ])
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "island_split"), "parent_layout_sha256"),
            prop(before, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "island_split"), "parent_geometry_sha256"),
            prop(before, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "island_split"), "layout_sha256"),
            prop(result_value, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "island_split"), "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "source_sha256"),
            call(
              call(
                invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
                  v("sha256"),
                ]),
                "update",
                [
                  prop(
                    prop(lookup(prop(layout.val, "instances"), v(0)), "source"),
                    "text",
                  ),
                ],
              ),
              "digest",
              [v("hex")],
            ),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(report, "connectivity"),
            make(global_value("RegExp"), [v("No tolerance"), v("")]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "edge connectivity crosses coordinate-identical seams without welding; point-only contacts and tiny gaps remain separate",
        ),
        v(fn() -> V {
          let text : V = v(
            "v 0 0 0\nv 2 0 0\nv 0 2 0\nv 2 0 0\nv 0 2 0\nv 2 2 0\nv -1 0 0\nv 0 -1 0\nv 0 0 0.00000001\nv 2 0 0.00000001\nv 0 2 0.00000001\nf 1 2 3\nf 4 6 5\nf 1 7 8\nf 9 10 11\n",
          )
          let model : V = invoke(one.val, [text])
          let report : V = invoke(inspect.val, [model])
          let result_value : V = invoke(split.val, [model])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(report, "components"), "map", [
                v(fn(item : V) -> V {
                  return prop(item, "parent_local_triangle_indices")
                }),
              ]),
              sequence([
                sequence([v(0), v(1)]),
                sequence([v(2)]),
                sequence([v(3)]),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(lookup(prop(result_value, "parts"), v(0)), "vertex_range"),
              "count",
            ),
            v(6),
            v("coordinate-identical seam indices remain distinct"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "vertex_count"),
            v(12),
            v(
              "vertex-only shared index duplicated across independently editable outputs",
            ),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(faces.val, [result_value]),
              invoke(faces.val, [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "composeReferenceLayout",
                  ),
                  [model],
                ),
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
          "overlap without shared edges stays separate, while all triangles sharing a nonmanifold edge connect regardless of winding",
        ),
        v(fn() -> V {
          let model : V = invoke(one.val, [
            v(
              "v 0 0 0\nv 2 0 0\nv 0 2 0\nv 0 -2 0\nv 0 0 2\nv 0.5 0.5 0\nv 1.5 0.5 0\nv 0.5 1.5 0\nf 1 2 3\nf 2 1 4\nf 1 2 5\nf 6 7 8\nf 3 2 1\n",
            ),
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(invoke(inspect.val, [model]), "components"), "map", [
                v(fn(item : V) -> V {
                  return prop(item, "parent_local_triangle_indices")
                }),
              ]),
              sequence([sequence([v(0), v(1), v(2), v(4)]), sequence([v(3)])]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(faces.val, [invoke(split.val, [model])]),
              invoke(faces.val, [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "composeReferenceLayout",
                  ),
                  [model],
                ),
              ]),
              v("duplicates and winding are not repaired or removed"),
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
          "compound placement and grounding are baked once; unused vertices are omitted while recipe retains exact source and transforms",
        ),
        v(fn() -> V {
          let model : V = invoke(one.val, [
            v(
              "v -2 -1 3\nv 0 -1 3\nv -2 1 3\nv 5 0 -1\nv 7 0 -1\nv 5 2 -1\nv 999 999 -100\nf 1 2 3\nf 4 5 6\n",
            ),
            obj([
              ("scale", v(1.25)),
              ("rotation_deg", sequence([v(23), v(-31.0), v(47)])),
              ("center_and_ground", v(true)),
              ("translation_mm", sequence([v(100), v(200), v(17)])),
            ]),
          ])
          put(
            prop(lookup(prop(model, "instances"), v(0)), "source"),
            "units",
            v("cm"),
          )
          |> ignore
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
            [model],
          )
          let report : V = invoke(inspect.val, [model])
          let result_value : V = invoke(split.val, [model])
          let recipe : V = call(global_value("JSON"), "parse", [
            prop(prop(result_value, "exports"), "recipe"),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "unused_vertex_count"),
            v(1),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "vertex_count"),
            v(6),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [invoke(faces.val, [result_value]), invoke(faces.val, [before])],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(recipe, "layout"), prop(before, "layout")],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(recipe, "contract_id"),
            prop(prop(api_bindings, "dependency_10"), "ISLAND_SPLIT_CONTRACT"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                lookup(prop(prop(recipe, "layout"), "instances"), v(0)),
                "source",
              ),
              "text",
            ),
            prop(prop(lookup(prop(model, "instances"), v(0)), "source"), "text"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_10"),
                  "splitReferenceIslands",
                ),
                [recipe],
              ),
              result_value,
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "composeReferenceLayout",
                ),
                [prop(recipe, "layout")],
              ),
              before,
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
          "source-local selections and exact binary payloads survive original recipe; OBJ selection excludes unchosen islands",
        ),
        v(fn() -> V {
          let model : V = invoke(one.val, [
            v(
              "v 0 0 0\nv 1 0 0\nv 0 1 0\nv 5 0 0\nv 6 0 0\nv 5 1 0\nv 9 0 0\nv 10 0 0\nv 9 1 0\no keep\nf 1 2 3\nf 4 5 6\no discard\nf 7 8 9\n",
            ),
          ])
          put(
            prop(lookup(prop(model, "instances"), v(0)), "source"),
            "part_ids",
            sequence([v("object-1")]),
          )
          |> ignore
          let result_value : V = invoke(split.val, [model])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "triangle_count"),
            v(2),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(
                  prop(prop(result_value, "island_split"), "inspection"),
                  "source_selection",
                ),
                "part_ids",
              ),
              sequence([v("object-1")]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(
                  lookup(
                    prop(
                      prop(
                        call(global_value("JSON"), "parse", [
                          prop(prop(result_value, "exports"), "recipe"),
                        ]),
                        "layout",
                      ),
                      "instances",
                    ),
                    v(0),
                  ),
                  "source",
                ),
                "part_ids",
              ),
              sequence([v("object-1")]),
            ],
          )
          |> ignore
          let mesh : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
            [prop(lookup(prop(layout.val, "instances"), v(0)), "source")],
          )
          let binary : V = call(global_value("Buffer"), "alloc", [
            combine(v(84), v(50.0 * number(prop(mesh, "triangle_count")))),
          ])
          call(binary, "writeUInt32LE", [prop(mesh, "triangle_count"), v(80)])
          |> ignore
          for
            element_6975 in entries(
              call(prop(mesh, "triangles"), "entries", []),
            ) {
            let group_6975 : V = element_6975
            let i : V = opt(group_6975, "0")
            let face : V = opt(group_6975, "1")
            for element_7025 in entries(call(face, "entries", [])) {
              let group_7025 : V = element_7025
              let j : V = opt(group_7025, "0")
              let index : V = opt(group_7025, "1")
              for axis = v(0)
                  truthy(v(number(axis) < 3.0))
                  axis = v(number(axis) + 1.0) {
                call(binary, "writeFloatLE", [
                  lookup(lookup(prop(mesh, "vertices"), index), axis),
                  combine(
                    combine(
                      combine(combine(v(84), v(50.0 * number(i))), v(12)),
                      v(number(j) * 12.0),
                    ),
                    v(number(axis) * 4.0),
                  ),
                ])
                |> ignore
              }
            }
          }
          let bytes_model : V = invoke(global_value("structuredClone"), [model])
          put(
            lookup(prop(bytes_model, "instances"), v(0)),
            "source",
            obj([
              ("input_format", v("stl")),
              ("units", v("mm")),
              ("data_base64", call(binary, "toString", [v("base64")])),
            ]),
          )
          |> ignore
          let bytes_result : V = invoke(split.val, [bytes_model])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(prop(bytes_result, "island_split"), "inspection"),
              "component_count",
            ),
            v(2),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(global_value("Buffer"), "from", [
                prop(
                  prop(
                    lookup(
                      prop(
                        prop(
                          call(global_value("JSON"), "parse", [
                            prop(prop(bytes_result, "exports"), "recipe"),
                          ]),
                          "layout",
                        ),
                        "instances",
                      ),
                      v(0),
                    ),
                    "source",
                  ),
                  "data_base64",
                ),
                v("base64"),
              ]),
              binary,
            ],
          )
          |> ignore
          let ply_model : V = invoke(global_value("structuredClone"), [model])
          put(
            lookup(prop(ply_model, "instances"), v(0)),
            "source",
            obj([
              ("input_format", v("ply")),
              ("units", v("mm")),
              (
                "text",
                v(
                  "ply\nformat ascii 1.0\nelement vertex 6\nproperty float x\nproperty float y\nproperty float z\nelement face 2\nproperty list uchar int vertex_indices\nend_header\n0 0 0\n1 0 0\n0 1 0\n5 0 0\n6 0 0\n5 1 0\n3 0 1 2\n3 3 4 5\n",
                ),
              ),
            ]),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                prop(invoke(split.val, [ply_model]), "island_split"),
                "inspection",
              ),
              "component_count",
            ),
            v(2),
          ])
          |> ignore
          let glb : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "exportReferenceLayoutGlb"),
            [layout.val],
          )
          let glb_source : V = obj([
            ("input_format", v("glb")),
            ("units", v("m")),
            ("data_base64", call(glb, "toString", [v("base64")])),
          ])
          put(
            glb_source,
            "node_ids",
            sequence([
              prop(
                lookup(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "importReferenceMesh",
                      ),
                      [glb_source],
                    ),
                    "glb_nodes",
                  ),
                  v(0),
                ),
                "node_index",
              ),
            ]),
          )
          |> ignore
          let glb_model : V = invoke(global_value("structuredClone"), [model])
          put(lookup(prop(glb_model, "instances"), v(0)), "source", glb_source)
          |> ignore
          let glb_result : V = invoke(split.val, [glb_model])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(prop(glb_result, "island_split"), "inspection"),
              "component_count",
            ),
            v(2),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(
                  prop(
                    prop(
                      call(global_value("JSON"), "parse", [
                        prop(prop(glb_result, "exports"), "recipe"),
                      ]),
                      "layout",
                    ),
                    "instances",
                  ),
                  v(0),
                ),
                "source",
              ),
              merge([obj([]), glb_source, obj([("name", v("reference"))])]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(prop(glb_result, "island_split"), "inspection"),
                "source_node_ids",
              ),
              prop(glb_source, "node_ids"),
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
          "derived layout and OBJ/STL reopen for independent placement editing; deterministic IDs avoid collisions and length overflow",
        ),
        v(fn() -> V {
          let original : V = invoke(global_value("structuredClone"), [
            layout.val,
          ])
          call(prop(original, "instances"), "push", [
            merge([
              obj([]),
              invoke(global_value("structuredClone"), [
                lookup(prop(layout.val, "instances"), v(1)),
              ]),
              obj([("id", v("brackets.island-1"))]),
            ]),
          ])
          |> ignore
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "splitReferenceIslands"),
            [obj([("layout", original), ("instance_id", v("brackets"))])],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(prop(result_value, "layout"), "instances"), v(0)),
              "id",
            ),
            v("brackets.island-1-2"),
          ])
          |> ignore
          let reopened : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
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
          for input_format in entries(sequence([v("obj"), v("stl")])) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                invoke(faces.val, [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "importReferenceMesh",
                    ),
                    [
                      obj([
                        ("input_format", input_format),
                        ("units", v("mm")),
                        (
                          "text",
                          lookup(prop(result_value, "exports"), input_format),
                        ),
                      ]),
                    ],
                  ),
                ]),
                invoke(faces.val, [result_value]),
              ],
            )
            |> ignore
          }
          let moved : V = invoke(global_value("structuredClone"), [
            prop(reopened, "layout"),
          ])
          put(
            prop(
              prop(lookup(prop(moved, "instances"), v(0)), "transform"),
              "translation_mm",
            ),
            string(v(2)),
            v(30),
          )
          |> ignore
          let after : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
            [moved],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(
              prop(prop(lookup(prop(after, "parts"), v(0)), "bounds"), "min"),
              v(2),
            ),
            combine(
              lookup(
                prop(
                  prop(lookup(prop(reopened, "parts"), v(0)), "bounds"),
                  "min",
                ),
                v(2),
              ),
              v(30),
            ),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(after, "parts"), "slice", [v(1)]),
              call(prop(reopened, "parts"), "slice", [v(1)]),
            ],
          )
          |> ignore
          let long : V = invoke(global_value("structuredClone"), [layout.val])
          put(
            lookup(prop(long, "instances"), v(0)),
            "id",
            call(v("a"), "repeat", [v(80)]),
          )
          |> ignore
          let long_result : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "splitReferenceIslands"),
            [
              obj([
                ("layout", long),
                (
                  "instance_id",
                  prop(lookup(prop(long, "instances"), v(0)), "id"),
                ),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(prop(long_result, "layout"), "instances"), "every", [
              v(fn(item : V) -> V {
                return v(scalar(prop(item, "id"), "length") <= 80.0)
              }),
            ]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_10"),
                  "splitReferenceIslands",
                ),
                [
                  obj([
                    ("layout", long),
                    (
                      "instance_id",
                      prop(lookup(prop(long, "instances"), v(0)), "id"),
                    ),
                  ]),
                ],
              ),
              long_result,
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
          "inspection remains useful when one island or too many islands prevent a split; invalid requests leave originals unchanged",
        ),
        v(fn() -> V {
          let single : V = invoke(one.val, [
            v("v 0 0 0\nv 1 0 0\nv 0 1 0\nf 1 2 3\n"),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(inspect.val, [single]), "component_count"),
            v(1),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V { return invoke(split.val, [single]) }),
            make(global_value("RegExp"), [v("nothing to separate"), v("")]),
          ])
          |> ignore
          let mut text : V = v("")
          for i = v(0); truthy(v(number(i) < 17.0)); i = v(number(i) + 1.0) {
            ({
              text = combine(
                text,
                v(
                  "v " +
                  string(v(number(i) * 5.0)) +
                  " 0 0\nv " +
                  string(combine(v(number(i) * 5.0), v(1))) +
                  " 0 0\nv " +
                  string(v(number(i) * 5.0)) +
                  " 1 0\nf " +
                  string(combine(v(number(i) * 3.0), v(1))) +
                  " " +
                  string(combine(v(number(i) * 3.0), v(2))) +
                  " " +
                  string(combine(v(number(i) * 3.0), v(3))) +
                  "\n",
                ),
              )
              text
            })
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(inspect.val, [invoke(one.val, [text])]),
              "component_count",
            ),
            v(17),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V { return invoke(split.val, [invoke(one.val, [text])]) }),
            make(global_value("RegExp"), [v("maximum is 16"), v("")]),
          ])
          |> ignore
          let original : V = invoke(global_value("structuredClone"), [
            request.val,
          ])
          for
            input in entries(
              sequence([
                absent,
                sequence([]),
                obj([]),
                merge([obj([]), request.val, obj([("instance_id", v(2))])]),
                merge([
                  obj([]),
                  request.val,
                  obj([("instance_id", v("missing"))]),
                ]),
                merge([obj([]), request.val, obj([("url", v("no"))])]),
                merge([obj([]), request.val, obj([("contract_id", v("wrong"))])]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_10"),
                      "splitReferenceIslands",
                    ),
                    [input],
                  )
                }),
                obj([("code", v("invalid-reference-islands"))]),
              ],
            )
            |> ignore
          }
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
          "real CLI inspects, saves and reopens all split outputs, with strict input and exclusive output files",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let dir : V = wait(() => invoke(temporary.val, [t]))
            for
              format in entries(
                sequence([
                  v("catalog"),
                  v("layout"),
                  v("recipe"),
                  v("json"),
                  v("obj"),
                  v("stl"),
                ]),
              ) {
              let output : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [dir, format],
                )
              })
              let command : V = @host.checked(() => {
                invoke(run.val, [
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [args.val])),
                      sequence([v("--format")]),
                      sequence([format]),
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
                  [prop(command, "status"), v(0), prop(command, "stderr")],
                )
              })
              |> ignore
              let expected : V = @host.checked(() => {
                if truthy(v(same(format, v("catalog")))) {
                  combine(
                    call(global_value("JSON"), "stringify", [
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_10"),
                          "inspectReferenceIslands",
                        ),
                        [request.val],
                      ),
                      absent,
                      v(2),
                    ]),
                    v("\n"),
                  )
                } else if truthy(v(same(format, v("json")))) {
                  combine(
                    call(global_value("JSON"), "stringify", [
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_10"),
                          "splitReferenceIslands",
                        ),
                        [request.val],
                      ),
                      absent,
                      v(2),
                    ]),
                    v("\n"),
                  )
                } else {
                  lookup(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_10"),
                          "splitReferenceIslands",
                        ),
                        [request.val],
                      ),
                      "exports",
                    ),
                    format,
                  )
                }
              })
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [output, v("utf8")],
                    )
                  }),
                  expected,
                ],
              )
              |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run.val, [
                      sequence([
                        v("--recipe"),
                        call(
                          prop(prop(api_bindings, "dependency_6"), "default"),
                          "join",
                          [dir, v("recipe")],
                        ),
                        v("--format"),
                        v("layout"),
                      ]),
                    ]),
                    "stdout",
                  ),
                  prop(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_10"),
                          "splitReferenceIslands",
                        ),
                        [request.val],
                      ),
                      "exports",
                    ),
                    "layout",
                  ),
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
                    invoke(run.val, [
                      sequence([
                        v("--input"),
                        call(
                          prop(prop(api_bindings, "dependency_6"), "default"),
                          "join",
                          [dir, v("layout")],
                        ),
                        v("--instance"),
                        v("brackets.island-1"),
                      ]),
                    ]),
                    "status",
                  ),
                  v(0),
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
                    invoke(run.val, [
                      sequence(
                        spread([
                          v(call(global_value("Array"), "from", [args.val])),
                          sequence([v("--output")]),
                          sequence([
                            call(
                              prop(
                                prop(api_bindings, "dependency_6"),
                                "default",
                              ),
                              "join",
                              [dir, v("catalog")],
                            ),
                          ]),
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
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "symlink"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [dir, v("catalog")],
                ),
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [dir, v("link")],
                ),
              ])
            })
            |> ignore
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
                          sequence([v("--output")]),
                          sequence([
                            call(
                              prop(
                                prop(api_bindings, "dependency_6"),
                                "default",
                              ),
                              "join",
                              [dir, v("link")],
                            ),
                          ]),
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
            for
              extra in entries(
                sequence([
                  sequence([v("--format"), v("invalid")]),
                  sequence([v("--instance"), v("brackets")]),
                  sequence([v("--script"), v("no")]),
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run.val, [
                      sequence([
                        v("--recipe"),
                        call(
                          prop(prop(api_bindings, "dependency_6"), "default"),
                          "join",
                          [dir, v("recipe")],
                        ),
                        v("--instance"),
                        v("brackets"),
                      ]),
                    ]),
                    "status",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            for
              element_12458 in entries(
                sequence([
                  sequence([v("bad"), v("{")]),
                  sequence([
                    v("utf8"),
                    call(global_value("Buffer"), "from", [sequence([v(255)])]),
                  ]),
                  sequence([
                    v("huge"),
                    call(global_value("Buffer"), "alloc", [v(3100001), v(32)]),
                  ]),
                ]),
              ) {
              let group_12458 : V = element_12458
              let name : V = opt(group_12458, "0")
              let bytes : V = opt(group_12458, "1")
              let input : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [dir, name],
                )
              })
              let output : V = combine(input, v(".out"))
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                  input, bytes,
                ])
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      invoke(run.val, [
                        sequence([
                          v("--input"),
                          input,
                          v("--instance"),
                          v("brackets"),
                          v("--output"),
                          output,
                        ]),
                      ]),
                      "status",
                    ),
                    v(1),
                  ],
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
          "loopback operator API serves the actual island workflow and accepts portable recipe replay",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let server : V = {
              let arguments : FixedArray[V] = [
                obj([("workspaceRoot", wait(() => invoke(temporary.val, [t])))]),
              ]
              @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_11"),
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
            let base : V = @host.checked(() => {
              v(
                "http://127.0.0.1:" +
                string(prop(call(server, "address", []), "port")),
              )
            })
            for
              element_13244 in entries(
                sequence([
                  sequence([
                    v("islands"),
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_10"),
                        "inspectReferenceIslands",
                      ),
                      [request.val],
                    ),
                  ]),
                  sequence([
                    v("split-islands"),
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_10"),
                        "splitReferenceIslands",
                      ),
                      [request.val],
                    ),
                  ]),
                ]),
              ) {
              let group_13244 : V = element_13244
              let endpoint : V = opt(group_13244, "0")
              let expected : V = opt(group_13244, "1")
              let response : V = wait(() => {
                invoke(global_value("fetch"), [
                  v(string(base) + "/api/reference-layout/" + string(endpoint)),
                  obj([
                    ("method", v("POST")),
                    (
                      "body",
                      call(global_value("JSON"), "stringify", [request.val]),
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
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [wait(() => call(response, "json", [])), expected],
              )
              |> ignore
            }
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/split-islands")),
                obj([
                  ("method", v("POST")),
                  (
                    "body",
                    prop(
                      prop(
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_10"),
                            "splitReferenceIslands",
                          ),
                          [request.val],
                        ),
                        "exports",
                      ),
                      "recipe",
                    ),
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
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => call(response, "json", [])),
                invoke(
                  prop(
                    prop(api_bindings, "dependency_10"),
                    "splitReferenceIslands",
                  ),
                  [request.val],
                ),
              ],
            )
            |> ignore
            for
              body in entries(
                sequence([v("{}"), v("{"), call(v(" "), "repeat", [v(3100001)])]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    wait(() => {
                      invoke(global_value("fetch"), [
                        combine(base, v("/api/reference-layout/islands")),
                        obj([("method", v("POST")), ("body", body)]),
                      ])
                    }),
                    "status",
                  ),
                  v(400),
                ],
              )
              |> ignore
            }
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  html,
                  make(global_value("RegExp"), [
                    v("Separate mesh islands"),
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
                    v("exactly equal endpoint XYZ"),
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
    obj([])
  })
}
