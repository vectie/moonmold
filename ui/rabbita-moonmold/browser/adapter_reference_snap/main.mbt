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
  number,
  same,
  combine,
  obj,
  without,
  merge,
  sequence,
  spread,
  fallback,
  type_name,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
fn snap_reference_layout(input : V) -> V {
  let fields : V = sequence([
    v("layout"),
    v("endpoint_a"),
    v("endpoint_b"),
    v("offset_mm"),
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
    invoke(reject.val, [v("Snap request has invalid or unknown fields")])
    |> ignore
  }
  let offset : V = prop(input, "offset_mm")
  if truthy(
      fallback(
        fallback(v(!truthy(call(global_value("Array"), "isArray", [offset]))), () => {
          v(!same(prop(offset, "length"), v(3)))
        }),
        () => {
          call(offset, "some", [
            v(fn(n : V) -> V {
              return fallback(
                fallback(v(!same(v(type_name(n)), v("number"))), () => {
                  v(!truthy(call(global_value("Number"), "isFinite", [n])))
                }),
                () => {
                  v(
                    number(call(global_value("Math"), "abs", [n])) >
                    1000000000.0,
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
        "offset_mm needs three finite world XYZ millimetre values within +/-1000000000",
      ),
    ])
    |> ignore
  }
  let group_1057 : V = input
  let __value : V = prop(group_1057, "offset_mm")
  let measurement_input : V = without(group_1057, ["offset_mm"])
  let observed : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "measureReferenceLayout"),
    [measurement_input],
  )
  let a : V = prop(observed, "endpoint_a")
  let b : V = prop(observed, "endpoint_b")
  if truthy(v(same(prop(a, "instance_id"), prop(b, "instance_id")))) {
    invoke(reject.val, [
      v(
        "Choose vertices on different instances; the reference instance must remain fixed",
      ),
    ])
    |> ignore
  }
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  let candidate : V = invoke(global_value("structuredClone"), [
    prop(before, "layout"),
  ])
  let item : V = call(prop(candidate, "instances"), "find", [
    v(fn(instance : V) -> V {
      return v(same(prop(instance, "id"), prop(a, "instance_id")))
    }),
  ])
  let old : V = invoke(global_value("structuredClone"), [
    prop(item, "transform"),
  ])
  let desired : V = call(prop(b, "coordinates_mm"), "map", [
    v(fn(n : V, axis : V) -> V { return combine(n, lookup(offset, axis)) }),
  ])
  let delta : V = call(desired, "map", [
    v(fn(n : V, axis : V) -> V {
      return v(number(n) - number(lookup(prop(a, "coordinates_mm"), axis)))
    }),
  ])
  let precision_floor : V = call(desired, "map", [
    v(fn(n : V, axis : V) -> V {
      return v(
        16.0 *
        number(prop(global_value("Number"), "EPSILON")) *
        number(
          call(global_value("Math"), "max", [
            v(1),
            call(global_value("Math"), "abs", [n]),
            call(global_value("Math"), "abs", [
              lookup(prop(a, "coordinates_mm"), axis),
            ]),
            call(global_value("Math"), "abs", [
              lookup(prop(old, "translation_mm"), axis),
            ]),
          ]),
        ),
      )
    }),
  ])
  let applied_delta : V = call(delta, "map", [
    v(fn(n : V, axis : V) -> V {
      return if truthy(
          v(
            number(call(global_value("Math"), "abs", [n])) <=
            number(lookup(precision_floor, axis)),
          ),
        ) {
        v(0)
      } else {
        n
      }
    }),
  ])
  put(
    prop(item, "transform"),
    "translation_mm",
    call(prop(old, "translation_mm"), "map", [
      v(fn(n : V, axis : V) -> V {
        return combine(n, lookup(applied_delta, axis))
      }),
    ]),
  )
  |> ignore
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [candidate],
  )
  let after : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "measureReferenceLayout"),
    [
      obj([
        ("layout", prop(result_value, "layout")),
        ("endpoint_a", prop(input, "endpoint_a")),
        ("endpoint_b", prop(input, "endpoint_b")),
        ("expected_layout_sha256", prop(result_value, "layout_sha256")),
        ("expected_geometry_sha256", prop(result_value, "geometry_sha256")),
      ]),
    ],
  )
  put(
    result_value,
    "snap",
    obj([
      ("contract_id", v("moonmold.reference-vertex-snap.v1")),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("parent_geometry_sha256", prop(before, "geometry_sha256")),
      ("layout_sha256", prop(result_value, "layout_sha256")),
      ("geometry_sha256", prop(result_value, "geometry_sha256")),
      ("endpoint_a", a),
      ("endpoint_b", b),
      (
        "offset_mm",
        sequence(
          spread([v(call(global_value("Array"), "from", [offset]))]).cast(),
        ),
      ),
      ("desired_a_mm", desired),
      ("translation_delta_mm", applied_delta),
      ("requested_translation_delta_mm", delta),
      ("numerical_floor_mm", precision_floor),
      ("before_transform", old),
      (
        "after_transform",
        invoke(global_value("structuredClone"), [prop(item, "transform")]),
      ),
      ("endpoint_a_after_mm", prop(prop(after, "endpoint_a"), "coordinates_mm")),
      ("endpoint_b_after_mm", prop(prop(after, "endpoint_b"), "coordinates_mm")),
      (
        "actual_offset_mm",
        call(prop(prop(after, "endpoint_a"), "coordinates_mm"), "map", [
          v(fn(n : V, axis : V) -> V {
            return v(
              number(n) -
              number(
                lookup(prop(prop(after, "endpoint_b"), "coordinates_mm"), axis),
              ),
            )
          }),
        ]),
      ),
      (
        "residual_mm",
        call(prop(prop(after, "endpoint_a"), "coordinates_mm"), "map", [
          v(fn(n : V, axis : V) -> V {
            return v(number(n) - number(lookup(desired, axis)))
          }),
        ]),
      ),
      (
        "semantics",
        v(
          "One-time translation of A to B plus a world XYZ millimetre offset. Original source bytes, selections, units, scale, rotation and center/ground preference remain editable; all other instances stay fixed.",
        ),
      ),
      (
        "limitations",
        sequence([
          v(
            "Vertex indices refer to the current imported/part-selected order; reselect after source or layout changes.",
          ),
          v(
            "IEEE double precision and source precision apply; residuals are descriptive, not accuracy guarantees.",
          ),
          v(
            "No rotation fitting, persistent attachment, welding, contact, collision, clearance or physical-suitability assessment.",
          ),
          v(
            "Save the report for provenance and the layout for editing; preserve the original layout for undo.",
          ),
        ]),
      ),
      ("physical_authority", v(false)),
    ]),
  )
  |> ignore
  return result_value
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-snap"),
        message,
      ]),
    )
  })
  obj([("snapReferenceLayout", v(snap_reference_layout))])
}
