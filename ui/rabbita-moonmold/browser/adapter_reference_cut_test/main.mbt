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
  then_value,
  default_value,
  wait,
  promise,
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
let cut : Ref[V] = Ref(undef())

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
let area : Ref[V] = Ref(undef())

///|
let normal : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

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
          invoke(fixture.val, [v("reference-cut.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    request.val = obj([
      ("layout", layout.val),
      ("instance_ids", sequence([v("housing"), v("discard")])),
      (
        "plane",
        obj([("axis", v("x")), ("position_mm", v(30)), ("keep", v("positive"))]),
      ),
    ])
    cut.val = v(fn(arg_0 : V) -> V {
      let extra : V = default_value(arg_0, () => obj([]))
      return invoke(
        prop(prop(api_bindings, "dependency_8"), "cutReferenceLayout"),
        [merge([obj([]), request.val, obj([]), extra, obj([])])],
      )
    })
    root.val = @host.checked(() => {
      coalesce(
        prop(prop(global_value("process"), "env"), "MOONMOLD_CUT_TEST_ROOT"),
        () => {
          call(prop(prop(api_bindings, "dependency_6"), "default"), "join", [
            invoke(prop(prop(api_bindings, "dependency_5"), "tmpdir"), []),
            v("moonmold-cut-tests"),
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
        call(prop(prop(api_bindings, "dependency_6"), "default"), "join", [
          root.val,
          v("case-"),
        ]),
      ])
    })
    cli.val = @host.checked(() => {
      prop(
        make(global_value("URL"), [
          v("../bin/moonmold-reference-cut.mjs"),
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
        prop(invoke(fixture.val, [v("reference-cut.layout.json")]), "pathname"),
        v("--instances"),
        v("housing,discard"),
        v("--axis"),
        v("x"),
        v("--position-mm"),
        v("30"),
        v("--keep"),
        v("positive"),
      ])
    })
    area.val = v(fn(mesh : V) -> V {
      return call(prop(mesh, "triangles"), "reduce", [
        v(fn(sum : V, face : V) -> V {
          let group_1655 : V = call(face, "map", [
            v(fn(i : V) -> V { return lookup(prop(mesh, "vertices"), i) }),
          ])
          let a : V = opt(group_1655, "0")
          let b : V = opt(group_1655, "1")
          let c : V = opt(group_1655, "2")
          let u : V = call(b, "map", [
            v(fn(n : V, i : V) -> V {
              return v(number(n) - number(lookup(a, i)))
            }),
          ])
          let v_value : V = call(c, "map", [
            v(fn(n : V, i : V) -> V {
              return v(number(n) - number(lookup(a, i)))
            }),
          ])
          return combine(
            sum,
            v(
              number(
                call(global_value("Math"), "hypot", [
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
                ]),
              ) /
              2.0,
            ),
          )
        }),
        v(0),
      ])
    })
    normal.val = v(fn(vertices : V, face : V) -> V {
      let group_1875 : V = call(face, "map", [
        v(fn(i : V) -> V { return lookup(vertices, i) }),
      ])
      let a : V = opt(group_1875, "0")
      let b : V = opt(group_1875, "1")
      let c : V = opt(group_1875, "2")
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
    near.val = v(fn(a : V, b : V) -> V {
      return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(call(global_value("Math"), "abs", [v(number(a) - number(b))])) <=
          1.0e-8 *
          number(
            call(global_value("Math"), "max", [
              v(1),
              call(global_value("Math"), "abs", [b]),
            ]),
          ),
        ),
        v(string(a) + " != " + string(b)),
      ])
    })
    one.val = v(fn(text : V, arg_1 : V) -> V {
      let transform : V = default_value(arg_1, () => obj([]))
      return obj([
        ("contract_id", prop(layout.val, "contract_id")),
        ("name", v("one")),
        (
          "instances",
          sequence([
            obj([
              ("id", v("part")),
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
    triangle.val = v("v -2 0 0\nv 2 0 0\nv 2 4 0\nf 1 2 3\n")
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "cut a placed housing to reusable open surfaces, preserve fixed instances, remove empty ones and retain exact originals in recipe",
        ),
        v(fn() -> V {
          let original : V = invoke(global_value("structuredClone"), [
            request.val,
          ])
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [layout.val],
          )
          let result_value : V = invoke(cut.val, [])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [request.val, original],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(prop(result_value, "layout"), "instances"), "map", [
                v(fn(i : V) -> V { return prop(i, "id") }),
              ]),
              sequence([v("housing"), v("marker")]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "triangle_count"),
            v(15),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(result_value, "parts"), v(0)), "bounds"),
              obj([
                ("min", sequence([v(30), v(20), v(5)])),
                ("max", sequence([v(50), v(50), v(25)])),
                ("size", sequence([v(20), v(30), v(20)])),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(lookup(prop(result_value, "parts"), v(0)), "triangle_range"),
              "count",
            ),
            v(14),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(prop(result_value, "layout"), "instances"), v(1)),
              lookup(prop(prop(before, "layout"), "instances"), v(1)),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(prop(prop(result_value, "layout"), "instances"), v(0)),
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
                lookup(prop(prop(result_value, "layout"), "instances"), v(0)),
                "source",
              ),
              "units",
            ),
            v("mm"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(prop(result_value, "cut"), "parts"), v(1)),
              "status",
            ),
            v("removed-empty"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "cut"), "parent_layout_sha256"),
            prop(before, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "cut"), "parent_geometry_sha256"),
            prop(before, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "cut"), "layout_sha256"),
            prop(result_value, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "cut"), "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          let recipe : V = call(global_value("JSON"), "parse", [
            prop(prop(result_value, "exports"), "recipe"),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(recipe, "contract_id"),
            prop(prop(api_bindings, "dependency_8"), "CUT_CONTRACT"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(recipe, "layout"), prop(before, "layout")],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                lookup(prop(prop(recipe, "layout"), "instances"), v(0)),
                "source",
              ),
              "text",
            ),
            prop(
              prop(lookup(prop(layout.val, "instances"), v(0)), "source"),
              "text",
            ),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(
              prop(
                prop(
                  lookup(prop(prop(recipe, "layout"), "instances"), v(0)),
                  "source",
                ),
                "text",
              ),
              "includes",
              [v("\r\n")],
            ),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(
              call(
                invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
                  v("sha256"),
                ]),
                "update",
                [
                  prop(
                    prop(
                      lookup(prop(prop(recipe, "layout"), "instances"), v(0)),
                      "source",
                    ),
                    "text",
                  ),
                ],
              ),
              "digest",
              [v("hex")],
            ),
            prop(lookup(prop(before, "parts"), v(0)), "source_sha256"),
          ])
          |> ignore
          invoke(near.val, [invoke(area.val, [result_value]), v(2606)])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "cut"), "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            call(prop(prop(result_value, "cut"), "losses"), "join", [v(" ")]),
            make(global_value("RegExp"), [v("no cut caps"), v("")]),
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
          "both sides on all axes conserve surface area and child triangle winding with stable parent triangle lineage",
        ),
        v(fn() -> V {
          let original : V = invoke(one.val, [triangle.val])
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [original],
          )
          for
            element_4279 in entries(
              sequence([
                sequence([v("x"), v(0)]),
                sequence([v("y"), v(2)]),
                sequence([v("z"), v(0)]),
              ]),
            ) {
            let group_4279 : V = element_4279
            let axis : V = opt(group_4279, "0")
            let position_mm : V = opt(group_4279, "1")
            let results : V = call(
              sequence([v("positive"), v("negative")]),
              "map",
              [
                v(fn(keep : V) -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "cutReferenceLayout",
                    ),
                    [
                      obj([
                        ("layout", original),
                        ("instance_ids", sequence([v("part")])),
                        (
                          "plane",
                          obj([
                            ("axis", axis),
                            ("position_mm", position_mm),
                            ("keep", keep),
                          ]),
                        ),
                      ]),
                    ],
                  )
                }),
              ],
            )
            for result_value in entries(results) {
              let mapping : V = prop(
                lookup(prop(prop(result_value, "cut"), "parts"), v(0)),
                "output_triangle_parent_local_indices",
              )
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(mapping, "length"), prop(result_value, "triangle_count")],
              )
              |> ignore
              for
                element_4642 in entries(
                  call(prop(result_value, "triangles"), "entries", []),
                ) {
                let group_4642 : V = element_4642
                let i : V = opt(group_4642, "0")
                let face : V = opt(group_4642, "1")
                let a : V = invoke(normal.val, [
                  prop(result_value, "vertices"),
                  face,
                ])
                let b : V = invoke(normal.val, [
                  prop(before, "vertices"),
                  lookup(prop(before, "triangles"), lookup(mapping, i)),
                ])
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "ok",
                  [
                    v(
                      number(
                        call(a, "reduce", [
                          v(fn(sum : V, n : V, j : V) -> V {
                            return combine(
                              sum,
                              v(number(n) * number(lookup(b, j))),
                            )
                          }),
                          v(0),
                        ]),
                      ) >
                      0.0,
                    ),
                  ],
                )
                |> ignore
              }
              let a : V = call(sequence([v("x"), v("y"), v("z")]), "indexOf", [
                axis,
              ])
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(result_value, "vertices"), "every", [
                  v(fn(p : V) -> V {
                    return if truthy(
                        v(
                          same(
                            prop(
                              prop(prop(result_value, "cut"), "plane"),
                              "keep",
                            ),
                            v("positive"),
                          ),
                        ),
                      ) {
                      v(number(lookup(p, a)) >= number(position_mm))
                    } else {
                      v(number(lookup(p, a)) <= number(position_mm))
                    }
                  }),
                ]),
              ])
              |> ignore
            }
            invoke(near.val, [
              combine(
                invoke(area.val, [lookup(results, v(0))]),
                invoke(area.val, [lookup(results, v(1))]),
              ),
              v(
                number(invoke(area.val, [before])) *
                number(if truthy(v(same(axis, v("z")))) { v(2) } else { v(1) }),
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
          "world plane evaluates after mixed units, compound rotations and grounding rather than source-space coordinates",
        ),
        v(fn() -> V {
          let transformed : V = invoke(global_value("structuredClone"), [
            layout.val,
          ])
          put(
            transformed,
            "instances",
            sequence([lookup(prop(transformed, "instances"), v(0))]),
          )
          |> ignore
          put(
            lookup(prop(transformed, "instances"), v(0)),
            "transform",
            obj([
              ("scale", v(1.5)),
              ("rotation_deg", sequence([v(23), v(-31.0), v(47)])),
              ("center_and_ground", v(true)),
              ("translation_mm", sequence([v(100), v(-20.0), v(7)])),
            ]),
          )
          |> ignore
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [transformed],
          )
          for
            element_5468 in entries(
              call(sequence([v("x"), v("y"), v("z")]), "entries", []),
            ) {
            let group_5468 : V = element_5468
            let a : V = opt(group_5468, "0")
            let axis : V = opt(group_5468, "1")
            let position_mm : V = v(
              number(
                combine(
                  lookup(prop(prop(before, "bounds"), "min"), a),
                  lookup(prop(prop(before, "bounds"), "max"), a),
                ),
              ) /
              2.0,
            )
            let results : V = call(
              sequence([v("positive"), v("negative")]),
              "map",
              [
                v(fn(keep : V) -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "cutReferenceLayout",
                    ),
                    [
                      obj([
                        ("layout", transformed),
                        ("instance_ids", sequence([v("housing")])),
                        (
                          "plane",
                          obj([
                            ("axis", axis),
                            ("position_mm", position_mm),
                            ("keep", keep),
                          ]),
                        ),
                      ]),
                    ],
                  )
                }),
              ],
            )
            invoke(near.val, [
              combine(
                invoke(area.val, [lookup(results, v(0))]),
                invoke(area.val, [lookup(results, v(1))]),
              ),
              invoke(area.val, [before]),
            ])
            |> ignore
            for result_value in entries(results) {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(result_value, "vertices"), "every", [
                  v(fn(p : V) -> V {
                    return if truthy(
                        v(
                          same(
                            prop(
                              prop(prop(result_value, "cut"), "plane"),
                              "keep",
                            ),
                            v("positive"),
                          ),
                        ),
                      ) {
                      v(number(lookup(p, a)) >= number(position_mm))
                    } else {
                      v(number(lookup(p, a)) <= number(position_mm))
                    }
                  }),
                ]),
              ])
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
          "shared source edges reuse exact cut vertices while coincident disconnected source vertices remain separate",
        ),
        v(fn() -> V {
          let text : V = v(
            "v -2 0 0\nv 2 0 0\nv 2 4 0\nv -2 4 0\nf 1 2 3\nf 1 3 4\n",
          )
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "cutReferenceLayout"),
            [
              obj([
                ("layout", invoke(one.val, [text])),
                ("instance_ids", sequence([v("part")])),
                (
                  "plane",
                  obj([
                    ("axis", v("x")),
                    ("position_mm", v(0)),
                    ("keep", v("positive")),
                  ]),
                ),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "vertex_count"),
            v(5),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "triangle_count"),
            v(3),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(prop(result_value, "vertices"), "filter", [
                v(fn(p : V) -> V {
                  return then_value(v(same(lookup(p, v(0)), v(0))), () => {
                    v(same(lookup(p, v(1)), v(2)))
                  })
                }),
              ]),
              "length",
            ),
            v(1),
          ])
          |> ignore
          let duplicate : V = combine(
            triangle.val,
            v("v -2 0 0\nv 2 0 0\nv 2 4 0\nf 4 5 6\n"),
          )
          let disconnected : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "cutReferenceLayout"),
            [
              obj([
                ("layout", invoke(one.val, [duplicate])),
                ("instance_ids", sequence([v("part")])),
                (
                  "plane",
                  obj([
                    ("axis", v("x")),
                    ("position_mm", v(0)),
                    ("keep", v("positive")),
                  ]),
                ),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(disconnected, "vertex_count"),
            v(8),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(disconnected, "triangle_count"),
            v(4),
          ])
          |> ignore
          invoke(near.val, [invoke(area.val, [disconnected]), v(12)]) |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "inclusive coplanar faces survive, isolated edge or point contacts do not become degenerate geometry, unused vertices drop",
        ),
        v(fn() -> V {
          let text : V = v(
            "v 0 0 0\nv 0 2 0\nv 0 0 3\nv -1 0 0\nv -1 2 0\nv -1 0 3\nv 999 999 999\nf 1 2 3\nf 1 2 4\nf 1 5 6\nf 4 5 6\n",
          )
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "cutReferenceLayout"),
            [
              obj([
                ("layout", invoke(one.val, [text])),
                ("instance_ids", sequence([v("part")])),
                (
                  "plane",
                  obj([
                    ("axis", v("x")),
                    ("position_mm", v(0)),
                    ("keep", v("positive")),
                  ]),
                ),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "triangle_count"),
            v(1),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "vertex_count"),
            v(3),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(prop(result_value, "cut"), "parts"), v(0)),
              "boundary_only_triangles",
            ),
            v(2),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(prop(result_value, "cut"), "parts"), v(0)),
              "excluded_triangles",
            ),
            v(1),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(prop(result_value, "cut"), "parts"), v(0)),
              "unchanged_triangles",
            ),
            v(1),
          ])
          |> ignore
          invoke(near.val, [invoke(area.val, [result_value]), v(3)]) |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(result_value, "bounds"),
              obj([
                ("min", sequence([v(0), v(0), v(0)])),
                ("max", sequence([v(0), v(2), v(3)])),
                ("size", sequence([v(0), v(2), v(3)])),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_8"), "cutReferenceLayout"),
                [
                  obj([
                    ("layout", invoke(one.val, [triangle.val])),
                    ("instance_ids", sequence([v("part")])),
                    (
                      "plane",
                      obj([
                        ("axis", v("x")),
                        ("position_mm", v(2)),
                        ("keep", v("positive")),
                      ]),
                    ),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("no triangle surfaces"), v("")]),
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
          "binary STL, binary PLY and GLB originals survive recipe reopen and selected imports remain source-exact",
        ),
        v(fn() -> V {
          promise(() => {
            for
              element_7730 in entries(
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
              let group_7730 : V = element_7730
              let name : V = opt(group_7730, "0")
              let input_format : V = opt(group_7730, "1")
              let units : V = opt(group_7730, "2")
              let bytes : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  invoke(fixture.val, [name]),
                ])
              })
              let source : V = @host.checked(() => {
                obj([
                  ("input_format", input_format),
                  ("units", units),
                  ("data_base64", call(bytes, "toString", [v("base64")])),
                ])
              })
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
                                prop(api_bindings, "dependency_10"),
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
              let original : V = obj([
                ("contract_id", prop(layout.val, "contract_id")),
                ("name", v("binary")),
                (
                  "instances",
                  sequence([
                    obj([
                      ("id", v("binary")),
                      ("source", source),
                      (
                        "transform",
                        obj([
                          ("rotation_deg", sequence([v(20), v(30), v(40)])),
                          ("translation_mm", sequence([v(10), v(20), v(30)])),
                        ]),
                      ),
                    ]),
                  ]),
                ),
              ])
              let before : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
                    "composeReferenceLayout",
                  ),
                  [original],
                )
              })
              let position_mm : V = v(
                number(
                  combine(
                    lookup(prop(prop(before, "bounds"), "min"), v(0)),
                    lookup(prop(prop(before, "bounds"), "max"), v(0)),
                  ),
                ) /
                2.0,
              )
              let result_value : V = @host.checked(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_8"), "cutReferenceLayout"),
                  [
                    obj([
                      ("layout", original),
                      ("instance_ids", sequence([v("binary")])),
                      (
                        "plane",
                        obj([
                          ("axis", v("x")),
                          ("position_mm", position_mm),
                          ("keep", v("positive")),
                        ]),
                      ),
                    ]),
                  ],
                )
              })
              let recipe : V = @host.checked(() => {
                call(global_value("JSON"), "parse", [
                  prop(prop(result_value, "exports"), "recipe"),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    call(global_value("Buffer"), "from", [
                      prop(
                        prop(
                          lookup(
                            prop(prop(recipe, "layout"), "instances"),
                            v(0),
                          ),
                          "source",
                        ),
                        "data_base64",
                      ),
                      v("base64"),
                    ]),
                    bytes,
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
                        prop(api_bindings, "dependency_8"),
                        "cutReferenceLayout",
                      ),
                      [recipe],
                    ),
                    result_value,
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
                      lookup(prop(prop(result_value, "cut"), "parts"), v(0)),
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
          "derived layout save/reopen, OBJ/STL/GLB and drawing remain usable; recipe recut restores source and derivative placements remain editable",
        ),
        v(fn() -> V {
          let result_value : V = invoke(cut.val, [])
          let reopened : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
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
            [
              invoke(
                prop(prop(api_bindings, "dependency_8"), "cutReferenceLayout"),
                [
                  call(global_value("JSON"), "parse", [
                    prop(prop(result_value, "exports"), "recipe"),
                  ]),
                ],
              ),
              result_value,
            ],
          )
          |> ignore
          let obj_value : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "importReferenceMesh"),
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
          invoke(near.val, [
            invoke(area.val, [
              invoke(
                prop(prop(api_bindings, "dependency_10"), "importReferenceMesh"),
                [
                  obj([
                    ("input_format", v("stl")),
                    ("units", v("mm")),
                    ("text", prop(prop(result_value, "exports"), "stl")),
                  ]),
                ],
              ),
            ]),
            invoke(area.val, [result_value]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_11"),
                    "drawReferenceLayout",
                  ),
                  [prop(reopened, "layout")],
                ),
                "exports",
              ),
              "svg",
            ),
            make(global_value("RegExp"), [v("<svg "), v("")]),
          ])
          |> ignore
          let glb : V = invoke(
            prop(
              prop(api_bindings, "dependency_12"),
              "exportReferenceLayoutGlb",
            ),
            [prop(reopened, "layout")],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(glb, "toString", [v("ascii"), v(0), v(4)]),
            v("glTF"),
          ])
          |> ignore
          let recipe : V = call(global_value("JSON"), "parse", [
            prop(prop(result_value, "exports"), "recipe"),
          ])
          put(prop(recipe, "plane"), "position_mm", v(20)) |> ignore
          let revised : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "cutReferenceLayout"),
            [recipe],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(
              prop(prop(lookup(prop(revised, "parts"), v(0)), "bounds"), "min"),
              v(0),
            ),
            v(20),
          ])
          |> ignore
          let moved : V = invoke(global_value("structuredClone"), [
            prop(reopened, "layout"),
          ])
          put(
            prop(
              prop(lookup(prop(moved, "instances"), v(0)), "transform"),
              "translation_mm",
            ),
            string(v(2)),
            v(10),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(
              prop(
                prop(
                  lookup(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_9"),
                          "composeReferenceLayout",
                        ),
                        [moved],
                      ),
                      "parts",
                    ),
                    v(0),
                  ),
                  "bounds",
                ),
                "min",
              ),
              v(2),
            ),
            v(15),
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
          "invalid, empty and oversized output selections fail atomically without mutating originals",
        ),
        v(fn() -> V {
          let original : V = invoke(global_value("structuredClone"), [
            request.val,
          ])
          for
            instance_ids in entries(
              sequence([
                sequence([]),
                sequence([v("housing"), v("housing")]),
                sequence([v("missing")]),
                sequence([v(1)]),
                absent,
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(cut.val, [obj([("instance_ids", instance_ids)])])
                }),
                obj([("code", v("invalid-reference-cut"))]),
              ],
            )
            |> ignore
          }
          for
            plane in entries(
              sequence([
                absent,
                obj([]),
                obj([
                  ("axis", v("w")),
                  ("position_mm", v(0)),
                  ("keep", v("positive")),
                ]),
                obj([
                  ("axis", v("x")),
                  ("position_mm", v("0")),
                  ("keep", v("positive")),
                ]),
                obj([
                  ("axis", v("x")),
                  ("position_mm", global_value("NaN")),
                  ("keep", v("positive")),
                ]),
                obj([
                  ("axis", v("x")),
                  ("position_mm", combine(v(1000000000.0), v(1))),
                  ("keep", v("positive")),
                ]),
                obj([
                  ("axis", v("x")),
                  ("position_mm", v(0)),
                  ("keep", v("both")),
                ]),
                merge([
                  obj([]),
                  prop(request.val, "plane"),
                  obj([("script", v("no"))]),
                ]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(cut.val, [obj([("plane", plane)])])
                }),
                obj([("code", v("invalid-reference-cut"))]),
              ],
            )
            |> ignore
          }
          for
            extra in entries(
              sequence([
                obj([("contract_id", v("wrong"))]),
                obj([("url", v("no"))]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V { return invoke(cut.val, [extra]) }),
                obj([("code", v("invalid-reference-cut"))]),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(cut.val, [
                obj([
                  (
                    "layout",
                    merge([
                      obj([]),
                      layout.val,
                      obj([
                        (
                          "instances",
                          sequence([lookup(prop(layout.val, "instances"), v(0))]),
                        ),
                      ]),
                    ]),
                  ),
                  ("instance_ids", sequence([v("housing")])),
                  (
                    "plane",
                    obj([
                      ("axis", v("x")),
                      ("position_mm", v(500)),
                      ("keep", v("positive")),
                    ]),
                  ),
                ]),
              ])
            }),
            make(global_value("RegExp"), [v("no triangle surfaces"), v("")]),
          ])
          |> ignore
          let many : V = invoke(one.val, [
            combine(
              v("v -2 0 0\nv 2 0 0\nv 2 4 0\n"),
              call(v("f 1 2 3\n"), "repeat", [v(21000)]),
            ),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_8"), "cutReferenceLayout"),
                [
                  obj([
                    ("layout", many),
                    ("instance_ids", sequence([v("part")])),
                    (
                      "plane",
                      obj([
                        ("axis", v("x")),
                        ("position_mm", v(0)),
                        ("keep", v("positive")),
                      ]),
                    ),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("40000"), v("")]),
          ])
          |> ignore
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
          "real CLI writes all outputs, reopens recipe, rejects invalid flags, bad UTF8 and overwrite without creating partial files",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => invoke(workdir.val, []))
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
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [dir, v("cut." + string(format))],
                )
              })
              let r : V = @host.checked(() => {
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
                  [prop(r, "status"), v(0), prop(r, "stderr")],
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
                  if truthy(v(same(format, v("json")))) {
                    combine(
                      call(global_value("JSON"), "stringify", [
                        invoke(cut.val, []),
                        absent,
                        v(2),
                      ]),
                      v("\n"),
                    )
                  } else {
                    lookup(prop(invoke(cut.val, []), "exports"), format)
                  },
                ],
              )
              |> ignore
            }
            let recipe : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [dir, v("cut.recipe")],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run.val, [sequence([v("--recipe"), recipe])]),
                    "stdout",
                  ),
                  prop(prop(invoke(cut.val, []), "exports"), "layout"),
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
                          sequence([recipe]),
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
                  recipe,
                  v("utf8"),
                ])
              }),
              prop(prop(invoke(cut.val, []), "exports"), "recipe"),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run.val, [
                      sequence([v("--recipe"), recipe, v("--axis"), v("y")]),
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
                  sequence([v("--format"), v("glb")]),
                  sequence([v("--keep"), v("negative")]),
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
            for
              value in entries(
                sequence([v("NaN"), v("0x10"), v("1e999"), v("")]),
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
                            sequence([v("--position-mm")]),
                            sequence([value]),
                            sequence([v("--keep")]),
                            sequence([v("positive")]),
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
              element_12268 in entries(
                sequence([
                  sequence([
                    v("utf8"),
                    call(global_value("Buffer"), "from", [sequence([v(255)])]),
                  ]),
                  sequence([v("bad"), v("{")]),
                  sequence([
                    v("huge"),
                    call(global_value("Buffer"), "alloc", [v(3100001), v(32)]),
                  ]),
                ]),
              ) {
              let group_12268 : V = element_12268
              let name : V = opt(group_12268, "0")
              let data : V = opt(group_12268, "1")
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
                  input, data,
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
                            sequence([input]),
                            v(
                              call(global_value("Array"), "from", [
                                call(args.val, "slice", [v(2)]),
                              ]),
                            ),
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
          "real loopback cut API returns reproducible geometry and rejects malformed requests; served page script parses",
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
            let base : V = @host.checked(() => {
              v(
                "http://127.0.0.1:" +
                string(prop(call(server, "address", []), "port")),
              )
            })
            let send : V = v(fn(body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/cut")),
                obj([("method", v("POST")), ("body", body)]),
              ])
            })
            let mut response : V = wait(() => {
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
              [wait(() => call(response, "json", [])), invoke(cut.val, [])],
            )
            |> ignore
            ({
              response = wait(() => {
                invoke(send, [
                  prop(prop(invoke(cut.val, []), "exports"), "recipe"),
                ])
              })
              response
            })
            |> ignore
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
              [wait(() => call(response, "json", [])), invoke(cut.val, [])],
            )
            |> ignore
            for
              body in entries(
                sequence([
                  v("{}"),
                  v("{"),
                  call(v(" "), "repeat", [v(3100001)]),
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
                  make(global_value("RegExp"), [v("Cut chosen surfaces"), v("")]),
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
                    v("Restore originals to revise cut"),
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
          "production UI protects unapplied edits, repeated requests and failures; cut, recipe reopen and restore enable a revised cut",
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
            @host.checked(() => put(el(v("cut-axis")), "value", v("x")))
            |> ignore
            @host.checked(() => put(el(v("cut-position")), "value", v("30")))
            |> ignore
            @host.checked(() => put(el(v("cut-keep")), "value", v("positive")))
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
                              call(url, "endsWith", [v("/cut")])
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
                                      ("message", v("Cut unavailable")),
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
                                  "cutReferenceLayout",
                                ),
                                [input],
                              )
                            })
                            if truthy(mismatch) {
                              @host.checked(() => {
                                put(
                                  prop(next, "cut"),
                                  "parent_layout_sha256",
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
                                          prop(api_bindings, "dependency_11"),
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
                                          prop(api_bindings, "dependency_12"),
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
                  prop(prop(api_bindings, "dependency_7"), "runInNewContext"),
                  arguments,
                )
              })
            })
            |> ignore
            let event : V = obj([("preventDefault", v(fn() -> V { undef() }))])
            let mut submit : V = undef()
            submit = v(fn() -> V {
              return call(prop(el(v("cut-form")), "handlers"), "submit", [event])
            })
            let choose : V = v(fn() -> V {
              return call(prop(el(v("cut-targets")), "children"), "forEach", [
                v(fn(c : V) -> V {
                  return put(
                    c,
                    "selected",
                    call(sequence([v("housing"), v("discard")]), "includes", [
                      prop(c, "value"),
                    ]),
                  )
                }),
              ])
            })
            let document : V = v(fn(suffix : V) -> V {
              promise(() => {
                return call(global_value("JSON"), "parse", [
                  wait(() => {
                    call(
                      call(blobs, "get", [
                        prop(
                          call(prop(el(v("downloads")), "children"), "find", [
                            v(fn(c : V) -> V {
                              return call(prop(c, "download"), "endsWith", [
                                suffix,
                              ])
                            }),
                          ]),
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
            @host.checked(() => invoke(choose, [])) |> ignore
            wait(() => {
              call(prop(el(v("drawing-export")), "handlers"), "click", [])
            })
            |> ignore
            wait(() => call(prop(el(v("glb-export")), "handlers"), "click", []))
            |> ignore
            let old_links : V = prop(el(v("downloads")), "children")
            let drawing : V = prop(
              lookup(prop(el(v("drawing-download")), "children"), v(0)),
              "href",
            )
            let glb : V = prop(
              lookup(prop(el(v("glb-download")), "children"), v(0)),
              "href",
            )
            for mode in entries(sequence([v("fail"), v("mismatch")])) {
              @host.checked(() => {
                fail = v(same(mode, v("fail")))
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
                  [prop(el(v("downloads")), "children"), old_links],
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
            @host.checked(() => put(el(v("tx")), "value", v("11"))) |> ignore
            @host.checked(() => call(prop(el(v("tx")), "handlers"), "input", []))
            |> ignore
            let count : V = prop(calls, "length")
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("cut-controls")), "disabled"), v(true)],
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
            @host.checked(() => put(el(v("selected")), "value", v("housing")))
            |> ignore
            @host.checked(() => {
              call(prop(el(v("selected")), "handlers"), "change", [])
            })
            |> ignore
            @host.checked(() => invoke(choose, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("cut-controls")), "disabled"), v(false)],
              )
            })
            |> ignore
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
            let pending_count : V = prop(calls, "length")
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("cut-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("cut-restore")), "disabled"), v(false)],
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
                    v("Removed empty instances: discard"),
                    v(""),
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
                call(revoked, "includes", [drawing]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(revoked, "includes", [glb]),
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
            let saved : V = wait(() => invoke(document, [v(".layout.json")]))
            let recipe : V = wait(() => invoke(document, [v(".cut.json")]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [saved, prop(invoke(cut.val, []), "layout")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  recipe,
                  call(global_value("JSON"), "parse", [
                    prop(prop(invoke(cut.val, []), "exports"), "recipe"),
                  ]),
                ],
              )
            })
            |> ignore
            let links : V = prop(el(v("downloads")), "children")
            @host.checked(() => {
              call(prop(el(v("cut-targets")), "children"), "forEach", [
                v(fn(c : V) -> V { return put(c, "selected", v(false)) }),
              ])
            })
            |> ignore
            let empty_count : V = prop(calls, "length")
            wait(() => invoke(submit, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), empty_count],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("downloads")), "children"), links],
              )
            })
            |> ignore
            wait(() => call(prop(el(v("cut-restore")), "handlers"), "click", []))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("cut-restore")), "disabled"), v(true)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => invoke(document, [v(".layout.json")])),
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "composeReferenceLayout",
                    ),
                    [layout.val],
                  ),
                  "layout",
                ),
              ],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(prop(el(v("cut-targets")), "selectedOptions"), "map", [
                    v(fn(c : V) -> V { return prop(c, "value") }),
                  ]),
                  sequence([v("housing"), v("discard")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("cut-position")), "value"), v("30")],
              )
            })
            |> ignore
            @host.checked(() => put(el(v("cut-position")), "value", v("20")))
            |> ignore
            wait(() => invoke(submit, [])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              lookup(
                prop(
                  prop(
                    lookup(
                      prop(
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_9"),
                            "composeReferenceLayout",
                          ),
                          [wait(() => invoke(document, [v(".layout.json")]))],
                        ),
                        "parts",
                      ),
                      v(0),
                    ),
                    "bounds",
                  ),
                  "min",
                ),
                v(0),
              ),
              v(20),
            ])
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
                            call(global_value("JSON"), "stringify", [recipe])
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
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => invoke(document, [v(".layout.json")])), saved],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("cut-restore")), "disabled"), v(false)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(el(v("status")), "textContent"),
                  make(global_value("RegExp"), [v("recipe reopened"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(prop(el(v("edit-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("cut-restore")), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(
                  !truthy(
                    call(prop(el(v("downloads")), "children"), "some", [
                      v(fn(c : V) -> V {
                        return call(prop(c, "download"), "endsWith", [
                          v(".cut.json"),
                        ])
                      }),
                    ]),
                  ),
                ),
              ])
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
                      prop(api_bindings, "dependency_11"),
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
            while truthy(v(!truthy(prop(el(v("cut-controls")), "disabled")))) {
              wait(() => call(prop(el(v("remove")), "handlers"), "click", []))
              |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(el(v("cut-targets")), "children"), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("cut-restore")), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(el(v("downloads")), "children"), "length"), v(0)],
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
