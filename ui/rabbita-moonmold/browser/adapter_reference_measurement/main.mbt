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
  type_name,
  scalar,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let k_measurement_contract : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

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
    invoke(reject.val, [v(string(label) + " has invalid or unknown fields")])
    |> ignore
  }
  undef()
}

///|
fn measure_reference_layout(input : V) -> V {
  object_value(
    input,
    sequence([
      v("layout"),
      v("endpoint_a"),
      v("endpoint_b"),
      v("expected_layout_sha256"),
      v("expected_geometry_sha256"),
    ]),
    v("measurement"),
  )
  |> ignore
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
          " must bind the endpoint choices to the current composition",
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
        "Stale endpoint selection: layout or geometry identity changed; inspect and select endpoints again",
      ),
    ])
    |> ignore
  }
  let a : V = resolve_reference_endpoint(
    composed,
    prop(input, "endpoint_a"),
    v("endpoint_a"),
  )
  let b : V = resolve_reference_endpoint(
    composed,
    prop(input, "endpoint_b"),
    v("endpoint_b"),
  )
  let delta : V = call(prop(b, "coordinates_mm"), "map", [
    v(fn(n : V, i : V) -> V {
      return v(number(n) - number(lookup(prop(a, "coordinates_mm"), i)))
    }),
  ])
  return obj([
    ("contract_id", k_measurement_contract.val),
    ("layout_name", prop(prop(composed, "layout"), "name")),
    ("layout_sha256", prop(composed, "layout_sha256")),
    ("geometry_sha256", prop(composed, "geometry_sha256")),
    ("units", v("mm")),
    ("frame", v("placed layout XYZ; Z is the grounding axis")),
    ("endpoint_a", a),
    ("endpoint_b", b),
    (
      "delta_b_minus_a_mm",
      obj([
        ("x", lookup(delta, v(0))),
        ("y", lookup(delta, v(1))),
        ("z", lookup(delta, v(2))),
      ]),
    ),
    (
      "distance_mm",
      call(
        global_value("Math"),
        "hypot",
        spread([v(call(global_value("Array"), "from", [delta]))]).cast(),
      ),
    ),
    ("transform_order", prop(composed, "transform_order")),
    ("physical_authority", v(false)),
    (
      "qualification",
      v(
        "Descriptive distance between two selected retained reference vertices only. Not minimum mesh separation, collision, clearance, topology, engineering accuracy or physical suitability evidence.",
      ),
    ),
    (
      "limitations",
      sequence([
        v(
          "Zero-based local vertex indices refer to the current imported/part-selected order, including retained unreferenced vertices; STL vertices may repeat per triangle.",
        ),
        v(
          "IEEE double precision and source precision apply; the result is computed from the represented coordinates, not a tolerance or accuracy guarantee.",
        ),
        v(
          "This separate observation is bound to the exact layout, geometry and source identities. Re-select and measure after changes; the saved layout schema is unchanged.",
        ),
      ]),
    ),
  ])
}

///|
fn resolve_reference_endpoint(composed : V, value : V, label : V) -> V {
  object_value(value, sequence([v("instance_id"), v("vertex_index")]), label)
  |> ignore
  let part : V = call(prop(composed, "parts"), "find", [
    v(fn(item : V) -> V {
      return v(same(prop(item, "id"), prop(value, "instance_id")))
    }),
  ])
  if truthy(v(!truthy(part))) {
    invoke(reject.val, [
      v(string(label) + ".instance_id must identify an existing instance"),
    ])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(
          v(
            !truthy(
              call(global_value("Number"), "isSafeInteger", [
                prop(value, "vertex_index"),
              ]),
            ),
          ),
          () => v(number(prop(value, "vertex_index")) < 0.0),
        ),
        () => {
          v(
            number(prop(value, "vertex_index")) >=
            scalar(prop(part, "vertex_range"), "count"),
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v(
        string(label) +
        ".vertex_index must be a zero-based integer from 0 to " +
        string(v(scalar(prop(part, "vertex_range"), "count") - 1.0)),
      ),
    ])
    |> ignore
  }
  let index : V = combine(
    prop(prop(part, "vertex_range"), "start"),
    prop(value, "vertex_index"),
  )
  return merge([
    obj([
      ("instance_id", prop(part, "id")),
      ("vertex_index", prop(value, "vertex_index")),
      ("layout_vertex_index", index),
      (
        "coordinates_mm",
        sequence(
          spread([
            v(
              call(global_value("Array"), "from", [
                lookup(prop(composed, "vertices"), index),
              ]),
            ),
          ]).cast(),
        ),
      ),
      ("vertex_range", merge([obj([]), prop(part, "vertex_range"), obj([])])),
      ("source_name", prop(part, "source_name")),
      ("source_format", prop(part, "source_format")),
    ]),
    if truthy(prop(part, "source_encoding")) {
      obj([("source_encoding", prop(part, "source_encoding"))])
    } else {
      obj([])
    },
    obj([
      ("source_units", prop(part, "source_units")),
      ("source_sha256", prop(part, "source_sha256")),
    ]),
    if truthy(prop(part, "selection")) {
      obj([
        (
          "selection",
          invoke(global_value("structuredClone"), [prop(part, "selection")]),
        ),
        (
          "source_vertex_index",
          lookup(
            prop(part, "source_vertex_indices"),
            prop(value, "vertex_index"),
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
        "losses",
        sequence(
          spread([
            v(call(global_value("Array"), "from", [prop(part, "losses")])),
          ]).cast(),
        ),
      ),
    ]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_measurement_contract.val = v("moonmold.reference-vertex-measurement.v1")
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-measurement"),
        message,
      ]),
    )
  })
  obj([
    ("MEASUREMENT_CONTRACT", k_measurement_contract.val),
    ("measureReferenceLayout", v(measure_reference_layout)),
    ("resolveReferenceEndpoint", v(resolve_reference_endpoint)),
  ])
}
