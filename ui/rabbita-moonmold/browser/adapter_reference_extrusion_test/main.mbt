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
let recipe : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
let cross : Ref[V] = Ref(undef())

///|
fn geometry_oracle(result_value : V, area : V, height : V) -> V {
  let edges : V = make(global_value("Map"), [])
  let mut volume : V = v(0)
  let mut top_area : V = v(0)
  let mut bottom_area : V = v(0)
  for
    element_1495 in entries(
      call(prop(result_value, "triangles"), "entries", []),
    ) {
    let group_1495 : V = element_1495
    let index : V = opt(group_1495, "0")
    let face : V = opt(group_1495, "1")
    let group_1552 : V = call(face, "map", [
      v(fn(i : V) -> V { return lookup(prop(result_value, "vertices"), i) }),
    ])
    let a : V = opt(group_1552, "0")
    let b : V = opt(group_1552, "1")
    let c : V = opt(group_1552, "2")
    let normal : V = invoke(cross.val, [
      call(b, "map", [
        v(fn(v_value : V, i : V) -> V {
          return v(number(v_value) - number(lookup(a, i)))
        }),
      ]),
      call(c, "map", [
        v(fn(v_value : V, i : V) -> V {
          return v(number(v_value) - number(lookup(a, i)))
        }),
      ]),
    ])
    call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
      v(
        number(
          call(
            global_value("Math"),
            "hypot",
            spread([v(call(global_value("Array"), "from", [normal]))]).cast(),
          ),
        ) >
        0.0,
      ),
    ])
    |> ignore
    let group_1721 : V = call(sequence([a, b, c]), "map", [
      v(fn(p : V) -> V {
        return call(p, "map", [
          v(fn(v_value : V, i : V) -> V {
            return v(
              number(v_value) -
              number(lookup(lookup(prop(result_value, "vertices"), v(0)), i)),
            )
          }),
        ])
      }),
    ])
    let va : V = opt(group_1721, "0")
    let vb : V = opt(group_1721, "1")
    let vc : V = opt(group_1721, "2")
    ({
      volume = combine(
        volume,
        v(
          number(
            call(va, "reduce", [
              v(fn(sum : V, v_value : V, i : V) -> V {
                return combine(
                  sum,
                  v(
                    number(v_value) *
                    number(lookup(invoke(cross.val, [vb, vc]), i)),
                  ),
                )
              }),
              v(0),
            ]),
          ) /
          6.0,
        ),
      )
      volume
    })
    |> ignore
    let lineage : V = lookup(
      prop(prop(result_value, "extrusion"), "triangle_lineage"),
      index,
    )
    if truthy(v(same(prop(lineage, "kind"), v("top")))) {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(number(lookup(normal, v(2))) > 0.0),
      ])
      |> ignore
      ({
        top_area = combine(top_area, v(number(lookup(normal, v(2))) / 2.0))
        top_area
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        call(sequence([a, b, c]), "every", [
          v(fn(p : V) -> V { return v(same(lookup(p, v(2)), height)) }),
        ]),
      ])
      |> ignore
    } else if truthy(v(same(prop(lineage, "kind"), v("bottom")))) {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(number(lookup(normal, v(2))) < 0.0),
      ])
      |> ignore
      ({
        bottom_area = v(
          number(bottom_area) - number(v(number(lookup(normal, v(2))) / 2.0)),
        )
        bottom_area
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        call(sequence([a, b, c]), "every", [
          v(fn(p : V) -> V { return v(same(lookup(p, v(2)), v(0))) }),
        ]),
      ])
      |> ignore
    } else {
      let group_2242 : V = call(prop(lineage, "profile_edge"), "map", [
        v(fn(i : V) -> V { return lookup(prop(result_value, "vertices"), i) }),
      ])
      let start : V = opt(group_2242, "0")
      let end : V = opt(group_2242, "1")
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(lookup(normal, v(0))) *
          (number(lookup(end, v(1))) - number(lookup(start, v(1)))) -
          number(lookup(normal, v(1))) *
          (number(lookup(end, v(0))) - number(lookup(start, v(0)))) >
          0.0,
        ),
        v("side points outward from CCW boundary"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(same(lookup(normal, v(2)), v(0))),
      ])
      |> ignore
    }
    for j = v(0); truthy(v(number(j) < 3.0)); j = v(number(j) + 1.0) {
      let x : V = lookup(face, j)
      let y : V = lookup(face, v(number(combine(j, v(1))).mod(3.0)))
      let key : V = call(
        sequence([
          call(global_value("Math"), "min", [x, y]),
          call(global_value("Math"), "max", [x, y]),
        ]),
        "join",
        [v(",")],
      )
      if truthy(v(!truthy(call(edges, "has", [key])))) {
        call(edges, "set", [key, sequence([])]) |> ignore
      }
      call(call(edges, "get", [key]), "push", [
        if truthy(v(number(x) < number(y))) {
          v(1)
        } else {
          v(-1.0)
        },
      ])
      |> ignore
    }
  }
  for uses in entries(call(edges, "values", [])) {
    call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
      prop(uses, "length"),
      v(2),
      v("closed indexed mesh"),
    ])
    |> ignore
    call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
      combine(lookup(uses, v(0)), lookup(uses, v(1))),
      v(0),
      v("consistent directed edges"),
    ])
    |> ignore
  }
  invoke(near.val, [top_area, area]) |> ignore
  invoke(near.val, [bottom_area, area]) |> ignore
  invoke(near.val, [volume, v(number(area) * number(height))]) |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = @host.checked(() => {
      make(global_value("URL"), [
        v("../fixtures/reference-extrusion.profile.json"),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    recipe.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          fixture.val,
          v("utf8"),
        ])
      }),
    ])
    root.val = @host.checked(() => {
      coalesce(
        prop(
          prop(global_value("process"), "env"),
          "MOONMOLD_EXTRUSION_TEST_ROOT",
        ),
        () => {
          call(prop(prop(api_bindings, "dependency_6"), "default"), "join", [
            invoke(prop(prop(api_bindings, "dependency_5"), "tmpdir"), []),
            v("moonmold-extrusion-tests"),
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
    near.val = v(fn(actual : V, expected : V) -> V {
      return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              v(number(actual) - number(expected)),
            ]),
          ) <=
          1.0e-9 *
          number(
            call(global_value("Math"), "max", [
              v(1),
              call(global_value("Math"), "abs", [expected]),
            ]),
          ),
        ),
        v(string(actual) + " != " + string(expected)),
      ])
    })
    cross.val = v(fn(a : V, b : V) -> V {
      return sequence([
        v(
          number(lookup(a, v(1))) * number(lookup(b, v(2))) -
          number(lookup(a, v(2))) * number(lookup(b, v(1))),
        ),
        v(
          number(lookup(a, v(2))) * number(lookup(b, v(0))) -
          number(lookup(a, v(0))) * number(lookup(b, v(2))),
        ),
        v(
          number(lookup(a, v(0))) * number(lookup(b, v(1))) -
          number(lookup(a, v(1))) * number(lookup(b, v(0))),
        ),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "concave profile becomes capped geometry with outward normals and exact editable lineage",
        ),
        v(fn() -> V {
          let original : V = invoke(global_value("structuredClone"), [
            recipe.val,
          ])
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [recipe.val],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [recipe.val, original],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(result_value, "bounds"),
              obj([
                ("min", sequence([v(0), v(0), v(0)])),
                ("max", sequence([v(40), v(30), v(8)])),
                ("size", sequence([v(40), v(30), v(8)])),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "vertex_count"),
            v(12),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "triangle_count"),
            v(20),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "extrusion"), "profile_area_mm2"),
            v(700),
          ])
          |> ignore
          geometry_oracle(result_value, v(700), v(8)) |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "extrusion"), "recipe_sha256"),
            call(
              call(
                invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
                  v("sha256"),
                ]),
                "update",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_8"), "canonicalJson"),
                    [recipe.val],
                  ),
                ],
              ),
              "digest",
              [v("hex")],
            ),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "extrusion"), "layout_sha256"),
            prop(result_value, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "extrusion"), "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(global_value("JSON"), "parse", [
                prop(prop(result_value, "exports"), "recipe"),
              ]),
              recipe.val,
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(
              prop(
                lookup(prop(prop(result_value, "layout"), "instances"), v(0)),
                "source",
              ),
              "text",
            ),
            make(global_value("RegExp"), [
              prop(prop(result_value, "extrusion"), "recipe_sha256"),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "extrusion"), "physical_authority"),
            v(false),
          ])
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
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "clockwise input retains authored point order in recipe and normalizes output winding",
        ),
        v(fn() -> V {
          let cw : V = merge([
            obj([]),
            recipe.val,
            obj([
              (
                "vertices",
                call(
                  sequence(
                    spread([
                      v(
                        call(global_value("Array"), "from", [
                          prop(recipe.val, "vertices"),
                        ]),
                      ),
                    ]).cast(),
                  ),
                  "reverse",
                  [],
                ),
              ),
            ]),
          ])
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [cw],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "extrusion"), "source_winding"),
            v("clockwise"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(prop(result_value, "extrusion"), "recipe"), "vertices"),
              prop(cw, "vertices"),
            ],
          )
          |> ignore
          geometry_oracle(result_value, v(700), v(8)) |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              result_value,
              invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "extrudeReferenceProfile",
                ),
                [
                  call(global_value("JSON"), "parse", [
                    prop(prop(result_value, "exports"), "recipe"),
                  ]),
                ],
              ),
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
        v("deep U-shaped concavity does not get filled by a naive triangle fan"),
        v(fn() -> V {
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [
              merge([
                obj([]),
                recipe.val,
                obj([
                  (
                    "vertices",
                    sequence([
                      sequence([v(0), v(0)]),
                      sequence([v(8), v(0)]),
                      sequence([v(8), v(8)]),
                      sequence([v(6), v(8)]),
                      sequence([v(6), v(2)]),
                      sequence([v(2), v(2)]),
                      sequence([v(2), v(8)]),
                      sequence([v(0), v(8)]),
                    ]),
                  ),
                  ("height", v(3)),
                ]),
              ]),
            ],
          )
          geometry_oracle(result_value, v(40), v(3)) |> ignore
          for
            element_4741 in entries(
              call(prop(result_value, "triangles"), "entries", []),
            ) {
            let group_4741 : V = element_4741
            let i : V = opt(group_4741, "0")
            let face : V = opt(group_4741, "1")
            if truthy(
                v(
                  same(
                    prop(
                      lookup(
                        prop(
                          prop(result_value, "extrusion"),
                          "triangle_lineage",
                        ),
                        i,
                      ),
                      "kind",
                    ),
                    v("top"),
                  ),
                ),
              ) {
              let center : V = call(sequence([v(0), v(1)]), "map", [
                v(fn(a : V) -> V {
                  return v(
                    number(
                      call(face, "reduce", [
                        v(fn(sum : V, v_value : V) -> V {
                          return combine(
                            sum,
                            lookup(
                              lookup(prop(result_value, "vertices"), v_value),
                              a,
                            ),
                          )
                        }),
                        v(0),
                      ]),
                    ) /
                    3.0,
                  )
                }),
              ])
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(
                  !truthy(
                    then_value(
                      then_value(v(number(lookup(center, v(0))) > 2.0), () => {
                        v(number(lookup(center, v(0))) < 6.0)
                      }),
                      () => v(number(lookup(center, v(1))) > 2.0),
                    ),
                  ),
                ),
                v("cap centroid cannot lie in the U opening"),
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
          "all explicit unit choices scale XY and height consistently and edited height rebuilds from the profile",
        ),
        v(fn() -> V {
          for
            element_5190 in entries(
              call(global_value("Object"), "entries", [
                obj([
                  ("mm", v(1)),
                  ("cm", v(10)),
                  ("m", v(1000)),
                  ("in", v(25.4)),
                ]),
              ]),
            ) {
            let group_5190 : V = element_5190
            let units : V = opt(group_5190, "0")
            let factor : V = opt(group_5190, "1")
            let result_value : V = invoke(
              prop(
                prop(api_bindings, "dependency_7"),
                "extrudeReferenceProfile",
              ),
              [merge([obj([]), recipe.val, obj([("units", units)])])],
            )
            geometry_oracle(
              result_value,
              v(700.0 * number(factor) * number(factor)),
              v(8.0 * number(factor)),
            )
            |> ignore
            invoke(near.val, [
              lookup(prop(prop(result_value, "bounds"), "size"), v(0)),
              v(40.0 * number(factor)),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(prop(result_value, "extrusion"), "recipe"), "units"),
              units,
            ])
            |> ignore
          }
          let first : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [recipe.val],
          )
          let edited : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [
              merge([
                obj([]),
                call(global_value("JSON"), "parse", [
                  prop(prop(first, "exports"), "recipe"),
                ]),
                obj([("height", v(12))]),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(first, "geometry_sha256"), prop(edited, "geometry_sha256")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(prop(first, "extrusion"), "recipe_sha256"),
              prop(prop(edited, "extrusion"), "recipe_sha256"),
            ],
          )
          |> ignore
          geometry_oracle(edited, v(700), v(12)) |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(prop(first, "extrusion"), "recipe"), recipe.val],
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
          "triangle, maximum point ring, translated profile and minimum height remain nondegenerate",
        ),
        v(fn() -> V {
          let triangle : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [
              merge([
                obj([]),
                recipe.val,
                obj([
                  (
                    "vertices",
                    sequence([
                      sequence([v(0), v(0)]),
                      sequence([v(5), v(0)]),
                      sequence([v(0), v(4)]),
                    ]),
                  ),
                  ("height", v(0.000001)),
                ]),
              ]),
            ],
          )
          geometry_oracle(triangle, v(10), v(0.000001)) |> ignore
          let vertices : V = call(global_value("Array"), "from", [
            obj([("length", v(128))]),
            v(fn(__value : V, i : V) -> V {
              return sequence([
                v(
                  number(
                    call(global_value("Math"), "cos", [
                      v(
                        number(i) *
                        number(prop(global_value("Math"), "PI")) /
                        64.0,
                      ),
                    ]),
                  ) *
                  100.0,
                ),
                v(
                  number(
                    call(global_value("Math"), "sin", [
                      v(
                        number(i) *
                        number(prop(global_value("Math"), "PI")) /
                        64.0,
                      ),
                    ]),
                  ) *
                  100.0,
                ),
              ])
            }),
          ])
          let maximum : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [merge([obj([]), recipe.val, obj([("vertices", vertices)])])],
          )
          geometry_oracle(
            maximum,
            v(
              64.0 *
              10000.0 *
              number(
                call(global_value("Math"), "sin", [
                  v(number(prop(global_value("Math"), "PI")) / 64.0),
                ]),
              ),
            ),
            v(8),
          )
          |> ignore
          let translated : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [
              merge([
                obj([]),
                recipe.val,
                obj([
                  (
                    "vertices",
                    call(prop(recipe.val, "vertices"), "map", [
                      v(fn(arg_0 : V) -> V {
                        let group_6464 : V = arg_0
                        let x : V = opt(group_6464, "0")
                        let y : V = opt(group_6464, "1")
                        return sequence([
                          combine(x, v(900000)),
                          v(number(y) - 900000.0),
                        ])
                      }),
                    ]),
                  ),
                ]),
              ]),
            ],
          )
          geometry_oracle(translated, v(700), v(8)) |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "unsupported schema, ambiguous units/frame and nonfinite or out-of-range dimensions reject",
        ),
        v(fn() -> V {
          for
            patch in entries(
              sequence([
                obj([("contract_id", v("other"))]),
                obj([("script", v("print(1)"))]),
                obj([("name", v("../file"))]),
                obj([("units", absent)]),
                obj([("units", v("meters"))]),
                obj([("coordinate_frame", v("y-up"))]),
                obj([("height", v(0))]),
                obj([("height", v(-1.0))]),
                obj([("height", v("8"))]),
                obj([("height", global_value("Infinity"))]),
                obj([("height", global_value("NaN"))]),
                obj([("height", v(10000000))]),
                obj([("height", v(1.0e-8))]),
                obj([("vertices", sequence([]))]),
                obj([
                  (
                    "vertices",
                    sequence([
                      sequence([v(0), v(0), v(0)]),
                      sequence([v(1), v(0)]),
                      sequence([v(0), v(1)]),
                    ]),
                  ),
                ]),
                obj([
                  (
                    "vertices",
                    sequence([
                      sequence([v(0), v(0)]),
                      sequence([global_value("Infinity"), v(1)]),
                      sequence([v(2), v(0)]),
                    ]),
                  ),
                ]),
                obj([
                  (
                    "vertices",
                    sequence([
                      sequence([v(0), v(0)]),
                      sequence([combine(v(1000000), v(1)), v(1)]),
                      sequence([v(2), v(0)]),
                    ]),
                  ),
                ]),
                obj([
                  (
                    "vertices",
                    call(invoke(global_value("Array"), [v(129)]), "fill", [
                      sequence([v(0), v(0)]),
                    ]),
                  ),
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
                      "extrudeReferenceProfile",
                    ),
                    [merge([obj([]), recipe.val, obj([]), patch, obj([])])],
                  )
                }),
                v(fn(error_value : V) -> V {
                  return v(
                    same(
                      prop(error_value, "code"),
                      v("invalid-reference-extrusion"),
                    ),
                  )
                }),
              ],
            )
            |> ignore
          }
          for
            field in entries(call(global_value("Object"), "keys", [recipe.val])) {
            let incomplete : V = merge([obj([]), recipe.val, obj([])])
            call(global_value("Reflect"), "deleteProperty", [
              incomplete,
              v(string(field)),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "extrudeReferenceProfile",
                    ),
                    [incomplete],
                  )
                }),
              ],
            )
            |> ignore
          }
          for invalid in entries(sequence([absent, sequence([]), v("recipe")])) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "extrudeReferenceProfile",
                    ),
                    [invalid],
                  )
                }),
              ],
            )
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
          "crossings, nonadjacent touches, closing repetition, collinear and near-collinear corners reject",
        ),
        v(fn() -> V {
          for
            vertices in entries(
              sequence([
                sequence([
                  sequence([v(0), v(0)]),
                  sequence([v(4), v(4)]),
                  sequence([v(0), v(4)]),
                  sequence([v(4), v(0)]),
                ]),
                sequence([
                  sequence([v(0), v(0)]),
                  sequence([v(4), v(0)]),
                  sequence([v(4), v(4)]),
                  sequence([v(2), v(0)]),
                  sequence([v(0), v(4)]),
                ]),
                sequence([
                  sequence([v(0), v(0)]),
                  sequence([v(4), v(0)]),
                  sequence([v(4), v(4)]),
                  sequence([v(0), v(0)]),
                ]),
                sequence([
                  sequence([v(0), v(0)]),
                  sequence([v(2), v(0)]),
                  sequence([v(4), v(0)]),
                  sequence([v(4), v(4)]),
                  sequence([v(0), v(4)]),
                ]),
                sequence([
                  sequence([v(0), v(0)]),
                  sequence([v(2), v(1.0e-14)]),
                  sequence([v(4), v(0)]),
                  sequence([v(4), v(4)]),
                  sequence([v(0), v(4)]),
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
                      "extrudeReferenceProfile",
                    ),
                    [
                      merge([obj([]), recipe.val, obj([("vertices", vertices)])]),
                    ],
                  )
                }),
                make(global_value("RegExp"), [
                  v("intersect|touch|Repeated|Collinear"),
                  v(""),
                ]),
              ],
            )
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
          "strict shallow crossings are rejected even inside the scale-relative orientation band",
        ),
        v(fn() -> V {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "extrudeReferenceProfile",
                ),
                [
                  merge([
                    obj([]),
                    recipe.val,
                    obj([
                      (
                        "vertices",
                        sequence([
                          sequence([v(-1.0), v(0)]),
                          sequence([v(1), v(0)]),
                          sequence([v(1000000), v(1000000)]),
                          sequence([v(0), v(-0.0001)]),
                          sequence([v(0), v(0.0001)]),
                          sequence([v(-1000000.0), v(1000000)]),
                        ]),
                      ),
                    ]),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("edges intersect"), v("")]),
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
          "OBJ, STL, layout and existing volume, GLB and drawing consumers use the emitted geometry",
        ),
        v(fn() -> V {
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [recipe.val],
          )
          let layout : V = call(global_value("JSON"), "parse", [
            prop(prop(result_value, "exports"), "layout"),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_10"),
                  "composeReferenceLayout",
                ),
                [layout],
              ),
              "geometry_sha256",
            ),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          for input_format in entries(sequence([v("obj"), v("stl")])) {
            let imported : V = invoke(
              prop(prop(api_bindings, "dependency_9"), "importReferenceMesh"),
              [
                obj([
                  ("input_format", input_format),
                  ("units", v("mm")),
                  ("text", lookup(prop(result_value, "exports"), input_format)),
                ]),
              ],
            )
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [prop(imported, "bounds"), prop(result_value, "bounds")],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(imported, "triangle_count"),
              prop(result_value, "triangle_count"),
            ])
            |> ignore
          }
          let volume : V = invoke(
            prop(prop(api_bindings, "dependency_11"), "measureReferenceVolume"),
            [
              obj([
                ("layout", layout),
                ("instance_ids", sequence([prop(recipe.val, "name")])),
              ]),
            ],
          )
          invoke(near.val, [prop(volume, "shell_sum_volume_mm3"), v(5600)])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(
                prop(lookup(prop(volume, "parts"), v(0)), "components"),
                v(0),
              ),
              "winding",
            ),
            v("positive"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(volume, "parts"), v(0)), "topology"),
              obj([
                ("boundary_edges", v(0)),
                ("nonmanifold_edges", v(0)),
                ("inconsistent_edges", v(0)),
                (
                  "matching",
                  v(
                    "exact-placed-coordinate-edges; no tolerance or source repair",
                  ),
                ),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(
              invoke(
                prop(
                  prop(api_bindings, "dependency_13"),
                  "exportReferenceLayoutGlb",
                ),
                [layout],
              ),
              "readUInt32LE",
              [v(0)],
            ),
            v(1179937895.0),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_12"),
                    "drawReferenceLayout",
                  ),
                  [layout],
                ),
                "exports",
              ),
              "svg",
            ),
            make(global_value("RegExp"), [v("<svg"), v("")]),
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
          "actual CLI creates new portable files, reopens profile and refuses overwrites/malformed UTF-8",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [root.val, v("cli-")],
                ),
              ])
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-extrude.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let run : V = v(fn(args : V) -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_4"), "spawnSync"),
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
              let file : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [dir, format],
                )
              })
              let execution : V = @host.checked(() => {
                invoke(run, [
                  sequence([
                    v("--input"),
                    prop(fixture.val, "pathname"),
                    v("--format"),
                    format,
                    v("--output"),
                    file,
                  ]),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(execution, "status"), v(0), prop(execution, "stderr")],
                )
              })
              |> ignore
              let text : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  file,
                  v("utf8"),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "ok",
                  [v(scalar(text, "length") > 0.0)],
                )
              })
              |> ignore
              if truthy(v(same(format, v("recipe")))) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "deepEqual",
                    [
                      prop(
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_7"),
                            "extrudeReferenceProfile",
                          ),
                          [call(global_value("JSON"), "parse", [text])],
                        ),
                        "geometry_sha256",
                      ),
                      prop(
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_7"),
                            "extrudeReferenceProfile",
                          ),
                          [recipe.val],
                        ),
                        "geometry_sha256",
                      ),
                    ],
                  )
                })
                |> ignore
              }
              if truthy(
                  @host.checked(() => {
                    call(sequence([v("obj"), v("stl")]), "includes", [format])
                  }),
                ) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "deepEqual",
                    [
                      prop(
                        prop(
                          invoke(
                            prop(
                              prop(api_bindings, "dependency_9"),
                              "importReferenceMesh",
                            ),
                            [
                              obj([
                                ("input_format", format),
                                ("units", v("mm")),
                                ("text", text),
                              ]),
                            ],
                          ),
                          "bounds",
                        ),
                        "size",
                      ),
                      sequence([v(40), v(30), v(8)]),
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
                        sequence([
                          v("--input"),
                          prop(fixture.val, "pathname"),
                          v("--format"),
                          format,
                          v("--output"),
                          file,
                        ]),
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
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [file, v("utf8")],
                    )
                  }),
                  text,
                ],
              )
              |> ignore
            }
            let bad : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [dir, v("invalid.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                bad,
                call(global_value("Buffer"), "from", [sequence([v(255)])]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(invoke(run, [sequence([v("--input"), bad])]), "status"),
                  v(1),
                ],
              )
            })
            |> ignore
            let large : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [dir, v("large.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                large,
                call(v(" "), "repeat", [v(32001)]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(invoke(run, [sequence([v("--input"), large])]), "stderr"),
                  make(global_value("RegExp"), [v("32000"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(invoke(run, [sequence([v("--input"), dir])]), "status"),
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
                      sequence([
                        v("--input"),
                        prop(fixture.val, "pathname"),
                        v("--format"),
                        v("gcode"),
                      ]),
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
          "operator serves the usable page, accepts profile and rejects invalid/oversized requests over real HTTP",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let workspace_root : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [root.val, v("http-")],
                ),
              ])
            })
            let server : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_14"),
                  "createOperatorServer",
                ),
                [obj([("workspaceRoot", workspace_root)])],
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
            let page : V = wait(() => {
              invoke(global_value("fetch"), [
                combine(base, v("/reference-profile")),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(page, "status"), v(200)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              wait(() => call(page, "text", [])),
              make(global_value("RegExp"), [v("Build reference mesh"), v("")]),
            ])
            |> ignore
            let call_value : V = v(fn(body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, v("/api/reference-profile/extrude")),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("content-type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [body])),
                ]),
              ])
            })
            let response : V = wait(() => invoke(call_value, [recipe.val]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(response, "status"), v(200)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => call(response, "json", [])), "geometry_sha256"),
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "extrudeReferenceProfile",
                  ),
                  [recipe.val],
                ),
                "geometry_sha256",
              ),
            ])
            |> ignore
            let bad : V = wait(() => {
              invoke(call_value, [
                merge([obj([]), recipe.val, obj([("height", v(-1.0))])]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(bad, "status"), v(400)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(wait(() => call(bad, "json", [])), "message"),
              make(global_value("RegExp"), [v("height"), v("")]),
            ])
            |> ignore
            let oversized : V = wait(() => {
              invoke(call_value, [
                merge([
                  obj([]),
                  recipe.val,
                  obj([("padding", call(v("x"), "repeat", [v(32000)]))]),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(oversized, "status"), v(400)],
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
