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
  fallback,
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
let plate : Ref[V] = Ref(undef())

///|
let bracket : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
let cross : Ref[V] = Ref(undef())

///|
fn inside(p : V, ring : V) -> V {
  let mut hit : V = v(false)
  for i = @host.v(0), j = @host.v(@host.scalar(ring, "length") - 1.0)
      @host.number(i) < @host.scalar(ring, "length")
      i = @host.v(@host.number(i) + 1.0), j = i {
    let a : V = lookup(ring, i)
    let b : V = lookup(ring, j)
    if truthy(
        then_value(
          v(
            !same(
              v(number(lookup(a, v(1))) > number(lookup(p, v(1)))),
              v(number(lookup(b, v(1))) > number(lookup(p, v(1)))),
            ),
          ),
          () => {
            v(
              number(lookup(p, v(0))) <
              number(
                combine(
                  v(
                    (number(lookup(b, v(0))) - number(lookup(a, v(0)))) *
                    (number(lookup(p, v(1))) - number(lookup(a, v(1)))) /
                    (number(lookup(b, v(1))) - number(lookup(a, v(1)))),
                  ),
                  lookup(a, v(0)),
                ),
              ),
            )
          },
        ),
      ) {
      ({
        hit = v(!truthy(hit))
        hit
      })
      |> ignore
    }
  }
  return hit
}

///|
fn oracle(result_value : V, expected_area : V, expected_height : V) -> V {
  let recipe : V = prop(prop(result_value, "extrusion"), "recipe")
  let factor : V = lookup(
    obj([("mm", v(1)), ("cm", v(10)), ("m", v(1000)), ("in", v(25.4))]),
    prop(recipe, "units"),
  )
  let outer : V = call(prop(recipe, "vertices"), "map", [
    v(fn(p : V) -> V {
      return call(p, "map", [
        v(fn(n : V) -> V { return v(number(n) * number(factor)) }),
      ])
    }),
  ])
  let holes : V = call(
    coalesce(prop(recipe, "cutouts"), () => {
      if truthy(prop(recipe, "cutout")) {
        sequence([prop(recipe, "cutout")])
      } else {
        sequence([])
      }
    }),
    "map",
    [
      v(fn(ring : V) -> V {
        return call(ring, "map", [
          v(fn(p : V) -> V {
            return call(p, "map", [
              v(fn(n : V) -> V { return v(number(n) * number(factor)) }),
            ])
          }),
        ])
      }),
    ],
  )
  let edges : V = make(global_value("Map"), [])
  let mut top : V = v(0)
  let mut bottom : V = v(0)
  let mut volume : V = v(0)
  let mut inner_wall_triangles : V = v(0)
  for
    element_2369 in entries(
      call(prop(result_value, "triangles"), "entries", []),
    ) {
    let group_2369 : V = element_2369
    let index : V = opt(group_2369, "0")
    let face : V = opt(group_2369, "1")
    let group_2426 : V = call(face, "map", [
      v(fn(i : V) -> V { return lookup(prop(result_value, "vertices"), i) }),
    ])
    let a : V = opt(group_2426, "0")
    let b : V = opt(group_2426, "1")
    let c : V = opt(group_2426, "2")
    let normal : V = invoke(cross.val, [
      call(b, "map", [
        v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(a, i))) }),
      ]),
      call(c, "map", [
        v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(a, i))) }),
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
    let relative : V = call(sequence([a, b, c]), "map", [
      v(fn(p : V) -> V {
        return call(p, "map", [
          v(fn(n : V, i : V) -> V {
            return v(
              number(n) -
              number(lookup(lookup(prop(result_value, "vertices"), v(0)), i)),
            )
          }),
        ])
      }),
    ])
    ({
      volume = combine(
        volume,
        v(
          number(
            call(lookup(relative, v(0)), "reduce", [
              v(fn(sum : V, n : V, i : V) -> V {
                return combine(
                  sum,
                  v(
                    number(n) *
                    number(
                      lookup(
                        invoke(cross.val, [
                          lookup(relative, v(1)),
                          lookup(relative, v(2)),
                        ]),
                        i,
                      ),
                    ),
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
    if truthy(
        fallback(v(same(prop(lineage, "kind"), v("top"))), () => {
          v(same(prop(lineage, "kind"), v("bottom")))
        }),
      ) {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        if truthy(v(same(prop(lineage, "kind"), v("top")))) {
          v(number(lookup(normal, v(2))) > 0.0)
        } else {
          v(number(lookup(normal, v(2))) < 0.0)
        },
      ])
      |> ignore
      if truthy(v(same(prop(lineage, "kind"), v("top")))) {
        ({
          top = combine(top, v(number(lookup(normal, v(2))) / 2.0))
          top
        })
        |> ignore
      } else {
        ({
          bottom = v(
            number(bottom) - number(v(number(lookup(normal, v(2))) / 2.0)),
          )
          bottom
        })
        |> ignore
      }
      let center : V = call(sequence([v(0), v(1)]), "map", [
        v(fn(axis : V) -> V {
          return v(
            number(
              combine(
                combine(lookup(a, axis), lookup(b, axis)),
                lookup(c, axis),
              ),
            ) /
            3.0,
          )
        }),
      ])
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        inside(center, outer),
        v("cap lies inside outer outline"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        call(holes, "every", [
          v(fn(hole : V) -> V { return v(!truthy(inside(center, hole))) }),
        ]),
        v("cap never fills an opening"),
      ])
      |> ignore
    } else {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(same(lookup(normal, v(2)), v(0))),
      ])
      |> ignore
      let group_3365 : V = call(prop(lineage, "profile_edge"), "map", [
        v(fn(i : V) -> V { return lookup(prop(result_value, "vertices"), i) }),
      ])
      let start : V = opt(group_3365, "0")
      let end : V = opt(group_3365, "1")
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(lookup(normal, v(0))) *
          (number(lookup(end, v(1))) - number(lookup(start, v(1)))) -
          number(lookup(normal, v(1))) *
          (number(lookup(end, v(0))) - number(lookup(start, v(0)))) >
          0.0,
        ),
      ])
      |> ignore
      if truthy(v(same(prop(lineage, "ring"), v("cutout")))) {
        ({
          let prior = inner_wall_triangles
          ({
            inner_wall_triangles = combine(inner_wall_triangles, v(1))
            inner_wall_triangles
          })
          |> ignore
          prior
        })
        |> ignore
      }
    }
    for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
      let a : V = lookup(face, i)
      let b : V = lookup(face, v(number(combine(i, v(1))).mod(3.0)))
      let key : V = call(
        sequence([
          call(global_value("Math"), "min", [a, b]),
          call(global_value("Math"), "max", [a, b]),
        ]),
        "join",
        [v(",")],
      )
      if truthy(v(!truthy(call(edges, "has", [key])))) {
        call(edges, "set", [key, sequence([])]) |> ignore
      }
      call(call(edges, "get", [key]), "push", [
        if truthy(v(number(a) < number(b))) {
          v(1)
        } else {
          v(-1.0)
        },
      ])
      |> ignore
    }
  }
  for uses in entries(call(edges, "values", [])) {
    call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
      call(uses, "sort", []),
      sequence([v(-1.0), v(1)]),
      v("two opposite directed uses per mesh edge"),
    ])
    |> ignore
  }
  invoke(near.val, [top, expected_area]) |> ignore
  invoke(near.val, [bottom, expected_area]) |> ignore
  invoke(near.val, [volume, v(number(expected_area) * number(expected_height))])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    inner_wall_triangles,
    call(holes, "reduce", [
      v(fn(total : V, hole : V) -> V {
        return combine(total, v(scalar(hole, "length") * 2.0))
      }),
      v(0),
    ]),
  ])
  |> ignore
  invoke(near.val, [
    prop(prop(result_value, "extrusion"), "profile_area_mm2"),
    expected_area,
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    combine(
      v(
        number(prop(result_value, "vertex_count")) - number(prop(edges, "size")),
      ),
      prop(result_value, "triangle_count"),
    ),
    v(2.0 - scalar(holes, "length") * 2.0),
  ])
  |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = @host.checked(() => {
      make(global_value("URL"), [
        v("../fixtures/reference-cutout.profile.json"),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    plate.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          fixture.val,
          v("utf8"),
        ])
      }),
    ])
    bracket.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/reference-cutout-bracket.profile.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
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
    near.val = v(fn(value : V, expected : V) -> V {
      return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              v(number(value) - number(expected)),
            ]),
          ) <=
          number(
            call(global_value("Math"), "max", [
              v(1),
              call(global_value("Math"), "abs", [expected]),
            ]),
          ) *
          1.0e-8,
        ),
        v(string(value) + " != " + string(expected)),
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
          "v3 exports a closed plate with separately editable openings and exact cutout areas",
        ),
        v(fn() -> V {
          let group_4389 : V = plate.val
          let _cutout : V = prop(group_4389, "cutout")
          let base : V = without(group_4389, ["cutout"])
          let cutouts : V = sequence([
            sequence([
              sequence([v(2), v(2)]),
              sequence([v(8), v(2)]),
              sequence([v(8), v(5)]),
              sequence([v(2), v(5)]),
            ]),
            sequence([
              sequence([v(12), v(17)]),
              sequence([v(19), v(17)]),
              sequence([v(19), v(23)]),
              sequence([v(12), v(23)]),
            ]),
            sequence([
              sequence([v(25), v(5)]),
              sequence([v(35), v(5)]),
              sequence([v(35), v(20)]),
              sequence([v(25), v(20)]),
            ]),
          ])
          let input : V = merge([
            obj([]),
            base,
            obj([
              (
                "contract_id",
                prop(
                  prop(api_bindings, "dependency_7"),
                  "EXTRUSION_MULTI_CUTOUT_CONTRACT",
                ),
              ),
              ("cutouts", cutouts),
            ]),
          ])
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [input],
          )
          oracle(result_value, v(990), v(8)) |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "extrusion"), "cutout_areas_mm2"),
              sequence([v(18), v(42), v(150)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(global_value("JSON"), "parse", [
                prop(prop(result_value, "exports"), "recipe"),
              ]),
              input,
            ],
          )
          |> ignore
          for
            bad in entries(
              sequence([
                lookup(cutouts, v(0)),
                sequence([
                  sequence([v(3), v(3)]),
                  sequence([v(4), v(3)]),
                  sequence([v(4), v(4)]),
                  sequence([v(3), v(4)]),
                ]),
                sequence([
                  sequence([v(0), v(3)]),
                  sequence([v(4), v(3)]),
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
                      merge([
                        obj([]),
                        input,
                        obj([
                          (
                            "cutouts",
                            sequence(
                              spread([
                                v(
                                  call(global_value("Array"), "from", [cutouts]),
                                ),
                                sequence([bad]),
                              ]).cast(),
                            ),
                          ),
                        ]),
                      ]),
                    ],
                  )
                }),
                make(global_value("RegExp"), [
                  v("disjoint|Nested|strictly inside"),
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
          "v4 produces one closed shell and the exact volume of a retaining shoulder",
        ),
        v(fn() -> V {
          let recipe : V = obj([
            (
              "contract_id",
              prop(
                prop(api_bindings, "dependency_7"),
                "EXTRUSION_SHOULDER_CONTRACT",
              ),
            ),
            ("name", v("shouldered-test")),
            ("coordinate_frame", v("xy-z-up")),
            ("units", v("mm")),
            ("height", v(5)),
            ("shoulder_height", v(1)),
            (
              "vertices",
              sequence([
                sequence([v(-5.0), v(-4.0)]),
                sequence([v(5), v(-4.0)]),
                sequence([v(5), v(4)]),
                sequence([v(-5.0), v(4)]),
              ]),
            ),
            (
              "stem",
              sequence([
                sequence([v(-3.0), v(-2.0)]),
                sequence([v(-3.0), v(2)]),
                sequence([v(3), v(2)]),
                sequence([v(3), v(-2.0)]),
              ]),
            ),
          ])
          let mesh : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [recipe],
          )
          let report : V = invoke(
            prop(prop(api_bindings, "dependency_11"), "measureReferenceVolume"),
            [
              obj([
                ("layout", prop(mesh, "layout")),
                ("instance_ids", sequence([prop(recipe, "name")])),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(lookup(prop(report, "parts"), v(0)), "components"),
              "length",
            ),
            v(1),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(
                call(global_value("Object"), "values", [
                  prop(lookup(prop(report, "parts"), v(0)), "topology"),
                ]),
                "slice",
                [v(0), v(3)],
              ),
              sequence([v(0), v(0), v(0)]),
            ],
          )
          |> ignore
          invoke(near.val, [prop(report, "shell_sum_volume_mm3"), v(176)])
          |> ignore
          invoke(near.val, [
            prop(prop(mesh, "extrusion"), "profile_volume_mm3"),
            v(176),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(global_value("JSON"), "parse", [
                prop(prop(mesh, "exports"), "recipe"),
              ]),
              recipe,
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "extrudeReferenceProfile",
                ),
                [merge([obj([]), recipe, obj([("shoulder_height", v(5))])])],
              )
            }),
            make(global_value("RegExp"), [v("shoulder_height"), v("")]),
          ])
          |> ignore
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
                    recipe,
                    obj([("stem", prop(recipe, "vertices"))]),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("strictly inside"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "extrudeReferenceProfile",
                ),
                [merge([obj([]), recipe, obj([("cutouts", sequence([]))])])],
              )
            }),
            make(global_value("RegExp"), [v("Unexpected"), v("")]),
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
          "v2 plate retains an editable opening, net area, exact recipe lineage and outward inner walls",
        ),
        v(fn() -> V {
          let original : V = invoke(global_value("structuredClone"), [plate.val])
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [plate.val],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [plate.val, original],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "bounds"), "size"),
              sequence([v(40), v(30), v(8)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "vertex_count"),
            v(16),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "triangle_count"),
            v(32),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "extrusion"), "cap_triangle_count"),
            v(8),
          ])
          |> ignore
          oracle(result_value, v(1000), v(8)) |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "extrusion"), "outer_area_mm2"),
            v(1200),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "extrusion"), "cutout_area_mm2"),
            v(200),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "extrusion"), "contract_id"),
            v("moonmold.reference-profile-extrusion-report.v2"),
          ])
          |> ignore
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
                    [plate.val],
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
              prop(prop(result_value, "extrusion"), "profile_vertex_lineage"),
              call(sequence([v("outer"), v("cutout")]), "flatMap", [
                v(fn(ring : V) -> V {
                  return call(global_value("Array"), "from", [
                    obj([("length", v(4))]),
                    v(fn(__value : V, vertex_index : V) -> V {
                      return obj([
                        ("ring", ring),
                        ("vertex_index", vertex_index),
                      ])
                    }),
                  ])
                }),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(global_value("JSON"), "parse", [
                prop(prop(result_value, "exports"), "recipe"),
              ]),
              plate.val,
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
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
              result_value,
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
            prop(prop(result_value, "extrusion"), "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "extrusion"), "physical_authority"),
            v(false),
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
          "either ring winding and each cyclic start preserve net geometry and keep the authored order",
        ),
        v(fn() -> V {
          for reverse_outer in entries(sequence([v(false), v(true)])) {
            for reverse_hole in entries(sequence([v(false), v(true)])) {
              for start = v(0)
                  truthy(v(number(start) < 4.0))
                  start = v(number(start) + 1.0) {
                let vertices : V = if truthy(reverse_outer) {
                  call(
                    sequence(
                      spread([
                        v(
                          call(global_value("Array"), "from", [
                            prop(plate.val, "vertices"),
                          ]),
                        ),
                      ]).cast(),
                    ),
                    "reverse",
                    [],
                  )
                } else {
                  prop(plate.val, "vertices")
                }
                let base : V = if truthy(reverse_hole) {
                  call(
                    sequence(
                      spread([
                        v(
                          call(global_value("Array"), "from", [
                            prop(plate.val, "cutout"),
                          ]),
                        ),
                      ]).cast(),
                    ),
                    "reverse",
                    [],
                  )
                } else {
                  prop(plate.val, "cutout")
                }
                let cutout : V = sequence(
                  spread([
                    v(
                      call(global_value("Array"), "from", [
                        call(base, "slice", [start]),
                      ]),
                    ),
                    v(
                      call(global_value("Array"), "from", [
                        call(base, "slice", [v(0), start]),
                      ]),
                    ),
                  ]).cast(),
                )
                let recipe : V = merge([
                  obj([]),
                  plate.val,
                  obj([("vertices", vertices), ("cutout", cutout)]),
                ])
                let result_value : V = invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "extrudeReferenceProfile",
                  ),
                  [recipe],
                )
                oracle(result_value, v(1000), v(8)) |> ignore
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [prop(prop(result_value, "extrusion"), "recipe"), recipe],
                )
                |> ignore
              }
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
          "concave outer and concave cutout polygons are triangulated without filling missing regions",
        ),
        v(fn() -> V {
          oracle(
            invoke(
              prop(
                prop(api_bindings, "dependency_7"),
                "extrudeReferenceProfile",
              ),
              [
                merge([
                  obj([]),
                  plate.val,
                  obj([
                    (
                      "cutout",
                      sequence([
                        sequence([v(5), v(5)]),
                        sequence([v(25), v(5)]),
                        sequence([v(25), v(10)]),
                        sequence([v(10), v(10)]),
                        sequence([v(10), v(20)]),
                        sequence([v(5), v(20)]),
                      ]),
                    ),
                  ]),
                ]),
              ],
            ),
            v(1050),
            v(8),
          )
          |> ignore
          oracle(
            invoke(
              prop(
                prop(api_bindings, "dependency_7"),
                "extrudeReferenceProfile",
              ),
              [bracket.val],
            ),
            v(892),
            v(6),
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
          "explicit units, large translations, minimum height and 128-point outer/hole rings are bounded",
        ),
        v(fn() -> V {
          for
            element_8535 in entries(
              call(global_value("Object"), "entries", [
                obj([
                  ("mm", v(1)),
                  ("cm", v(10)),
                  ("m", v(1000)),
                  ("in", v(25.4)),
                ]),
              ]),
            ) {
            let group_8535 : V = element_8535
            let units : V = opt(group_8535, "0")
            let factor : V = opt(group_8535, "1")
            oracle(
              invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "extrudeReferenceProfile",
                ),
                [merge([obj([]), plate.val, obj([("units", units)])])],
              ),
              v(1000.0 * number(factor) * number(factor)),
              v(8.0 * number(factor)),
            )
            |> ignore
          }
          let translate : V = v(fn(ring : V) -> V {
            return call(ring, "map", [
              v(fn(arg_0 : V) -> V {
                let group_8736 : V = arg_0
                let x : V = opt(group_8736, "0")
                let y : V = opt(group_8736, "1")
                return sequence([combine(x, v(900000)), v(number(y) - 900000.0)])
              }),
            ])
          })
          oracle(
            invoke(
              prop(
                prop(api_bindings, "dependency_7"),
                "extrudeReferenceProfile",
              ),
              [
                merge([
                  obj([]),
                  plate.val,
                  obj([
                    (
                      "vertices",
                      invoke(translate, [prop(plate.val, "vertices")]),
                    ),
                    ("cutout", invoke(translate, [prop(plate.val, "cutout")])),
                  ]),
                ]),
              ],
            ),
            v(1000),
            v(8),
          )
          |> ignore
          oracle(
            invoke(
              prop(
                prop(api_bindings, "dependency_7"),
                "extrudeReferenceProfile",
              ),
              [merge([obj([]), plate.val, obj([("height", v(0.000001))])])],
            ),
            v(1000),
            v(0.000001),
          )
          |> ignore
          let ring : V = v(fn(radius : V) -> V {
            return call(global_value("Array"), "from", [
              obj([("length", v(128))]),
              v(fn(__value : V, i : V) -> V {
                return sequence([
                  v(
                    number(radius) *
                    number(
                      call(global_value("Math"), "cos", [
                        v(
                          number(i) *
                          number(prop(global_value("Math"), "PI")) /
                          64.0,
                        ),
                      ]),
                    ),
                  ),
                  v(
                    number(radius) *
                    number(
                      call(global_value("Math"), "sin", [
                        v(
                          number(i) *
                          number(prop(global_value("Math"), "PI")) /
                          64.0,
                        ),
                      ]),
                    ),
                  ),
                ])
              }),
            ])
          })
          let maximum : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [
              merge([
                obj([]),
                plate.val,
                obj([
                  ("vertices", invoke(ring, [v(100)])),
                  ("cutout", invoke(ring, [v(30)])),
                ]),
              ]),
            ],
          )
          oracle(
            maximum,
            v(
              64.0 *
              (10000.0 - 900.0) *
              number(
                call(global_value("Math"), "sin", [
                  v(number(prop(global_value("Math"), "PI")) / 64.0),
                ]),
              ),
            ),
            v(8),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(maximum, "triangle_count"),
            v(1024),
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
          "editing outer boundary, opening and height creates independent source and geometry revisions",
        ),
        v(fn() -> V {
          let first : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [plate.val],
          )
          let revised : V = call(global_value("JSON"), "parse", [
            prop(prop(first, "exports"), "recipe"),
          ])
          put(
            revised,
            "cutout",
            sequence([
              sequence([v(8), v(10)]),
              sequence([v(32), v(10)]),
              sequence([v(32), v(20)]),
              sequence([v(8), v(20)]),
            ]),
          )
          |> ignore
          put(revised, "height", v(12)) |> ignore
          let second : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [revised],
          )
          oracle(second, v(960), v(12)) |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(second, "geometry_sha256"), prop(first, "geometry_sha256")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(prop(second, "extrusion"), "recipe_sha256"),
              prop(prop(first, "extrusion"), "recipe_sha256"),
            ],
          )
          |> ignore
          put(
            revised,
            "vertices",
            sequence([
              sequence([v(0), v(0)]),
              sequence([v(50), v(0)]),
              sequence([v(50), v(30)]),
              sequence([v(0), v(30)]),
            ]),
          )
          |> ignore
          let third : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [revised],
          )
          oracle(third, v(1260), v(12)) |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(third, "geometry_sha256"), prop(second, "geometry_sha256")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(prop(first, "extrusion"), "recipe"), plate.val],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "extrudeReferenceProfile",
                ),
                [
                  call(global_value("JSON"), "parse", [
                    prop(prop(second, "exports"), "recipe"),
                  ]),
                ],
              ),
              second,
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
          "v1 stays strict, while explicit v2 null removes the opening without losing version intent",
        ),
        v(fn() -> V {
          let group_10272 : V = plate.val
          let cutout : V = prop(group_10272, "cutout")
          let rest : V = without(group_10272, ["cutout"])
          let v1 : V = merge([
            obj([]),
            rest,
            obj([("contract_id", v("moonmold.reference-profile-extrusion.v1"))]),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "extrudeReferenceProfile",
                ),
                [merge([obj([]), v1, obj([("cutout", cutout)])])],
              )
            }),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "extrudeReferenceProfile",
                ),
                [merge([obj([]), rest, obj([])])],
              )
            }),
            make(global_value("RegExp"), [v("requires cutout"), v("")]),
          ])
          |> ignore
          let solid : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [merge([obj([]), plate.val, obj([("cutout", absent)])])],
          )
          oracle(solid, v(1200), v(8)) |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(solid, "extrusion"), "recipe"), "contract_id"),
            prop(
              prop(api_bindings, "dependency_7"),
              "EXTRUSION_CUTOUT_CONTRACT",
            ),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(solid, "extrusion"), "cutout_winding"),
            absent,
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(solid, "vertices"),
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "extrudeReferenceProfile",
                  ),
                  [v1],
                ),
                "vertices",
              ),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(solid, "triangles"),
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "extrudeReferenceProfile",
                  ),
                  [v1],
                ),
                "triangles",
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
        v(
          "touching, crossing, outside, self-crossing, duplicate and ambiguous cutouts reject",
        ),
        v(fn() -> V {
          let invalid : V = sequence([
            sequence([
              sequence([v(0), v(10)]),
              sequence([v(10), v(10)]),
              sequence([v(10), v(20)]),
              sequence([v(0), v(20)]),
            ]),
            sequence([
              sequence([v(0), v(15)]),
              sequence([v(5), v(10)]),
              sequence([v(5), v(20)]),
            ]),
            sequence([
              sequence([v(-1.0), v(10)]),
              sequence([v(10), v(10)]),
              sequence([v(10), v(20)]),
              sequence([v(-1.0), v(20)]),
            ]),
            sequence([
              sequence([v(50), v(10)]),
              sequence([v(60), v(10)]),
              sequence([v(60), v(20)]),
              sequence([v(50), v(20)]),
            ]),
            sequence([
              sequence([v(-10.0), v(-10.0)]),
              sequence([v(50), v(-10.0)]),
              sequence([v(50), v(40)]),
              sequence([v(-10.0), v(40)]),
            ]),
            sequence([
              sequence([v(10), v(10)]),
              sequence([v(30), v(20)]),
              sequence([v(30), v(10)]),
              sequence([v(10), v(20)]),
            ]),
            sequence([
              sequence([v(10), v(10)]),
              sequence([v(30), v(10)]),
              sequence([v(30), v(20)]),
              sequence([v(10), v(10)]),
            ]),
            sequence([
              sequence([v(10), v(10)]),
              sequence([v(20), v(10)]),
              sequence([v(30), v(10)]),
              sequence([v(30), v(20)]),
              sequence([v(10), v(20)]),
            ]),
            sequence([
              sequence([v(10), v(10)]),
              sequence([v(20), combine(v(10), v(1.0e-14))]),
              sequence([v(30), v(10)]),
              sequence([v(30), v(20)]),
              sequence([v(10), v(20)]),
            ]),
            sequence([
              sequence([v(10), v(1.0e-12)]),
              sequence([v(30), v(1.0e-12)]),
              sequence([v(30), v(10)]),
              sequence([v(10), v(10)]),
            ]),
          ])
          for cutout in entries(invalid) {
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
                    [merge([obj([]), plate.val, obj([("cutout", cutout)])])],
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
                call(global_value("JSON"), "stringify", [cutout]),
              ],
            )
            |> ignore
          }
          let u : V = sequence([
            sequence([v(0), v(0)]),
            sequence([v(40), v(0)]),
            sequence([v(40), v(40)]),
            sequence([v(30), v(40)]),
            sequence([v(30), v(10)]),
            sequence([v(10), v(10)]),
            sequence([v(10), v(40)]),
            sequence([v(0), v(40)]),
          ])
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
                    plate.val,
                    obj([
                      ("vertices", u),
                      (
                        "cutout",
                        sequence([
                          sequence([v(5), v(20)]),
                          sequence([v(35), v(20)]),
                          sequence([v(35), v(30)]),
                          sequence([v(5), v(30)]),
                        ]),
                      ),
                    ]),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("intersect"), v("")]),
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
          "malformed or multiple cutouts and unknown fields cannot expand the bounded recipe",
        ),
        v(fn() -> V {
          for
            cutout in entries(
              sequence([
                undef(),
                sequence([]),
                obj([]),
                v("hole"),
                sequence([prop(plate.val, "cutout"), prop(plate.val, "cutout")]),
                sequence([sequence([v(0), v(0)]), sequence([v(1), v(1)])]),
                call(invoke(global_value("Array"), [v(129)]), "fill", [
                  sequence([v(1), v(1)]),
                ]),
                sequence([
                  sequence([v(1), v(1)]),
                  sequence([global_value("NaN"), v(2)]),
                  sequence([v(2), v(3)]),
                ]),
                sequence([
                  sequence([v(1), v(1)]),
                  sequence([v(2), v(2)]),
                  sequence([global_value("Infinity"), v(3)]),
                ]),
                sequence([
                  sequence([v(1), v(1)]),
                  sequence([v(2), v(2)]),
                  sequence([v(1000001), v(3)]),
                ]),
                sequence([
                  sequence([v(1), v(1), v(0)]),
                  sequence([v(2), v(2)]),
                  sequence([v(3), v(1)]),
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
                    [merge([obj([]), plate.val, obj([("cutout", cutout)])])],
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
            extra in entries(
              sequence([
                obj([("holes", sequence([prop(plate.val, "cutout")]))]),
                obj([("cutouts", sequence([prop(plate.val, "cutout")]))]),
                obj([("script", v("create_hole()"))]),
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
                    [merge([obj([]), plate.val, obj([]), extra, obj([])])],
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
          "cutout layout, OBJ/STL, volume, surface area, drawing and GLB reuse existing geometry consumers",
        ),
        v(fn() -> V {
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "extrudeReferenceProfile"),
            [plate.val],
          )
          let layout : V = call(global_value("JSON"), "parse", [
            prop(prop(result_value, "exports"), "layout"),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_9"),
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
            let reopened : V = invoke(
              prop(prop(api_bindings, "dependency_10"), "importReferenceMesh"),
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
              [prop(reopened, "bounds"), prop(result_value, "bounds")],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(reopened, "triangle_count"),
              v(32),
            ])
            |> ignore
          }
          let volume : V = invoke(
            prop(prop(api_bindings, "dependency_11"), "measureReferenceVolume"),
            [
              obj([
                ("layout", layout),
                ("instance_ids", sequence([prop(plate.val, "name")])),
              ]),
            ],
          )
          invoke(near.val, [prop(volume, "shell_sum_volume_mm3"), v(8000)])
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
          let area : V = invoke(
            prop(
              prop(api_bindings, "dependency_12"),
              "measureReferenceSurfaceArea",
            ),
            [
              obj([
                ("layout", layout),
                ("instance_ids", sequence([prop(plate.val, "name")])),
              ]),
            ],
          )
          invoke(near.val, [
            prop(prop(area, "total"), "triangle_sum_area_mm2"),
            v(3600),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_13"),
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
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(
              invoke(
                prop(
                  prop(api_bindings, "dependency_14"),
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
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "actual CLI saves and reopens cutout recipes, all mesh siblings, and preserves files on rejection",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [root.val, v("cutout-cli-")],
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
                  v("recipe"),
                  v("layout"),
                  v("obj"),
                  v("stl"),
                  v("json"),
                ]),
              ) {
              let output : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [dir, format],
                )
              })
              let args : V = sequence([
                v("--input"),
                prop(fixture.val, "pathname"),
                v("--format"),
                format,
                v("--output"),
                output,
              ])
              let execution : V = @host.checked(() => invoke(run, [args]))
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
                  output,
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
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_7"),
                          "extrudeReferenceProfile",
                        ),
                        [call(global_value("JSON"), "parse", [text])],
                      ),
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_7"),
                          "extrudeReferenceProfile",
                        ),
                        [plate.val],
                      ),
                    ],
                  )
                })
                |> ignore
              }
              if truthy(v(same(format, v("layout")))) {
                @host.checked(() => {
                  invoke(near.val, [
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_11"),
                          "measureReferenceVolume",
                        ),
                        [
                          obj([
                            (
                              "layout",
                              call(global_value("JSON"), "parse", [text]),
                            ),
                            (
                              "instance_ids",
                              sequence([prop(plate.val, "name")]),
                            ),
                          ]),
                        ],
                      ),
                      "shell_sum_volume_mm3",
                    ),
                    v(8000),
                  ])
                })
                |> ignore
              }
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(invoke(run, [args]), "status"), v(1)],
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
                  text,
                ],
              )
              |> ignore
            }
            let invalid : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [dir, v("invalid.json")],
              )
            })
            let output : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [dir, v("rejected.obj")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                invalid,
                call(global_value("JSON"), "stringify", [
                  merge([
                    obj([]),
                    plate.val,
                    obj([
                      (
                        "cutout",
                        sequence([
                          sequence([v(0), v(10)]),
                          sequence([v(10), v(10)]),
                          sequence([v(10), v(20)]),
                          sequence([v(0), v(20)]),
                        ]),
                      ),
                    ]),
                  ]),
                ]),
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
                      sequence([v("--input"), invalid, v("--output"), output]),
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
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    output,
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
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "existing operator endpoint serves v2 plate and corrected revisions; rejected cutout stays rejected",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let workspace_root : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [root.val, v("cutout-http-")],
                ),
              ])
            })
            let server : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_15"),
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
            let html : V = {
              let pending_item = call(
                wait(() => {
                  invoke(global_value("fetch"), [
                    combine(base, v("/reference-profile")),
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
                    v("Optional cutout XY points"),
                    v(""),
                  ]),
                ],
              )
            })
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
            let first : V = wait(() => invoke(call_value, [plate.val]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(first, "status"), v(200)],
              )
            })
            |> ignore
            oracle(wait(() => call(first, "json", [])), v(1000), v(8)) |> ignore
            let bad : V = wait(() => {
              invoke(call_value, [
                merge([
                  obj([]),
                  plate.val,
                  obj([
                    (
                      "cutout",
                      sequence([
                        sequence([v(0), v(10)]),
                        sequence([v(10), v(10)]),
                        sequence([v(10), v(20)]),
                        sequence([v(0), v(20)]),
                      ]),
                    ),
                  ]),
                ]),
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
              make(global_value("RegExp"), [v("strictly inside"), v("")]),
            ])
            |> ignore
            let edited : V = wait(() => {
              invoke(call_value, [
                merge([obj([]), plate.val, obj([("height", v(12))])]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(edited, "status"), v(200)],
              )
            })
            |> ignore
            oracle(wait(() => call(edited, "json", [])), v(1000), v(12))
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
