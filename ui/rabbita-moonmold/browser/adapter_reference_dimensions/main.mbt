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
let k_dimensions_contract : Ref[V] = Ref(undef())

///|
let k_dimensions_max_file_bytes : Ref[V] = Ref(undef())

///|
let k_dimensions_max_request_bytes : Ref[V] = Ref(undef())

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
fn draw_reference_dimensions(input : V) -> V {
  object_value(
    input,
    sequence([v("layout"), v("dimensions")]),
    v("dimension drawing request"),
  )
  |> ignore
  let set : V = prop(input, "dimensions")
  object_value(
    set,
    sequence([
      v("contract_id"),
      v("expected_layout_sha256"),
      v("expected_geometry_sha256"),
      v("dimensions"),
    ]),
    v("dimension set"),
  )
  |> ignore
  if truthy(v(!same(prop(set, "contract_id"), k_dimensions_contract.val))) {
    invoke(reject.val, [
      v("contract_id must be " + string(k_dimensions_contract.val)),
    ])
    |> ignore
  }
  if truthy(
      v(
        number(
          call(global_value("Buffer"), "byteLength", [
            call(global_value("JSON"), "stringify", [set]),
          ]),
        ) >
        number(k_dimensions_max_file_bytes.val),
      ),
    ) {
    invoke(reject.val, [v("Dimension set exceeds 32000 bytes")]) |> ignore
  }
  for
    key in entries(
      sequence([v("expected_layout_sha256"), v("expected_geometry_sha256")]),
    ) {
    if truthy(
        fallback(v(!same(v(type_name(lookup(set, key))), v("string"))), () => {
          v(
            !truthy(
              call(
                make(global_value("RegExp"), [v("^[a-f0-9]{64}$"), v("")]),
                "test",
                [lookup(set, key)],
              ),
            ),
          )
        }),
      ) {
      invoke(reject.val, [
        v(
          string(key) +
          " must bind the named endpoint choices to the current layout",
        ),
      ])
      |> ignore
    }
  }
  if truthy(
      fallback(
        fallback(
          v(
            !truthy(
              call(global_value("Array"), "isArray", [prop(set, "dimensions")]),
            ),
          ),
          () => v(scalar(prop(set, "dimensions"), "length") < 1.0),
        ),
        () => v(scalar(prop(set, "dimensions"), "length") > 12.0),
      ),
    ) {
    invoke(reject.val, [v("Dimension set needs 1 through 12 named pairs")])
    |> ignore
  }
  let composed : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  if truthy(
      fallback(
        v(
          !same(
            prop(set, "expected_layout_sha256"),
            prop(composed, "layout_sha256"),
          ),
        ),
        () => {
          v(
            !same(
              prop(set, "expected_geometry_sha256"),
              prop(composed, "geometry_sha256"),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v(
        "Stale dimension set: layout or geometry changed; inspect and select the named endpoints again",
      ),
    ])
    |> ignore
  }
  let names : V = make(global_value("Set"), [])
  let dimensions : V = call(prop(set, "dimensions"), "map", [
    v(fn(item : V, i : V) -> V {
      object_value(
        item,
        sequence([v("name"), v("endpoint_a"), v("endpoint_b")]),
        v("dimension " + string(combine(i, v(1)))),
      )
      |> ignore
      if truthy(
          fallback(
            fallback(
              fallback(
                fallback(
                  v(!same(v(type_name(prop(item, "name"))), v("string"))),
                  () => v(!truthy(call(prop(item, "name"), "trim", []))),
                ),
                () => {
                  v(
                    !same(
                      prop(item, "name"),
                      call(prop(item, "name"), "trim", []),
                    ),
                  )
                },
              ),
              () => v(scalar(prop(item, "name"), "length") > 60.0),
            ),
            () => {
              call(
                make(global_value("RegExp"), [
                  v("[\\x00-\\x1f\\x7f\\uD800-\\uDFFF\\uFFFE\\uFFFF]"),
                  v("u"),
                ]),
                "test",
                [prop(item, "name")],
              )
            },
          ),
        ) {
        invoke(reject.val, [
          v(
            "Dimension name needs 1–60 characters of XML-compatible text without outer whitespace or ASCII control characters",
          ),
        ])
        |> ignore
      }
      if truthy(call(names, "has", [prop(item, "name")])) {
        invoke(reject.val, [
          v("Duplicate dimension name: " + string(prop(item, "name"))),
        ])
        |> ignore
      }
      call(names, "add", [prop(item, "name")]) |> ignore
      let mut a : V = undef()
      let mut b : V = undef()
      let attempted = wrap_exception(() => {
        ({
          a = invoke(
            prop(prop(api_bindings, "dependency_3"), "resolveReferenceEndpoint"),
            [
              composed,
              prop(item, "endpoint_a"),
              v("dimension " + string(combine(i, v(1))) + ".endpoint_a"),
            ],
          )
          a
        })
        |> ignore
        ({
          b = invoke(
            prop(prop(api_bindings, "dependency_3"), "resolveReferenceEndpoint"),
            [
              composed,
              prop(item, "endpoint_b"),
              v("dimension " + string(combine(i, v(1))) + ".endpoint_b"),
            ],
          )
          b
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
            invoke(reject.val, [prop(error_value, "message")]) |> ignore
          }
          return throw_value(error_value)
        }
      }
      let delta : V = call(prop(b, "coordinates_mm"), "map", [
        v(fn(n : V, axis : V) -> V {
          return v(number(n) - number(lookup(prop(a, "coordinates_mm"), axis)))
        }),
      ])
      return obj([
        ("id", v("D" + string(combine(i, v(1))))),
        ("name", prop(item, "name")),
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
      ])
    }),
  ])
  let dimension_set : V = obj([
    ("contract_id", k_dimensions_contract.val),
    ("expected_layout_sha256", prop(composed, "layout_sha256")),
    ("expected_geometry_sha256", prop(composed, "geometry_sha256")),
    (
      "dimensions",
      call(prop(set, "dimensions"), "map", [
        v(fn(item : V) -> V {
          return obj([
            ("name", prop(item, "name")),
            (
              "endpoint_a",
              obj([
                ("instance_id", prop(prop(item, "endpoint_a"), "instance_id")),
                ("vertex_index", prop(prop(item, "endpoint_a"), "vertex_index")),
              ]),
            ),
            (
              "endpoint_b",
              obj([
                ("instance_id", prop(prop(item, "endpoint_b"), "instance_id")),
                ("vertex_index", prop(prop(item, "endpoint_b"), "vertex_index")),
              ]),
            ),
          ])
        }),
      ]),
    ),
  ])
  let report : V = invoke(
    prop(prop(api_bindings, "dependency_4"), "drawComposedReferenceLayout"),
    [
      composed,
      obj([
        ("contract_id", v("moonmold.reference-dimension-drawing.v1")),
        ("representation", v("reference-layout-named-dimension-drawing")),
        (
          "dimension_set_sha256",
          call(
            call(
              invoke(prop(prop(api_bindings, "dependency_0"), "createHash"), [
                v("sha256"),
              ]),
              "update",
              [
                invoke(
                  prop(prop(api_bindings, "dependency_1"), "canonicalJson"),
                  [dimension_set],
                ),
              ],
            ),
            "digest",
            [v("hex")],
          ),
        ),
        ("dimension_count", prop(dimensions, "length")),
        ("dimensions", dimensions),
        (
          "named_dimension_policy",
          v(
            "True Euclidean 3D distance and signed world-axis B minus A deltas between selected retained vertices. Dashed SVG lines are 2D projections and may collapse or overlap; not minimum mesh separation, clearance, tolerance or accuracy evidence.",
          ),
        ),
        (
          "dimension_precision",
          v(
            "IEEE double precision and source precision apply. Labels use 9 significant digits; exact doubles and endpoint provenance are retained in metadata.",
          ),
        ),
      ]),
    ],
  )
  put(
    prop(report, "exports"),
    "dimensions",
    combine(
      call(global_value("JSON"), "stringify", [dimension_set, absent, v(2)]),
      v("\n"),
    ),
  )
  |> ignore
  return report
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_dimensions_contract.val = v("moonmold.reference-dimensions.v1")
  k_dimensions_max_file_bytes.val = v(32000)
  k_dimensions_max_request_bytes.val = v(3100000)
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_1"), "AdapterRejection"), [
        v("invalid-reference-dimensions"),
        message,
      ]),
    )
  })
  obj([
    ("DIMENSIONS_CONTRACT", k_dimensions_contract.val),
    ("DIMENSIONS_MAX_FILE_BYTES", k_dimensions_max_file_bytes.val),
    ("DIMENSIONS_MAX_REQUEST_BYTES", k_dimensions_max_request_bytes.val),
    ("drawReferenceDimensions", v(draw_reference_dimensions)),
  ])
}
