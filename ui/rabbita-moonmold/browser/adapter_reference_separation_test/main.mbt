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
  string,
  number,
  combine,
  obj,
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
fn request(arg_0 : V, arg_1 : V, arg_2 : V) -> V {
  let value : V = default_value(arg_0, () => layout.val)
  let a : V = default_value(arg_1, () => v("base"))
  let b : V = default_value(arg_2, () => v("raised"))
  let composed : V = invoke(
    prop(prop(api_bindings, "dependency_6"), "composeReferenceLayout"),
    [value],
  )
  return obj([
    ("layout", value),
    ("instance_a", a),
    ("instance_b", b),
    ("expected_layout_sha256", prop(composed, "layout_sha256")),
    ("expected_geometry_sha256", prop(composed, "geometry_sha256")),
  ])
}

///|
let measure : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
fn pair(a : V, b : V) -> V {
  let source : V = v(fn(vertices : V) -> V {
    return obj([
      ("input_format", v("obj")),
      ("units", v("mm")),
      (
        "text",
        combine(
          call(
            call(vertices, "map", [
              v(fn(p : V) -> V {
                return v("v " + string(call(p, "join", [v(" ")])))
              }),
            ]),
            "join",
            [v("\n")],
          ),
          v("\nf 1 2 3\n"),
        ),
      ),
    ])
  })
  return obj([
    ("contract_id", v("moonmold.reference-layout.v1")),
    ("name", v("triangle-pair")),
    (
      "instances",
      sequence([
        obj([("id", v("base")), ("source", invoke(source, [a]))]),
        obj([("id", v("raised")), ("source", invoke(source, [b]))]),
      ]),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = @host.checked(() => {
      make(global_value("URL"), [
        v("../fixtures/reference-separation.layout.json"),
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
    measure.val = v(fn(arg_0 : V, arg_1 : V, arg_2 : V) -> V {
      let value : V = default_value(arg_0, () => layout.val)
      let a : V = default_value(arg_1, () => v("base"))
      let b : V = default_value(arg_2, () => v("raised"))
      return invoke(
        prop(prop(api_bindings, "dependency_7"), "measureReferenceSeparation"),
        [request(value, a, b)],
      )
    })
    near.val = v(fn(a : V, b : V, arg_2 : V) -> V {
      let tolerance : V = default_value(arg_2, () => v(1.0e-9))
      return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(call(global_value("Math"), "abs", [v(number(a) - number(b))])) <=
          number(tolerance),
        ),
        v(string(a) + " != " + string(b)),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "nearest witnesses use triangle interiors, preserve exact source, and reproduce after save/reopen",
        ),
        v(fn() -> V {
          let original : V = call(global_value("JSON"), "stringify", [
            layout.val,
          ])
          let result_value : V = invoke(measure.val, [])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "distance_mm"),
            v(5),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "witness_a"), "coordinates_mm"),
              sequence([v(10), v(10), v(0)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "witness_b"), "coordinates_mm"),
              sequence([v(10), v(10), v(5)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "witness_a"), "source_units"),
            v("cm"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "triangle_pair_count"),
            v(1),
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
              invoke(measure.val, [
                call(global_value("JSON"), "parse", [
                  prop(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_6"),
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
              result_value,
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(global_value("JSON"), "stringify", [layout.val]),
            original,
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [invoke(measure.val, []), result_value],
          )
          |> ignore
          let swapped : V = invoke(measure.val, [
            layout.val,
            v("raised"),
            v("base"),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(swapped, "distance_mm"),
            v(5),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(swapped, "delta_b_minus_a_mm"),
              sequence([v(0), v(0), v(-5.0)]),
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
          "an edge crossing the interior of another triangle gives zero without coincident source vertices",
        ),
        v(fn() -> V {
          let result_value : V = invoke(measure.val, [
            layout.val,
            v("base"),
            v("crossing"),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "distance_mm"),
            v(0),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "witness_a"), "coordinates_mm"),
              sequence([v(12), v(12), v(0)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "witness_b"), "coordinates_mm"),
              sequence([v(12), v(12), v(0)]),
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
          "coplanar overlapping, separated, vertex touching and edge touching triangles",
        ),
        v(fn() -> V {
          let a : V = sequence([
            sequence([v(0), v(0), v(0)]),
            sequence([v(4), v(0), v(0)]),
            sequence([v(0), v(4), v(0)]),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(measure.val, [
                pair(
                  a,
                  sequence([
                    sequence([v(1), v(1), v(0)]),
                    sequence([v(2), v(1), v(0)]),
                    sequence([v(1), v(2), v(0)]),
                  ]),
                ),
              ]),
              "distance_mm",
            ),
            v(0),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(measure.val, [
                pair(
                  a,
                  sequence([
                    sequence([v(5), v(0), v(0)]),
                    sequence([v(6), v(0), v(0)]),
                    sequence([v(5), v(1), v(0)]),
                  ]),
                ),
              ]),
              "distance_mm",
            ),
            v(1),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(measure.val, [
                pair(
                  a,
                  sequence([
                    sequence([v(4), v(0), v(0)]),
                    sequence([v(5), v(0), v(0)]),
                    sequence([v(4), v(1), v(0)]),
                  ]),
                ),
              ]),
              "distance_mm",
            ),
            v(0),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(measure.val, [
                pair(
                  a,
                  sequence([
                    sequence([v(0), v(0), v(0)]),
                    sequence([v(4), v(0), v(0)]),
                    sequence([v(2), v(-1.0), v(0)]),
                  ]),
                ),
              ]),
              "distance_mm",
            ),
            v(0),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v("skew closest edges and existing degenerate-input rejection"),
        v(fn() -> V {
          let a : V = sequence([
            sequence([v(-2.0), v(0), v(0)]),
            sequence([v(2), v(0), v(0)]),
            sequence([v(0), v(-2.0), v(0)]),
          ])
          let b : V = sequence([
            sequence([v(0), v(-1.0), v(3)]),
            sequence([v(0), v(1), v(3)]),
            sequence([v(0), v(0), v(5)]),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(measure.val, [pair(a, b)]), "distance_mm"),
            v(3),
          ])
          |> ignore
          let degenerate : V = pair(
            sequence([
              sequence([v(-2.0), v(0), v(0)]),
              sequence([v(2), v(0), v(0)]),
              sequence([v(0), v(0), v(0)]),
            ]),
            sequence([
              sequence([v(0), v(-2.0), v(3)]),
              sequence([v(0), v(2), v(3)]),
              sequence([v(0), v(0), v(3)]),
            ]),
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V { return invoke(measure.val, [degenerate]) }),
            make(global_value("RegExp"), [v("degenerate face"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(measure.val, [
                pair(
                  sequence([
                    sequence([v(1), v(2), v(3)]),
                    sequence([v(1), v(2), v(3)]),
                    sequence([v(1), v(2), v(3)]),
                  ]),
                  sequence([
                    sequence([v(1), v(2), v(7)]),
                    sequence([v(1), v(2), v(7)]),
                    sequence([v(1), v(2), v(7)]),
                  ]),
                ),
              ])
            }),
            make(global_value("RegExp"), [v("degenerate face"), v("")]),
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
          "mixed units, common rigid motion, uniform scaling and a tiny positive gap",
        ),
        v(fn() -> V {
          let value : V = invoke(global_value("structuredClone"), [layout.val])
          put(
            value,
            "instances",
            call(prop(value, "instances"), "slice", [v(0), v(2)]),
          )
          |> ignore
          put(
            prop(lookup(prop(value, "instances"), v(1)), "source"),
            "text",
            v("v 10 10 5\nv 20 10 5\nv 10 20 5\nf 1 2 3\n"),
          )
          |> ignore
          for item in entries(prop(value, "instances")) {
            put(
              item,
              "transform",
              obj([
                ("scale", v(2)),
                ("rotation_deg", sequence([v(20), v(-33.0), v(61)])),
                (
                  "translation_mm",
                  sequence([v(1000000), v(-2000000.0), v(3000000)]),
                ),
              ]),
            )
            |> ignore
          }
          invoke(near.val, [
            prop(invoke(measure.val, [value]), "distance_mm"),
            v(10),
            v(1.0e-8),
          ])
          |> ignore
          let tiny : V = invoke(global_value("structuredClone"), [layout.val])
          put(
            prop(
              prop(lookup(prop(tiny, "instances"), v(1)), "transform"),
              "translation_mm",
            ),
            string(v(2)),
            v(1.0e-10),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(measure.val, [tiny]), "distance_mm"),
            v(1.0e-10),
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
          "valid source triangles collapsed by placement precision retain the composer rejection",
        ),
        v(fn() -> V {
          let value : V = pair(
            sequence([
              sequence([v(0), v(0), v(0)]),
              sequence([v(0.01), v(0), v(0)]),
              sequence([v(0), v(0.01), v(0)]),
            ]),
            sequence([
              sequence([v(0), v(0), v(1)]),
              sequence([v(1), v(0), v(1)]),
              sequence([v(0), v(1), v(1)]),
            ]),
          )
          put(
            lookup(prop(value, "instances"), v(0)),
            "transform",
            obj([
              ("scale", v(0.000001)),
              (
                "translation_mm",
                sequence([v(1000000000.0), v(1000000000.0), v(0)]),
              ),
            ]),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V { return invoke(measure.val, [value]) }),
            obj([
              ("code", v("invalid-reference-layout")),
              (
                "message",
                make(global_value("RegExp"), [
                  v(
                    "Transform collapses a triangle at this coordinate precision",
                  ),
                  v(""),
                ]),
              ),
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
          "unreferenced vertices do not win; source-only edits stale the earlier selection",
        ),
        v(fn() -> V {
          let value : V = invoke(global_value("structuredClone"), [layout.val])
          put(
            prop(lookup(prop(value, "instances"), v(0)), "source"),
            "text",
            combine(
              prop(
                prop(lookup(prop(value, "instances"), v(0)), "source"),
                "text",
              ),
              v("v 10 10 5\n"),
            ),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(measure.val, [value]), "distance_mm"),
            v(5),
          ])
          |> ignore
          let stale : V = request(undef(), undef(), undef())
          put(
            stale,
            "layout",
            invoke(global_value("structuredClone"), [layout.val]),
          )
          |> ignore
          put(
            prop(
              lookup(prop(prop(stale, "layout"), "instances"), v(0)),
              "source",
            ),
            "text",
            combine(
              prop(
                prop(
                  lookup(prop(prop(stale, "layout"), "instances"), v(0)),
                  "source",
                ),
                "text",
              ),
              v("# changed source\n"),
            ),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "measureReferenceSeparation",
                ),
                [stale],
              )
            }),
            make(global_value("RegExp"), [v("Stale"), v("")]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(invoke(measure.val, [value]), "layout_sha256"),
              prop(invoke(measure.val, []), "layout_sha256"),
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
          "contained closed tetrahedra have a positive surface distance, not a solid nonoverlap verdict",
        ),
        v(fn() -> V {
          let source : V = obj([
            ("input_format", v("obj")),
            ("units", v("mm")),
            (
              "text",
              v(
                "v 0 0 0\nv 10 0 0\nv 0 10 0\nv 0 0 10\nf 1 3 2\nf 1 2 4\nf 2 3 4\nf 3 1 4\n",
              ),
            ),
          ])
          let value : V = obj([
            ("contract_id", prop(layout.val, "contract_id")),
            ("name", v("nested")),
            (
              "instances",
              sequence([
                obj([("id", v("base")), ("source", source)]),
                obj([
                  ("id", v("raised")),
                  ("source", source),
                  (
                    "transform",
                    obj([
                      ("scale", v(0.1)),
                      ("translation_mm", sequence([v(2), v(2), v(2)])),
                    ]),
                  ),
                ]),
              ]),
            ),
          ])
          invoke(near.val, [
            prop(invoke(measure.val, [value]), "distance_mm"),
            call(global_value("Math"), "sqrt", [v(3)]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            lookup(prop(invoke(measure.val, [value]), "limitations"), v(0)),
            make(global_value("RegExp"), [
              v(
                "positive surface separation despite overlapping solid interiors",
              ),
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
          "STL, binary PLY and GLB imports use the existing placement and loss pipeline",
        ),
        v(fn() -> V {
          promise(() => {
            for
              element_5788 in entries(
                sequence([
                  sequence([v("reference-tetrahedron-binary.stl"), v("stl")]),
                  sequence([v("reference-tetrahedron-be.ply"), v("ply")]),
                ]),
              ) {
              let group_5788 : V = element_5788
              let filename : V = opt(group_5788, "0")
              let format : V = opt(group_5788, "1")
              let source : V = obj([
                ("input_format", format),
                ("units", v("mm")),
                (
                  "data_base64",
                  call(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "readFile"),
                        [
                          make(global_value("URL"), [
                            combine(v("../fixtures/"), filename),
                            prop(prop(api_bindings, "meta"), "url"),
                          ]),
                        ],
                      )
                    }),
                    "toString",
                    [v("base64")],
                  ),
                ),
              ])
              let value : V = obj([
                ("contract_id", prop(layout.val, "contract_id")),
                ("name", v("imported")),
                (
                  "instances",
                  sequence([
                    obj([("id", v("base")), ("source", source)]),
                    obj([
                      ("id", v("raised")),
                      ("source", source),
                      (
                        "transform",
                        obj([("translation_mm", sequence([v(0), v(0), v(10)]))]),
                      ),
                    ]),
                  ]),
                ),
              ])
              let result_value : V = @host.checked(() => {
                invoke(measure.val, [value])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "ok",
                  [v(number(prop(result_value, "distance_mm")) > 0.0)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(prop(result_value, "witness_a"), "source_format"),
                    format,
                  ],
                )
              })
              |> ignore
            }
            let data_base64 : V = @host.checked(() => {
              call(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
                    "exportReferenceLayoutGlb",
                  ),
                  [layout.val],
                ),
                "toString",
                [v("base64")],
              )
            })
            let value : V = obj([
              ("contract_id", prop(layout.val, "contract_id")),
              ("name", v("glb-gap")),
              (
                "instances",
                sequence([
                  obj([
                    ("id", v("base")),
                    (
                      "source",
                      obj([
                        ("input_format", v("glb")),
                        ("units", v("m")),
                        ("data_base64", data_base64),
                        ("node_ids", sequence([v(0)])),
                      ]),
                    ),
                  ]),
                  obj([
                    ("id", v("raised")),
                    (
                      "source",
                      obj([
                        ("input_format", v("glb")),
                        ("units", v("m")),
                        ("data_base64", data_base64),
                        ("node_ids", sequence([v(1)])),
                      ]),
                    ),
                  ]),
                ]),
              ),
            ])
            let result_value : V = @host.checked(() => {
              invoke(measure.val, [value])
            })
            @host.checked(() => {
              invoke(near.val, [
                prop(result_value, "distance_mm"),
                v(5),
                v(0.000001),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(result_value, "witness_a"), "source_format"),
                  v("glb"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                prop(
                  prop(prop(result_value, "witness_a"), "glb_nodes"),
                  "length",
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
          "strict selection and immutable identity boundary; deterministic earliest equal triangle",
        ),
        v(fn() -> V {
          for
            change in entries(
              sequence([
                obj([("instance_a", v("missing"))]),
                obj([("instance_b", v("base"))]),
                obj([("unexpected", v(true))]),
                obj([
                  ("expected_geometry_sha256", call(v("0"), "repeat", [v(64)])),
                ]),
                obj([("expected_layout_sha256", absent)]),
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
                      "measureReferenceSeparation",
                    ),
                    [
                      merge([
                        obj([]),
                        request(undef(), undef(), undef()),
                        obj([]),
                        change,
                        obj([]),
                      ]),
                    ],
                  )
                }),
                obj([("code", v("invalid-reference-separation"))]),
              ],
            )
            |> ignore
          }
          let duplicate : V = invoke(global_value("structuredClone"), [
            layout.val,
          ])
          put(
            prop(lookup(prop(duplicate, "instances"), v(0)), "source"),
            "text",
            combine(
              prop(
                prop(lookup(prop(duplicate, "instances"), v(0)), "source"),
                "text",
              ),
              v("f 1 2 3\n"),
            ),
          )
          |> ignore
          let result_value : V = invoke(measure.val, [duplicate])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "witness_a"), "triangle_index"),
            v(0),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "triangle_pairs_examined"),
            v(2),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v("pair budget rejects before unbounded cross-product enumeration"),
        v(fn() -> V {
          let value : V = invoke(global_value("structuredClone"), [layout.val])
          put(
            value,
            "instances",
            call(prop(value, "instances"), "slice", [v(0), v(2)]),
          )
          |> ignore
          for part in entries(prop(value, "instances")) {
            put(
              prop(part, "source"),
              "text",
              combine(
                prop(prop(part, "source"), "text"),
                call(v("f 1 2 3\n"), "repeat", [v(500)]),
              ),
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(api_bindings, "dependency_7"),
              "SEPARATION_MAX_TRIANGLE_PAIRS",
            ),
            v(250000),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V { return invoke(measure.val, [value]) }),
            make(global_value("RegExp"), [v("requested 251001"), v("")]),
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
          "real CLI saves a source-bound observation, refuses overwrite, and rejects invalid flags and UTF-8",
        ),
        v(fn() -> V {
          promise(() => {
            let directory : V = wait(() => {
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
                    v("moonmold-separation-"),
                  ],
                ),
              ])
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-separation.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let base : V = sequence([
              cli,
              v("--input"),
              prop(fixture.val, "pathname"),
              v("--a-instance"),
              v("base"),
              v("--b-instance"),
              v("raised"),
            ])
            let output : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [directory, v("separation.json")],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_5"), "spawnSync"),
                      [
                        prop(global_value("process"), "execPath"),
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [base])),
                            sequence([v("--output")]),
                            sequence([output]),
                          ]).cast(),
                        ),
                        obj([("encoding", v("utf8"))]),
                      ],
                    ),
                    "status",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                call(global_value("JSON"), "parse", [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [output, v("utf8")],
                    )
                  }),
                ]),
                invoke(measure.val, []),
              ],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_5"), "spawnSync"),
                      [
                        prop(global_value("process"), "execPath"),
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [base])),
                            sequence([v("--output")]),
                            sequence([output]),
                          ]).cast(),
                        ),
                      ],
                    ),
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
                "notEqual",
                [
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_5"), "spawnSync"),
                      [
                        prop(global_value("process"), "execPath"),
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [base])),
                            sequence([v("--a-instance")]),
                            sequence([v("base")]),
                          ]).cast(),
                        ),
                      ],
                    ),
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
                "notEqual",
                [
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_5"), "spawnSync"),
                      [
                        prop(global_value("process"), "execPath"),
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [base])),
                            sequence([v("--expect-layout-sha256")]),
                            sequence([call(v("0"), "repeat", [v(64)])]),
                          ]).cast(),
                        ),
                      ],
                    ),
                    "status",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            let invalid : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [directory, v("invalid.json")],
              )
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
                "notEqual",
                [
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_5"), "spawnSync"),
                      [
                        prop(global_value("process"), "execPath"),
                        sequence([
                          cli,
                          v("--input"),
                          invalid,
                          v("--a-instance"),
                          v("base"),
                          v("--b-instance"),
                          v("raised"),
                        ]),
                      ],
                    ),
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
          "real loopback operator endpoint serves the journey and rejects stale selection",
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
                    v("moonmold-separation-http-"),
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
            let page : V = {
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
                  page,
                  make(global_value("RegExp"), [
                    v("Find the nearest gap"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let post : V = v(fn(input : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/separation")),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("content-type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [input])),
                ]),
              ])
            })
            let good : V = wait(() => {
              invoke(post, [request(undef(), undef(), undef())])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(good, "status"), v(200)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(good, "json", [])), invoke(measure.val, [])],
            )
            |> ignore
            let stale : V = wait(() => {
              invoke(post, [
                merge([
                  obj([]),
                  request(undef(), undef(), undef()),
                  obj([
                    (
                      "expected_geometry_sha256",
                      call(v("0"), "repeat", [v(64)]),
                    ),
                  ]),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(stale, "status"), v(400)],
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
