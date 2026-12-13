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
  fallback,
  type_name,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
let anchor_value : Ref[V] = Ref(undef())

///|
fn align_reference_layout(input : V) -> V {
  let fields : V = sequence([
    v("layout"),
    v("instance_id"),
    v("reference_id"),
    v("axis"),
    v("moving_anchor"),
    v("reference_anchor"),
    v("offset_mm"),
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
    invoke(reject.val, [
      v(
        "Expected layout, instance_id, reference_id, axis, moving_anchor, reference_anchor and offset_mm",
      ),
    ])
    |> ignore
  }
  let axis : V = call(sequence([v("x"), v("y"), v("z")]), "indexOf", [
    prop(input, "axis"),
  ])
  if truthy(v(number(axis) < 0.0)) {
    invoke(reject.val, [v("axis must be x, y or z")]) |> ignore
  }
  for key in entries(sequence([v("moving_anchor"), v("reference_anchor")])) {
    if truthy(
        v(
          !truthy(
            call(sequence([v("min"), v("center"), v("max")]), "includes", [
              lookup(input, key),
            ]),
          ),
        ),
      ) {
      invoke(reject.val, [v(string(key) + " must be min, center or max")])
      |> ignore
    }
  }
  if truthy(
      fallback(
        fallback(
          v(!same(v(type_name(prop(input, "offset_mm"))), v("number"))),
          () => {
            v(
              !truthy(
                call(global_value("Number"), "isFinite", [
                  prop(input, "offset_mm"),
                ]),
              ),
            )
          },
        ),
        () => {
          v(
            number(
              call(global_value("Math"), "abs", [prop(input, "offset_mm")]),
            ) >
            1000000000.0,
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v("offset_mm must be a finite number within +/-1000000000"),
    ])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(
          v(!same(v(type_name(prop(input, "instance_id"))), v("string"))),
          () => v(!same(v(type_name(prop(input, "reference_id"))), v("string"))),
        ),
        () => v(same(prop(input, "instance_id"), prop(input, "reference_id"))),
      ),
    ) {
    invoke(reject.val, [
      v(
        "instance_id and reference_id must identify different existing instances",
      ),
    ])
    |> ignore
  }
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  let moving : V = call(prop(before, "parts"), "find", [
    v(fn(part : V) -> V {
      return v(same(prop(part, "id"), prop(input, "instance_id")))
    }),
  ])
  let reference : V = call(prop(before, "parts"), "find", [
    v(fn(part : V) -> V {
      return v(same(prop(part, "id"), prop(input, "reference_id")))
    }),
  ])
  if truthy(fallback(v(!truthy(moving)), () => v(!truthy(reference)))) {
    invoke(reject.val, [
      v(
        "instance_id and reference_id must identify different existing instances",
      ),
    ])
    |> ignore
  }
  let before_mm : V = invoke(anchor_value.val, [
    prop(moving, "bounds"),
    prop(input, "moving_anchor"),
    axis,
  ])
  let reference_mm : V = invoke(anchor_value.val, [
    prop(reference, "bounds"),
    prop(input, "reference_anchor"),
    axis,
  ])
  let desired_mm : V = combine(reference_mm, prop(input, "offset_mm"))
  let delta : V = v(number(desired_mm) - number(before_mm))
  let layout : V = invoke(global_value("structuredClone"), [
    prop(before, "layout"),
  ])
  put(
    prop(
      prop(
        call(prop(layout, "instances"), "find", [
          v(fn(item : V) -> V {
            return v(same(prop(item, "id"), prop(moving, "id")))
          }),
        ]),
        "transform",
      ),
      "translation_mm",
    ),
    string(axis),
    combine(
      lookup(
        prop(
          prop(
            call(prop(layout, "instances"), "find", [
              v(fn(item : V) -> V {
                return v(same(prop(item, "id"), prop(moving, "id")))
              }),
            ]),
            "transform",
          ),
          "translation_mm",
        ),
        axis,
      ),
      delta,
    ),
  )
  |> ignore
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [layout],
  )
  let after_mm : V = invoke(anchor_value.val, [
    prop(
      call(prop(result_value, "parts"), "find", [
        v(fn(part : V) -> V {
          return v(same(prop(part, "id"), prop(moving, "id")))
        }),
      ]),
      "bounds",
    ),
    prop(input, "moving_anchor"),
    axis,
  ])
  put(
    result_value,
    "alignment",
    obj([
      ("contract_id", v("moonmold.reference-alignment-operation.v1")),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("instance_id", prop(moving, "id")),
      ("reference_id", prop(reference, "id")),
      ("axis", prop(input, "axis")),
      ("moving_anchor", prop(input, "moving_anchor")),
      ("reference_anchor", prop(input, "reference_anchor")),
      ("offset_mm", prop(input, "offset_mm")),
      ("translation_delta_mm", delta),
      ("moving_before_mm", before_mm),
      ("reference_anchor_mm", reference_mm),
      ("desired_anchor_mm", desired_mm),
      ("moving_after_mm", after_mm),
      ("actual_offset_mm", v(number(after_mm) - number(reference_mm))),
      (
        "residual_mm",
        v(
          number(after_mm) -
          number(reference_mm) -
          number(prop(input, "offset_mm")),
        ),
      ),
      (
        "semantics",
        v(
          "One-time world-axis bounding-box alignment, including all retained vertices. Positive offset is toward the positive world axis. No persistent constraint, surface contact, collision or physical-clearance assessment.",
        ),
      ),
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
        v("invalid-reference-alignment"),
        message,
      ]),
    )
  })
  anchor_value.val = v(fn(bounds : V, anchor : V, axis : V) -> V {
    return if truthy(v(same(anchor, v("center")))) {
      v(
        number(
          combine(
            lookup(prop(bounds, "min"), axis),
            lookup(prop(bounds, "max"), axis),
          ),
        ) /
        2.0,
      )
    } else {
      lookup(lookup(bounds, anchor), axis)
    }
  })
  obj([("alignReferenceLayout", v(align_reference_layout))])
}
