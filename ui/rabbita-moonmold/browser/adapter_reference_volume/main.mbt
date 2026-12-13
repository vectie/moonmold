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
  coalesce,
  then_value,
  type_name,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_volume_contract : Ref[V] = Ref(undef())

///|
let k_volume_max_request_bytes : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
let sum : Ref[V] = Ref(undef())

///|
fn inspect_part(composed : V, part : V) -> V {
  let points : V = sequence([])
  let indices : V = make(global_value("Map"), [])
  let faces : V = sequence([])
  let edges : V = make(global_value("Map"), [])
  for i = prop(prop(part, "triangle_range"), "start")
      truthy(
       v(
         number(i) <
         number(
           combine(
             prop(prop(part, "triangle_range"), "start"),
             prop(prop(part, "triangle_range"), "count"),
           ),
         ),
       ),
     )
      i = v(number(i) + 1.0) {
    let face : V = call(lookup(prop(composed, "triangles"), i), "map", [
      v(fn(index : V) -> V {
        let point : V = lookup(prop(composed, "vertices"), index)
        let key : V = call(point, "join", [v(",")])
        if truthy(v(!truthy(call(indices, "has", [key])))) {
          call(indices, "set", [key, prop(points, "length")]) |> ignore
          call(points, "push", [point]) |> ignore
        }
        return call(indices, "get", [key])
      }),
    ])
    let face_index : V = prop(faces, "length")
    call(faces, "push", [face]) |> ignore
    for edge = v(0); truthy(v(number(edge) < 3.0)); edge = v(number(edge) + 1.0) {
      let a : V = lookup(face, edge)
      let b : V = lookup(face, v(number(combine(edge, v(1))).mod(3.0)))
      let key : V = v(
        string(call(global_value("Math"), "min", [a, b])) +
        "," +
        string(call(global_value("Math"), "max", [a, b])),
      )
      if truthy(v(!truthy(call(edges, "has", [key])))) {
        call(edges, "set", [key, sequence([])]) |> ignore
      }
      call(call(edges, "get", [key]), "push", [
        obj([
          ("face", face_index),
          (
            "direction",
            if truthy(v(number(a) < number(b))) {
              v(1)
            } else {
              v(-1.0)
            },
          ),
        ]),
      ])
      |> ignore
    }
  }
  let mut boundary : V = v(0)
  let mut nonmanifold : V = v(0)
  let mut inconsistent : V = v(0)
  let parent : V = call(faces, "map", [
    v(fn(__value : V, i : V) -> V { return i }),
  ])
  fn root(i : V) -> V {
    let mut i = i
    while truthy(v(!same(lookup(parent, i), i))) {
      put(parent, string(i), lookup(parent, lookup(parent, i))) |> ignore
      ({
        i = lookup(parent, i)
        i
      })
      |> ignore
    }
    return i
  }
  for uses in entries(call(edges, "values", [])) {
    if truthy(v(same(prop(uses, "length"), v(1)))) {
      ({
        let prior = boundary
        ({
          boundary = combine(boundary, v(1))
          boundary
        })
        |> ignore
        prior
      })
      |> ignore
    }
    if truthy(v(scalar(uses, "length") > 2.0)) {
      ({
        let prior = nonmanifold
        ({
          nonmanifold = combine(nonmanifold, v(1))
          nonmanifold
        })
        |> ignore
        prior
      })
      |> ignore
    }
    if truthy(
        then_value(v(same(prop(uses, "length"), v(2))), () => {
          v(
            same(
              prop(lookup(uses, v(0)), "direction"),
              prop(lookup(uses, v(1)), "direction"),
            ),
          )
        }),
      ) {
      ({
        let prior = inconsistent
        ({
          inconsistent = combine(inconsistent, v(1))
          inconsistent
        })
        |> ignore
        prior
      })
      |> ignore
    }
    for i = v(1)
        truthy(v(number(i) < scalar(uses, "length")))
        i = v(number(i) + 1.0) {
      put(
        parent,
        string(root(prop(lookup(uses, i), "face"))),
        root(prop(lookup(uses, v(0)), "face")),
      )
      |> ignore
    }
  }
  let result_value : V = obj([
    ("instance_id", prop(part, "id")),
    ("source_sha256", prop(part, "source_sha256")),
    ("source_format", prop(part, "source_format")),
    ("source_units", prop(part, "source_units")),
    (
      "transform",
      invoke(global_value("structuredClone"), [prop(part, "transform")]),
    ),
    (
      "source_losses",
      sequence(
        spread([v(call(global_value("Array"), "from", [prop(part, "losses")]))]).cast(),
      ),
    ),
    ("triangle_count", prop(faces, "length")),
    (
      "topology",
      obj([
        ("boundary_edges", boundary),
        ("nonmanifold_edges", nonmanifold),
        ("inconsistent_edges", inconsistent),
        (
          "matching",
          v("exact-placed-coordinate-edges; no tolerance or source repair"),
        ),
      ]),
    ),
  ])
  if truthy(fallback(fallback(boundary, () => nonmanifold), () => inconsistent)) {
    return merge([
      obj([]),
      result_value,
      obj([
        ("status", v("unavailable-topology")),
        ("components", sequence([])),
        ("shell_sum_volume_mm3", absent),
        ("volume_centroid_mm", absent),
      ]),
    ])
  }
  let groups : V = make(global_value("Map"), [])
  call(faces, "forEach", [
    v(fn(face : V, i : V) -> V {
      let key : V = root(i)
      if truthy(v(!truthy(call(groups, "has", [key])))) {
        call(groups, "set", [key, sequence([])]) |> ignore
      }
      call(call(groups, "get", [key]), "push", [face]) |> ignore
      undef()
    }),
  ])
  |> ignore
  let components : V = sequence([])
  for triangles in entries(call(groups, "values", [])) {
    let origin : V = lookup(points, lookup(lookup(triangles, v(0)), v(0)))
    let volume : V = invoke(sum.val, [])
    let moments : V = sequence([
      invoke(sum.val, []),
      invoke(sum.val, []),
      invoke(sum.val, []),
    ])
    for face in entries(triangles) {
      let group_2955 : V = call(face, "map", [
        v(fn(index : V) -> V {
          return call(lookup(points, index), "map", [
            v(fn(x : V, axis : V) -> V {
              return v(number(x) - number(lookup(origin, axis)))
            }),
          ])
        }),
      ])
      let a : V = opt(group_2955, "0")
      let b : V = opt(group_2955, "1")
      let c : V = opt(group_2955, "2")
      let six : V = combine(
        combine(
          v(
            number(lookup(a, v(0))) *
            (
              number(lookup(b, v(1))) * number(lookup(c, v(2))) -
              number(lookup(b, v(2))) * number(lookup(c, v(1)))
            ),
          ),
          v(
            number(lookup(a, v(1))) *
            (
              number(lookup(b, v(2))) * number(lookup(c, v(0))) -
              number(lookup(b, v(0))) * number(lookup(c, v(2)))
            ),
          ),
        ),
        v(
          number(lookup(a, v(2))) *
          (
            number(lookup(b, v(0))) * number(lookup(c, v(1))) -
            number(lookup(b, v(1))) * number(lookup(c, v(0)))
          ),
        ),
      )
      call(volume, "add", [v(number(six) / 6.0)]) |> ignore
      call(moments, "forEach", [
        v(fn(moment : V, axis : V) -> V {
          return call(moment, "add", [
            v(
              number(six) /
              24.0 *
              number(
                combine(
                  combine(lookup(a, axis), lookup(b, axis)),
                  lookup(c, axis),
                ),
              ),
            ),
          ])
        }),
      ])
      |> ignore
    }
    let signed : V = call(volume, "get", [])
    let centroid : V = call(moments, "map", [
      v(fn(moment : V, axis : V) -> V {
        return combine(
          lookup(origin, axis),
          v(number(call(moment, "get", [])) / number(signed)),
        )
      }),
    ])
    if truthy(
        fallback(
          fallback(
            v(!truthy(call(global_value("Number"), "isFinite", [signed]))),
            () => v(same(signed, v(0))),
          ),
          () => {
            call(centroid, "some", [
              v(fn(x : V) -> V {
                return v(!truthy(call(global_value("Number"), "isFinite", [x])))
              }),
            ])
          },
        ),
      ) {
      return merge([
        obj([]),
        result_value,
        obj([
          ("status", v("unavailable-zero-or-nonfinite-volume")),
          ("components", sequence([])),
          ("shell_sum_volume_mm3", absent),
          ("volume_centroid_mm", absent),
        ]),
      ])
    }
    call(components, "push", [
      obj([
        ("component", combine(prop(components, "length"), v(1))),
        ("triangle_count", prop(triangles, "length")),
        ("signed_volume_mm3", signed),
        (
          "absolute_algebraic_volume_mm3",
          call(global_value("Math"), "abs", [signed]),
        ),
        ("volume_centroid_mm", centroid),
        (
          "winding",
          if truthy(v(number(signed) > 0.0)) {
            v("positive")
          } else {
            v("negative")
          },
        ),
      ]),
    ])
    |> ignore
  }
  let total : V = invoke(sum.val, [])
  let moments : V = sequence([
    invoke(sum.val, []),
    invoke(sum.val, []),
    invoke(sum.val, []),
  ])
  for component in entries(components) {
    call(total, "add", [prop(component, "absolute_algebraic_volume_mm3")])
    |> ignore
    call(moments, "forEach", [
      v(fn(m : V, axis : V) -> V {
        return call(m, "add", [
          v(
            number(lookup(prop(component, "volume_centroid_mm"), axis)) *
            number(prop(component, "absolute_algebraic_volume_mm3")),
          ),
        ])
      }),
    ])
    |> ignore
  }
  let value : V = call(total, "get", [])
  let centroid : V = call(moments, "map", [
    v(fn(m : V) -> V { return v(number(call(m, "get", [])) / number(value)) }),
  ])
  if truthy(
      fallback(v(!truthy(call(global_value("Number"), "isFinite", [value]))), () => {
        call(centroid, "some", [
          v(fn(x : V) -> V {
            return v(!truthy(call(global_value("Number"), "isFinite", [x])))
          }),
        ])
      }),
    ) {
    invoke(reject.val, [v("Volume accumulation overflows")]) |> ignore
  }
  return merge([
    obj([]),
    result_value,
    obj([
      ("status", v("algebraic-shell-estimate")),
      ("components", components),
      ("shell_sum_volume_mm3", value),
      ("volume_centroid_mm", centroid),
    ]),
  ])
}

///|
fn measure_reference_volume(input : V) -> V {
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
                  call(sequence([v("layout"), v("instance_ids")]), "includes", [
                    key,
                  ]),
                ),
              )
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [
      v("Volume request accepts only layout and instance_ids"),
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
    invoke(reject.val, [v("Choose 1 through 16 unique existing instance IDs")])
    |> ignore
  }
  let composed : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  if truthy(
      call(ids, "some", [
        v(fn(id : V) -> V {
          return v(
            !truthy(
              call(prop(composed, "parts"), "some", [
                v(fn(part : V) -> V { return v(same(prop(part, "id"), id)) }),
              ]),
            ),
          )
        }),
      ]),
    ) {
    invoke(reject.val, [
      v("Every selected instance ID must exist in this layout"),
    ])
    |> ignore
  }
  let parts : V = call(
    call(prop(composed, "parts"), "filter", [
      v(fn(part : V) -> V { return call(ids, "includes", [prop(part, "id")]) }),
    ]),
    "map",
    [v(fn(part : V) -> V { return inspect_part(composed, part) })],
  )
  let complete : V = call(parts, "every", [
    v(fn(part : V) -> V {
      return v(same(prop(part, "status"), v("algebraic-shell-estimate")))
    }),
  ])
  let total : V = if truthy(complete) {
    call(parts, "reduce", [
      v(fn(n : V, part : V) -> V {
        return combine(n, prop(part, "shell_sum_volume_mm3"))
      }),
      v(0),
    ])
  } else {
    absent
  }
  if truthy(
      then_value(v(!same(total, absent)), () => {
        v(!truthy(call(global_value("Number"), "isFinite", [total])))
      }),
    ) {
    invoke(reject.val, [v("Volume sum overflows")]) |> ignore
  }
  let report : V = obj([
    ("contract_id", k_volume_contract.val),
    ("layout_name", prop(prop(composed, "layout"), "name")),
    ("layout_sha256", prop(composed, "layout_sha256")),
    ("geometry_sha256", prop(composed, "geometry_sha256")),
    (
      "instance_ids",
      call(parts, "map", [
        v(fn(part : V) -> V { return prop(part, "instance_id") }),
      ]),
    ),
    ("instance_count", prop(parts, "length")),
    ("measurement_kind", v("sum-of-absolute-algebraic-shell-volumes")),
    (
      "status",
      if truthy(complete) {
        v("algebraic-shell-estimate")
      } else {
        v("partial-unavailable")
      },
    ),
    ("parts", parts),
    ("shell_sum_volume_mm3", total),
    (
      "shell_sum_volume_m3",
      if truthy(v(same(total, absent))) {
        absent
      } else {
        v(number(total) / 1000000000.0)
      },
    ),
    ("physical_authority", v(false)),
    (
      "qualification",
      v(
        "Algebraic closed-shell estimate only. Not Boolean union, cavity-aware volume, mass, capacity, watertightness certification or manufacturing evidence.",
      ),
    ),
    (
      "limitations",
      sequence([
        v(
          "Every edge-connected shell contributes the absolute value of its signed tetrahedral volume. Reversing the whole shell reverses signed volume but preserves its absolute estimate and centroid.",
        ),
        v(
          "Nested, overlapping, coincident or separate shells and instances count independently. Cavities are not subtracted, overlaps are not removed, and no collision or self-intersection test is performed. Even a closed consistently oriented mesh may self-intersect, so these values are algebraic estimates, not certified enclosed solids.",
        ),
        v(
          "Exact placed-coordinate edge matching supports separate but equal STL vertices; no tolerance-based welding, hole filling, normal repair or change to editable sources occurs. Every edge must occur twice with opposite directions. Open, nonmanifold or inconsistently wound parts retain unavailable results while other parts remain inspectable.",
        ),
        v(
          "Volume centroid assumes the represented shell volume without material density and is not a mass center. IEEE double precision, source triangulation and import losses apply; zero or nonfinite volume is unavailable. No accuracy or physical suitability guarantee.",
        ),
        v(
          "The report binds the full applied layout and geometry. Save the editable layout separately and recalculate after source, selection, scale or placement edits.",
        ),
      ]),
    ),
  ])
  let columns : V = sequence([
    v("contract_id"),
    v("layout_sha256"),
    v("geometry_sha256"),
    v("instance_id"),
    v("status"),
    v("source_sha256"),
    v("shell_count"),
    v("shell_sum_volume_mm3"),
    v("centroid_x_mm"),
    v("centroid_y_mm"),
    v("centroid_z_mm"),
    v("boundary_edges"),
    v("nonmanifold_edges"),
    v("inconsistent_edges"),
    v("physical_authority"),
  ])
  let rows : V = call(parts, "map", [
    v(fn(part : V) -> V {
      return sequence(
        spread([
          sequence([k_volume_contract.val]),
          sequence([prop(report, "layout_sha256")]),
          sequence([prop(report, "geometry_sha256")]),
          sequence([prop(part, "instance_id")]),
          sequence([prop(part, "status")]),
          sequence([prop(part, "source_sha256")]),
          sequence([prop(prop(part, "components"), "length")]),
          sequence([coalesce(prop(part, "shell_sum_volume_mm3"), () => v(""))]),
          v(
            call(global_value("Array"), "from", [
              coalesce(prop(part, "volume_centroid_mm"), () => {
                sequence([v(""), v(""), v("")])
              }),
            ]),
          ),
          sequence([prop(prop(part, "topology"), "boundary_edges")]),
          sequence([prop(prop(part, "topology"), "nonmanifold_edges")]),
          sequence([prop(prop(part, "topology"), "inconsistent_edges")]),
          sequence([v(false)]),
        ]).cast(),
      )
    }),
  ])
  return merge([
    obj([]),
    report,
    obj([
      (
        "exports",
        obj([
          (
            "json",
            combine(
              call(global_value("JSON"), "stringify", [report, absent, v(2)]),
              v("\n"),
            ),
          ),
          (
            "csv",
            combine(
              call(
                call(
                  sequence(
                    spread([
                      sequence([columns]),
                      v(call(global_value("Array"), "from", [rows])),
                    ]).cast(),
                  ),
                  "map",
                  [v(fn(row : V) -> V { return call(row, "join", [v(",")]) })],
                ),
                "join",
                [v("\r\n")],
              ),
              v("\r\n"),
            ),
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
  k_volume_contract.val = v("moonmold.reference-shell-volume.v1")
  k_volume_max_request_bytes.val = v(3100000)
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-volume"),
        message,
      ]),
    )
  })
  sum.val = v(fn() -> V {
    let mut value : V = v(0)
    let mut correction : V = v(0)
    return obj([
      (
        "add",
        v(fn(n : V) -> V {
          let a : V = v(number(n) - number(correction))
          let b : V = combine(value, a)
          ({
            correction = v(number(b) - number(value) - number(a))
            correction
          })
          |> ignore
          ({
            value = b
            value
          })
          |> ignore
          undef()
        }),
      ),
      ("get", v(fn() -> V { return value })),
    ])
  })
  obj([
    ("VOLUME_CONTRACT", k_volume_contract.val),
    ("VOLUME_MAX_REQUEST_BYTES", k_volume_max_request_bytes.val),
    ("measureReferenceVolume", v(measure_reference_volume)),
  ])
}
