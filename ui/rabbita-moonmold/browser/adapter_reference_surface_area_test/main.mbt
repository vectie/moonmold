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
let copy : Ref[V] = Ref(undef())

///|
let measure : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
let vector_near : Ref[V] = Ref(undef())

///|
let one : Ref[V] = Ref(undef())

///|
let triangle : Ref[V] = Ref(undef())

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
    layout.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          invoke(fixture.val, [v("reference-surface-area.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    copy.val = v(fn(value : V) -> V {
      return invoke(global_value("structuredClone"), [value])
    })
    measure.val = v(fn(arg_0 : V, arg_1 : V) -> V {
      let value : V = default_value(arg_0, () => layout.val)
      let instance_ids : V = default_value(arg_1, () => {
        call(prop(value, "instances"), "map", [
          v(fn(item : V) -> V { return prop(item, "id") }),
        ])
      })
      return invoke(
        prop(prop(api_bindings, "dependency_6"), "measureReferenceSurfaceArea"),
        [obj([("layout", value), ("instance_ids", instance_ids)])],
      )
    })
    near.val = v(fn(a : V, b : V, arg_2 : V) -> V {
      let epsilon : V = default_value(arg_2, () => v(1.0e-8))
      return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(call(global_value("Math"), "abs", [v(number(a) - number(b))])) <=
          number(epsilon),
        ),
        v(string(a) + " should equal " + string(b)),
      ])
    })
    vector_near.val = v(fn(a : V, b : V) -> V {
      return call(a, "forEach", [
        v(fn(n : V, axis : V) -> V {
          return invoke(near.val, [n, lookup(b, axis)])
        }),
      ])
    })
    one.val = v(fn(source : V, transform : V) -> V {
      return obj([
        ("contract_id", prop(layout.val, "contract_id")),
        ("name", v("one-reference")),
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
    triangle.val = obj([
      ("input_format", v("obj")),
      ("units", v("mm")),
      ("text", v("v 0 0 0\nv 4 0 0\nv 0 3 0\nf 1 2 3\n")),
    ])
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "mixed-unit scaled panels produce a source-bound 1850 mm2 schedule without changing the layout",
        ),
        v(fn() -> V {
          let input : V = invoke(copy.val, [layout.val])
          let before : V = invoke(copy.val, [input])
          let result_value : V = invoke(measure.val, [input])
          let composed : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
            [input],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input, before],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(result_value, "parts"), "map", [
                v(fn(part : V) -> V {
                  return prop(part, "triangle_sum_area_mm2")
                }),
              ]),
              sequence([v(200), v(1350), v(300)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "total"), "triangle_sum_area_mm2"),
            v(1850),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "total"), "triangle_sum_area_m2"),
            v(0.00185),
          ])
          |> ignore
          invoke(vector_near.val, [
            prop(
              lookup(prop(result_value, "parts"), v(0)),
              "surface_centroid_mm",
            ),
            sequence([v(10), v(5), v(0)]),
          ])
          |> ignore
          invoke(vector_near.val, [
            prop(
              lookup(prop(result_value, "parts"), v(1)),
              "surface_centroid_mm",
            ),
            sequence([v(122.5), v(20), v(20)]),
          ])
          |> ignore
          invoke(vector_near.val, [
            prop(
              lookup(prop(result_value, "parts"), v(2)),
              "surface_centroid_mm",
            ),
            sequence([v(-30.0), v(20.0 / 3.0), v(0)]),
          ])
          |> ignore
          invoke(vector_near.val, [
            prop(prop(result_value, "total"), "surface_centroid_mm"),
            sequence([
              v(158375.0 / 1850.0),
              v(30000.0 / 1850.0),
              v(27000.0 / 1850.0),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "total"), "triangle_count"),
            v(5),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "layout_sha256"),
            prop(composed, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "geometry_sha256"),
            prop(composed, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(result_value, "parts"), "forEach", [
            v(fn(part : V, i : V) -> V {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(part, "source_sha256"),
                  prop(lookup(prop(composed, "parts"), i), "source_sha256"),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(part, "transform"),
                  prop(lookup(prop(composed, "parts"), i), "transform"),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(part, "triangle_range"),
                  prop(lookup(prop(composed, "parts"), i), "triangle_range"),
                ],
              )
              |> ignore
              undef()
            }),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(result_value, "parts"), v(2)), "part_ids"),
              sequence([v("object-1")]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "doesNotMatch",
            [
              prop(prop(result_value, "exports"), "json"),
              make(global_value("RegExp"), [
                v("source\\.text|\"text\"|data_base64"),
                v(""),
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
          "chosen parts use layout order and exclude offcuts and unreferenced vertices",
        ),
        v(fn() -> V {
          let result_value : V = invoke(measure.val, [
            layout.val,
            sequence([v("selected-bracket"), v("base")]),
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(result_value, "instance_ids"),
              sequence([v("base"), v("selected-bracket")]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "instance_count"),
            v(2),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "layout_instance_count"),
            v(3),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "total"), "triangle_sum_area_mm2"),
            v(500),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(measure.val, [
                layout.val,
                sequence([v("base"), v("selected-bracket")]),
              ]),
              result_value,
            ],
          )
          |> ignore
          let changed : V = invoke(copy.val, [layout.val])
          put(
            prop(lookup(prop(changed, "instances"), v(0)), "source"),
            "text",
            call(
              prop(
                prop(lookup(prop(changed, "instances"), v(0)), "source"),
                "text",
              ),
              "replace",
              [v("v 99 99 99\n"), v("")],
            ),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(invoke(measure.val, [changed]), "parts"), v(0)),
              "triangle_sum_area_mm2",
            ),
            v(200),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(invoke(measure.val, [changed]), "layout_sha256"),
              prop(result_value, "layout_sha256"),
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
          "rigid placement preserves area; uniform scale squares area; centroid follows the actual composed placement",
        ),
        v(fn() -> V {
          let original : V = invoke(measure.val, [
            invoke(one.val, [triangle.val]),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(original, "total"), "triangle_sum_area_mm2"),
            v(6),
          ])
          |> ignore
          let transformed : V = invoke(one.val, [
            triangle.val,
            obj([
              ("scale", v(2.5)),
              ("rotation_deg", sequence([v(25), v(-40.0), v(70)])),
              ("center_and_ground", v(true)),
              ("translation_mm", sequence([v(70), v(-90.0), v(120)])),
            ]),
          ])
          let result_value : V = invoke(measure.val, [transformed])
          let composed : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
            [transformed],
          )
          invoke(near.val, [
            prop(prop(result_value, "total"), "triangle_sum_area_mm2"),
            v(37.5),
          ])
          |> ignore
          invoke(vector_near.val, [
            prop(prop(result_value, "total"), "surface_centroid_mm"),
            call(sequence([v(0), v(1), v(2)]), "map", [
              v(fn(axis : V) -> V {
                return v(
                  number(
                    call(prop(composed, "vertices"), "reduce", [
                      v(fn(sum : V, point : V) -> V {
                        return combine(sum, lookup(point, axis))
                      }),
                      v(0),
                    ]),
                  ) /
                  3.0,
                )
              }),
            ]),
          ])
          |> ignore
          let translated : V = invoke(copy.val, [transformed])
          put(
            prop(lookup(prop(translated, "instances"), v(0)), "transform"),
            "translation_mm",
            sequence([v(80), v(-70.0), v(150)]),
          )
          |> ignore
          let moved : V = invoke(measure.val, [translated])
          invoke(near.val, [
            prop(prop(moved, "total"), "triangle_sum_area_mm2"),
            prop(prop(result_value, "total"), "triangle_sum_area_mm2"),
          ])
          |> ignore
          invoke(vector_near.val, [
            prop(prop(moved, "total"), "surface_centroid_mm"),
            call(
              prop(prop(result_value, "total"), "surface_centroid_mm"),
              "map",
              [
                v(fn(n : V, axis : V) -> V {
                  return combine(
                    n,
                    lookup(sequence([v(10), v(20), v(30)]), axis),
                  )
                }),
              ],
            ),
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
          "duplicate, reversed and coincident faces count separately, without exterior union or inferred second sides",
        ),
        v(fn() -> V {
          let source : V = merge([
            obj([]),
            triangle.val,
            obj([("text", combine(prop(triangle.val, "text"), v("f 3 2 1\n")))]),
          ])
          let duplicated : V = invoke(one.val, [source])
          call(prop(duplicated, "instances"), "push", [
            obj([("id", v("overlap")), ("source", invoke(copy.val, [source]))]),
          ])
          |> ignore
          let result_value : V = invoke(measure.val, [duplicated])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(result_value, "parts"), "map", [
                v(fn(part : V) -> V {
                  return prop(part, "triangle_sum_area_mm2")
                }),
              ]),
              sequence([v(12), v(12)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "total"), "triangle_sum_area_mm2"),
            v(24),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                invoke(measure.val, [invoke(one.val, [triangle.val])]),
                "total",
              ),
              "triangle_sum_area_mm2",
            ),
            v(6),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(result_value, "qualification"),
            make(global_value("RegExp"), [v("Not exposed exterior area"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            call(prop(result_value, "limitations"), "join", [v(" ")]),
            make(global_value("RegExp"), [
              v("Duplicate, overlapping, internal and coincident"),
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
          "binary STL, binary PLY and imported GLB selections measure through ordinary layout composition",
        ),
        v(fn() -> V {
          promise(() => {
            let stl : V = {
              let arguments : FixedArray[V] = [
                obj([
                  ("input_format", v("stl")),
                  ("units", v("in")),
                  (
                    "data_base64",
                    call(
                      wait(() => {
                        invoke(
                          prop(prop(api_bindings, "dependency_2"), "readFile"),
                          [
                            invoke(fixture.val, [
                              v("reference-tetrahedron-binary.stl"),
                            ]),
                          ],
                        )
                      }),
                      "toString",
                      [v("base64")],
                    ),
                  ),
                ]),
              ]
              @host.checked(() => invoke(one.val, arguments))
            }
            let ply : V = {
              let arguments : FixedArray[V] = [
                obj([
                  ("input_format", v("ply")),
                  ("units", v("mm")),
                  (
                    "data_base64",
                    call(
                      wait(() => {
                        invoke(
                          prop(prop(api_bindings, "dependency_2"), "readFile"),
                          [
                            invoke(fixture.val, [
                              v("reference-tetrahedron-be.ply"),
                            ]),
                          ],
                        )
                      }),
                      "toString",
                      [v("base64")],
                    ),
                  ),
                ]),
              ]
              @host.checked(() => invoke(one.val, arguments))
            }
            @host.checked(() => {
              invoke(near.val, [
                prop(
                  prop(invoke(measure.val, [ply]), "total"),
                  "triangle_sum_area_mm2",
                ),
                combine(v(13), call(global_value("Math"), "sqrt", [v(61)])),
              ])
            })
            |> ignore
            @host.checked(() => {
              invoke(near.val, [
                prop(
                  prop(invoke(measure.val, [stl]), "total"),
                  "triangle_sum_area_mm2",
                ),
                v(
                  number(
                    combine(v(13), call(global_value("Math"), "sqrt", [v(61)])),
                  ) *
                  number(call(global_value("Math"), "pow", [v(25.4), v(2)])),
                ),
              ])
            })
            |> ignore
            let imported : V = {
              let arguments : FixedArray[V] = [
                obj([
                  ("name", v("scene")),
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
                ]),
              ]
              @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "importReferenceGlbLayout",
                  ),
                  arguments,
                )
              })
            }
            let first : V = @host.checked(() => {
              invoke(measure.val, [prop(imported, "layout")])
            })
            let reopened : V = @host.checked(() => {
              invoke(measure.val, [
                call(global_value("JSON"), "parse", [
                  prop(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_7"),
                          "composeReferenceLayout",
                        ),
                        [prop(imported, "layout")],
                      ),
                      "exports",
                    ),
                    "layout",
                  ),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [first, reopened],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(first, "parts"), "length"), v(2)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(first, "parts"), "forEach", [
                v(fn(part : V, i : V) -> V {
                  return call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "deepEqual",
                    [
                      prop(part, "node_ids"),
                      prop(
                        prop(
                          lookup(prop(prop(imported, "layout"), "instances"), i),
                          "source",
                        ),
                        "node_ids",
                      ),
                    ],
                  )
                }),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(
                  number(prop(prop(first, "total"), "triangle_sum_area_mm2")) >
                  0.0,
                ),
              ])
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
          "report and CSV reopen consistently; later edits require a new exact-layout observation",
        ),
        v(fn() -> V {
          let first : V = invoke(measure.val, [])
          let group_6608 : V = first
          let exports : V = prop(group_6608, "exports")
          let report : V = without(group_6608, ["exports"])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(global_value("JSON"), "parse", [prop(exports, "json")]),
              report,
            ],
          )
          |> ignore
          let rows : V = call(
            call(call(prop(exports, "csv"), "trim", []), "split", [v("\r\n")]),
            "map",
            [v(fn(row : V) -> V { return call(row, "split", [v(",")]) })],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(rows, "shift", []),
              sequence(
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      prop(
                        prop(api_bindings, "dependency_6"),
                        "SURFACE_AREA_COLUMNS",
                      ),
                    ]),
                  ),
                ]).cast(),
              ),
            ],
          )
          |> ignore
          call(rows, "forEach", [
            v(fn(row : V, i : V) -> V {
              let values : V = call(global_value("Object"), "fromEntries", [
                call(
                  prop(
                    prop(api_bindings, "dependency_6"),
                    "SURFACE_AREA_COLUMNS",
                  ),
                  "map",
                  [
                    v(fn(column : V, j : V) -> V {
                      return sequence([column, lookup(row, j)])
                    }),
                  ],
                ),
              ])
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(values, "layout_sha256"), prop(first, "layout_sha256")],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(values, "geometry_sha256"),
                  prop(first, "geometry_sha256"),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(values, "source_sha256"),
                  prop(lookup(prop(first, "parts"), i), "source_sha256"),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  invoke(global_value("Number"), [
                    prop(values, "triangle_sum_area_mm2"),
                  ]),
                  prop(lookup(prop(first, "parts"), i), "triangle_sum_area_mm2"),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  invoke(global_value("Number"), [
                    prop(values, "surface_centroid_x_mm"),
                  ]),
                  lookup(
                    prop(lookup(prop(first, "parts"), i), "surface_centroid_mm"),
                    v(0),
                  ),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(values, "physical_authority"), v("false")],
              )
              |> ignore
              undef()
            }),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(rows, "reduce", [
              v(fn(sum : V, row : V) -> V {
                return combine(
                  sum,
                  invoke(global_value("Number"), [
                    lookup(
                      row,
                      call(
                        prop(
                          prop(api_bindings, "dependency_6"),
                          "SURFACE_AREA_COLUMNS",
                        ),
                        "indexOf",
                        [v("triangle_sum_area_mm2")],
                      ),
                    ),
                  ]),
                )
              }),
              v(0),
            ]),
            prop(prop(first, "total"), "triangle_sum_area_mm2"),
          ])
          |> ignore
          let reopened : V = call(global_value("JSON"), "parse", [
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
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [invoke(measure.val, [reopened]), first],
          )
          |> ignore
          put(
            prop(lookup(prop(reopened, "instances"), v(0)), "transform"),
            "scale",
            v(2),
          )
          |> ignore
          let edited : V = invoke(measure.val, [reopened])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(edited, "parts"), v(0)), "triangle_sum_area_mm2"),
            v(800),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(edited, "layout_sha256"), prop(first, "layout_sha256")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(edited, "geometry_sha256"), prop(first, "geometry_sha256")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(edited, "parts"), v(1)),
              lookup(prop(first, "parts"), v(1)),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [invoke(measure.val, []), first],
          )
          |> ignore
          let comment : V = invoke(copy.val, [layout.val])
          put(
            prop(lookup(prop(comment, "instances"), v(2)), "source"),
            "text",
            combine(
              prop(
                prop(lookup(prop(comment, "instances"), v(2)), "source"),
                "text",
              ),
              v("# revised provenance\n"),
            ),
          )
          |> ignore
          let selected : V = invoke(measure.val, [
            layout.val,
            sequence([v("base")]),
          ])
          let after : V = invoke(measure.val, [comment, sequence([v("base")])])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(after, "layout_sha256"), prop(selected, "layout_sha256")],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(after, "geometry_sha256"),
            prop(selected, "geometry_sha256"),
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
          "empty or stale instance choices and collapsed triangles reject rather than fabricate a schedule",
        ),
        v(fn() -> V {
          let snapshot : V = invoke(copy.val, [layout.val])
          for
            instance_ids in entries(
              sequence([
                sequence([]),
                sequence([v("unknown")]),
                sequence([v("base"), v("base")]),
                absent,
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
                      "measureReferenceSurfaceArea",
                    ),
                    [
                      obj([
                        ("layout", layout.val),
                        ("instance_ids", instance_ids),
                      ]),
                    ],
                  )
                }),
                obj([("code", v("invalid-reference-surface-area"))]),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_6"),
                  "measureReferenceSurfaceArea",
                ),
                [
                  obj([
                    ("layout", layout.val),
                    ("instance_ids", sequence([v("base")])),
                    ("thickness", v(2)),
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
          let small : V = merge([
            obj([]),
            triangle.val,
            obj([
              ("text", v("v 0 0 0\nv 0.000001 0 0\nv 0 0.000001 0\nf 1 2 3\n")),
            ]),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(measure.val, [
                invoke(one.val, [
                  small,
                  obj([
                    ("scale", v(0.000001)),
                    (
                      "translation_mm",
                      sequence([v(999999000), v(999999000), v(999999000)]),
                    ),
                  ]),
                ]),
              ])
            }),
            make(global_value("RegExp"), [v("collapses a triangle"), v("")]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [layout.val, snapshot],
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
          "CLI exports real files and stdout, reopens the editable source, and never replaces existing outputs",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                invoke(prop(prop(api_bindings, "dependency_5"), "join"), [
                  invoke(prop(prop(api_bindings, "dependency_4"), "tmpdir"), []),
                  v("moonmold-area-files-"),
                ]),
              ])
            })
            let source : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_5"), "join"), [
                dir,
                v("panels.layout.json"),
              ])
            })
            let report : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_5"), "join"), [
                dir,
                v("area.json"),
              ])
            })
            let csv : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_5"), "join"), [
                dir,
                v("area.csv"),
              ])
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                source,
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
              ])
            })
            |> ignore
            let source_before : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                source,
              ])
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-area.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let run : V = v(fn(args : V) -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_3"), "spawnSync"),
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
            let args : V = sequence([v("--input"), source])
            let all : V = @host.checked(() => {
              invoke(run, [
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [args])),
                    sequence([v("--output")]),
                    sequence([report]),
                  ]).cast(),
                ),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(all, "status"), v(0), prop(all, "stderr")],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  report,
                  v("utf8"),
                ])
              }),
              prop(prop(invoke(measure.val, []), "exports"), "json"),
            ])
            |> ignore
            let selected : V = @host.checked(() => {
              invoke(run, [
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [args])),
                    sequence([v("--instances")]),
                    sequence([v("base,selected-bracket")]),
                    sequence([v("--format")]),
                    sequence([v("csv")]),
                    sequence([v("--output")]),
                    sequence([csv]),
                  ]).cast(),
                ),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(selected, "status"), v(0), prop(selected, "stderr")],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  csv,
                  v("utf8"),
                ])
              }),
              prop(
                prop(
                  invoke(measure.val, [
                    layout.val,
                    sequence([v("base"), v("selected-bracket")]),
                  ]),
                  "exports",
                ),
                "csv",
              ),
            ])
            |> ignore
            let stdout : V = @host.checked(() => invoke(run, [args]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(stdout, "status"), v(0)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(stdout, "stdout"),
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  report,
                  v("utf8"),
                ])
              }),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [
                      sequence(
                        spread([
                          v(call(global_value("Array"), "from", [args])),
                          sequence([v("--output")]),
                          sequence([source]),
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
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    source,
                  ])
                }),
                source_before,
              ],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [
                      sequence(
                        spread([
                          v(call(global_value("Array"), "from", [args])),
                          sequence([v("--output")]),
                          sequence([report]),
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
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  report,
                  v("utf8"),
                ])
              }),
              prop(stdout, "stdout"),
            ])
            |> ignore
            let invalid : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_5"), "join"), [
                dir,
                v("bad.json"),
              ])
            })
            let absent_value : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_5"), "join"), [
                dir,
                v("absent.csv"),
              ])
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                invalid,
                call(global_value("Buffer"), "from", [sequence([v(255)])]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [
                      sequence([
                        v("--input"),
                        invalid,
                        v("--output"),
                        absent_value,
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
                    absent_value,
                  ]),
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
                    invoke(run, [
                      sequence(
                        spread([
                          v(call(global_value("Array"), "from", [args])),
                          sequence([v("--instances")]),
                          sequence([v("unknown")]),
                          sequence([v("--output")]),
                          sequence([absent_value]),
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
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  invoke(prop(prop(api_bindings, "dependency_2"), "access"), [
                    absent_value,
                  ]),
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
                    invoke(run, [
                      sequence(
                        spread([
                          v(call(global_value("Array"), "from", [args])),
                          sequence([v("--format")]),
                          sequence([v("obj")]),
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [
                      sequence(
                        spread([
                          v(call(global_value("Array"), "from", [args])),
                          sequence([v("--input")]),
                          sequence([source]),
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
          "operator HTTP serves exact JSON/CSV observation and selectable page without persisting model state",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let workspace : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                invoke(prop(prop(api_bindings, "dependency_5"), "join"), [
                  invoke(prop(prop(api_bindings, "dependency_4"), "tmpdir"), []),
                  v("moonmold-area-http-"),
                ]),
              ])
            })
            let server : V = @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_9"), "createOperatorServer"),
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
            let request : V = v(fn(input : V) -> V {
              return invoke(global_value("fetch"), [
                v(string(base) + "/api/reference-layout/surface-area"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [input])),
                ]),
              ])
            })
            let response : V = wait(() => {
              invoke(request, [
                obj([
                  ("layout", layout.val),
                  ("instance_ids", sequence([v("upright")])),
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
                invoke(measure.val, [layout.val, sequence([v("upright")])]),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => {
                  invoke(request, [
                    obj([
                      ("layout", layout.val),
                      ("instance_ids", sequence([v("removed")])),
                    ]),
                  ])
                }),
                "status",
              ),
              v(400),
            ])
            |> ignore
            let html : V = {
              let pending_item = call(
                wait(() => {
                  invoke(global_value("fetch"), [
                    v(string(base) + "/reference-layout"),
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
                    v("Calculate measurement schedule"),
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
                    v("id=\"surface-area-targets\" multiple"),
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
                    v("id=\"measurement-mode\""),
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
                    v("Algebraic closed-shell volume and centroid"),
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
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "readdir"), [
                    workspace,
                  ])
                }),
                sequence([]),
              ],
            )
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
