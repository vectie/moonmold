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
fn calibrate_reference_layout(input : V) -> V {
  let fields : V = sequence([
    v("layout"),
    v("endpoint_a"),
    v("endpoint_b"),
    v("target_distance_mm"),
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
    invoke(reject.val, [v("Calibration request has invalid or unknown fields")])
    |> ignore
  }
  let target : V = prop(input, "target_distance_mm")
  if truthy(
      fallback(
        fallback(
          fallback(v(!same(v(type_name(target)), v("number"))), () => {
            v(!truthy(call(global_value("Number"), "isFinite", [target])))
          }),
          () => v(number(target) <= 0.0),
        ),
        () => v(number(target) > 1000000000.0),
      ),
    ) {
    invoke(reject.val, [
      v("target_distance_mm must be positive and no greater than 1000000000"),
    ])
    |> ignore
  }
  let group_1167 : V = input
  let __value : V = prop(group_1167, "target_distance_mm")
  let measurement_input : V = without(group_1167, ["target_distance_mm"])
  let observed : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "measureReferenceLayout"),
    [measurement_input],
  )
  let a : V = prop(observed, "endpoint_a")
  let b : V = prop(observed, "endpoint_b")
  if truthy(v(!same(prop(a, "instance_id"), prop(b, "instance_id")))) {
    invoke(reject.val, [
      v(
        "Choose two vertices on the same instance to calibrate its uniform scale",
      ),
    ])
    |> ignore
  }
  if truthy(v(!truthy(v(number(prop(observed, "distance_mm")) > 0.0)))) {
    invoke(reject.val, [
      v(
        "The chosen vertices coincide at the represented precision; choose a nonzero length",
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
  let instance : V = call(prop(candidate, "instances"), "find", [
    v(fn(item : V) -> V {
      return v(same(prop(item, "id"), prop(a, "instance_id")))
    }),
  ])
  let old : V = invoke(global_value("structuredClone"), [
    prop(instance, "transform"),
  ])
  let factor : V = v(number(target) / number(prop(observed, "distance_mm")))
  let scale : V = v(number(prop(old, "scale")) * number(factor))
  if truthy(
      fallback(
        fallback(
          v(!truthy(call(global_value("Number"), "isFinite", [scale]))),
          () => v(number(scale) < 0.000001),
        ),
        () => v(number(scale) > 1000000.0),
      ),
    ) {
    invoke(reject.val, [
      v(
        "Requested length requires a placement scale outside 0.000001 through 1000000",
      ),
    ])
    |> ignore
  }
  if truthy(v(!same(factor, v(1)))) {
    let mesh : V = invoke(
      prop(prop(api_bindings, "dependency_3"), "importReferenceMesh"),
      [prop(instance, "source")],
    )
    let local_value : V = call(prop(mesh, "vertices"), "map", [
      v(fn(point : V) -> V {
        return invoke(
          prop(prop(api_bindings, "dependency_4"), "rotateReferencePoint"),
          [
            call(point, "map", [
              v(fn(n : V) -> V { return v(number(n) * number(scale)) }),
            ]),
            prop(old, "rotation_deg"),
          ],
        )
      }),
    ])
    let min : V = call(sequence([v(0), v(1), v(2)]), "map", [
      v(fn(axis : V) -> V {
        return call(
          global_value("Math"),
          "min",
          spread([
            v(
              call(global_value("Array"), "from", [
                call(local_value, "map", [
                  v(fn(point : V) -> V { return lookup(point, axis) }),
                ]),
              ]),
            ),
          ]).cast(),
        )
      }),
    ])
    let max : V = call(sequence([v(0), v(1), v(2)]), "map", [
      v(fn(axis : V) -> V {
        return call(
          global_value("Math"),
          "max",
          spread([
            v(
              call(global_value("Array"), "from", [
                call(local_value, "map", [
                  v(fn(point : V) -> V { return lookup(point, axis) }),
                ]),
              ]),
            ),
          ]).cast(),
        )
      }),
    ])
    let ground : V = if truthy(prop(old, "center_and_ground")) {
      sequence([
        v(-number(combine(lookup(min, v(0)), lookup(max, v(0)))) / 2.0),
        v(-number(combine(lookup(min, v(1)), lookup(max, v(1)))) / 2.0),
        v(-number(lookup(min, v(2)))),
      ])
    } else {
      sequence([v(0), v(0), v(0)])
    }
    put(prop(instance, "transform"), "scale", scale) |> ignore
    put(
      prop(instance, "transform"),
      "translation_mm",
      call(prop(a, "coordinates_mm"), "map", [
        v(fn(n : V, axis : V) -> V {
          return v(
            number(n) -
            number(lookup(lookup(local_value, prop(a, "vertex_index")), axis)) -
            number(lookup(ground, axis)),
          )
        }),
      ]),
    )
    |> ignore
  }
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
  if truthy(v(!truthy(v(number(prop(after, "distance_mm")) > 0.0)))) {
    invoke(reject.val, [
      v(
        "Requested length collapses the selected pair at this coordinate precision",
      ),
    ])
    |> ignore
  }
  put(
    result_value,
    "calibration",
    obj([
      ("contract_id", v("moonmold.reference-length-calibration.v1")),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("parent_geometry_sha256", prop(before, "geometry_sha256")),
      ("layout_sha256", prop(result_value, "layout_sha256")),
      ("geometry_sha256", prop(result_value, "geometry_sha256")),
      ("instance_id", prop(a, "instance_id")),
      ("source_sha256", prop(a, "source_sha256")),
      ("endpoint_a", a),
      ("endpoint_b", b),
      ("target_distance_mm", target),
      ("before_distance_mm", prop(observed, "distance_mm")),
      ("after_distance_mm", prop(after, "distance_mm")),
      ("residual_mm", v(number(prop(after, "distance_mm")) - number(target))),
      ("scale_factor", factor),
      ("before_transform", old),
      (
        "after_transform",
        invoke(global_value("structuredClone"), [prop(instance, "transform")]),
      ),
      ("anchor_before_mm", prop(a, "coordinates_mm")),
      ("anchor_after_mm", prop(prop(after, "endpoint_a"), "coordinates_mm")),
      (
        "anchor_residual_mm",
        call(prop(prop(after, "endpoint_a"), "coordinates_mm"), "map", [
          v(fn(n : V, axis : V) -> V {
            return v(
              number(n) - number(lookup(prop(a, "coordinates_mm"), axis)),
            )
          }),
        ]),
      ),
      ("endpoint_b_after_mm", prop(prop(after, "endpoint_b"), "coordinates_mm")),
      (
        "semantics",
        v(
          "One-time uniform scale about the first selected placed vertex. Original bytes, units, selections, rotation and center/ground preference remain; translation compensates to keep A fixed. Other instances are unchanged.",
        ),
      ),
      (
        "limitations",
        sequence([
          v(
            "The supplied length is a user constraint, not a verified physical measurement or correction of declared source units.",
          ),
          v(
            "IEEE double precision and source precision apply; achieved length and anchor residuals are reported.",
          ),
          v(
            "No persistent constraint, topology repair, collision, engineering accuracy or physical-suitability assessment.",
          ),
          v(
            "Save the inspection report for calibration provenance and the editable layout to continue editing; keep the original layout separately.",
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
        v("invalid-reference-calibration"),
        message,
      ]),
    )
  })
  obj([("calibrateReferenceLayout", v(calibrate_reference_layout))])
}
