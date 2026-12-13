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
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  then_value,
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
let seed : Ref[V] = Ref(undef())

///|
let worked_csv : Ref[V] = Ref(undef())

///|
let rows : Ref[V] = Ref(undef())

///|
fn changed_csv(arg_0 : V) -> V {
  let layout : V = default_value(arg_0, () => seed.val)
  let group_934 : V = invoke(rows.val, [
    prop(
      invoke(
        prop(prop(api_bindings, "dependency_9"), "exportReferencePlacements"),
        [layout],
      ),
      "csv",
    ),
  ])
  let header : V = opt(group_934, "0")
  let data : V = call(group_934, "slice", [v(1)])
  call(global_value("Object"), "assign", [
    lookup(data, v(0)),
    obj([
      ("6", v("2")),
      ("9", v("90")),
      ("11", v("50")),
      ("12", v("60")),
      ("13", v("7")),
    ]),
  ])
  |> ignore
  call(global_value("Object"), "assign", [
    lookup(data, v(2)),
    obj([
      ("6", v("1")),
      ("7", v("0")),
      ("10", v("FALSE")),
      ("11", v("-30")),
      ("12", v("4")),
      ("13", v("8")),
    ]),
  ])
  |> ignore
  return combine(
    call(
      call(
        sequence(
          spread([
            sequence([header]),
            v(call(global_value("Array"), "from", [call(data, "reverse", [])])),
          ]).cast(),
        ),
        "map",
        [v(fn(row : V) -> V { return call(row, "join", [v(",")]) })],
      ),
      "join",
      [v("\n")],
    ),
    v("\n"),
  )
}

///|
let expected : Ref[V] = Ref(undef())

///|
fn server_for(t : V) -> V {
  promise(() => {
    let workspace_root : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
          call(prop(prop(api_bindings, "dependency_4"), "default"), "tmpdir", []),
          v("moonmold-r478-http-"),
        ]),
      ])
    })
    let server : V = @host.checked(() => {
      invoke(
        prop(prop(api_bindings, "dependency_10"), "createOperatorServer"),
        [obj([("workspaceRoot", workspace_root)])],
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
    fixture.val = v(fn(name : V) -> V {
      return make(global_value("URL"), [
        v("../fixtures/" + string(name)),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    seed.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          invoke(fixture.val, [v("reference-layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    worked_csv.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        invoke(fixture.val, [v("reference-placement-edits.csv")]),
        v("utf8"),
      ])
    })
    rows.val = v(fn(csv : V) -> V {
      return call(
        call(call(csv, "trimEnd", []), "split", [
          make(global_value("RegExp"), [v("\\r?\\n"), v("")]),
        ]),
        "map",
        [v(fn(line : V) -> V { return call(line, "split", [v(",")]) })],
      )
    })
    expected.val = v(fn() -> V {
      let layout : V = prop(
        invoke(
          prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
          [seed.val],
        ),
        "layout",
      )
      put(
        lookup(prop(layout, "instances"), v(0)),
        "transform",
        obj([
          ("scale", v(2)),
          ("rotation_deg", sequence([v(0), v(0), v(90)])),
          ("center_and_ground", v(false)),
          ("translation_mm", sequence([v(50), v(60), v(7)])),
        ]),
      )
      |> ignore
      put(
        lookup(prop(layout, "instances"), v(2)),
        "transform",
        obj([
          ("scale", v(1)),
          ("rotation_deg", sequence([v(0), v(0), v(0)])),
          ("center_and_ground", v(false)),
          ("translation_mm", sequence([v(-30.0), v(4), v(8)])),
        ]),
      )
      |> ignore
      return invoke(
        prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
        [layout],
      )
    })
    ({
      let arguments : FixedArray[V] = [
        v(
          "R478 exports one source-bound row per placement and unchanged table reopens without geometry or source loss",
        ),
        v(fn() -> V {
          promise(() => {
            let selected : V = @host.checked(() => {
              invoke(global_value("structuredClone"), [seed.val])
            })
            put(
              lookup(prop(selected, "instances"), v(0)),
              "source",
              obj([
                ("name", v("selected")),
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
                ("part_ids", sequence([v("object-2"), v("object-4")])),
              ]),
            )
            |> ignore
            put(
              lookup(prop(selected, "instances"), v(1)),
              "source",
              obj([
                ("name", v("binary")),
                ("input_format", v("ply")),
                ("units", v("in")),
                (
                  "data_base64",
                  call(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "readFile"),
                        [
                          invoke(fixture.val, [
                            v("reference-tetrahedron-le.ply"),
                          ]),
                        ],
                      )
                    }),
                    "toString",
                    [v("base64")],
                  ),
                ),
              ]),
            )
            |> ignore
            put(
              lookup(prop(selected, "instances"), v(2)),
              "source",
              obj([
                ("name", v("node")),
                ("input_format", v("glb")),
                ("units", v("m")),
                (
                  "data_base64",
                  call(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "readFile"),
                        [invoke(fixture.val, [v("reference-scene.glb")])],
                      )
                    }),
                    "toString",
                    [v("base64")],
                  ),
                ),
                ("node_ids", sequence([v(1)])),
              ]),
            )
            |> ignore
            for input in entries(sequence([seed.val, selected])) {
              let before : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "composeReferenceLayout",
                  ),
                  [input],
                )
              })
              let table : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
                    "exportReferencePlacements",
                  ),
                  [input],
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "deepEqual",
                  [
                    lookup(invoke(rows.val, [prop(table, "csv")]), v(0)),
                    sequence(
                      spread([
                        v(
                          call(global_value("Array"), "from", [
                            prop(
                              prop(api_bindings, "dependency_9"),
                              "PLACEMENT_COLUMNS",
                            ),
                          ]),
                        ),
                      ]).cast(),
                    ),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(invoke(rows.val, [prop(table, "csv")]), "length"),
                    combine(prop(prop(input, "instances"), "length"), v(1)),
                  ],
                )
              })
              |> ignore
              let result_value : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
                    "applyReferencePlacements",
                  ),
                  [obj([("layout", input), ("csv", prop(table, "csv"))])],
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(result_value, "layout_sha256"),
                    prop(before, "layout_sha256"),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(result_value, "geometry_sha256"),
                    prop(before, "geometry_sha256"),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "deepEqual",
                  [prop(result_value, "layout"), prop(before, "layout")],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "deepEqual",
                  [
                    prop(
                      prop(result_value, "placement_table"),
                      "changed_instances",
                    ),
                    sequence([]),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(
                      prop(result_value, "placement_table"),
                      "physical_authority",
                    ),
                    v(false),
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
        invoke(prop(prop(api_bindings, "dependency_0"), "default"), arguments)
      })
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
        v(
          "R478 edits multiple absolute placements by ID, preserves other instances and source bytes, and saves exact reusable layout",
        ),
        v(fn() -> V {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            worked_csv.val,
            changed_csv(undef()),
          ])
          |> ignore
          let original : V = invoke(global_value("structuredClone"), [seed.val])
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [seed.val],
          )
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "applyReferencePlacements"),
            [obj([("layout", seed.val), ("csv", changed_csv(undef()))])],
          )
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [seed.val, original],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(result_value, "layout"),
              prop(invoke(expected.val, []), "layout"),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(result_value, "geometry_sha256"),
            prop(invoke(expected.val, []), "geometry_sha256"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              lookup(prop(result_value, "vertices"), v(0)),
              sequence([v(50), v(60), v(7)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              lookup(prop(result_value, "vertices"), v(1)),
              sequence([v(50), v(64), v(7)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              lookup(prop(result_value, "vertices"), v(2)),
              sequence([v(44), v(60), v(7)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              lookup(prop(result_value, "vertices"), v(6)),
              sequence([v(-30.0), v(4), v(8)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              lookup(prop(result_value, "parts"), v(1)),
              lookup(prop(before, "parts"), v(1)),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(prop(result_value, "layout"), "instances"), "map", [
                v(fn(i : V) -> V { return prop(i, "source") }),
              ]),
              call(prop(prop(before, "layout"), "instances"), "map", [
                v(fn(i : V) -> V { return prop(i, "source") }),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(prop(result_value, "layout"), "instances"), "map", [
                v(fn(i : V) -> V { return prop(i, "id") }),
              ]),
              call(prop(seed.val, "instances"), "map", [
                v(fn(i : V) -> V { return prop(i, "id") }),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(
                prop(prop(result_value, "placement_table"), "changed_instances"),
                "map",
                [v(fn(i : V) -> V { return prop(i, "instance_id") })],
              ),
              sequence([v("base-triangle"), v("scaled-copy")]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(result_value, "placement_table"), "csv_sha256"),
            call(
              call(
                invoke(prop(prop(api_bindings, "dependency_7"), "createHash"), [
                  v("sha256"),
                ]),
                "update",
                [changed_csv(undef())],
              ),
              "digest",
              [v("hex")],
            ),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [
                  call(global_value("JSON"), "parse", [
                    prop(prop(result_value, "exports"), "layout"),
                  ]),
                ],
              ),
              "layout_sha256",
            ),
            prop(result_value, "layout_sha256"),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
        v(
          "R478 spreadsheet quoting, UTF-8 BOM, CRLF, scientific decimals and boolean casing keep exact placement meaning",
        ),
        v(fn() -> V {
          let data : V = invoke(rows.val, [changed_csv(undef())])
          put(lookup(data, v(1)), string(v(11)), v(" -3e1 ")) |> ignore
          put(lookup(data, v(1)), string(v(10)), v(" false ")) |> ignore
          let csv : V = combine(
            combine(
              v("﻿"),
              call(
                call(data, "map", [
                  v(fn(row : V) -> V {
                    return call(
                      call(row, "map", [
                        v(fn(cell : V) -> V {
                          return combine(
                            combine(
                              v("\""),
                              call(cell, "replaceAll", [v("\""), v("\"\"")]),
                            ),
                            v("\""),
                          )
                        }),
                      ]),
                      "join",
                      [v(",")],
                    )
                  }),
                ]),
                "join",
                [v("\r\n")],
              ),
            ),
            v("\r\n"),
          )
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "applyReferencePlacements"),
            [obj([("layout", seed.val), ("csv", csv)])],
          )
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(result_value, "layout_sha256"),
            prop(invoke(expected.val, []), "layout_sha256"),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
        v(
          "R478 source edits, changed placements and altered identity rows cannot silently rebind a saved table; invalid batch is atomic",
        ),
        v(fn() -> V {
          let csv : V = changed_csv(undef())
          for
            modify in entries(
              sequence([
                v(fn(layout : V) -> V {
                  return put(
                    prop(lookup(prop(layout, "instances"), v(0)), "source"),
                    "text",
                    combine(
                      prop(
                        prop(lookup(prop(layout, "instances"), v(0)), "source"),
                        "text",
                      ),
                      v("# revision\n"),
                    ),
                  )
                }),
                v(fn(layout : V) -> V {
                  return {
                    let prior = lookup(
                      prop(
                        prop(
                          lookup(prop(layout, "instances"), v(1)),
                          "transform",
                        ),
                        "translation_mm",
                      ),
                      v(0),
                    )
                    put(
                      prop(
                        prop(
                          lookup(prop(layout, "instances"), v(1)),
                          "transform",
                        ),
                        "translation_mm",
                      ),
                      string(v(0)),
                      combine(
                        lookup(
                          prop(
                            prop(
                              lookup(prop(layout, "instances"), v(1)),
                              "transform",
                            ),
                            "translation_mm",
                          ),
                          v(0),
                        ),
                        v(1),
                      ),
                    )
                    |> ignore
                    prior
                  }
                }),
              ]),
            ) {
            let layout : V = invoke(global_value("structuredClone"), [seed.val])
            invoke(modify, [layout]) |> ignore
            let retained : V = invoke(global_value("structuredClone"), [layout])
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "applyReferencePlacements",
                    ),
                    [obj([("layout", layout), ("csv", csv)])],
                  )
                }),
                make(global_value("RegExp"), [v("Stale placement table"), v("")]),
              ],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [layout, retained],
            )
            |> ignore
          }
          for
            mutate in entries(
              sequence([
                v(fn(data : V) -> V { return call(data, "pop", []) }),
                v(fn(data : V) -> V {
                  return put(lookup(data, v(1)), string(v(2)), v("renamed"))
                }),
                v(fn(data : V) -> V {
                  return put(lookup(data, v(1)), string(v(5)), v("cm"))
                }),
                v(fn(data : V) -> V {
                  return put(
                    lookup(data, v(2)),
                    string(v(2)),
                    lookup(lookup(data, v(1)), v(2)),
                  )
                }),
                v(fn(data : V) -> V {
                  return put(lookup(data, v(1)), string(v(11)), v("=20+10"))
                }),
                v(fn(data : V) -> V {
                  return put(lookup(data, v(1)), string(v(6)), v("0"))
                }),
              ]),
            ) {
            let data : V = invoke(rows.val, [csv])
            invoke(mutate, [data]) |> ignore
            let retained : V = invoke(global_value("structuredClone"), [
              seed.val,
            ])
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "applyReferencePlacements",
                    ),
                    [
                      obj([
                        ("layout", seed.val),
                        (
                          "csv",
                          call(
                            call(data, "map", [
                              v(fn(row : V) -> V {
                                return call(row, "join", [v(",")])
                              }),
                            ]),
                            "join",
                            [v("\n")],
                          ),
                        ),
                      ]),
                    ],
                  )
                }),
              ],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [seed.val, retained],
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
          "R478 existing CLI supports actual CSV edit to saved source, report and OBJ/STL/GLB output without overwrites",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_3"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_4"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("moonmold-r478-cli-"),
                  ],
                ),
              ])
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-layout.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let original : V = @host.checked(() => {
              prop(
                invoke(fixture.val, [v("reference-layout.json")]),
                "pathname",
              )
            })
            let table : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "join",
                [dir, v("placements.csv")],
              )
            })
            let run : V = v(fn(args : V) -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_5"), "spawnSync"),
                [
                  prop(global_value("process"), "execPath"),
                  sequence(
                    spread([
                      sequence([cli]),
                      v(call(global_value("Array"), "from", [args])),
                    ]).cast(),
                  ),
                  obj([("encoding", v("utf8"))]),
                ],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [
                      sequence([
                        v("--input"),
                        original,
                        v("--format"),
                        v("placements-csv"),
                        v("--output"),
                        table,
                      ]),
                    ]),
                    "status",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  table,
                  v("utf8"),
                ])
              }),
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
                    "exportReferencePlacements",
                  ),
                  [seed.val],
                ),
                "csv",
              ),
            ])
            |> ignore
            let edited : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "join",
                [dir, v("edited.csv")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                edited,
                changed_csv(undef()),
                obj([("flag", v("wx"))]),
              ])
            })
            |> ignore
            for
              format in entries(
                sequence([v("layout"), v("json"), v("obj"), v("stl"), v("glb")]),
              ) {
              let output : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_3"), "default"),
                  "join",
                  [dir, v("edited." + string(format))],
                )
              })
              let args : V = sequence([
                v("--input"),
                original,
                v("--placements"),
                edited,
                v("--format"),
                format,
                v("--output"),
                output,
              ])
              let child : V = @host.checked(() => invoke(run, [args]))
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(child, "status"), v(0), prop(child, "stderr")],
                )
              })
              |> ignore
              let bytes : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  output,
                ])
              })
              if truthy(v(same(format, v("glb")))) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [
                      call(bytes, "toString", [v("utf8"), v(0), v(4)]),
                      v("glTF"),
                    ],
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [call(bytes, "readUInt32LE", [v(8)]), prop(bytes, "length")],
                  )
                })
                |> ignore
              } else if truthy(v(same(format, v("json")))) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [
                      prop(
                        prop(
                          prop(
                            call(global_value("JSON"), "parse", [bytes]),
                            "placement_table",
                          ),
                          "changed_instances",
                        ),
                        "length",
                      ),
                      v(2),
                    ],
                  )
                })
                |> ignore
              } else {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "equal",
                    [
                      call(bytes, "toString", []),
                      lookup(prop(invoke(expected.val, []), "exports"), format),
                    ],
                  )
                })
                |> ignore
              }
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(invoke(run, [args]), "status"), v(1)],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "deepEqual",
                [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [output],
                    )
                  }),
                  bytes,
                ],
              )
              |> ignore
            }
            let saved : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "join",
                [dir, v("edited.layout")],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    call(global_value("JSON"), "parse", [
                      prop(
                        invoke(run, [sequence([v("--input"), saved])]),
                        "stdout",
                      ),
                    ]),
                    "geometry_sha256",
                  ),
                  prop(invoke(expected.val, []), "geometry_sha256"),
                ],
              )
            })
            |> ignore
            let bad : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "join",
                [dir, v("stale-output.json")],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [
                      sequence([
                        v("--input"),
                        saved,
                        v("--placements"),
                        edited,
                        v("--output"),
                        bad,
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
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    bad,
                  ]),
                  obj([("code", v("ENOENT"))]),
                ],
              )
            })
            |> ignore
            let malformed : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "join",
                [dir, v("invalid.csv")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                malformed,
                call(global_value("Buffer"), "from", [sequence([v(255)])]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [
                      sequence([
                        v("--input"),
                        original,
                        v("--placements"),
                        malformed,
                        v("--output"),
                        bad,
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
                prop(prop(api_bindings, "dependency_1"), "default"),
                "rejects",
                [
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    bad,
                  ]),
                  obj([("code", v("ENOENT"))]),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "R478 operator HTTP exports source-bound CSV and computes editable preview consumed by existing compose route",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let base : V = wait(() => server_for(t))
            let post : V = v(fn(route : V, body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, route),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [body])),
                ]),
              ])
            })
            let exported : V = wait(() => {
              invoke(post, [
                v("/api/reference-layout/placements/export"),
                seed.val,
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(exported, "status"), v(200)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                wait(() => call(exported, "json", [])),
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
                    "exportReferencePlacements",
                  ),
                  [seed.val],
                ),
              ],
            )
            |> ignore
            let edited : V = wait(() => {
              invoke(post, [
                v("/api/reference-layout/placements/apply"),
                obj([("layout", seed.val), ("csv", changed_csv(undef()))]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(edited, "status"), v(200)],
              )
            })
            |> ignore
            let result_value : V = wait(() => call(edited, "json", []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(result_value, "geometry_sha256"),
                  prop(invoke(expected.val, []), "geometry_sha256"),
                ],
              )
            })
            |> ignore
            let reopened : V = wait(() => {
              invoke(post, [
                v("/api/reference-layout/compose"),
                prop(result_value, "layout"),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(reopened, "status"), v(200)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(wait(() => call(reopened, "json", [])), "layout_sha256"),
              prop(result_value, "layout_sha256"),
            ])
            |> ignore
            let stale : V = wait(() => {
              invoke(post, [
                v("/api/reference-layout/placements/apply"),
                obj([
                  ("layout", prop(result_value, "layout")),
                  ("csv", changed_csv(undef())),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(stale, "status"), v(400)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(wait(() => call(stale, "json", [])), "message"),
              make(global_value("RegExp"), [v("Stale placement table"), v("")]),
            ])
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "R478 production UI previews without changing downloads, applies one undoable batch, and handles cancellation, dirty fields and failed/stale previews",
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
            let mut mode : V = v("normal")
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
                        let children : V = @host.call(args_list, "slice", [
                          @host.v(0),
                        ])
                        call(
                          prop(receiver, "children"),
                          "push",
                          spread([
                            v(call(global_value("Array"), "from", [children])),
                          ]).cast(),
                        )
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
                      (
                        "createTextNode",
                        v(fn(text : V) -> V {
                          return obj([("textContent", text)])
                        }),
                      ),
                    ]),
                  ),
                  ("Blob", global_value("Blob")),
                  ("Uint8Array", global_value("Uint8Array")),
                  ("TextDecoder", global_value("TextDecoder")),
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
                        @host.checked(() => call(calls, "push", [route]))
                        |> ignore
                        if truthy(
                            @host.checked(() => {
                              then_value(hold, () => {
                                call(route, "endsWith", [v("/placements/apply")])
                              })
                            }),
                          ) {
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
                        if truthy(
                            @host.checked(() => {
                              then_value(v(same(mode, v("fail"))), () => {
                                call(route, "endsWith", [v("/placements/apply")])
                              })
                            }),
                          ) {
                          return obj([
                            ("ok", v(false)),
                            (
                              "json",
                              v(fn() -> V {
                                promise(() => {
                                  return obj([
                                    ("message", v("Invalid synthetic CSV")),
                                  ])
                                })
                              }),
                            ),
                          ])
                        }
                        let response : V = wait(() => {
                          invoke(global_value("fetch"), [
                            combine(base, route),
                            options,
                          ])
                        })
                        if truthy(
                            @host.checked(() => {
                              then_value(v(same(mode, v("mismatch"))), () => {
                                call(route, "endsWith", [v("/placements/apply")])
                              })
                            }),
                          ) {
                          let body : V = wait(() => call(response, "json", []))
                          @host.checked(() => {
                            put(
                              prop(body, "placement_table"),
                              "parent_layout_sha256",
                              call(v("0"), "repeat", [v(64)]),
                            )
                          })
                          |> ignore
                          return obj([
                            ("ok", v(true)),
                            (
                              "json",
                              v(fn() -> V { promise(() => { return body }) }),
                            ),
                          ])
                        }
                        return response
                      })
                    }),
                  ),
                ]),
              ]
              @host.checked(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_6"), "runInNewContext"),
                  arguments,
                )
              })
            })
            |> ignore
            let fire : V = v(fn(id : V, arg_1 : V) -> V {
              let type_value : V = default_value(arg_1, () => v("click"))
              return call(prop(el(id), "handlers"), string(type_value), [
                obj([("preventDefault", v(fn() -> V { undef() }))]),
              ])
            })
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
            let load : V = v(fn(layout : V) -> V {
              promise(() => {
                @host.checked(() => {
                  put(
                    el(v("layout-file")),
                    "files",
                    sequence([
                      obj([
                        ("size", v(3000)),
                        (
                          "text",
                          v(fn() -> V {
                            promise(() => {
                              return @host.checked(() => {
                                call(global_value("JSON"), "stringify", [layout])
                              })
                            })
                          }),
                        ),
                      ]),
                    ]),
                  )
                })
                |> ignore
                wait(() => invoke(fire, [v("load-form"), v("submit")]))
                |> ignore
                undef()
              })
            })
            let choose : V = v(fn(csv : V) -> V {
              let bytes : V = call(global_value("Buffer"), "from", [csv])
              put(
                el(v("placements-file")),
                "files",
                sequence([
                  obj([
                    ("size", prop(bytes, "length")),
                    (
                      "arrayBuffer",
                      v(fn() -> V { promise(() => { return bytes }) }),
                    ),
                  ]),
                ]),
              )
              |> ignore
              invoke(fire, [v("placements-file"), v("change")]) |> ignore
              undef()
            })
            wait(() => invoke(load, [seed.val])) |> ignore
            let original_link : V = prop(
              lookup(prop(el(v("downloads")), "children"), v(0)),
              "href",
            )
            wait(() => invoke(fire, [v("placements-export")])) |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              wait(() => {
                call(
                  call(blobs, "get", [
                    prop(
                      lookup(
                        prop(el(v("placements-download")), "children"),
                        v(0),
                      ),
                      "href",
                    ),
                  ]),
                  "text",
                  [],
                )
              }),
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
                    "exportReferencePlacements",
                  ),
                  [seed.val],
                ),
                "csv",
              ),
            ])
            |> ignore
            @host.checked(() => invoke(choose, [changed_csv(undef())]))
            |> ignore
            wait(() => invoke(fire, [v("placements-form"), v("submit")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    lookup(prop(el(v("downloads")), "children"), v(0)),
                    "href",
                  ),
                  original_link,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(el(v("placements-apply")), "disabled"), v(false)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "match",
                [
                  prop(el(v("placements-status")), "textContent"),
                  make(global_value("RegExp"), [
                    v("2 changed placements"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => invoke(fire, [v("placements-cancel")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(el(v("placements-apply")), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => invoke(fire, [v("placements-apply")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    lookup(prop(el(v("downloads")), "children"), v(0)),
                    "href",
                  ),
                  original_link,
                ],
              )
            })
            |> ignore
            for failure in entries(sequence([v("fail"), v("mismatch")])) {
              @host.checked(() => {
                mode = failure
                mode
              })
              |> ignore
              wait(() => invoke(fire, [v("placements-form"), v("submit")]))
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [prop(el(v("placements-apply")), "disabled"), v(true)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(
                      lookup(prop(el(v("downloads")), "children"), v(0)),
                      "href",
                    ),
                    original_link,
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => {
              mode = v("normal")
              mode
            })
            |> ignore
            @host.checked(() => {
              hold = v(true)
              hold
            })
            |> ignore
            let pending : V = @host.checked(() => {
              invoke(fire, [v("placements-form"), v("submit")])
            })
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setTimeout"), [resolve, v(20)])
                }),
              ])
            })
            |> ignore
            let call_count : V = prop(calls, "length")
            wait(() => invoke(fire, [v("placements-form"), v("submit")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(calls, "length"), call_count],
              )
            })
            |> ignore
            @host.checked(() => {
              invoke(choose, [
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "exportReferencePlacements",
                    ),
                    [seed.val],
                  ),
                  "csv",
                ),
              ])
            })
            |> ignore
            @host.checked(() => invoke(hold, [])) |> ignore
            @host.checked(() => {
              hold = absent
              hold
            })
            |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(el(v("placements-apply")), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => invoke(choose, [changed_csv(undef())]))
            |> ignore
            wait(() => invoke(fire, [v("placements-form"), v("submit")]))
            |> ignore
            @host.checked(() => invoke(fire, [v("placements-apply")])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                wait(() => invoke(saved, [])),
                prop(invoke(expected.val, []), "layout"),
              ],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(prop(el(v("placements-download")), "children"), "length"),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(el(v("layout-undo")), "disabled"), v(false)],
              )
            })
            |> ignore
            wait(() => invoke(fire, [v("layout-undo")])) |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "composeReferenceLayout",
                  ),
                  [wait(() => invoke(saved, []))],
                ),
                "layout_sha256",
              ),
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "composeReferenceLayout",
                  ),
                  [seed.val],
                ),
                "layout_sha256",
              ),
            ])
            |> ignore
            wait(() => invoke(fire, [v("layout-redo")])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                wait(() => invoke(saved, [])),
                prop(invoke(expected.val, []), "layout"),
              ],
            )
            |> ignore
            wait(() => invoke(load, [seed.val])) |> ignore
            @host.checked(() => invoke(choose, [changed_csv(undef())]))
            |> ignore
            wait(() => invoke(fire, [v("placements-form"), v("submit")]))
            |> ignore
            @host.checked(() => put(el(v("scale")), "value", v("3"))) |> ignore
            @host.checked(() => invoke(fire, [v("scale"), v("input")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(el(v("placements-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(el(v("placements-apply")), "disabled"), v(true)],
              )
            })
            |> ignore
            let count : V = prop(calls, "length")
            wait(() => invoke(fire, [v("placements-form"), v("submit")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(calls, "length"), count],
              )
            })
            |> ignore
            @host.checked(() => invoke(fire, [v("discard-placement")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [prop(el(v("placements-controls")), "disabled"), v(false)],
              )
            })
            |> ignore
            wait(() => invoke(fire, [v("placements-form"), v("submit")]))
            |> ignore
            @host.checked(() => invoke(fire, [v("placements-apply")])) |> ignore
            let edited : V = wait(() => invoke(saved, []))
            wait(() => invoke(load, [edited])) |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "composeReferenceLayout",
                  ),
                  [wait(() => invoke(saved, []))],
                ),
                "geometry_sha256",
              ),
              prop(invoke(expected.val, []), "geometry_sha256"),
            ])
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
