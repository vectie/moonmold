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
let k_path_contract : Ref[V] = Ref(undef())

///|
let k_path_max_endpoints : Ref[V] = Ref(undef())

///|
let k_path_max_observation_bytes : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
fn measure_reference_path(input : V) -> V {
  let fields : V = sequence([
    v("layout"),
    v("endpoints"),
    v("closed"),
    v("expected_layout_sha256"),
    v("expected_geometry_sha256"),
  ])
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
              return v(!truthy(call(fields, "includes", [key])))
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [v("Path observation has invalid or unknown fields")])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(
          v(
            !truthy(
              call(global_value("Array"), "isArray", [prop(input, "endpoints")]),
            ),
          ),
          () => v(scalar(prop(input, "endpoints"), "length") < 2.0),
        ),
        () => {
          v(
            scalar(prop(input, "endpoints"), "length") >
            number(k_path_max_endpoints.val),
          )
        },
      ),
    ) {
    invoke(reject.val, [v("Choose 2 through 64 ordered endpoints")]) |> ignore
  }
  if truthy(
      then_value(v(!same(prop(input, "closed"), undef())), () => {
        v(!same(v(type_name(prop(input, "closed"))), v("boolean")))
      }),
    ) {
    invoke(reject.val, [v("closed must be a boolean")]) |> ignore
  }
  for
    key in entries(
      sequence([v("expected_layout_sha256"), v("expected_geometry_sha256")]),
    ) {
    if truthy(
        fallback(v(!same(v(type_name(lookup(input, key))), v("string"))), () => {
          v(
            !truthy(
              call(
                make(global_value("RegExp"), [v("^[a-f0-9]{64}$"), v("")]),
                "test",
                [lookup(input, key)],
              ),
            ),
          )
        }),
      ) {
      invoke(reject.val, [
        v(
          string(key) +
          " must bind the ordered choices to the current composition",
        ),
      ])
      |> ignore
    }
  }
  let composed : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  if truthy(
      fallback(
        v(
          !same(
            prop(input, "expected_layout_sha256"),
            prop(composed, "layout_sha256"),
          ),
        ),
        () => {
          v(
            !same(
              prop(input, "expected_geometry_sha256"),
              prop(composed, "geometry_sha256"),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v(
        "Stale path selection: layout or geometry changed; select the path again",
      ),
    ])
    |> ignore
  }
  let endpoints : V = call(prop(input, "endpoints"), "map", [
    v(fn(value : V, index : V) -> V {
      return invoke(
        prop(prop(api_bindings, "dependency_2"), "resolveReferenceEndpoint"),
        [composed, value, v("endpoints[" + string(index) + "]")],
      )
    }),
  ])
  let closed : V = coalesce(prop(input, "closed"), () => v(false))
  let segments : V = sequence([])
  let mut total : V = v(0)
  for index = v(0)
      truthy(
       v(
         number(index) <
         number(
           combine(
             v(scalar(endpoints, "length") - 1.0),
             invoke(global_value("Number"), [closed]),
           ),
         ),
       ),
     )
      index = v(number(index) + 1.0) {
    let next : V = v(
      number(combine(index, v(1))).mod(scalar(endpoints, "length")),
    )
    let delta : V = call(
      prop(lookup(endpoints, next), "coordinates_mm"),
      "map",
      [
        v(fn(value : V, axis : V) -> V {
          return v(
            number(value) -
            number(
              lookup(prop(lookup(endpoints, index), "coordinates_mm"), axis),
            ),
          )
        }),
      ],
    )
    let length : V = call(
      global_value("Math"),
      "hypot",
      spread([v(call(global_value("Array"), "from", [delta]))]).cast(),
    )
    ({
      total = combine(total, length)
      total
    })
    |> ignore
    if truthy(
        fallback(
          v(!truthy(call(global_value("Number"), "isFinite", [length]))),
          () => v(!truthy(call(global_value("Number"), "isFinite", [total]))),
        ),
      ) {
      invoke(reject.val, [
        v("Path length is not finite at the represented coordinate precision"),
      ])
      |> ignore
    }
    call(segments, "push", [
      obj([
        ("index", index),
        ("from_endpoint_index", index),
        ("to_endpoint_index", next),
        ("closing", v(same(next, v(0)))),
        ("delta_mm", delta),
        ("length_mm", length),
        ("cumulative_length_mm", total),
      ]),
    ])
    |> ignore
  }
  let report : V = obj([
    ("contract_id", k_path_contract.val),
    ("layout_name", prop(prop(composed, "layout"), "name")),
    ("layout_sha256", prop(composed, "layout_sha256")),
    ("geometry_sha256", prop(composed, "geometry_sha256")),
    ("measurement_kind", v("ordered-straight-segment-path")),
    ("units", v("mm")),
    ("frame", v("placed layout XYZ; Z is the grounding axis")),
    ("closed", closed),
    ("endpoint_count", prop(endpoints, "length")),
    ("segment_count", prop(segments, "length")),
    ("endpoints", endpoints),
    ("segments", segments),
    ("total_length_mm", total),
    ("transform_order", prop(composed, "transform_order")),
    ("physical_authority", v(false)),
    (
      "qualification",
      v(
        "Descriptive sum of straight 3D segments between ordered placed reference vertices only. Not a surface or geodesic distance, shortest route, mesh edge traversal, clearance, tolerance, engineering or physical-suitability assessment, or a human review.",
      ),
    ),
    (
      "limitations",
      sequence([
        v(
          "Order and repeated endpoints are preserved. Coincident consecutive points contribute zero length. Closing adds a final last-to-first segment even if the last point already equals the first; no deduplication, sorting or topology inference occurs.",
        ),
        v(
          "Zero-based local indices use the current imported/part-selected order, including retained unreferenced vertices. STL vertices may repeat per triangle. Segments can cross empty space and distinct instances.",
        ),
        v(
          "IEEE double precision and represented source precision apply; a zero segment can reflect coordinate precision. No tolerance or accuracy guarantee is inferred.",
        ),
        v(
          "This separate observation binds the exact full layout, geometry, source identities and placements. Save the editable layout too. Source, part selection or placement changes require a fresh observation; the saved layout schema is unchanged.",
        ),
      ]),
    ),
  ])
  if truthy(
      v(
        number(
          call(global_value("Buffer"), "byteLength", [
            combine(
              call(global_value("JSON"), "stringify", [report, absent, v(2)]),
              v("\n"),
            ),
            v("utf8"),
          ]),
        ) >
        number(k_path_max_observation_bytes.val),
      ),
    ) {
    invoke(reject.val, [
      v(
        "Path observation exceeds 1000000 bytes; reduce ordered endpoints or selected parts",
      ),
    ])
    |> ignore
  }
  return report
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_path_contract.val = v("moonmold.reference-vertex-path.v1")
  k_path_max_endpoints.val = v(64)
  k_path_max_observation_bytes.val = v(1000000)
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-path"),
        message,
      ]),
    )
  })
  obj([
    ("PATH_CONTRACT", k_path_contract.val),
    ("PATH_MAX_ENDPOINTS", k_path_max_endpoints.val),
    ("PATH_MAX_OBSERVATION_BYTES", k_path_max_observation_bytes.val),
    ("measureReferencePath", v(measure_reference_path)),
  ])
}
