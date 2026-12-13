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
  type_name,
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
let centroid : Ref[V] = Ref(undef())

///|
fn triangle_frame(points : V, label : V) -> V {
  let ab : V = invoke(sub.val, [lookup(points, v(1)), lookup(points, v(0))])
  let ac : V = invoke(sub.val, [lookup(points, v(2)), lookup(points, v(0))])
  let lengths : V = sequence([
    call(
      global_value("Math"),
      "hypot",
      spread([v(call(global_value("Array"), "from", [ab]))]).cast(),
    ),
    call(
      global_value("Math"),
      "hypot",
      spread([v(call(global_value("Array"), "from", [ac]))]).cast(),
    ),
    call(
      global_value("Math"),
      "hypot",
      spread([
        v(
          call(global_value("Array"), "from", [
            invoke(sub.val, [lookup(points, v(2)), lookup(points, v(1))]),
          ]),
        ),
      ]).cast(),
    ),
  ])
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
      v(call(global_value("Array"), "from", [lengths])),
    ]).cast(),
  )
  if truthy(
      v(
        number(
          call(
            global_value("Math"),
            "min",
            spread([v(call(global_value("Array"), "from", [lengths]))]).cast(),
          ),
        ) <=
        number(magnitude) *
        number(prop(global_value("Number"), "EPSILON")) *
        128.0,
      ),
    ) {
    invoke(reject.val, [
      v(
        string(label) +
        " vertices are repeated or too small at this coordinate precision",
      ),
    ])
    |> ignore
  }
  let x : V = invoke(unit.val, [ab])
  let normal : V = invoke(cross.val, [x, invoke(unit.val, [ac])])
  let sine : V = call(
    global_value("Math"),
    "hypot",
    spread([v(call(global_value("Array"), "from", [normal]))]).cast(),
  )
  if truthy(
      fallback(v(!truthy(call(global_value("Number"), "isFinite", [sine]))), () => {
        v(number(sine) <= 1.0e-10)
      }),
    ) {
    invoke(reject.val, [
      v(
        string(label) +
        " vertices are collinear or too nearly collinear for stable registration",
      ),
    ])
    |> ignore
  }
  if truthy(
      v(
        number(lookup(lengths, v(0))) *
        number(lookup(lengths, v(1))) /
        number(
          call(
            global_value("Math"),
            "max",
            spread([v(call(global_value("Array"), "from", [lengths]))]).cast(),
          ),
        ) *
        number(sine) <=
        number(magnitude) *
        number(prop(global_value("Number"), "EPSILON")) *
        128.0,
      ),
    ) {
    invoke(reject.val, [
      v(
        string(label) +
        " triangle altitude is too small at this coordinate precision",
      ),
    ])
    |> ignore
  }
  let z : V = invoke(unit.val, [normal])
  let y : V = invoke(unit.val, [invoke(cross.val, [z, x])])
  return sequence([x, y, z])
}

///|
fn register_reference_vertices(input : V) -> V {
  let fields : V = sequence([
    v("layout"),
    v("moving"),
    v("fixed"),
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
        "Registration requires exactly layout, moving, fixed and both parent identities",
      ),
    ])
    |> ignore
  }
  for key in entries(sequence([v("moving"), v("fixed")])) {
    let choice : V = lookup(input, key)
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(v(!truthy(choice)), () => {
                      v(!same(v(type_name(choice)), v("object")))
                    }),
                    () => call(global_value("Array"), "isArray", [choice]),
                  ),
                  () => {
                    v(
                      !same(
                        prop(
                          call(global_value("Object"), "keys", [choice]),
                          "length",
                        ),
                        v(2),
                      ),
                    )
                  },
                ),
                () => {
                  call(call(global_value("Object"), "keys", [choice]), "some", [
                    v(fn(key : V) -> V {
                      return v(
                        !truthy(
                          call(
                            sequence([v("instance_id"), v("vertex_indices")]),
                            "includes",
                            [key],
                          ),
                        ),
                      )
                    }),
                  ])
                },
              ),
              () => {
                v(
                  !truthy(
                    call(global_value("Array"), "isArray", [
                      prop(choice, "vertex_indices"),
                    ]),
                  ),
                )
              },
            ),
            () => v(!same(prop(prop(choice, "vertex_indices"), "length"), v(3))),
          ),
          () => {
            v(
              !same(
                prop(
                  make(global_value("Set"), [prop(choice, "vertex_indices")]),
                  "size",
                ),
                v(3),
              ),
            )
          },
        ),
      ) {
      invoke(reject.val, [
        v(
          string(key) +
          " requires one instance_id and three distinct ordered vertex_indices",
        ),
      ])
      |> ignore
    }
  }
  if truthy(
      v(
        same(
          prop(prop(input, "moving"), "instance_id"),
          prop(prop(input, "fixed"), "instance_id"),
        ),
      ),
    ) {
    invoke(reject.val, [v("Choose two different reference instances")])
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
      v("Registration requires the current layout and geometry identities"),
    ])
    |> ignore
  }
  let endpoints : V = v(fn(key : V) -> V {
    return call(prop(lookup(input, key), "vertex_indices"), "map", [
      v(fn(vertex_index : V) -> V {
        return invoke(
          prop(prop(api_bindings, "dependency_2"), "resolveReferenceEndpoint"),
          [
            before,
            obj([
              ("instance_id", prop(lookup(input, key), "instance_id")),
              ("vertex_index", vertex_index),
            ]),
            key,
          ],
        )
      }),
    ])
  })
  let moving : V = invoke(endpoints, [v("moving")])
  let fixed : V = invoke(endpoints, [v("fixed")])
  let p : V = call(moving, "map", [
    v(fn(e : V) -> V { return prop(e, "coordinates_mm") }),
  ])
  let q : V = call(fixed, "map", [
    v(fn(e : V) -> V { return prop(e, "coordinates_mm") }),
  ])
  let source_frame : V = triangle_frame(p, v("Moving"))
  let target_frame : V = triangle_frame(q, v("Fixed"))
  let source_center : V = invoke(centroid.val, [p])
  let target_center : V = invoke(centroid.val, [q])
  let centered_p : V = call(p, "map", [
    v(fn(point : V) -> V { return invoke(sub.val, [point, source_center]) }),
  ])
  let centered_q : V = call(q, "map", [
    v(fn(point : V) -> V { return invoke(sub.val, [point, target_center]) }),
  ])
  let ps : V = call(
    global_value("Math"),
    "max",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(centered_p, "map", [
            v(fn(p : V) -> V {
              return call(
                global_value("Math"),
                "hypot",
                spread([v(call(global_value("Array"), "from", [p]))]).cast(),
              )
            }),
          ]),
        ]),
      ),
    ]).cast(),
  )
  let qs : V = call(
    global_value("Math"),
    "max",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(centered_q, "map", [
            v(fn(p : V) -> V {
              return call(
                global_value("Math"),
                "hypot",
                spread([v(call(global_value("Array"), "from", [p]))]).cast(),
              )
            }),
          ]),
        ]),
      ),
    ]).cast(),
  )
  let mut cosine : V = v(0)
  let mut sine : V = v(0)
  for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
    let a : V = call(call(source_frame, "slice", [v(0), v(2)]), "map", [
      v(fn(axis : V) -> V {
        return v(
          number(invoke(dot.val, [axis, lookup(centered_p, i)])) / number(ps),
        )
      }),
    ])
    let b : V = call(call(target_frame, "slice", [v(0), v(2)]), "map", [
      v(fn(axis : V) -> V {
        return v(
          number(invoke(dot.val, [axis, lookup(centered_q, i)])) / number(qs),
        )
      }),
    ])
    ({
      cosine = combine(
        cosine,
        combine(
          v(number(lookup(a, v(0))) * number(lookup(b, v(0)))),
          v(number(lookup(a, v(1))) * number(lookup(b, v(1)))),
        ),
      )
      cosine
    })
    |> ignore
    ({
      sine = combine(
        sine,
        v(
          number(lookup(a, v(0))) * number(lookup(b, v(1))) -
          number(lookup(a, v(1))) * number(lookup(b, v(0))),
        ),
      )
      sine
    })
    |> ignore
  }
  let angle : V = call(global_value("Math"), "atan2", [sine, cosine])
  let c : V = call(global_value("Math"), "cos", [angle])
  let s : V = call(global_value("Math"), "sin", [angle])
  let rotated_frame : V = sequence([
    call(lookup(target_frame, v(0)), "map", [
      v(fn(n : V, i : V) -> V {
        return combine(
          v(number(c) * number(n)),
          v(number(s) * number(lookup(lookup(target_frame, v(1)), i))),
        )
      }),
    ]),
    call(lookup(target_frame, v(0)), "map", [
      v(fn(n : V, i : V) -> V {
        return combine(
          v(-number(s) * number(n)),
          v(number(c) * number(lookup(lookup(target_frame, v(1)), i))),
        )
      }),
    ]),
    lookup(target_frame, v(2)),
  ])
  let rotation : V = call(sequence([v(0), v(1), v(2)]), "map", [
    v(fn(i : V) -> V {
      return call(sequence([v(0), v(1), v(2)]), "map", [
        v(fn(j : V) -> V {
          return call(rotated_frame, "reduce", [
            v(fn(sum : V, axis : V, k : V) -> V {
              return combine(
                sum,
                v(
                  number(lookup(axis, i)) *
                  number(lookup(lookup(source_frame, k), j)),
                ),
              )
            }),
            v(0),
          ])
        }),
      ])
    }),
  ])
  let mut map_value : V = undef()
  map_value = v(fn(point : V) -> V {
    return call(rotation, "map", [
      v(fn(row : V, i : V) -> V {
        return combine(
          lookup(target_center, i),
          invoke(dot.val, [row, invoke(sub.val, [point, source_center])]),
        )
      }),
    ])
  })
  let candidate : V = invoke(global_value("structuredClone"), [
    prop(before, "layout"),
  ])
  let item : V = call(prop(candidate, "instances"), "find", [
    v(fn(item : V) -> V {
      return v(
        same(prop(item, "id"), prop(prop(input, "moving"), "instance_id")),
      )
    }),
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
          prop(prop(api_bindings, "dependency_4"), "rotateReferencePoint"),
          [axis, prop(old, "rotation_deg")],
        )
      }),
    ],
  )
  let angles : V = invoke(
    prop(prop(api_bindings, "dependency_4"), "referenceRotationFromMatrix"),
    [
      call(rotation, "map", [
        v(fn(row : V) -> V {
          return call(columns, "map", [
            v(fn(column : V) -> V { return invoke(dot.val, [row, column]) }),
          ])
        }),
      ]),
    ],
  )
  let mesh : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "importReferenceMesh"),
    [prop(item, "source")],
  )
  let local_value : V = call(prop(mesh, "vertices"), "map", [
    v(fn(point : V) -> V {
      return invoke(
        prop(prop(api_bindings, "dependency_4"), "rotateReferencePoint"),
        [
          call(point, "map", [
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
    v(fn(i : V) -> V {
      return call(
        global_value("Math"),
        "min",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(local_value, "map", [
                v(fn(p : V) -> V { return lookup(p, i) }),
              ]),
            ]),
          ),
        ]).cast(),
      )
    }),
  ])
  let max : V = call(sequence([v(0), v(1), v(2)]), "map", [
    v(fn(i : V) -> V {
      return call(
        global_value("Math"),
        "max",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(local_value, "map", [
                v(fn(p : V) -> V { return lookup(p, i) }),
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
  let anchor : V = invoke(map_value, [lookup(p, v(0))])
  put(prop(item, "transform"), "rotation_deg", angles) |> ignore
  put(
    prop(item, "transform"),
    "translation_mm",
    call(anchor, "map", [
      v(fn(n : V, i : V) -> V {
        return v(
          number(n) -
          number(
            lookup(
              lookup(
                local_value,
                lookup(prop(prop(input, "moving"), "vertex_indices"), v(0)),
              ),
              i,
            ),
          ) -
          number(lookup(ground, i)),
        )
      }),
    ]),
  )
  |> ignore
  let next : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [candidate],
  )
  let part : V = call(prop(before, "parts"), "find", [
    v(fn(part : V) -> V { return v(same(prop(part, "id"), prop(item, "id"))) }),
  ])
  let magnitude : V = call(
    global_value("Math"),
    "max",
    spread([
      sequence([v(1)]),
      v(
        call(global_value("Array"), "from", [
          call(prop(prop(before, "bounds"), "min"), "map", [
            prop(global_value("Math"), "abs"),
          ]),
        ]),
      ),
      v(
        call(global_value("Array"), "from", [
          call(prop(prop(before, "bounds"), "max"), "map", [
            prop(global_value("Math"), "abs"),
          ]),
        ]),
      ),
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
  )
  let tolerance : V = v(
    number(magnitude) * number(prop(global_value("Number"), "EPSILON")) * 512.0,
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
    let wanted : V = invoke(map_value, [lookup(prop(before, "vertices"), i)])
    if truthy(
        call(lookup(prop(next, "vertices"), i), "some", [
          v(fn(n : V, k : V) -> V {
            return v(
              number(
                call(global_value("Math"), "abs", [
                  v(number(n) - number(lookup(wanted, k))),
                ]),
              ) >
              number(tolerance),
            )
          }),
        ]),
      ) {
      invoke(reject.val, [
        v("Registration cannot be represented accurately at these coordinates"),
      ])
      |> ignore
    }
  }
  let residuals : V = call(moving, "map", [
    v(fn(endpoint : V, i : V) -> V {
      let after : V = lookup(
        prop(next, "vertices"),
        prop(endpoint, "layout_vertex_index"),
      )
      let delta : V = invoke(sub.val, [after, lookup(q, i)])
      return obj([
        ("pair", combine(i, v(1))),
        ("moving_vertex_index", prop(endpoint, "vertex_index")),
        ("fixed_vertex_index", prop(lookup(fixed, i), "vertex_index")),
        ("before_mm", lookup(p, i)),
        ("target_mm", lookup(q, i)),
        ("after_mm", after),
        ("delta_mm", delta),
        (
          "distance_mm",
          call(
            global_value("Math"),
            "hypot",
            spread([v(call(global_value("Array"), "from", [delta]))]).cast(),
          ),
        ),
      ])
    }),
  ])
  let lengths : V = v(fn(points : V) -> V {
    return call(
      sequence([
        sequence([v(0), v(1)]),
        sequence([v(1), v(2)]),
        sequence([v(2), v(0)]),
      ]),
      "map",
      [
        v(fn(arg_0 : V) -> V {
          let group_6505 : V = arg_0
          let a : V = opt(group_6505, "0")
          let b : V = opt(group_6505, "1")
          return call(
            global_value("Math"),
            "hypot",
            spread([
              v(
                call(global_value("Array"), "from", [
                  invoke(sub.val, [lookup(points, b), lookup(points, a)]),
                ]),
              ),
            ]).cast(),
          )
        }),
      ],
    )
  })
  put(
    next,
    "registration",
    obj([
      ("contract_id", v("moonmold.reference-registration.v1")),
      ("method", v("three-pair-proper-rigid-least-squares")),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("parent_geometry_sha256", prop(before, "geometry_sha256")),
      ("layout_sha256", prop(next, "layout_sha256")),
      ("geometry_sha256", prop(next, "geometry_sha256")),
      (
        "moving",
        invoke(global_value("structuredClone"), [prop(input, "moving")]),
      ),
      ("fixed", invoke(global_value("structuredClone"), [prop(input, "fixed")])),
      ("moving_endpoints", moving),
      ("fixed_endpoints", fixed),
      ("world_rotation", rotation),
      ("source_centroid_mm", source_center),
      ("target_centroid_mm", target_center),
      (
        "world_translation_mm",
        call(target_center, "map", [
          v(fn(n : V, i : V) -> V {
            return v(
              number(n) -
              number(invoke(dot.val, [lookup(rotation, i), source_center])),
            )
          }),
        ]),
      ),
      ("before_transform", old),
      (
        "after_transform",
        invoke(global_value("structuredClone"), [prop(item, "transform")]),
      ),
      ("residuals", residuals),
      (
        "rms_residual_mm",
        v(
          number(
            call(
              global_value("Math"),
              "hypot",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(residuals, "map", [
                      v(fn(r : V) -> V { return prop(r, "distance_mm") }),
                    ]),
                  ]),
                ),
              ]).cast(),
            ),
          ) /
          number(call(global_value("Math"), "sqrt", [v(3)])),
        ),
      ),
      (
        "max_residual_mm",
        call(
          global_value("Math"),
          "max",
          spread([
            v(
              call(global_value("Array"), "from", [
                call(residuals, "map", [
                  v(fn(r : V) -> V { return prop(r, "distance_mm") }),
                ]),
              ]),
            ),
          ]).cast(),
        ),
      ),
      ("moving_edge_lengths_mm", invoke(lengths, [p])),
      ("fixed_edge_lengths_mm", invoke(lengths, [q])),
      ("numerical_tolerance_mm", tolerance),
      ("frame", v("placed-world-xyz-mm")),
      ("physical_authority", v(false)),
      (
        "qualification",
        v(
          "One-time least-squares rotation and translation of the moving reference only; no scaling or reflection. Ordered pairs minimize summed squared distance. Unequal triangles cannot match all three vertices, so inspect every residual. Residuals measure only these chosen represented vertices, not whole-mesh agreement or source accuracy. Original sources, scales, center/ground preferences and other placements remain. IEEE double precision applies. No persistent constraint, collision, engineering or physical-suitability assessment.",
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
        v("invalid-reference-registration"),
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
  centroid.val = v(fn(points : V) -> V {
    return call(lookup(points, v(0)), "map", [
      v(fn(n : V, i : V) -> V {
        return combine(
          combine(
            n,
            v((number(lookup(lookup(points, v(1)), i)) - number(n)) / 3.0),
          ),
          v((number(lookup(lookup(points, v(2)), i)) - number(n)) / 3.0),
        )
      }),
    ])
  })
  obj([("registerReferenceVertices", v(register_reference_vertices))])
}
