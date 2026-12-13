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
  without,
  merge,
  sequence,
  entries,
  spread,
  default_value,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let fixture : Ref[V] = Ref(undef())

///|
let layout : Ref[V] = Ref(undef())

///|
let measure : Ref[V] = Ref(undef())

///|
let one : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = v(fn(name : V) -> V {
      return make(global_value("URL"), [
        combine(v("../fixtures/"), name),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    layout.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          invoke(fixture.val, [v("reference-volume.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    measure.val = v(fn(arg_0 : V, arg_1 : V) -> V {
      let value : V = default_value(arg_0, () => layout.val)
      let ids : V = default_value(arg_1, () => {
        call(prop(value, "instances"), "map", [
          v(fn(i : V) -> V { return prop(i, "id") }),
        ])
      })
      return invoke(
        prop(prop(api_bindings, "dependency_6"), "measureReferenceVolume"),
        [obj([("layout", value), ("instance_ids", ids)])],
      )
    })
    one.val = v(fn(source : V, transform : V) -> V {
      return obj([
        ("contract_id", v("moonmold.reference-layout.v1")),
        ("name", v("test-volume")),
        (
          "instances",
          sequence([
            merge([
              obj([("id", v("part")), ("source", source)]),
              if truthy(transform) {
                obj([("transform", transform)])
              } else {
                obj([])
              },
              obj([]),
            ]),
          ]),
        ),
      ])
    })
    near.val = v(fn(a : V, b : V) -> V {
      return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(call(global_value("Math"), "abs", [v(number(a) - number(b))])) <=
          number(
            call(global_value("Math"), "max", [
              v(1),
              call(global_value("Math"), "abs", [b]),
            ]),
          ) *
          1.0e-10,
        ),
        v(string(a) + " != " + string(b)),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "mixed closed, reversed and open references retain per-part results and no invented overall total",
        ),
        v(fn() -> V {
          let result_value : V = invoke(measure.val, [])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(result_value, "parts"), v(0)),
              "shell_sum_volume_mm3",
            ),
            v(4000),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(prop(result_value, "parts"), v(0)),
                "volume_centroid_mm",
              ),
              sequence([v(5), v(7.5), v(10)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(result_value, "parts"), v(1)),
              "shell_sum_volume_mm3",
            ),
            v(32),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(
                prop(lookup(prop(result_value, "parts"), v(1)), "components"),
                v(0),
              ),
              "signed_volume_mm3",
            ),
            v(-32.0),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(prop(result_value, "parts"), v(1)),
                "volume_centroid_mm",
              ),
              sequence([v(101), v(-18.5), v(32)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(result_value, "parts"), v(2)), "status"),
            v("unavailable-topology"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(lookup(prop(result_value, "parts"), v(2)), "topology"),
              "boundary_edges",
            ),
            v(3),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "shell_sum_volume_mm3"),
            absent,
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
            [invoke(measure.val, []), result_value],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(measure.val, [
                layout.val,
                sequence([v("reversed-tetra"), v("tetra-cm")]),
              ]),
              "shell_sum_volume_mm3",
            ),
            v(4032),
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
          "rotation translation and scale preserve analytic tetrahedron volume and volume centroid",
        ),
        v(fn() -> V {
          let source : V = prop(
            lookup(prop(layout.val, "instances"), v(0)),
            "source",
          )
          let result_value : V = invoke(measure.val, [
            invoke(one.val, [
              source,
              obj([
                ("scale", v(3)),
                ("rotation_deg", sequence([v(20), v(-35.0), v(78)])),
                (
                  "translation_mm",
                  sequence([v(1000000), v(-2000000.0), v(3000000)]),
                ),
              ]),
            ]),
          ])
          invoke(near.val, [
            prop(result_value, "shell_sum_volume_mm3"),
            v(108000),
          ])
          |> ignore
          let composed : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
            [
              invoke(one.val, [
                source,
                obj([
                  ("scale", v(3)),
                  ("rotation_deg", sequence([v(20), v(-35.0), v(78)])),
                  (
                    "translation_mm",
                    sequence([v(1000000), v(-2000000.0), v(3000000)]),
                  ),
                ]),
              ]),
            ],
          )
          call(
            prop(
              lookup(prop(result_value, "parts"), v(0)),
              "volume_centroid_mm",
            ),
            "forEach",
            [
              v(fn(n : V, axis : V) -> V {
                return invoke(near.val, [
                  n,
                  v(
                    number(
                      call(prop(composed, "vertices"), "reduce", [
                        v(fn(total : V, point : V) -> V {
                          return combine(total, lookup(point, axis))
                        }),
                        v(0),
                      ]),
                    ) /
                    4.0,
                  ),
                ])
              }),
            ],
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
          "binary STL and binary PLY triangle sources use declared units and exact-position closure",
        ),
        v(fn() -> V {
          promise(() => {
            for
              element_2554 in entries(
                sequence([
                  sequence([v("reference-tetrahedron-binary.stl"), v("stl")]),
                  sequence([v("reference-tetrahedron-be.ply"), v("ply")]),
                ]),
              ) {
              let group_2554 : V = element_2554
              let name : V = opt(group_2554, "0")
              let input_format : V = opt(group_2554, "1")
              let data_base64 : V = call(
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    invoke(fixture.val, [name]),
                  ])
                }),
                "toString",
                [v("base64")],
              )
              let result_value : V = @host.checked(() => {
                invoke(measure.val, [
                  invoke(one.val, [
                    obj([
                      ("input_format", input_format),
                      ("units", v("in")),
                      ("data_base64", data_base64),
                    ]),
                  ]),
                ])
              })
              @host.checked(() => {
                invoke(near.val, [
                  prop(result_value, "shell_sum_volume_mm3"),
                  v(
                    4.0 *
                    number(call(global_value("Math"), "pow", [v(25.4), v(3)])),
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
                      prop(
                        lookup(prop(result_value, "parts"), v(0)),
                        "components",
                      ),
                      "length",
                    ),
                    v(1),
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
                        lookup(prop(result_value, "parts"), v(0)),
                        "topology",
                      ),
                      "boundary_edges",
                    ),
                    v(0),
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
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "inconsistent winding and nonmanifold duplicate faces are unavailable without repair",
        ),
        v(fn() -> V {
          let source : V = invoke(global_value("structuredClone"), [
            prop(lookup(prop(layout.val, "instances"), v(0)), "source"),
          ])
          put(
            source,
            "text",
            call(prop(source, "text"), "replace", [v("f 1 3 2"), v("f 2 3 1")]),
          )
          |> ignore
          let reversed : V = invoke(measure.val, [invoke(one.val, [source])])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(reversed, "parts"), v(0)), "status"),
            v("unavailable-topology"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(lookup(prop(reversed, "parts"), v(0)), "topology"),
              "inconsistent_edges",
            ),
            v(3),
          ])
          |> ignore
          put(
            source,
            "text",
            combine(
              prop(
                prop(lookup(prop(layout.val, "instances"), v(0)), "source"),
                "text",
              ),
              v("f 1 3 2\n"),
            ),
          )
          |> ignore
          let duplicate : V = invoke(measure.val, [invoke(one.val, [source])])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(lookup(prop(duplicate, "parts"), v(0)), "topology"),
              "nonmanifold_edges",
            ),
            v(3),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(duplicate, "shell_sum_volume_mm3"),
            absent,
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
          "nested or overlapping instances count separately with explicit no-union semantics",
        ),
        v(fn() -> V {
          let source : V = prop(
            lookup(prop(layout.val, "instances"), v(0)),
            "source",
          )
          let value : V = invoke(one.val, [source])
          call(prop(value, "instances"), "push", [
            obj([
              ("id", v("nested")),
              ("source", invoke(global_value("structuredClone"), [source])),
              ("transform", obj([("scale", v(0.5))])),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(measure.val, [value]), "shell_sum_volume_mm3"),
            v(4500),
          ])
          |> ignore
          put(
            prop(lookup(prop(value, "instances"), v(1)), "transform"),
            "scale",
            v(1),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(measure.val, [value]), "shell_sum_volume_mm3"),
            v(8000),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(invoke(measure.val, [value]), "qualification"),
            make(global_value("RegExp"), [
              v("Not Boolean union, cavity-aware volume, mass"),
              v(""),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            call(prop(invoke(measure.val, [value]), "limitations"), "join", [
              v(" "),
            ]),
            make(global_value("RegExp"), [
              v("no collision or self-intersection test"),
              v(""),
            ]),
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
          "multiple disconnected shells in one source retain signed components and zero-volume closed sheets are unavailable",
        ),
        v(fn() -> V {
          let source : V = obj([
            ("input_format", v("obj")),
            ("units", v("mm")),
            (
              "text",
              v(
                "v 0 0 0\nv 2 0 0\nv 0 3 0\nv 0 0 4\nv 10 0 0\nv 12 0 0\nv 10 3 0\nv 10 0 4\nf 1 3 2\nf 1 2 4\nf 2 3 4\nf 3 1 4\nf 6 7 5\nf 8 6 5\nf 8 7 6\nf 8 5 7\n",
              ),
            ),
          ])
          let result_value : V = invoke(measure.val, [invoke(one.val, [source])])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(lookup(prop(result_value, "parts"), v(0)), "components"),
              "length",
            ),
            v(2),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(
                prop(lookup(prop(result_value, "parts"), v(0)), "components"),
                "map",
                [v(fn(c : V) -> V { return prop(c, "signed_volume_mm3") })],
              ),
              sequence([v(4), v(-4.0)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "shell_sum_volume_mm3"),
            v(8),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(prop(result_value, "parts"), v(0)),
                "volume_centroid_mm",
              ),
              sequence([v(5.5), v(0.75), v(1)]),
            ],
          )
          |> ignore
          let sheet : V = obj([
            ("input_format", v("obj")),
            ("units", v("mm")),
            ("text", v("v 0 0 0\nv 2 0 0\nv 0 3 0\nf 1 2 3\nf 3 2 1\n")),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(
                prop(invoke(measure.val, [invoke(one.val, [sheet])]), "parts"),
                v(0),
              ),
              "status",
            ),
            v("unavailable-zero-or-nonfinite-volume"),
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
          "JSON CSV and saved editable source retain exact identity; edits require a distinct calculation",
        ),
        v(fn() -> V {
          let first : V = invoke(measure.val, [])
          let group_5235 : V = first
          let exports : V = prop(group_5235, "exports")
          let report : V = without(group_5235, ["exports"])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(global_value("JSON"), "parse", [prop(exports, "json")]),
              report,
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(exports, "csv"),
            make(global_value("RegExp"), [
              v("open-panel,unavailable-topology"),
              v(""),
            ]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "doesNotMatch",
            [
              prop(exports, "json"),
              make(global_value("RegExp"), [v("\"text\"|data_base64"), v("")]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(measure.val, [
                call(global_value("JSON"), "parse", [
                  prop(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_7"),
                          "composeReferenceLayout",
                        ),
                        [layout.val],
                      ),
                      "exports",
                    ),
                    "layout",
                  ),
                ]),
              ]),
              first,
            ],
          )
          |> ignore
          let changed : V = invoke(global_value("structuredClone"), [layout.val])
          put(
            lookup(prop(changed, "instances"), v(0)),
            "transform",
            obj([("scale", v(2))]),
          )
          |> ignore
          let next : V = invoke(measure.val, [changed])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(first, "layout_sha256"), prop(next, "layout_sha256")],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(next, "parts"), v(0)), "shell_sum_volume_mm3"),
            v(32000),
          ])
          |> ignore
          for
            ids in entries(
              sequence([
                sequence([]),
                sequence([v("missing")]),
                sequence([v("tetra-cm"), v("tetra-cm")]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V { return invoke(measure.val, [layout.val, ids]) }),
                obj([("code", v("invalid-reference-volume"))]),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_6"),
                  "measureReferenceVolume",
                ),
                [
                  obj([
                    ("layout", layout.val),
                    ("instance_ids", sequence([v("tetra-cm")])),
                    ("density", v(1)),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [
              v("only layout and instance_ids"),
              v(""),
            ]),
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
          "actual loopback operator endpoint serves volume and rejects invalid selection",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let workspace : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_3"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("moonmold-volume-"),
                  ],
                ),
              ])
            })
            let server : V = @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_8"), "createOperatorServer"),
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
            let input : V = obj([
              ("layout", layout.val),
              ("instance_ids", sequence([v("tetra-cm"), v("reversed-tetra")])),
            ])
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/volume")),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [input])),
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
                    prop(api_bindings, "dependency_6"),
                    "measureReferenceVolume",
                  ),
                  [input],
                ),
              ],
            )
            |> ignore
            let invalid : V = wait(() => {
              invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/volume")),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([
                        ("layout", layout.val),
                        ("instance_ids", sequence([v("missing")])),
                      ]),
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
          "existing measurement CLI selects volume JSON and CSV and refuses unknown modes",
        ),
        v(fn() -> V {
          let cli : V = prop(
            make(global_value("URL"), [
              v("../bin/moonmold-reference-area.mjs"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
            "pathname",
          )
          let input : V = prop(
            invoke(fixture.val, [v("reference-volume.layout.json")]),
            "pathname",
          )
          let run : V = @host.wrap_method(fn(
            _receiver : V,
            args_list : V,
          ) -> V {
            let args : V = @host.call(args_list, "slice", [@host.v(0)])
            return invoke(
              prop(prop(api_bindings, "dependency_5"), "spawnSync"),
              [
                prop(global_value("process"), "execPath"),
                sequence(
                  spread([
                    sequence([cli]),
                    sequence([v("--input")]),
                    sequence([input]),
                    v(call(global_value("Array"), "from", [args])),
                  ]).cast(),
                ),
                obj([("encoding", v("utf8"))]),
              ],
            )
          })
          let json : V = invoke(run, [
            v("--measure"),
            v("volume"),
            v("--instances"),
            v("tetra-cm,reversed-tetra"),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(json, "status"),
            v(0),
            prop(json, "stderr"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(global_value("JSON"), "parse", [prop(json, "stdout")]),
              "shell_sum_volume_mm3",
            ),
            v(4032),
          ])
          |> ignore
          let csv : V = invoke(run, [
            v("--measure"),
            v("volume"),
            v("--format"),
            v("csv"),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(csv, "status"),
            v(0),
            prop(csv, "stderr"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(csv, "stdout"),
            prop(prop(invoke(measure.val, []), "exports"), "csv"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(csv, "stdout"),
            make(global_value("RegExp"), [
              v("contract_id,layout_sha256,geometry_sha256"),
              v(""),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(run, [v("--measure"), v("mass")]), "status"),
            v(1),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    obj([])
  })
}
