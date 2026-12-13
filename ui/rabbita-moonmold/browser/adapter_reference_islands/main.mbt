///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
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
  then_value,
  type_name,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_island_split_contract : Ref[V] = Ref(undef())

///|
let k_island_max_file_bytes : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
let hash : Ref[V] = Ref(undef())

///|
let connectivity : Ref[V] = Ref(undef())

///|
let qualification : Ref[V] = Ref(undef())

///|
fn analyze(input : V) -> V {
  let mut join : V = undef()
  if truthy(
      fallback(
        fallback(
          fallback(v(!truthy(input)), () => {
            v(!same(v(type_name(input)), v("object")))
          }),
          () => call(global_value("Array"), "isArray", [input]),
        ),
        () => {
          call(call(global_value("Object"), "keys", [input]), "some", [
            v(fn(key : V) -> V {
              return v(
                !truthy(
                  call(
                    sequence([v("contract_id"), v("layout"), v("instance_id")]),
                    "includes",
                    [key],
                  ),
                ),
              )
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [
      v("Expected layout and instance_id only, with optional split contract_id"),
    ])
    |> ignore
  }
  if truthy(
      then_value(v(!same(prop(input, "contract_id"), undef())), () => {
        v(!same(prop(input, "contract_id"), k_island_split_contract.val))
      }),
    ) {
    invoke(reject.val, [
      v("contract_id must be " + string(k_island_split_contract.val)),
    ])
    |> ignore
  }
  if truthy(v(!same(v(type_name(prop(input, "instance_id"))), v("string")))) {
    invoke(reject.val, [v("instance_id must name an existing instance")])
    |> ignore
  }
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  let part : V = call(prop(before, "parts"), "find", [
    v(fn(item : V) -> V {
      return v(same(prop(item, "id"), prop(input, "instance_id")))
    }),
  ])
  if truthy(v(!truthy(part))) {
    invoke(reject.val, [v("instance_id must name an existing instance")])
    |> ignore
  }
  let vertices : V = call(prop(before, "vertices"), "slice", [
    prop(prop(part, "vertex_range"), "start"),
    combine(
      prop(prop(part, "vertex_range"), "start"),
      prop(prop(part, "vertex_range"), "count"),
    ),
  ])
  let triangles : V = call(
    call(prop(before, "triangles"), "slice", [
      prop(prop(part, "triangle_range"), "start"),
      combine(
        prop(prop(part, "triangle_range"), "start"),
        prop(prop(part, "triangle_range"), "count"),
      ),
    ]),
    "map",
    [
      v(fn(face : V) -> V {
        return call(face, "map", [
          v(fn(index : V) -> V {
            return v(
              number(index) - number(prop(prop(part, "vertex_range"), "start")),
            )
          }),
        ])
      }),
    ],
  )
  let coordinate_ids : V = make(global_value("Map"), [])
  let point_ids : V = call(vertices, "map", [
    v(fn(point : V) -> V {
      let key : V = call(point, "join", [v(",")])
      if truthy(v(!truthy(call(coordinate_ids, "has", [key])))) {
        call(coordinate_ids, "set", [key, prop(coordinate_ids, "size")])
        |> ignore
      }
      return call(coordinate_ids, "get", [key])
    }),
  ])
  let parents : V = call(triangles, "map", [
    v(fn(__value : V, index : V) -> V { return index }),
  ])
  let ranks : V = call(triangles, "map", [v(fn() -> V { return v(0) })])
  let edges : V = make(global_value("Map"), [])
  fn root(index : V) -> V {
    let mut index = index
    while truthy(v(!same(lookup(parents, index), index))) {
      put(parents, string(index), lookup(parents, lookup(parents, index)))
      |> ignore
      ({
        index = lookup(parents, index)
        index
      })
      |> ignore
    }
    return index
  }
  join = v(fn(a : V, b : V) -> V {
    let mut a = a
    let mut b = b
    ({
      a = root(a)
      a
    })
    |> ignore
    ({
      b = root(b)
      b
    })
    |> ignore
    if truthy(v(same(a, b))) {
      return undef()
    }
    if truthy(v(number(lookup(ranks, a)) < number(lookup(ranks, b)))) {
      ({
        let assigned = sequence([b, a])
        ({
          a = prop(assigned, "0")
          a
        })
        |> ignore
        ({
          b = prop(assigned, "1")
          b
        })
        |> ignore
        assigned
      })
      |> ignore
    }
    put(parents, string(b), a) |> ignore
    if truthy(v(same(lookup(ranks, a), lookup(ranks, b)))) {
      ({
        let prior = lookup(ranks, a)
        put(ranks, string(a), combine(lookup(ranks, a), v(1))) |> ignore
        prior
      })
      |> ignore
    }
    undef()
  })
  call(triangles, "forEach", [
    v(fn(face : V, index : V) -> V {
      for edge = v(0)
          truthy(v(number(edge) < 3.0))
          edge = v(number(edge) + 1.0) {
        let a : V = lookup(point_ids, lookup(face, edge))
        let b : V = lookup(
          point_ids,
          lookup(face, v(number(combine(edge, v(1))).mod(3.0))),
        )
        if truthy(v(same(a, b))) {
          continue
        }
        let key : V = if truthy(v(number(a) < number(b))) {
          v(string(a) + ":" + string(b))
        } else {
          v(string(b) + ":" + string(a))
        }
        if truthy(call(edges, "has", [key])) {
          invoke(join, [index, call(edges, "get", [key])]) |> ignore
        } else {
          call(edges, "set", [key, index]) |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  let groups : V = make(global_value("Map"), [])
  call(triangles, "forEach", [
    v(fn(__value : V, index : V) -> V {
      let key : V = root(index)
      if truthy(v(!truthy(call(groups, "has", [key])))) {
        call(groups, "set", [key, sequence([])]) |> ignore
      }
      call(call(groups, "get", [key]), "push", [index]) |> ignore
      undef()
    }),
  ])
  |> ignore
  let components : V = call(
    sequence(
      spread([
        v(call(global_value("Array"), "from", [call(groups, "values", [])])),
      ]).cast(),
    ),
    "map",
    [
      v(fn(triangle_indices : V, index : V) -> V {
        let vertex_indices : V = call(
          sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  make(global_value("Set"), [
                    call(triangle_indices, "flatMap", [
                      v(fn(i : V) -> V { return lookup(triangles, i) }),
                    ]),
                  ]),
                ]),
              ),
            ]).cast(),
          ),
          "sort",
          [v(fn(a : V, b : V) -> V { return v(number(a) - number(b)) })],
        )
        let min : V = sequence([
          global_value("Infinity"),
          global_value("Infinity"),
          global_value("Infinity"),
        ])
        let max : V = sequence([
          v(-number(global_value("Infinity"))),
          v(-number(global_value("Infinity"))),
          v(-number(global_value("Infinity"))),
        ])
        for i in entries(vertex_indices) {
          for axis = v(0)
              truthy(v(number(axis) < 3.0))
              axis = v(number(axis) + 1.0) {
            put(
              min,
              string(axis),
              call(global_value("Math"), "min", [
                lookup(min, axis),
                lookup(lookup(vertices, i), axis),
              ]),
            )
            |> ignore
            put(
              max,
              string(axis),
              call(global_value("Math"), "max", [
                lookup(max, axis),
                lookup(lookup(vertices, i), axis),
              ]),
            )
            |> ignore
          }
        }
        return obj([
          ("id", v("island-" + string(combine(index, v(1))))),
          ("triangle_count", prop(triangle_indices, "length")),
          ("vertex_count", prop(vertex_indices, "length")),
          ("parent_local_triangle_indices", triangle_indices),
          ("parent_local_vertex_indices", vertex_indices),
          (
            "bounds",
            obj([
              ("min", min),
              ("max", max),
              (
                "size",
                call(max, "map", [
                  v(fn(value : V, axis : V) -> V {
                    return v(number(value) - number(lookup(min, axis)))
                  }),
                ]),
              ),
            ]),
          ),
        ])
      }),
    ],
  )
  let used : V = make(global_value("Set"), [call(triangles, "flat", [])])
  let report : V = merge([
    obj([
      ("contract_id", v("moonmold.reference-islands.v1")),
      ("layout_sha256", prop(before, "layout_sha256")),
      ("geometry_sha256", prop(before, "geometry_sha256")),
      ("instance_id", prop(part, "id")),
      ("source_sha256", prop(part, "source_sha256")),
      ("source_format", prop(part, "source_format")),
      ("source_units", prop(part, "source_units")),
      ("source_transform", prop(part, "transform")),
      ("source_losses", prop(part, "losses")),
    ]),
    if truthy(prop(part, "selection")) {
      obj([("source_selection", prop(part, "selection"))])
    } else {
      obj([])
    },
    obj([]),
    if truthy(
        prop(
          prop(
            call(prop(prop(before, "layout"), "instances"), "find", [
              v(fn(item : V) -> V {
                return v(same(prop(item, "id"), prop(part, "id")))
              }),
            ]),
            "source",
          ),
          "node_ids",
        ),
      ) {
      obj([
        (
          "source_node_ids",
          prop(
            prop(
              call(prop(prop(before, "layout"), "instances"), "find", [
                v(fn(item : V) -> V {
                  return v(same(prop(item, "id"), prop(part, "id")))
                }),
              ]),
              "source",
            ),
            "node_ids",
          ),
        ),
      ])
    } else {
      obj([])
    },
    obj([
      ("parent_vertex_range", prop(part, "vertex_range")),
      ("parent_triangle_range", prop(part, "triangle_range")),
      ("coordinate_frame", v("Placed layout XYZ in millimetres")),
      ("connectivity", connectivity.val),
      ("component_count", prop(components, "length")),
      ("triangle_count", prop(triangles, "length")),
      (
        "unused_vertex_count",
        v(scalar(vertices, "length") - number(prop(used, "size"))),
      ),
      (
        "resulting_instance_count",
        combine(
          v(number(prop(before, "instance_count")) - 1.0),
          prop(components, "length"),
        ),
      ),
      ("components", components),
      ("qualification", qualification.val),
      ("physical_authority", v(false)),
    ]),
  ])
  return obj([
    ("before", before),
    ("part", part),
    ("vertices", vertices),
    ("triangles", triangles),
    ("report", report),
  ])
}

///|
fn inspect_reference_islands(input : V) -> V {
  return prop(analyze(input), "report")
}

///|
fn split_reference_islands(input : V) -> V {
  let group_5415 : V = analyze(input)
  let before : V = prop(group_5415, "before")
  let part : V = prop(group_5415, "part")
  let vertices : V = prop(group_5415, "vertices")
  let triangles : V = prop(group_5415, "triangles")
  let report : V = prop(group_5415, "report")
  if truthy(v(number(prop(report, "component_count")) < 2.0)) {
    invoke(reject.val, [
      v(
        "Selected reference has only one edge-connected island; there is nothing to separate",
      ),
    ])
    |> ignore
  }
  if truthy(v(number(prop(report, "resulting_instance_count")) > 16.0)) {
    invoke(reject.val, [
      v(
        "Separating " +
        string(prop(report, "component_count")) +
        " islands would create " +
        string(prop(report, "resulting_instance_count")) +
        " instances; maximum is 16. Inspect the catalog and use a smaller reference or layout",
      ),
    ])
    |> ignore
  }
  let recipe : V = obj([
    ("contract_id", k_island_split_contract.val),
    ("layout", prop(before, "layout")),
    ("instance_id", prop(part, "id")),
  ])
  let recipe_hash : V = invoke(hash.val, [recipe])
  let recipe_text : V = combine(
    call(global_value("JSON"), "stringify", [recipe, absent, v(2)]),
    v("\n"),
  )
  if truthy(
      v(
        number(call(global_value("Buffer"), "byteLength", [recipe_text])) >
        number(k_island_max_file_bytes.val),
      ),
    ) {
    invoke(reject.val, [v("Saved split recipe exceeds 3100000 bytes")])
    |> ignore
  }
  let ids : V = make(global_value("Set"), [
    call(
      call(prop(prop(before, "layout"), "instances"), "filter", [
        v(fn(item : V) -> V {
          return v(!same(prop(item, "id"), prop(part, "id")))
        }),
      ]),
      "map",
      [v(fn(item : V) -> V { return prop(item, "id") })],
    ),
  ])
  let replacements : V = sequence([])
  let components : V = sequence([])
  for component in entries(prop(report, "components")) {
    let base : V = v(
      string(call(prop(part, "id"), "slice", [v(0), v(60)])) +
      "." +
      string(prop(component, "id")),
    )
    let mut id : V = base
    let mut suffix : V = v(2)
    while truthy(call(ids, "has", [id])) {
      ({
        id = v(
          string(base) +
          "-" +
          string(
            {
              let prior = suffix
              ({
                suffix = combine(suffix, v(1))
                suffix
              })
              |> ignore
              prior
            },
          ),
        )
        id
      })
      |> ignore
    }
    call(ids, "add", [id]) |> ignore
    let remap : V = make(global_value("Map"), [
      call(prop(component, "parent_local_vertex_indices"), "map", [
        v(fn(index : V, offset : V) -> V { return sequence([index, offset]) }),
      ]),
    ])
    let text : V = combine(
      combine(
        combine(
          combine(
            v(
              "# MoonMold separate reference island; units mm; no welding\n# parent layout " +
              string(prop(before, "layout_sha256")) +
              "\n# source bytes " +
              string(prop(part, "source_sha256")) +
              "\n# split recipe " +
              string(recipe_hash) +
              "; " +
              string(prop(component, "id")) +
              "\n",
            ),
            call(
              call(prop(component, "parent_local_vertex_indices"), "map", [
                v(fn(index : V) -> V {
                  return v(
                    "v " +
                    string(call(lookup(vertices, index), "join", [v(" ")])),
                  )
                }),
              ]),
              "join",
              [v("\n")],
            ),
          ),
          v("\n"),
        ),
        call(
          call(prop(component, "parent_local_triangle_indices"), "map", [
            v(fn(index : V) -> V {
              return v(
                "f " +
                string(
                  call(
                    call(lookup(triangles, index), "map", [
                      v(fn(vertex : V) -> V {
                        return combine(call(remap, "get", [vertex]), v(1))
                      }),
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
        v(number(call(global_value("Buffer"), "byteLength", [text])) > 400000.0),
      ) {
      invoke(reject.val, [
        v(
          string(prop(component, "id")) +
          ": derived OBJ exceeds 400000 bytes; use a smaller reference",
        ),
      ])
      |> ignore
    }
    call(replacements, "push", [
      obj([
        ("id", id),
        (
          "source",
          obj([
            ("name", id),
            ("input_format", v("obj")),
            ("units", v("mm")),
            ("text", text),
          ]),
        ),
      ]),
    ])
    |> ignore
    call(components, "push", [
      merge([obj([]), component, obj([("instance_id", id)])]),
    ])
    |> ignore
  }
  let instances : V = call(
    prop(prop(before, "layout"), "instances"),
    "flatMap",
    [
      v(fn(instance : V) -> V {
        return if truthy(v(same(prop(instance, "id"), prop(part, "id")))) {
          replacements
        } else {
          sequence([instance])
        }
      }),
    ],
  )
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "composeReferenceLayout"),
    [merge([obj([]), prop(before, "layout"), obj([("instances", instances)])])],
  )
  put(
    result_value,
    "island_split",
    obj([
      ("contract_id", v("moonmold.reference-island-split-report.v1")),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("parent_geometry_sha256", prop(before, "geometry_sha256")),
      ("layout_sha256", prop(result_value, "layout_sha256")),
      ("geometry_sha256", prop(result_value, "geometry_sha256")),
      ("recipe_sha256", recipe_hash),
      ("inspection", report),
      ("components", components),
      (
        "losses",
        sequence([
          v(
            "Selected source units, selection and placement are baked into new millimetre OBJ sources with identity placements",
          ),
          v(
            "Triangle winding and retained source-index sharing are preserved within each island; no vertices are welded. Vertex-only shared indices may appear in separate outputs",
          ),
          v(
            "Unused vertices, object/group labels and earlier source indices are omitted from derived OBJ; keep this report for parent-local triangle/vertex mappings",
          ),
          v(
            "The separate recipe preserves the complete normalized original layout, original bytes, selections and placements. Later ordinary edits identify only the derived OBJ sources",
          ),
        ]),
      ),
      ("qualification", qualification.val),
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
  k_island_split_contract.val = v("moonmold.reference-island-split.v1")
  k_island_max_file_bytes.val = v(3100000)
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_1"), "AdapterRejection"), [
        v("invalid-reference-islands"),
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
  connectivity.val = v(
    "Triangles connect through a complete undirected edge whose two endpoint XYZ coordinates are exactly equal in the placed millimetre mesh. No tolerance, vertex-only connection, intersection test or welding.",
  )
  qualification.val = v(
    "Reference triangle connectivity only; no solid topology, watertightness, repair, engineering, manufacturing or physical suitability assessment.",
  )
  obj([
    ("ISLAND_SPLIT_CONTRACT", k_island_split_contract.val),
    ("ISLAND_MAX_FILE_BYTES", k_island_max_file_bytes.val),
    ("inspectReferenceIslands", v(inspect_reference_islands)),
    ("splitReferenceIslands", v(split_reference_islands)),
  ])
}
