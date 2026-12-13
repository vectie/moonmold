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
  coalesce,
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let root : Ref[V] = Ref(undef())

///|
let seed : Ref[V] = Ref(undef())

///|
let request : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
fn assert_retained(before : V, result_value : V, ids : V, axis : V) -> V {
  let index : V = call(sequence([v("x"), v("y"), v("z")]), "indexOf", [axis])
  let moving : V = make(global_value("Set"), [
    call(ids, "slice", [v(1), v(-1.0)]),
  ])
  call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
    call(prop(prop(result_value, "layout"), "instances"), "map", [
      v(fn(item : V) -> V { return prop(item, "id") }),
    ]),
    call(prop(prop(before, "layout"), "instances"), "map", [
      v(fn(item : V) -> V { return prop(item, "id") }),
    ]),
  ])
  |> ignore
  for i = v(0)
      truthy(v(number(i) < scalar(prop(before, "parts"), "length")))
      i = v(number(i) + 1.0) {
    let old : V = lookup(prop(prop(before, "layout"), "instances"), i)
    let next : V = lookup(prop(prop(result_value, "layout"), "instances"), i)
    call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
      prop(next, "source"),
      prop(old, "source"),
    ])
    |> ignore
    call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
      prop(lookup(prop(result_value, "parts"), i), "source_sha256"),
      prop(lookup(prop(before, "parts"), i), "source_sha256"),
    ])
    |> ignore
    if truthy(v(!truthy(call(moving, "has", [prop(old, "id")])))) {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        next, old,
      ])
      |> ignore
    } else {
      let restored : V = invoke(global_value("structuredClone"), [next])
      put(
        prop(prop(restored, "transform"), "translation_mm"),
        string(index),
        lookup(prop(prop(old, "transform"), "translation_mm"), index),
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        restored, old,
      ])
      |> ignore
    }
    let delta : V = v(
      number(lookup(prop(prop(next, "transform"), "translation_mm"), index)) -
      number(lookup(prop(prop(old, "transform"), "translation_mm"), index)),
    )
    for j = v(0)
        truthy(
         v(
           number(j) <
           scalar(
             prop(lookup(prop(before, "parts"), i), "vertex_range"),
             "count",
           ),
         ),
       )
        j = v(number(j) + 1.0) {
      let vertex : V = combine(
        prop(prop(lookup(prop(before, "parts"), i), "vertex_range"), "start"),
        j,
      )
      for a = v(0); truthy(v(number(a) < 3.0)); a = v(number(a) + 1.0) {
        invoke(near.val, [
          lookup(lookup(prop(result_value, "vertices"), vertex), a),
          combine(
            lookup(lookup(prop(before, "vertices"), vertex), a),
            if truthy(v(same(a, index))) {
              delta
            } else {
              v(0)
            },
          ),
        ])
        |> ignore
      }
    }
  }
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    root.val = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "fileURLToPath"), [
        make(global_value("URL"), [
          v("../"),
          prop(prop(api_bindings, "meta"), "url"),
        ]),
      ])
    })
    seed.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/reference-distribution.layout.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    request.val = v(fn() -> V {
      return obj([
        ("layout", invoke(global_value("structuredClone"), [seed.val])),
        (
          "instance_ids",
          sequence([v("left"), v("wide"), v("tall"), v("right")]),
        ),
        ("axis", v("x")),
      ])
    })
    near.val = v(fn(a : V, b : V) -> V {
      return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(call(global_value("Math"), "abs", [v(number(a) - number(b))])) <
          1.0e-7,
        ),
        v(string(a) + " != " + string(b)),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "unequal mixed-unit panels get literal equal 20 mm projected gaps with fixed endpoints and source lineage",
        ),
        v(fn() -> V {
          let input : V = invoke(request.val, [])
          let snapshot : V = invoke(global_value("structuredClone"), [input])
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [prop(input, "layout")],
          )
          let result_value : V = invoke(
            prop(
              prop(api_bindings, "dependency_7"),
              "distributeReferenceLayout",
            ),
            [input],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input, snapshot],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(result_value, "parts"), "map", [
                v(fn(part : V) -> V {
                  return lookup(prop(prop(part, "bounds"), "min"), v(0))
                }),
              ]),
              sequence([v(0), v(30), v(70), v(120), v(45)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(result_value, "parts"), "map", [
                v(fn(part : V) -> V {
                  return lookup(prop(prop(part, "bounds"), "max"), v(0))
                }),
              ]),
              sequence([v(10), v(50), v(100), v(130), v(50)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "distribution"), "target_gap_mm"),
            v(20),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(prop(result_value, "distribution"), "gaps"), "map", [
                v(fn(gap : V) -> V { return prop(gap, "actual_gap_mm") }),
              ]),
              sequence([v(20), v(20), v(20)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(
                prop(prop(result_value, "distribution"), "instances"),
                "map",
                [
                  v(fn(item : V) -> V {
                    return prop(item, "translation_delta_mm")
                  }),
                ],
              ),
              sequence([v(0), v(-57.0), v(58), v(0)]),
            ],
          )
          |> ignore
          assert_retained(
            before,
            result_value,
            prop(input, "instance_ids"),
            prop(input, "axis"),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "distribution"), "parent_layout_sha256"),
            prop(before, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "distribution"), "parent_geometry_sha256"),
            prop(before, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "distribution"), "layout_sha256"),
            prop(result_value, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "distribution"), "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "distribution"), "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(result_value, "distribution"), "semantics"),
            make(global_value("RegExp"), [
              v("Unchosen placements stay fixed"),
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
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "explicit selection order controls the arrangement without changing layout order or unchosen references",
        ),
        v(fn() -> V {
          let input : V = invoke(request.val, [])
          put(
            input,
            "instance_ids",
            sequence([v("left"), v("tall"), v("wide"), v("right")]),
          )
          |> ignore
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [prop(input, "layout")],
          )
          let result_value : V = invoke(
            prop(
              prop(api_bindings, "dependency_7"),
              "distributeReferenceLayout",
            ),
            [input],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(result_value, "parts"), "map", [
                v(fn(part : V) -> V {
                  return lookup(prop(prop(part, "bounds"), "min"), v(0))
                }),
              ]),
              sequence([v(0), v(80), v(30), v(120), v(45)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "distribution"), "instance_ids"),
              prop(input, "instance_ids"),
            ],
          )
          |> ignore
          assert_retained(
            before,
            result_value,
            prop(input, "instance_ids"),
            prop(input, "axis"),
          )
          |> ignore
          let subset : V = invoke(
            prop(
              prop(api_bindings, "dependency_7"),
              "distributeReferenceLayout",
            ),
            [
              merge([
                obj([]),
                invoke(request.val, []),
                obj([
                  ("instance_ids", sequence([v("left"), v("wide"), v("right")])),
                ]),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(
              prop(prop(lookup(prop(subset, "parts"), v(1)), "bounds"), "min"),
              v(0),
            ),
            v(55),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(subset, "parts"), v(2)),
              lookup(prop(before, "parts"), v(2)),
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
        v(
          "placed bounds honor rotated, scaled and grounded originals on each world axis",
        ),
        v(fn() -> V {
          for
            element_4167 in entries(
              call(sequence([v("x"), v("y"), v("z")]), "entries", []),
            ) {
            let group_4167 : V = element_4167
            let axis_index : V = opt(group_4167, "0")
            let axis : V = opt(group_4167, "1")
            let input : V = invoke(request.val, [])
            put(input, "axis", axis) |> ignore
            for
              element_4280 in entries(
                call(prop(prop(input, "layout"), "instances"), "entries", []),
              ) {
              let group_4280 : V = element_4280
              let index : V = opt(group_4280, "0")
              let item : V = opt(group_4280, "1")
              put(
                item,
                "transform",
                obj([
                  ("scale", combine(v(0.6), v(number(index) * 0.2))),
                  ("rotation_deg", sequence([v(25), v(-30.0), v(40)])),
                  ("center_and_ground", v(true)),
                  ("translation_mm", sequence([v(15), v(25), v(35)])),
                ]),
              )
              |> ignore
            }
            put(
              prop(
                prop(
                  lookup(prop(prop(input, "layout"), "instances"), v(0)),
                  "transform",
                ),
                "translation_mm",
              ),
              string(axis_index),
              v(-200.0),
            )
            |> ignore
            put(
              prop(
                prop(
                  lookup(prop(prop(input, "layout"), "instances"), v(3)),
                  "transform",
                ),
                "translation_mm",
              ),
              string(axis_index),
              v(300),
            )
            |> ignore
            let before : V = invoke(
              prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
              [prop(input, "layout")],
            )
            let result_value : V = invoke(
              prop(
                prop(api_bindings, "dependency_7"),
                "distributeReferenceLayout",
              ),
              [input],
            )
            let expected : V = v(
              (
                number(
                  lookup(
                    prop(
                      prop(lookup(prop(before, "parts"), v(3)), "bounds"),
                      "min",
                    ),
                    axis_index,
                  ),
                ) -
                number(
                  lookup(
                    prop(
                      prop(lookup(prop(before, "parts"), v(0)), "bounds"),
                      "max",
                    ),
                    axis_index,
                  ),
                ) -
                number(
                  lookup(
                    prop(
                      prop(lookup(prop(before, "parts"), v(1)), "bounds"),
                      "size",
                    ),
                    axis_index,
                  ),
                ) -
                number(
                  lookup(
                    prop(
                      prop(lookup(prop(before, "parts"), v(2)), "bounds"),
                      "size",
                    ),
                    axis_index,
                  ),
                )
              ) /
              3.0,
            )
            invoke(near.val, [
              prop(prop(result_value, "distribution"), "target_gap_mm"),
              expected,
            ])
            |> ignore
            for gap in entries(prop(prop(result_value, "distribution"), "gaps")) {
              invoke(near.val, [prop(gap, "actual_gap_mm"), expected]) |> ignore
              invoke(near.val, [prop(gap, "residual_mm"), v(0)]) |> ignore
            }
            assert_retained(
              before,
              result_value,
              prop(input, "instance_ids"),
              axis,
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
          "selected OBJ parts and binary PLY original bytes survive distribution and independent later editing",
        ),
        v(fn() -> V {
          promise(() => {
            let input : V = @host.checked(() => invoke(request.val, []))
            @host.checked(() => {
              put(
                lookup(prop(prop(input, "layout"), "instances"), v(1)),
                "source",
                obj([
                  ("input_format", v("obj")),
                  ("units", v("mm")),
                  (
                    "text",
                    v(
                      "o panel\nv 0 0 0\nv 20 0 0\nv 0 10 0\nf 1 2 3\no omit\nv 500 0 0\nv 501 0 0\nv 500 1 0\nf 4 5 6\n",
                    ),
                  ),
                  ("part_ids", sequence([v("object-1")])),
                ]),
              )
            })
            |> ignore
            put(
              lookup(prop(prop(input, "layout"), "instances"), v(2)),
              "source",
              obj([
                ("input_format", v("ply")),
                ("units", v("mm")),
                (
                  "data_base64",
                  call(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_1"), "readFile"),
                        [
                          make(global_value("URL"), [
                            v("../fixtures/reference-tetrahedron-be.ply"),
                            prop(prop(api_bindings, "meta"), "url"),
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
            let before : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [prop(input, "layout")],
              )
            })
            let result_value : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "distributeReferenceLayout",
                ),
                [input],
              )
            })
            @host.checked(() => {
              assert_retained(
                before,
                result_value,
                prop(input, "instance_ids"),
                prop(input, "axis"),
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(
                    prop(
                      lookup(
                        prop(prop(result_value, "layout"), "instances"),
                        v(1),
                      ),
                      "source",
                    ),
                    "part_ids",
                  ),
                  sequence([v("object-1")]),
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
                    "triangle_source_faces",
                  ),
                  prop(
                    lookup(prop(before, "parts"), v(1)),
                    "triangle_source_faces",
                  ),
                ],
              )
            })
            |> ignore
            let saved : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [
                prop(prop(result_value, "exports"), "layout"),
              ])
            })
            let reopened : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [saved],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(reopened, "layout_sha256"),
                  prop(result_value, "layout_sha256"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(reopened, "geometry_sha256"),
                  prop(result_value, "geometry_sha256"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [prop(reopened, "exports"), prop(result_value, "exports")],
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                prop(
                  prop(lookup(prop(saved, "instances"), v(1)), "transform"),
                  "translation_mm",
                ),
                string(v(0)),
                combine(
                  lookup(
                    prop(
                      prop(lookup(prop(saved, "instances"), v(1)), "transform"),
                      "translation_mm",
                    ),
                    v(0),
                  ),
                  v(7),
                ),
              )
            })
            |> ignore
            let edited : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [saved],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  lookup(prop(edited, "parts"), v(2)),
                  lookup(prop(result_value, "parts"), v(2)),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              invoke(near.val, [
                lookup(
                  prop(
                    prop(lookup(prop(edited, "parts"), v(1)), "bounds"),
                    "min",
                  ),
                  v(0),
                ),
                combine(
                  lookup(
                    prop(
                      prop(lookup(prop(result_value, "parts"), v(1)), "bounds"),
                      "min",
                    ),
                    v(0),
                  ),
                  v(7),
                ),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [
                  prop(edited, "layout_sha256"),
                  prop(prop(result_value, "distribution"), "layout_sha256"),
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
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "zero-gap packing is allowed; insufficient endpoint span rejects the whole edit without mutation",
        ),
        v(fn() -> V {
          let input : V = invoke(request.val, [])
          put(
            prop(
              prop(
                lookup(prop(prop(input, "layout"), "instances"), v(3)),
                "transform",
              ),
              "translation_mm",
            ),
            string(v(0)),
            v(60),
          )
          |> ignore
          let result_value : V = invoke(
            prop(
              prop(api_bindings, "dependency_7"),
              "distributeReferenceLayout",
            ),
            [input],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "distribution"), "target_gap_mm"),
            v(0),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(prop(result_value, "distribution"), "gaps"), "map", [
                v(fn(gap : V) -> V { return prop(gap, "actual_gap_mm") }),
              ]),
              sequence([v(0), v(0), v(0)]),
            ],
          )
          |> ignore
          put(
            prop(
              prop(
                lookup(prop(prop(input, "layout"), "instances"), v(3)),
                "transform",
              ),
              "translation_mm",
            ),
            string(v(0)),
            v(59),
          )
          |> ignore
          let snapshot : V = invoke(global_value("structuredClone"), [input])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "distributeReferenceLayout",
                ),
                [input],
              )
            }),
            make(global_value("RegExp"), [v("insufficient space"), v("")]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input, snapshot],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "distributeReferenceLayout",
                ),
                [
                  merge([
                    obj([]),
                    invoke(request.val, []),
                    obj([
                      (
                        "instance_ids",
                        sequence([v("right"), v("wide"), v("left")]),
                      ),
                    ]),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("insufficient space"), v("")]),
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
          "bound spacing includes retained orphan vertices and reports gaps rather than surface clearance",
        ),
        v(fn() -> V {
          let input : V = invoke(request.val, [])
          put(
            lookup(prop(prop(input, "layout"), "instances"), v(1)),
            "source",
            obj([
              ("input_format", v("obj")),
              ("units", v("mm")),
              ("text", v("v 0 0 0\nv 5 0 0\nv 0 1 0\nv 20 50 50\nf 1 2 3\n")),
            ]),
          )
          |> ignore
          let result_value : V = invoke(
            prop(
              prop(api_bindings, "dependency_7"),
              "distributeReferenceLayout",
            ),
            [input],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "distribution"), "interior_total_width_mm"),
            v(50),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "distribution"), "target_gap_mm"),
            v(20),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(
              prop(
                prop(lookup(prop(result_value, "parts"), v(1)), "bounds"),
                "max",
              ),
              v(0),
            ),
            v(50),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            call(prop(prop(result_value, "distribution"), "limits"), "join", [
              v(" "),
            ]),
            make(global_value("RegExp"), [v("not surface distances"), v("")]),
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
          "same source and requested order reproduce byte-identical output; repeating the applied fixture is a no-op",
        ),
        v(fn() -> V {
          let result_value : V = invoke(
            prop(
              prop(api_bindings, "dependency_7"),
              "distributeReferenceLayout",
            ),
            [invoke(request.val, [])],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "distributeReferenceLayout",
                ),
                [invoke(request.val, [])],
              ),
              result_value,
            ],
          )
          |> ignore
          let repeated : V = invoke(
            prop(
              prop(api_bindings, "dependency_7"),
              "distributeReferenceLayout",
            ),
            [
              merge([
                obj([]),
                invoke(request.val, []),
                obj([("layout", prop(result_value, "layout"))]),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(repeated, "layout_sha256"),
            prop(result_value, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(repeated, "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(prop(repeated, "distribution"), "instances"), "map", [
                v(fn(item : V) -> V {
                  return prop(item, "translation_delta_mm")
                }),
              ]),
              sequence([v(0), v(0), v(0), v(0)]),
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
          "complete CLI inspection, save, reopen and derived export journey preserves input and refuses overwrite",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
                invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
                  coalesce(
                    prop(
                      prop(global_value("process"), "env"),
                      "MOONMOLD_DISTRIBUTION_TEST_ROOT",
                    ),
                    () => {
                      invoke(
                        prop(prop(api_bindings, "dependency_3"), "tmpdir"),
                        [],
                      )
                    },
                  ),
                  v("moonmold-distribution-"),
                ]),
              ])
            })
            let source : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
                dir,
                v("source.layout.json"),
              ])
            })
            let output : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
                dir,
                v("distributed.layout.json"),
              ])
            })
            let report : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
                dir,
                v("distributed.report.json"),
              ])
            })
            let original : V = @host.checked(() => {
              call(global_value("JSON"), "stringify", [seed.val])
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
                source, original,
              ])
            })
            |> ignore
            let run : V = v(fn(script : V, args : V) -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_2"), "spawnSync"),
                [
                  prop(global_value("process"), "execPath"),
                  sequence(
                    spread([
                      sequence([
                        invoke(
                          prop(prop(api_bindings, "dependency_4"), "join"),
                          [root.val, v("bin"), script],
                        ),
                      ]),
                      v(call(global_value("Array"), "from", [args])),
                    ]).cast(),
                  ),
                  obj([("encoding", v("utf8")), ("cwd", dir)]),
                ],
              )
            })
            let args : V = sequence([
              v("--input"),
              source,
              v("--instances"),
              v("left,wide,tall,right"),
              v("--axis"),
              v("x"),
            ])
            let inspect : V = @host.checked(() => {
              invoke(run, [
                v("moonmold-reference-distribute.mjs"),
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [args])),
                    sequence([v("--format")]),
                    sequence([v("json")]),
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
                [prop(inspect, "status"), v(0), prop(inspect, "stderr")],
              )
            })
            |> ignore
            let inspected : V = call(global_value("JSON"), "parse", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  report,
                  v("utf8"),
                ])
              }),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(inspected, "distribution"), "target_gap_mm"), v(20)],
              )
            })
            |> ignore
            let save : V = @host.checked(() => {
              invoke(run, [
                v("moonmold-reference-distribute.mjs"),
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [args])),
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
                [prop(save, "status"), v(0), prop(save, "stderr")],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              }),
              prop(prop(inspected, "exports"), "layout"),
            ])
            |> ignore
            let reopen : V = @host.checked(() => {
              invoke(run, [
                v("moonmold-reference-layout.mjs"),
                sequence([v("--input"), output, v("--format"), v("json")]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(reopen, "status"), v(0), prop(reopen, "stderr")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    call(global_value("JSON"), "parse", [prop(reopen, "stdout")]),
                    "geometry_sha256",
                  ),
                  prop(inspected, "geometry_sha256"),
                ],
              )
            })
            |> ignore
            for format in entries(sequence([v("obj"), v("stl")])) {
              let exported : V = @host.checked(() => {
                invoke(run, [
                  v("moonmold-reference-distribute.mjs"),
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [args])),
                      sequence([v("--format")]),
                      sequence([format]),
                    ]).cast(),
                  ),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(exported, "status"), v(0), prop(exported, "stderr")],
                )
              })
              |> ignore
              let mesh : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
                    "importReferenceMesh",
                  ),
                  [
                    obj([
                      ("input_format", format),
                      ("text", prop(exported, "stdout")),
                      ("units", v("mm")),
                    ]),
                  ],
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(mesh, "triangle_count"),
                    prop(inspected, "triangle_count"),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(prop(prop(mesh, "bounds"), "min"), "forEach", [
                  v(fn(value : V, i : V) -> V {
                    return invoke(near.val, [
                      value,
                      lookup(prop(prop(inspected, "bounds"), "min"), i),
                    ])
                  }),
                ])
              })
              |> ignore
              @host.checked(() => {
                call(prop(prop(mesh, "bounds"), "max"), "forEach", [
                  v(fn(value : V, i : V) -> V {
                    return invoke(near.val, [
                      value,
                      lookup(prop(prop(inspected, "bounds"), "max"), i),
                    ])
                  }),
                ])
              })
              |> ignore
            }
            let clash : V = @host.checked(() => {
              invoke(run, [
                v("moonmold-reference-distribute.mjs"),
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [args])),
                    sequence([v("--output")]),
                    sequence([output]),
                  ]).cast(),
                ),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [prop(clash, "status"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(clash, "stderr"),
                  make(global_value("RegExp"), [v("EEXIST"), v("")]),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              }),
              prop(prop(inspected, "exports"), "layout"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  source,
                  v("utf8"),
                ])
              }),
              original,
            ])
            |> ignore
            let invalid_output : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "join"), [
                dir,
                v("invalid.layout.json"),
              ])
            })
            let invalid : V = @host.checked(() => {
              invoke(run, [
                v("moonmold-reference-distribute.mjs"),
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [args])),
                    sequence([v("--axis")]),
                    sequence([v("z")]),
                    sequence([v("--output")]),
                    sequence([invalid_output]),
                  ]).cast(),
                ),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [prop(invalid, "status"), v(0)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              v(
                !truthy(
                  call(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_1"), "readdir"),
                        [dir],
                      )
                    }),
                    "includes",
                    [v("invalid.layout.json")],
                  ),
                ),
              ),
            ])
            |> ignore
            @host.checked(() => {
              call(global_value("console"), "log", [
                v("Retained distribution journey:"),
                dir,
              ])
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
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v("request mistakes fail before any input mutation"),
        v(fn() -> V {
          for
            input in entries(
              sequence([
                absent,
                obj([]),
                merge([obj([]), invoke(request.val, []), obj([("extra", v(1))])]),
                merge([
                  obj([]),
                  invoke(request.val, []),
                  obj([("axis", v("X"))]),
                ]),
                merge([
                  obj([]),
                  invoke(request.val, []),
                  obj([("instance_ids", sequence([v("left"), v("right")]))]),
                ]),
                merge([
                  obj([]),
                  invoke(request.val, []),
                  obj([
                    (
                      "instance_ids",
                      sequence([v("left"), v("wide"), v("wide"), v("right")]),
                    ),
                  ]),
                ]),
                merge([
                  obj([]),
                  invoke(request.val, []),
                  obj([
                    (
                      "instance_ids",
                      sequence([v("left"), v("absent"), v("right")]),
                    ),
                  ]),
                ]),
              ]),
            ) {
            let before : V = invoke(global_value("structuredClone"), [input])
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "distributeReferenceLayout",
                    ),
                    [input],
                  )
                }),
              ],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [input, before],
            )
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    obj([])
  })
}
