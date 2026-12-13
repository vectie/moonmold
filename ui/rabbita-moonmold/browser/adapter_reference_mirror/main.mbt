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
let k_mirror_contract : Ref[V] = Ref(undef())

///|
let k_mirror_max_file_bytes : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
let hash : Ref[V] = Ref(undef())

///|
fn object_value(value : V, fields : V, label : V) -> V {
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
}

///|
fn mirror_reference_layout(input : V) -> V {
  object_value(
    input,
    sequence([
      v("contract_id"),
      v("layout"),
      v("instance_ids"),
      v("plane"),
      v("suffix"),
    ]),
    v("mirror request"),
  )
  |> ignore
  if truthy(
      then_value(v(!same(prop(input, "contract_id"), undef())), () => {
        v(!same(prop(input, "contract_id"), k_mirror_contract.val))
      }),
    ) {
    invoke(reject.val, [
      v("contract_id must be " + string(k_mirror_contract.val)),
    ])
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
            () => v(scalar(ids, "length") > 15.0),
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
      v("instance_ids needs 1 through 15 unique instance IDs"),
    ])
    |> ignore
  }
  object_value(
    prop(input, "plane"),
    sequence([v("axis"), v("position_mm")]),
    v("plane"),
  )
  |> ignore
  let group_1534 : V = prop(input, "plane")
  let axis : V = prop(group_1534, "axis")
  let position_mm : V = prop(group_1534, "position_mm")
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
      fallback(v(!same(v(type_name(prop(input, "suffix"))), v("string"))), () => {
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [v("^[a-zA-Z0-9._-]{1,79}$"), v("")]),
              "test",
              [prop(input, "suffix")],
            ),
          ),
        )
      }),
    ) {
    invoke(reject.val, [
      v(
        "suffix needs 1 through 79 alphanumeric, dot, dash or underscore characters",
      ),
    ])
    |> ignore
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
    invoke(reject.val, [v("Every mirror instance must exist in the layout")])
    |> ignore
  }
  if truthy(
      v(
        number(combine(prop(before, "instance_count"), prop(ids, "length"))) >
        16.0,
      ),
    ) {
    invoke(reject.val, [v("Originals plus mirrored copies exceed 16 instances")])
    |> ignore
  }
  let selected : V = call(prop(before, "parts"), "filter", [
    v(fn(part : V) -> V { return call(ids, "includes", [prop(part, "id")]) }),
  ])
  for part in entries(selected) {
    if truthy(
        v(
          number(
            combine(
              prop(prop(part, "id"), "length"),
              prop(prop(input, "suffix"), "length"),
            ),
          ) >
          80.0,
        ),
      ) {
      invoke(reject.val, [
        v(
          "Mirrored instance ID exceeds 80 characters: " +
          string(prop(part, "id")),
        ),
      ])
      |> ignore
    }
    if truthy(
        call(prop(before, "parts"), "some", [
          v(fn(other : V) -> V {
            return v(
              same(
                prop(other, "id"),
                combine(prop(part, "id"), prop(input, "suffix")),
              ),
            )
          }),
        ]),
      ) {
      invoke(reject.val, [
        v(
          "Mirrored instance ID already exists: " +
          string(combine(prop(part, "id"), prop(input, "suffix"))),
        ),
      ])
      |> ignore
    }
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
  ])
  let instance_ids : V = call(selected, "map", [
    v(fn(part : V) -> V { return prop(part, "id") }),
  ])
  let recipe : V = obj([
    ("contract_id", k_mirror_contract.val),
    ("layout", prop(before, "layout")),
    ("instance_ids", instance_ids),
    ("plane", plane),
    ("suffix", prop(input, "suffix")),
  ])
  let recipe_hash : V = invoke(hash.val, [recipe])
  let recipe_text : V = combine(
    call(global_value("JSON"), "stringify", [recipe, absent, v(2)]),
    v("\n"),
  )
  if truthy(
      v(
        number(call(global_value("Buffer"), "byteLength", [recipe_text])) >
        number(k_mirror_max_file_bytes.val),
      ),
    ) {
    invoke(reject.val, [v("Saved mirror recipe exceeds 3100000 bytes")])
    |> ignore
  }
  let instances : V = sequence(
    spread([
      v(
        call(global_value("Array"), "from", [
          prop(prop(before, "layout"), "instances"),
        ]),
      ),
    ]).cast(),
  )
  let observations : V = sequence([])
  let coordinate : V = call(sequence([v("x"), v("y"), v("z")]), "indexOf", [
    axis,
  ])
  for part in entries(selected) {
    let id : V = combine(prop(part, "id"), prop(input, "suffix"))
    let vertices : V = call(
      call(prop(before, "vertices"), "slice", [
        prop(prop(part, "vertex_range"), "start"),
        combine(
          prop(prop(part, "vertex_range"), "start"),
          prop(prop(part, "vertex_range"), "count"),
        ),
      ]),
      "map",
      [
        v(fn(point : V) -> V {
          return call(point, "map", [
            v(fn(n : V, i : V) -> V {
              let reflected : V = if truthy(v(same(i, coordinate))) {
                v(2.0 * number(prop(plane, "position_mm")) - number(n))
              } else {
                n
              }
              if truthy(
                  fallback(
                    v(
                      !truthy(
                        call(global_value("Number"), "isFinite", [reflected]),
                      ),
                    ),
                    () => {
                      v(
                        number(call(global_value("Math"), "abs", [reflected])) >
                        1000000000.0,
                      )
                    },
                  ),
                ) {
                invoke(reject.val, [
                  v(
                    string(id) +
                    ": reflected coordinate exceeds ±1000000000 mm",
                  ),
                ])
                |> ignore
              }
              return if truthy(v(same(reflected, v(0)))) {
                v(0)
              } else {
                reflected
              }
            }),
          ])
        }),
      ],
    )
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
          return call(
            sequence([
              lookup(face, v(0)),
              lookup(face, v(2)),
              lookup(face, v(1)),
            ]),
            "map",
            [
              v(fn(index : V) -> V {
                return v(
                  number(index) -
                  number(prop(prop(part, "vertex_range"), "start")),
                )
              }),
            ],
          )
        }),
      ],
    )
    let obj_value : V = combine(
      combine(
        combine(
          combine(
            v(
              "# MoonMold mirrored reference copy; units mm; triangle winding reversed\n# parent layout " +
              string(prop(before, "layout_sha256")) +
              "\n# source bytes " +
              string(prop(part, "source_sha256")) +
              "\n# mirror recipe " +
              string(recipe_hash) +
              "\n# world " +
              string(axis) +
              " = " +
              string(prop(plane, "position_mm")) +
              " mm\n",
            ),
            call(
              call(vertices, "map", [
                v(fn(point : V) -> V {
                  return v("v " + string(call(point, "join", [v(" ")])))
                }),
              ]),
              "join",
              [v("\n")],
            ),
          ),
          v("\n"),
        ),
        call(
          call(triangles, "map", [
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
          string(id) +
          ": derived mirror source exceeds 400000 bytes; use a smaller reference",
        ),
      ])
      |> ignore
    }
    call(instances, "push", [
      obj([
        ("id", id),
        (
          "source",
          obj([
            ("name", id),
            ("input_format", v("obj")),
            ("units", v("mm")),
            ("text", obj_value),
          ]),
        ),
      ]),
    ])
    |> ignore
    call(observations, "push", [
      obj([
        ("instance_id", id),
        ("parent_instance_id", prop(part, "id")),
        ("source_sha256", prop(part, "source_sha256")),
        ("source_format", prop(part, "source_format")),
        ("source_units", prop(part, "source_units")),
        ("source_transform", prop(part, "transform")),
        ("source_losses", prop(part, "losses")),
        ("parent_vertex_range", prop(part, "vertex_range")),
        ("parent_triangle_range", prop(part, "triangle_range")),
        (
          "vertex_correspondence",
          v(
            "Same local vertex index in the parent placed instance and mirrored copy, including unused vertices",
          ),
        ),
        (
          "triangle_correspondence",
          v("Same local triangle index; local corners [0,1,2] become [0,2,1]"),
        ),
        ("winding_reversed", v(true)),
      ]),
    ])
    |> ignore
  }
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "composeReferenceLayout"),
    [merge([obj([]), prop(before, "layout"), obj([("instances", instances)])])],
  )
  put(
    result_value,
    "mirror",
    obj([
      ("contract_id", v("moonmold.reference-layout-mirror-report.v1")),
      ("recipe_sha256", recipe_hash),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("parent_geometry_sha256", prop(before, "geometry_sha256")),
      ("layout_sha256", prop(result_value, "layout_sha256")),
      ("geometry_sha256", prop(result_value, "geometry_sha256")),
      ("instance_ids", instance_ids),
      ("plane", plane),
      ("suffix", prop(input, "suffix")),
      (
        "parts",
        call(observations, "map", [
          v(fn(observation : V) -> V {
            let part : V = call(prop(result_value, "parts"), "find", [
              v(fn(item : V) -> V {
                return v(
                  same(prop(item, "id"), prop(observation, "instance_id")),
                )
              }),
            ])
            return merge([
              obj([]),
              observation,
              obj([
                ("derived_source_sha256", prop(part, "source_sha256")),
                ("vertex_range", prop(part, "vertex_range")),
                ("triangle_range", prop(part, "triangle_range")),
              ]),
            ])
          }),
        ]),
      ),
      (
        "coordinate_frame",
        v(
          "Right-handed world XYZ in millimetres, Z-up; plane evaluated after the complete original placement",
        ),
      ),
      (
        "operation",
        v(
          "Keep all originals, append mirrored copies in original layout order; reflect the chosen coordinate as 2 * plane position - coordinate",
        ),
      ),
      (
        "losses",
        sequence([
          v(
            "Mirrored copies bake source units, selection and placement into new millimetre OBJ sources with identity transforms",
          ),
          v(
            "Copy triangle winding is reversed; source normals, materials, texture coordinates and object/group labels are not retained",
          ),
          v(
            "Keep the separate mirror recipe to reopen original bytes, selections and transforms and change the reflection plane",
          ),
          v(
            "Copies are independent editable references; there is no persistent symmetry link, welding or removal of plane-coincident duplicates",
          ),
        ]),
      ),
      (
        "qualification",
        v(
          "Reference surface reflection only; no solid union, collision, topology repair, engineering or manufacturing assessment",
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
  k_mirror_contract.val = v("moonmold.reference-layout-mirror.v1")
  k_mirror_max_file_bytes.val = v(3100000)
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_1"), "AdapterRejection"), [
        v("invalid-reference-mirror"),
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
    ("MIRROR_CONTRACT", k_mirror_contract.val),
    ("MIRROR_MAX_FILE_BYTES", k_mirror_max_file_bytes.val),
    ("mirrorReferenceLayout", v(mirror_reference_layout)),
  ])
}
