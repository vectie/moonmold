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
  type_name,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let hash : Ref[V] = Ref(undef())

///|
let compare : Ref[V] = Ref(undef())

///|
let key : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
fn section_reference_mesh(arg_0 : V) -> V {
  let input : V = default_value(arg_0, () => obj([]))
  let plane : V = prop(input, "section")
  if truthy(
      fallback(
        fallback(
          fallback(v(!truthy(plane)), () => {
            v(!same(v(type_name(plane)), v("object")))
          }),
          () => call(global_value("Array"), "isArray", [plane]),
        ),
        () => {
          call(call(global_value("Object"), "keys", [plane]), "some", [
            v(fn(name : V) -> V {
              return v(
                !truthy(
                  call(sequence([v("axis"), v("position_mm")]), "includes", [
                    name,
                  ]),
                ),
              )
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [v("section needs axis and position_mm")]) |> ignore
  }
  let axis : V = call(sequence([v("x"), v("y"), v("z")]), "indexOf", [
    prop(plane, "axis"),
  ])
  if truthy(v(number(axis) < 0.0)) {
    invoke(reject.val, [v("section axis must be x, y or z")]) |> ignore
  }
  let position : V = prop(plane, "position_mm")
  if truthy(
      fallback(
        fallback(v(!same(v(type_name(position)), v("number"))), () => {
          v(!truthy(call(global_value("Number"), "isFinite", [position])))
        }),
        () => {
          v(
            number(call(global_value("Math"), "abs", [position])) > 1000000000.0,
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v("section position_mm must be finite and within ±1000000000 mm"),
    ])
    |> ignore
  }
  let mesh : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "transformReferenceMesh"),
    [input],
  )
  let projected_axes : V = call(sequence([v(0), v(1), v(2)]), "filter", [
    v(fn(n : V) -> V { return v(!same(n, axis)) }),
  ])
  let project : V = v(fn(point : V) -> V {
    return call(projected_axes, "map", [
      v(fn(n : V) -> V { return lookup(point, n) }),
    ])
  })
  let max_coordinate : V = call(global_value("Math"), "max", [
    call(global_value("Math"), "abs", [position]),
    call(global_value("Math"), "abs", [
      lookup(prop(prop(mesh, "bounds"), "min"), axis),
    ]),
    call(global_value("Math"), "abs", [
      lookup(prop(prop(mesh, "bounds"), "max"), axis),
    ]),
  ])
  let tolerance : V = call(global_value("Math"), "max", [
    v(1.0e-12),
    v(number(lookup(prop(prop(mesh, "bounds"), "size"), axis)) * 1.0e-10),
    v(
      number(max_coordinate) *
      number(prop(global_value("Number"), "EPSILON")) *
      16.0,
    ),
  ])
  let segments : V = make(global_value("Map"), [])
  let contacts : V = make(global_value("Map"), [])
  let counts : V = obj([
    ("coplanar_triangles", v(0)),
    ("point_touch_triangles", v(0)),
    ("on_plane_edge_triangles", v(0)),
    ("outside_triangles", v(0)),
    ("merged_duplicate_segments", v(0)),
  ])
  let on_plane : V = v(fn(point : V) -> V {
    return call(point, "map", [
      v(fn(n : V, i : V) -> V {
        return if truthy(v(same(i, axis))) {
          position
        } else if truthy(v(same(n, v(0)))) {
          v(0)
        } else {
          n
        }
      }),
    ])
  })
  for element_2034 in entries(call(prop(mesh, "triangles"), "entries", [])) {
    let group_2034 : V = element_2034
    let triangle_id : V = opt(group_2034, "0")
    let triangle : V = opt(group_2034, "1")
    let points : V = call(triangle, "map", [
      v(fn(n : V) -> V { return lookup(prop(mesh, "vertices"), n) }),
    ])
    let signs : V = call(points, "map", [
      v(fn(p : V) -> V {
        return if truthy(
            v(
              number(
                call(global_value("Math"), "abs", [
                  v(number(lookup(p, axis)) - number(position)),
                ]),
              ) <=
              number(tolerance),
            ),
          ) {
          v(0)
        } else {
          call(global_value("Math"), "sign", [
            v(number(lookup(p, axis)) - number(position)),
          ])
        }
      }),
    ])
    if truthy(
        call(signs, "every", [v(fn(n : V) -> V { return v(same(n, v(0))) })]),
      ) {
      ({
        let prior = prop(counts, "coplanar_triangles")
        put(
          counts,
          "coplanar_triangles",
          combine(prop(counts, "coplanar_triangles"), v(1)),
        )
        |> ignore
        prior
      })
      |> ignore
      continue
    }
    let intersections : V = make(global_value("Map"), [])
    for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
      if truthy(v(same(lookup(signs, i), v(0)))) {
        let p : V = invoke(on_plane, [lookup(points, i)])
        call(intersections, "set", [invoke(key.val, [p]), p]) |> ignore
      }
      let j : V = v(number(combine(i, v(1))).mod(3.0))
      if truthy(v(number(lookup(signs, i)) * number(lookup(signs, j)) < 0.0)) {
        let group_2728 : V = call(
          sequence([lookup(points, i), lookup(points, j)]),
          "sort",
          [compare.val],
        )
        let a : V = opt(group_2728, "0")
        let b : V = opt(group_2728, "1")
        let fraction : V = v(
          (number(position) - number(lookup(a, axis))) /
          (number(lookup(b, axis)) - number(lookup(a, axis))),
        )
        let p : V = invoke(on_plane, [
          call(a, "map", [
            v(fn(n : V, k : V) -> V {
              return combine(
                n,
                v((number(lookup(b, k)) - number(n)) * number(fraction)),
              )
            }),
          ]),
        ])
        call(intersections, "set", [invoke(key.val, [p]), p]) |> ignore
      }
    }
    let hits : V = call(
      sequence(
        spread([
          v(
            call(global_value("Array"), "from", [
              call(intersections, "values", []),
            ]),
          ),
        ]).cast(),
      ),
      "sort",
      [compare.val],
    )
    if truthy(v(!truthy(prop(hits, "length")))) {
      ({
        let prior = prop(counts, "outside_triangles")
        put(
          counts,
          "outside_triangles",
          combine(prop(counts, "outside_triangles"), v(1)),
        )
        |> ignore
        prior
      })
      |> ignore
      continue
    }
    if truthy(v(same(prop(hits, "length"), v(1)))) {
      ({
        let prior = prop(counts, "point_touch_triangles")
        put(
          counts,
          "point_touch_triangles",
          combine(prop(counts, "point_touch_triangles"), v(1)),
        )
        |> ignore
        prior
      })
      |> ignore
      let id : V = invoke(key.val, [lookup(hits, v(0))])
      if truthy(v(!truthy(call(contacts, "has", [id])))) {
        call(contacts, "set", [
          id,
          obj([
            ("point_mm", lookup(hits, v(0))),
            ("uv_mm", invoke(project, [lookup(hits, v(0))])),
            ("triangle_ids", sequence([])),
          ]),
        ])
        |> ignore
      }
      call(prop(call(contacts, "get", [id]), "triangle_ids"), "push", [
        triangle_id,
      ])
      |> ignore
      continue
    }
    let group_3376 : V = hits
    let a : V = opt(group_3376, "0")
    let b : V = opt(group_3376, "1")
    let id : V = v(
      string(invoke(key.val, [a])) + ";" + string(invoke(key.val, [b])),
    )
    if truthy(
        v(
          same(
            prop(
              call(signs, "filter", [
                v(fn(n : V) -> V { return v(same(n, v(0))) }),
              ]),
              "length",
            ),
            v(2),
          ),
        ),
      ) {
      ({
        let prior = prop(counts, "on_plane_edge_triangles")
        put(
          counts,
          "on_plane_edge_triangles",
          combine(prop(counts, "on_plane_edge_triangles"), v(1)),
        )
        |> ignore
        prior
      })
      |> ignore
    }
    if truthy(v(!truthy(call(segments, "has", [id])))) {
      call(segments, "set", [
        id,
        obj([
          ("start_mm", a),
          ("end_mm", b),
          ("start_uv_mm", invoke(project, [a])),
          ("end_uv_mm", invoke(project, [b])),
          (
            "length_mm",
            call(
              global_value("Math"),
              "hypot",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(a, "map", [
                      v(fn(n : V, i : V) -> V {
                        return v(number(lookup(b, i)) - number(n))
                      }),
                    ]),
                  ]),
                ),
              ]).cast(),
            ),
          ),
          ("triangle_ids", sequence([])),
        ]),
      ])
      |> ignore
    } else {
      ({
        let prior = prop(counts, "merged_duplicate_segments")
        put(
          counts,
          "merged_duplicate_segments",
          combine(prop(counts, "merged_duplicate_segments"), v(1)),
        )
        |> ignore
        prior
      })
      |> ignore
    }
    call(prop(call(segments, "get", [id]), "triangle_ids"), "push", [
      triangle_id,
    ])
    |> ignore
  }
  let lines : V = sequence(
    spread([
      v(call(global_value("Array"), "from", [call(segments, "values", [])])),
    ]).cast(),
  )
  let points : V = sequence(
    spread([
      v(call(global_value("Array"), "from", [call(contacts, "values", [])])),
    ]).cast(),
  )
  let observed : V = sequence(
    spread([
      v(
        call(global_value("Array"), "from", [
          call(lines, "flatMap", [
            v(fn(line : V) -> V {
              return sequence([
                prop(line, "start_uv_mm"),
                prop(line, "end_uv_mm"),
              ])
            }),
          ]),
        ]),
      ),
      v(
        call(global_value("Array"), "from", [
          call(points, "map", [v(fn(p : V) -> V { return prop(p, "uv_mm") })]),
        ]),
      ),
    ]).cast(),
  )
  let bounds : V = if truthy(prop(observed, "length")) {
    call(observed, "reduce", [
      v(fn(bounds : V, p : V) -> V {
        return obj([
          (
            "min",
            call(prop(bounds, "min"), "map", [
              v(fn(n : V, i : V) -> V {
                return call(global_value("Math"), "min", [n, lookup(p, i)])
              }),
            ]),
          ),
          (
            "max",
            call(prop(bounds, "max"), "map", [
              v(fn(n : V, i : V) -> V {
                return call(global_value("Math"), "max", [n, lookup(p, i)])
              }),
            ]),
          ),
        ])
      }),
      obj([
        (
          "min",
          sequence(
            spread([
              v(call(global_value("Array"), "from", [lookup(observed, v(0))])),
            ]).cast(),
          ),
        ),
        (
          "max",
          sequence(
            spread([
              v(call(global_value("Array"), "from", [lookup(observed, v(0))])),
            ]).cast(),
          ),
        ),
      ]),
    ])
  } else {
    absent
  }
  if truthy(bounds) {
    put(
      bounds,
      "size",
      call(prop(bounds, "max"), "map", [
        v(fn(n : V, i : V) -> V {
          return v(number(n) - number(lookup(prop(bounds, "min"), i)))
        }),
      ]),
    )
    |> ignore
  }
  let result_value : V = merge([
    obj([
      ("contract_id", v("moonmold.reference-section.v1")),
      ("name", prop(mesh, "name")),
      ("source_sha256", prop(mesh, "source_sha256")),
      ("source_format", prop(mesh, "source_format")),
      ("source_units", prop(mesh, "source_units")),
    ]),
    if truthy(prop(mesh, "source_encoding")) {
      obj([("source_encoding", prop(mesh, "source_encoding"))])
    } else {
      obj([])
    },
    obj([]),
    if truthy(prop(mesh, "selection")) {
      obj([
        ("selection", prop(mesh, "selection")),
        ("source", prop(mesh, "source")),
        ("source_faces", prop(mesh, "source_faces")),
        ("source_vertex_indices", prop(mesh, "source_vertex_indices")),
        ("triangle_source_faces", prop(mesh, "triangle_source_faces")),
        (
          "triangle_id_scope",
          v(
            "Indices in the selected mesh; triangle_source_faces maps each to its original OBJ face",
          ),
        ),
      ])
    } else {
      obj([])
    },
    obj([
      ("transform", prop(mesh, "transform")),
      ("transform_order", prop(mesh, "transform_order")),
      ("transform_sha256", invoke(hash.val, [prop(mesh, "transform")])),
      (
        "transformed_mesh_sha256",
        invoke(hash.val, [
          obj([
            ("units", prop(mesh, "units")),
            ("vertices", prop(mesh, "vertices")),
            ("triangles", prop(mesh, "triangles")),
          ]),
        ]),
      ),
      ("units", v("mm")),
      (
        "coordinate_frame",
        v("Transformed source axes; no axis convention inferred"),
      ),
      (
        "plane",
        obj([
          ("axis", prop(plane, "axis")),
          ("position_mm", position),
          (
            "projected_axes",
            call(projected_axes, "map", [
              v(fn(i : V) -> V {
                return lookup(sequence([v("x"), v("y"), v("z")]), i)
              }),
            ]),
          ),
        ]),
      ),
      ("tolerance_mm", tolerance),
      (
        "coplanar_policy",
        v(
          "Skip triangles whose three vertices are within tolerance of the plane; keep on-plane edges of noncoplanar triangles. No coplanar boundary or filled area is inferred.",
        ),
      ),
      (
        "duplicate_policy",
        v(
          "Merge exactly coincident endpoint pairs, retaining triangle IDs; no approximate welding or contour joining",
        ),
      ),
      (
        "status",
        if truthy(prop(lines, "length")) {
          v("segments")
        } else if truthy(prop(points, "length")) {
          v("point-contact")
        } else if truthy(prop(counts, "coplanar_triangles")) {
          v("coplanar-only")
        } else {
          v("empty")
        },
      ),
      ("segment_count", prop(lines, "length")),
      ("point_contact_count", prop(points, "length")),
      ("source_triangle_count", prop(mesh, "triangle_count")),
      ("diagnostics", counts),
      ("bounds_uv_mm", bounds),
      (
        "segment_length_sum_mm",
        call(lines, "reduce", [
          v(fn(sum : V, line : V) -> V {
            return combine(sum, prop(line, "length_mm"))
          }),
          v(0),
        ]),
      ),
      ("segments", lines),
      ("point_contacts", points),
      ("source_losses", prop(mesh, "losses")),
      (
        "qualification",
        v(
          "Unqualified reference section; open segments and point contacts are retained. No closed contour, area, solid, watertightness or manufacturing suitability is asserted.",
        ),
      ),
      ("physical_authority", v(false)),
    ]),
  ])
  put(result_value, "section_sha256", invoke(hash.val, [result_value]))
  |> ignore
  return merge([
    obj([]),
    result_value,
    obj([
      (
        "exports",
        obj([
          (
            "dxf",
            invoke(prop(prop(api_bindings, "dependency_0"), "sectionDxf"), [
              result_value,
            ]),
          ),
          (
            "svg",
            invoke(prop(prop(api_bindings, "dependency_4"), "sectionSvg"), [
              result_value,
            ]),
          ),
          (
            "csv",
            invoke(prop(prop(api_bindings, "dependency_4"), "sectionCsv"), [
              result_value,
            ]),
          ),
        ]),
      ),
    ]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  hash.val = v(fn(value : V) -> V {
    return call(
      call(
        invoke(prop(prop(api_bindings, "dependency_1"), "createHash"), [
          v("sha256"),
        ]),
        "update",
        [
          invoke(prop(prop(api_bindings, "dependency_2"), "canonicalJson"), [
            value,
          ]),
        ],
      ),
      "digest",
      [v("hex")],
    )
  })
  compare.val = v(fn(a : V, b : V) -> V {
    return fallback(
      fallback(v(number(lookup(a, v(0))) - number(lookup(b, v(0)))), () => {
        v(number(lookup(a, v(1))) - number(lookup(b, v(1))))
      }),
      () => v(number(lookup(a, v(2))) - number(lookup(b, v(2)))),
    )
  })
  key.val = v(fn(point : V) -> V { return call(point, "join", [v(",")]) })
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_2"), "AdapterRejection"), [
        v("invalid-reference-section"),
        message,
      ]),
    )
  })
  obj([("sectionReferenceMesh", v(section_reference_mesh))])
}
