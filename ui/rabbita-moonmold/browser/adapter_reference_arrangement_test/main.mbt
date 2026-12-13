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
  scalar,
  wrap_async,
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
let move_value : Ref[V] = Ref(undef())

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
let expected : Ref[V] = Ref(undef())

///|
fn world_move(point : V, input : V) -> V {
  let mut p : V = call(point, "map", [
    v(fn(n : V, i : V) -> V {
      return v(number(n) - number(lookup(prop(input, "pivot_mm"), i)))
    }),
  ])
  for axis = v(0); truthy(v(number(axis) < 3.0)); axis = v(number(axis) + 1.0) {
    let v_value : V = sequence([v(0), v(0), v(0)])
    put(v_value, string(axis), v(1)) |> ignore
    let a : V = v(
      number(lookup(prop(input, "rotation_deg"), axis)).mod(360.0) *
      number(prop(global_value("Math"), "PI")) /
      180.0,
    )
    let c : V = call(global_value("Math"), "cos", [a])
    let s : V = call(global_value("Math"), "sin", [a])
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
    let dot : V = lookup(p, axis)
    ({
      p = call(p, "map", [
        v(fn(n : V, i : V) -> V {
          return combine(
            combine(
              v(number(n) * number(c)),
              v(number(lookup(cross, i)) * number(s)),
            ),
            v(number(lookup(v_value, i)) * number(dot) * (1.0 - number(c))),
          )
        }),
      ])
      p
    })
    |> ignore
  }
  return call(p, "map", [
    v(fn(n : V, i : V) -> V {
      return combine(
        combine(n, lookup(prop(input, "pivot_mm"), i)),
        lookup(prop(input, "translation_mm"), i),
      )
    }),
  ])
}

///|
fn check_world(input : V, arg_1 : V) -> V {
  let tolerance : V = default_value(arg_1, () => v(1.0e-8))
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_8"), "moveReferenceArrangement"),
    [input],
  )
  for i = v(0)
      truthy(v(number(i) < scalar(prop(before, "parts"), "length")))
      i = v(number(i) + 1.0) {
    let part : V = lookup(prop(before, "parts"), i)
    for n = prop(prop(part, "vertex_range"), "start")
        truthy(
         v(
           number(n) <
           number(
             combine(
               prop(prop(part, "vertex_range"), "start"),
               prop(prop(part, "vertex_range"), "count"),
             ),
           ),
         ),
       )
        n = v(number(n) + 1.0) {
      if truthy(
          call(prop(input, "instance_ids"), "includes", [prop(part, "id")]),
        ) {
        invoke(near.val, [
          lookup(prop(result_value, "vertices"), n),
          world_move(lookup(prop(before, "vertices"), n), input),
          tolerance,
        ])
        |> ignore
      } else {
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          lookup(prop(result_value, "vertices"), n),
          lookup(prop(before, "vertices"), n),
        ])
        |> ignore
      }
    }
    call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
      prop(lookup(prop(prop(result_value, "layout"), "instances"), i), "source"),
      prop(lookup(prop(prop(before, "layout"), "instances"), i), "source"),
    ])
    |> ignore
    call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
      prop(lookup(prop(result_value, "parts"), i), "source_sha256"),
      prop(lookup(prop(before, "parts"), i), "source_sha256"),
    ])
    |> ignore
  }
  return result_value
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
    layout.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          invoke(fixture.val, [v("reference-arrangement.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    request.val = obj([
      ("layout", layout.val),
      ("instance_ids", sequence([v("panel"), v("rear")])),
      ("pivot_mm", sequence([v(10), v(20), v(5)])),
      ("rotation_deg", sequence([v(0), v(0), v(90)])),
      ("translation_mm", sequence([v(100), v(-10.0), v(2)])),
    ])
    move_value.val = v(fn(arg_0 : V) -> V {
      let options : V = default_value(arg_0, () => obj([]))
      return invoke(
        prop(prop(api_bindings, "dependency_8"), "moveReferenceArrangement"),
        [merge([obj([]), request.val, obj([]), options, obj([])])],
      )
    })
    near.val = v(fn(actual : V, expected : V, arg_2 : V) -> V {
      let tolerance : V = default_value(arg_2, () => v(1.0e-8))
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
                ) <=
                number(tolerance),
              ),
              v(string(actual) + " != " + string(expected)),
            ],
          )
        }),
      ])
    })
    root.val = @host.checked(() => {
      coalesce(
        prop(
          prop(global_value("process"), "env"),
          "MOONMOLD_ARRANGEMENT_TEST_ROOT",
        ),
        () => {
          call(prop(prop(api_bindings, "dependency_7"), "default"), "join", [
            invoke(prop(prop(api_bindings, "dependency_6"), "tmpdir"), []),
            v("moonmold-arrangement-tests"),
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
          v("../bin/moonmold-reference-arrange.mjs"),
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
          invoke(fixture.val, [v("reference-arrangement.layout.json")]),
          "pathname",
        ),
        v("--instances"),
        v("panel,rear"),
        v("--pivot-mm"),
        v("10,20,5"),
        v("--rotation-deg"),
        v("0,0,90"),
        v("--translation-mm"),
        v("100,-10,2"),
      ])
    })
    expected.val = sequence([
      sequence([v(160), v(25), v(7)]),
      sequence([v(100), v(25), v(7)]),
      sequence([v(100), v(-5.0), v(7)]),
      sequence([v(160), v(-5.0), v(7)]),
      sequence([v(80), v(40), v(10)]),
      sequence([v(80), v(20), v(10)]),
      sequence([v(90), v(20), v(10)]),
      sequence([v(90), v(40), v(10)]),
    ])
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "turn a mixed-unit two-instance arrangement about a shared pivot while fixed geometry and original sources stay unchanged",
        ),
        v(fn() -> V {
          let untouched : V = invoke(global_value("structuredClone"), [
            request.val,
          ])
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [layout.val],
          )
          let result_value : V = invoke(move_value.val, [])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [request.val, untouched],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(result_value, "vertices"), "slice", [v(0), v(4)]),
              call(prop(before, "vertices"), "slice", [v(0), v(4)]),
            ],
          )
          |> ignore
          call(
            call(prop(result_value, "vertices"), "slice", [v(4)]),
            "forEach",
            [
              v(fn(p : V, i : V) -> V {
                return invoke(near.val, [p, lookup(expected.val, i)])
              }),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(result_value, "triangles"), prop(before, "triangles")],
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
          for i = v(1); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  lookup(prop(prop(result_value, "layout"), "instances"), i),
                  "source",
                ),
                prop(
                  lookup(prop(prop(before, "layout"), "instances"), i),
                  "source",
                ),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(lookup(prop(result_value, "parts"), i), "source_sha256"),
              call(
                call(
                  invoke(
                    prop(prop(api_bindings, "dependency_3"), "createHash"),
                    [v("sha256")],
                  ),
                  "update",
                  [
                    prop(
                      prop(lookup(prop(layout.val, "instances"), i), "source"),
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
              prop(
                prop(lookup(prop(result_value, "parts"), i), "transform"),
                "scale",
              ),
              prop(prop(lookup(prop(before, "parts"), i), "transform"), "scale"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(lookup(prop(result_value, "parts"), i), "transform"),
                "center_and_ground",
              ),
              prop(
                prop(lookup(prop(before, "parts"), i), "transform"),
                "center_and_ground",
              ),
            ])
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "arrangement"), "parent_layout_sha256"),
            prop(before, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "arrangement"), "parent_geometry_sha256"),
            prop(before, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "arrangement"), "layout_sha256"),
            prop(result_value, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "arrangement"), "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "arrangement"), "instance_ids"),
              sequence([v("panel"), v("rear")]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "arrangement"), "physical_authority"),
            v(false),
          ])
          |> ignore
          check_world(request.val, undef()) |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "world XYZ rotation composes with prior rotation instead of adding Euler angles, including positive/negative gimbal lock",
        ),
        v(fn() -> V {
          let source : V = obj([
            ("input_format", v("obj")),
            ("units", v("mm")),
            (
              "text",
              v(
                "v 3 1 -2\nv 7 1 -2\nv 3 6 -2\nv 3 1 5\nf 1 2 3\nf 1 4 2\nf 1 3 4\nf 2 4 3\n",
              ),
            ),
          ])
          let cases : V = sequence([
            sequence([
              sequence([v(0), v(0), v(0)]),
              sequence([v(90), v(0), v(0)]),
            ]),
            sequence([
              sequence([v(0), v(0), v(0)]),
              sequence([v(0), v(90), v(0)]),
            ]),
            sequence([
              sequence([v(0), v(0), v(0)]),
              sequence([v(0), v(-90.0), v(0)]),
            ]),
            sequence([
              sequence([v(23), v(90), v(47)]),
              sequence([v(0), v(0), v(90)]),
            ]),
            sequence([
              sequence([v(23), v(-90.0), v(47)]),
              sequence([v(0), v(0), v(-90.0)]),
            ]),
            sequence([
              sequence([v(0), v(0), v(0)]),
              sequence([v(0), v(89.999999), v(0)]),
            ]),
            sequence([
              sequence([v(13), v(27), v(-41.0)]),
              sequence([v(19), v(-38.0), v(67)]),
            ]),
            sequence([
              sequence([v(720), v(-90.0), v(360)]),
              sequence([v(-450.0), v(720), v(810)]),
            ]),
            sequence([
              sequence([v(37), v(89.9999999999999), v(-73.0)]),
              sequence([v(0), v(0), v(19)]),
            ]),
            sequence([
              sequence([v(37), v(-89.9999999999999), v(-73.0)]),
              sequence([v(0), v(0), v(19)]),
            ]),
          ])
          for element_5404 in entries(cases) {
            let group_5404 : V = element_5404
            let prior : V = opt(group_5404, "0")
            let rotation_deg : V = opt(group_5404, "1")
            for ground in entries(sequence([v(false), v(true)])) {
              let one : V = obj([
                ("contract_id", prop(layout.val, "contract_id")),
                ("name", v("rotations")),
                (
                  "instances",
                  sequence([
                    obj([
                      ("id", v("part")),
                      ("source", source),
                      (
                        "transform",
                        obj([
                          ("scale", v(2.5)),
                          ("rotation_deg", prior),
                          ("center_and_ground", ground),
                          ("translation_mm", sequence([v(13), v(-19.0), v(29)])),
                        ]),
                      ),
                    ]),
                  ]),
                ),
              ])
              check_world(
                obj([
                  ("layout", one),
                  ("instance_ids", sequence([v("part")])),
                  ("pivot_mm", sequence([v(7), v(-11.0), v(17)])),
                  ("rotation_deg", rotation_deg),
                  ("translation_mm", sequence([v(-31.0), v(41), v(-53.0)])),
                ]),
                undef(),
              )
              |> ignore
            }
          }
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "all 16 independent placements move coherently and arbitrary compound turns retain distances and source recipes",
        ),
        v(fn() -> V {
          let many : V = obj([
            ("contract_id", prop(layout.val, "contract_id")),
            ("name", v("sixteen")),
            (
              "instances",
              call(global_value("Array"), "from", [
                obj([("length", v(16))]),
                v(fn(__value : V, i : V) -> V {
                  return merge([
                    obj([]),
                    invoke(global_value("structuredClone"), [
                      lookup(
                        prop(layout.val, "instances"),
                        v(number(i).mod(3.0)),
                      ),
                    ]),
                    obj([
                      ("id", v("part-" + string(i))),
                      (
                        "transform",
                        obj([
                          ("scale", v(number(combine(i, v(1))) / 7.0)),
                          (
                            "rotation_deg",
                            sequence([
                              v(number(i) * 11.0 - 73.0),
                              v(number(i) * 17.0 - 89.0),
                              v(number(i) * 29.0 - 157.0),
                            ]),
                          ),
                          (
                            "center_and_ground",
                            v(same(v(number(i).mod(2.0)), v(0))),
                          ),
                          (
                            "translation_mm",
                            sequence([
                              v(number(i) * 43.0 - 100.0),
                              v(number(i) * -17.0),
                              v(7.0 * number(i)),
                            ]),
                          ),
                        ]),
                      ),
                    ]),
                  ])
                }),
              ]),
            ),
          ])
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [many],
          )
          let result_value : V = check_world(
            obj([
              ("layout", many),
              (
                "instance_ids",
                call(prop(many, "instances"), "map", [
                  v(fn(i : V) -> V { return prop(i, "id") }),
                ]),
              ),
              ("pivot_mm", sequence([v(-33.0), v(29), v(-11.0)])),
              ("rotation_deg", sequence([v(29), v(-47.0), v(113)])),
              ("translation_mm", sequence([v(5), v(7), v(-9.0)])),
            ]),
            undef(),
          )
          let distance : V = v(fn(a : V, b : V) -> V {
            return call(
              global_value("Math"),
              "hypot",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(a, "map", [
                      v(fn(n : V, i : V) -> V {
                        return v(number(n) - number(lookup(b, i)))
                      }),
                    ]),
                  ]),
                ),
              ]).cast(),
            )
          })
          for i = v(1)
              truthy(v(number(i) < scalar(prop(before, "vertices"), "length")))
              i = v(number(i) + 1.0) {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              v(
                number(
                  call(global_value("Math"), "abs", [
                    v(
                      number(
                        invoke(distance, [
                          lookup(prop(before, "vertices"), v(0)),
                          lookup(prop(before, "vertices"), i),
                        ]),
                      ) -
                      number(
                        invoke(distance, [
                          lookup(prop(result_value, "vertices"), v(0)),
                          lookup(prop(result_value, "vertices"), i),
                        ]),
                      ),
                    ),
                  ]),
                ) <
                1.0e-8,
              ),
            ])
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "pure translation preserves Euler and grounding recipes; zero or full-turn edit preserves exact layout identity",
        ),
        v(fn() -> V {
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [layout.val],
          )
          for
            rotation_deg in entries(
              sequence([
                sequence([v(0), v(0), v(0)]),
                sequence([v(360), v(-720.0), v(1080)]),
              ]),
            ) {
            let result_value : V = invoke(move_value.val, [
              obj([
                ("rotation_deg", rotation_deg),
                ("translation_mm", sequence([v(0), v(0), v(0)])),
              ]),
            ])
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(result_value, "layout_sha256"),
              prop(before, "layout_sha256"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(result_value, "geometry_sha256"),
              prop(before, "geometry_sha256"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(result_value, "exports"), "layout"),
              prop(prop(before, "exports"), "layout"),
            ])
            |> ignore
          }
          let result_value : V = check_world(
            merge([
              obj([]),
              request.val,
              obj([("rotation_deg", sequence([v(0), v(0), v(0)]))]),
            ]),
            undef(),
          )
          for i = v(1); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(lookup(prop(result_value, "parts"), i), "transform"),
                  "rotation_deg",
                ),
                prop(
                  prop(lookup(prop(before, "parts"), i), "transform"),
                  "rotation_deg",
                ),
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
          "binary originals, selected OBJ parts and GLB nodes remain byte-exact through move, save/reopen and derived exports",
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
              element_7742 in entries(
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
              let group_7742 : V = element_7742
              let file : V = opt(group_7742, "0")
              let input_format : V = opt(group_7742, "1")
              let units : V = opt(group_7742, "2")
              let source : V = obj([
                ("input_format", input_format),
                ("units", units),
                (
                  "data_base64",
                  call(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "readFile"),
                        [invoke(fixture.val, [file])],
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
            let mixed : V = @host.checked(() => {
              obj([
                ("contract_id", prop(layout.val, "contract_id")),
                ("name", v("mixed")),
                (
                  "instances",
                  call(sources, "map", [
                    v(fn(source : V, i : V) -> V {
                      return obj([
                        ("id", v("part-" + string(i))),
                        ("source", source),
                        (
                          "transform",
                          obj([
                            (
                              "center_and_ground",
                              v(same(v(number(i).mod(2.0)), v(0))),
                            ),
                            (
                              "translation_mm",
                              sequence([
                                v(13.0 * number(i)),
                                v(7.0 * number(i)),
                                v(-3.0 * number(i)),
                              ]),
                            ),
                          ]),
                        ),
                      ])
                    }),
                  ]),
                ),
              ])
            })
            let result_value : V = @host.checked(() => {
              check_world(
                merge([
                  obj([]),
                  request.val,
                  obj([
                    ("layout", mixed),
                    (
                      "instance_ids",
                      sequence([
                        v("part-0"),
                        v("part-1"),
                        v("part-2"),
                        v("part-3"),
                      ]),
                    ),
                    ("rotation_deg", sequence([v(37), v(-49.0), v(61)])),
                  ]),
                ]),
                undef(),
              )
            })
            let reopened : V = @host.checked(() => {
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
            let obj_value : V = @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_12"), "importReferenceMesh"),
                [
                  obj([
                    ("input_format", v("obj")),
                    ("units", v("mm")),
                    ("text", prop(prop(result_value, "exports"), "obj")),
                  ]),
                ],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [prop(obj_value, "vertices"), prop(result_value, "vertices")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [prop(obj_value, "triangles"), prop(result_value, "triangles")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_12"),
                        "importReferenceMesh",
                      ),
                      [
                        obj([
                          ("input_format", v("stl")),
                          ("units", v("mm")),
                          ("text", prop(prop(result_value, "exports"), "stl")),
                        ]),
                      ],
                    ),
                    "triangle_count",
                  ),
                  prop(result_value, "triangle_count"),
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
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_10"),
                          "drawReferenceLayout",
                        ),
                        [prop(reopened, "layout")],
                      ),
                      "exports",
                    ),
                    "svg",
                  ),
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
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_11"),
                      "exportReferenceLayoutGlb",
                    ),
                    [prop(reopened, "layout")],
                  ),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_11"),
                      "exportReferenceLayoutGlb",
                    ),
                    [prop(result_value, "layout")],
                  ),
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
          "a moved arrangement remains editable independently and a second operation uses its saved world placement",
        ),
        v(fn() -> V {
          let once : V = invoke(move_value.val, [])
          let twice : V = check_world(
            merge([
              obj([]),
              request.val,
              obj([
                (
                  "layout",
                  call(global_value("JSON"), "parse", [
                    prop(prop(once, "exports"), "layout"),
                  ]),
                ),
              ]),
            ]),
            undef(),
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(twice, "geometry_sha256"), prop(once, "geometry_sha256")],
          )
          |> ignore
          let edited : V = invoke(global_value("structuredClone"), [
            prop(once, "layout"),
          ])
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
              v(10),
            ),
          )
          |> ignore
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [edited],
          )
          call(
            call(prop(result_value, "vertices"), "slice", [v(4), v(8)]),
            "forEach",
            [
              v(fn(point : V, i : V) -> V {
                return invoke(near.val, [
                  point,
                  call(lookup(expected.val, i), "map", [
                    v(fn(n : V, a : V) -> V {
                      return combine(
                        n,
                        if truthy(v(same(a, v(2)))) {
                          v(10)
                        } else {
                          v(0)
                        },
                      )
                    }),
                  ]),
                ])
              }),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(result_value, "vertices"), "slice", [v(8)]),
              call(prop(once, "vertices"), "slice", [v(8)]),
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
          "invalid selections, vectors, unsupported fields and out-of-range results fail without changing the input",
        ),
        v(fn() -> V {
          let untouched : V = invoke(global_value("structuredClone"), [
            request.val,
          ])
          for
            instance_ids in entries(
              sequence([
                sequence([]),
                sequence([v("panel"), v("panel")]),
                sequence([v("missing")]),
                sequence([v("")]),
                sequence([v(1)]),
                absent,
                call(invoke(global_value("Array"), [v(17)]), "fill", [
                  v("panel"),
                ]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(move_value.val, [
                    obj([("instance_ids", instance_ids)]),
                  ])
                }),
                obj([("code", v("invalid-reference-arrangement"))]),
              ],
            )
            |> ignore
          }
          for
            key in entries(
              sequence([v("pivot_mm"), v("rotation_deg"), v("translation_mm")]),
            ) {
            for
              value in entries(
                sequence([
                  absent,
                  sequence([]),
                  sequence([v(1), v(2)]),
                  sequence([v(1), v(2), v(3), v(4)]),
                  sequence([global_value("NaN"), v(0), v(0)]),
                  sequence([global_value("Infinity"), v(0), v(0)]),
                  sequence([v("1"), v(0), v(0)]),
                ]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "throws",
                [
                  v(fn() -> V {
                    return invoke(move_value.val, [obj([(string(key), value)])])
                  }),
                  obj([("code", v("invalid-reference-arrangement"))]),
                ],
              )
              |> ignore
            }
          }
          for key in entries(sequence([v("pivot_mm"), v("translation_mm")])) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(move_value.val, [
                    obj([
                      (
                        string(key),
                        sequence([combine(v(1000000000.0), v(1)), v(0), v(0)]),
                      ),
                    ]),
                  ])
                }),
                obj([("code", v("invalid-reference-arrangement"))]),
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
                  obj([("script", v("unavailable"))]),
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
                      "moveReferenceArrangement",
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
              return invoke(move_value.val, [
                obj([
                  ("translation_mm", sequence([v(1000000000.0), v(0), v(0)])),
                ]),
              ])
            }),
            make(global_value("RegExp"), [v("coordinate|range"), v("i")]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [request.val, untouched],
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
          "real CLI saves editable layouts, JSON observations and meshes with strict numeric input and no-clobber output",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => invoke(workdir.val, []))
            let output : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_7"), "default"),
                "join",
                [dir, v("turned.layout.json")],
              )
            })
            let mut response : V = @host.checked(() => {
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
                [prop(response, "status"), v(0), prop(response, "stderr")],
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
              prop(prop(invoke(move_value.val, []), "exports"), "layout"),
            ])
            |> ignore
            @host.checked(() => {
              response = invoke(run.val, [
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [args.val])),
                    sequence([v("--output")]),
                    sequence([output]),
                  ]).cast(),
                ),
              ])
              response
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(response, "status"), v(1)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(response, "stderr"),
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
              prop(prop(invoke(move_value.val, []), "exports"), "layout"),
            ])
            |> ignore
            for
              format in entries(
                sequence([v("layout"), v("json"), v("obj"), v("stl")]),
              ) {
              @host.checked(() => {
                response = invoke(run.val, [
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [args.val])),
                      sequence([v("--format")]),
                      sequence([format]),
                    ]).cast(),
                  ),
                ])
                response
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(response, "status"), v(0), prop(response, "stderr")],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(response, "stdout"),
                    if truthy(v(same(format, v("json")))) {
                      combine(
                        call(global_value("JSON"), "stringify", [
                          invoke(move_value.val, []),
                          absent,
                          v(2),
                        ]),
                        v("\n"),
                      )
                    } else {
                      lookup(
                        prop(invoke(move_value.val, []), "exports"),
                        format,
                      )
                    },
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
                    invoke(run.val, [call(args.val, "slice", [v(0), v(8)])]),
                    "stdout",
                  ),
                  prop(
                    prop(
                      invoke(move_value.val, [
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
                  sequence([v("--instances"), v("panel")]),
                  sequence([v("--script"), v("bad")]),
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
                  v("0x10,0,0"),
                  v("1,,2"),
                  v("NaN,0,0"),
                  v("1,2"),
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
                            sequence([v("--rotation-deg")]),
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
                          sequence([v("--rotation-deg")]),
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
            for
              element_12261 in entries(
                sequence([
                  sequence([
                    v("utf8"),
                    call(global_value("Buffer"), "from", [sequence([v(255)])]),
                  ]),
                  sequence([v("syntax"), v("{broken")]),
                  sequence([
                    v("huge"),
                    call(global_value("Buffer"), "alloc", [v(3000001), v(32)]),
                  ]),
                ]),
              ) {
              let group_12261 : V = element_12261
              let name : V = opt(group_12261, "0")
              let data : V = opt(group_12261, "1")
              let file : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_7"), "default"),
                  "join",
                  [dir, name],
                )
              })
              let out_value : V = v(string(file) + ".out")
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                  file, data,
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
                            sequence([v("--input")]),
                            sequence([file]),
                            v(
                              call(global_value("Array"), "from", [
                                call(args.val, "slice", [v(2)]),
                              ]),
                            ),
                            sequence([v("--output")]),
                            sequence([out_value]),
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
                      out_value,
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
          "real loopback API composes the same move and serves syntactically valid arrangement controls",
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
                    prop(api_bindings, "dependency_13"),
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
                v(string(url) + "/api/reference-layout/arrange"),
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
                invoke(move_value.val, []),
              ],
            )
            |> ignore
            for
              body in entries(
                sequence([
                  v("{}"),
                  v("{broken"),
                  call(v(" "), "repeat", [v(3000001)]),
                  call(global_value("JSON"), "stringify", [
                    merge([
                      obj([]),
                      request.val,
                      obj([("instance_ids", sequence([v("missing")]))]),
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
                    v("Move chosen arrangement"),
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
          "production UI handlers move selected instances, protect pending edits, clear derived results and keep editable reopen",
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
            let mut mismatch : V = v(false)
            let mut hold : V = absent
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
                    ("size", v(2000)),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("JSON"), "stringify", [layout.val])
                          })
                        })
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                sequence([v("pivot-x"), v("pivot-y"), v("pivot-z")]),
                "forEach",
                [
                  v(fn(id : V, i : V) -> V {
                    return put(
                      el(id),
                      "value",
                      invoke(global_value("String"), [
                        lookup(prop(request.val, "pivot_mm"), i),
                      ]),
                    )
                  }),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                sequence([v("arrange-rx"), v("arrange-ry"), v("arrange-rz")]),
                "forEach",
                [
                  v(fn(id : V, i : V) -> V {
                    return put(
                      el(id),
                      "value",
                      invoke(global_value("String"), [
                        lookup(prop(request.val, "rotation_deg"), i),
                      ]),
                    )
                  }),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                sequence([v("arrange-tx"), v("arrange-ty"), v("arrange-tz")]),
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
                              call(url, "endsWith", [v("/arrange")])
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
                                      ("message", v("Arrangement unavailable")),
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
                                  "moveReferenceArrangement",
                                ),
                                [input],
                              )
                            })
                            if truthy(mismatch) {
                              @host.checked(() => {
                                put(
                                  prop(next, "arrangement"),
                                  "parent_geometry_sha256",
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
              return call(prop(el(v("arrange-form")), "handlers"), "submit", [
                event,
              ])
            })
            let choose : V = v(fn() -> V {
              return call(
                prop(el(v("arrange-targets")), "children"),
                "forEach",
                [
                  v(fn(option : V) -> V {
                    return put(
                      option,
                      "selected",
                      call(sequence([v("panel"), v("rear")]), "includes", [
                        prop(option, "value"),
                      ]),
                    )
                  }),
                ],
              )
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
                [prop(el(v("arrange-controls")), "disabled"), v(false)],
              )
            })
            |> ignore
            @host.checked(() => invoke(choose, [])) |> ignore
            wait(() => {
              call(prop(el(v("drawing-export")), "handlers"), "click", [])
            })
            |> ignore
            wait(() => call(prop(el(v("glb-export")), "handlers"), "click", []))
            |> ignore
            let links : V = prop(el(v("downloads")), "children")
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
                  [prop(el(v("downloads")), "children"), links],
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
                      v("unavailable|does not match"),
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
                [prop(el(v("arrange-controls")), "disabled"), v(true)],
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
            @host.checked(() => invoke(choose, [])) |> ignore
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
                [prop(el(v("arrange-controls")), "disabled"), v(true)],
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
                call(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_9"),
                        "composeReferenceLayout",
                      ),
                      [saved],
                    ),
                    "vertices",
                  ),
                  "slice",
                  [v(4)],
                ),
                "forEach",
                [
                  v(fn(p : V, i : V) -> V {
                    return invoke(near.val, [p, lookup(expected.val, i)])
                  }),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(lookup(prop(saved, "instances"), v(1)), "source"),
                  prop(lookup(prop(layout.val, "instances"), v(1)), "source"),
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
                    v("Moved together: panel, rear"),
                    v(""),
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
                    prop(el(v("arrange-targets")), "selectedOptions"),
                    "map",
                    [v(fn(c : V) -> V { return prop(c, "value") })],
                  ),
                  sequence([v("panel"), v("rear")]),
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
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    call(global_value("JSON"), "parse", [
                      wait(() => {
                        call(
                          call(blobs, "get", [prop(report, "href")]),
                          "text",
                          [],
                        )
                      }),
                    ]),
                    "arrangement",
                  ),
                  "instance_ids",
                ),
                sequence([v("panel"), v("rear")]),
              ],
            )
            |> ignore
            let last_good : V = prop(el(v("downloads")), "children")
            @host.checked(() => {
              call(prop(el(v("arrange-targets")), "children"), "forEach", [
                v(fn(c : V) -> V { return put(c, "selected", v(false)) }),
              ])
            })
            |> ignore
            let before_empty : V = prop(calls, "length")
            wait(() => invoke(submit, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), before_empty],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("downloads")), "children"), last_good],
              )
            })
            |> ignore
            @host.checked(() => invoke(choose, [])) |> ignore
            wait(() => invoke(submit, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [prop(el(v("downloads")), "children"), last_good],
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                el(v("layout-file")),
                "files",
                sequence([
                  obj([
                    ("size", v(2000)),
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
            while truthy(
                    v(
                      same(
                        prop(el(v("arrange-controls")), "disabled"),
                        v(false),
                      ),
                    ),
                  ) {
              wait(() => call(prop(el(v("remove")), "handlers"), "click", []))
              |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("arrange-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(el(v("arrange-targets")), "children"), "length"),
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
    obj([])
  })
}
