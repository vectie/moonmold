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
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  fallback,
  type_name,
  scalar,
  throw_value,
  wrap_exception,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_layout_contract : Ref[V] = Ref(undef())

///|
let k_layout_max_json_bytes : Ref[V] = Ref(undef())

///|
let k_layout_max_file_bytes : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
let hash : Ref[V] = Ref(undef())

///|
fn object_value(value : V, allowed : V, label : V) -> V {
  if truthy(
      fallback(
        fallback(v(!truthy(value)), () => {
          v(!same(v(type_name(value)), v("object")))
        }),
        () => call(global_value("Array"), "isArray", [value]),
      ),
    ) {
    invoke(reject.val, [v(string(label) + " must be an object")]) |> ignore
  }
  if truthy(
      call(call(global_value("Object"), "keys", [value]), "some", [
        v(fn(key : V) -> V {
          return v(!truthy(call(allowed, "includes", [key])))
        }),
      ]),
    ) {
    invoke(reject.val, [v(string(label) + " has an unknown field")]) |> ignore
  }
  undef()
}

///|
fn identifier(value : V, label : V) -> V {
  if truthy(
      fallback(v(!same(v(type_name(value)), v("string"))), () => {
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [
                v("^[a-zA-Z0-9][a-zA-Z0-9._-]{0,79}$"),
                v(""),
              ]),
              "test",
              [value],
            ),
          ),
        )
      }),
    ) {
    invoke(reject.val, [
      v(
        string(label) +
        " needs 1–80 alphanumeric, dot, dash or underscore characters, starting alphanumeric",
      ),
    ])
    |> ignore
  }
  undef()
}

///|
fn compose_reference_layout(input : V) -> V {
  object_value(
    input,
    sequence([v("contract_id"), v("name"), v("instances")]),
    v("layout"),
  )
  |> ignore
  if truthy(v(!same(prop(input, "contract_id"), k_layout_contract.val))) {
    invoke(reject.val, [
      v("contract_id must be " + string(k_layout_contract.val)),
    ])
    |> ignore
  }
  identifier(prop(input, "name"), v("layout name")) |> ignore
  if truthy(
      fallback(
        fallback(
          v(
            !truthy(
              call(global_value("Array"), "isArray", [prop(input, "instances")]),
            ),
          ),
          () => v(scalar(prop(input, "instances"), "length") < 1.0),
        ),
        () => v(scalar(prop(input, "instances"), "length") > 16.0),
      ),
    ) {
    invoke(reject.val, [v("layout needs 1 through 16 instances")]) |> ignore
  }
  if truthy(
      v(
        number(
          call(global_value("Buffer"), "byteLength", [
            call(global_value("JSON"), "stringify", [input]),
          ]),
        ) >
        number(k_layout_max_json_bytes.val),
      ),
    ) {
    invoke(reject.val, [v("layout exceeds 2000000 compact JSON bytes")])
    |> ignore
  }
  let vertices : V = sequence([])
  let triangles : V = sequence([])
  let parts : V = sequence([])
  let instances : V = sequence([])
  let ids : V = make(global_value("Set"), [])
  for item in entries(prop(input, "instances")) {
    object_value(
      item,
      sequence([v("id"), v("source"), v("transform")]),
      v("instance"),
    )
    |> ignore
    identifier(prop(item, "id"), v("instance id")) |> ignore
    if truthy(call(ids, "has", [prop(item, "id")])) {
      invoke(reject.val, [
        v("Duplicate instance id: " + string(prop(item, "id"))),
      ])
      |> ignore
    }
    call(ids, "add", [prop(item, "id")]) |> ignore
    object_value(
      prop(item, "source"),
      sequence([
        v("input_format"),
        v("units"),
        v("name"),
        v("text"),
        v("data_base64"),
        v("part_ids"),
        v("node_ids"),
      ]),
      v("source for " + string(prop(item, "id"))),
    )
    |> ignore
    if truthy(
        v(
          !truthy(
            call(
              sequence([v("obj"), v("stl"), v("ply"), v("glb")]),
              "includes",
              [prop(prop(item, "source"), "input_format")],
            ),
          ),
        ),
      ) {
      invoke(reject.val, [
        v(
          string(prop(item, "id")) +
          ": source input_format must be obj, stl, ply or glb",
        ),
      ])
      |> ignore
    }
    if truthy(v(same(prop(item, "transform"), absent))) {
      invoke(reject.val, [
        v(string(prop(item, "id")) + ": transform must be an object"),
      ])
      |> ignore
    }
    let mut mesh : V = undef()
    let attempted = wrap_exception(() => {
      ({
        mesh = invoke(
          prop(prop(api_bindings, "dependency_2"), "transformReferenceMesh"),
          [
            merge([
              obj([]),
              prop(item, "source"),
              obj([("transform", prop(item, "transform"))]),
            ]),
          ],
        )
        mesh
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        if truthy(
            call(
              prop(
                prop(prop(api_bindings, "dependency_1"), "AdapterRejection"),
                "prototype",
              ),
              "isPrototypeOf",
              [error_value],
            ),
          ) {
          invoke(reject.val, [
            v(
              string(prop(item, "id")) +
              ": " +
              string(prop(error_value, "message")),
            ),
          ])
          |> ignore
        }
        return throw_value(error_value)
      }
    }
    if truthy(
        fallback(
          v(
            number(
              combine(prop(vertices, "length"), prop(mesh, "vertex_count")),
            ) >
            40000.0,
          ),
          () => {
            v(
              number(
                combine(prop(triangles, "length"), prop(mesh, "triangle_count")),
              ) >
              40000.0,
            )
          },
        ),
      ) {
      invoke(reject.val, [
        v("Combined layout exceeds 40000 vertices or 40000 triangles"),
      ])
      |> ignore
    }
    let vertex_start : V = prop(vertices, "length")
    let triangle_start : V = prop(triangles, "length")
    for point in entries(prop(mesh, "vertices")) {
      call(vertices, "push", [point]) |> ignore
    }
    for face in entries(prop(mesh, "triangles")) {
      call(triangles, "push", [
        call(face, "map", [
          v(fn(index : V) -> V { return combine(index, vertex_start) }),
        ]),
      ])
      |> ignore
    }
    let source : V = merge([
      obj([
        ("input_format", prop(mesh, "source_format")),
        ("units", prop(mesh, "source_units")),
        ("name", prop(mesh, "name")),
      ]),
      if truthy(v(!same(prop(prop(item, "source"), "text"), undef()))) {
        obj([("text", prop(prop(item, "source"), "text"))])
      } else {
        obj([("data_base64", prop(prop(item, "source"), "data_base64"))])
      },
      obj([]),
      if truthy(prop(mesh, "selection")) {
        obj([("part_ids", prop(prop(mesh, "selection"), "part_ids"))])
      } else {
        obj([])
      },
      obj([]),
      if truthy(prop(mesh, "glb_node_ids")) {
        obj([("node_ids", prop(mesh, "glb_node_ids"))])
      } else {
        obj([])
      },
      obj([]),
    ])
    call(instances, "push", [
      obj([
        ("id", prop(item, "id")),
        ("source", source),
        ("transform", prop(mesh, "transform")),
      ]),
    ])
    |> ignore
    call(parts, "push", [
      merge([
        obj([
          ("id", prop(item, "id")),
          ("source_name", prop(mesh, "name")),
          ("source_format", prop(mesh, "source_format")),
        ]),
        if truthy(prop(mesh, "source_encoding")) {
          obj([("source_encoding", prop(mesh, "source_encoding"))])
        } else {
          obj([])
        },
        obj([
          ("source_units", prop(mesh, "source_units")),
          ("source_sha256", prop(mesh, "source_sha256")),
        ]),
        if truthy(prop(mesh, "glb_nodes")) {
          obj([
            ("glb_nodes", prop(mesh, "glb_nodes")),
            ("glb_scene_index", prop(mesh, "glb_scene_index")),
            ("coordinate_mapping", prop(mesh, "coordinate_mapping")),
          ])
        } else {
          obj([])
        },
        obj([
          ("source_bounds", prop(mesh, "source_bounds")),
          ("transform", prop(mesh, "transform")),
          ("bounds", prop(mesh, "bounds")),
          ("losses", prop(mesh, "losses")),
        ]),
        if truthy(prop(mesh, "selection")) {
          obj([
            ("selection", prop(mesh, "selection")),
            ("source_faces", prop(mesh, "source_faces")),
            ("source_vertex_indices", prop(mesh, "source_vertex_indices")),
            ("triangle_source_faces", prop(mesh, "triangle_source_faces")),
          ])
        } else {
          obj([])
        },
        obj([
          (
            "vertex_range",
            obj([("start", vertex_start), ("count", prop(mesh, "vertex_count"))]),
          ),
          (
            "triangle_range",
            obj([
              ("start", triangle_start),
              ("count", prop(mesh, "triangle_count")),
            ]),
          ),
        ]),
      ]),
    ])
    |> ignore
  }
  let layout : V = obj([
    ("contract_id", k_layout_contract.val),
    ("name", prop(input, "name")),
    ("instances", instances),
  ])
  if truthy(
      v(
        number(
          call(global_value("Buffer"), "byteLength", [
            call(global_value("JSON"), "stringify", [layout]),
          ]),
        ) >
        number(k_layout_max_json_bytes.val),
      ),
    ) {
    invoke(reject.val, [
      v("Normalized layout exceeds 2000000 compact JSON bytes"),
    ])
    |> ignore
  }
  let layout_text : V = combine(
    call(global_value("JSON"), "stringify", [layout, absent, v(2)]),
    v("\n"),
  )
  if truthy(
      v(
        number(call(global_value("Buffer"), "byteLength", [layout_text])) >
        number(k_layout_max_file_bytes.val),
      ),
    ) {
    invoke(reject.val, [v("Saved layout exceeds 3000000 bytes")]) |> ignore
  }
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "describeReferenceMesh"),
    [
      vertices,
      triangles,
      obj([
        ("contract_id", v("moonmold.reference-layout-result.v1")),
        ("name", prop(input, "name")),
        ("representation", v("reference-layout-derived")),
        ("layout", layout),
        ("layout_sha256", invoke(hash.val, [layout])),
        (
          "geometry_sha256",
          invoke(hash.val, [
            obj([
              ("units", v("mm")),
              ("vertices", vertices),
              ("triangles", triangles),
            ]),
          ]),
        ),
        ("instance_count", prop(parts, "length")),
        ("parts", parts),
        (
          "transform_order",
          v(
            "For each original: convert to mm; uniform scale; rotate X, Y, Z; optional XY center and Z ground; translate in mm",
          ),
        ),
        (
          "losses",
          sequence([
            v(
              "OBJ/STL bake placement into millimetre vertices; reopen layout JSON to edit original units and transforms",
            ),
            v("STL flattens instance identity; OBJ retains object names only"),
            v(
              "STL omits unreferenced vertices; reported bounds and OBJ include all imported vertices",
            ),
            v(
              "Source materials, textures, normals and other discarded fields are listed per instance",
            ),
          ]),
        ),
      ]),
    ],
  )
  put(
    prop(result_value, "exports"),
    "obj",
    combine(
      combine(
        v(
          "# MoonMold placed reference layout; units mm; no welding or boolean union\n" +
          string(
            call(
              call(vertices, "map", [
                v(fn(point : V) -> V {
                  return v("v " + string(call(point, "join", [v(" ")])))
                }),
              ]),
              "join",
              [v("\n")],
            ),
          ) +
          "\n",
        ),
        call(
          call(parts, "map", [
            v(fn(part : V) -> V {
              return combine(
                v("o " + string(prop(part, "id")) + "\n"),
                call(
                  call(
                    call(triangles, "slice", [
                      prop(prop(part, "triangle_range"), "start"),
                      combine(
                        prop(prop(part, "triangle_range"), "start"),
                        prop(prop(part, "triangle_range"), "count"),
                      ),
                    ]),
                    "map",
                    [
                      v(fn(face : V) -> V {
                        return v(
                          "f " +
                          string(
                            call(
                              call(face, "map", [
                                v(fn(index : V) -> V {
                                  return combine(index, v(1))
                                }),
                              ]),
                              "join",
                              [v(" ")],
                            ),
                          ),
                        )
                      }),
                    ],
                  ),
                  "join",
                  [v("\n")],
                ),
              )
            }),
          ]),
          "join",
          [v("\n")],
        ),
      ),
      v("\n"),
    ),
  )
  |> ignore
  put(prop(result_value, "exports"), "layout", layout_text) |> ignore
  put(
    result_value,
    "qualification",
    v(
      "Reference placement composition only. No welding, boolean union, collision detection, topology, watertightness or physical suitability assessment",
    ),
  )
  |> ignore
  return result_value
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_layout_contract.val = v("moonmold.reference-layout.v1")
  k_layout_max_json_bytes.val = v(2000000)
  k_layout_max_file_bytes.val = v(3000000)
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_1"), "AdapterRejection"), [
        v("invalid-reference-layout"),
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
  obj([
    ("LAYOUT_CONTRACT", k_layout_contract.val),
    ("LAYOUT_MAX_JSON_BYTES", k_layout_max_json_bytes.val),
    ("LAYOUT_MAX_FILE_BYTES", k_layout_max_file_bytes.val),
    ("composeReferenceLayout", v(compose_reference_layout)),
  ])
}
