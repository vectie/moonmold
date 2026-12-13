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
let cube : Ref[V] = Ref(undef())

///|
let layout : Ref[V] = Ref(undef())

///|
let part : Ref[V] = Ref(undef())

///|
let slice : Ref[V] = Ref(undef())

///|
let sha : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    cube.val = obj([
      ("input_format", v("obj")),
      ("units", v("mm")),
      (
        "text",
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
            make(global_value("URL"), [
              v("../fixtures/reference-section-cube.obj"),
              prop(prop(api_bindings, "meta"), "url"),
            ]),
            v("utf8"),
          ])
        }),
      ),
      ("name", v("cube")),
    ])
    layout.val = @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
      let instances : V = @host.call(args_list, "slice", [@host.v(0)])
      return obj([
        (
          "contract_id",
          prop(prop(api_bindings, "dependency_7"), "LAYOUT_CONTRACT"),
        ),
        ("name", v("section-study")),
        ("instances", instances),
      ])
    })
    part.val = v(fn(id : V, arg_1 : V) -> V {
      let transform : V = default_value(arg_1, () => obj([]))
      return obj([
        ("id", id),
        ("source", invoke(global_value("structuredClone"), [cube.val])),
        ("transform", transform),
      ])
    })
    slice.val = v(fn(input : V, arg_1 : V, arg_2 : V) -> V {
      let axis : V = default_value(arg_1, () => v("z"))
      let position_mm : V = default_value(arg_2, () => v(10))
      return invoke(
        prop(prop(api_bindings, "dependency_5"), "sectionReferenceLayout"),
        [input, obj([("axis", axis), ("position_mm", position_mm)])],
      )
    })
    sha.val = v(fn(value : V) -> V {
      return call(
        call(
          invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [
            invoke(prop(prop(api_bindings, "dependency_8"), "canonicalJson"), [
              value,
            ]),
          ],
        ),
        "digest",
        [v("hex")],
      )
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
        v(
          "X/Y/Z sections preserve coincident instances and local/global triangle lineage",
        ),
        v(fn() -> V {
          for axis in entries(sequence([v("x"), v("y"), v("z")])) {
            let input : V = invoke(layout.val, [
              invoke(part.val, [v("first")]),
              invoke(part.val, [v("second")]),
            ])
            let before : V = invoke(global_value("structuredClone"), [input])
            let result_value : V = invoke(slice.val, [input, axis])
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [input, before],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(result_value, "segment_count"),
              v(16),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(result_value, "segment_length_sum_mm"),
              v(160),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(result_value, "parts"), "length"),
              v(2),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(result_value, "physical_authority"),
              v(false),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(result_value, "qualification"),
              make(global_value("RegExp"), [v("No collision, clearance"), v("")]),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(result_value, "bounds_uv_mm"),
                obj([
                  ("min", sequence([v(0), v(0)])),
                  ("max", sequence([v(20), v(20)])),
                  ("size", sequence([v(20), v(20)])),
                ]),
              ],
            )
            |> ignore
            for line in entries(prop(result_value, "segments")) {
              let offset : V = if truthy(
                  v(same(prop(line, "instance_id"), v("second"))),
                ) {
                v(12)
              } else {
                v(0)
              }
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(line, "layout_triangle_ids"),
                  call(prop(line, "triangle_ids"), "map", [
                    v(fn(n : V) -> V { return combine(n, offset) }),
                  ]),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(line, "source_sha256"),
                  prop(
                    lookup(prop(result_value, "parts"), v(0)),
                    "source_sha256",
                  ),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  lookup(
                    prop(line, "start_mm"),
                    call(sequence([v("x"), v("y"), v("z")]), "indexOf", [axis]),
                  ),
                  v(10),
                ],
              )
              |> ignore
            }
            let group_2045 : V = result_value
            let exports : V = prop(group_2045, "exports")
            let section_sha256 : V = prop(group_2045, "section_sha256")
            let hashed : V = without(group_2045, ["exports", "section_sha256"])
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              section_sha256,
              invoke(sha.val, [hashed]),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(exports, "svg"),
              make(global_value("RegExp"), [
                v("data-instance-id=\"first\""),
                v(""),
              ]),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(exports, "svg"),
              make(global_value("RegExp"), [
                v("data-instance-id=\"second\""),
                v(""),
              ]),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              call(prop(exports, "svg"), "includes", [
                prop(result_value, "layout_sha256"),
              ]),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                call(call(prop(exports, "csv"), "trim", []), "split", [
                  v("\r\n"),
                ]),
                "length",
              ),
              v(19),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [invoke(slice.val, [input, axis]), result_value],
            )
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
        v(
          "placed mixed-unit sections match the independent source workflow and saved layout",
        ),
        v(fn() -> V {
          let a : V = invoke(part.val, [
            v("rotated"),
            obj([
              ("scale", v(2)),
              ("rotation_deg", sequence([v(30), v(15), v(90)])),
              ("center_and_ground", v(true)),
              ("translation_mm", sequence([v(5), v(-10.0), v(2)])),
            ]),
          ])
          let b : V = invoke(part.val, [
            v("inch"),
            obj([("translation_mm", sequence([v(0), v(0), v(-100.0)]))]),
          ])
          put(prop(b, "source"), "units", v("in")) |> ignore
          let input : V = invoke(layout.val, [a, b])
          let result_value : V = invoke(slice.val, [input])
          for
            element_2813 in entries(
              call(prop(input, "instances"), "entries", []),
            ) {
            let group_2813 : V = element_2813
            let index : V = opt(group_2813, "0")
            let instance : V = opt(group_2813, "1")
            let group_2873 : V = invoke(
              prop(prop(api_bindings, "dependency_6"), "sectionReferenceMesh"),
              [
                merge([
                  obj([]),
                  prop(instance, "source"),
                  obj([
                    ("transform", prop(instance, "transform")),
                    ("section", obj([("axis", v("z")), ("position_mm", v(10))])),
                  ]),
                ]),
              ],
            )
            let _exports : V = prop(group_2873, "exports")
            let expected : V = without(group_2873, ["exports"])
            let group_3028 : V = lookup(prop(result_value, "parts"), index)
            let _instance_id : V = prop(group_3028, "instance_id")
            let _triangle_range : V = prop(group_3028, "triangle_range")
            let actual : V = without(group_3028, [
              "instance_id", "triangle_range",
            ])
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [actual, expected],
            )
            |> ignore
          }
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(slice.val, [
                call(global_value("JSON"), "parse", [
                  prop(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_7"),
                          "composeReferenceLayout",
                        ),
                        [input],
                      ),
                      "exports",
                    ),
                    "layout",
                  ),
                ]),
              ]),
              result_value,
            ],
          )
          |> ignore
          let edited : V = invoke(global_value("structuredClone"), [input])
          ({
            let prior = lookup(
              prop(
                prop(lookup(prop(edited, "instances"), v(0)), "transform"),
                "translation_mm",
              ),
              v(0),
            )
            put(
              prop(
                prop(lookup(prop(edited, "instances"), v(0)), "transform"),
                "translation_mm",
              ),
              string(v(0)),
              combine(
                lookup(
                  prop(
                    prop(lookup(prop(edited, "instances"), v(0)), "transform"),
                    "translation_mm",
                  ),
                  v(0),
                ),
                v(1),
              ),
            )
            |> ignore
            prior
          })
          |> ignore
          let moved : V = invoke(slice.val, [edited])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(moved, "layout_sha256"), prop(result_value, "layout_sha256")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(moved, "section_sha256"),
              prop(result_value, "section_sha256"),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(moved, "parts"), v(1)),
              lookup(prop(result_value, "parts"), v(1)),
            ],
          )
          |> ignore
          put(
            lookup(prop(edited, "instances"), v(0)),
            "transform",
            prop(lookup(prop(input, "instances"), v(0)), "transform"),
          )
          |> ignore
          put(
            prop(lookup(prop(edited, "instances"), v(0)), "source"),
            "text",
            combine(
              prop(
                prop(lookup(prop(edited, "instances"), v(0)), "source"),
                "text",
              ),
              v("# source-only revision\n"),
            ),
          )
          |> ignore
          let revision : V = invoke(slice.val, [edited])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(revision, "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(revision, "layout_sha256"),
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
      invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
        v(
          "point contacts and coplanar omissions remain per instance, including empty exports",
        ),
        v(fn() -> V {
          let source : V = v(fn(text : V) -> V {
            return obj([
              ("input_format", v("obj")),
              ("units", v("mm")),
              ("text", text),
            ])
          })
          let input : V = invoke(layout.val, [
            obj([
              ("id", v("contact")),
              (
                "source",
                invoke(source, [v("v 0 0 0\nv 1 0 2\nv 0 1 2\nf 1 2 3\n")]),
              ),
            ]),
            obj([
              ("id", v("coplanar")),
              (
                "source",
                invoke(source, [v("v 0 0 0\nv 1 0 0\nv 0 1 0\nf 1 2 3\n")]),
              ),
            ]),
            invoke(part.val, [
              v("outside"),
              obj([("translation_mm", sequence([v(0), v(0), v(100)]))]),
            ]),
          ])
          let result_value : V = invoke(slice.val, [input, v("z"), v(0)])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(result_value, "parts"), "map", [
                v(fn(p : V) -> V { return prop(p, "status") }),
              ]),
              sequence([v("point-contact"), v("coplanar-only"), v("empty")]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "segment_count"),
            v(0),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "point_contact_count"),
            v(1),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "diagnostics"), "coplanar_triangles"),
            v(1),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(result_value, "exports"), "svg"),
            make(global_value("RegExp"), [
              v("circle data-instance-id=\"contact\""),
              v(""),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(result_value, "exports"), "csv"),
            make(global_value("RegExp"), [v("\"point-contact\""), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(
                call(prop(prop(result_value, "exports"), "csv"), "trim", []),
                "split",
                [v("\r\n")],
              ),
              "length",
            ),
            v(5),
          ])
          |> ignore
          let empty : V = invoke(slice.val, [input, v("z"), v(-10.0)])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(empty, "status"),
            v("empty"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(empty, "bounds_uv_mm"),
            absent,
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(
                call(prop(prop(empty, "exports"), "csv"), "trim", []),
                "split",
                [v("\r\n")],
              ),
              "length",
            ),
            v(4),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "doesNotMatch",
            [
              prop(prop(empty, "exports"), "svg"),
              make(global_value("RegExp"), [v("NaN|Infinity|undefined"), v("")]),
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
        v("binary STL keeps exact source bytes and independent IDs beside OBJ"),
        v(fn() -> V {
          promise(() => {
            let bytes : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                make(global_value("URL"), [
                  v("../fixtures/reference-tetrahedron-binary.stl"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
              ])
            })
            let binary : V = @host.checked(() => {
              obj([
                ("id", v("binary")),
                (
                  "source",
                  obj([
                    ("input_format", v("stl")),
                    ("units", v("cm")),
                    ("data_base64", call(bytes, "toString", [v("base64")])),
                  ]),
                ),
                (
                  "transform",
                  obj([("translation_mm", sequence([v(30), v(0), v(0)]))]),
                ),
              ])
            })
            let result_value : V = @host.checked(() => {
              invoke(slice.val, [
                invoke(layout.val, [invoke(part.val, [v("obj")]), binary]),
                v("z"),
                v(20),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    lookup(prop(result_value, "parts"), v(1)),
                    "source_encoding",
                  ),
                  v("binary"),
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
                    lookup(prop(result_value, "parts"), v(1)),
                    "source_sha256",
                  ),
                  call(
                    call(
                      invoke(
                        prop(prop(api_bindings, "dependency_3"), "createHash"),
                        [v("sha256")],
                      ),
                      "update",
                      [bytes],
                    ),
                    "digest",
                    [v("hex")],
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
                    lookup(prop(result_value, "parts"), v(1)),
                    "segment_count",
                  ),
                  v(3),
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
                    lookup(prop(result_value, "parts"), v(1)),
                    "bounds_uv_mm",
                  ),
                  obj([
                    ("min", sequence([v(30), v(0)])),
                    ("max", sequence([v(40), v(15)])),
                    ("size", sequence([v(10), v(15)])),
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
                    prop(
                      lookup(prop(result_value, "parts"), v(0)),
                      "diagnostics",
                    ),
                    "coplanar_triangles",
                  ),
                  v(2),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_4"), "default"), arguments)
      })
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
        v(
          "malformed planes/layouts reject and large separated parts retain independent tolerance",
        ),
        v(fn() -> V {
          let input : V = invoke(layout.val, [
            invoke(part.val, [v("small")]),
            invoke(part.val, [
              v("far"),
              obj([("translation_mm", sequence([v(0), v(0), v(900000000)]))]),
            ]),
          ])
          for
            plane in entries(
              sequence([
                absent,
                obj([]),
                obj([("axis", v("Z")), ("position_mm", v(0))]),
                obj([
                  ("axis", v("z")),
                  ("position_mm", global_value("Infinity")),
                ]),
                obj([("axis", v("z")), ("position_mm", v("0"))]),
                obj([
                  ("axis", v("z")),
                  ("position_mm", combine(v(1000000000.0), v(1))),
                ]),
                obj([
                  ("axis", v("z")),
                  ("position_mm", v(0)),
                  ("script", v("x")),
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
                      prop(api_bindings, "dependency_5"),
                      "sectionReferenceLayout",
                    ),
                    [input, plane],
                  )
                }),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(slice.val, [
                invoke(layout.val, [
                  invoke(part.val, [v("dup")]),
                  invoke(part.val, [v("dup")]),
                ]),
              ])
            }),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(slice.val, [
                merge([obj([]), input, obj([("extra", v(true))])]),
              ])
            }),
          ])
          |> ignore
          let result_value : V = invoke(slice.val, [input])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(result_value, "parts"), v(0)), "segment_count"),
            v(8),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(result_value, "parts"), v(1)), "status"),
            v("empty"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              number(
                prop(lookup(prop(result_value, "parts"), v(0)), "tolerance_mm"),
              ) <
              number(
                prop(lookup(prop(result_value, "parts"), v(1)), "tolerance_mm"),
              ),
            ),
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
          "CLI emits JSON/SVG/CSV, rejects malformed options, and never replaces existing files",
        ),
        v(fn() -> V {
          promise(() => {
            let directory : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
                if truthy(
                    prop(
                      prop(global_value("process"), "env"),
                      "MOONMOLD_LAYOUT_SECTION_TEST_ROOT",
                    ),
                  ) {
                  v(
                    string(
                      prop(
                        prop(global_value("process"), "env"),
                        "MOONMOLD_LAYOUT_SECTION_TEST_ROOT",
                      ),
                    ) +
                    "/case-",
                  )
                } else {
                  make(global_value("URL"), [
                    v("../evidence/layout-section-test-"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ])
                },
              ])
            })
            let input_path : V = v(string(directory) + "/input.json")
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
                input_path,
                call(global_value("JSON"), "stringify", [
                  invoke(layout.val, [invoke(part.val, [v("cube")])]),
                ]),
              ])
            })
            |> ignore
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-layout.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let run : V = v(fn(args : V) -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_2"), "spawnSync"),
                [
                  prop(global_value("process"), "execPath"),
                  sequence(
                    spread([
                      sequence([cli]),
                      sequence([v("--input")]),
                      sequence([input_path]),
                      v(call(global_value("Array"), "from", [args])),
                    ]).cast(),
                  ),
                  obj([("encoding", v("utf8"))]),
                ],
              )
            })
            let plane : V = sequence([
              v("--section-axis"),
              v("z"),
              v("--section-position"),
              v("10"),
            ])
            for format in entries(sequence([v("json"), v("svg"), v("csv")])) {
              let output : V = v(
                string(directory) + "/section." + string(format),
              )
              let executed : V = @host.checked(() => {
                invoke(run, [
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [plane])),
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
                  [prop(executed, "status"), v(0), prop(executed, "stderr")],
                )
              })
              |> ignore
              let bytes : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              })
              if truthy(v(same(format, v("json")))) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(
                        call(global_value("JSON"), "parse", [bytes]),
                        "segment_count",
                      ),
                      v(8),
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
                      invoke(run, [
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [plane])),
                            sequence([v("--format")]),
                            sequence([format]),
                            sequence([v("--output")]),
                            sequence([output]),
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
                "equal",
                [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_1"), "readFile"),
                      [output, v("utf8")],
                    )
                  }),
                  bytes,
                ],
              )
              |> ignore
            }
            for
              args in entries(
                sequence([
                  sequence([v("--section-axis"), v("z")]),
                  sequence([v("--section-position"), v("10")]),
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [plane])),
                      sequence([v("--format")]),
                      sequence([v("obj")]),
                    ]).cast(),
                  ),
                  sequence([v("--format"), v("svg")]),
                  sequence([
                    v("--section-axis"),
                    v("z"),
                    v("--section-position"),
                    v(" "),
                  ]),
                  sequence([
                    v("--section-axis"),
                    v("z"),
                    v("--section-position"),
                    v("0x10"),
                  ]),
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [plane])),
                      sequence([v("--section-axis")]),
                      sequence([v("x")]),
                    ]).cast(),
                  ),
                ]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(invoke(run, [args]), "status"), v(1)],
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
                    invoke(run, [
                      sequence(
                        spread([
                          v(call(global_value("Array"), "from", [plane])),
                          sequence([v("--output")]),
                          sequence([input_path]),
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
              prop(
                call(global_value("JSON"), "parse", [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_1"), "readFile"),
                      [input_path, v("utf8")],
                    )
                  }),
                ]),
                "contract_id",
              ),
              prop(prop(api_bindings, "dependency_7"), "LAYOUT_CONTRACT"),
            ])
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_4"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
