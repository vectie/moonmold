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
  then_value,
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
let seed : Ref[V] = Ref(undef())

///|
let request : Ref[V] = Ref(undef())

///|
let make_value : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
let workdir : Ref[V] = Ref(undef())

///|
fn turn(point : V, axis : V, angle : V, pivot : V) -> V {
  let p : V = call(point, "map", [
    v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(pivot, i))) }),
  ])
  let v_value : V = sequence([v(0), v(0), v(0)])
  put(v_value, string(call(v("xyz"), "indexOf", [axis])), v(1)) |> ignore
  let c : V = call(global_value("Math"), "cos", [
    v(number(angle) * number(prop(global_value("Math"), "PI")) / 180.0),
  ])
  let s : V = call(global_value("Math"), "sin", [
    v(number(angle) * number(prop(global_value("Math"), "PI")) / 180.0),
  ])
  let cross : V = sequence([
    v(
      number(lookup(v_value, v(1))) * number(lookup(p, v(2))) -
      number(lookup(v_value, v(2))) * number(lookup(p, v(1))),
    ),
    v(
      number(lookup(v_value, v(2))) * number(lookup(p, v(0))) -
      number(lookup(v_value, v(0))) * number(lookup(p, v(2))),
    ),
    v(
      number(lookup(v_value, v(0))) * number(lookup(p, v(1))) -
      number(lookup(v_value, v(1))) * number(lookup(p, v(0))),
    ),
  ])
  let dot : V = call(p, "reduce", [
    v(fn(sum : V, n : V, i : V) -> V {
      return combine(sum, v(number(n) * number(lookup(v_value, i))))
    }),
    v(0),
  ])
  return call(p, "map", [
    v(fn(n : V, i : V) -> V {
      return combine(
        combine(
          combine(lookup(pivot, i), v(number(n) * number(c))),
          v(number(lookup(cross, i)) * number(s)),
        ),
        v(number(lookup(v_value, i)) * number(dot) * (1.0 - number(c))),
      )
    }),
  ])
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
          invoke(fixture.val, [v("reference-circular-array.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    request.val = v(fn() -> V {
      return obj([
        ("layout", invoke(global_value("structuredClone"), [seed.val])),
        ("instance_id", v("panel")),
        ("axis", v("z")),
        ("pivot_mm", sequence([v(10), v(20), v(5)])),
        ("step_deg", v(90)),
        ("count", v(4)),
      ])
    })
    make_value.val = v(fn(arg_0 : V) -> V {
      let changes : V = default_value(arg_0, () => obj([]))
      return invoke(
        prop(prop(api_bindings, "dependency_7"), "circularArrayReferenceLayout"),
        [merge([obj([]), invoke(request.val, []), obj([]), changes, obj([])])],
      )
    })
    near.val = v(fn(a : V, b : V, arg_2 : V) -> V {
      let epsilon : V = default_value(arg_2, () => v(1.0e-8))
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
                number(epsilon),
              ),
              v(string(a) + " != " + string(b)),
            ],
          )
        }),
      ])
    })
    root.val = @host.checked(() => {
      coalesce(
        prop(
          prop(global_value("process"), "env"),
          "MOONMOLD_CIRCULAR_TEST_ROOT",
        ),
        () => {
          call(prop(prop(api_bindings, "dependency_5"), "default"), "join", [
            invoke(prop(prop(api_bindings, "dependency_6"), "tmpdir"), []),
            v("moonmold-circular-tests"),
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
        call(prop(prop(api_bindings, "dependency_5"), "default"), "join", [
          root.val,
          v("case-"),
        ]),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "four radial display panels keep originals and exact selected centimeter source with bound lineage",
        ),
        v(fn() -> V {
          let input : V = invoke(request.val, [])
          let original : V = invoke(global_value("structuredClone"), [input])
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [prop(input, "layout")],
          )
          let result_value : V = invoke(
            prop(
              prop(api_bindings, "dependency_7"),
              "circularArrayReferenceLayout",
            ),
            [input],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input, original],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "instance_count"),
            v(5),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "vertex_count"),
            v(20),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "triangle_count"),
            v(10),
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
              call(prop(result_value, "vertices"), "slice", [v(0), v(8)]),
              prop(before, "vertices"),
            ],
          )
          |> ignore
          let expected : V = sequence([
            sequence([
              sequence([v(60), v(20), v(5)]),
              sequence([v(70), v(20), v(5)]),
              sequence([v(70), v(20), v(35)]),
              sequence([v(60), v(20), v(35)]),
            ]),
            sequence([
              sequence([v(10), v(70), v(5)]),
              sequence([v(10), v(80), v(5)]),
              sequence([v(10), v(80), v(35)]),
              sequence([v(10), v(70), v(35)]),
            ]),
            sequence([
              sequence([v(-40.0), v(20), v(5)]),
              sequence([v(-50.0), v(20), v(5)]),
              sequence([v(-50.0), v(20), v(35)]),
              sequence([v(-40.0), v(20), v(35)]),
            ]),
            sequence([
              sequence([v(10), v(-30.0), v(5)]),
              sequence([v(10), v(-40.0), v(5)]),
              sequence([v(10), v(-40.0), v(35)]),
              sequence([v(10), v(-30.0), v(35)]),
            ]),
          ])
          for n = v(0); truthy(v(number(n) < 4.0)); n = v(number(n) + 1.0) {
            let part : V = lookup(prop(result_value, "parts"), combine(n, v(1)))
            call(
              call(prop(result_value, "vertices"), "slice", [
                prop(prop(part, "vertex_range"), "start"),
                combine(prop(prop(part, "vertex_range"), "start"), v(4)),
              ]),
              "forEach",
              [
                v(fn(p : V, i : V) -> V {
                  return invoke(near.val, [p, lookup(lookup(expected, n), i)])
                }),
              ],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  lookup(
                    prop(prop(result_value, "layout"), "instances"),
                    combine(n, v(1)),
                  ),
                  "source",
                ),
                prop(
                  lookup(prop(prop(before, "layout"), "instances"), v(1)),
                  "source",
                ),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(part, "source_sha256"),
              call(
                call(
                  invoke(
                    prop(prop(api_bindings, "dependency_3"), "createHash"),
                    [v("sha256")],
                  ),
                  "update",
                  [
                    prop(
                      prop(lookup(prop(seed.val, "instances"), v(1)), "source"),
                      "text",
                    ),
                  ],
                ),
                "digest",
                [v("hex")],
              ),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(prop(part, "selection"), "part_ids"),
                sequence([v("object-1")]),
              ],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(part, "triangle_source_faces"),
                prop(
                  lookup(prop(before, "parts"), v(1)),
                  "triangle_source_faces",
                ),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(part, "transform"), "scale"),
              v(0.5),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(part, "transform"), "center_and_ground"),
              v(true),
            ])
            |> ignore
          }
          let op : V = prop(result_value, "circular_array")
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(op, "parent_layout_sha256"),
            prop(before, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(op, "parent_geometry_sha256"),
            prop(before, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(op, "layout_sha256"),
            prop(result_value, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(op, "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(op, "source_sha256"),
            prop(lookup(prop(before, "parts"), v(1)), "source_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(op, "added_instance_count"),
            v(3),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(op, "placements"), "map", [
                v(fn(p : V) -> V {
                  return sequence([
                    prop(p, "instance_id"),
                    prop(p, "index"),
                    prop(p, "angle_deg"),
                  ])
                }),
              ]),
              sequence([
                sequence([v("panel"), v(0), v(0)]),
                sequence([v("circular-1"), v(1), v(90)]),
                sequence([v("circular-2"), v(2), v(180)]),
                sequence([v("circular-3"), v(3), v(270)]),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(op, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [invoke(make_value.val, []), result_value],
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
          "world X Y Z, negative increments and existing compound or gimbal rotations use the original placement each time",
        ),
        v(fn() -> V {
          for
            element_3986 in entries(
              sequence([
                sequence([v("x"), sequence([v(13), v(27), v(-41.0)]), v(false)]),
                sequence([v("y"), sequence([v(37), v(90), v(-73.0)]), v(true)]),
                sequence([
                  v("z"),
                  sequence([v(37), v(-90.0), v(-73.0)]),
                  v(true),
                ]),
              ]),
            ) {
            let group_3986 : V = element_3986
            let axis : V = opt(group_3986, "0")
            let prior : V = opt(group_3986, "1")
            let grounded : V = opt(group_3986, "2")
            let input : V = invoke(request.val, [])
            put(input, "axis", axis) |> ignore
            put(input, "step_deg", v(-73.0)) |> ignore
            put(input, "pivot_mm", sequence([v(7), v(-11.0), v(17)])) |> ignore
            put(input, "count", v(5)) |> ignore
            put(
              prop(
                lookup(prop(prop(input, "layout"), "instances"), v(1)),
                "transform",
              ),
              "rotation_deg",
              prior,
            )
            |> ignore
            put(
              prop(
                lookup(prop(prop(input, "layout"), "instances"), v(1)),
                "transform",
              ),
              "center_and_ground",
              grounded,
            )
            |> ignore
            let before : V = invoke(
              prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
              [prop(input, "layout")],
            )
            let result_value : V = invoke(
              prop(
                prop(api_bindings, "dependency_7"),
                "circularArrayReferenceLayout",
              ),
              [input],
            )
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                call(prop(result_value, "vertices"), "slice", [v(0), v(8)]),
                prop(before, "vertices"),
              ],
            )
            |> ignore
            for index = v(1)
                truthy(v(number(index) < scalar(input, "count")))
                index = v(number(index) + 1.0) {
              let part : V = lookup(
                prop(result_value, "parts"),
                combine(index, v(1)),
              )
              for n = v(0); truthy(v(number(n) < 4.0)); n = v(number(n) + 1.0) {
                invoke(near.val, [
                  lookup(
                    prop(result_value, "vertices"),
                    combine(prop(prop(part, "vertex_range"), "start"), n),
                  ),
                  turn(
                    lookup(prop(before, "vertices"), combine(v(4), n)),
                    axis,
                    v(number(prop(input, "step_deg")) * number(index)),
                    prop(input, "pivot_mm"),
                  ),
                ])
                |> ignore
              }
            }
          }
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "sources in OBJ, binary STL, binary PLY and selected GLB nodes retain payload, units and selections",
        ),
        v(fn() -> V {
          promise(() => {
            let sources : V = sequence([
              obj([
                ("input_format", v("obj")),
                ("units", v("cm")),
                (
                  "text",
                  prop(
                    prop(lookup(prop(seed.val, "instances"), v(1)), "source"),
                    "text",
                  ),
                ),
                ("part_ids", sequence([v("object-1")])),
              ]),
            ])
            for
              element_5027 in entries(
                sequence([
                  sequence([
                    v("reference-tetrahedron-binary.stl"),
                    v("stl"),
                    v("in"),
                  ]),
                  sequence([
                    v("reference-tetrahedron-be.ply"),
                    v("ply"),
                    v("cm"),
                  ]),
                  sequence([v("reference-scene.glb"), v("glb"), v("m")]),
                ]),
              ) {
              let group_5027 : V = element_5027
              let name : V = opt(group_5027, "0")
              let input_format : V = opt(group_5027, "1")
              let units : V = opt(group_5027, "2")
              let source : V = obj([
                ("input_format", input_format),
                ("units", units),
                (
                  "data_base64",
                  call(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "readFile"),
                        [invoke(fixture.val, [name])],
                      )
                    }),
                    "toString",
                    [v("base64")],
                  ),
                ),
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
                                prop(api_bindings, "dependency_9"),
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
            for source in entries(sources) {
              let layout : V = merge([
                obj([]),
                seed.val,
                obj([
                  (
                    "instances",
                    sequence([
                      obj([
                        ("id", v("panel")),
                        ("source", source),
                        (
                          "transform",
                          obj([
                            ("rotation_deg", sequence([v(13), v(27), v(-41.0)])),
                            ("center_and_ground", v(true)),
                            ("translation_mm", sequence([v(50), v(20), v(5)])),
                          ]),
                        ),
                      ]),
                    ]),
                  ),
                ]),
              ])
              let before : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "composeReferenceLayout",
                  ),
                  [layout],
                )
              })
              let result_value : V = @host.checked(() => {
                invoke(make_value.val, [
                  obj([
                    ("layout", layout),
                    ("axis", v("y")),
                    ("step_deg", v(60)),
                    ("count", v(3)),
                  ]),
                ])
              })
              for
                item in entries(prop(prop(result_value, "layout"), "instances")) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "deepEqual",
                    [
                      prop(item, "source"),
                      prop(
                        lookup(prop(prop(before, "layout"), "instances"), v(0)),
                        "source",
                      ),
                    ],
                  )
                })
                |> ignore
              }
              for part in entries(prop(result_value, "parts")) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(part, "source_sha256"),
                      prop(lookup(prop(before, "parts"), v(0)), "source_sha256"),
                    ],
                  )
                })
                |> ignore
              }
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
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
                      "exports",
                    ),
                    prop(result_value, "exports"),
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
          "save, reopen and independent edit retain other placements; OBJ and STL contain the circular geometry",
        ),
        v(fn() -> V {
          let result_value : V = invoke(make_value.val, [])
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
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(reopened, "exports"), prop(result_value, "exports")],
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
            string(v(2)),
            combine(
              lookup(
                prop(
                  prop(lookup(prop(saved, "instances"), v(2)), "transform"),
                  "translation_mm",
                ),
                v(2),
              ),
              v(7),
            ),
          )
          |> ignore
          let edited : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [saved],
          )
          for n = v(0)
              truthy(v(number(n) < number(prop(result_value, "vertex_count"))))
              n = v(number(n) + 1.0) {
            invoke(near.val, [
              lookup(prop(edited, "vertices"), n),
              call(lookup(prop(result_value, "vertices"), n), "map", [
                v(fn(v_value : V, axis : V) -> V {
                  return combine(
                    v_value,
                    if truthy(
                        then_value(
                          then_value(v(number(n) >= 8.0), () => {
                            v(number(n) < 12.0)
                          }),
                          () => v(same(axis, v(2))),
                        ),
                      ) {
                      v(7)
                    } else {
                      v(0)
                    },
                  )
                }),
              ]),
            ])
            |> ignore
          }
          for index in entries(sequence([v(0), v(1), v(3), v(4)])) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                lookup(prop(edited, "parts"), index),
                lookup(prop(result_value, "parts"), index),
              ],
            )
            |> ignore
          }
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
                  lookup(prop(prop(result_value, "layout"), "instances"), v(1)),
                  "source",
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
                  lookup(prop(prop(result_value, "layout"), "instances"), v(3)),
                  "source",
                ),
                "part_ids",
              ),
              sequence([v("object-1")]),
            ],
          )
          |> ignore
          let obj_value : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "importReferenceMesh"),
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
            prop(prop(api_bindings, "dependency_9"), "importReferenceMesh"),
            [
              obj([
                ("input_format", v("stl")),
                ("units", v("mm")),
                ("text", prop(prop(result_value, "exports"), "stl")),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(stl, "triangle_count"),
            v(10),
          ])
          |> ignore
          call(prop(stl, "triangles"), "forEach", [
            v(fn(face : V, i : V) -> V {
              return call(face, "forEach", [
                v(fn(v_value : V, j : V) -> V {
                  return invoke(near.val, [
                    lookup(prop(stl, "vertices"), v_value),
                    lookup(
                      prop(result_value, "vertices"),
                      lookup(lookup(prop(result_value, "triangles"), i), j),
                    ),
                  ])
                }),
              ])
            }),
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
          "count includes original, capacity is 16, names avoid collisions and repeated turns retain ordinary copies",
        ),
        v(fn() -> V {
          let layout : V = merge([
            obj([]),
            seed.val,
            obj([
              (
                "instances",
                sequence([
                  invoke(global_value("structuredClone"), [
                    lookup(prop(seed.val, "instances"), v(1)),
                  ]),
                ]),
              ),
            ]),
          ])
          put(
            lookup(prop(layout, "instances"), v(0)),
            "id",
            call(v("a"), "repeat", [v(80)]),
          )
          |> ignore
          let max : V = invoke(make_value.val, [
            obj([
              ("layout", layout),
              (
                "instance_id",
                prop(lookup(prop(layout, "instances"), v(0)), "id"),
              ),
              ("count", v(16)),
              ("step_deg", v(22.5)),
            ]),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(max, "instance_count"),
            v(16),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(prop(prop(max, "layout"), "instances"), "at", [v(-1.0)]),
              "id",
            ),
            v("circular-15"),
          ])
          |> ignore
          let occupied : V = invoke(global_value("structuredClone"), [seed.val])
          put(lookup(prop(occupied, "instances"), v(0)), "id", v("circular-1"))
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(
                prop(
                  prop(
                    invoke(make_value.val, [obj([("layout", occupied)])]),
                    "layout",
                  ),
                  "instances",
                ),
                v(2),
              ),
              "id",
            ),
            v("circular-2"),
          ])
          |> ignore
          let repeat : V = invoke(make_value.val, [obj([("count", v(5))])])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                call(prop(prop(repeat, "layout"), "instances"), "at", [v(-1.0)]),
                "transform",
              ),
              prop(
                lookup(prop(prop(repeat, "layout"), "instances"), v(1)),
                "transform",
              ),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(repeat, "vertices"), "slice", [v(-4.0)]),
              call(prop(repeat, "vertices"), "slice", [v(4), v(8)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(prop(repeat, "circular_array"), "placements"), "map", [
                v(fn(p : V) -> V { return prop(p, "angle_deg") }),
              ]),
              sequence([v(0), v(90), v(180), v(270), v(360)]),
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
          "invalid declarations and over-capacity or out-of-range results fail without mutating input",
        ),
        v(fn() -> V {
          for
            input in entries(
              sequence([
                absent,
                sequence([]),
                obj([]),
                merge([
                  obj([]),
                  invoke(request.val, []),
                  obj([("unknown", v(true))]),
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
                      prop(api_bindings, "dependency_7"),
                      "circularArrayReferenceLayout",
                    ),
                    [input],
                  )
                }),
              ],
            )
            |> ignore
          }
          for
            axis in entries(sequence([v(""), v("Z"), v("local"), absent, v(2)])) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(make_value.val, [obj([("axis", axis)])])
                }),
                obj([("code", v("invalid-reference-circular-array"))]),
              ],
            )
            |> ignore
          }
          for
            step_deg in entries(
              sequence([
                absent,
                v("90"),
                global_value("NaN"),
                global_value("Infinity"),
                v(0),
                v(-0.0),
                v(360),
                v(-360.0),
                v(900),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(make_value.val, [obj([("step_deg", step_deg)])])
                }),
                obj([("code", v("invalid-reference-circular-array"))]),
              ],
            )
            |> ignore
          }
          for
            count in entries(
              sequence([
                absent,
                v("4"),
                v(1),
                v(2.5),
                v(16),
                v(17),
                global_value("Infinity"),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(make_value.val, [obj([("count", count)])])
                }),
                obj([("code", v("invalid-reference-circular-array"))]),
              ],
            )
            |> ignore
          }
          for
            pivot_mm in entries(
              sequence([
                absent,
                sequence([]),
                sequence([v(0), v(0)]),
                sequence([v(0), v(0), v(0), v(0)]),
                sequence([v("0"), v(0), v(0)]),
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
                  return invoke(make_value.val, [obj([("pivot_mm", pivot_mm)])])
                }),
                obj([("code", v("invalid-reference-circular-array"))]),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(make_value.val, [
                obj([("instance_id", v("missing"))]),
              ])
            }),
            make(global_value("RegExp"), [v("existing"), v("")]),
          ])
          |> ignore
          let input : V = invoke(request.val, [])
          put(input, "pivot_mm", sequence([v(1000000000.0), v(0), v(0)]))
          |> ignore
          put(input, "step_deg", v(180)) |> ignore
          let unchanged : V = invoke(global_value("structuredClone"), [input])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "circularArrayReferenceLayout",
                ),
                [input],
              )
            }),
            make(global_value("RegExp"), [v("coordinate exceeds"), v("")]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input, unchanged],
          )
          |> ignore
          let large : V = invoke(request.val, [])
          put(
            prop(
              lookup(prop(prop(large, "layout"), "instances"), v(1)),
              "source",
            ),
            "text",
            combine(
              prop(
                prop(
                  lookup(prop(prop(large, "layout"), "instances"), v(1)),
                  "source",
                ),
                "text",
              ),
              combine(v("#"), call(v("x"), "repeat", [v(399000)])),
            ),
          )
          |> ignore
          put(large, "count", v(7)) |> ignore
          let large_before : V = invoke(global_value("structuredClone"), [large])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "circularArrayReferenceLayout",
                ),
                [large],
              )
            }),
            make(global_value("RegExp"), [v("2000000"), v("")]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [large, large_before],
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
          "actual CLI saves all formats, reopens for editing, and retains every no-clobber or malformed-input attempt",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => invoke(workdir.val, []))
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-circular-array.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let mut sequence_value : V = v(0)
            let run : V = v(fn(script : V, args : V) -> V {
              promise(() => {
                let result_value : V = @host.checked(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_4"), "spawnSync"),
                    [
                      prop(global_value("process"), "execPath"),
                      sequence(
                        spread([
                          sequence([script]),
                          v(call(global_value("Array"), "from", [args])),
                        ]).cast(),
                      ),
                      obj([("encoding", v("utf8"))]),
                    ],
                  )
                })
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_2"), "writeFile"),
                    [
                      call(
                        prop(prop(api_bindings, "dependency_5"), "default"),
                        "join",
                        [
                          dir,
                          v(
                            "attempt-" +
                            string(
                              {
                                sequence_value = combine(sequence_value, v(1))
                                sequence_value
                              },
                            ) +
                            ".json",
                          ),
                        ],
                      ),
                      call(global_value("JSON"), "stringify", [
                        obj([
                          ("script", script),
                          ("args", args),
                          ("status", prop(result_value, "status")),
                          ("stdout", prop(result_value, "stdout")),
                          ("stderr", prop(result_value, "stderr")),
                        ]),
                        absent,
                        v(2),
                      ]),
                    ],
                  )
                })
                |> ignore
                return result_value
              })
            })
            let args : V = @host.checked(() => {
              sequence([
                v("--input"),
                prop(
                  invoke(fixture.val, [
                    v("reference-circular-array.layout.json"),
                  ]),
                  "pathname",
                ),
                v("--instance"),
                v("panel"),
                v("--axis"),
                v("z"),
                v("--pivot-mm"),
                v("10,20,5"),
                v("--step-deg"),
                v("90"),
                v("--count"),
                v("4"),
              ])
            })
            let expected : V = @host.checked(() => invoke(make_value.val, []))
            for
              format in entries(
                sequence([v("layout"), v("json"), v("obj"), v("stl")]),
              ) {
              let output : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [dir, v("radial." + string(format))],
                )
              })
              let extra : V = sequence([
                v("--format"),
                format,
                v("--output"),
                output,
              ])
              let good : V = wait(() => {
                invoke(run, [
                  cli,
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [args])),
                      v(call(global_value("Array"), "from", [extra])),
                    ]).cast(),
                  ),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(good, "status"), v(0), prop(good, "stderr")],
                )
              })
              |> ignore
              let bytes : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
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
              let again : V = wait(() => {
                invoke(run, [
                  cli,
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [args])),
                      v(call(global_value("Array"), "from", [extra])),
                    ]).cast(),
                  ),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(again, "status"), v(1)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "match",
                  [
                    prop(again, "stderr"),
                    make(global_value("RegExp"), [v("EEXIST"), v("")]),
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
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [output, v("utf8")],
                    )
                  }),
                  bytes,
                ],
              )
              |> ignore
            }
            let saved : V = call(global_value("JSON"), "parse", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  call(
                    prop(prop(api_bindings, "dependency_5"), "default"),
                    "join",
                    [dir, v("radial.layout")],
                  ),
                  v("utf8"),
                ])
              }),
            ])
            @host.checked(() => {
              put(
                prop(
                  prop(lookup(prop(saved, "instances"), v(2)), "transform"),
                  "translation_mm",
                ),
                string(v(2)),
                combine(
                  lookup(
                    prop(
                      prop(lookup(prop(saved, "instances"), v(2)), "transform"),
                      "translation_mm",
                    ),
                    v(2),
                  ),
                  v(7),
                ),
              )
            })
            |> ignore
            let edit : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_5"), "default"),
                "join",
                [dir, v("edited.layout.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                edit,
                combine(
                  call(global_value("JSON"), "stringify", [saved, absent, v(2)]),
                  v("\n"),
                ),
              ])
            })
            |> ignore
            let reopen : V = wait(() => {
              invoke(run, [
                prop(
                  make(global_value("URL"), [
                    v("../bin/moonmold-reference-layout.mjs"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  "pathname",
                ),
                sequence([v("--input"), edit, v("--format"), v("json")]),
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
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "composeReferenceLayout",
                      ),
                      [saved],
                    ),
                    "geometry_sha256",
                  ),
                ],
              )
            })
            |> ignore
            for
              extra in entries(
                sequence([
                  sequence([v("--format"), v("svg")]),
                  sequence([v("--count"), v("3")]),
                  sequence([v("--script"), v("x")]),
                  sequence([v("--output")]),
                ]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    wait(() => {
                      invoke(run, [
                        cli,
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [args])),
                            v(call(global_value("Array"), "from", [extra])),
                          ]).cast(),
                        ),
                      ])
                    }),
                    "status",
                  ),
                  v(1),
                ],
              )
              |> ignore
            }
            for
              element_11945 in entries(
                sequence([
                  sequence([v("--step-deg"), v("0x5a")]),
                  sequence([v("--step-deg"), v("1e999")]),
                  sequence([v("--count"), v("4.5")]),
                  sequence([v("--pivot-mm"), v("1,,3")]),
                  sequence([v("--axis"), v("q")]),
                ]),
              ) {
              let group_11945 : V = element_11945
              let flag : V = opt(group_11945, "0")
              let value : V = opt(group_11945, "1")
              let bad : V = @host.checked(() => {
                sequence(
                  spread([v(call(global_value("Array"), "from", [args]))]).cast(),
                )
              })
              @host.checked(() => {
                put(
                  bad,
                  string(combine(call(bad, "indexOf", [flag]), v(1))),
                  value,
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(wait(() => invoke(run, [cli, bad])), "status"), v(1)],
              )
              |> ignore
            }
            let decimal : V = @host.checked(() => {
              sequence(
                spread([v(call(global_value("Array"), "from", [args]))]).cast(),
              )
            })
            @host.checked(() => {
              put(
                decimal,
                string(
                  combine(call(decimal, "indexOf", [v("--step-deg")]), v(1)),
                ),
                v("-9e1"),
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => invoke(run, [cli, decimal])), "status"),
              v(0),
            ])
            |> ignore
            for
              element_12318 in entries(
                sequence([
                  sequence([
                    v("utf8"),
                    call(global_value("Buffer"), "from", [sequence([v(255)])]),
                  ]),
                  sequence([v("syntax"), v("{broken")]),
                ]),
              ) {
              let group_12318 : V = element_12318
              let name : V = opt(group_12318, "0")
              let data : V = opt(group_12318, "1")
              let file : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [dir, name],
                )
              })
              let output : V = v(string(file) + ".out")
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                  file, data,
                ])
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    wait(() => {
                      invoke(run, [
                        cli,
                        sequence(
                          spread([
                            sequence([v("--input")]),
                            sequence([file]),
                            v(
                              call(global_value("Array"), "from", [
                                call(args, "slice", [v(2)]),
                              ]),
                            ),
                            sequence([v("--output")]),
                            sequence([output]),
                          ]).cast(),
                        ),
                      ])
                    }),
                    "status",
                  ),
                  v(1),
                ],
              )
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
    obj([])
  })
}
