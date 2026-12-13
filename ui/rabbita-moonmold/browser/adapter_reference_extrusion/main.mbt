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
  then_value,
  type_name,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_extrusion_contract : Ref[V] = Ref(undef())

///|
let k_extrusion_cutout_contract : Ref[V] = Ref(undef())

///|
let k_extrusion_max_file_bytes : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
let qualification : Ref[V] = Ref(undef())

///|
fn extrude_reference_profile(input : V) -> V {
  if truthy(
      fallback(
        fallback(v(!truthy(input)), () => {
          v(!same(v(type_name(input)), v("object")))
        }),
        () => call(global_value("Array"), "isArray", [input]),
      ),
    ) {
    invoke(reject.val, [v("Expected a profile recipe object")]) |> ignore
  }
  let v2 : V = v(
    same(prop(input, "contract_id"), k_extrusion_cutout_contract.val),
  )
  if truthy(
      then_value(v(!truthy(v2)), () => {
        v(!same(prop(input, "contract_id"), k_extrusion_contract.val))
      }),
    ) {
    invoke(reject.val, [
      v(
        "contract_id must be " +
        string(k_extrusion_contract.val) +
        " or " +
        string(k_extrusion_cutout_contract.val),
      ),
    ])
    |> ignore
  }
  if truthy(
      call(call(global_value("Object"), "keys", [input]), "some", [
        v(fn(key : V) -> V {
          return v(
            !truthy(
              call(
                sequence(
                  spread([
                    sequence([v("contract_id")]),
                    sequence([v("name")]),
                    sequence([v("units")]),
                    sequence([v("coordinate_frame")]),
                    sequence([v("vertices")]),
                    sequence([v("height")]),
                    v(
                      call(global_value("Array"), "from", [
                        if truthy(v2) {
                          sequence([v("cutout")])
                        } else {
                          sequence([])
                        },
                      ]),
                    ),
                  ]).cast(),
                ),
                "includes",
                [key],
              ),
            ),
          )
        }),
      ]),
    ) {
    invoke(reject.val, [v("Unexpected profile recipe field")]) |> ignore
  }
  if truthy(
      then_value(v2, () => {
        v(!truthy(call(global_value("Object"), "hasOwn", [input, v("cutout")])))
      }),
    ) {
    invoke(reject.val, [
      v(
        "v2 requires cutout: null for no opening, or one ordered XY point array",
      ),
    ])
    |> ignore
  }
  if truthy(
      fallback(v(!same(v(type_name(prop(input, "name"))), v("string"))), () => {
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [
                v("^[a-zA-Z0-9][a-zA-Z0-9._-]{0,79}$"),
                v(""),
              ]),
              "test",
              [prop(input, "name")],
            ),
          ),
        )
      }),
    ) {
    invoke(reject.val, [
      v(
        "name must be 1–80 alphanumeric, dot, dash or underscore characters, starting alphanumeric",
      ),
    ])
    |> ignore
  }
  if truthy(v(!same(prop(input, "coordinate_frame"), v("xy-z-up")))) {
    invoke(reject.val, [
      v(
        "coordinate_frame must be xy-z-up: outline in XY at Z=0, extrusion toward +Z",
      ),
    ])
    |> ignore
  }
  let factor : V = lookup(
    obj([("mm", v(1)), ("cm", v(10)), ("m", v(1000)), ("in", v(25.4))]),
    prop(input, "units"),
  )
  if truthy(
      fallback(v(!same(v(type_name(prop(input, "units"))), v("string"))), () => {
        v(!same(v(type_name(factor)), v("number")))
      }),
    ) {
    invoke(reject.val, [v("Explicit units required: mm, cm, m or in")])
    |> ignore
  }
  let read_ring : V = v(fn(ring : V, label : V) -> V {
    if truthy(
        fallback(
          fallback(v(!truthy(call(global_value("Array"), "isArray", [ring]))), () => {
            v(scalar(ring, "length") < 3.0)
          }),
          () => v(scalar(ring, "length") > 128.0),
        ),
      ) {
      invoke(reject.val, [
        v(
          string(label) +
          " needs 3 through 128 ordered XY points, without repeating the first",
        ),
      ])
      |> ignore
    }
    return call(ring, "map", [
      v(fn(point : V) -> V {
        if truthy(
            fallback(
              fallback(
                v(!truthy(call(global_value("Array"), "isArray", [point]))),
                () => v(!same(prop(point, "length"), v(2))),
              ),
              () => {
                call(point, "some", [
                  v(fn(n : V) -> V {
                    return fallback(
                      fallback(v(!same(v(type_name(n)), v("number"))), () => {
                        v(
                          !truthy(call(global_value("Number"), "isFinite", [n])),
                        )
                      }),
                      () => {
                        v(
                          number(
                            call(global_value("Math"), "abs", [
                              v(number(n) * number(factor)),
                            ]),
                          ) >
                          1000000.0,
                        )
                      },
                    )
                  }),
                ])
              },
            ),
          ) {
          invoke(reject.val, [
            v(
              "Each XY point must contain two finite numbers within ±1000000 mm",
            ),
          ])
          |> ignore
        }
        return call(point, "map", [
          v(fn(n : V) -> V { return v(number(n) * number(factor)) }),
        ])
      }),
    ])
  })
  let outer_points : V = invoke(read_ring, [
    prop(input, "vertices"),
    v("vertices"),
  ])
  let hole_points : V = if truthy(
      then_value(v2, () => v(!same(prop(input, "cutout"), absent))),
    ) {
    invoke(read_ring, [prop(input, "cutout"), v("cutout")])
  } else {
    absent
  }
  let height : V = v(number(prop(input, "height")) * number(factor))
  if truthy(
      fallback(
        fallback(
          fallback(v(!same(v(type_name(prop(input, "height"))), v("number"))), () => {
            v(!truthy(call(global_value("Number"), "isFinite", [height])))
          }),
          () => v(number(height) < 0.000001),
        ),
        () => v(number(height) > 1000000.0),
      ),
    ) {
    invoke(reject.val, [
      v(
        "height must be positive and between 0.000001 and 1000000 mm after unit conversion",
      ),
    ])
    |> ignore
  }
  let group_2947 : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "triangulateReferenceProfile"),
    [outer_points, hole_points],
  )
  let points : V = prop(group_2947, "points")
  let rings : V = prop(group_2947, "rings")
  let caps : V = prop(group_2947, "caps")
  let outer_area : V = prop(group_2947, "outerArea")
  let hole_area : V = prop(group_2947, "holeArea")
  let area : V = prop(group_2947, "area")
  let count : V = prop(points, "length")
  let vertices : V = sequence(
    spread([
      v(
        call(global_value("Array"), "from", [
          call(points, "map", [
            v(fn(arg_0 : V) -> V {
              let group_3120 : V = arg_0
              let x : V = opt(group_3120, "0")
              let y : V = opt(group_3120, "1")
              return sequence([x, y, v(0)])
            }),
          ]),
        ]),
      ),
      v(
        call(global_value("Array"), "from", [
          call(points, "map", [
            v(fn(arg_0 : V) -> V {
              let group_3158 : V = arg_0
              let x : V = opt(group_3158, "0")
              let y : V = opt(group_3158, "1")
              return sequence([x, y, height])
            }),
          ]),
        ]),
      ),
    ]).cast(),
  )
  let triangles : V = sequence([])
  let faces : V = sequence([])
  for cap in entries(caps) {
    call(triangles, "push", [
      sequence([lookup(cap, v(2)), lookup(cap, v(1)), lookup(cap, v(0))]),
    ])
    |> ignore
    call(faces, "push", [
      obj([
        ("kind", v("bottom")),
        (
          "profile_vertex_indices",
          sequence([lookup(cap, v(2)), lookup(cap, v(1)), lookup(cap, v(0))]),
        ),
      ]),
    ])
    |> ignore
    call(triangles, "push", [
      call(cap, "map", [v(fn(i : V) -> V { return combine(i, count) })]),
    ])
    |> ignore
    call(faces, "push", [
      obj([
        ("kind", v("top")),
        (
          "profile_vertex_indices",
          sequence(
            spread([v(call(global_value("Array"), "from", [cap]))]).cast(),
          ),
        ),
      ]),
    ])
    |> ignore
  }
  for element_3504 in entries(call(rings, "entries", [])) {
    let group_3504 : V = element_3504
    let ring_index : V = opt(group_3504, "0")
    let ring : V = opt(group_3504, "1")
    for i = v(0)
        truthy(v(number(i) < scalar(ring, "length")))
        i = v(number(i) + 1.0) {
      let a : V = lookup(ring, i)
      let b : V = lookup(
        ring,
        v(number(combine(i, v(1))).mod(scalar(ring, "length"))),
      )
      call(triangles, "push", [
        sequence([a, b, combine(b, count)]),
        sequence([a, combine(b, count), combine(a, count)]),
      ])
      |> ignore
      let lineage : V = merge([
        obj([("kind", v("side")), ("profile_edge", sequence([a, b]))]),
        if truthy(v2) {
          obj([
            (
              "ring",
              if truthy(v(same(ring_index, v(0)))) {
                v("outer")
              } else {
                v("cutout")
              },
            ),
          ])
        } else {
          obj([])
        },
        obj([]),
      ])
      call(faces, "push", [
        merge([obj([]), lineage, obj([])]),
        merge([
          obj([]),
          lineage,
          obj([
            (
              "profile_edge",
              sequence(
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      prop(lineage, "profile_edge"),
                    ]),
                  ),
                ]).cast(),
              ),
            ),
          ]),
        ]),
      ])
      |> ignore
    }
  }
  let recipe : V = merge([
    obj([
      ("contract_id", prop(input, "contract_id")),
      ("name", prop(input, "name")),
      ("units", prop(input, "units")),
      ("coordinate_frame", prop(input, "coordinate_frame")),
      (
        "vertices",
        call(prop(input, "vertices"), "map", [
          v(fn(point : V) -> V {
            return sequence(
              spread([v(call(global_value("Array"), "from", [point]))]).cast(),
            )
          }),
        ]),
      ),
      ("height", prop(input, "height")),
    ]),
    if truthy(v2) {
      obj([
        (
          "cutout",
          if truthy(v(same(prop(input, "cutout"), absent))) {
            absent
          } else {
            call(prop(input, "cutout"), "map", [
              v(fn(point : V) -> V {
                return sequence(
                  spread([v(call(global_value("Array"), "from", [point]))]).cast(),
                )
              }),
            ])
          },
        ),
      ])
    } else {
      obj([])
    },
    obj([]),
  ])
  let recipe_hash : V = call(
    call(
      invoke(prop(prop(api_bindings, "dependency_0"), "createHash"), [
        v("sha256"),
      ]),
      "update",
      [
        invoke(prop(prop(api_bindings, "dependency_1"), "canonicalJson"), [
          recipe,
        ]),
      ],
    ),
    "digest",
    [v("hex")],
  )
  let text : V = combine(
    combine(
      combine(
        combine(
          v(
            "# MoonMold profile extrusion; derived reference; units mm\n# editable profile recipe " +
            string(recipe_hash) +
            "\n",
          ),
          call(
            call(vertices, "map", [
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
        call(triangles, "map", [
          v(fn(face : V) -> V {
            return v(
              "f " +
              string(
                call(
                  call(face, "map", [
                    v(fn(i : V) -> V { return combine(i, v(1)) }),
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
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "composeReferenceLayout"),
    [
      obj([
        ("contract_id", v("moonmold.reference-layout.v1")),
        ("name", prop(input, "name")),
        (
          "instances",
          sequence([
            obj([
              ("id", prop(input, "name")),
              (
                "source",
                obj([
                  ("input_format", v("obj")),
                  ("units", v("mm")),
                  ("name", prop(input, "name")),
                  ("text", text),
                ]),
              ),
            ]),
          ]),
        ),
      ]),
    ],
  )
  put(
    result_value,
    "extrusion",
    merge([
      obj([
        (
          "contract_id",
          v(
            "moonmold.reference-profile-extrusion-report." +
            string(if truthy(v2) { v("v2") } else { v("v1") }),
          ),
        ),
        ("recipe_sha256", recipe_hash),
        ("layout_sha256", prop(result_value, "layout_sha256")),
        ("geometry_sha256", prop(result_value, "geometry_sha256")),
        ("recipe", recipe),
        (
          "coordinate_frame",
          v("XY profile at Z=0; extrusion along +Z; output XYZ in millimetres"),
        ),
        (
          "source_winding",
          if truthy(v(number(outer_area) > 0.0)) {
            v("counterclockwise")
          } else {
            v("clockwise")
          },
        ),
        ("height_mm", height),
        ("profile_area_mm2", area),
      ]),
      if truthy(v2) {
        obj([
          (
            "outer_area_mm2",
            v(number(call(global_value("Math"), "abs", [outer_area])) / 2.0),
          ),
          (
            "cutout_area_mm2",
            v(number(call(global_value("Math"), "abs", [hole_area])) / 2.0),
          ),
          (
            "cutout_winding",
            if truthy(hole_points) {
              if truthy(v(number(hole_area) > 0.0)) {
                v("counterclockwise")
              } else {
                v("clockwise")
              }
            } else {
              absent
            },
          ),
          (
            "profile_vertex_lineage",
            call(points, "map", [
              v(fn(__value : V, i : V) -> V {
                return obj([
                  (
                    "ring",
                    if truthy(v(number(i) < scalar(outer_points, "length"))) {
                      v("outer")
                    } else {
                      v("cutout")
                    },
                  ),
                  (
                    "vertex_index",
                    if truthy(v(number(i) < scalar(outer_points, "length"))) {
                      i
                    } else {
                      v(number(i) - scalar(outer_points, "length"))
                    },
                  ),
                ])
              }),
            ]),
          ),
        ])
      } else {
        obj([])
      },
      obj([
        ("cap_triangle_count", prop(caps, "length")),
        ("triangle_lineage", faces),
        (
          "losses",
          sequence([
            v(
              "OBJ/STL and ordinary layout contain triangulated reference geometry; retain the profile recipe to edit the outline or height",
            ),
            if truthy(v2) {
              v(
                "One simple outer ring and at most one strictly interior polygon cutout; no multiple openings, nested islands, curves, bevels, parametric CAD constraints or solid boolean operations",
              )
            } else {
              v(
                "One simple straight-edged ring only; no holes, curves, bevels, parametric CAD constraints or solid boolean operations",
              )
            },
            v(
              "Binary64 arithmetic and a span-squared times 1e-12 cross-product rejection band apply; no certified dimensional tolerance",
            ),
          ]),
        ),
        ("qualification", qualification.val),
        ("physical_authority", v(false)),
      ]),
    ]),
  )
  |> ignore
  put(
    prop(result_value, "exports"),
    "recipe",
    combine(
      call(global_value("JSON"), "stringify", [recipe, absent, v(2)]),
      v("\n"),
    ),
  )
  |> ignore
  put(result_value, "qualification", qualification.val) |> ignore
  return result_value
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_extrusion_contract.val = v("moonmold.reference-profile-extrusion.v1")
  k_extrusion_cutout_contract.val = v("moonmold.reference-profile-extrusion.v2")
  k_extrusion_max_file_bytes.val = v(32000)
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_1"), "AdapterRejection"), [
        v("invalid-reference-extrusion"),
        message,
      ]),
    )
  })
  qualification.val = v(
    "Bounded digital reference mesh from a simple straight-edged XY profile. No engineering CAD, tolerances, material behavior, Blender qualification, manufacturing or physical authority.",
  )
  obj([
    ("EXTRUSION_CONTRACT", k_extrusion_contract.val),
    ("EXTRUSION_CUTOUT_CONTRACT", k_extrusion_cutout_contract.val),
    ("EXTRUSION_MAX_FILE_BYTES", k_extrusion_max_file_bytes.val),
    ("extrudeReferenceProfile", v(extrude_reference_profile)),
  ])
}
