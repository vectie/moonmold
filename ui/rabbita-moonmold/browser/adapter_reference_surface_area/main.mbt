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
  lookup,
  truthy,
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
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_surface_area_contract : Ref[V] = Ref(undef())

///|
let k_surface_area_max_request_bytes : Ref[V] = Ref(undef())

///|
let k_surface_area_columns : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
fn sum() -> V {
  let mut value : V = v(0)
  let mut correction : V = v(0)
  return obj([
    (
      "add",
      v(fn(next : V) -> V {
        let adjusted : V = v(number(next) - number(correction))
        let total : V = combine(value, adjusted)
        ({
          correction = v(number(total) - number(value) - number(adjusted))
          correction
        })
        |> ignore
        ({
          value = total
          value
        })
        |> ignore
        undef()
      }),
    ),
    ("get", v(fn() -> V { return value })),
  ])
}

///|
fn accumulator() -> V {
  let area : V = sum()
  let moments : V = sequence([sum(), sum(), sum()])
  let mut count : V = v(0)
  return obj([
    (
      "add",
      v(fn(weight : V, centroid : V) -> V {
        ({
          let prior = count
          ({
            count = combine(count, v(1))
            count
          })
          |> ignore
          prior
        })
        |> ignore
        call(area, "add", [weight]) |> ignore
        call(centroid, "forEach", [
          v(fn(coordinate : V, axis : V) -> V {
            return call(lookup(moments, axis), "add", [
              v(number(weight) * number(coordinate)),
            ])
          }),
        ])
        |> ignore
        undef()
      }),
    ),
    (
      "result",
      v(fn() -> V {
        let total : V = call(area, "get", [])
        return obj([
          ("triangle_count", count),
          ("triangle_sum_area_mm2", total),
          ("triangle_sum_area_m2", v(number(total) / 1000000.0)),
          (
            "surface_centroid_mm",
            call(moments, "map", [
              v(fn(moment : V) -> V {
                return v(number(call(moment, "get", [])) / number(total))
              }),
            ]),
          ),
        ])
      }),
    ),
  ])
}

///|
fn measure_reference_surface_area(input : V) -> V {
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
      v("Surface-area request accepts only layout and instance_ids"),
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
  let chosen : V = make(global_value("Set"), [ids])
  let total : V = accumulator()
  let parts : V = sequence([])
  for element_2502 in entries(call(prop(composed, "parts"), "entries", [])) {
    let group_2502 : V = element_2502
    let index : V = opt(group_2502, "0")
    let part : V = opt(group_2502, "1")
    if truthy(v(!truthy(call(chosen, "has", [prop(part, "id")])))) {
      continue
    }
    let measured : V = accumulator()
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
      let group_2745 : V = call(lookup(prop(composed, "triangles"), i), "map", [
        v(fn(vertex : V) -> V {
          return lookup(prop(composed, "vertices"), vertex)
        }),
      ])
      let a : V = opt(group_2745, "0")
      let b : V = opt(group_2745, "1")
      let c : V = opt(group_2745, "2")
      let u : V = call(b, "map", [
        v(fn(n : V, axis : V) -> V {
          return v(number(n) - number(lookup(a, axis)))
        }),
      ])
      let v_value : V = call(c, "map", [
        v(fn(n : V, axis : V) -> V {
          return v(number(n) - number(lookup(a, axis)))
        }),
      ])
      let area : V = v(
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
        ) /
        2.0,
      )
      if truthy(
          fallback(v(!truthy(v(number(area) > 0.0))), () => {
            v(!truthy(call(global_value("Number"), "isFinite", [area])))
          }),
        ) {
        invoke(reject.val, [
          v(
            "Triangle area is not positive and finite at this coordinate precision",
          ),
        ])
        |> ignore
      }
      let centroid : V = call(a, "map", [
        v(fn(n : V, axis : V) -> V {
          return v(
            number(combine(combine(n, lookup(b, axis)), lookup(c, axis))) / 3.0,
          )
        }),
      ])
      call(measured, "add", [area, centroid]) |> ignore
      call(total, "add", [area, centroid]) |> ignore
    }
    let source : V = prop(
      lookup(prop(prop(composed, "layout"), "instances"), index),
      "source",
    )
    call(parts, "push", [
      merge([
        obj([
          ("instance_id", prop(part, "id")),
          ("source_sha256", prop(part, "source_sha256")),
          ("source_name", prop(part, "source_name")),
          ("source_format", prop(part, "source_format")),
          ("source_units", prop(part, "source_units")),
        ]),
        if truthy(prop(source, "part_ids")) {
          obj([
            (
              "part_ids",
              sequence(
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      prop(source, "part_ids"),
                    ]),
                  ),
                ]).cast(),
              ),
            ),
          ])
        } else {
          obj([])
        },
        obj([]),
        if truthy(prop(source, "node_ids")) {
          obj([
            (
              "node_ids",
              sequence(
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      prop(source, "node_ids"),
                    ]),
                  ),
                ]).cast(),
              ),
            ),
          ])
        } else {
          obj([])
        },
        obj([
          (
            "transform",
            invoke(global_value("structuredClone"), [prop(part, "transform")]),
          ),
          (
            "triangle_range",
            merge([obj([]), prop(part, "triangle_range"), obj([])]),
          ),
        ]),
        call(measured, "result", []),
        obj([
          (
            "source_losses",
            sequence(
              spread([
                v(call(global_value("Array"), "from", [prop(part, "losses")])),
              ]).cast(),
            ),
          ),
        ]),
      ]),
    ])
    |> ignore
  }
  let report : V = obj([
    ("contract_id", k_surface_area_contract.val),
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
    ("layout_instance_count", prop(composed, "instance_count")),
    ("frame", v("placed layout XYZ; Z is the grounding axis")),
    ("measurement_kind", v("unsigned-triangle-sum")),
    ("parts", parts),
    ("total", call(total, "result", [])),
    ("physical_authority", v(false)),
    (
      "qualification",
      v(
        "Descriptive triangle-sum area only. Not exposed exterior area, material quantity, solid volume, mass, engineering accuracy or physical suitability evidence.",
      ),
    ),
    (
      "limitations",
      sequence([
        v(
          "Each represented triangle is counted once regardless of winding. Duplicate, overlapping, internal and coincident faces count independently, including separate instances. No exterior-surface union or occlusion test is performed.",
        ),
        v(
          "An open sheet is counted as the sum of its faces, without an inferred second side, thickness, waste or material allowance. Source polygon triangulation and import losses apply.",
        ),
        v(
          "Unreferenced vertices contribute neither area nor surface centroid. The centroid is area-weighted over represented triangles, not a volume center of mass. Degenerate source or collapsed transformed triangles reject through the composer; nonpositive or nonfinite measured area also rejects.",
        ),
        v(
          "IEEE double and source precision apply. Measurement uses actual placed coordinates, so very small geometry at large translations may lose precision. Collapsed triangles reject instead of generating a schedule. No tolerance, repair or precision guarantee is inferred.",
        ),
        v(
          "This separate observation binds to the exact full layout and geometry, including unchosen instances. Save the editable layout too; remeasure after any source, selection or placement edit. CSV is a read-only schedule, not an editable layout.",
        ),
      ]),
    ),
  ])
  let rows : V = call(parts, "map", [
    v(fn(part : V) -> V {
      return sequence(
        spread([
          sequence([k_surface_area_contract.val]),
          sequence([prop(report, "layout_sha256")]),
          sequence([prop(report, "geometry_sha256")]),
          sequence([prop(part, "instance_id")]),
          sequence([prop(part, "source_sha256")]),
          sequence([prop(part, "source_format")]),
          sequence([prop(part, "source_units")]),
          sequence([prop(part, "triangle_count")]),
          sequence([prop(part, "triangle_sum_area_mm2")]),
          sequence([prop(part, "triangle_sum_area_m2")]),
          v(
            call(global_value("Array"), "from", [
              prop(part, "surface_centroid_mm"),
            ]),
          ),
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
                      sequence([k_surface_area_columns.val]),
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
  k_surface_area_contract.val = v("moonmold.reference-surface-area.v1")
  k_surface_area_max_request_bytes.val = v(3100000)
  k_surface_area_columns.val = call(global_value("Object"), "freeze", [
    sequence([
      v("contract_id"),
      v("layout_sha256"),
      v("geometry_sha256"),
      v("instance_id"),
      v("source_sha256"),
      v("source_format"),
      v("source_units"),
      v("triangle_count"),
      v("triangle_sum_area_mm2"),
      v("triangle_sum_area_m2"),
      v("surface_centroid_x_mm"),
      v("surface_centroid_y_mm"),
      v("surface_centroid_z_mm"),
      v("physical_authority"),
    ]),
  ])
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-surface-area"),
        message,
      ]),
    )
  })
  obj([
    ("SURFACE_AREA_CONTRACT", k_surface_area_contract.val),
    ("SURFACE_AREA_MAX_REQUEST_BYTES", k_surface_area_max_request_bytes.val),
    ("SURFACE_AREA_COLUMNS", k_surface_area_columns.val),
    ("measureReferenceSurfaceArea", v(measure_reference_surface_area)),
  ])
}
