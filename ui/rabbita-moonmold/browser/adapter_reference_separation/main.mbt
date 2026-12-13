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
  type_name,
  scalar,
  throw_value,
  wrap_exception,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let k_separation_contract : Ref[V] = Ref(undef())

///|
let k_separation_max_triangle_pairs : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
let sub : Ref[V] = Ref(undef())

///|
fn witness(composed : V, part : V, local_index : V, coordinates : V) -> V {
  let index : V = combine(
    prop(prop(part, "triangle_range"), "start"),
    local_index,
  )
  return merge([
    obj([
      ("instance_id", prop(part, "id")),
      ("triangle_index", local_index),
      ("layout_triangle_index", index),
      (
        "local_vertex_indices",
        call(lookup(prop(composed, "triangles"), index), "map", [
          v(fn(n : V) -> V {
            return v(
              number(n) - number(prop(prop(part, "vertex_range"), "start")),
            )
          }),
        ]),
      ),
      ("coordinates_mm", coordinates),
      ("source_name", prop(part, "source_name")),
      ("source_format", prop(part, "source_format")),
      ("source_units", prop(part, "source_units")),
      ("source_sha256", prop(part, "source_sha256")),
    ]),
    if truthy(prop(part, "source_encoding")) {
      obj([("source_encoding", prop(part, "source_encoding"))])
    } else {
      obj([])
    },
    obj([]),
    if truthy(prop(part, "selection")) {
      obj([
        (
          "selection",
          invoke(global_value("structuredClone"), [prop(part, "selection")]),
        ),
        (
          "source_face_index",
          lookup(prop(part, "triangle_source_faces"), local_index),
        ),
      ])
    } else {
      obj([])
    },
    obj([]),
    if truthy(prop(part, "glb_nodes")) {
      obj([
        (
          "glb_nodes",
          invoke(global_value("structuredClone"), [prop(part, "glb_nodes")]),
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
fn measure_reference_separation(input : V) -> V {
  let fields : V = sequence([
    v("layout"),
    v("instance_a"),
    v("instance_b"),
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
            v(fn(k : V) -> V {
              return v(!truthy(call(fields, "includes", [k])))
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [
      v(
        "Separation accepts only layout, two instance IDs and expected layout/geometry hashes",
      ),
    ])
    |> ignore
  }
  for
    key in entries(
      sequence([v("expected_layout_sha256"), v("expected_geometry_sha256")]),
    ) {
    if truthy(
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [v("^[a-f0-9]{64}$"), v("")]),
              "test",
              [coalesce(lookup(input, key), () => v(""))],
            ),
          ),
        ),
      ) {
      invoke(reject.val, [
        v(
          string(key) +
          " must bind the instance choices to the inspected layout",
        ),
      ])
      |> ignore
    }
  }
  let composed : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  if truthy(
      fallback(
        v(
          !same(
            prop(composed, "layout_sha256"),
            prop(input, "expected_layout_sha256"),
          ),
        ),
        () => {
          v(
            !same(
              prop(composed, "geometry_sha256"),
              prop(input, "expected_geometry_sha256"),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v(
        "Stale layout or geometry identity; inspect and select the two instances again",
      ),
    ])
    |> ignore
  }
  let a : V = call(prop(composed, "parts"), "find", [
    v(fn(p : V) -> V {
      return v(same(prop(p, "id"), prop(input, "instance_a")))
    }),
  ])
  let b : V = call(prop(composed, "parts"), "find", [
    v(fn(p : V) -> V {
      return v(same(prop(p, "id"), prop(input, "instance_b")))
    }),
  ])
  if truthy(
      fallback(fallback(v(!truthy(a)), () => v(!truthy(b))), () => v(same(a, b))),
    ) {
    invoke(reject.val, [v("Choose two different existing instances")]) |> ignore
  }
  let pair_count : V = v(
    scalar(prop(a, "triangle_range"), "count") *
    scalar(prop(b, "triangle_range"), "count"),
  )
  let mut triangles : V = undef()
  triangles = v(fn(p : V) -> V {
    return call(
      call(prop(composed, "triangles"), "slice", [
        prop(prop(p, "triangle_range"), "start"),
        combine(
          prop(prop(p, "triangle_range"), "start"),
          prop(prop(p, "triangle_range"), "count"),
        ),
      ]),
      "map",
      [
        v(fn(face : V) -> V {
          return call(face, "map", [
            v(fn(i : V) -> V { return lookup(prop(composed, "vertices"), i) }),
          ])
        }),
      ],
    )
  })
  let ta : V = invoke(triangles, [a])
  let tb : V = invoke(triangles, [b])
  let mut result_value : V = undef()
  let attempted = wrap_exception(() => {
    ({
      result_value = invoke(
        prop(prop(api_bindings, "dependency_0"), "nearest"),
        [ta, tb],
      )
      result_value
    })
    |> ignore
    fallthrough
  })
  match attempted {
    Ok(value) => if !same(value, fallthrough) { return value }
    Err(thrown) => {
      let error_value = thrown
      invoke(reject.val, [prop(error_value, "message")]) |> ignore
    }
  }
  let group_3013 : V = result_value
  let best : V = prop(group_3013, "best")
  let index_a : V = prop(group_3013, "indexA")
  let index_b : V = prop(group_3013, "indexB")
  let examined : V = prop(group_3013, "examined")
  if truthy(
      fallback(
        v(
          !truthy(
            call(global_value("Number"), "isFinite", [prop(best, "distance")]),
          ),
        ),
        () => {
          call(
            sequence(
              spread([
                v(call(global_value("Array"), "from", [prop(best, "a")])),
                v(call(global_value("Array"), "from", [prop(best, "b")])),
              ]).cast(),
            ),
            "some",
            [
              v(fn(n : V) -> V {
                return v(!truthy(call(global_value("Number"), "isFinite", [n])))
              }),
            ],
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v("Separation is unavailable for these represented numeric coordinates"),
    ])
    |> ignore
  }
  return obj([
    ("contract_id", k_separation_contract.val),
    ("layout_name", prop(prop(composed, "layout"), "name")),
    ("layout_sha256", prop(composed, "layout_sha256")),
    ("geometry_sha256", prop(composed, "geometry_sha256")),
    ("measurement_kind", v("minimum-triangle-surface-distance")),
    ("units", v("mm")),
    ("frame", v("placed layout XYZ; Z is the grounding axis")),
    ("instance_a", prop(a, "id")),
    ("instance_b", prop(b, "id")),
    ("distance_mm", prop(best, "distance")),
    ("witness_a", witness(composed, a, index_a, prop(best, "a"))),
    ("witness_b", witness(composed, b, index_b, prop(best, "b"))),
    ("delta_b_minus_a_mm", invoke(sub.val, [prop(best, "b"), prop(best, "a")])),
    ("triangle_counts", sequence([prop(ta, "length"), prop(tb, "length")])),
    ("triangle_pair_count", pair_count),
    ("triangle_pairs_examined", examined),
    ("maximum_triangle_pairs", k_separation_max_triangle_pairs.val),
    ("transform_order", prop(composed, "transform_order")),
    ("physical_authority", v(false)),
    (
      "qualification",
      v(
        "Minimum distance between represented triangle surfaces only. Not solid collision, containment, engineering clearance or physical suitability evidence.",
      ),
    ),
    (
      "limitations",
      sequence([
        v(
          "Open surfaces are allowed. Contained closed shells can have positive surface separation despite overlapping solid interiors; no inside/outside or penetration depth is computed.",
        ),
        v(
          "Unreferenced vertices are ignored. Existing importer rejection of degenerate input and transform rejection of triangles collapsed by placement precision remain unchanged. No welding, topology repair or source modification is performed.",
        ),
        v(
          "IEEE double precision, source triangulation and import losses apply. No tolerance, accuracy guarantee or deliberate positive-gap snapping is used; near-degenerate and nearly coplanar geometry may be numerically unstable.",
        ),
        v(
          "One closest witness pair is reported. Equal minima choose the first encountered candidate; triangle indices refer to the current imported and selected order.",
        ),
        v(
          "A zero result is represented surface contact/intersection, not proof of a valid assembly. Recalculate after edits and retain the editable layout with this read-only observation.",
        ),
      ]),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_separation_contract.val = v("moonmold.reference-surface-separation.v1")
  k_separation_max_triangle_pairs.val = prop(
    prop(api_bindings, "dependency_0"),
    "PAIR_LIMIT",
  )
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_1"), "AdapterRejection"), [
        v("invalid-reference-separation"),
        message,
      ]),
    )
  })
  sub.val = v(fn(a : V, b : V) -> V {
    return call(a, "map", [
      v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(b, i))) }),
    ])
  })
  obj([
    ("SEPARATION_CONTRACT", k_separation_contract.val),
    ("SEPARATION_MAX_TRIANGLE_PAIRS", k_separation_max_triangle_pairs.val),
    ("measureReferenceSeparation", v(measure_reference_separation)),
  ])
}
