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
  spread,
  fallback,
  then_value,
  type_name,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_cut_contract : Ref[V] = Ref(undef())

///|
let k_cut_max_file_bytes : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
let hash : Ref[V] = Ref(undef())

///|
let object_value : Ref[V] = Ref(undef())

///|
let nonzero_area : Ref[V] = Ref(undef())

///|
fn clip_part(composed : V, part : V, plane : V) -> V {
  let axis : V = call(sequence([v("x"), v("y"), v("z")]), "indexOf", [
    prop(plane, "axis"),
  ])
  let position : V = prop(plane, "position_mm")
  let sign : V = if truthy(v(same(prop(plane, "keep"), v("positive")))) {
    v(1)
  } else {
    v(-1.0)
  }
  let vertices : V = sequence([])
  let triangles : V = sequence([])
  let triangle_sources : V = sequence([])
  let indices : V = make(global_value("Map"), [])
  let points : V = make(global_value("Map"), [])
  let point : V = v(fn(key : V) -> V { return call(points, "get", [key]) })
  let original : V = v(fn(index : V) -> V {
    let key : V = v("v" + string(index))
    if truthy(v(!truthy(call(points, "has", [key])))) {
      call(points, "set", [
        key,
        lookup(
          prop(composed, "vertices"),
          combine(prop(prop(part, "vertex_range"), "start"), index),
        ),
      ])
      |> ignore
    }
    return key
  })
  let distance : V = v(fn(key : V) -> V {
    return v(
      number(sign) *
      (number(lookup(invoke(point, [key]), axis)) - number(position)),
    )
  })
  let intersection : V = v(fn(a : V, b : V) -> V {
    if truthy(v(same(lookup(invoke(point, [a]), axis), position))) {
      return a
    }
    if truthy(v(same(lookup(invoke(point, [b]), axis), position))) {
      return b
    }
    let group_1821 : V = if truthy(v(@host.string(a) < @host.string(b))) {
      sequence([a, b])
    } else {
      sequence([b, a])
    }
    let first : V = opt(group_1821, "0")
    let second : V = opt(group_1821, "1")
    let key : V = v(string(first) + ":" + string(second))
    if truthy(v(!truthy(call(points, "has", [key])))) {
      let p : V = invoke(point, [first])
      let q : V = invoke(point, [second])
      let t : V = v(
        (number(position) - number(lookup(p, axis))) /
        (number(lookup(q, axis)) - number(lookup(p, axis))),
      )
      let cut : V = call(p, "map", [
        v(fn(n : V, i : V) -> V {
          return if truthy(v(same(i, axis))) {
            position
          } else {
            combine(n, v((number(lookup(q, i)) - number(n)) * number(t)))
          }
        }),
      ])
      if truthy(
          call(cut, "some", [
            v(fn(n : V) -> V {
              return fallback(
                v(!truthy(call(global_value("Number"), "isFinite", [n]))),
                () => {
                  v(
                    number(call(global_value("Math"), "abs", [n])) >
                    1000000000.0,
                  )
                },
              )
            }),
          ]),
        ) {
        invoke(reject.val, [v("Cut intersection exceeds the coordinate range")])
        |> ignore
      }
      call(points, "set", [key, cut]) |> ignore
    }
    return key
  })
  let index : V = v(fn(key : V) -> V {
    if truthy(v(!truthy(call(indices, "has", [key])))) {
      call(indices, "set", [key, prop(vertices, "length")]) |> ignore
      call(vertices, "push", [invoke(point, [key])]) |> ignore
    }
    return call(indices, "get", [key])
  })
  let counts : V = obj([
    ("unchanged_triangles", v(0)),
    ("crossed_triangles", v(0)),
    ("excluded_triangles", v(0)),
    ("boundary_only_triangles", v(0)),
    ("precision_discarded_triangles", v(0)),
  ])
  for local_value = v(0)
      truthy(
       v(number(local_value) < scalar(prop(part, "triangle_range"), "count")),
     )
      local_value = v(number(local_value) + 1.0) {
    let face : V = call(
      lookup(
        prop(composed, "triangles"),
        combine(prop(prop(part, "triangle_range"), "start"), local_value),
      ),
      "map",
      [
        v(fn(i : V) -> V {
          return invoke(original, [
            v(number(i) - number(prop(prop(part, "vertex_range"), "start"))),
          ])
        }),
      ],
    )
    let ds : V = call(face, "map", [distance])
    if truthy(
        call(ds, "every", [v(fn(d : V) -> V { return v(number(d) >= 0.0) })]),
      ) {
      ({
        let prior = prop(counts, "unchanged_triangles")
        put(
          counts,
          "unchanged_triangles",
          combine(prop(counts, "unchanged_triangles"), v(1)),
        )
        |> ignore
        prior
      })
      |> ignore
    } else if truthy(
        call(ds, "every", [v(fn(d : V) -> V { return v(number(d) < 0.0) })]),
      ) {
      ({
        let prior = prop(counts, "excluded_triangles")
        put(
          counts,
          "excluded_triangles",
          combine(prop(counts, "excluded_triangles"), v(1)),
        )
        |> ignore
        prior
      })
      |> ignore
      continue
    } else if truthy(
        v(
          !truthy(
            call(ds, "some", [v(fn(d : V) -> V { return v(number(d) > 0.0) })]),
          ),
        ),
      ) {
      ({
        let prior = prop(counts, "boundary_only_triangles")
        put(
          counts,
          "boundary_only_triangles",
          combine(prop(counts, "boundary_only_triangles"), v(1)),
        )
        |> ignore
        prior
      })
      |> ignore
      continue
    } else {
      ({
        let prior = prop(counts, "crossed_triangles")
        put(
          counts,
          "crossed_triangles",
          combine(prop(counts, "crossed_triangles"), v(1)),
        )
        |> ignore
        prior
      })
      |> ignore
    }
    let polygon : V = sequence([])
    for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
      let a : V = lookup(face, i)
      let b : V = lookup(face, v(number(combine(i, v(1))).mod(3.0)))
      let ai : V = v(number(invoke(distance, [a])) >= 0.0)
      let bi : V = v(number(invoke(distance, [b])) >= 0.0)
      if truthy(ai) {
        call(polygon, "push", [a]) |> ignore
      }
      if truthy(v(!same(ai, bi))) {
        call(polygon, "push", [invoke(intersection, [a, b])]) |> ignore
      }
    }
    let unique : V = call(polygon, "filter", [
      v(fn(key : V, i : V) -> V {
        return fallback(v(same(i, v(0))), () => {
          v(!same(key, lookup(polygon, v(number(i) - 1.0))))
        })
      }),
    ])
    if truthy(
        then_value(v(scalar(unique, "length") > 1.0), () => {
          v(same(lookup(unique, v(0)), call(unique, "at", [v(-1.0)])))
        }),
      ) {
      call(unique, "pop", []) |> ignore
    }
    for i = v(1)
        truthy(v(number(combine(i, v(1))) < scalar(unique, "length")))
        i = v(number(i) + 1.0) {
      let keys : V = sequence([
        lookup(unique, v(0)),
        lookup(unique, i),
        lookup(unique, combine(i, v(1))),
      ])
      if truthy(
          v(
            !truthy(
              invoke(
                nonzero_area.val,
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      call(keys, "map", [point]),
                    ]),
                  ),
                ]).cast(),
              ),
            ),
          ),
        ) {
        ({
          let prior = prop(counts, "precision_discarded_triangles")
          put(
            counts,
            "precision_discarded_triangles",
            combine(prop(counts, "precision_discarded_triangles"), v(1)),
          )
          |> ignore
          prior
        })
        |> ignore
        continue
      }
      call(triangles, "push", [call(keys, "map", [index])]) |> ignore
      call(triangle_sources, "push", [local_value]) |> ignore
      if truthy(
          fallback(v(scalar(triangles, "length") > 40000.0), () => {
            v(scalar(vertices, "length") > 40000.0)
          }),
        ) {
        invoke(reject.val, [
          v(
            "Cut exceeds 40000 vertices or triangles; split the input into smaller selections",
          ),
        ])
        |> ignore
      }
    }
  }
  return obj([
    ("vertices", vertices),
    ("triangles", triangles),
    ("triangleSources", triangle_sources),
    ("counts", counts),
  ])
}

///|
fn cut_reference_layout(input : V) -> V {
  invoke(object_value.val, [
    input,
    sequence([v("contract_id"), v("layout"), v("instance_ids"), v("plane")]),
    v("cut request"),
  ])
  |> ignore
  if truthy(
      then_value(v(!same(prop(input, "contract_id"), undef())), () => {
        v(!same(prop(input, "contract_id"), k_cut_contract.val))
      }),
    ) {
    invoke(reject.val, [v("contract_id must be " + string(k_cut_contract.val))])
    |> ignore
  }
  let ids : V = prop(input, "instance_ids")
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              v(!truthy(call(global_value("Array"), "isArray", [ids]))),
              () => v(scalar(ids, "length") < 1.0),
            ),
            () => v(scalar(ids, "length") > 16.0),
          ),
          () => {
            call(ids, "some", [
              v(fn(id : V) -> V {
                return v(!same(v(type_name(id)), v("string")))
              }),
            ])
          },
        ),
        () => {
          v(
            !same(
              prop(make(global_value("Set"), [ids]), "size"),
              prop(ids, "length"),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v("instance_ids needs 1 through 16 unique instance IDs"),
    ])
    |> ignore
  }
  invoke(object_value.val, [
    prop(input, "plane"),
    sequence([v("axis"), v("position_mm"), v("keep")]),
    v("plane"),
  ])
  |> ignore
  let group_4648 : V = prop(input, "plane")
  let axis : V = prop(group_4648, "axis")
  let position_mm : V = prop(group_4648, "position_mm")
  let keep : V = prop(group_4648, "keep")
  if truthy(
      v(!truthy(call(sequence([v("x"), v("y"), v("z")]), "includes", [axis]))),
    ) {
    invoke(reject.val, [v("plane axis must be x, y or z")]) |> ignore
  }
  if truthy(
      fallback(
        fallback(v(!same(v(type_name(position_mm)), v("number"))), () => {
          v(!truthy(call(global_value("Number"), "isFinite", [position_mm])))
        }),
        () => {
          v(
            number(call(global_value("Math"), "abs", [position_mm])) >
            1000000000.0,
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v("plane position_mm must be finite and within ±1000000000"),
    ])
    |> ignore
  }
  if truthy(
      v(
        !truthy(
          call(sequence([v("positive"), v("negative")]), "includes", [keep]),
        ),
      ),
    ) {
    invoke(reject.val, [v("plane keep must be positive or negative")]) |> ignore
  }
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  if truthy(
      call(ids, "some", [
        v(fn(id : V) -> V {
          return v(
            !truthy(
              call(prop(before, "parts"), "some", [
                v(fn(part : V) -> V { return v(same(prop(part, "id"), id)) }),
              ]),
            ),
          )
        }),
      ]),
    ) {
    invoke(reject.val, [v("Every cut instance must exist in the layout")])
    |> ignore
  }
  let plane : V = obj([
    ("axis", axis),
    (
      "position_mm",
      if truthy(v(same(position_mm, v(0)))) {
        v(0)
      } else {
        position_mm
      },
    ),
    ("keep", keep),
  ])
  let instance_ids : V = call(
    call(prop(before, "parts"), "filter", [
      v(fn(part : V) -> V { return call(ids, "includes", [prop(part, "id")]) }),
    ]),
    "map",
    [v(fn(part : V) -> V { return prop(part, "id") })],
  )
  let recipe : V = obj([
    ("contract_id", k_cut_contract.val),
    ("layout", prop(before, "layout")),
    ("instance_ids", instance_ids),
    ("plane", plane),
  ])
  let recipe_hash : V = invoke(hash.val, [recipe])
  let recipe_text : V = combine(
    call(global_value("JSON"), "stringify", [recipe, absent, v(2)]),
    v("\n"),
  )
  if truthy(
      v(
        number(call(global_value("Buffer"), "byteLength", [recipe_text])) >
        number(k_cut_max_file_bytes.val),
      ),
    ) {
    invoke(reject.val, [v("Saved cut recipe exceeds 3100000 bytes")]) |> ignore
  }
  let instances : V = sequence([])
  let observations : V = sequence([])
  for i = v(0)
      truthy(v(number(i) < scalar(prop(before, "parts"), "length")))
      i = v(number(i) + 1.0) {
    let part : V = lookup(prop(before, "parts"), i)
    let instance : V = lookup(prop(prop(before, "layout"), "instances"), i)
    if truthy(v(!truthy(call(ids, "includes", [prop(part, "id")])))) {
      call(instances, "push", [instance]) |> ignore
      continue
    }
    let clipped : V = clip_part(before, part, plane)
    let observation : V = merge([
      obj([
        ("instance_id", prop(part, "id")),
        ("source_sha256", prop(part, "source_sha256")),
        ("source_format", prop(part, "source_format")),
        ("source_units", prop(part, "source_units")),
        ("source_transform", prop(part, "transform")),
        ("source_losses", prop(part, "losses")),
        ("parent_vertex_range", prop(part, "vertex_range")),
        ("parent_triangle_range", prop(part, "triangle_range")),
        (
          "status",
          if truthy(prop(prop(clipped, "triangles"), "length")) {
            v("retained-derived")
          } else {
            v("removed-empty")
          },
        ),
        ("output_triangle_count", prop(prop(clipped, "triangles"), "length")),
        (
          "output_triangle_parent_local_indices",
          prop(clipped, "triangleSources"),
        ),
      ]),
      prop(clipped, "counts"),
      obj([]),
    ])
    call(observations, "push", [observation]) |> ignore
    if truthy(v(!truthy(prop(prop(clipped, "triangles"), "length")))) {
      continue
    }
    let obj_value : V = combine(
      combine(
        combine(
          combine(
            v(
              "# MoonMold open surface cut; units mm; no caps\n# parent layout " +
              string(prop(before, "layout_sha256")) +
              "\n# source bytes " +
              string(prop(part, "source_sha256")) +
              "\n# cut recipe " +
              string(recipe_hash) +
              "\n# world " +
              string(prop(plane, "axis")) +
              " " +
              string(
                if truthy(v(same(prop(plane, "keep"), v("positive")))) {
                  v(">=")
                } else {
                  v("<=")
                },
              ) +
              " " +
              string(prop(plane, "position_mm")) +
              " mm\n",
            ),
            call(
              call(prop(clipped, "vertices"), "map", [
                v(fn(p : V) -> V {
                  return v("v " + string(call(p, "join", [v(" ")])))
                }),
              ]),
              "join",
              [v("\n")],
            ),
          ),
          v("\n"),
        ),
        call(
          call(prop(clipped, "triangles"), "map", [
            v(fn(face : V) -> V {
              return v(
                "f " +
                string(
                  call(
                    call(face, "map", [
                      v(fn(n : V) -> V { return combine(n, v(1)) }),
                    ]),
                    "join",
                    [v(" ")],
                  ),
                ),
              )
            }),
          ]),
          "join",
          [v("\n")],
        ),
      ),
      v("\n"),
    )
    if truthy(
        v(
          number(call(global_value("Buffer"), "byteLength", [obj_value])) >
          400000.0,
        ),
      ) {
      invoke(reject.val, [
        v(
          string(prop(part, "id")) +
          ": derived cut source exceeds 400000 bytes; use a smaller reference",
        ),
      ])
      |> ignore
    }
    call(instances, "push", [
      obj([
        ("id", prop(instance, "id")),
        (
          "source",
          obj([
            ("name", prop(instance, "id")),
            ("input_format", v("obj")),
            ("units", v("mm")),
            ("text", obj_value),
          ]),
        ),
      ]),
    ])
    |> ignore
  }
  if truthy(v(!truthy(prop(instances, "length")))) {
    invoke(reject.val, [
      v("Cut leaves no triangle surfaces; choose another plane or keep side"),
    ])
    |> ignore
  }
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "composeReferenceLayout"),
    [merge([obj([]), prop(before, "layout"), obj([("instances", instances)])])],
  )
  put(
    result_value,
    "cut",
    obj([
      ("contract_id", v("moonmold.reference-layout-cut-report.v1")),
      ("recipe_sha256", recipe_hash),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("parent_geometry_sha256", prop(before, "geometry_sha256")),
      ("layout_sha256", prop(result_value, "layout_sha256")),
      ("geometry_sha256", prop(result_value, "geometry_sha256")),
      ("instance_ids", instance_ids),
      ("plane", plane),
      ("parts", observations),
      (
        "coordinate_frame",
        v(
          "Placed layout XYZ in millimetres; plane evaluated after the complete source placement",
        ),
      ),
      (
        "boundary_policy",
        v(
          "Keep the plane inclusively; coplanar triangles retained, isolated edge/point contacts omitted. Exact IEEE double comparison, no tolerance snapping or welding.",
        ),
      ),
      (
        "losses",
        sequence([
          v(
            "Cut triangles are retriangulated with their winding retained; no cut caps are added, and a closed input may become open",
          ),
          v(
            "Selected output sources bake units, selections and placements into new millimetre OBJ geometry; unused vertices and object/group labels are omitted",
          ),
          v(
            "Original bytes, units, selections and transforms remain in the separate cut recipe; keep that recipe to change the plane from the original",
          ),
          v(
            "Output triangle parent indices address the composed selected input mesh, not stable vertex IDs across source revisions",
          ),
        ]),
      ),
      (
        "qualification",
        v(
          "Unqualified reference surface extraction; no solid boolean, topology repair, watertightness, engineering or manufacturing assessment",
        ),
      ),
      ("physical_authority", v(false)),
    ]),
  )
  |> ignore
  put(prop(result_value, "exports"), "recipe", recipe_text) |> ignore
  return result_value
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_cut_contract.val = v("moonmold.reference-layout-cut.v1")
  k_cut_max_file_bytes.val = v(3100000)
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_1"), "AdapterRejection"), [
        v("invalid-reference-cut"),
        message,
      ]),
    )
  })
  hash.val = v(fn(value : V) -> V {
    return call(
      call(
        invoke(prop(prop(api_bindings, "dependency_0"), "createHash"), [
          v("sha256"),
        ]),
        "update",
        [
          invoke(prop(prop(api_bindings, "dependency_1"), "canonicalJson"), [
            value,
          ]),
        ],
      ),
      "digest",
      [v("hex")],
    )
  })
  object_value.val = v(fn(value : V, fields : V, label : V) -> V {
    if truthy(
        fallback(
          fallback(
            fallback(v(!truthy(value)), () => {
              v(!same(v(type_name(value)), v("object")))
            }),
            () => call(global_value("Array"), "isArray", [value]),
          ),
          () => {
            call(call(global_value("Object"), "keys", [value]), "some", [
              v(fn(key : V) -> V {
                return v(!truthy(call(fields, "includes", [key])))
              }),
            ])
          },
        ),
      ) {
      invoke(reject.val, [
        v(
          string(label) +
          " must be an object with only " +
          string(call(fields, "join", [v(", ")])),
        ),
      ])
      |> ignore
    }
    undef()
  })
  nonzero_area.val = v(fn(a : V, b : V, c : V) -> V {
    let u : V = call(b, "map", [
      v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(a, i))) }),
    ])
    let v_value : V = call(c, "map", [
      v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(a, i))) }),
    ])
    return v(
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
      ) >
      0.0,
    )
  })
  obj([
    ("CUT_CONTRACT", k_cut_contract.val),
    ("CUT_MAX_FILE_BYTES", k_cut_max_file_bytes.val),
    ("cutReferenceLayout", v(cut_reference_layout)),
  ])
}
