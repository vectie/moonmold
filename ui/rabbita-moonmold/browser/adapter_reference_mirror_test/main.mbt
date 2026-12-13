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
  absent,
}

///|
let api_bindings : V = obj([])

///|
let fixture : Ref[V] = Ref(undef())

///|
let seed : Ref[V] = Ref(undef())

///|
let request : Ref[V] = Ref(undef())

///|
let vector : Ref[V] = Ref(undef())

///|
let normal : Ref[V] = Ref(undef())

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
    seed.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
          invoke(fixture.val, [v("reference-calibration.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    request.val = v(fn(arg_0 : V, arg_1 : V, arg_2 : V) -> V {
      let layout : V = default_value(arg_0, () => seed.val)
      let axis : V = default_value(arg_1, () => v("x"))
      let position_mm : V = default_value(arg_2, () => v(50))
      return obj([
        ("layout", layout),
        ("instance_ids", sequence([v("panel")])),
        ("plane", obj([("axis", axis), ("position_mm", position_mm)])),
        ("suffix", v("-mirror")),
      ])
    })
    vector.val = v(fn(a : V, b : V) -> V {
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
                1.0e-7,
              ),
              v(string(a) + " != " + string(b)),
            ],
          )
        }),
      ])
    })
    normal.val = v(fn(vertices : V, face : V) -> V {
      let group_836 : V = call(face, "map", [
        v(fn(i : V) -> V { return lookup(vertices, i) }),
      ])
      let a : V = opt(group_836, "0")
      let b : V = opt(group_836, "1")
      let c : V = opt(group_836, "2")
      let u : V = call(b, "map", [
        v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(a, i))) }),
      ])
      let v_value : V = call(c, "map", [
        v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(a, i))) }),
      ])
      return sequence([
        v(
          number(lookup(u, v(1))) * number(lookup(v_value, v(2))) -
          number(lookup(u, v(2))) * number(lookup(v_value, v(1))),
        ),
        v(
          number(lookup(u, v(2))) * number(lookup(v_value, v(0))) -
          number(lookup(u, v(0))) * number(lookup(v_value, v(2))),
        ),
        v(
          number(lookup(u, v(0))) * number(lookup(v_value, v(1))) -
          number(lookup(u, v(1))) * number(lookup(v_value, v(0))),
        ),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
        v(
          "R430 creates a mirrored selected cm panel after complete placement, keeping every original",
        ),
        v(fn() -> V {
          let input : V = invoke(request.val, [])
          let saved : V = invoke(global_value("structuredClone"), [input])
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
            [seed.val],
          )
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "mirrorReferenceLayout"),
            [input],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input, saved],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "instance_count"),
            v(3),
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
              prop(prop(before, "layout"), "instances"),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(result_value, "parts"), "slice", [v(0), v(2)]),
              prop(before, "parts"),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(result_value, "vertices"), "slice", [v(0), v(8)]),
              prop(before, "vertices"),
            ],
          )
          |> ignore
          call(
            sequence([
              sequence([v(-30.0), v(-25.0), v(5)]),
              sequence([v(-30.0), v(65), v(5)]),
              sequence([v(30), v(65), v(5)]),
              sequence([v(30), v(-25.0), v(5)]),
            ]),
            "forEach",
            [
              v(fn(p : V, i : V) -> V {
                return invoke(vector.val, [
                  lookup(prop(result_value, "vertices"), combine(v(8), i)),
                  p,
                ])
              }),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(result_value, "triangles"), "slice", [v(-2.0)]),
              sequence([
                sequence([v(8), v(10), v(9)]),
                sequence([v(8), v(11), v(10)]),
              ]),
            ],
          )
          |> ignore
          let mirror : V = prop(result_value, "mirror")
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mirror, "parent_layout_sha256"),
            prop(before, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(mirror, "parts"), v(0)), "source_sha256"),
            prop(lookup(prop(before, "parts"), v(0)), "source_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(mirror, "parts"), v(0)), "derived_source_sha256"),
            prop(lookup(prop(result_value, "parts"), v(2)), "source_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mirror, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(prop(prop(result_value, "layout"), "instances"), v(2)),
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
          let recipe : V = call(global_value("JSON"), "parse", [
            prop(prop(result_value, "exports"), "recipe"),
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(recipe, "layout"), prop(before, "layout")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(
                  lookup(prop(prop(recipe, "layout"), "instances"), v(0)),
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
      invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
        v(
          "R430 all world axes reflect positions and oriented faces, retaining unused vertices",
        ),
        v(fn() -> V {
          let layout : V = obj([
            ("contract_id", v("moonmold.reference-layout.v1")),
            ("name", v("asymmetric-reference")),
            (
              "instances",
              sequence([
                obj([
                  ("id", v("bracket")),
                  (
                    "source",
                    obj([
                      ("input_format", v("obj")),
                      ("units", v("mm")),
                      (
                        "text",
                        v(
                          "v 1 2 3\nv 4 2 3\nv 1 6 3\nv 1 2 8\nv 9 11 13\nf 1 3 2\nf 1 2 4\nf 2 3 4\nf 3 1 4\n",
                        ),
                      ),
                    ]),
                  ),
                  (
                    "transform",
                    obj([
                      ("scale", v(2)),
                      ("rotation_deg", sequence([v(23), v(-31.0), v(47)])),
                      ("center_and_ground", v(true)),
                      ("translation_mm", sequence([v(12), v(-9.0), v(20)])),
                    ]),
                  ),
                ]),
              ]),
            ),
          ])
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
            [layout],
          )
          for
            element_2856 in entries(
              call(sequence([v("x"), v("y"), v("z")]), "map", [
                v(fn(a : V, i : V) -> V { return sequence([a, i]) }),
              ]),
            ) {
            let group_2856 : V = element_2856
            let axis : V = opt(group_2856, "0")
            let coordinate : V = opt(group_2856, "1")
            let result_value : V = invoke(
              prop(prop(api_bindings, "dependency_6"), "mirrorReferenceLayout"),
              [
                merge([
                  obj([]),
                  invoke(request.val, [layout, axis, v(-7.5)]),
                  obj([("instance_ids", sequence([v("bracket")]))]),
                ]),
              ],
            )
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(lookup(prop(result_value, "parts"), v(1)), "vertex_range"),
                "count",
              ),
              v(5),
            ])
            |> ignore
            for i = v(0); truthy(v(number(i) < 5.0)); i = v(number(i) + 1.0) {
              invoke(vector.val, [
                lookup(prop(result_value, "vertices"), combine(v(5), i)),
                call(lookup(prop(before, "vertices"), i), "map", [
                  v(fn(n : V, j : V) -> V {
                    return if truthy(v(same(j, coordinate))) {
                      v(-15.0 - number(n))
                    } else {
                      n
                    }
                  }),
                ]),
              ])
              |> ignore
            }
            for i = v(0); truthy(v(number(i) < 4.0)); i = v(number(i) + 1.0) {
              let source_normal : V = invoke(normal.val, [
                prop(before, "vertices"),
                lookup(prop(before, "triangles"), i),
              ])
              invoke(vector.val, [
                invoke(normal.val, [
                  prop(result_value, "vertices"),
                  lookup(prop(result_value, "triangles"), combine(v(4), i)),
                ]),
                call(source_normal, "map", [
                  v(fn(n : V, j : V) -> V {
                    return if truthy(v(same(j, coordinate))) {
                      v(-number(n))
                    } else {
                      n
                    }
                  }),
                ]),
              ])
              |> ignore
            }
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                lookup(prop(prop(result_value, "layout"), "instances"), v(0)),
                lookup(prop(prop(before, "layout"), "instances"), v(0)),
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
          "R430 binary STL/PLY and selected GLB retain exact originals and mirror their placed geometry",
        ),
        v(fn() -> V {
          promise(() => {
            let sources : V = sequence([
              obj([
                ("input_format", v("stl")),
                ("units", v("in")),
                (
                  "data_base64",
                  call(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_1"), "readFile"),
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
              obj([
                ("input_format", v("glb")),
                ("units", v("m")),
                ("node_ids", sequence([v(2)])),
                (
                  "data_base64",
                  call(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_1"), "readFile"),
                        [invoke(fixture.val, [v("reference-scene.glb")])],
                      )
                    }),
                    "toString",
                    [v("base64")],
                  ),
                ),
              ]),
              prop(
                lookup(
                  prop(
                    call(global_value("JSON"), "parse", [
                      wait(() => {
                        invoke(
                          prop(prop(api_bindings, "dependency_1"), "readFile"),
                          [
                            invoke(fixture.val, [
                              v("reference-binary-ply.layout.json"),
                            ]),
                            v("utf8"),
                          ],
                        )
                      }),
                    ]),
                    "instances",
                  ),
                  v(0),
                ),
                "source",
              ),
            ])
            for source in entries(sources) {
              let layout : V = @host.checked(() => {
                invoke(global_value("structuredClone"), [seed.val])
              })
              @host.checked(() => {
                put(lookup(prop(layout, "instances"), v(0)), "source", source)
              })
              |> ignore
              let before : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "composeReferenceLayout",
                  ),
                  [layout],
                )
              })
              let result_value : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_6"),
                    "mirrorReferenceLayout",
                  ),
                  [invoke(request.val, [layout, v("y"), v(12)])],
                )
              })
              let count : V = prop(
                prop(lookup(prop(before, "parts"), v(0)), "vertex_range"),
                "count",
              )
              let start : V = prop(before, "vertex_count")
              for i = v(0)
                  truthy(v(number(i) < number(count)))
                  i = v(number(i) + 1.0) {
                @host.checked(() => {
                  invoke(vector.val, [
                    lookup(prop(result_value, "vertices"), combine(start, i)),
                    sequence([
                      lookup(lookup(prop(before, "vertices"), i), v(0)),
                      v(
                        24.0 -
                        number(
                          lookup(lookup(prop(before, "vertices"), i), v(1)),
                        ),
                      ),
                      lookup(lookup(prop(before, "vertices"), i), v(2)),
                    ]),
                  ])
                })
                |> ignore
              }
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    call(
                      prop(prop(result_value, "layout"), "instances"),
                      "slice",
                      [v(0), v(2)],
                    ),
                    prop(prop(before, "layout"), "instances"),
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
                      call(global_value("JSON"), "parse", [
                        prop(prop(result_value, "exports"), "recipe"),
                      ]),
                      "layout",
                    ),
                    prop(before, "layout"),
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
                      lookup(prop(result_value, "parts"), v(0)),
                      "source_sha256",
                    ),
                    prop(lookup(prop(before, "parts"), v(0)), "source_sha256"),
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
        invoke(prop(prop(api_bindings, "dependency_5"), "default"), arguments)
      })
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
        v(
          "R430 recipes regenerate deterministically; selected copies are independent editable layout sources",
        ),
        v(fn() -> V {
          let input : V = merge([
            obj([]),
            invoke(request.val, []),
            obj([("instance_ids", sequence([v("stand"), v("panel")]))]),
          ])
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "mirrorReferenceLayout"),
            [input],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "mirror"), "instance_ids"),
              sequence([v("panel"), v("stand")]),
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
                v("panel"),
                v("stand"),
                v("panel-mirror"),
                v("stand-mirror"),
              ]),
            ],
          )
          |> ignore
          let repeated : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "mirrorReferenceLayout"),
            [
              call(global_value("JSON"), "parse", [
                prop(prop(result_value, "exports"), "recipe"),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(repeated, "exports"), "layout"),
            prop(prop(result_value, "exports"), "layout"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(repeated, "exports"), "recipe"),
            prop(prop(result_value, "exports"), "recipe"),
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
          let edited : V = call(global_value("JSON"), "parse", [
            prop(prop(result_value, "exports"), "layout"),
          ])
          put(
            prop(lookup(prop(edited, "instances"), v(2)), "transform"),
            "translation_mm",
            sequence([v(0), v(0), v(10)]),
          )
          |> ignore
          let moved : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
            [edited],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(moved, "parts"), v(0)),
              lookup(prop(result_value, "parts"), v(0)),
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
          invoke(vector.val, [
            lookup(prop(moved, "vertices"), v(8)),
            sequence([
              lookup(lookup(prop(result_value, "vertices"), v(8)), v(0)),
              lookup(lookup(prop(result_value, "vertices"), v(8)), v(1)),
              v(15),
            ]),
          ])
          |> ignore
          let changed : V = call(global_value("JSON"), "parse", [
            prop(prop(result_value, "exports"), "recipe"),
          ])
          put(prop(changed, "plane"), "position_mm", v(60)) |> ignore
          let changed_result : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "mirrorReferenceLayout"),
            [changed],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(changed_result, "geometry_sha256"),
              prop(result_value, "geometry_sha256"),
            ],
          )
          |> ignore
          invoke(vector.val, [
            lookup(prop(changed_result, "vertices"), v(8)),
            sequence([v(-10.0), v(-25.0), v(5)]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
        v(
          "R430 rejects invalid choices, duplicate output IDs, capacity and reflected range without mutating input",
        ),
        v(fn() -> V {
          let invalid : V = sequence([
            absent,
            sequence([]),
            obj([]),
            merge([obj([]), invoke(request.val, []), obj([("extra", v(true))])]),
            merge([
              obj([]),
              invoke(request.val, []),
              obj([("contract_id", v("wrong"))]),
            ]),
          ])
          for
            instance_ids in entries(
              sequence([
                sequence([]),
                sequence([v("missing")]),
                sequence([v("panel"), v("panel")]),
                sequence([v(1)]),
              ]),
            ) {
            call(invalid, "push", [
              merge([
                obj([]),
                invoke(request.val, []),
                obj([("instance_ids", instance_ids)]),
              ]),
            ])
            |> ignore
          }
          for
            plane in entries(
              sequence([
                absent,
                obj([]),
                obj([("axis", v("w")), ("position_mm", v(0))]),
                obj([
                  ("axis", v("x")),
                  ("position_mm", global_value("Infinity")),
                ]),
                obj([("axis", v("x")), ("position_mm", v("0"))]),
                obj([("axis", v("x")), ("position_mm", v(10000000000.0))]),
              ]),
            ) {
            call(invalid, "push", [
              merge([obj([]), invoke(request.val, []), obj([("plane", plane)])]),
            ])
            |> ignore
          }
          for
            suffix in entries(
              sequence([
                v(""),
                absent,
                v("/copy"),
                call(v("a"), "repeat", [v(80)]),
              ]),
            ) {
            call(invalid, "push", [
              merge([
                obj([]),
                invoke(request.val, []),
                obj([("suffix", suffix)]),
              ]),
            ])
            |> ignore
          }
          call(invalid, "push", [
            invoke(request.val, [seed.val, v("x"), v(-1000000000.0)]),
          ])
          |> ignore
          let collision : V = invoke(global_value("structuredClone"), [seed.val])
          put(
            lookup(prop(collision, "instances"), v(1)),
            "id",
            v("panel-mirror"),
          )
          |> ignore
          call(invalid, "push", [invoke(request.val, [collision])]) |> ignore
          let many : V = invoke(global_value("structuredClone"), [seed.val])
          put(
            many,
            "instances",
            call(global_value("Array"), "from", [
              obj([("length", v(16))]),
              v(fn(__value : V, i : V) -> V {
                return merge([
                  obj([]),
                  invoke(global_value("structuredClone"), [
                    lookup(prop(seed.val, "instances"), v(0)),
                  ]),
                  obj([
                    (
                      "id",
                      if truthy(v(same(i, v(0)))) {
                        v("panel")
                      } else {
                        combine(v("copy"), i)
                      },
                    ),
                  ]),
                ])
              }),
            ]),
          )
          |> ignore
          call(invalid, "push", [invoke(request.val, [many])]) |> ignore
          let long : V = invoke(global_value("structuredClone"), [seed.val])
          put(
            lookup(prop(long, "instances"), v(0)),
            "id",
            call(v("a"), "repeat", [v(79)]),
          )
          |> ignore
          call(invalid, "push", [
            merge([
              obj([]),
              invoke(request.val, [long]),
              obj([
                (
                  "instance_ids",
                  sequence([prop(lookup(prop(long, "instances"), v(0)), "id")]),
                ),
              ]),
            ]),
          ])
          |> ignore
          for input in entries(invalid) {
            let saved : V = invoke(global_value("structuredClone"), [input])
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "mirrorReferenceLayout",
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
              [input, saved],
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
          "R430 CLI saves all siblings, reopens recipe/layout and retains every fixture and failed command",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_3"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("moonmold-mirror-cli-"),
                  ],
                ),
              ])
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-mirror.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let argv : V = @host.checked(() => {
              sequence([
                v("--input"),
                prop(
                  invoke(fixture.val, [v("reference-calibration.layout.json")]),
                  "pathname",
                ),
                v("--instances"),
                v("panel"),
                v("--axis"),
                v("x"),
                v("--position-mm"),
                v("50"),
                v("--suffix"),
                v("-mirror"),
              ])
            })
            let mut count : V = v(0)
            fn run(args : V, arg_1 : V) -> V {
              promise(() => {
                let file : V = default_value(arg_1, () => cli)
                let result_value : V = @host.checked(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_2"), "spawnSync"),
                    [
                      prop(global_value("process"), "execPath"),
                      sequence(
                        spread([
                          sequence([file]),
                          v(call(global_value("Array"), "from", [args])),
                        ]).cast(),
                      ),
                      obj([("encoding", v("utf8"))]),
                    ],
                  )
                })
                let id : V = @host.checked(() => {
                  call(
                    invoke(global_value("String"), [
                      {
                        count = combine(count, v(1))
                        count
                      },
                    ]),
                    "padStart",
                    [v(2), v("0")],
                  )
                })
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_1"), "writeFile"),
                    [
                      call(
                        prop(prop(api_bindings, "dependency_4"), "default"),
                        "join",
                        [dir, combine(id, v(".json"))],
                      ),
                      call(global_value("JSON"), "stringify", [
                        obj([
                          (
                            "argv",
                            sequence(
                              spread([
                                sequence([
                                  prop(global_value("process"), "execPath"),
                                ]),
                                sequence([file]),
                                v(call(global_value("Array"), "from", [args])),
                              ]).cast(),
                            ),
                          ),
                          ("status", prop(result_value, "status")),
                          ("stdout", prop(result_value, "stdout")),
                          ("stderr", prop(result_value, "stderr")),
                        ]),
                        absent,
                        v(2),
                      ]),
                      obj([("flag", v("wx"))]),
                    ],
                  )
                })
                |> ignore
                return result_value
              })
            }
            let expected : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_6"),
                  "mirrorReferenceLayout",
                ),
                [invoke(request.val, [])],
              )
            })
            for
              format in entries(
                sequence([
                  v("layout"),
                  v("recipe"),
                  v("json"),
                  v("obj"),
                  v("stl"),
                ]),
              ) {
              let output : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [dir, combine(v("result."), format)],
                )
              })
              let result_value : V = wait(() => {
                run(
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [argv])),
                      sequence([v("--format")]),
                      sequence([format]),
                      sequence([v("--output")]),
                      sequence([output]),
                    ]).cast(),
                  ),
                  undef(),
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
              let bytes : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    bytes,
                    if truthy(v(same(format, v("json")))) {
                      combine(
                        call(global_value("JSON"), "stringify", [
                          expected,
                          absent,
                          v(2),
                        ]),
                        v("\n"),
                      )
                    } else {
                      lookup(prop(expected, "exports"), format)
                    },
                  ],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    wait(() => {
                      run(
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [argv])),
                            sequence([v("--format")]),
                            sequence([format]),
                            sequence([v("--output")]),
                            sequence([output]),
                          ]).cast(),
                        ),
                        undef(),
                      )
                    }),
                    "status",
                  ),
                  v(1),
                ],
              )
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
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => {
                  run(
                    sequence([
                      v("--recipe"),
                      call(
                        prop(prop(api_bindings, "dependency_4"), "default"),
                        "join",
                        [dir, v("result.recipe")],
                      ),
                      v("--format"),
                      v("layout"),
                    ]),
                    undef(),
                  )
                }),
                "stdout",
              ),
              prop(prop(expected, "exports"), "layout"),
            ])
            |> ignore
            let reopen : V = wait(() => {
              run(
                sequence([
                  v("--input"),
                  call(
                    prop(prop(api_bindings, "dependency_4"), "default"),
                    "join",
                    [dir, v("result.layout")],
                  ),
                  v("--format"),
                  v("json"),
                ]),
                prop(
                  make(global_value("URL"), [
                    v("../bin/moonmold-reference-layout.mjs"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  "pathname",
                ),
              )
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
                  prop(expected, "geometry_sha256"),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => {
                  run(
                    sequence([
                      v("--recipe"),
                      call(
                        prop(prop(api_bindings, "dependency_4"), "default"),
                        "join",
                        [dir, v("result.recipe")],
                      ),
                      v("--axis"),
                      v("y"),
                    ]),
                    undef(),
                  )
                }),
                "status",
              ),
              v(1),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => {
                  run(
                    sequence([
                      v("--recipe"),
                      call(
                        prop(prop(api_bindings, "dependency_4"), "default"),
                        "join",
                        [dir, v("result.layout")],
                      ),
                    ]),
                    undef(),
                  )
                }),
                "status",
              ),
              v(1),
            ])
            |> ignore
            for
              value in entries(
                sequence([v("NaN"), v("1e309"), v("0x10"), v("")]),
              ) {
              let bad : V = @host.checked(() => {
                sequence(
                  spread([v(call(global_value("Array"), "from", [argv]))]).cast(),
                )
              })
              @host.checked(() => put(bad, string(v(7)), value)) |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(wait(() => run(bad, undef())), "status"), v(1)],
              )
              |> ignore
            }
            let invalid : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [dir, v("invalid.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
                invalid,
                v("{broken"),
                obj([("flag", v("wx"))]),
              ])
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => {
                  run(
                    sequence(
                      spread([
                        sequence([v("--input")]),
                        sequence([invalid]),
                        v(
                          call(global_value("Array"), "from", [
                            call(argv, "slice", [v(2)]),
                          ]),
                        ),
                      ]).cast(),
                    ),
                    undef(),
                  )
                }),
                "status",
              ),
              v(1),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => {
                  run(
                    sequence(
                      spread([
                        v(call(global_value("Array"), "from", [argv])),
                        sequence([v("--format")]),
                        sequence([v("bad")]),
                      ]).cast(),
                    ),
                    undef(),
                  )
                }),
                "status",
              ),
              v(1),
            ])
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_5"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
