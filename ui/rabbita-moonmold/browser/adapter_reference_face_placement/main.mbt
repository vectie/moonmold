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
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  spread,
  fallback,
  type_name,
  scalar,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
let sub : Ref[V] = Ref(undef())

///|
let dot : Ref[V] = Ref(undef())

///|
let cross : Ref[V] = Ref(undef())

///|
let unit : Ref[V] = Ref(undef())

///|
fn place_reference_face(input : V) -> V {
  let fields : V = sequence([
    v("layout"),
    v("instance_id"),
    v("triangle_index"),
    v("height_mm"),
    v("expected_layout_sha256"),
    v("expected_geometry_sha256"),
  ])
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(v(!truthy(input)), () => {
              v(!same(v(type_name(input)), v("object")))
            }),
            () => call(global_value("Array"), "isArray", [input]),
          ),
          () => {
            v(
              !same(
                prop(call(global_value("Object"), "keys", [input]), "length"),
                prop(fields, "length"),
              ),
            )
          },
        ),
        () => {
          call(call(global_value("Object"), "keys", [input]), "some", [
            v(fn(key : V) -> V {
              return v(!truthy(call(fields, "includes", [key])))
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [
      v(
        "Face placement requires exactly layout, instance, triangle, height and both parent identities",
      ),
    ])
    |> ignore
  }
  if truthy(
      fallback(
        v(
          !truthy(
            call(global_value("Number"), "isSafeInteger", [
              prop(input, "triangle_index"),
            ]),
          ),
        ),
        () => v(number(prop(input, "triangle_index")) < 0.0),
      ),
    ) {
    invoke(reject.val, [v("triangle_index must be a zero-based integer")])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(
          v(!same(v(type_name(prop(input, "height_mm"))), v("number"))),
          () => {
            v(
              !truthy(
                call(global_value("Number"), "isFinite", [
                  prop(input, "height_mm"),
                ]),
              ),
            )
          },
        ),
        () => {
          v(
            number(
              call(global_value("Math"), "abs", [prop(input, "height_mm")]),
            ) >
            1000000000.0,
          )
        },
      ),
    ) {
    invoke(reject.val, [v("height_mm must be finite within ±1000000000 mm")])
    |> ignore
  }
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  if truthy(
      fallback(
        v(
          !same(
            prop(input, "expected_layout_sha256"),
            prop(before, "layout_sha256"),
          ),
        ),
        () => {
          v(
            !same(
              prop(input, "expected_geometry_sha256"),
              prop(before, "geometry_sha256"),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v("Face placement requires the current layout and geometry identities"),
    ])
    |> ignore
  }
  let part : V = call(prop(before, "parts"), "find", [
    v(fn(item : V) -> V {
      return v(same(prop(item, "id"), prop(input, "instance_id")))
    }),
  ])
  if truthy(
      fallback(v(!truthy(part)), () => {
        v(
          number(prop(input, "triangle_index")) >=
          scalar(prop(part, "triangle_range"), "count"),
        )
      }),
    ) {
    invoke(reject.val, [
      v("Choose an existing instance and a current local triangle"),
    ])
    |> ignore
  }
  let indices : V = lookup(
    prop(before, "triangles"),
    combine(
      prop(prop(part, "triangle_range"), "start"),
      prop(input, "triangle_index"),
    ),
  )
  let points : V = call(indices, "map", [
    v(fn(i : V) -> V { return lookup(prop(before, "vertices"), i) }),
  ])
  let group_2239 : V = points
  let a : V = opt(group_2239, "0")
  let b : V = opt(group_2239, "1")
  let c : V = opt(group_2239, "2")
  let ab : V = invoke(sub.val, [b, a])
  let ac : V = invoke(sub.val, [c, a])
  let length : V = call(
    global_value("Math"),
    "hypot",
    spread([v(call(global_value("Array"), "from", [ab]))]).cast(),
  )
  let other_length : V = call(
    global_value("Math"),
    "hypot",
    spread([v(call(global_value("Array"), "from", [ac]))]).cast(),
  )
  let magnitude : V = call(
    global_value("Math"),
    "max",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(call(points, "flat", []), "map", [
            prop(global_value("Math"), "abs"),
          ]),
        ]),
      ),
      sequence([length]),
      sequence([other_length]),
    ]).cast(),
  )
  let resolution : V = v(
    number(magnitude) * number(prop(global_value("Number"), "EPSILON")) * 128.0,
  )
  if truthy(
      v(
        number(call(global_value("Math"), "min", [length, other_length])) <=
        number(resolution),
      ),
    ) {
    invoke(reject.val, [
      v("Selected triangle is too small at this coordinate precision"),
    ])
    |> ignore
  }
  let x : V = invoke(unit.val, [ab])
  let cross_direction : V = invoke(cross.val, [x, invoke(unit.val, [ac])])
  let sine : V = call(
    global_value("Math"),
    "hypot",
    spread([v(call(global_value("Array"), "from", [cross_direction]))]).cast(),
  )
  if truthy(
      fallback(v(!truthy(call(global_value("Number"), "isFinite", [sine]))), () => {
        v(number(sine) <= 1.0e-10)
      }),
    ) {
    invoke(reject.val, [
      v(
        "Selected triangle is degenerate or too nearly collinear for stable placement",
      ),
    ])
    |> ignore
  }
  let z : V = invoke(unit.val, [cross_direction])
  let y : V = invoke(unit.val, [invoke(cross.val, [z, x])])
  let frame : V = sequence([x, y, z])
  let anchor : V = sequence([
    lookup(a, v(0)),
    lookup(a, v(1)),
    prop(input, "height_mm"),
  ])
  let candidate : V = invoke(global_value("structuredClone"), [
    prop(before, "layout"),
  ])
  let item : V = call(prop(candidate, "instances"), "find", [
    v(fn(item : V) -> V { return v(same(prop(item, "id"), prop(part, "id"))) }),
  ])
  let old : V = invoke(global_value("structuredClone"), [
    prop(item, "transform"),
  ])
  let columns : V = call(
    sequence([
      sequence([v(1), v(0), v(0)]),
      sequence([v(0), v(1), v(0)]),
      sequence([v(0), v(0), v(1)]),
    ]),
    "map",
    [
      v(fn(axis : V) -> V {
        return invoke(
          prop(prop(api_bindings, "dependency_3"), "rotateReferencePoint"),
          [axis, prop(old, "rotation_deg")],
        )
      }),
    ],
  )
  let angles : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "referenceRotationFromMatrix"),
    [
      call(frame, "map", [
        v(fn(axis : V) -> V {
          return call(columns, "map", [
            v(fn(column : V) -> V { return invoke(dot.val, [axis, column]) }),
          ])
        }),
      ]),
    ],
  )
  let mesh : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "importReferenceMesh"),
    [prop(item, "source")],
  )
  let local_value : V = call(prop(mesh, "vertices"), "map", [
    v(fn(p : V) -> V {
      return invoke(
        prop(prop(api_bindings, "dependency_3"), "rotateReferencePoint"),
        [
          call(p, "map", [
            v(fn(n : V) -> V {
              return v(number(n) * number(prop(old, "scale")))
            }),
          ]),
          angles,
        ],
      )
    }),
  ])
  let min : V = call(sequence([v(0), v(1), v(2)]), "map", [
    v(fn(axis : V) -> V {
      return call(
        global_value("Math"),
        "min",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(local_value, "map", [
                v(fn(p : V) -> V { return lookup(p, axis) }),
              ]),
            ]),
          ),
        ]).cast(),
      )
    }),
  ])
  let max : V = call(sequence([v(0), v(1), v(2)]), "map", [
    v(fn(axis : V) -> V {
      return call(
        global_value("Math"),
        "max",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(local_value, "map", [
                v(fn(p : V) -> V { return lookup(p, axis) }),
              ]),
            ]),
          ),
        ]).cast(),
      )
    }),
  ])
  let ground : V = if truthy(prop(old, "center_and_ground")) {
    sequence([
      v(-number(combine(lookup(min, v(0)), lookup(max, v(0)))) / 2.0),
      v(-number(combine(lookup(min, v(1)), lookup(max, v(1)))) / 2.0),
      v(-number(lookup(min, v(2)))),
    ])
  } else {
    sequence([v(0), v(0), v(0)])
  }
  put(prop(item, "transform"), "rotation_deg", angles) |> ignore
  put(
    prop(item, "transform"),
    "translation_mm",
    call(anchor, "map", [
      v(fn(n : V, axis : V) -> V {
        return v(
          number(n) -
          number(
            lookup(
              lookup(
                local_value,
                v(
                  number(lookup(indices, v(0))) -
                  number(prop(prop(part, "vertex_range"), "start")),
                ),
              ),
              axis,
            ),
          ) -
          number(lookup(ground, axis)),
        )
      }),
    ]),
  )
  |> ignore
  let next : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [candidate],
  )
  let tolerance : V = v(
    number(
      call(
        global_value("Math"),
        "max",
        spread([
          sequence([v(1)]),
          sequence([magnitude]),
          sequence([
            call(global_value("Math"), "abs", [prop(input, "height_mm")]),
          ]),
          v(
            call(global_value("Array"), "from", [
              call(prop(prop(next, "bounds"), "min"), "map", [
                prop(global_value("Math"), "abs"),
              ]),
            ]),
          ),
          v(
            call(global_value("Array"), "from", [
              call(prop(prop(next, "bounds"), "max"), "map", [
                prop(global_value("Math"), "abs"),
              ]),
            ]),
          ),
        ]).cast(),
      ),
    ) *
    number(prop(global_value("Number"), "EPSILON")) *
    256.0,
  )
  for i = prop(prop(part, "vertex_range"), "start")
      truthy(
       v(
         number(i) <
         number(
           combine(
             prop(prop(part, "vertex_range"), "start"),
             prop(prop(part, "vertex_range"), "count"),
           ),
         ),
       ),
     )
      i = v(number(i) + 1.0) {
    let wanted : V = call(frame, "map", [
      v(fn(axis : V, n : V) -> V {
        return combine(
          lookup(anchor, n),
          invoke(dot.val, [
            axis,
            invoke(sub.val, [lookup(prop(before, "vertices"), i), a]),
          ]),
        )
      }),
    ])
    if truthy(
        call(lookup(prop(next, "vertices"), i), "some", [
          v(fn(n : V, axis : V) -> V {
            return v(
              number(
                call(global_value("Math"), "abs", [
                  v(number(n) - number(lookup(wanted, axis))),
                ]),
              ) >
              number(tolerance),
            )
          }),
        ]),
      ) {
      invoke(reject.val, [
        v(
          "Face placement cannot be represented accurately at these coordinates",
        ),
      ])
      |> ignore
    }
  }
  let after_points : V = call(indices, "map", [
    v(fn(i : V) -> V { return lookup(prop(next, "vertices"), i) }),
  ])
  if truthy(
      fallback(
        fallback(
          call(after_points, "some", [
            v(fn(p : V) -> V {
              return v(
                number(
                  call(global_value("Math"), "abs", [
                    v(
                      number(lookup(p, v(2))) - number(prop(input, "height_mm")),
                    ),
                  ]),
                ) >
                number(tolerance),
              )
            }),
          ]),
          () => {
            v(
              number(lookup(lookup(after_points, v(1)), v(0))) <=
              number(lookup(lookup(after_points, v(0)), v(0))),
            )
          },
        ),
        () => {
          v(
            number(lookup(lookup(after_points, v(2)), v(1))) <=
            number(lookup(lookup(after_points, v(0)), v(1))),
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v("Face placement cannot retain its right-handed frame at this precision"),
    ])
    |> ignore
  }
  put(
    next,
    "face_placement",
    obj([
      ("contract_id", v("moonmold.reference-face-placement.v1")),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("parent_geometry_sha256", prop(before, "geometry_sha256")),
      ("layout_sha256", prop(next, "layout_sha256")),
      ("geometry_sha256", prop(next, "geometry_sha256")),
      ("instance_id", prop(part, "id")),
      ("triangle_index", prop(input, "triangle_index")),
      (
        "vertex_indices",
        call(indices, "map", [
          v(fn(i : V) -> V {
            return v(
              number(i) - number(prop(prop(part, "vertex_range"), "start")),
            )
          }),
        ]),
      ),
      ("height_mm", prop(input, "height_mm")),
      ("before_vertices_mm", points),
      ("after_vertices_mm", after_points),
      ("anchor_mm", anchor),
      ("world_to_face_rotation", frame),
      ("before_transform", old),
      (
        "after_transform",
        invoke(global_value("structuredClone"), [prop(item, "transform")]),
      ),
      ("tolerance_mm", tolerance),
      (
        "max_height_residual_mm",
        call(
          global_value("Math"),
          "max",
          spread([
            v(
              call(global_value("Array"), "from", [
                call(after_points, "map", [
                  v(fn(p : V) -> V {
                    return call(global_value("Math"), "abs", [
                      v(
                        number(lookup(p, v(2))) -
                        number(prop(input, "height_mm")),
                      ),
                    ])
                  }),
                ]),
              ]),
            ),
          ]).cast(),
        ),
      ),
      ("frame", v("world-xy-mm-first-edge-positive-x-normal-positive-z")),
      ("physical_authority", v(false)),
      (
        "qualification",
        v(
          "One-time rigid reference placement. First vertex retains world XY at requested Z; first-to-second edge points +X and triangle normal +Z. Original sources, scale, center/ground preference and other instances are retained. IEEE double-precision residuals remain. No persistent constraint, collision, engineering or physical-suitability assessment.",
        ),
      ),
    ]),
  )
  |> ignore
  return next
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-face-placement"),
        message,
      ]),
    )
  })
  sub.val = v(fn(a : V, b : V) -> V {
    return call(a, "map", [
      v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(b, i))) }),
    ])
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
  unit.val = v(fn(p : V) -> V {
    return call(p, "map", [
      v(fn(n : V) -> V {
        return v(
          number(n) /
          number(
            call(
              global_value("Math"),
              "hypot",
              spread([v(call(global_value("Array"), "from", [p]))]).cast(),
            ),
          ),
        )
      }),
    ])
  })
  obj([("placeReferenceFace", v(place_reference_face))])
}
