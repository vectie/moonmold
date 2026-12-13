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
  fallback,
  default_value,
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let text : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
let sub : Ref[V] = Ref(undef())

///|
let distance : Ref[V] = Ref(undef())

///|
let dot : Ref[V] = Ref(undef())

///|
let cross : Ref[V] = Ref(undef())

///|
fn example() -> V {
  let source : V = obj([
    ("name", v("tetra")),
    ("input_format", v("obj")),
    ("units", v("cm")),
    ("text", text.val),
  ])
  return obj([
    ("contract_id", v("moonmold.reference-layout.v1")),
    ("name", v("three-pairs")),
    (
      "instances",
      sequence([
        obj([
          ("id", v("moving")),
          ("source", invoke(global_value("structuredClone"), [source])),
          (
            "transform",
            obj([
              ("scale", v(1.7)),
              ("rotation_deg", sequence([v(34), v(-57.0), v(113)])),
              ("center_and_ground", v(true)),
              ("translation_mm", sequence([v(21), v(-11.0), v(47)])),
            ]),
          ),
        ]),
        obj([
          ("id", v("fixed")),
          ("source", invoke(global_value("structuredClone"), [source])),
          (
            "transform",
            obj([
              ("scale", v(1.7)),
              ("rotation_deg", sequence([v(-71.0), v(23), v(10)])),
              ("center_and_ground", v(false)),
              ("translation_mm", sequence([v(-31.0), v(90), v(15)])),
            ]),
          ),
        ]),
        obj([
          ("id", v("untouched")),
          ("source", invoke(global_value("structuredClone"), [source])),
          (
            "transform",
            obj([
              ("scale", v(0.3)),
              ("translation_mm", sequence([v(99), v(87), v(66)])),
            ]),
          ),
        ]),
      ]),
    ),
  ])
}

///|
fn request(arg_0 : V, arg_1 : V) -> V {
  let layout : V = default_value(arg_0, () => example())
  let extra : V = default_value(arg_1, () => obj([]))
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "composeReferenceLayout"),
    [layout],
  )
  return merge([
    obj([
      ("layout", layout),
      (
        "moving",
        obj([
          ("instance_id", v("moving")),
          ("vertex_indices", sequence([v(0), v(1), v(2)])),
        ]),
      ),
      (
        "fixed",
        obj([
          ("instance_id", v("fixed")),
          ("vertex_indices", sequence([v(0), v(1), v(2)])),
        ]),
      ),
      ("expected_layout_sha256", prop(before, "layout_sha256")),
      ("expected_geometry_sha256", prop(before, "geometry_sha256")),
    ]),
    extra,
    obj([]),
  ])
}

///|
fn verify(layout : V, arg_1 : V, arg_2 : V) -> V {
  let extra : V = default_value(arg_1, () => obj([]))
  let congruent : V = default_value(arg_2, () => v(true))
  let original : V = call(global_value("JSON"), "stringify", [layout])
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "composeReferenceLayout"),
    [layout],
  )
  let next : V = invoke(
    prop(prop(api_bindings, "dependency_6"), "registerReferenceVertices"),
    [request(layout, extra)],
  )
  let r : V = prop(next, "registration")
  let moving : V = call(prop(before, "parts"), "find", [
    v(fn(p : V) -> V {
      return v(same(prop(p, "id"), prop(prop(r, "moving"), "instance_id")))
    }),
  ])
  let fixed : V = call(prop(before, "parts"), "find", [
    v(fn(p : V) -> V {
      return v(same(prop(p, "id"), prop(prop(r, "fixed"), "instance_id")))
    }),
  ])
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    call(global_value("JSON"), "stringify", [layout]),
    original,
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
    prop(lookup(prop(prop(next, "layout"), "instances"), v(0)), "source"),
    prop(lookup(prop(prop(before, "layout"), "instances"), v(0)), "source"),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(
      prop(lookup(prop(prop(next, "layout"), "instances"), v(0)), "transform"),
      "scale",
    ),
    prop(
      prop(lookup(prop(prop(before, "layout"), "instances"), v(0)), "transform"),
      "scale",
    ),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(
      prop(lookup(prop(prop(next, "layout"), "instances"), v(0)), "transform"),
      "center_and_ground",
    ),
    prop(
      prop(lookup(prop(prop(before, "layout"), "instances"), v(0)), "transform"),
      "center_and_ground",
    ),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
    call(prop(prop(next, "layout"), "instances"), "slice", [v(1)]),
    call(prop(prop(before, "layout"), "instances"), "slice", [v(1)]),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
    call(prop(next, "parts"), "slice", [v(1)]),
    call(prop(before, "parts"), "slice", [v(1)]),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
    prop(next, "triangles"),
    prop(before, "triangles"),
  ])
  |> ignore
  for i = prop(prop(moving, "vertex_range"), "count")
      truthy(v(number(i) < scalar(prop(before, "vertices"), "length")))
      i = v(number(i) + 1.0) {
    call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
      lookup(prop(next, "vertices"), i),
      lookup(prop(before, "vertices"), i),
    ])
    |> ignore
  }
  let matrix : V = prop(r, "world_rotation")
  invoke(near.val, [
    sequence([
      invoke(dot.val, [
        lookup(matrix, v(0)),
        invoke(cross.val, [lookup(matrix, v(1)), lookup(matrix, v(2))]),
      ]),
    ]),
    sequence([v(1)]),
  ])
  |> ignore
  for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
    for j = v(0); truthy(v(number(j) < 3.0)); j = v(number(j) + 1.0) {
      invoke(near.val, [
        sequence([invoke(dot.val, [lookup(matrix, i), lookup(matrix, j)])]),
        sequence([if truthy(v(same(i, j))) { v(1) } else { v(0) }]),
      ])
      |> ignore
    }
  }
  for i = v(0)
      truthy(v(number(i) < scalar(prop(moving, "vertex_range"), "count")))
      i = v(number(i) + 1.0) {
    invoke(near.val, [
      sequence([
        invoke(distance.val, [
          lookup(prop(next, "vertices"), i),
          lookup(prop(next, "vertices"), v(0)),
        ]),
      ]),
      sequence([
        invoke(distance.val, [
          lookup(prop(before, "vertices"), i),
          lookup(prop(before, "vertices"), v(0)),
        ]),
      ]),
    ])
    |> ignore
    let wanted : V = call(matrix, "map", [
      v(fn(row : V, k : V) -> V {
        return combine(
          lookup(prop(r, "target_centroid_mm"), k),
          invoke(dot.val, [
            row,
            invoke(sub.val, [
              lookup(prop(before, "vertices"), i),
              prop(r, "source_centroid_mm"),
            ]),
          ]),
        )
      }),
    ])
    invoke(near.val, [
      lookup(prop(next, "vertices"), i),
      wanted,
      call(global_value("Math"), "max", [
        v(1.0e-8),
        prop(r, "numerical_tolerance_mm"),
      ]),
    ])
    |> ignore
  }
  call(prop(r, "residuals"), "forEach", [
    v(fn(pair : V, i : V) -> V {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        prop(pair, "before_mm"),
        lookup(
          prop(before, "vertices"),
          combine(
            prop(prop(moving, "vertex_range"), "start"),
            lookup(prop(prop(r, "moving"), "vertex_indices"), i),
          ),
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        prop(pair, "target_mm"),
        lookup(
          prop(before, "vertices"),
          combine(
            prop(prop(fixed, "vertex_range"), "start"),
            lookup(prop(prop(r, "fixed"), "vertex_indices"), i),
          ),
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        prop(pair, "after_mm"),
        lookup(
          prop(next, "vertices"),
          combine(
            prop(prop(moving, "vertex_range"), "start"),
            lookup(prop(prop(r, "moving"), "vertex_indices"), i),
          ),
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        prop(pair, "delta_mm"),
        invoke(sub.val, [prop(pair, "after_mm"), prop(pair, "target_mm")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(pair, "distance_mm"),
        invoke(distance.val, [prop(pair, "after_mm"), prop(pair, "target_mm")]),
      ])
      |> ignore
      if truthy(congruent) {
        invoke(near.val, [prop(pair, "after_mm"), prop(pair, "target_mm")])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(near.val, [
    sequence([prop(r, "rms_residual_mm")]),
    sequence([
      v(
        number(
          call(
            global_value("Math"),
            "hypot",
            spread([
              v(
                call(global_value("Array"), "from", [
                  call(prop(r, "residuals"), "map", [
                    v(fn(p : V) -> V { return prop(p, "distance_mm") }),
                  ]),
                ]),
              ),
            ]).cast(),
          ),
        ) /
        number(call(global_value("Math"), "sqrt", [v(3)])),
      ),
    ]),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(r, "max_residual_mm"),
    call(
      global_value("Math"),
      "max",
      spread([
        v(
          call(global_value("Array"), "from", [
            call(prop(r, "residuals"), "map", [
              v(fn(p : V) -> V { return prop(p, "distance_mm") }),
            ]),
          ]),
        ),
      ]).cast(),
    ),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(r, "physical_authority"),
    v(false),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(next, "physical_authority"),
    v(false),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
    prop(r, "qualification"),
    make(global_value("RegExp"), [v("Unequal triangles"), v("")]),
  ])
  |> ignore
  let reopened : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "composeReferenceLayout"),
    [
      call(global_value("JSON"), "parse", [
        prop(prop(next, "exports"), "layout"),
      ]),
    ],
  )
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(reopened, "layout_sha256"),
    prop(next, "layout_sha256"),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(reopened, "geometry_sha256"),
    prop(next, "geometry_sha256"),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(prop(reopened, "exports"), "obj"),
    prop(prop(next, "exports"), "obj"),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(prop(reopened, "exports"), "stl"),
    prop(prop(next, "exports"), "stl"),
  ])
  |> ignore
  return next
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  text.val = v(
    "v 0 0 0\nv 2 0 0\nv 0 3 0\nv 0 0 4\nf 1 2 3\nf 1 4 2\nf 1 3 4\nf 2 4 3\n",
  )
  near.val = v(fn(a : V, b : V, arg_2 : V) -> V {
    let tolerance : V = default_value(arg_2, () => v(1.0e-8))
    return call(a, "forEach", [
      v(fn(n : V, i : V) -> V {
        return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
          v(
            number(
              call(global_value("Math"), "abs", [
                v(number(n) - number(lookup(b, i))),
              ]),
            ) <=
            number(tolerance),
          ),
          v(string(a) + " != " + string(b)),
        ])
      }),
    ])
  })
  sub.val = v(fn(a : V, b : V) -> V {
    return call(a, "map", [
      v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(b, i))) }),
    ])
  })
  distance.val = v(fn(a : V, b : V) -> V {
    return call(
      global_value("Math"),
      "hypot",
      spread([v(call(global_value("Array"), "from", [invoke(sub.val, [a, b])]))]).cast(),
    )
  })
  dot.val = v(fn(a : V, b : V) -> V {
    return call(a, "reduce", [
      v(fn(sum : V, n : V, i : V) -> V {
        return combine(sum, v(number(n) * number(lookup(b, i))))
      }),
      v(0),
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
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "proper rigid matching respects arbitrary current rotations, scale, ground, source bytes and saved editable placement",
    ),
    v(fn() -> V {
      for ground in entries(sequence([v(false), v(true)])) {
        for
          rotation in entries(
            sequence([
              sequence([v(34), v(-57.0), v(113)]),
              sequence([v(0), v(90), v(17)]),
              sequence([v(28), v(-90.0), v(63)]),
              sequence([v(3), v(89.999999999), v(141)]),
              sequence([v(360), v(720), v(-360.0)]),
            ]),
          ) {
          let layout : V = example()
          put(
            prop(lookup(prop(layout, "instances"), v(0)), "transform"),
            "center_and_ground",
            ground,
          )
          |> ignore
          put(
            prop(lookup(prop(layout, "instances"), v(0)), "transform"),
            "rotation_deg",
            rotation,
          )
          |> ignore
          let next : V = verify(layout, undef(), undef())
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              number(prop(prop(next, "registration"), "max_residual_mm")) <
              1.0e-10,
            ),
          ])
          |> ignore
          for i = v(0); truthy(v(number(i) < 4.0)); i = v(number(i) + 1.0) {
            invoke(near.val, [
              lookup(prop(next, "vertices"), i),
              lookup(prop(next, "vertices"), combine(i, v(4))),
            ])
            |> ignore
          }
          verify(prop(next, "layout"), undef(), undef()) |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "pair order is honored even across different local vertex orders and planes",
    ),
    v(fn() -> V {
      let layout : V = example()
      put(
        prop(lookup(prop(layout, "instances"), v(1)), "source"),
        "text",
        v(
          "v 0 3 0\nv 0 0 0\nv 2 0 0\nv 0 0 4\nf 2 3 1\nf 2 4 3\nf 2 1 4\nf 3 4 1\n",
        ),
      )
      |> ignore
      verify(
        layout,
        obj([
          (
            "moving",
            obj([
              ("instance_id", v("moving")),
              ("vertex_indices", sequence([v(2), v(0), v(1)])),
            ]),
          ),
          (
            "fixed",
            obj([
              ("instance_id", v("fixed")),
              ("vertex_indices", sequence([v(0), v(1), v(2)])),
            ]),
          ),
        ]),
        undef(),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "unequal triangle retains scale, minimizes summed squared residuals and does not pretend exact alignment",
    ),
    v(fn() -> V {
      let layout : V = example()
      for
        item in entries(call(prop(layout, "instances"), "slice", [v(0), v(2)])) {
        put(item, "transform", obj([])) |> ignore
        put(prop(item, "source"), "units", v("mm")) |> ignore
        put(
          prop(item, "source"),
          "text",
          v("v 0 0 0\nv 2 0 0\nv 0 2 0\nf 1 2 3\n"),
        )
        |> ignore
      }
      put(
        prop(lookup(prop(layout, "instances"), v(1)), "transform"),
        "scale",
        v(2),
      )
      |> ignore
      let next : V = verify(layout, obj([]), v(false))
      let r : V = prop(next, "registration")
      invoke(near.val, [
        prop(
          prop(
            lookup(prop(prop(next, "layout"), "instances"), v(0)),
            "transform",
          ),
          "rotation_deg",
        ),
        sequence([v(0), v(0), v(0)]),
      ])
      |> ignore
      invoke(near.val, [
        prop(
          prop(
            lookup(prop(prop(next, "layout"), "instances"), v(0)),
            "transform",
          ),
          "translation_mm",
        ),
        sequence([v(2.0 / 3.0), v(2.0 / 3.0), v(0)]),
      ])
      |> ignore
      invoke(near.val, [
        sequence([prop(r, "rms_residual_mm")]),
        sequence([v(4.0 / 3.0)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(number(prop(r, "max_residual_mm")) > 1.0),
      ])
      |> ignore
      invoke(near.val, [
        prop(r, "moving_edge_lengths_mm"),
        sequence([v(2), call(global_value("Math"), "sqrt", [v(8)]), v(2)]),
      ])
      |> ignore
      invoke(near.val, [
        prop(r, "fixed_edge_lengths_mm"),
        sequence([v(4), call(global_value("Math"), "sqrt", [v(32)]), v(4)]),
      ])
      |> ignore
      let score : V = v(fn(points : V) -> V {
        return call(points, "reduce", [
          v(fn(sum : V, p : V, i : V) -> V {
            return combine(
              sum,
              call(global_value("Math"), "pow", [
                invoke(distance.val, [
                  p,
                  prop(lookup(prop(r, "residuals"), i), "target_mm"),
                ]),
                v(2),
              ]),
            )
          }),
          v(0),
        ])
      })
      let best : V = invoke(score, [
        call(prop(r, "residuals"), "map", [
          v(fn(r : V) -> V { return prop(r, "after_mm") }),
        ]),
      ])
      for angle in entries(sequence([v(-10.0), v(-0.01), v(0.01), v(10)])) {
        for axis = v(0)
            truthy(v(number(axis) < 3.0))
            axis = v(number(axis) + 1.0) {
          let rotation : V = sequence([v(0), v(0), v(0)])
          put(rotation, string(axis), angle) |> ignore
          let moved : V = call(prop(r, "residuals"), "map", [
            v(fn(pair : V) -> V {
              return call(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "rotateReferencePoint",
                  ),
                  [
                    invoke(sub.val, [
                      prop(pair, "after_mm"),
                      prop(r, "target_centroid_mm"),
                    ]),
                    rotation,
                  ],
                ),
                "map",
                [
                  v(fn(n : V, i : V) -> V {
                    return combine(n, lookup(prop(r, "target_centroid_mm"), i))
                  }),
                ],
              )
            }),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(number(invoke(score, [moved])) >= number(best) - 1.0e-12),
          ])
          |> ignore
        }
      }
      put(
        prop(lookup(prop(layout, "instances"), v(1)), "source"),
        "text",
        v("v 1 0 0\nv 4 1 2\nv 0 3 1\nf 1 2 3\n"),
      )
      |> ignore
      let unequal : V = prop(verify(layout, obj([]), v(false)), "registration")
      let objective : V = v(fn(points : V) -> V {
        return call(points, "reduce", [
          v(fn(sum : V, p : V, i : V) -> V {
            return combine(
              sum,
              call(global_value("Math"), "pow", [
                invoke(distance.val, [
                  p,
                  prop(lookup(prop(unequal, "residuals"), i), "target_mm"),
                ]),
                v(2),
              ]),
            )
          }),
          v(0),
        ])
      })
      let minimum : V = invoke(objective, [
        call(prop(unequal, "residuals"), "map", [
          v(fn(r : V) -> V { return prop(r, "after_mm") }),
        ]),
      ])
      for axis = v(0)
          truthy(v(number(axis) < 3.0))
          axis = v(number(axis) + 1.0) {
        for angle in entries(sequence([v(-0.1), v(0.1)])) {
          let rotation : V = sequence([v(0), v(0), v(0)])
          put(rotation, string(axis), angle) |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              number(
                invoke(objective, [
                  call(prop(unequal, "residuals"), "map", [
                    v(fn(pair : V) -> V {
                      return call(
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_7"),
                            "rotateReferencePoint",
                          ),
                          [
                            invoke(sub.val, [
                              prop(pair, "after_mm"),
                              prop(unequal, "target_centroid_mm"),
                            ]),
                            rotation,
                          ],
                        ),
                        "map",
                        [
                          v(fn(n : V, i : V) -> V {
                            return combine(
                              n,
                              lookup(prop(unequal, "target_centroid_mm"), i),
                            )
                          }),
                        ],
                      )
                    }),
                  ]),
                ]),
              ) >=
              number(minimum) - 1.0e-10,
            ),
          ])
          |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "mirrored tetrahedron is never reflected: chosen plane aligns but fourth vertex retains handedness",
    ),
    v(fn() -> V {
      let layout : V = example()
      for
        item in entries(call(prop(layout, "instances"), "slice", [v(0), v(2)])) {
        put(item, "transform", obj([])) |> ignore
        put(prop(item, "source"), "units", v("mm")) |> ignore
      }
      put(
        prop(lookup(prop(layout, "instances"), v(1)), "source"),
        "text",
        call(text.val, "replace", [v("v 0 3 0"), v("v 0 -3 0")]),
      )
      |> ignore
      let next : V = verify(layout, undef(), undef())
      invoke(near.val, [
        lookup(prop(next, "vertices"), v(3)),
        sequence([v(0), v(0), v(-4.0)]),
      ])
      |> ignore
      invoke(near.val, [
        lookup(prop(next, "vertices"), v(7)),
        sequence([v(0), v(0), v(4)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(
            invoke(distance.val, [
              lookup(prop(next, "vertices"), v(3)),
              lookup(prop(next, "vertices"), v(7)),
            ]),
          ) >
          7.9,
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "binary source, selected OBJ parts and GLB node selections remain editable without rewriting originals",
    ),
    v(fn() -> V {
      promise(() => {
        for
          file in entries(
            sequence([
              v("reference-binary-ply.layout.json"),
              v("reference-arrangement.layout.json"),
            ]),
          ) {
          let fixture : V = call(global_value("JSON"), "parse", [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                make(global_value("URL"), [
                  combine(v("../fixtures/"), file),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                v("utf8"),
              ])
            }),
          ])
          for item in entries(prop(fixture, "instances")) {
            let layout : V = @host.checked(() => example())
            @host.checked(() => {
              put(
                lookup(prop(layout, "instances"), v(0)),
                "source",
                invoke(global_value("structuredClone"), [prop(item, "source")]),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                lookup(prop(layout, "instances"), v(1)),
                "source",
                invoke(global_value("structuredClone"), [prop(item, "source")]),
              )
            })
            |> ignore
            let before : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_5"),
                  "composeReferenceLayout",
                ),
                [layout],
              )
            })
            let vertices : V = @host.checked(() => {
              call(lookup(prop(before, "triangles"), v(0)), "map", [
                v(fn(i : V) -> V {
                  return v(
                    number(i) -
                    number(
                      prop(
                        prop(
                          lookup(prop(before, "parts"), v(0)),
                          "vertex_range",
                        ),
                        "start",
                      ),
                    ),
                  )
                }),
              ])
            })
            @host.checked(() => {
              verify(
                layout,
                obj([
                  (
                    "moving",
                    obj([
                      ("instance_id", v("moving")),
                      ("vertex_indices", vertices),
                    ]),
                  ),
                  (
                    "fixed",
                    obj([
                      ("instance_id", v("fixed")),
                      ("vertex_indices", vertices),
                    ]),
                  ),
                ]),
                undef(),
              )
            })
            |> ignore
          }
        }
        for
          element_8298 in entries(
            sequence([
              sequence([v("reference-tetrahedron-binary.stl"), v("stl")]),
              sequence([v("reference-scene.glb"), v("glb")]),
            ]),
          ) {
          let group_8298 : V = element_8298
          let file : V = opt(group_8298, "0")
          let format : V = opt(group_8298, "1")
          let source : V = merge([
            obj([
              ("input_format", format),
              ("name", v("binary")),
              (
                "units",
                if truthy(v(same(format, v("glb")))) {
                  v("m")
                } else {
                  v("mm")
                },
              ),
              (
                "data_base64",
                call(
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [
                        make(global_value("URL"), [
                          combine(v("../fixtures/"), file),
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
            if truthy(v(same(format, v("glb")))) {
              obj([("node_ids", sequence([v(2)]))])
            } else {
              obj([])
            },
            obj([]),
          ])
          let layout : V = @host.checked(() => example())
          @host.checked(() => {
            put(
              lookup(prop(layout, "instances"), v(0)),
              "source",
              invoke(global_value("structuredClone"), [source]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              lookup(prop(layout, "instances"), v(1)),
              "source",
              invoke(global_value("structuredClone"), [source]),
            )
          })
          |> ignore
          @host.checked(() => verify(layout, undef(), undef())) |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "rejects malformed, stale, duplicate, missing, collinear and precision-degenerate selections",
    ),
    v(fn() -> V {
      for
        extra in entries(
          sequence([
            obj([("moving", absent)]),
            obj([
              (
                "moving",
                obj([
                  ("instance_id", v("moving")),
                  ("vertex_indices", sequence([v(0), v(0), v(2)])),
                ]),
              ),
            ]),
            obj([
              (
                "fixed",
                obj([
                  ("instance_id", v("moving")),
                  ("vertex_indices", sequence([v(0), v(1), v(2)])),
                ]),
              ),
            ]),
            obj([
              (
                "moving",
                obj([
                  ("instance_id", v("moving")),
                  ("vertex_indices", sequence([v(0), v("1"), v(2)])),
                ]),
              ),
            ]),
            obj([
              (
                "moving",
                obj([
                  ("instance_id", v("moving")),
                  ("vertex_indices", sequence([v(-1.0), v(1), v(2)])),
                ]),
              ),
            ]),
            obj([
              (
                "moving",
                obj([
                  ("instance_id", v("moving")),
                  ("vertex_indices", sequence([v(0), v(1), v(99)])),
                ]),
              ),
            ]),
            obj([
              (
                "moving",
                obj([
                  ("instance_id", v("absent")),
                  ("vertex_indices", sequence([v(0), v(1), v(2)])),
                ]),
              ),
            ]),
            obj([
              (
                "moving",
                obj([
                  ("instance_id", v("moving")),
                  ("vertex_indices", sequence([v(0), v(1), v(2)])),
                  ("script", v("x")),
                ]),
              ),
            ]),
            obj([("expected_layout_sha256", v("old"))]),
            obj([("expected_geometry_sha256", v("old"))]),
            obj([("script", v("x"))]),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(
                prop(api_bindings, "dependency_6"),
                "registerReferenceVertices",
              ),
              [request(example(), extra)],
            )
          }),
        ])
        |> ignore
      }
      for
        value in entries(
          sequence([absent, sequence([]), obj([]), request(undef(), undef())]),
        ) {
        if truthy(opt(value, "layout")) {
          call(global_value("Reflect"), "deleteProperty", [value, v("fixed")])
          |> ignore
        }
        call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(
                prop(api_bindings, "dependency_6"),
                "registerReferenceVertices",
              ),
              [value],
            )
          }),
        ])
        |> ignore
      }
      for side in entries(sequence([v(0), v(1)])) {
        for
          element_9615 in entries(
            sequence([
              sequence([
                v("v 0 0 0\nv 1 0 0\nv 2 0 0\nv 0 2 0\nf 1 2 4\n"),
                obj([]),
                make(global_value("RegExp"), [v("collinear"), v("")]),
              ]),
              sequence([
                v("v 0 0 0\nv 1 0 0\nv 1 0.000000000001 0\nf 1 2 3\n"),
                obj([]),
                make(global_value("RegExp"), [v("collinear"), v("")]),
              ]),
              sequence([
                v("v 0 0 0\nv 0.0000001 0 0\nv 0 0.0000001 0\nf 1 2 3\n"),
                obj([
                  (
                    "translation_mm",
                    sequence([v(100000000), v(100000000), v(0)]),
                  ),
                ]),
                make(global_value("RegExp"), [v("coordinate precision"), v("")]),
              ]),
              sequence([
                v("v 0 0 0\nv 10 0 0\nv 10 0.0000001 0\nf 1 2 3\n"),
                obj([("translation_mm", sequence([v(100000000), v(0), v(0)]))]),
                make(global_value("RegExp"), [v("coordinate precision"), v("")]),
              ]),
            ]),
          ) {
          let group_9615 : V = element_9615
          let vertices : V = opt(group_9615, "0")
          let transform : V = opt(group_9615, "1")
          let pattern : V = opt(group_9615, "2")
          let layout : V = example()
          put(
            lookup(prop(layout, "instances"), side),
            "source",
            obj([
              ("name", v("thin")),
              ("input_format", v("obj")),
              ("units", v("mm")),
              ("text", vertices),
            ]),
          )
          |> ignore
          put(lookup(prop(layout, "instances"), side), "transform", transform)
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_6"),
                  "registerReferenceVertices",
                ),
                [request(layout, undef())],
              )
            }),
            pattern,
          ])
          |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "tiny well-resolved triangles and large opposite translations retain proper matching",
    ),
    v(fn() -> V {
      let layout : V = example()
      for
        item in entries(call(prop(layout, "instances"), "slice", [v(0), v(2)])) {
        put(item, "transform", obj([])) |> ignore
        put(prop(item, "source"), "units", v("mm")) |> ignore
        put(
          prop(item, "source"),
          "text",
          v("v 0 0 0\nv 0.00001 0 0\nv 0 0.00001 0\nf 1 2 3\n"),
        )
        |> ignore
      }
      verify(layout, undef(), undef()) |> ignore
      for
        item in entries(call(prop(layout, "instances"), "slice", [v(0), v(2)])) {
        put(
          prop(item, "source"),
          "text",
          v("v 0 0 0\nv 2 0 0\nv 0 2 0\nf 1 2 3\n"),
        )
        |> ignore
      }
      put(
        prop(lookup(prop(layout, "instances"), v(0)), "transform"),
        "translation_mm",
        sequence([v(0), v(0), v(-900000000.0)]),
      )
      |> ignore
      put(
        prop(lookup(prop(layout, "instances"), v(1)), "transform"),
        "translation_mm",
        sequence([v(0), v(0), v(900000000)]),
      )
      |> ignore
      verify(layout, undef(), undef()) |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "real operator endpoint serves and validates registration without native or provider execution",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let root : V = @host.checked(() => {
          fallback(
            prop(
              prop(global_value("process"), "env"),
              "MOONMOLD_TEST_OUTPUT_ROOT",
            ),
            () => {
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "tmpdir",
                [],
              )
            },
          )
        })
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
            root,
            obj([("recursive", v(true))]),
          ])
        })
        |> ignore
        let workspace : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              root,
              v("registration-http-"),
            ]),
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
            v(fn(resolve : V) -> V {
              return call(server, "listen", [v(0), v("127.0.0.1"), resolve])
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
        let post : V = v(fn(input : V) -> V {
          return invoke(global_value("fetch"), [
            combine(base, v("/api/reference-layout/register-vertices")),
            obj([
              ("method", v("POST")),
              ("headers", obj([("Content-Type", v("application/json"))])),
              ("body", call(global_value("JSON"), "stringify", [input])),
            ]),
          ])
        })
        let response : V = wait(() => invoke(post, [request(undef(), undef())]))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(response, "status"),
            v(200),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => call(response, "json", [])),
          invoke(
            prop(
              prop(api_bindings, "dependency_6"),
              "registerReferenceVertices",
            ),
            [request(undef(), undef())],
          ),
        ])
        |> ignore
        for
          extra in entries(
            sequence([
              obj([("expected_layout_sha256", v("stale"))]),
              obj([
                (
                  "moving",
                  obj([
                    ("instance_id", v("moving")),
                    ("vertex_indices", sequence([v(0), v(0), v(2)])),
                  ]),
                ),
              ]),
              obj([("script", v("print"))]),
            ]),
          ) {
          let rejected : V = wait(() => {
            invoke(post, [request(example(), extra)])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(rejected, "status"),
              v(400),
            ])
          })
          |> ignore
        }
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
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            page,
            make(global_value("RegExp"), [
              v("Register two references with three vertex pairs"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            page,
            make(global_value("RegExp"), [
              v("\\/api\\/reference-layout\\/register-vertices"),
              v(""),
            ]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
